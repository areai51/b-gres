#!/bin/sh
# Dev database for b-gres: PostgreSQL 16 in Docker, published only on 127.0.0.1:54329.
# Usage: sh dev/db.sh up | down
set -eu

NAME=b-gres-dev
IMAGE=postgres:16-alpine
PORT=54329
DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)

case "${1:-}" in
up)
    if docker ps -a --format '{{.Names}}' | grep -qx "$NAME"; then
        docker start "$NAME" >/dev/null
    else
        docker run -d --name "$NAME" \
            -e POSTGRES_USER=bgres \
            -e POSTGRES_PASSWORD=bgres \
            -e POSTGRES_DB=shop \
            -p "127.0.0.1:${PORT}:5432" \
            "$IMAGE" >/dev/null
    fi

    i=0
    until docker exec "$NAME" pg_isready -U bgres -d shop >/dev/null 2>&1; do
        i=$((i + 1))
        if [ "$i" -gt 60 ]; then
            echo "postgres did not become ready" >&2
            exit 1
        fi
        sleep 1
    done

    docker exec -i "$NAME" psql -v ON_ERROR_STOP=1 -q -U bgres -d shop < "$DIR/seed.sql"
    echo "dev database ready on 127.0.0.1:${PORT} (user bgres, password bgres, database shop)"
    ;;
down)
    docker rm -f "$NAME" >/dev/null 2>&1 || true
    echo "removed $NAME"
    ;;
*)
    echo "usage: $0 up|down" >&2
    exit 2
    ;;
esac
