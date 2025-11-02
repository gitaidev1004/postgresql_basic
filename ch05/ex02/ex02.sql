
-- ======================================================
-- 1. 사용자 및 역할(Role) 생성과 관리
-- ======================================================

-- 1-1. 역할 생성 및 속성 지정
-- 로그인 가능, 데이터베이스 생성 가능, 관리자 권한 제한
CREATE ROLE dev_user LOGIN PASSWORD 'pg1234'
  CREATEDB NOSUPERUSER NOCREATEROLE;

-- 1-2. 역할 속성 변경
-- 비밀번호 변경
ALTER ROLE dev_user WITH PASSWORD 'securepass';

-- 1-3. 역할 삭제
-- DROP ROLE dev_user; -- 주석 처리, 실제 삭제 전 소유 객체 확인 필요
-- REASSIGN OWNED BY dev_user TO postgres;
-- DROP OWNED BY dev_user;


-- ======================================================
-- 2. 권한 부여(GRANT) 및 회수(REVOKE)
-- ======================================================

-- 2-1. 권한 부여 예시
-- 테이블 단위 권한 부여
GRANT SELECT, INSERT ON TABLE customers TO dev_user;

-- 데이터베이스 전체 권한 부여
CREATE ROLE dev_admin LOGIN PASSWORD 'admin123';
GRANT ALL PRIVILEGES ON DATABASE salesdb TO dev_admin;

-- 2-2. 권한 회수 예시
-- 테이블 단위 권한 회수
REVOKE INSERT ON TABLE customers FROM dev_user;

-- 데이터베이스 전체 권한 회수
REVOKE ALL PRIVILEGES ON DATABASE salesdb FROM dev_admin;


-- ======================================================
-- 3. 보안 정책 및 비밀번호 관리 강화
-- ======================================================

-- 3-1. 비밀번호 암호화 설정
ALTER SYSTEM SET password_encryption = 'scram-sha-256';
-- 서버 재시작 후 적용: pg_ctl restart -D "C:\Program Files\PostgreSQL\18\data"

-- 3-2. 계정 만료일 지정
ALTER ROLE dev_user VALID UNTIL '2025-12-31';

-- 3-3. 역할 기반 접근 제어(RBAC) 예시
-- 읽기 전용 분석가 역할 생성
CREATE ROLE analyst NOLOGIN;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO analyst;

-- 그룹/팀 단위 상속
CREATE ROLE data_team NOLOGIN;
GRANT analyst TO data_team;

-- 그룹 소속 사용자에게 상속 적용 예시
CREATE ROLE alice LOGIN PASSWORD 'alice123';
GRANT data_team TO alice;


-- ======================================================
-- 4. 권한/역할 확인 쿼리
-- ======================================================

-- 현재 사용자/역할 목록
\du

-- 특정 테이블 권한 확인
\z customers

-- 데이터베이스 권한 확인
SELECT datname, datdba, has_database_privilege('alice', datname) AS can_access
FROM pg_database;

-- 역할 상속 구조 확인
SELECT rolname, rolcanlogin, rolinherit, rolcreaterole, rolcreatedb, rolsuper
FROM pg_roles;

