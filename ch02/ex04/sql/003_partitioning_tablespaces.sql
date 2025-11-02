-- 003_partitioning_tablespaces.sql
-- 테이블스페이스 및 월 단위 파티셔닝 예시(운영환경에서 디스크 경로 조정 필요)


-- 테이블스페이스 생성(서버 OS에 디렉토리 존재해야 함)
-- sudo mkdir -p /mnt/fast_ssd/pg_tblspc/fast
-- sudo chown postgres:postgres /mnt/fast_ssd/pg_tblspc/fast
-- (아래 명령은 슈퍼유저로 실행)
-- CREATE TABLESPACE fast_ssd LOCATION '/mnt/fast_ssd/pg_tblspc/fast';


-- 파티셔닝을 적용한 orders 테이블(예시 재정의)
DROP TABLE IF EXISTS orders CASCADE;


CREATE TABLE orders (
order_id BIGINT PRIMARY KEY,
member_id BIGINT NOT NULL,
status VARCHAR(50) NOT NULL DEFAULT 'pending',
total_amount NUMERIC(14,2) NOT NULL DEFAULT 0 CHECK (total_amount >= 0),
created_at TIMESTAMP WITH TIME ZONE NOT NULL
) PARTITION BY RANGE (created_at);


-- 월별 파티션 예시(2025-10)
CREATE TABLE IF NOT EXISTS orders_2025_10 PARTITION OF orders
FOR VALUES FROM ('2025-10-01') TO ('2025-11-01');


-- 파티션에 인덱스 생성 가능
CREATE INDEX IF NOT EXISTS idx_orders_2025_10_member ON orders_2025_10 (member_id);