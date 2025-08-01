#!/bin/sh

#*** при запуске без тестового проекта Django можно закомментировать эти строчки

# Скачиваем шаблон проекта с гитхаб
echo "Downloading django example project template..."
wget https://github.com/skigfa777/docker_django_test_template/archive/refs/heads/main.tar.gz -O /tmp/template.tar.gz
mkdir -p /opt/django_template
tar -xzf /tmp/template.tar.gz -C /opt/django_template --strip-components=1
echo "Django example project installed."

# Запускаем проект на основе шаблона
django-admin startproject \
    --template=/opt/django_template/project_template \
    --name=settings.py \
    $DJANGO_PROJECT_NAME /app


echo "Waiting for PostgreSQL to start..."
while ! nc -z postgres_db 5432; do
  sleep 2
done

echo "PostgreSQL started. Running migrations..."
python manage.py makemigrations
python manage.py migrate

python manage.py collectstatic --noinput 

# Проверим есть ли суперпользователь, если нет, создадим
echo "Checking for existing superuser: $DJANGO_SUPERUSER_USERNAME"
python manage.py shell <<EOF
import os
from django.contrib.auth import get_user_model

User = get_user_model()
username = os.environ.get('DJANGO_SUPERUSER_USERNAME')
email = os.environ.get('DEFAULT_EMAIL')
password = os.environ.get('DJANGO_SUPERUSER_PASSWORD')

if not User.objects.filter(username=username).exists():
    User.objects.create_superuser(username, email, password)
    print('Superuser created successfully')
else:
    print('Superuser already exists')
EOF
#*** /при запуске без тестового проекта Django можно закомментировать эти строчки



#*** для запуска django-проекта без шаблона
# django-admin startproject $DJANGO_PROJECT_NAME /app
# ...пропишите в settings.py настройки для соединения с postgresql, запустите миграции...
#*** /для запуска django-проекта без шаблона



echo "Starting Django server..."

# Используем сервер Django (для разработки)
# python manage.py runserver 0.0.0.0:8000

# Используем gunicorn (для прода)
gunicorn --config gunicorn.conf.py --bind 0.0.0.0:8000 ${DJANGO_PROJECT_NAME}.wsgi:application

exec "$@"