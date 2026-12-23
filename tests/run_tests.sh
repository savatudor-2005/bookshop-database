#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

name="bookshop-test-$$"
password="Test-$(od -An -N12 -tx1 /dev/urandom | tr -d ' \n')-Aa1"
trap 'docker rm -f "$name" >/dev/null 2>&1 || true' EXIT

docker run -d --name "$name" -e ACCEPT_EULA=Y -e MSSQL_SA_PASSWORD="$password" \
    -v "$PWD:/repo:ro" mcr.microsoft.com/mssql/server:2022-latest >/dev/null

run_sql() {
    docker exec -e SQLCMDPASSWORD="$password" "$name" \
        /opt/mssql-tools18/bin/sqlcmd -C -S localhost -U sa -b -W "$@"
}

echo "Waiting for SQL Server to start..."
ready=0
for _ in $(seq 60); do
    if run_sql -Q "SELECT 1" >/dev/null 2>&1; then ready=1; break; fi
    sleep 2
done
if [ "$ready" -eq 0 ]; then echo "SQL Server did not start."; exit 1; fi

for file in sql/*.sql tests/tests.sql; do
    echo "== $file"
    run_sql -i "/repo/$file"
done
echo "All tests passed."
