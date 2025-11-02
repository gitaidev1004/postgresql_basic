-- =====================================================
-- (1) 테이블 간 데이터 결합 JOIN 실습
-- =====================================================

-- ① INNER JOIN (내부 조인)
-- 두 테이블에서 공통 키에 일치하는 행만 반환
SELECT c.customer_name, o.order_date, o.amount
FROM customers c
INNER JOIN orders o
    ON c.customer_id = o.customer_id;

-- ② LEFT JOIN (왼쪽 외부 조인)
-- 왼쪽 테이블 모든 행 유지, 오른쪽 일치하는 행만 결합
SELECT c.customer_name, o.order_date, o.amount
FROM customers c
LEFT JOIN orders o
    ON c.customer_id = o.customer_id;

-- ③ RIGHT JOIN (오른쪽 외부 조인)
-- 오른쪽 테이블 모든 행 유지, 왼쪽 일치하는 행만 결합
SELECT c.customer_name, o.order_date, o.amount
FROM customers c
RIGHT JOIN orders o
    ON c.customer_id = o.customer_id;

-- ④ FULL JOIN (전체 외부 조인)
-- 양쪽 테이블 모두 포함, 일치하지 않는 부분은 NULL
SELECT c.customer_name, o.order_date, o.amount
FROM customers c
FULL JOIN orders o
    ON c.customer_id = o.customer_id;


-- =====================================================
-- (2) 서브쿼리(Subquery) 활용 실습
-- =====================================================

-- ① WHERE 절 서브쿼리: 평균 급여 이상 직원 조회
SELECT name, salary
FROM employees
WHERE salary > (SELECT AVG(salary) FROM employees);

-- ② SELECT 절 서브쿼리: 부서명 표시
SELECT e.name,
       (SELECT dept_name
        FROM departments d
        WHERE d.dept_id = e.dept_id) AS department
FROM employees e;

-- ③ EXISTS 활용 예제: 주문이 있는 고객 조회
SELECT name
FROM customers c
WHERE EXISTS (SELECT 1 FROM orders o WHERE o.customer_id = c.customer_id);

-- ④ IN 활용 예제: 특정 부서 직원 조회
SELECT name
FROM employees
WHERE dept_id IN (SELECT dept_id FROM departments WHERE location = '서울');



-- =====================================================
-- (3) 집계 함수와 GROUP BY 실습
-- =====================================================

-- ① 부서별 평균 급여
SELECT department, AVG(salary) AS avg_salary
FROM employees
GROUP BY department;

-- ② 부서별 직원 수 (HAVING 조건)
SELECT department, COUNT(*) AS emp_count
FROM employees
GROUP BY department
HAVING COUNT(*) >= 5;

-- ③ 고객별 주문 합계와 수
SELECT customer_id, COUNT(*) AS orders_count, SUM(total_amount) AS total_spent
FROM orders
WHERE created_at >= '2025-01-01'
GROUP BY customer_id
ORDER BY total_spent DESC
LIMIT 10;

-- ④ NULL 및 중복 제거 실습
SELECT DISTINCT department
FROM employees
WHERE salary IS NOT NULL;



-- =====================================================
-- (4) 집합 연산 (UNION, INTERSECT, EXCEPT)
-- =====================================================

-- ① UNION: 중복 제거 합집합
SELECT customer_id, order_date
FROM orders_2024
UNION
SELECT customer_id, order_date
FROM orders_2025;

-- ② UNION ALL: 중복 유지 합집합
SELECT customer_id, order_date
FROM orders_2024
UNION ALL
SELECT customer_id, order_date
FROM orders_2025;

-- ③ INTERSECT: 교집합 (중복 제거)
SELECT customer_id
FROM orders_2024
INTERSECT
SELECT customer_id
FROM orders_2025;

-- ④ INTERSECT ALL: 교집합 (중복 유지)
SELECT customer_id
FROM orders_2024
INTERSECT ALL
SELECT customer_id
FROM orders_2025;

-- ⑤ EXCEPT: 차집합 (t1 - t2, 중복 제거)
SELECT customer_id
FROM orders_2024
EXCEPT
SELECT customer_id
FROM orders_2025;

-- ⑥ EXCEPT ALL: 차집합 (중복 유지)
SELECT customer_id
FROM orders_2024
EXCEPT ALL
SELECT customer_id
FROM orders_2025;


