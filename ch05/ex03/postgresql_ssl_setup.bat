:: ======================================================
:: PostgreSQL SSL 인증서 및 키 생성
:: ======================================================
openssl req -new -x509 -days 365 -nodes -out "C:\Program Files\PostgreSQL\18\data\server.crt" -keyout "C:\Program Files\PostgreSQL\18\data\server.key"
:: 개인키 권한 제한 (Windows는 관리자 권한으로 실행)
icacls "C:\Program Files\PostgreSQL\18\data\server.key" /inheritance:r /grant:r "Administrators:F"
echo SSL 인증서 및 키 생성 완료
pause
