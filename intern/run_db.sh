#!/bin/sh
set -eu

docker rm -f pg-tim-kiem >/dev/null 2>&1 || true
docker volume create pgdata-tk >/dev/null
docker run -d \
  --name pg-tim-kiem \
  --restart unless-stopped \
  -p 5436:5432 \
  -e POSTGRES_DB=timkiem \
  -e POSTGRES_USER=tk \
  -e POSTGRES_PASSWORD=tk2026 \
  -v pgdata-tk:/var/lib/postgresql/data \
  --memory=256m \
  postgres:16-alpine

attempt=0
until docker exec pg-tim-kiem pg_isready -U tk -d timkiem >/dev/null 2>&1; do
  attempt=$((attempt + 1))
  if [ "$attempt" -ge 30 ]; then
    docker logs pg-tim-kiem
    echo "PostgreSQL did not become ready within 60 seconds." >&2
    exit 1
  fi
  sleep 2
done
