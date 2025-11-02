-- 3.3 데이터 검색 실습 (SELECT, WHERE, ORDER BY, GROUP BY, HAVING 등)
-- (1) 기본 선택과 행 필터링

-- ① 기본 SELECT + WHERE
SELECT id, name, email FROM customers WHERE id = 123;

-- ② 패턴·집합·NULL 처리
SELECT id, name FROM customers WHERE email ILIKE '%@example.com'
  AND status IN ('active','pending')
  AND last_login IS NOT NULL;

-- ③ DISTINCT — 중복 제거 검색
SELECT DISTINCT city FROM customers;
SELECT DISTINCT status FROM orders;

-- ④ 컬럼의 알리아스(Alias)
SELECT id AS 고객번호, name AS 고객명, city AS 거주지 FROM customers;
SELECT c.name, o.total FROM customers AS c JOIN orders AS o ON c.id = o.customer_id;

-- ⑤ 복수 테이블 연관 검색
SELECT c.name, o.total, o.order_date FROM customers c, orders o WHERE c.id = o.customer_id;
SELECT c.name, o.total FROM customers c JOIN orders o ON c.id = o.customer_id;

-- (2) 정렬과 페이징

-- ① ORDER BY 기본 및 다중 정렬
SELECT id, name, created_at FROM orders WHERE status = 'paid'
ORDER BY created_at DESC, id DESC LIMIT 50;

-- ② 페이징
SELECT id, title FROM posts ORDER BY created_at DESC LIMIT 20 OFFSET 10000;
SELECT id, title FROM posts WHERE created_at < '2025-10-01 12:00:00' ORDER BY created_at DESC LIMIT 20;

-- (3) 집계와 그룹화

-- ① GROUP BY와 집계함수
SELECT customer_id, COUNT(*) AS orders_count, SUM(total_amount) AS total_spent
FROM orders WHERE created_at >= '2025-01-01'
GROUP BY customer_id ORDER BY total_spent DESC LIMIT 10;

-- ② HAVING을 사용한 그룹 필터링
SELECT customer_id, COUNT(*) AS cnt, SUM(total_amount) AS total
FROM orders WHERE created_at >= '2025-01-01'
GROUP BY customer_id HAVING COUNT(*) >= 5 ORDER BY total DESC;

-- (4) 고급 검색

-- ① NULL 관련 주의 및 DISTINCT
SELECT DISTINCT city FROM customers WHERE last_login IS NOT NULL;

-- ② 실행계획 분석(EXPLAIN ANALYZE)
EXPLAIN ANALYZE SELECT id, name FROM customers WHERE email = 'a@example.com';
CREATE INDEX idx_customers_email ON customers(email);

-- (5) 주요 함수 예시

-- 문자열 함수
SELECT lower(name), upper(name), substring(name from 1 for 3), trim(both ' ' from name), length(name)
FROM customers;

-- 숫자 함수
SELECT abs(balance), ceil(balance), floor(balance), round(balance, 2), sqrt(balance)
FROM accounts;

-- 날짜 함수
SELECT now(), current_date, extract(year from now()), age(now(), created_at)
FROM orders;

-- 집계 함수
SELECT COUNT(*), SUM(total_amount), AVG(total_amount), MIN(total_amount), MAX(total_amount)
FROM orders;

-- 윈도우 함수
SELECT customer_id, total_amount,
  RANK() OVER (PARTITION BY region ORDER BY total_amount DESC) AS rank_in_region
FROM orders;

-- 형 변환 및 기타 함수
SELECT CAST(balance AS numeric(10,2)), coalesce(phone, 'N/A'), greatest(total_amount, 0), least(discount, 100)
FROM customers;
