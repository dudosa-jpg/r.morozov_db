DB_NAME := r.morozov
DUMP_FILE := r.morozov.sql
CONTAINER := pg_r_morozov

.PHONY: up down db queries dump check clean

# Запустить контейнер PostgreSQL
up:
	docker compose up -d --wait

# Остановить контейнер
down:
	docker compose down

# Развернуть БД с нуля из schema.sql и seed.sql
db: up
	docker exec -i $(CONTAINER) psql -v ON_ERROR_STOP=1 -U postgres -c 'DROP DATABASE IF EXISTS "$(DB_NAME)" WITH (FORCE);'
	docker exec -i $(CONTAINER) psql -v ON_ERROR_STOP=1 -U postgres -c 'CREATE DATABASE "$(DB_NAME)" ENCODING '\''UTF8'\'' TEMPLATE template0;'
	docker exec -i $(CONTAINER) psql -v ON_ERROR_STOP=1 -U postgres -d "$(DB_NAME)" -f /workspace/db/schema.sql
	docker exec -i $(CONTAINER) psql -v ON_ERROR_STOP=1 -U postgres -d "$(DB_NAME)" -f /workspace/db/seed.sql

# Выполнить все 10 SQL-запросов из папки queries
queries: up
	docker exec -i $(CONTAINER) psql -v ON_ERROR_STOP=1 -U postgres -d "$(DB_NAME)" -f /workspace/queries/all_queries.sql

# Снять воспроизводимый дамп
dump:
	docker exec -i $(CONTAINER) pg_dump -U postgres --no-owner --no-privileges --clean --if-exists --create -d "$(DB_NAME)" > $(DUMP_FILE)

# Проверить загрузку итогового дампа на чистом кластере
check: up
	docker exec -i $(CONTAINER) psql -v ON_ERROR_STOP=1 -U postgres -f /workspace/$(DUMP_FILE) postgres
	docker exec -i $(CONTAINER) psql -U postgres -d "$(DB_NAME)" -c '\dt'
	docker exec -i $(CONTAINER) psql -U postgres -d "$(DB_NAME)" -c '\di'

# Полная очистка контейнера и томов с данными
clean:
	docker compose down -v
