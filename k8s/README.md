# Запуск в Kubernetes

Сначала собрать образ приложения. Имя должно совпасть с `k8s/app.yaml`.

```powershell
cd C:\Users\Andrey\projects\sber_devops_hw\docker1
docker build -t docker1-health:1.0.0 .
```

Потом применить манифесты. Наружу открыт только Nginx, порт 30080.

```powershell
cd C:\Users\Andrey\projects\sber_devops_hw\k8s
kubectl apply -f postgres.yaml
kubectl apply -f app.yaml
kubectl apply -f nginx.yaml
kubectl get pods
kubectl get svc
```

Проверка

```powershell
curl.exe -i http://localhost:30080/health
```

Ответ

```text
HTTP/1.1 200 OK
{"status":"UP"}
```

Приложение в Postgres не ходит. База в кластере просто стоит рядом, `app.py` отвечает только на `/health`.

Образ должен оказаться внутри кластера, иначе под `app` падает с `ImagePullBackOff`.

Для kind после сборки:

```powershell
kind load docker-image docker1-health:1.0.0
```

Для minikube перед сборкой выполни `minikube docker-env` и собери образ ещё раз.
