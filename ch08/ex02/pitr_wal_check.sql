-- pitr_wal_check.sql
-- PITR WAL 상태 확인

-- 최근 WAL 파일 리스트 확인
SELECT * FROM pg_ls_waldir();

-- 현재 WAL 아카이브 상태
SELECT * FROM pg_stat_archiver;

-- 복구 시점 이후 데이터 검증
SELECT * FROM transactions ORDER BY tx_time DESC LIMIT 10;
