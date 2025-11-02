CREATE TABLE public.customers (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    city VARCHAR(100),
    email VARCHAR(255) UNIQUE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

INSERT INTO customers (id, name, city) VALUES (1, '김대철', '서울');

INSERT INTO customers (id, name, city)
VALUES (2, '장원', '부산'),
       (3, '김기태', '대전'),
	   (4, '김경희', '강릉'),
       (5, '박령점', '광주');
	   
SELECT id, name, city FROM customers WHERE city = '서울';

select * from customers;

UPDATE customers SET city = '인천' WHERE id = 1;


drop table public.orders cascade;

CREATE TABLE public.orders (
    id BIGSERIAL PRIMARY KEY,
    customer_id BIGINT REFERENCES public.customers(id) ON DELETE CASCADE,
    order_date DATE NOT NULL DEFAULT CURRENT_DATE,
    amount NUMERIC(12,2) NOT NULL CHECK (amount >= 0),
    status VARCHAR(30) DEFAULT 'pending'
);

ALTER TABLE public.orders ADD COLUMN total NUMERIC(12,2);

INSERT INTO public.orders (customer_id, order_date, amount, total, status)
VALUES (1, '2024-11-10', 500, 100000, '대기'),
(2, '2024-12-25', 500, 250000, '대기'), (3, '2025-01-05', 500, 300000, '대기'),
(4, '2023-10-15', 500, 50000,  '대기'), (5, '2024-09-01', 500, 120000, '대기'),
(1, '2024-05-22', 500, 80000,  '대기'), (2, '2025-02-10', 500, 150000, '대기'),
(3, '2024-03-03', 500, 95000,  '대기'); 

select * from orders;

UPDATE orders SET total = total * 1.1, status = '완료' WHERE order_date < '2025-01-01';

select * from customers;

DELETE FROM customers WHERE city = '부산';

DELETE FROM customers;



CREATE TABLE public.products (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    price NUMERIC(10,2) NOT NULL,
    category VARCHAR(50),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

INSERT INTO public.products (name, price, category)
VALUES ('Samsung Galaxy S24', 1200000, '스마트폰'),
('Apple iPhone 15', 1400000, '스마트폰'), ('LG OLED TV 65인치', 2500000, '가전'),
('Dyson 무선청소기', 850000, '가전'), ('Logitech MX Master 3S', 130000, '주변기기'),
('ASUS Zenbook 14', 1600000, '노트북'), ('Dell XPS 13', 1550000, '노트북'),
('Samsung QLED TV 55인치', 1800000, '가전');


-- 아이템 테이블
CREATE TABLE public.items (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100),
    category VARCHAR(50)
);

INSERT INTO public.items (name, category)
VALUES ('ItemA', 'A'), ('ItemB', 'B'),
('ItemC', 'C'), ('ItemD', 'A'),
('ItemE', 'B'), ('ItemF', 'D');

-- 판매 테이블
CREATE TABLE public.sales (
    id BIGSERIAL PRIMARY KEY,
    item_id BIGINT REFERENCES public.products(id) ON DELETE SET NULL,
    amount NUMERIC(12,2) NOT NULL,
    sale_date DATE DEFAULT CURRENT_DATE
);

INSERT INTO public.sales (item_id, amount)
VALUES
(1, 100000), (1, 150000), (2, 250000),
(2, 300000), (3, 200000), (3, 220000),
(4, 180000), (5, 50000);

select * from sales;

-- 회원 테이블
CREATE TABLE public.members (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(100),
    email VARCHAR(200),
    active BOOLEAN DEFAULT true,
    last_login TIMESTAMP
);

INSERT INTO public.members (name, email, active, last_login)
VALUES ('김현수', 'hskim@example.com', true, '2025-10-01'),
('이서연', 'seoyeon@example.com', false, NULL),
('박찬호', 'chanho@example.com', true, '2025-09-20'),
('John Doe', 'john@example.com', true, '2025-09-10'),
('Jane Doe', 'jane@example.com', false, NULL);

-- 이벤트 테이블
CREATE TABLE public.events (
    id BIGSERIAL PRIMARY KEY,
    event_name VARCHAR(100),
    event_ts TIMESTAMP WITH TIME ZONE DEFAULT now()
);

INSERT INTO public.events (event_name, event_ts) VALUES
('로그인 성공',      '2025-10-01 00:15:22+09'),
('상품 조회',        '2025-10-01 09:20:11+09'),
('장바구니 추가',    '2025-10-01 13:45:00+09'),
('결제 완료',        '2025-10-01 18:22:37+09'),
('로그아웃',         '2025-10-01 23:59:59+09'),
('회원가입',         '2025-09-30 22:10:00+09'),
('비밀번호 변경',    '2025-09-25 08:15:00+09'),
('리뷰 작성',        '2025-10-02 00:01:05+09'),
('쿠폰 다운로드',    '2025-10-03 14:00:00+09'),
('회원 탈퇴',        '2025-10-05 09:25:45+09');

CREATE TABLE public.logs (
    id BIGSERIAL PRIMARY KEY,
    message TEXT,
    created_at TIMESTAMP DEFAULT now()
);

INSERT INTO public.logs (message, created_at) VALUES
('System error 404: Not Found',       '2025-10-01 10:15:00'),
('Critical error 500: Internal Server Error', '2025-10-01 10:16:00'),
('User session error 403: Forbidden', '2025-10-01 10:17:00'),
('Database connection error 504: Gateway Timeout', '2025-10-01 10:18:00'),
('Info: Service started successfully', '2025-10-01 09:00:00'),
('Warning: Disk space low',            '2025-10-01 09:30:00'),
('Debug: Checking configuration',      '2025-10-01 09:45:00'),
('Trace: Request received',            '2025-10-01 09:50:00'),
('Authentication failed',              '2025-10-01 11:00:00'),
('Backup completed successfully',      '2025-10-01 12:00:00');

SELECT id, name FROM products;
SELECT id, name, city FROM customers;

SELECT * FROM customers WHERE city = '서울';

SELECT * FROM orders WHERE order_date BETWEEN '2025-01-01' AND '2025-01-31';

SELECT * FROM products;

SELECT * FROM products WHERE price >= 1000000 AND price < 2000000;

SELECT * FROM events;

SELECT * FROM events WHERE event_ts >= '2025-10-01' AND event_ts < '2025-10-02';


ALTER TABLE users ADD COLUMN region VARCHAR(10);
UPDATE users SET region='KR' WHERE id=1;
UPDATE users SET region='CN' WHERE id=2;
UPDATE users SET region='JP' WHERE id=3;
UPDATE users SET region='US' WHERE id=4;
UPDATE users SET region='TW' WHERE id=5;
UPDATE users SET region='FR' WHERE id=6;

select * from users;

SELECT * FROM users WHERE region IN ('KR','JP','TW');

SELECT * FROM users WHERE id NOT IN (1,2,3);

SELECT u.* FROM users u WHERE NOT EXISTS (SELECT 1 FROM blocked b WHERE b.user_id = u.id);


-- LIKE의 사용 예
SELECT * FROM products WHERE name LIKE 'Samsung%';

-- ILIKE의 사용 예
SELECT * FROM customers WHERE name ILIKE '%기%';

-- 정규표현식 사용 예
SELECT * FROM logs WHERE message ~ E'error\\s+[0-9]{3}';

-- NULL 검사 사용 예
SELECT * FROM users WHERE region IS NULL;

SELECT * FROM orders;

SELECT * FROM orders WHERE customer_id = 2 AND status = '대기' AND amount > 100;
-- OR -> UNION 예시
SELECT * FROM items WHERE category = 'A' 
UNION
SELECT * FROM items WHERE category = 'B';


SELECT * FROM orders WHERE order_date < '2024-01-01';

-- 테이블 복제
CREATE TABLE archive_orders AS SELECT * FROM orders WHERE order_date < '2024-01-01';

select * from archive_orders;

SELECT * INTO temp_orders FROM orders WHERE order_date >= '2025-01-01';

select * from temp_orders;

drop table backup_users;

select * from users;

CREATE TABLE backup_users (LIKE users INCLUDING ALL);
INSERT INTO backup_users OVERRIDING SYSTEM VALUE SELECT * FROM users;

select * from backup_users;


-- 분석용 orders 테이블 (데이터 복사 목적)
CREATE TABLE analytics_orders (
    id BIGINT,
    amount NUMERIC(12,2)
);

INSERT INTO analytics_orders (id, amount) SELECT id, amount FROM orders WHERE order_date >= '2025-01-01';

select * from analytics_orders;

-- 뷰 생성
CREATE VIEW v_customer_orders AS
SELECT c.id, c.name, o.id AS order_id, o.amount FROM customers c JOIN orders o ON c.id=o.customer_id;

select * from v_customer_orders;

CREATE MATERIALIZED VIEW mv_top_items AS
SELECT item_id, SUM(amount) AS total FROM sales GROUP BY item_id;
REFRESH MATERIALIZED VIEW CONCURRENTLY mv_top_items;

select * from mv_top_items;

CREATE OR REPLACE VIEW v_customer_orders2 AS 
SELECT c.id, c.name, COUNT(o.id) AS order_count FROM customers c LEFT JOIN orders o ON c.id=o.customer_id GROUP BY c.id, c.name;

select * from v_customer_orders2;


ALTER TABLE users ADD COLUMN active BOOLEAN DEFAULT false;
UPDATE users SET active = true WHERE id < 4;
CREATE VIEW active_users AS SELECT * FROM users WHERE active = true WITH CHECK OPTION;

select * from active_users;

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'analytics_role') THEN
    CREATE ROLE analytics_role;
  END IF;
END
$$;



GRANT SELECT ON v_customer_orders2 TO analytics_role;
