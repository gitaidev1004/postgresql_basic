-- 006_transactional_order_example.sql
-- 주문 생성 트랜잭션 예시 (애플리케이션에서 동일 로직을 구현)
-- 1) 신규 주문 생성, 2) order_item 삽입, 3) 재고 차감, 4) 총액 계산, 5) 커밋


BEGIN;


-- 가정: member_id = 1, 상품을 두 개 주문
INSERT INTO orders (member_id, status, created_at) VALUES (1, 'pending', now()) RETURNING order_id;
-- 위의 반환값을 p_order_id로 사용. p_order_id 예시: 100


-- 예시를 위해 p_order_id 를 (응용에서 바인딩) 사용한다고 가정
-- 아래는 psuedo-SQL: 실제로는 애플리케이션에서 order_id를 받아와 바인딩


-- INSERT INTO order_item (order_id, product_id, qty, price) VALUES (p_order_id, 1, 2, 19.90);
-- PERFORM fn_decrease_stock(1, 2);
-- INSERT INTO order_item (order_id, product_id, qty, price) VALUES (p_order_id, 3, 1, 9.99);
-- PERFORM fn_decrease_stock(3, 1);


-- 총액 재계산 호출
-- SELECT fn_recalculate_order_total(p_order_id);


COMMIT;


-- 실제 운영에서는 위의 모든 단계를 DB 트랜잭션(Serializable 또는 Repeatable Read) 내에서 처리하고,
-- 재고 감소시 product 테이블의 FOR UPDATE를 이용해 동시성 문제를 제어해야 합니다.