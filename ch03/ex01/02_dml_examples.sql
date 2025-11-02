-- DML 예제: 데이터 추가, 수정, 삭제, 대량 처리

INSERT INTO app_users (email, name) VALUES ('kim@example.com', 'kim');

INSERT INTO orders (member_id, total) VALUES (1, 120.50) RETURNING id, total;

COPY app_users (email, name, created_at) FROM '/ch03/users.csv' CSV HEADER;

INSERT INTO products (sku, name, price) VALUES
('SKU1','P1',9.99), ('SKU2','P2',19.9), ('SKU3','P3',5.0);

UPDATE products SET price = price * 1.05 WHERE category = 'books';

DELETE FROM orders WHERE created_at < '2024-01-01' AND id BETWEEN 1 AND 100000;

ALTER TABLE metrics DETACH PARTITION metrics_2023_01;
DROP TABLE metrics_2023_01;
