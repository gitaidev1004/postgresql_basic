-- =====================================================
-- (1) 변수 선언과 기본 연산
-- =====================================================

-- 변수 선언, 초기값 설정, 계산
DO $$
DECLARE
    v_price NUMERIC := 1000;
    v_tax NUMERIC := 0.1;
    v_total NUMERIC;
BEGIN
    v_total := v_price + (v_price * v_tax);
    RAISE NOTICE '총 금액은 %원입니다.', v_total;
END $$;

-- =====================================================
-- SELECT INTO를 통한 변수 대입
-- =====================================================
DO $$
DECLARE
    v_name TEXT;
BEGIN
    SELECT name INTO v_name FROM members WHERE id = 1;
    RAISE NOTICE '회원 이름: %', v_name;
END $$;



-- =====================================================
-- (2) IF 조건문
-- =====================================================
DO $$
DECLARE
    v_score INT := 85;
BEGIN
    IF v_score >= 90 THEN
        RAISE NOTICE '등급: A';
    ELSIF v_score >= 80 THEN
        RAISE NOTICE '등급: B';
    ELSE
        RAISE NOTICE '등급: C';
    END IF;
END $$;

-- =====================================================
-- LOOP 반복문 예제
-- =====================================================
DO $$
DECLARE
    i INT := 1;
BEGIN
    LOOP
        EXIT WHEN i > 5;
        RAISE NOTICE '반복 횟수: %', i;
        i := i + 1;
    END LOOP;
END $$;

-- =====================================================
-- FOR 반복문 예제 (정수 범위)
-- =====================================================
DO $$
DECLARE
    j INT;
BEGIN
    FOR j IN 1..5 LOOP
        RAISE NOTICE 'FOR 반복: %', j;
    END LOOP;
END $$;

-- =====================================================
-- WHILE 반복문 예제
-- =====================================================
DO $$
DECLARE
    k INT := 1;
BEGIN
    WHILE k <= 5 LOOP
        RAISE NOTICE 'WHILE 반복: %', k;
        k := k + 1;
    END LOOP;
END $$;



-- =====================================================
-- (3) EXCEPTION 기본 예외 처리
-- =====================================================
DO $$
DECLARE
    v_result INT;
BEGIN
    SELECT 10 / 0 INTO v_result;  -- 0으로 나누기 오류
EXCEPTION
    WHEN division_by_zero THEN
        RAISE NOTICE '0으로 나눌 수 없습니다.';
END $$;

-- =====================================================
-- 포괄적 예외 처리 (WHEN others THEN)
-- =====================================================
DO $$
BEGIN
    PERFORM 1 / 0;  -- 모든 오류 처리 대상
EXCEPTION
    WHEN others THEN
        RAISE NOTICE '예상치 못한 오류가 발생했습니다.';
END $$;
