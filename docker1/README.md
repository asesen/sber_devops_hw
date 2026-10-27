# Сборка и запуск контейнера с приложением

## Сборка контейнера

Сборка

```powershell
cd C:\Users\Andrey\projects\sber_devops_hw\docker1
docker build -t docker1-health:1.0.0 .
```

Запуск

```powershell
docker run -d --name docker1-health -p 8080:8080 -e APP_PORT=8080 docker1-health:1.0.0
```

Проверка

```powershell
curl.exe -i http://localhost:8080/health
```

Ответ

```powershell
HTTP/1.0 200 OK
Server: BaseHTTP/0.6 Python/3.12.7
Date: Tue, 27 Oct 2026 17:58:01 GMT
Content-Type: application/json
Content-Length: 15
```

Выгрузка в registry

```powershell
docker login
.\build-and-push.ps1 -Image docker.io/<логин>/docker1-health:1.0.0
```
