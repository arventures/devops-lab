#!/usr/bin/env bash
# Applies each migrations/NNN_*.sql that hasn't been applied yet, in order, each in one transaction, and records it in
# the schema_migrations table. Run it again and it applies nothing. It connects the way psql does, from PGHOST,
# PGPORT, PGUSER, PGPASSWORD and PGDATABASE.
set -euo pipefail
export PGOPTIONS="-c client_min_messages=warning"   # hide notices like "already exists, skipping"

psql -X -q -v ON_ERROR_STOP=1 -c "create table if not exists schema_migrations (
  version    text primary key,
  applied_at timestamptz not null default now()
)"

for file in migrations/*.sql; do
  version=$(basename "$file" .sql)
  [[ $version =~ ^[0-9]{3}_[a-z0-9_]+$ ]] || { echo "Name migrations like 001_what_it_does.sql: $file" >&2; exit 1; }
  if [ -n "$(psql -X -tA -c "select 1 from schema_migrations where version = '$version'")" ]; then
    echo "already applied: $version"
    continue
  fi
  echo "applying: $version"
  { echo "begin;"; cat "$file"; echo; echo "insert into schema_migrations (version) values ('$version');"; echo "commit;"; } \
    | psql -X -q -v ON_ERROR_STOP=1
done
