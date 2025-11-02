-- 002_indexes_and_views.sql
-- 조회 패턴을 고려한 인덱스 및 보조 뷰


-- 인덱스 예시
CREATE INDEX IF NOT EXISTS idx_member_email ON member (email);
CREATE INDEX IF NOT EXISTS idx_product_sku ON product (sku);
CREATE INDEX IF NOT EXISTS idx_orders_member_created_at ON orders (member_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_payment_order_paidat ON payment (order_id, paid_at DESC);


-- JSONB 필드에 대한 GIN 인덱스(필요 시)
CREATE INDEX IF NOT EXISTS idx_product_metadata_gin ON product USING GIN (metadata);


-- 부분 인덱스 예: 결제가 완료된 주문 빠른 조회
CREATE INDEX IF NOT EXISTS idx_orders_paid_partial ON orders (order_id) WHERE status = 'paid';


-- 뷰: 회원의 최근 주문 요약
CREATE OR REPLACE VIEW vw_member_recent_orders AS
SELECT m.member_id, m.email, o.order_id, o.status, o.total_amount, o.created_at
FROM member m
JOIN orders o ON o.member_id = m.member_id
WHERE o.created_at > now() - interval '30 days';