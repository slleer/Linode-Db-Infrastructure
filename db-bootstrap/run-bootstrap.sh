#!/usr/bin/env bash
set -euo pipefail

if [ -x /opt/mssql-tools18/bin/sqlcmd ]; then
  SQLCMD_ARGS=(/opt/mssql-tools18/bin/sqlcmd -C)
elif [ -x /opt/mssql-tools/bin/sqlcmd ]; then
  SQLCMD_ARGS=(/opt/mssql-tools/bin/sqlcmd)
else
  echo "ERROR: sqlcmd not found in container." >&2
  exit 1
fi

SERVER="${DB_HOST:-mssql},${DB_PORT:-1433}"

if "${SQLCMD_ARGS[@]}" -S "$SERVER" -U "$DB_ADMIN_USER" -P "$DB_ADMIN_PASSWORD" -Q "SELECT 1" >/dev/null 2>&1; then
  LOGIN_USER="$DB_ADMIN_USER"
  LOGIN_PASS="$DB_ADMIN_PASSWORD"
else
  LOGIN_USER="sa"
  LOGIN_PASS="$MSSQL_SA_PASSWORD"
fi

"${SQLCMD_ARGS[@]}" -b -S "$SERVER" -U "$LOGIN_USER" -P "$LOGIN_PASS" -i /init/init-admin.sql
