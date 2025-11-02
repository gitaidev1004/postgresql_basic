-- ============================
-- (1) 데이터 입력 (INSERT)
-- ============================

-- ① 기본 INSERT 문
INSERT INTO customers (id, name, city) VALUES (1, '김대철', '서울');

-- ② 다중 행 삽입
INSERT INTO customers (id, name, city)
VALUES (2, '장원', '부산'),
       (3, '김기태', '대전');

-- ③ 서브쿼리 삽입
INSERT INTO backup_customers (id, name, city)
SELECT id, name, city FROM customers WHERE city = '서울';


-- ============================
-- (2) 데이터 수정 (UPDATE)
-- ============================

-- ① 기본 UPDATE 문
UPDATE customers SET city = '인천' WHERE id = 1;

-- ② 다중 컬럼 수정 및 계산식
UPDATE orders SET total = total * 1.1, status = '완료' WHERE order_date < '2025-01-01';


-- ============================
-- (3) 데이터 삭제 (DELETE)
-- ============================

-- ① 조건부 DELETE 문
DELETE FROM customers WHERE city = '부산';

-- ② 전체 삭제 및 TRUNCATE 비교
DELETE FROM customers;
TRUNCATE TABLE customers;


-- ============================
-- (4) 데이터 조회 (SELECT)
-- ============================

-- ① 기본 SELECT 문
SELECT id, name, city FROM products;
SELECT id, name, city FROM customers;

-- ② 조건부 SELECT 문
SELECT * FROM customers WHERE city = '서울';

-- ③ 구간 검색
SELECT * FROM orders WHERE order_date BETWEEN '2025-01-01' AND '2025-01-31';
SELECT * FROM products WHERE price >= 100 AND price < 500;
SELECT * FROM events WHERE event_ts >= '2025-10-01' AND event_ts < '2025-10-02';

-- ④ IN / NOT IN
SELECT * FROM users WHERE region IN ('KR','JP','TW');
SELECT * FROM users WHERE id NOT IN (1,2,3);
SELECT u.* FROM users u WHERE NOT EXISTS (SELECT 1 FROM blocked b WHERE b.user_id = u.id);

-- ⑤ 기타 조건 검색
SELECT * FROM products WHERE name LIKE 'Samsung%';
SELECT * FROM customers WHERE name ILIKE '%kim%';
SELECT * FROM logs WHERE message ~ 'error\\s+[0-9]{3}';
SELECT * FROM users WHERE last_login IS NULL;

-- ⑥ 논리 연산자 조합
SELECT * FROM orders WHERE customer_id = 10 AND status = 'paid' AND amount > 100;
SELECT * FROM items WHERE category = 'A'
UNION
SELECT * FROM items WHERE category = 'B';


-- ============================
-- (5) 테이블 복제 (복사)
-- ============================

-- ① CREATE TABLE AS / SELECT INTO
CREATE TABLE archive_orders AS SELECT * FROM orders WHERE order_date < '2024-01-01';
SELECT * INTO temp_orders FROM orders WHERE order_date >= '2025-01-01';

-- ② CREATE TABLE LIKE
CREATE TABLE backup_users (LIKE users INCLUDING ALL);
INSERT INTO backup_users SELECT * FROM users WHERE created_at < now()-interval '1 year';

-- ③ INSERT INTO ... SELECT
INSERT INTO analytics.orders (id, amount) SELECT id, amount FROM orders WHERE order_date >= '2025-01-01';

-- ④ pg_dump / pg_restore
-- pg_dump -U postgres -t public.users mydb > users.sql
-- psql -U postgres -d otherdb -f users.sql

-- ⑤ Logical Replication / FDW
CREATE PUBLICATION pub FOR TABLE orders;
CREATE SUBSCRIPTION sub CONNECTION 'host=.. dbname=..' PUBLICATION pub;


-- ============================
-- (6) 뷰(View) 생성과 갱신
-- ============================

-- ① CREATE VIEW
CREATE VIEW v_customer_orders AS
SELECT c.id, c.name, o.id AS order_id, o.amount
FROM customers c JOIN orders o ON c.id=o.customer_id;

-- ② CREATE MATERIALIZED VIEW
CREATE MATERIALIZED VIEW mv_top_items AS
SELECT item_id, SUM(amount) AS total FROM sales GROUP BY item_id;
REFRESH MATERIALIZED VIEW CONCURRENTLY mv_top_items;

-- ③ CREATE OR REPLACE VIEW
CREATE OR REPLACE VIEW v_customer_orders AS
SELECT c.id, c.name, COUNT(o.id) AS order_count
FROM customers c LEFT JOIN orders o ON c.id=o.customer_id
GROUP BY c.id, c.name;

-- ④ WITH CHECK OPTION
CREATE VIEW active_users AS SELECT * FROM users WHERE active = true WITH CHECK OPTION;

-- ⑤ 권한 부여
GRANT SELECT ON v_customer_orders TO analytics_role;
