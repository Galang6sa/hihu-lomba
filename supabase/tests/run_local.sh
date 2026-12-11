#!/usr/bin/env bash
# Menjalankan semua migration + tes izin di Postgres lokal sementara.
# Kebutuhan: Postgres 15+ terpasang (initdb, pg_ctl, psql).
# Pemakaian: bash supabase/tests/run_local.sh
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
PGBIN="${PGBIN:-$(dirname "$(command -v initdb 2>/dev/null || ls /usr/lib/postgresql/*/bin/initdb | tail -1)")}"
WORK="$(mktemp -d)"
PORT="${PORT:-54329}"
RUN=()
if [ "$(id -u)" = "0" ]; then
  # Postgres menolak berjalan sebagai root.
  chown -R postgres "$WORK"
  RUN=(runuser -u postgres --)
fi

cleanup() { "${RUN[@]}" "$PGBIN/pg_ctl" -D "$WORK/data" -m immediate stop >/dev/null 2>&1 || true; rm -rf "$WORK"; }
trap cleanup EXIT

"${RUN[@]}" "$PGBIN/initdb" -D "$WORK/data" -U postgres -A trust >/dev/null
"${RUN[@]}" "$PGBIN/pg_ctl" -D "$WORK/data" -o "-p $PORT -k $WORK -c listen_addresses=''" -l "$WORK/log" start >/dev/null

PSQL=("${RUN[@]}" "$PGBIN/psql" -h "$WORK" -p "$PORT" -U postgres -v ON_ERROR_STOP=1 -q)
"${PSQL[@]}" -d postgres -c "create database hihu_test" >/dev/null

"${PSQL[@]}" -d hihu_test -f "$ROOT/supabase/tests/00_stub_supabase.sql"
for f in "$ROOT"/supabase/migrations/*.sql; do
  echo "migration: $(basename "$f")"
  "${PSQL[@]}" -d hihu_test -f "$f"
done
"${PSQL[@]}" -d hihu_test -f "$ROOT/supabase/tests/01_rls_test.sql"

echo "--- membandingkan aturan sinkron PowerSync dengan RLS ---"
PSQL_CMD="$(printf '%s\x1f' "${PSQL[@]}")"
export PSQL_CMD="${PSQL_CMD%$'\x1f'}"
python3 "$ROOT/supabase/tests/02_sync_vs_rls.py"
