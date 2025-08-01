FROM python:3.9.5-alpine

ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1

RUN apk update && \
    apk add --no-cache libpq && \
    apk add --virtual .build-deps \
        gcc \
        python3-dev \
        musl-dev \
        postgresql-dev

COPY ./requirements.txt /tmp/
RUN pip install --upgrade pip && \
    pip install -r /tmp/requirements.txt

# Очищаем временные зависимости
RUN apk del .build-deps

# Рабочая директория
RUN mkdir /app
WORKDIR /app

COPY .env /app/.env

# Настройки gunicorn
COPY ./gunicorn.conf.py /app/

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]