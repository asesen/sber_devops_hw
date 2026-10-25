# Стрелков Андрей

Лаба 2: воспроизводимый образ приложения и многоконтейнерный стек.

Исходники приложения лежат в каталоге [`app`](app). Отдельного внешнего репозитория нет.

## Что поднимается

- `app` — HTTP-сервис на порту 8080. `GET /health` возвращает `200` и `{"status":"ok"}`. Главная страница увеличивает счётчик визитов в PostgreSQL.
- `nginx` — единственный сервис, опубликованный наружу, порт 80. Проксирует запросы в `app`.
- `db` — PostgreSQL. Данные хранятся в томе `pgdata`.
- `adminer` — веб-интерфейс к базе. Порт наружу не публикуется, сервис доступен только в сети `backend`.

Сеть `frontend` связывает Nginx и приложение. Сеть `backend` связывает приложение, PostgreSQL и Adminer.

## Требования

- Docker 23+ с включённым BuildKit
- Docker Compose v2

## Запуск стека

```bash
cp .env.example .env
```

В `.env` замените `POSTGRES_PASSWORD`. Файл `.env` указан в `.gitignore` и не должен попадать в git.

```bash
docker compose up -d --build
docker compose ps
```

Docker Compose v2 печатает предупреждение, что ключ `version` устарел, и игнорирует его. Ключ оставлен в файле, потому что задание требует формат 3.8 или новее.

Проверка:

```bash
curl -fsS http://localhost/health
curl -fsS http://localhost/
```

Ожидается JSON `{"status":"ok"}` и страница со счётчиком визитов.

Повторный запрос главной страницы увеличивает счётчик. После перезапуска контейнеров без удаления тома значение сохраняется:

```bash
docker compose down
docker compose up -d
curl -fsS http://localhost/
```

`docker compose down` без флага `-v` не удаляет том `pgdata`.

Проверка, что наружу открыт только Nginx:

```bash
docker compose ps
```

В колонке портов должен быть только `0.0.0.0:80->80/tcp` у сервиса `nginx`.

Остановить стек:

```bash
docker compose down
```

## Образ без Compose

Сборка и запуск только приложения. База для `/health` не нужна.

```bash
docker build --target runtime -t sber-devops-app:1.0.0 .
docker run --rm -p 8080:8080 -e APP_PORT=8080 sber-devops-app:1.0.0
```

В другом терминале:

```bash
curl -fsS http://localhost:8080/health
```

Ожидается HTTP 200.

## Сборка и выгрузка образа в registry

Перед выгрузкой выполните `docker login` в нужный registry.

Linux, macOS или Git Bash:

```bash
./scripts/build-and-push.sh ghcr.io/<user>/sber-devops-app 1.0.0
```

Windows PowerShell:

```powershell
.\scripts\build-and-push.ps1 ghcr.io/<user>/sber-devops-app 1.0.0
```

Скрипт собирает runtime-стадию и выполняет `docker push`.

## Скриншоты

- [Статус контейнеров](docs/screenshots/compose-ps.png)
- [Ответ /health](docs/screenshots/health.png)
- [Страница приложения через Nginx](docs/screenshots/app.png)
