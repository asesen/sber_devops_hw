# Сборка и запуск стека

Запуск

```powershell
cd C:\Users\Andrey\projects\sber_devops_hw\docker2
Copy-Item .env.example .env
docker compose up -d
```

Проверка

```powershell
curl.exe -i http://localhost/health
```

Ответ

```powershell
HTTP/1.1 200 OK
Server: nginx/1.27.4
Content-Type: application/json
Content-Length: 15

{"status":"UP"}
```
