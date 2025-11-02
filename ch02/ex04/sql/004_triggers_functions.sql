-- 004_triggers_functions.sql
-- 총액 자동 계산 함수 / 주문 생성 시 재고 차감 로직(트리거는 예시로 단, 복잡로직은 앱에서 처리 권장)


-- 1) 주문 총액 재계산 함수
CREATE OR REPLACE FUNCTION fn_recalculate_order_total(p_order_id BIGINT)
RETURNS NUMERIC AS $$
DECLARE
v_total NUMERIC(14,2);
BEGIN
SELECT COALESCE(SUM(qty * price), 0) INTO v_total
FROM order_item
WHERE order_id = p_order_id;


UPDATE orders SET total_amount = v_total, updated_at = now() WHERE order_id = p_order_id;


RETURN v_total;
END;
$$ LANGUAGE plpgsql;


-- 2) 주문 아이템 변경 시 총액 재계산 트리거
CREATE OR REPLACE FUNCTION trg_orderitem_after_change()
RETURNS trigger AS $$
BEGIN
PERFORM fn_recalculate_order_total(NEW.order_id);
RETURN NEW;
END;
$$ LANGUAGE plpgsql;


DROP TRIGGER IF EXISTS orderitem_after_ins_upd ON order_item;
CREATE TRIGGER orderitem_after_ins_upd
AFTER INSERT OR UPDATE OR DELETE ON order_item
FOR EACH ROW
EXECUTE FUNCTION trg_orderitem_after_change();


-- 3) 주문 생성/아이템 추가 시 재고 검사 및 감소용 함수(단순 예시)
CREATE OR REPLACE FUNCTION fn_decrease_stock(p_product_id BIGINT, p_qty INTEGER)
RETURNS VOID AS $$
DECLARE
v_stock INTEGER;
BEGIN
SELECT stock INTO v_stock FROM product WHERE product_id = p_product_id FOR UPDATE;
IF v_stock IS NULL THEN
RAISE EXCEPTION 'Product % not found', p_product_id;
END IF;
IF v_stock < p_qty THEN
RAISE EXCEPTION 'Insufficient stock for product %: have %, need %', p_product_id, v_stock, p_qty;
END IF;
UPDATE product SET stock = stock - p_qty WHERE product_id = p_product_id;
INSERT INTO product_stock_audit (product_id, delta, reason, created_at) VALUES (p_product_id, -p_qty, 'order consumption', now());
END;
$$ LANGUAGE plpgsql;


-- 주의: 이 함수는 트리거로 자동호출하기보다 애플리케이션 트랜잭션 안에서 호출하는 것을 권장.