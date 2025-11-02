-- =====================================================
-- (1) 인덱스(Index) 실습
-- =====================================================

-- 단일 컬럼 B-tree 인덱스
CREATE INDEX idx_users_email ON users (email);

-- 복합 인덱스 (member_id, created_at DESC)
CREATE INDEX idx_orders_member_created ON orders (member_id, created_at DESC);

-- JSONB 검색용 GIN 인덱스
CREATE INDEX idx_users_profile_gin ON users USING gin (profile);

-- 조건부(부분) 인덱스
CREATE INDEX idx_orders_paid_recent ON orders (created_at)
WHERE status = 'paid';

-- 함수 기반 인덱스(lower(email))
CREATE INDEX idx_users_email_lower ON users (lower(email));

-- 인덱스 사용 확인
EXPLAIN SELECT * FROM users WHERE lower(email) = 'test@example.com';



-- =====================================================
-- (2) 시퀀스(Sequence) 실습
-- =====================================================

-- 시퀀스 생성
CREATE SEQUENCE seq_order
START 1000
INCREMENT 1
CACHE 20;

-- 시퀀스를 사용하여 주문 삽입
INSERT INTO orders (id, member_id, total)
VALUES (nextval('seq_order'), 1, 100.0);

-- 현재 세션의 시퀀스 값 확인
SELECT currval('seq_order');

-- 시퀀스 권한 부여
GRANT USAGE, SELECT ON SEQUENCE seq_order TO app_user;

-- 시퀀스 재설정
ALTER SEQUENCE seq_order RESTART WITH 2000;

-- 기존 최대값으로 동기화
SELECT setval('seq_order', (SELECT MAX(id) FROM orders));



-- =====================================================
-- (3) 뷰(View) 실습
-- =====================================================

-- 일반 뷰 생성: 고객과 주문 조회
CREATE VIEW v_customer_orders AS
SELECT c.id AS customer_id,
       c.name,
       o.id AS order_id,
       o.total,
       o.created_at
FROM customers c
JOIN orders o ON c.id = o.customer_id;

-- 뷰 권한 부여
GRANT SELECT ON v_customer_orders TO analytics_user;

-- 뷰 조회
SELECT * FROM v_customer_orders WHERE total > 100;



-- =====================================================
-- (4) 머티리얼라이즈드 뷰(Materialized View) 실습
-- =====================================================

-- 머티리얼라이즈드 뷰 생성: 월별 매출 합계
CREATE MATERIALIZED VIEW mv_monthly_sales AS
SELECT date_trunc('month', created_at) AS month,
       SUM(total) AS sum_total
FROM orders
GROUP BY date_trunc('month', created_at);

-- 조회용 인덱스 생성
CREATE INDEX idx_mv_monthly_sales_month ON mv_monthly_sales (month);

-- 머티리얼라이즈드 뷰 조회
SELECT * FROM mv_monthly_sales ORDER BY month;

-- 동시성 갱신: 읽기 중단 최소화
REFRESH MATERIALIZED VIEW CONCURRENTLY mv_monthly_sales;



