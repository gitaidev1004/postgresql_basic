-- DCL 예제: 역할 생성 및 권한 관리

CREATE ROLE app_reader NOINHERIT LOGIN PASSWORD 'rpass';
GRANT CONNECT ON DATABASE shop TO app_reader;
GRANT USAGE ON SCHEMA public TO app_reader;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO app_reader;

REVOKE INSERT ON TABLE orders FROM app_reader;
