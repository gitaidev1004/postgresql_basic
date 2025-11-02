CREATE ROLE app_reader NOINHERIT LOGIN PASSWORD 'rpass';        -- 역할 생성 및 권한 부여
CREATE DATABASE shop;
GRANT CONNECT ON DATABASE shop TO app_reader;
GRANT USAGE ON SCHEMA public TO app_reader;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO app_reader;

REVOKE INSERT ON TABLE orders FROM app_reader;

CREATE TABLE public.accounts (
    id BIGSERIAL PRIMARY KEY,              -- 계좌 ID (자동 증가)
    owner_name VARCHAR(100) NOT NULL,      -- 소유자 이름
    balance NUMERIC(12,2) NOT NULL DEFAULT 0.00,  -- 잔액 (소수점 2자리)
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT now()  -- 갱신 시각
);
INSERT INTO public.accounts (owner_name, balance)
VALUES
  ('Kim', 1000.00),
  ('Jang',   500.00);

select * from accounts;

BEGIN;
UPDATE accounts SET balance = balance - 100 WHERE id = 1;
UPDATE accounts SET balance = balance + 100 WHERE id = 2;
COMMIT;

BEGIN;                   -- 트랜잭션 시작
UPDATE accounts SET balance = balance - 100 WHERE id = 1;  -- 송금 시뮬레이션
UPDATE accounts SET balance = balance + 100 WHERE id = 2;
UPDATE accounts SET balnce = balance + 10 WHERE id = 3;    -- 오류 발생 (존재하지 않는 컬럼 참조)

ROLLBACK;                                                  -- 오류 발생 후 상태 복원

SELECT * FROM accounts;                                    -- 확인: 변경사항이 반영되지 않음