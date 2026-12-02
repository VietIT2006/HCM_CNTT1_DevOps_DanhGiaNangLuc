#!/bin/sh
set -eu

ROOT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)

if command -v cygpath >/dev/null 2>&1; then
  export MSYS_NO_PATHCONVERSION=1
  ROOT_DIR=$(cygpath -w "$ROOT_DIR")
fi

docker rm -f web-static >/dev/null 2>&1 || true
docker run -d \
  --name web-static \
  --restart on-failure:3 \
  -p 8084:80 \
  --mount "type=bind,source=$ROOT_DIR/intern/site,target=/usr/share/nginx/html,readonly" \
  nginx:1.27-alpine
