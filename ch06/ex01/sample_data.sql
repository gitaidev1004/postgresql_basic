-- sample_data.sql
-- 샘플 데이터 삽입
-- 실행: psql -U postgres -d ai_project -f sample_data.sql

INSERT INTO customers (name, age, email, purchase_amount) VALUES
('Alice', 29, 'alice@example.com', 300.5),
('Bob', 41, 'bob@example.com', 150.2),
('Charlie', 35, 'charlie@example.com', 420.7);
('장원', 29, 'jang@example.com', 300.5),
('김대철', 41, 'choel@example.com', 150.2),
('김기태', 35, 'kim@example.com', 420.7),
('김경희', 44, 'hee@example.com', 108.5),
('유순복', 32, 'you@example.com', 340.6),
('송미선', 38, 'song@example.com', 370.1),
('이초연', 40, 'lee@example.com', 164.8),
('함창훈', 34, 'ham@example.com', 407.5),
('박령점', 28, 'park@example.com', 282.4);

INSERT INTO products (name, price, stock) VALUES
('Widget A', 19.99, 100),
('Widget B', 49.95, 50),
('Gadget X', 199.99, 20);

INSERT INTO orders (customer_id, product_id, quantity) VALUES
(1, 1, 2),
(2, 3, 1),
(3, 2, 5);
