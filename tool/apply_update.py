#!/usr/bin/env python3
"""Menerapkan update.md ke repo, lalu menghapus update.md.

Dijalankan otomatis oleh workflow "Terapkan update.md" setiap kali update.md
di-upload ke akar repo. Bisa juga dijalankan manual:  python3 tool/apply_update.py update.md

Format update.md: setiap file adalah judul berisi path di dalam backtick,
diikuti satu blok kode berisi ISI LENGKAP file itu.

    ### `lib/ui/kit.dart`
    ```dart
    ...isi lengkap...
    ```

Jenis blok khusus (kata setelah backtick pembuka):
    base64  isi file biner (font, gambar) dalam base64
    hapus   file itu dihapus dari repo (isi blok diabaikan)

Blok boleh memakai pagar lebih panjang (````) supaya isi file yang sendirinya
berisi ``` (mis. README) tetap utuh. Judul H1 pertama dipakai sebagai pesan commit.

Demi keamanan, file berikut tidak pernah diubah lewat update.md: .github/
(workflow harus diubah manual), .git/, config.json, keystore, dan path di luar repo.
"""
from __future__ import annotations

import base64
import binascii
import os
import re
import sys
from pathlib import Path

HEADING = re.compile(r"^#{2,4}[ \t]+`([^`\n]+)`[^\n]*$")
FENCE = re.compile(r"^(`{3,}|~{3,})[ \t]*([^\n`]*?)[ \t]*$")
TITLE = re.compile(r"^#[ \t]+(.+?)[ \t]*$", re.M)


def blocked(path: str) -> str | None:
    p = Path(path)
    name = p.name.lower()
    if p.is_absolute() or ".." in p.parts or path.startswith(("/", "\\")):
        return "di luar repo"
    if path.startswith(".github/"):
        return "workflow diubah manual"
    if path.startswith(".git/") or path == ".git":
        return "folder git"
    if name == "config.json" or name.endswith((".jks", ".keystore", ".base64.txt")):
        return "berisi rahasia"
    if path in ("update.md",):
        return "file update itu sendiri"
    return None


def parse(md: str):
    """Mengembalikan daftar (path, jenis, isi). jenis: 'teks', 'base64', 'hapus'."""
    lines = md.split("\n")
    out = []
    i = 0
    while i < len(lines):
        h = HEADING.match(lines[i])
        if not h:
            i += 1
            continue
        path = h.group(1).strip().replace("\\", "/")
        while path.startswith("./"):
            path = path[2:]
        j = i + 1
        while j < len(lines) and not lines[j].strip():
            j += 1
        f = FENCE.match(lines[j]) if j < len(lines) else None
        if not f:
            i += 1
            continue
        fence, info = f.group(1), f.group(2).strip().lower()
        body = []
        k = j + 1
        closed = False
        while k < len(lines):
            line = lines[k]
            stripped = line.strip()
            if stripped and set(stripped) == {fence[0]} and len(stripped) >= len(fence) and line.startswith(fence[0]):
                closed = True
                break
            body.append(line)
            k += 1
        if not closed:
            sys.exit(f"Blok untuk {path} tidak ditutup. Pastikan update.md tersalin utuh.")
        kind = "base64" if info == "base64" else "hapus" if info in ("hapus", "delete") else "teks"
        out.append((path, kind, "\n".join(body)))
        i = k + 1
    return out


def main() -> int:
    src = Path(sys.argv[1] if len(sys.argv) > 1 else "update.md")
    if not src.exists():
        print(f"{src} tidak ada; tidak ada yang diterapkan.")
        return 0
    md = src.read_text(encoding="utf-8").replace("\r\n", "\n")
    entries = parse(md)
    if not entries:
        sys.exit("Tidak ada file di update.md. Format: judul ### `path` lalu blok kode berisi isi file.")

    written, deleted, skipped = [], [], []
    for path, kind, body in entries:
        reason = blocked(path)
        if reason:
            skipped.append(f"{path} ({reason})")
            continue
        p = Path(path)
        if kind == "hapus":
            if p.exists():
                p.unlink()
                deleted.append(path)
            continue
        p.parent.mkdir(parents=True, exist_ok=True)
        if kind == "base64":
            try:
                data = base64.b64decode("".join(body.split()), validate=True)
            except (binascii.Error, ValueError):
                sys.exit(f"Isi base64 untuk {path} rusak. Pastikan update.md tersalin utuh.")
            p.write_bytes(data)
        else:
            p.write_text(body.rstrip("\n") + "\n", encoding="utf-8")
        written.append(path)

    if not written and not deleted:
        sys.exit("Semua file di update.md dilewati; tidak ada yang berubah.")

    src.unlink()
    title = TITLE.search(md)
    judul = title.group(1) if title else "Terapkan update.md"

    lines = [f"### {judul}", "", f"{len(written)} file ditulis, {len(deleted)} dihapus, {len(skipped)} dilewati.", ""]
    lines += [f"- ditulis: `{w}`" for w in written]
    lines += [f"- dihapus: `{d}`" for d in deleted]
    lines += [f"- dilewati: `{s}`" for s in skipped]
    report = "\n".join(lines)
    print(report)
    if os.environ.get("GITHUB_STEP_SUMMARY"):
        with open(os.environ["GITHUB_STEP_SUMMARY"], "a", encoding="utf-8") as fh:
            fh.write(report + "\n")
    if os.environ.get("GITHUB_OUTPUT"):
        with open(os.environ["GITHUB_OUTPUT"], "a", encoding="utf-8") as fh:
            fh.write(f"judul={judul.replace(chr(10), ' ')}\n")
    return 0


if __name__ == "__main__":
    sys.exit(main())
