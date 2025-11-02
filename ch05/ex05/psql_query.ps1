# =========================================================
# PostgreSQL 쿼리 실행 및 결과 파일 저장
# =========================================================

# 변수 설정
$DB_USER = "postgres"
$DB_NAME = "mydb"
$OUTPUT_DIR = "C:\logs"
$OUTPUT_FILE = Join-Path $OUTPUT_DIR "user_count_$(Get-Date -Format yyyyMMdd_HHmm).txt"

# 쿼리 실행 및 결과 저장
psql -U $DB_USER -d $DB_NAME -c "SELECT COUNT(*) FROM users;" > $OUTPUT_FILE

Write-Host "쿼리 결과가 $OUTPUT_FILE 에 저장되었습니다."
