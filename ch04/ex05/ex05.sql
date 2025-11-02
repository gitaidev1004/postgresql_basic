-- ======================================================
-- 1. 테이블 준비
-- ======================================================
DROP TABLE IF EXISTS products CASCADE;
CREATE TABLE products (
    id SERIAL PRIMARY KEY,
    name TEXT NOT NULL,
    price NUMERIC(10,2) NOT NULL,
    stock INT DEFAULT 0
);

DROP TABLE IF EXISTS orders CASCADE;
CREATE TABLE orders (
    id SERIAL PRIMARY KEY,
    user_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL,
    order_date TIMESTAMP DEFAULT NOW(),
    processed BOOLEAN DEFAULT FALSE
);

DROP TABLE IF EXISTS reservations CASCADE;
CREATE TABLE reservations (
    id SERIAL PRIMARY KEY,
    order_id INT,
    product_id INT,
    qty INT,
    expires_at TIMESTAMP
);

DROP TABLE IF EXISTS sales_summary CASCADE;
CREATE TABLE sales_summary (
    summary_date DATE PRIMARY KEY,
    total_sales NUMERIC DEFAULT 0,
    total_qty INT DEFAULT 0
);

DROP TABLE IF EXISTS audit_log CASCADE;
CREATE TABLE audit_log (
    id SERIAL PRIMARY KEY,
    table_name TEXT,
    action TEXT,
    changed JSONB,
    changed_at TIMESTAMPTZ DEFAULT NOW()
);

-- ======================================================
-- 2. 주문 처리 프로시저
-- ======================================================
CREATE OR REPLACE FUNCTION process_order(p_user INT, p_prod INT, p_qty INT) RETURNS INT AS $$
DECLARE
    v_stock INT;
    v_order_id INT;
BEGIN
    -- 재고 확인 및 잠금
    SELECT stock INTO v_stock FROM products WHERE id=p_prod FOR UPDATE;
    IF v_stock < p_qty THEN
        RAISE EXCEPTION '재고 부족';
    END IF;

    -- 재고 차감
    UPDATE products SET stock = stock - p_qty WHERE id=p_prod;

    -- 주문 생성
    INSERT INTO orders(user_id, product_id, quantity, order_date)
    VALUES (p_user, p_prod, p_qty, NOW())
    RETURNING id INTO v_order_id;

    -- 비동기 알림
    PERFORM pg_notify('order_created', v_order_id::text);

    RETURN v_order_id;
END;
$$ LANGUAGE plpgsql;

-- ======================================================
-- 3. 주문 재시도 예제 (동시성 제어)
-- ======================================================
-- SERIALIZABLE/REPEATABLE READ 환경에서 충돌 시 재시도
DO $$
DECLARE
    v_order_id INT;
BEGIN
    LOOP
        BEGIN
            v_order_id := process_order(1,1,2);
            RAISE NOTICE '주문 성공, order_id=%', v_order_id;
            EXIT;
        EXCEPTION WHEN serialization_failure THEN
            PERFORM pg_sleep(0.1); -- 재시도 대기
        END;
    END LOOP;
END $$;

-- ======================================================
-- 4. 통계 집계 함수
-- ======================================================
-- (1) 일별 매출 집계
CREATE OR REPLACE FUNCTION summarize_sales_day(p_day DATE) RETURNS VOID AS $$
BEGIN
    INSERT INTO sales_summary(summary_date, total_sales, total_qty)
    SELECT p_day, COALESCE(SUM(p.price*o.quantity),0), COALESCE(SUM(o.quantity),0)
    FROM orders o JOIN products p ON o.product_id = p.id
    WHERE o.order_date::date = p_day
    ON CONFLICT (summary_date) DO UPDATE
        SET total_sales = EXCLUDED.total_sales,
            total_qty = EXCLUDED.total_qty;
END;
$$ LANGUAGE plpgsql;

-- (2) 증분 집계 전략
CREATE OR REPLACE FUNCTION summarize_sales_incremental() RETURNS VOID AS $$
WITH new_orders AS (
    SELECT o.id, o.quantity, p.price
    FROM orders o
    JOIN products p ON o.product_id = p.id
    WHERE o.processed = false
)
INSERT INTO sales_summary(summary_date, total_sales, total_qty)
SELECT CURRENT_DATE, SUM(price*quantity), SUM(quantity)
FROM new_orders
ON CONFLICT (summary_date) DO UPDATE
    SET total_sales = sales_summary.total_sales + EXCLUDED.total_sales,
        total_qty = sales_summary.total_qty + EXCLUDED.total_qty;

UPDATE orders SET processed = true WHERE id IN (SELECT id FROM new_orders);
$$ LANGUAGE sql;

-- (3) 머티리얼라이즈드 뷰
CREATE MATERIALIZED VIEW mv_daily_revenue AS
SELECT product_id, date_trunc('day',order_date) AS day, SUM(quantity*price) AS revenue
FROM orders JOIN products USING(product_id)
GROUP BY product_id, day;

-- 동시성 갱신
-- REFRESH MATERIALIZED VIEW CONCURRENTLY mv_daily_revenue;

-- ======================================================
-- 5. 감사 로그 트리거
-- ======================================================
CREATE OR REPLACE FUNCTION audit_changes() RETURNS trigger AS $$
BEGIN
    IF TG_OP = 'DELETE' THEN
        INSERT INTO audit_log(table_name, action, changed)
        VALUES (TG_TABLE_NAME, TG_OP, to_jsonb(OLD));
    ELSE
        INSERT INTO audit_log(table_name, action, changed)
        VALUES (TG_TABLE_NAME, TG_OP, to_jsonb(NEW));
    END IF;

    -- 비동기 알림
    PERFORM pg_notify('audit_event', json_build_object('table',TG_TABLE_NAME,'id',COALESCE(NEW.id,OLD.id))::text);

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- 트리거 연결 예제
CREATE TRIGGER trg_audit_users
AFTER INSERT OR UPDATE OR DELETE ON products
FOR EACH ROW EXECUTE FUNCTION audit_changes();

CREATE TRIGGER trg_audit_orders
AFTER INSERT OR UPDATE OR DELETE ON orders
FOR EACH ROW EXECUTE FUNCTION audit_changes();

-- ======================================================
-- 6. 스케줄러 예제 (pg_cron)
-- ======================================================
-- 매일 02:00에 전일 매출 집계
-- SELECT cron.schedule('0 2 * * *', 'SELECT summarize_sales_day(current_date - 1)');

-- ======================================================
-- 7. 테스트 데이터
-- ======================================================
INSERT INTO products(name, price, stock) VALUES
('상품A',1000,50),
('상품B',2000,30),
('상품C',1500,20);

-- 주문 테스트
-- SELECT process_order(1,1,2);
-- SELECT process_order(2,2,5);

-- 통계 테스트
-- SELECT summarize_sales_day(current_date);
-- SELECT summarize_sales_incremental();

-- ======================================================
-- END OF 4.5 Order, Sales Summary & Audit Log
-- ======================================================
