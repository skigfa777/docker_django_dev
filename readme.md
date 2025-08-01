Сборка Django для запуска с Docker (Docker Compose), Nginx, Gunicorn, PosgreSQL.

requirements.txt, опционально:
1. django-environ - для переменных окружения
2. pillow - для работы с изображениями

docker-compose:
1. Если не нужен pgadmin, закомментируйте в docker-compose.yaml
2. Удалите pgadmin_servers.json

env:
1. .env - для сборки с тестовым проектом
2. .dev.env - для чистой сборки без тестового проекта

Для запуска без тестового проекта (https://github.com/skigfa777/docker_django_test_template) или со штатным сервером Django вместо Gunicorn закомментируйте строчки в 
**entrypoint.sh**
