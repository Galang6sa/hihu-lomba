"""Membandingkan aturan sinkron PowerSync dengan RLS Supabase.

Untuk setiap pengguna tes dan setiap tabel yang ikut sinkron, script ini
menghitung baris mana yang akan dikirim PowerSync ke HP (dengan menerjemahkan
powersync/sync-config.yaml ke SQL biasa) lalu membandingkannya dengan baris
yang boleh dilihat pengguna itu menurut RLS. Keduanya harus sama persis:
  - baris tersinkron tapi tidak boleh dilihat  -> kebocoran data
  - boleh dilihat tapi tidak tersinkron        -> data hilang di HP

Dipanggil oleh run_local.sh setelah 01_rls_test.sql selesai.
"""

import os
import re
import subprocess
import sys

import yaml

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
PSQL = os.environ["PSQL_CMD"].split("\x1f")

USERS = {
    "A (mantan ketua)": "11111111-1111-4111-8111-111111111111",
    "B (anggota)": "22222222-2222-4222-8222-222222222222",
    "C (pembimbing)": "33333333-3333-4333-8333-333333333333",
    "D (orang luar)": "44444444-4444-4444-8444-444444444444",
    "E (ketua)": "55555555-5555-4555-8555-555555555555",
    "F (tamu)": "66666666-6666-4666-8666-666666666666",
}


def run_sql(*statements: str) -> list[str]:
    args = []
    for stmt in statements:
        args += ["-c", stmt]
    out = subprocess.run(
        PSQL + ["-d", "hihu_test", "-At"] + args,
        check=True, capture_output=True, text=True,
    ).stdout
    return [line for line in out.splitlines() if line.strip()]


def published_tables() -> list[str]:
    return run_sql(
        "select tablename from pg_publication_tables where pubname = 'powersync' order by 1"
    )


def synced_ids(cfg: dict, uid: str) -> dict[str, set[str]]:
    user_literal = f"'{uid}'::uuid"
    ctes = {
        name: sql.replace("auth.user_id()", user_literal)
        for name, sql in (cfg.get("with") or {}).items()
    }
    result: dict[str, set[str]] = {}
    for stream in cfg["streams"].values():
        queries = stream.get("queries") or [stream["query"]]
        for q in queries:
            sql = q.replace("auth.user_id()", user_literal)
            for name, cte_sql in ctes.items():
                sql = re.sub(rf"\bIN {name}\b", f"IN ({cte_sql})", sql)
            table = re.search(r"\bFROM\s+(\w+)", sql, re.IGNORECASE).group(1)
            sql = re.sub(r"^SELECT\s+\S+\s+FROM", f"SELECT {table}.id FROM", sql.strip(), flags=re.IGNORECASE)
            result.setdefault(table, set()).update(run_sql(sql))
    return result


def rls_ids(table: str, uid: str) -> set[str]:
    return set(run_sql(
        f"set request.jwt.claim.sub = '{uid}'",
        "set role authenticated",
        f"select id from public.{table}",
    ))


def main() -> int:
    with open(os.path.join(ROOT, "powersync", "sync-config.yaml")) as f:
        cfg = yaml.safe_load(f)
    tables = published_tables()
    problems = 0
    for label, uid in USERS.items():
        synced = synced_ids(cfg, uid)
        for table in tables:
            visible = rls_ids(table, uid)
            got = synced.get(table, set())
            leak = got - visible
            missing = visible - got
            if leak or missing:
                problems += 1
                print(f"BEDA  {label:18} {table:22} bocor={len(leak)} hilang={len(missing)}")
        print(f"cek   {label:18} {sum(len(v) for v in synced.values())} baris tersinkron")
    if problems:
        print(f"GAGAL: {problems} perbedaan antara aturan sinkron dan RLS")
        return 1
    print("SINKRON == RLS untuk semua pengguna dan tabel")
    return 0


if __name__ == "__main__":
    sys.exit(main())
