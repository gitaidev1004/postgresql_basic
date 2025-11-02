-- create_tables.sql
-- 테이블 생성 스크립트 (PostgreSQL)
-- 데이터베이스: ai_project (사전에 생성되어 있어야 함)
-- 실행: psql -U postgres -d ai_project -f create_tables.sql

CREATE TABLE IF NOT EXISTS customers (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100),
    age INT,
    email VARCHAR(255),
    signup_ts TIMESTAMP DEFAULT NOW(),
    purchase_amount DOUBLE PRECISION
);

CREATE TABLE IF NOT EXISTS products (
    id SERIAL PRIMARY KEY,
    name VARCHAR(200),
    price DOUBLE PRECISION,
    stock INT
);

CREATE TABLE IF NOT EXISTS orders (
    id SERIAL PRIMARY KEY,
    customer_id INT REFERENCES customers(id),
    product_id INT REFERENCES products(id),
    quantity INT,
    order_date TIMESTAMP DEFAULT NOW()
);
