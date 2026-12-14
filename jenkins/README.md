# Jenkins

Два job. В Jenkins создать Pipeline from SCM и указать файл.

Сборка: `jenkins/Jenkinsfile.build`

- проверка java и python3
- clone ветки `hw5` репозитория `https://github.com/asesen/sber_devops_hw.git`
- sonar-scanner через `withSonarQubeEnv('SonarQube')`
- `python3 -m py_compile docker1/app.py`
- `allure generate`
- загрузка `app.tar.gz` в Nexus, raw-репозиторий `raw`

На агенте Jenkins должны быть `python3`, `allure` и `sonar-scanner`. В Jenkins заранее создай:

- credential `nexus_cred` (логин и пароль Nexus)
- сервер SonarQube с именем `SonarQube`
- tool `jdk17`

Код должен лежать в ветке `hw5`. Иначе stage `git clone` его не увидит.

Деплой: `jenkins/Jenkinsfile.deploy`

- clone ветки `hw5`
- скачивание `app.tar.gz` из Nexus и распаковка поверх `docker1`
- `ansible-playbook ansible/playbook.yml` поднимает стек из `docker2` уже с файлами из архива
