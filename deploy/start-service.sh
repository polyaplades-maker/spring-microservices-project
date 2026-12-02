#!/usr/bin/env bash
set -Eeuo pipefail

if [[ -n "${DB_HOST:-}" && -n "${DB_NAME:-}" ]]; then
  export SPRING_DATASOURCE_URL="jdbc:postgresql://${DB_HOST}:${DB_PORT:-5432}/${DB_NAME}"
  export SPRING_DATASOURCE_USERNAME="${DB_USER:-}"
  export SPRING_DATASOURCE_PASSWORD="${DB_PASSWORD:-}"
fi

JAVA_OPTS="${JAVA_OPTS:--Xms48m -Xmx192m -XX:MaxMetaspaceSize=128m -XX:ReservedCodeCacheSize=32m -XX:MaxDirectMemorySize=32m -XX:+UseSerialGC}"
exec java $JAVA_OPTS -jar /app/app.jar
