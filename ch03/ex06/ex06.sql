-- =====================================================
-- (1) 스키마 설계 및 DDL
-- =====================================================

-- 회원 테이블
CREATE TABLE members (
  id BIGINT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
  email VARCHAR(255) NOT NULL UNIQUE,
  name VARCHAR(100),
  phone VARCHAR(30),
  profile JSONB,
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);
CREATE INDEX idx_members_email_lower ON members (lower(email));

-- 상품 테이블
CREATE TABLE products (
  id BIGINT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
  sku VARCHAR(50) NOT NULL UNIQUE,
  name TEXT NOT NULL,
  price NUMERIC(12,2) NOT NULL DEFAULT 0.00,
  stock INTEGER NOT NULL DEFAULT 0,
  metadata JSONB,
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);
CREATE INDEX idx_products_name ON products (name);
ALTER TABLE products ADD COLUMN version BIGINT DEFAULT 1;  -- 낙관적 잠금용

-- 주문 테이블
CREATE TABLE orders (
  id BIGINT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
  member_id BIGINT NOT NULL REFERENCES members(id) ON DELETE RESTRICT,
  total_amount NUMERIC(12,2) NOT NULL DEFAULT 0.00,
  status VARCHAR(30) NOT NULL DEFAULT 'pending',
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);
CREATE INDEX idx_orders_member_created ON orders (member_id, created_at DESC);

-- 주문항목 테이블
CREATE TABLE order_items (
  order_id BIGINT NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
  product_id BIGINT NOT NULL REFERENCES products(id),
  unit_price NUMERIC(12,2) NOT NULL,
  qty INTEGER NOT NULL,
  PRIMARY KEY (order_id, product_id)
);

-- 결제 테이블
CREATE TABLE payments (
  id BIGINT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
  order_id BIGINT NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
  amount NUMERIC(12,2) NOT NULL,
  method VARCHAR(50),
  paid_at TIMESTAMP WITH TIME ZONE
);


-- =====================================================
-- (2) 생성(INSERT) 및 조회(SELECT) 실습
-- =====================================================

-- 1) 주문 생성 트랜잭션
BEGIN;
-- orders 삽입
INSERT INTO orders (member_id, total_amount, status)
VALUES (1, 99.90, 'pending')
RETURNING id INTO order_id;

-- order_items 삽입
INSERT INTO order_items (order_id, product_id, unit_price, qty)
VALUES (order_id, 10, 49.95, 2);

-- 재고 차감
UPDATE products SET stock = stock - 2 WHERE id = 10 AND stock >= 2;
COMMIT;

-- 2) 주문 조회: JOIN + 페이징 예제
SELECT o.id, o.status, o.total_amount, m.name AS member_name,
       oi.product_id, p.name AS product_name, oi.qty, oi.unit_price
FROM orders o
JOIN members m ON m.id = o.member_id
JOIN order_items oi ON oi.order_id = o.id
JOIN products p ON p.id = oi.product_id
WHERE o.id = 123;


-- =====================================================
-- (3) 수정(UPDATE) 및 삭제(DELETE) 실습
-- =====================================================

-- 주문 상태 업데이트 (RETURNING)
UPDATE orders
SET status = 'completed', updated_at = now()
WHERE id = 123 AND status = 'pending'
RETURNING id, status;

-- 소프트 삭제: members 테이블에 deleted_at 컬럼 추가 후 처리
ALTER TABLE members ADD COLUMN deleted_at TIMESTAMP WITH TIME ZONE;
UPDATE members SET deleted_at = now() WHERE id = 42;

-- 물리 삭제(청크)
DELETE FROM orders
WHERE created_at < '2023-01-01'
  AND id BETWEEN 1 AND 100000;



-- =====================================================
-- (4) 낙관적 잠금, 트랜잭션, 키셋 페이징
-- =====================================================

-- 낙관적 잠금 예제
UPDATE products
SET stock = stock - 1, version = version + 1
WHERE id = 10 AND version = 5
RETURNING id, version;

-- 키셋 페이징 예제: 최신 주문 이후 다음 20개
SELECT id, created_at, total_amount
FROM orders
WHERE (created_at, id) < ('2025-10-01 12:00:00', 5000)
ORDER BY created_at DESC, id DESC
LIMIT 20;



