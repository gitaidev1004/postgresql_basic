-- 2.2 데이터 정의어(DDL) 실습
-- ============================================
-- 본 파일은 PostgreSQL의 데이터 정의어(DDL) 실습용 명령어 및 SQL 예제를 포함함
-- 데이터베이스 생성, 스키마 관리, 테이블 설계 및 제약조건, 파티셔닝 실습 포함
-- ============================================


------------------------------------------------
-- (1) 데이터베이스 생성 기본과 옵션
------------------------------------------------

-- 기본 데이터베이스 생성
CREATE DATABASE newdb WITH
  OWNER = postgres 
  ENCODING = 'UTF8'
  LC_COLLATE = 'ko_KR.UTF-8'
  LC_CTYPE = 'ko_KR.UTF-8'
  TEMPLATE = template0;

-- 데이터베이스 생성 확인
\l

-- 테이블스페이스 지정 예시
-- (fast_ssd 테이블스페이스는 사전에 CREATE TABLESPACE로 생성되어 있어야 함)
CREATE DATABASE analytics
  OWNER = analytics_owner
  TABLESPACE = fast_ssd;

-- 권한 부여 예시
GRANT ALL ON DATABASE analytics TO some_role;

-- 데이터베이스 접속
\c newdb;


------------------------------------------------
-- (2) 스키마 생성과 네임스페이스 관리
------------------------------------------------

-- 스키마 생성 및 권한 관리
CREATE SCHEMA app AUTHORIZATION app_owner;

-- 스키마 접근 및 생성 권한 부여
GRANT USAGE ON SCHEMA app TO app_user;
GRANT CREATE ON SCHEMA app TO app_user;

-- search_path 설정 (세션 단위)
SET search_path TO app, public;

-- 스키마 삭제 (CASCADE는 모든 하위 객체 삭제 주의)
DROP SCHEMA old_app CASCADE;

-- 안전 절차: 삭제 전 백업
-- pg_dump -n old_app > old_app_schema_backup.sql


------------------------------------------------
-- (3) 테이블 생성 및 제약조건 설정
------------------------------------------------

-- 기본 테이블 생성 예
CREATE TABLE public.users (
  id BIGINT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
  username VARCHAR(50) NOT NULL UNIQUE,
  email VARCHAR(255) NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  profile JSONB
);

-- CHECK 제약 추가
ALTER TABLE public.users
ADD CONSTRAINT chk_username_len CHECK (char_length(username) >= 3);

-- COMMENT 문서화 예시
COMMENT ON TABLE public.users IS '사용자 계정 정보 테이블';
COMMENT ON COLUMN public.users.username IS '사용자 로그인 ID';
COMMENT ON COLUMN public.users.email IS '사용자 이메일 주소';

-- 인덱스 생성 (UNIQUE 인덱스는 자동 생성됨)
CREATE INDEX idx_users_email ON public.users (email);


------------------------------------------------
-- (4) 고급 테이블 옵션 및 파티셔닝
------------------------------------------------

-- RANGE 파티셔닝 예시
CREATE TABLE metrics (
  time TIMESTAMP WITH TIME ZONE NOT NULL,
  host TEXT NOT NULL,
  value DOUBLE PRECISION
) PARTITION BY RANGE (time);

-- 파티션 생성 (월 단위)
CREATE TABLE metrics_2025_01 PARTITION OF metrics
  FOR VALUES FROM ('2025-01-01') TO ('2025-02-01');

CREATE TABLE metrics_2025_02 PARTITION OF metrics
  FOR VALUES FROM ('2025-02-01') TO ('2025-03-01');

-- 파티션 확인
\d+ metrics

-- UNLOGGED 테이블 생성 (로그 비기록: 주의)
CREATE UNLOGGED TABLE temp_events (
  id SERIAL,
  payload JSONB
);

-- 임시 테이블 (TEMP): 세션 종료 시 자동 삭제
CREATE TEMP TABLE temp_session_data (
  session_id UUID PRIMARY KEY,
  data JSONB
);

-- 스토리지 파라미터 예시 (FILLFACTOR)
CREATE TABLE heavy_table (
  id SERIAL PRIMARY KEY,
  description TEXT
) WITH (FILLFACTOR = 80);

-- TABLESPACE 지정 예시
CREATE TABLE log_data (
  log_id BIGSERIAL PRIMARY KEY,
  event_time TIMESTAMPTZ DEFAULT now(),
  details TEXT
) TABLESPACE fast_ssd;


------------------------------------------------
-- (5) 요약
------------------------------------------------
-- CREATE DATABASE : 인코딩, 로케일, 템플릿, 테이블스페이스, 소유자 지정 가능
-- CREATE SCHEMA   : 네임스페이스 및 권한 구조 분리
-- CREATE TABLE    : 데이터 타입, 제약조건, 인덱스, 스토리지 파라미터 설정
-- PARTITION TABLE : 대용량 데이터 관리 효율화 (RANGE/LIST/HASH)
-- UNLOGGED/TEMP   : 트랜잭션 로그 비활성화 또는 세션 한정 데이터 저장
-- ============================================
-- END OF FILE
