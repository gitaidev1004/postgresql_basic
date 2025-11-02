-- ======================================================
-- 1. 테이블 준비
-- ======================================================
DROP TABLE IF EXISTS users;
CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    name TEXT NOT NULL,
    email TEXT,
    created_at TIMESTAMP DEFAULT NOW(),
    active BOOLEAN DEFAULT TRUE
);

DROP TABLE IF EXISTS members;
CREATE TABLE members (
    id SERIAL PRIMARY KEY,
    name TEXT NOT NULL
);

DROP TABLE IF EXISTS process_log;
CREATE TABLE process_log (
    log_id SERIAL PRIMARY KEY,
    msg TEXT,
    created_at TIMESTAMP DEFAULT NOW()
);

-- ======================================================
-- 2. 동적 SQL 기본 예제
-- ======================================================
-- (1) EXECUTE 기본 활용
CREATE OR REPLACE FUNCTION dyn_basic(p_table TEXT) RETURNS VOID AS $$
DECLARE
    sql_text TEXT;
BEGIN
    sql_text := 'INSERT INTO ' || quote_ident(p_table) || ' (name) VALUES (''dyn'')';
    RAISE NOTICE 'EXECUTE: %', sql_text;
    EXECUTE sql_text;
END;
$$ LANGUAGE plpgsql;

-- 실행 예
-- SELECT dyn_basic('members');

-- (2) USING을 이용한 안전한 값 바인딩
CREATE OR REPLACE FUNCTION dynamic_filter(p_table TEXT, p_id INT)
RETURNS VOID AS $$
DECLARE
    sql_text TEXT;
BEGIN
    sql_text := 'SELECT * FROM ' || quote_ident(p_table) || ' WHERE id = $1';
    EXECUTE sql_text USING p_id;
END;
$$ LANGUAGE plpgsql;

-- 실행 예
-- SELECT dynamic_filter('users', 2);

-- (3) format + quote_ident + quote_literal 안전성
CREATE OR REPLACE FUNCTION dynamic_select(p_table TEXT, p_name TEXT)
RETURNS VOID AS $$
DECLARE
    sql TEXT;
BEGIN
    sql := format('SELECT * FROM %I WHERE name = %L', p_table, p_name);
    RAISE NOTICE 'Executing: %', sql;
    EXECUTE sql;
END;
$$ LANGUAGE plpgsql;

-- 실행 예
-- SELECT dynamic_select('users', 'kitae');

-- (4) EXECUTE 결과 취득
CREATE OR REPLACE FUNCTION count_users(p_table TEXT) RETURNS INT AS $$
DECLARE
    cnt INT;
BEGIN
    EXECUTE 'SELECT count(*) FROM ' || quote_ident(p_table) INTO cnt;
    RETURN cnt;
END;
$$ LANGUAGE plpgsql;

-- 실행 예
-- SELECT count_users('users');

-- ======================================================
-- 3. 커서(Cursor) 기초
-- ======================================================
-- (1) 암묵적 커서 FOR ... IN LOOP
CREATE OR REPLACE FUNCTION loop_users() RETURNS VOID AS $$
DECLARE
    rec RECORD;
BEGIN
    FOR rec IN SELECT id, name FROM users WHERE active LOOP
        RAISE NOTICE 'id=% name=%', rec.id, rec.name;
    END LOOP;
END;
$$ LANGUAGE plpgsql;

-- (2) 명시적 커서
CREATE OR REPLACE FUNCTION explicit_cursor() RETURNS VOID AS $$
DECLARE
    cur CURSOR FOR SELECT id, name FROM users;
    rec RECORD;
BEGIN
    OPEN cur;
    LOOP
        FETCH cur INTO rec;
        EXIT WHEN NOT FOUND;
        RAISE NOTICE 'Explicit Cursor id=% name=%', rec.id, rec.name;
    END LOOP;
    CLOSE cur;
END;
$$ LANGUAGE plpgsql;

-- (3) REFCURSOR + 동적 SQL
CREATE OR REPLACE FUNCTION refcursor_dynamic(p_table TEXT) RETURNS VOID AS $$
DECLARE
    ref REFCURSOR;
    rec RECORD;
BEGIN
    OPEN ref FOR EXECUTE 'SELECT * FROM ' || quote_ident(p_table);
    LOOP
        FETCH ref INTO rec;
        EXIT WHEN NOT FOUND;
        RAISE NOTICE 'REFCURSOR id=% name=%', rec.id, rec.name;
    END LOOP;
    CLOSE ref;
END;
$$ LANGUAGE plpgsql;

-- (4) CURSOR WITH HOLD
CREATE OR REPLACE FUNCTION cursor_with_hold() RETURNS VOID AS $$
DECLARE
    cur CURSOR WITH HOLD FOR SELECT * FROM users;
    rec RECORD;
BEGIN
    OPEN cur;
    LOOP
        FETCH cur INTO rec;
        EXIT WHEN NOT FOUND;
        RAISE NOTICE 'WITH HOLD id=% name=%', rec.id, rec.name;
    END LOOP;
    CLOSE cur;
END;
$$ LANGUAGE plpgsql;

-- ======================================================
-- 4. 동적 SQL + 커서 결합
-- ======================================================
CREATE OR REPLACE FUNCTION dynamic_cursor_batch(p_table TEXT, p_limit INT)
RETURNS VOID AS $$
DECLARE
    ref REFCURSOR;
    rec RECORD;
BEGIN
    OPEN ref FOR EXECUTE format('SELECT * FROM %I LIMIT $1', p_table) USING p_limit;
    LOOP
        FETCH ref INTO rec;
        EXIT WHEN NOT FOUND;
        RAISE NOTICE 'Batch Processing id=% name=%', rec.id, rec.name;
        -- 예: 처리 로직
    END LOOP;
    CLOSE ref;
END;
$$ LANGUAGE plpgsql;

-- ======================================================
-- 5. 예외 및 자원 정리 패턴
-- ======================================================
CREATE OR REPLACE FUNCTION safe_dynamic_cursor(p_table TEXT) RETURNS VOID AS $$
DECLARE
    ref REFCURSOR;
    rec RECORD;
BEGIN
    OPEN ref FOR EXECUTE 'SELECT * FROM ' || quote_ident(p_table);
    LOOP
        FETCH ref INTO rec;
        EXIT WHEN NOT FOUND;
        RAISE NOTICE 'Safe Cursor id=% name=%', rec.id, rec.name;
    END LOOP;
    CLOSE ref;
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE 'Error encountered! Closing cursor';
    CLOSE ref;
    RAISE;
END;
$$ LANGUAGE plpgsql;

-- ======================================================
-- 6. 실행 예시
-- ======================================================
-- INSERT 예제
INSERT INTO users(name,email) VALUES ('Alice','alice@test.com');
INSERT INTO users(name,email) VALUES ('Bob','bob@test.com');

-- 함수 호출
-- SELECT dyn_basic('members');
-- SELECT dynamic_filter('users',1);
-- SELECT dynamic_select('users','Alice');
-- SELECT count_users('users');
-- SELECT loop_users();
-- SELECT explicit_cursor();
-- SELECT refcursor_dynamic('users');
-- SELECT cursor_with_hold();
-- SELECT dynamic_cursor_batch('users',2);
-- SELECT safe_dynamic_cursor('users');

-- ======================================================
-- END OF 4.4 Dynamic SQL & Cursor 실습
-- ======================================================
