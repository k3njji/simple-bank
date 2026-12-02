
#!/bin/sh

set -e

echo "Running database migrations"

/usr/local/bin/migrate \
  -path /app/db/migrate \
  -database "$DB_SOURCE" \
  -verbose up

echo "Starting the app"

exec "$@"
