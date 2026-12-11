#!/usr/bin/env python3
"""Membuat update.md dari perubahan git sejak commit tertentu.

    python3 tool/make_update.py <commit-dasar> [--judul "Judul update"] [--keluar update.md]

Isi file teks ditulis lengkap; file biner ditulis sebagai base64; file yang
dihapus ditandai "hapus". File di .github/ tidak ikut (workflow diubah manual),
dan gambar yang dibuat ulang oleh tool/mascot.py juga tidak ikut, karena
workflow "Terapkan update.md" menggambarnya ulang.
"""
from __future__ import annotations

import argparse
import base64
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LANG = {".dart": "dart", ".py": "python", ".sql": "sql", ".yaml": "yaml", ".yml": "yaml", ".md": "markdown",
        ".sh": "bash", ".json": "json", ".xml": "xml", ".toml": "toml", ".txt": "text"}
REGENERATED = ("assets/launcher/", "docs/gambar/")


def git(*args: str) -> str:
    return subprocess.run(["git", *args], cwd=ROOT, check=True, capture_output=True, text=True).stdout


def skip(path: str) -> bool:
    return path.startswith(".github/") or (path.startswith(REGENERATED) and not path.endswith(".xml"))


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("base")
    ap.add_argument("--judul", default="Update Hihu Lomba")
    ap.add_argument("--keluar", default="update.md")
    ap.add_argument("--hapus", action="append", default=[],
                    help="file yang juga dihapus walau tidak ada di git (mis. gambar lama buatan script)")
    a = ap.parse_args()

    changes = []
    for line in git("diff", "--name-status", "--no-renames", f"{a.base}..HEAD").splitlines():
        status, path = line.split("\t", 1)
        if not skip(path) or (status[0] == "D" and not path.startswith(".github/")):
            changes.append((status[0], path))
    changes += [("D", path) for path in a.hapus if ("D", path) not in changes]
    if not changes:
        sys.exit("Tidak ada perubahan.")

    head = git("rev-parse", "--short", "HEAD").strip()
    out = [
        f"# {a.judul}",
        "",
        f"Dibuat dari commit {a.base} sampai {head}. Upload file ini ke akar repo; workflow",
        '"Terapkan update.md" menerapkannya, menggambar ulang maskot, lalu menjalankan build.',
        "",
    ]
    for status, path in changes:
        if status == "D":
            out += [f"### `{path}`", "```hapus", "```", ""]
            continue
        data = (ROOT / path).read_bytes()
        try:
            text = data.decode("utf-8")
            binary = "\x00" in text
        except UnicodeDecodeError:
            binary = True
        if binary:
            b64 = base64.b64encode(data).decode()
            body = "\n".join(b64[i:i + 100] for i in range(0, len(b64), 100))
            out += [f"### `{path}`", "```base64", body, "```", ""]
            continue
        longest = max([len(m.group(1)) for m in re.finditer(r"^[ \t]*(`{3,})", text, re.M)] + [2])
        fence = "`" * max(3, longest + 1)
        lang = LANG.get(Path(path).suffix, "")
        out += [f"### `{path}`", f"{fence}{lang}", text.rstrip("\n"), fence, ""]

    Path(a.keluar).write_text("\n".join(out), encoding="utf-8")
    size = Path(a.keluar).stat().st_size
    print(f"{a.keluar}: {len(changes)} file, {size / 1024:.0f} KB")
    return 0


if __name__ == "__main__":
    sys.exit(main())
