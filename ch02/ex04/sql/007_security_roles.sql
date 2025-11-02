-- 007_security_roles.sql
-- PostgreSQL 보안/권한(roles) 설정 예시
-- 주의: 운영환경에서는 최소 권한 원칙(Principle of Least Privilege)을 따르세요.

-- 1) 슈퍼유저용(관리자) 역할 (예시)
-- CREATE ROLE admin ROLE WITH LOGIN PASSWORD 'secure_admin_password';
-- 운영에서는 비밀번호를 파일/시크릿 매니저로 관리하세요.

-- 2) 애플리케이션 전용 역할 (쓰기/읽기)
CREATE ROLE app_role NOINHERIT;
ALTER ROLE app_role SET search_path = shop, public;

-- 3) 읽기 전용 역할
CREATE ROLE readonly_role NOINHERIT;

-- 4) 백업 전용 역할 (덤프 수행 권한에 충분)
CREATE ROLE backup_role NOINHERIT;

-- 5) 권한 부여: 스키마 소유자(옵션)
-- 스키마를 소유할 전용 역할을 만들고 소유권 이전 가능
CREATE ROLE shop_owner NOINHERIT;
GRANT shop_owner TO admin; -- admin이 shop_owner 권한을 상속받게 함

-- 6) 테이블/객체에 대한 권한 설정 예시
-- (a) 애플리케이션 역할: INSERT/UPDATE/DELETE/SELECT 필요
GRANT USAGE ON SCHEMA shop TO app_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA shop TO app_role;
GRANT EXECUTE ON ALL FUNCTIONS IN SCHEMA shop TO app_role;
-- 향후 생성되는 객체에 대한 권한 자동 부여
ALTER DEFAULT PRIVILEGES FOR ROLE shop_owner IN SCHEMA shop
  GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO app_role;
ALTER DEFAULT PRIVILEGES FOR ROLE shop_owner IN SCHEMA shop
  GRANT EXECUTE ON FUNCTIONS TO app_role;

-- (b) 읽기 전용 역할
GRANT USAGE ON SCHEMA shop TO readonly_role;
GRANT SELECT ON ALL TABLES IN SCHEMA shop TO readonly_role;
ALTER DEFAULT PRIVILEGES FOR ROLE shop_owner IN SCHEMA shop
  GRANT SELECT ON TABLES TO readonly_role;

-- (c) 백업 역할: 보통 DB 전체 덤프를 수행하므로 개별 권한보다 계정 접근으로 관리
-- 만약 특정 DB 액세스만 원하면 CONNECT 권한을 부여
GRANT CONNECT ON DATABASE your_database_name TO backup_role;

-- 7) 역할에 로그인 계정 연결(사용자 생성 및 역할 부여)
-- 애플리케이션 사용자는 로그인 계정 생성 후 app_role을 할당
CREATE ROLE app_user LOGIN PASSWORD 'app_user_password';
GRANT app_role TO app_user;

-- 백업을 수행할 사용자
CREATE ROLE pg_backup LOGIN PASSWORD 'backup_password';
GRANT backup_role TO pg_backup;

-- 8) 예외 및 세부 권한: 민감 테이블 별도 관리
-- 예: 감사 로그(audit)에 대해 애플리케이션 쓰기 권한 비허용
REVOKE INSERT, UPDATE, DELETE ON TABLE shop.audit_log FROM app_role;

-- 9) 권한 검증 쿼리 (관리자가 실행)
-- 현재 역할 권한 보기
-- \du+
-- 스키마별 권한 확인 (SQL)
SELECT nspname, grantee, privilege_type
FROM information_schema.role_table_grants
WHERE table_schema = 'shop'
ORDER BY nspname, grantee;

-- 10) 권한 변경 주의사항
-- - production에서는 비밀번호를 평문으로 SQL에 박지 마세요.
-- - 외부 접근(보안그룹/방화벽)과 DB 인증 방법을 함께 설계하세요.
