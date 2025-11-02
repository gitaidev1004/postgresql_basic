-- =====================================================
-- (1) PL/pgSQL DO 블록 예제
-- =====================================================

DO $$
DECLARE
    v_num INTEGER := 10;
BEGIN
    RAISE NOTICE '현재 값: %', v_num;
END $$;

-- ✔ DO $$ ... $$ : 임시 블록 실행
-- ✔ DECLARE : 변수 선언
-- ✔ RAISE NOTICE : 메시지 출력 (디버깅용)
-- ✔ BEGIN-END : 실행 영역



-- =====================================================
-- (2) PL/pgSQL 함수 기본 작성
-- =====================================================

-- 1) 입력값 제곱 함수
CREATE OR REPLACE FUNCTION square(n INTEGER)
RETURNS INTEGER AS $$
BEGIN
    RETURN n * n;
END;
$$ LANGUAGE plpgsql;

-- 실행 예
SELECT square(5);  -- 결과: 25

-- 2) 두 수 합 계산 함수
CREATE OR REPLACE FUNCTION add_numbers(a INTEGER, b INTEGER)
RETURNS INTEGER AS $$
BEGIN
    RETURN a + b;
END;
$$ LANGUAGE plpgsql;

-- 실행 예
SELECT add_numbers(10, 5);  -- 결과: 15

-- 3) SELECT 결과 반환 함수
CREATE OR REPLACE FUNCTION get_member_name(mid INTEGER)
RETURNS TEXT AS $$
DECLARE
    v_name TEXT;
BEGIN
    SELECT name INTO v_name FROM members WHERE id = mid;
    RETURN v_name;
END;
$$ LANGUAGE plpgsql;

-- 실행 예
SELECT get_member_name(3);



-- =====================================================
-- (3) 함수 실행 및 관리
-- =====================================================

-- 함수 실행
SELECT add_numbers(7, 8);             -- 반환형 있는 함수
SELECT get_member_name(1);            -- SELECT 결과 반환 함수

-- 함수 삭제
DROP FUNCTION IF EXISTS add_numbers(INTEGER, INTEGER);

-- 함수 소유자 변경
ALTER FUNCTION get_member_name(INTEGER) OWNER TO admin;



