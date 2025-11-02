-- DDL 예제: 테이블/시퀀스/인덱스 생성 및 변경

CREATE TABLE public.users (
  id BIGINT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
  email VARCHAR(255) NOT NULL UNIQUE,
  name VARCHAR(100),
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

CREATE INDEX idx_users_email ON public.users (email);

CREATE SEQUENCE seq_order START 1000;

CREATE TABLE orders (
  id BIGINT PRIMARY KEY DEFAULT nextval('seq_order'),
  member_id BIGINT,
  total NUMERIC(12,2)
);

ALTER TABLE users ADD COLUMN phone VARCHAR(20);
ALTER TABLE users ALTER COLUMN phone TYPE VARCHAR(30);

DROP TABLE IF EXISTS old_table CASCADE;

ALTER TABLE users RENAME TO app_users;
ALTER INDEX idx_users_email RENAME TO idx_app_users_email;

SELECT refobjid::regclass AS dependent, objid::regclass AS object
FROM pg_depend WHERE refobjid = 'public.app_users'::regclass;
