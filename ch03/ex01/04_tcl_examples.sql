-- TCL 예제: 트랜잭션 제어

BEGIN;
UPDATE accounts SET balance = balance - 100 WHERE id = 1;
UPDATE accounts SET balance = balance + 100 WHERE id = 2;
COMMIT;

SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;
BEGIN;
UPDATE inventory SET stock = stock - 1 WHERE item_id = 10;
COMMIT;

BEGIN;
-- 오류 발생 시
ROLLBACK;
