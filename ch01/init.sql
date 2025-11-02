-- 1️⃣ test1 데이터베이스가 이미 존재한다면 삭제
DROP DATABASE IF EXISTS test1;

-- 2️⃣ test1 데이터베이스 생성
CREATE DATABASE test1;

-- 3️⃣ test1 데이터베이스 선택
\connect test1

-- 4️⃣ users 테이블 생성
DROP TABLE IF EXISTS users;
CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 5️⃣ 더미 데이터 추가
INSERT INTO users (name, email) VALUES
('Kim', 'kim@example.com'),
('Lee', 'lee@example.com'),
('Park', 'park@example.com');

-- 6️⃣ PostgreSQL 버전 출력
SELECT version();

-- 7️⃣ users 테이블 검색
SELECT id, name FROM users;