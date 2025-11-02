-- =====================================================
-- 4.3.1 기본 저장 프로시저 생성과 호출
-- =====================================================

-- 간단한 사용자 추가 프로시저
CREATE OR REPLACE PROCEDURE add_user(p_name TEXT, p_email TEXT)
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO users(name,email,created_at) VALUES (p_name,p_email,NOW());
END;
$$;

-- 호출 예시
CALL add_user('김기태','kim@test.com');

-- =====================================================
-- IN/OUT 매개변수 예제 (주문 생성)
-- =====================================================
CREATE OR REPLACE PROCEDURE create_order(p_user INT, p_amount NUMERIC, OUT p_order_id INT)
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO orders(user_id, amount, order_date)
    VALUES (p_user, p_amount, NOW())
    RETURNING id INTO p_order_id;
END;
$$;

-- 호출
CALL create_order(1, 100.0, p_order_id);

-- =====================================================
-- 트랜잭션 처리와 예외 처리 포함 프로시저
-- =====================================================
CREATE OR REPLACE PROCEDURE safe_order(p_user INT, p_amount NUMERIC)
LANGUAGE plpgsql
AS $$
BEGIN
    BEGIN
        INSERT INTO orders(user_id, amount, order_date)
        VALUES (p_user, p_amount, NOW());
    EXCEPTION WHEN OTHERS THEN
        RAISE NOTICE '오류 발생! 트랜잭션을 롤백합니다.';
        ROLLBACK;
    END;
END;
$$;

CALL safe_order(1, 50000);

-- =====================================================
-- SECURITY DEFINER 활용 예제
-- =====================================================
CREATE OR REPLACE PROCEDURE purge_old_logs(days INT)
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
    DELETE FROM system_logs WHERE created_at < NOW() - (days || ' days')::interval;
END;
$$;



-- =====================================================
-- 4.3.2 AFTER INSERT 트리거 예제
-- =====================================================
CREATE TABLE order_log(log_id SERIAL, order_id INT, log_time TIMESTAMP DEFAULT NOW());

CREATE OR REPLACE FUNCTION log_order() RETURNS trigger AS $$
BEGIN
    INSERT INTO order_log(order_id) VALUES (NEW.id);
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_order_log
AFTER INSERT ON orders
FOR EACH ROW
EXECUTE FUNCTION log_order();

-- =====================================================
-- BEFORE UPDATE 트리거: 유효성 검증
-- =====================================================
CREATE OR REPLACE FUNCTION validate_price() RETURNS trigger AS $$
BEGIN
    IF NEW.amount < 0 THEN
        RAISE EXCEPTION '가격은 음수가 될 수 없습니다.';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_validate_price
BEFORE UPDATE ON orders
FOR EACH ROW
EXECUTE FUNCTION validate_price();

-- =====================================================
-- INSTEAD OF 트리거 예제 (뷰)
-- =====================================================
CREATE VIEW v_customers AS SELECT id, name FROM customers;

CREATE OR REPLACE FUNCTION v_ins() RETURNS trigger AS $$
BEGIN
    INSERT INTO customers(name) VALUES (NEW.name) RETURNING id INTO NEW.id;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_v_ins
INSTEAD OF INSERT ON v_customers
FOR EACH ROW
EXECUTE FUNCTION v_ins();

-- =====================================================
-- ROW vs STATEMENT 트리거, WHEN 절
-- =====================================================
CREATE OR REPLACE FUNCTION log_active_user() RETURNS trigger AS $$
BEGIN
    INSERT INTO logs(table_name, row_id, occurred_at)
    VALUES (TG_TABLE_NAME, NEW.id, NOW());
    RETURN NEW;
END; $$ LANGUAGE plpgsql;

CREATE TRIGGER trg_after_insert_active
AFTER INSERT ON users
FOR EACH ROW
WHEN (NEW.active = true)
EXECUTE FUNCTION log_active_user();



-- =====================================================
-- 4.3.3 주문 생성 프로시저 + 트리거 연계
-- =====================================================
CREATE OR REPLACE PROCEDURE create_order(p_user INT, p_amt NUMERIC)
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO orders(user_id, amount, order_date) VALUES (p_user, p_amt, NOW());
    -- AFTER INSERT 트리거가 order_log와 재고조정 프로시저 호출
END;
$$;

CALL create_order(1, 100);

-- 트리거에서 프로시저 호출
CREATE OR REPLACE FUNCTION trg_call_proc() RETURNS trigger AS $$
BEGIN
    PERFORM adjust_inventory(NEW.product_id, NEW.qty);
    RETURN NEW;
END; $$ LANGUAGE plpgsql;

CREATE TRIGGER trg_after_insert
AFTER INSERT ON order_items
FOR EACH ROW
EXECUTE FUNCTION trg_call_proc();

-- =====================================================
-- advisory lock으로 재귀/무한 루프 방지
-- =====================================================
CREATE OR REPLACE FUNCTION safe_trg_call() RETURNS trigger AS $$
BEGIN
    PERFORM pg_advisory_xact_lock(12345);
    -- 작업 수행
    RETURN NEW;
END; $$ LANGUAGE plpgsql;



