# На основе официального образа postgres (уже содержит PostgreSQL и механизм инициализации)
FROM postgres:17-alpine

# Установка Node.js, npm и supervisord
RUN apk add --no-cache nodejs npm supervisor





WORKDIR /app

# Копирование зависимостей
COPY package*.json ./
# Вариант первый: если вы закоммитили package-lock.json, оставьте npm ci
# RUN npm ci --omit=dev
# Вариант второй: если lock-файла нет, используйте npm install
RUN npm install --omit=dev

# Копирование кода приложения
COPY . .

# Ключевой шаг: копирование init.sql в директорию инициализации postgres
# При первом запуске контейнера PostgreSQL автоматически выполнит его
COPY ./db/init.sql /docker-entrypoint-initdb.d/01-init.sql

# Настройка supervisord для одновременного запуска postgres и node
RUN printf '%s\n' \
    '[supervisord]' \
    'nodaemon=true' \
    '[program:postgres]' \
    'command=/usr/local/bin/docker-entrypoint.sh postgres' \
    'user=postgres' \
    'stdout_logfile=/dev/stdout' \
    'stdout_logfile_maxbytes=0' \
    '[program:node]' \
    'command=node src/server.js' \
    'directory=/app' \
    'stdout_logfile=/dev/stdout' \
    'stdout_logfile_maxbytes=0' \
    > /etc/supervisord.conf

# Переменные окружения базы данных по умолчанию
# Приложение подключается к localhost (база данных находится в том же контейнере)
ENV POSTGRES_USER=wsgoat
ENV POSTGRES_PASSWORD=wsgoat
ENV POSTGRES_DB=wsgoat
ENV PGHOST=localhost
ENV PGUSER=wsgoat
ENV PGPASSWORD=wsgoat
ENV PGDATABASE=wsgoat

EXPOSE 3000

CMD ["/usr/bin/supervisord", "-c", "/etc/supervisord.conf"]
