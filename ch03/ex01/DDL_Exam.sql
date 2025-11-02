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

ALTER TABLE orders ADD COLUMN created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now();

CREATE TABLE old_table (
  id BIGINT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
  member_id BIGINT,
  total NUMERIC(12,2)
);

DROP TABLE IF EXISTS old_table CASCADE;

ALTER TABLE users RENAME TO app_users;

ALTER INDEX idx_users_email RENAME TO idx_app_users_email;

SELECT refobjid::regclass as dependent, objid::regclass as object
FROM pg_depend WHERE refobjid = 'public.app_users'::regclass;

ALTER TABLE app_users RENAME TO users;

INSERT INTO users (email, name) VALUES ('kim@example.com','kim');

select * from users;

INSERT INTO orders (member_id, total) VALUES (1, 120.50) RETURNING id, created_at;

COPY users (email, name) FROM 'd:/postgresql/ch03/users.csv' CSV HEADER;
