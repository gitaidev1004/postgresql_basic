-- 2.1 PostgreSQL의 데이터베이스 구조
-- ============================================
-- 본 파일은 PostgreSQL의 논리적 구조 학습을 위한 실습 명령어, SQL 쿼리, 시스템 명령어를 포함함
-- ============================================


------------------------------------------------
-- (1) 클러스터(Cluster)의 개념과 초기화
------------------------------------------------

-- 클러스터 초기화 (CMD에서 실행)
-- ※ 실제 경로 및 사용자명은 환경에 맞게 변경할 것
-- --------------------------------------------
-- D:\postgresql\ch02> initdb -D "C:\Program Files\PostgreSQL\18\data" -U postgres -W

-- 옵션 설명
-- -D : 데이터 디렉터리 지정
-- -U : 슈퍼유저 이름 지정
-- -W : 패스워드 입력 요구

-- 초기화 완료 후 PostgreSQL 서버 시작
-- D:\postgresql\ch02> pg_ctl -D "C:\Program Files\PostgreSQL\18\data" start


------------------------------------------------
-- (2) 데이터베이스(Database) 계층
------------------------------------------------

-- PostgreSQL 접속 (psql)
-- D:\postgresql\ch02> psql -U postgres

-- 데이터베이스 생성
CREATE DATABASE company_db;

-- 데이터베이스 접속
\c company_db;

-- 데이터베이스 속성 변경
ALTER DATABASE company_db RENAME TO corp_db;

-- 데이터베이스 삭제
DROP DATABASE corp_db;


------------------------------------------------
-- (3) 스키마(Schema) 계층
------------------------------------------------

-- 스키마 생성
CREATE SCHEMA hr_schema AUTHORIZATION postgres;

-- 스키마 내 테이블 생성
CREATE TABLE hr_schema.employees (
    emp_id SERIAL PRIMARY KEY,
    name TEXT
);

-- 검색 경로(search_path) 설정
SET search_path TO hr_schema, public;

-- 검색 경로 테스트
SELECT * FROM employees;


------------------------------------------------
-- (4) 테이블(Table) 계층
------------------------------------------------

-- 테이블 생성
CREATE TABLE hr_schema.departments (
    dept_id SERIAL PRIMARY KEY,
    dept_name TEXT NOT NULL
);

-- 테이블 구조 확인
\d hr_schema.departments;

-- 데이터 삽입 예제
INSERT INTO hr_schema.departments (dept_name) VALUES ('HR'), ('IT'), ('Sales');

-- 데이터 조회
SELECT * FROM hr_schema.departments;


------------------------------------------------
-- (5) PostgreSQL 논리적 구조 요약
------------------------------------------------
-- 클러스터 > 데이터베이스 > 스키마 > 테이블
-- Cluster   : 데이터 디렉터리 + 서버 프로세스
-- Database  : 독립된 논리적 DB 단위 (template1 기반)
-- Schema    : 객체 그룹화 및 네임스페이스
-- Table     : 실제 데이터 저장 단위
-- --------------------------------------------

-- END OF FILE
