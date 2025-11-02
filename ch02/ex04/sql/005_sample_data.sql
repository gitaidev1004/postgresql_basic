-- 005_sample_data.sql
-- 테스트 데이터 삽입


-- 회원
INSERT INTO member (email, name) VALUES
('alice@example.com', 'Alice'),
('bob@example.com', 'Bob'),
('carol@example.com', 'Carol')
ON CONFLICT (email) DO NOTHING;


-- 상품
INSERT INTO product (sku, name, price, stock) VALUES
('SKU-1001', 'Widget A', 19.90, 100),
('SKU-1002', 'Widget B', 29.90, 50),
('SKU-1003', 'Gadget C', 9.99, 200)
ON CONFLICT (sku) DO NOTHING;


-- 기본 주문(트랜잭션 예시는 별도 파일 참조)