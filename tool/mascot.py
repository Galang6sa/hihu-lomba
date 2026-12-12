#!/usr/bin/env python3
"""Sumber tunggal trio maskot dan ikon app Hihu Lomba.

Trio: Semi (semanggi biru, wajah tim), Heksa (segi enam lime, si kalem pencatat),
dan Koko (kartu lomba coral, si heboh). Ketiganya dipakai di app; siapa tampil di
mana diatur di kode UI (lihat docs/desain.md). IKON_APP memilih ikon launcher:
"semi", "heksa", "koko", atau "trio". Commit perubahan script ini; workflow
"Terapkan update.md" menjalankannya dan membuat build baru.

Satu spesifikasi bentuk dipakai untuk semua keluaran, jadi gambar di app,
pratinjau, dan ikon selalu sama:
  * lib/ui/mascot_data.dart      (dibaca _MascotPainter di Flutter, ketiga maskot)
  * assets/launcher/res/...      (ikon launcher Android, disalin patch_android.py)
  * docs/gambar/maskot.png       (semua pose ketiga maskot)
  * docs/gambar/trio.png         (contoh tampil bersama)
  * docs/gambar/ikon.png, opsi-ikon.png
  * assets/ikon/*.png              (pratinjau ikon pilihan di Akun > Ikon app)

Jalankan:  python3 tool/mascot.py   (butuh: pip install cairocffi)

Gaya: bentuk dasar datar tanpa garis tepi, bayangan, pipi merah, atau kilau.
Karakter datang dari bentuk badan dan mata (putih besar, pupil menempel di tepi
sesuai arah pandang, ukuran mata boleh beda).

Kanvas 300 x 300, lantai di y = 262. Path hanya memakai perintah absolut
M, L, C, Q, Z, ditambah E (elips: cx cy rx ry) supaya parser di Dart kecil.
"""
from __future__ import annotations

import math
import pathlib
import sys

IKON_APP = "semi"

ROOT = pathlib.Path(__file__).resolve().parent.parent

INK = "#17161B"
LIME = "#D2FC59"
BLUE = "#3760F9"
LAVENDER = "#DAD9FB"
LAVENDER_DEEP = "#B9B7F7"
CORAL = "#FF7B67"
WHITE = "#FFFFFF"
PAPER = "#F3F3F7"

POSES = ["normal", "halo", "senang", "mikir", "panik", "tidur", "juara", "baca"]
POSE_LABELS = {
    "normal": "Normal", "halo": "Halo", "senang": "Senang", "mikir": "Mikir",
    "panik": "Panik", "tidur": "Tidur", "juara": "Juara", "baca": "Baca",
}

# Warna bersama. Badan dan bagian khusus diatur per maskot.
_ACC_LIGHT = {"eyeWhite": WHITE, "pupil": INK, "eyeStroke": INK, "mouth": INK, "mark": INK, "drop": BLUE,
              "c1": LIME, "c2": CORAL, "c3": BLUE, "trophy": LIME, "trophyMark": INK,
              "paper": WHITE, "paperLine": LAVENDER_DEEP}
_ACC_DARK = {"eyeWhite": WHITE, "pupil": INK, "eyeStroke": INK, "mouth": INK, "mark": LAVENDER, "drop": "#8FA6FF",
             "c1": LIME, "c2": CORAL, "c3": LAVENDER, "trophy": LIME, "trophyMark": INK,
             "paper": WHITE, "paperLine": LAVENDER_DEEP}


# ---------------------------------------------------------------------------
# Pembangun path. Transformasi langsung diterapkan ke koordinat, jadi Dart
# hanya menggambar titik jadi.
# ---------------------------------------------------------------------------

class P:
    def __init__(self, ox=0.0, oy=0.0, rot=0.0, sx=1.0, sy=1.0, pivot=(0.0, 0.0)):
        self.cmds: list[tuple] = []
        self.ox, self.oy, self.rot, self.sx, self.sy, self.pivot = ox, oy, rot, sx, sy, pivot

    def _t(self, x, y):
        px, py = self.pivot
        x, y = (x - px) * self.sx, (y - py) * self.sy
        a = math.radians(self.rot)
        x, y = x * math.cos(a) - y * math.sin(a), x * math.sin(a) + y * math.cos(a)
        return x + px + self.ox, y + py + self.oy

    def M(self, x, y):
        self.cmds.append(("M", *self._t(x, y)))
        return self

    def L(self, x, y):
        self.cmds.append(("L", *self._t(x, y)))
        return self

    def C(self, x1, y1, x2, y2, x, y):
        self.cmds.append(("C", *self._t(x1, y1), *self._t(x2, y2), *self._t(x, y)))
        return self

    def Q(self, x1, y1, x, y):
        self.cmds.append(("Q", *self._t(x1, y1), *self._t(x, y)))
        return self

    def Z(self):
        self.cmds.append(("Z",))
        return self

    def E(self, cx, cy, rx, ry):
        x, y = self._t(cx, cy)
        self.cmds.append(("E", x, y, rx * abs(self.sx), ry * abs(self.sy)))
        return self

    def poly(self, pts, close=True):
        self.M(*pts[0])
        for p in pts[1:]:
            self.L(*p)
        return self.Z() if close else self

    def d(self) -> str:
        out = []
        for c in self.cmds:
            out.append(c[0])
            out.extend(f"{v:.1f}".rstrip("0").rstrip(".") for v in c[1:])
        return " ".join(out)


class Layer:
    """prop=True menandai hiasan (konfeti, tanda tanya, zz, tetes keringat). Saat tampil
    bersama (duo/trio), hiasan hanya digambar pada maskot paling depan supaya tidak ramai."""

    def __init__(self, role: str, path: P | None = None, stroke: float = 0.0, alpha: float = 1.0, prop=False):
        self.role, self.path, self.stroke, self.alpha, self.prop = role, path or P(), stroke, alpha, prop


def deco(role: str, path: P, stroke: float = 0.0) -> Layer:
    return Layer(role, path, stroke=stroke, prop=True)


EYES = Layer("eyes")  # penanda: mata digambar di posisi ini


def look(dx, dy):
    """Arah pandang sebagai vektor satuan (0, 0 = lurus ke depan)."""
    n = math.hypot(dx, dy)
    return (0.0, 0.0) if n == 0 else (round(dx / n, 3), round(dy / n, 3))


class Pose:
    """eyes = (gaya, arah x, arah y). Gaya: open, lid, wide, happy, closed, none."""

    def __init__(self, name, layers, eyes=("open", 0.0, 0.0), tilt=0.0):
        style, dx, dy = eyes
        self.name, self.layers, self.tilt = name, layers, tilt
        self.eyes = (style, *look(dx, dy))
        self.label = POSE_LABELS.get(name, name)


# ---------------------------------------------------------------------------
# Bentuk bersama
# ---------------------------------------------------------------------------

def capsule(x1, y1, x2, y2, w, **tf) -> P:
    """Batang berujung bulat dari (x1, y1) ke (x2, y2)."""
    r = w / 2
    dx, dy = x2 - x1, y2 - y1
    length = math.hypot(dx, dy) or 1
    ux, uy = dx / length, dy / length
    nx, ny = -uy, ux
    k = 0.5523 * r
    a = (x1 + nx * r, y1 + ny * r)
    b = (x2 + nx * r, y2 + ny * r)
    c = (x2 - nx * r, y2 - ny * r)
    d = (x1 - nx * r, y1 - ny * r)
    t2 = (x2 + ux * r, y2 + uy * r)
    t1 = (x1 - ux * r, y1 - uy * r)
    p = P(**tf).M(*a).L(*b)
    p.C(b[0] + ux * k, b[1] + uy * k, t2[0] + nx * k, t2[1] + ny * k, *t2)
    p.C(t2[0] - nx * k, t2[1] - ny * k, c[0] + ux * k, c[1] + uy * k, *c)
    p.L(*d)
    p.C(d[0] - ux * k, d[1] - uy * k, t1[0] - nx * k, t1[1] - ny * k, *t1)
    p.C(t1[0] + nx * k, t1[1] + ny * k, a[0] - ux * k, a[1] - uy * k, *a)
    return p.Z()


def rrect(x0, y0, x1, y1, r, p: P | None = None, top=True, bottom=True) -> P:
    p = p or P()
    k = 0.5523
    rt = r if top else 0.0
    rb = r if bottom else 0.0
    p.M(x0 + rt, y0).L(x1 - rt, y0)
    if rt:
        p.C(x1 - rt + rt * k, y0, x1, y0 + rt - rt * k, x1, y0 + rt)
    p.L(x1, y1 - rb)
    if rb:
        p.C(x1, y1 - rb + rb * k, x1 - rb + rb * k, y1, x1 - rb, y1)
    p.L(x0 + rb, y1)
    if rb:
        p.C(x0 + rb - rb * k, y1, x0, y1 - rb + rb * k, x0, y1 - rb)
    p.L(x0, y0 + rt)
    if rt:
        p.C(x0, y0 + rt - rt * k, x0 + rt - rt * k, y0, x0 + rt, y0)
    return p.Z()


def arc(cx, cy, r, a0, a1, p: P | None = None) -> P:
    """Busur lingkaran (derajat, searah jarum jam di layar) sebagai kurva kubik."""
    p = p or P()
    steps = max(1, math.ceil(abs(a1 - a0) / 90))
    da = (a1 - a0) / steps
    a = math.radians(a0)
    p.M(cx + r * math.cos(a), cy + r * math.sin(a))
    for i in range(steps):
        s, e = math.radians(a0 + da * i), math.radians(a0 + da * (i + 1))
        k = 4 / 3 * math.tan((e - s) / 4) * r
        p.C(cx + r * math.cos(s) - k * math.sin(s), cy + r * math.sin(s) + k * math.cos(s),
            cx + r * math.cos(e) + k * math.sin(e), cy + r * math.sin(e) - k * math.cos(e),
            cx + r * math.cos(e), cy + r * math.sin(e))
    return p


def smile(cx, cy, w, depth) -> P:
    return P().M(cx - w, cy).Q(cx, cy + depth, cx + w, cy)


def open_mouth(cx, cy, w, h) -> P:
    """Mulut terbuka berbentuk D (atas datar)."""
    return P().M(cx - w, cy).L(cx + w, cy).C(cx + w, cy + h * 1.33, cx - w, cy + h * 1.33, cx - w, cy).Z()


def wobble(cx, cy, w, amp=4.0, waves=3) -> P:
    p = P().M(cx - w, cy)
    seg = 2 * w / (waves * 2)
    x = cx - w
    for i in range(waves * 2):
        p.Q(x + seg / 2, cy + (amp if i % 2 else -amp), x + seg, cy)
        x += seg
    return p


def qmark(x, y, s=1.0) -> tuple[P, P]:
    hook = (P().M(x - 11 * s, y - 6 * s).C(x - 11 * s, y - 22 * s, x + 12 * s, y - 24 * s, x + 12 * s, y - 8 * s)
            .C(x + 12 * s, y + 2 * s, x, y + 2 * s, x, y + 13 * s))
    return hook, P().E(x, y + 26 * s, 5 * s, 5 * s)


def zz(cx, cy, s) -> P:
    return P().M(cx - s, cy - s).L(cx + s, cy - s).L(cx - s, cy + s).L(cx + s, cy + s)


def drop(cx, cy, s) -> P:
    return (P().M(cx, cy - s * 1.6).C(cx + s * 0.4, cy - s * 0.7, cx + s, cy - s * 0.1, cx + s, cy + s * 0.45)
            .C(cx + s, cy + s * 1.05, cx + s * 0.55, cy + s * 1.4, cx, cy + s * 1.4)
            .C(cx - s * 0.55, cy + s * 1.4, cx - s, cy + s * 1.05, cx - s, cy + s * 0.45)
            .C(cx - s, cy - s * 0.1, cx - s * 0.4, cy - s * 0.7, cx, cy - s * 1.6).Z())


def spiral(cx, cy, r, turns=2.25) -> P:
    p = P()
    n = int(turns * 24)
    for i in range(n + 1):
        t = i / n
        a = t * turns * 2 * math.pi - math.pi / 2
        rr = 2 + (r - 2) * t
        x, y = cx + rr * math.cos(a), cy + rr * math.sin(a)
        p.M(x, y) if i == 0 else p.L(x, y)
    return p


def waves(x, y) -> P:
    """Dua busur kecil: tanda gerak melambai."""
    p = arc(x, y, 12, -70, 10)
    return arc(x, y, 24, -70, 10, p)


def crown(cx, base, w, h, rot=0.0) -> P:
    return P(rot=rot, pivot=(cx, base)).poly([(cx - w / 2, base), (cx - w / 2, base - h * 0.62), (cx - w / 4, base - h * 0.3), (cx, base - h),
                     (cx + w / 4, base - h * 0.3), (cx + w / 2, base - h * 0.62), (cx + w / 2, base)])


def confetti(spots) -> list[Layer]:
    """spots: (jenis, peran warna, x, y, ukuran, sudut). jenis: dot, dash, tri."""
    out = []
    for kind, role, x, y, s, ang in spots:
        if kind == "dot":
            out.append(deco(role, P().E(x, y, s, s)))
        elif kind == "dash":
            a = math.radians(ang)
            dx, dy = math.cos(a) * s, math.sin(a) * s
            out.append(deco(role, capsule(x - dx, y - dy, x + dx, y + dy, 7)))
        else:
            out.append(deco(role, P(rot=ang, pivot=(x, y)).poly([(x, y - s), (x + s * 0.9, y + s * 0.6),
                                                                  (x - s * 0.9, y + s * 0.6)])))
    return out


def trophy(cx, top, s=1.0) -> list[Layer]:
    """Piala lime dengan bintang tinta; lebar sekitar 92 x s."""
    def t(x, y):
        return cx + (x - 150) * s, top + (y - 176) * s
    cup = P()
    cup.M(*t(116, 176)).L(*t(184, 176)).C(*t(184, 214), *t(170, 228), *t(150, 228)) \
        .C(*t(130, 228), *t(116, 214), *t(116, 176)).Z()
    cup.M(*t(143, 226)).L(*t(157, 226)).L(*t(160, 242)).L(*t(140, 242)).Z()
    cup.M(*t(126, 242)).L(*t(174, 242)).L(*t(174, 254)).L(*t(126, 254)).Z()
    handles = P().M(*t(118, 184)).C(*t(98, 182), *t(96, 206), *t(122, 208)) \
        .M(*t(182, 184)).C(*t(202, 182), *t(204, 206), *t(178, 208))
    star = P()
    pts = []
    for i in range(10):
        a = -math.pi / 2 + i * math.pi / 5
        rr = 11 if i % 2 == 0 else 5
        pts.append(t(150 + rr * math.cos(a), 199 + rr * math.sin(a)))
    star.poly(pts)
    return [Layer("trophy", handles, stroke=8 * s), Layer("trophy", cup), Layer("trophyMark", star)]


def book(cx, top) -> list[Layer]:
    ox, oy = cx - 150, top - 184
    b = P(ox=ox, oy=oy).M(104, 184).Q(127, 174, 150, 184).Q(173, 174, 196, 184).L(196, 238) \
        .Q(173, 228, 150, 238).Q(127, 228, 104, 238).Z()
    lines = P(ox=ox, oy=oy)
    for y in (200, 212, 224):
        lines.M(114, y).Q(126, y - 4, 140, y)
        lines.M(160, y).Q(174, y - 4, 186, y)
    lines.M(150, 188).L(150, 234)
    return [Layer("paper", b), Layer("paperLine", lines, stroke=4)]


# ---------------------------------------------------------------------------
# Maskot
# ---------------------------------------------------------------------------

class Species:
    key = ""
    name = ""
    concept = ""
    eye_mode = "sclera"       # "sclera" (mata putih + pupil) atau "dot" (mata titik tinta)
    eye_spots = ((127.0, 146.0, 22.0), (173.0, 146.0, 22.0))  # x, y, jari-jari
    pupil_ratio = 0.5         # jari-jari pupil terhadap mata
    lid_cut = 0.12            # gaya "lid": bagian atas mata terpotong datar di y - r x lid_cut
    arc = (0.78, 0.5, 7.0)    # mata senang/tidur: lebar setengah dan tinggi (x jari-jari), tebal garis
    icon_bg = LIME
    icon_tf = (-40.0, 70.0, 1.25)
    icon_look = (0.7, -0.7)
    light: dict = {}
    dark: dict = {}

    def colors(self, variant):
        base = dict(_ACC_LIGHT if variant == "terang" else _ACC_DARK)
        base.update(self.light if variant == "terang" else self.dark)
        return base

    def pose(self, name) -> Pose:
        raise NotImplementedError

    def icon_layers(self) -> list:
        raise NotImplementedError


class Semi(Species):
    """Semanggi: empat lingkaran yang menyatu. Tanpa tangan dan kaki."""
    key = "semi"
    name = "Semi"
    concept = "Semanggi biru, wajah tim: empat lingkaran menyatu. Ramah, mata beda ukuran, suka melirik"
    eye_spots = ((121.0, 152.0, 25.0), (172.0, 146.0, 30.0))
    pupil_ratio = 0.48
    arc = (0.72, 0.5, 8.0)
    icon_bg = LIME
    icon_tf = (-44.0, -40.0, 1.42)
    light = {"body": BLUE}
    dark = {"body": "#4A6DFF"}
    LOBES = ((104.0, 118.0), (196.0, 118.0), (104.0, 208.0), (196.0, 208.0))
    R = 52.0

    def body(self, squash=1.0) -> list[Layer]:
        p = P(sy=squash, pivot=(150, 262))
        for x, y in self.LOBES:
            p.E(x, y, self.R, self.R)
        return [Layer("body", p.E(150, 163, 66, 60))]

    def icon_layers(self):
        return self.body() + [EYES]

    def pose(self, name) -> Pose:
        b = self.body()
        if name == "normal":
            return Pose(name, b + [EYES], ("open", 1, -1))
        if name == "halo":
            return Pose(name, b + [EYES, Layer("mouth", open_mouth(148, 192, 13, 10)),
                                   deco("mark", waves(246, 58), stroke=6)], ("open", 0.25, 0.35), tilt=-8)
        if name == "senang":
            return Pose(name, self.body(1.04) + [EYES, Layer("mouth", open_mouth(147, 194, 21, 15))] + confetti([
                ("dot", "c1", 40, 70, 7, 0), ("dash", "c2", 258, 46, 11, 30), ("tri", "c1", 270, 120, 10, 15),
                ("dash", "c3", 30, 140, 9, -40), ("dot", "c2", 64, 30, 5, 0)]), ("happy", 0, 0))
        if name == "mikir":
            hook, dot = qmark(250, 52)
            return Pose(name, b + [EYES, Layer("mouth", P().M(152, 200).L(168, 196), stroke=6),
                                   deco("mark", hook, stroke=7), deco("mark", dot)], ("open", -0.8, -1), tilt=-6)
        if name == "panik":
            (lx, ly, lr), (rx, ry, rr) = self.eye_spots
            return Pose(name, b + [Layer("eyeWhite", P().E(lx, ly, lr + 2, lr + 2).E(rx, ry, rr + 2, rr + 2)),
                                   Layer("pupil", P().E(lx + 3, ly - 2, 6.5, 6.5)),
                                   Layer("pupil", spiral(rx, ry, rr - 6), stroke=4.5),
                                   Layer("mouth", wobble(148, 200, 17), stroke=6),
                                   deco("drop", drop(246, 72, 11))], ("none", 0, 0))
        if name == "tidur":
            return Pose(name, self.body(0.96) + [EYES, Layer("mouth", P().E(150, 198, 6, 7)),
                                                 deco("mark", zz(232, 70, 8), stroke=5),
                                                 deco("mark", zz(260, 36, 11), stroke=6)], ("closed", 0, 0))
        if name == "juara":
            return Pose(name, self.body(1.04) + [Layer("trophy", crown(112, 74, 66, 48, rot=-16)), EYES,
                                                Layer("mouth", open_mouth(147, 194, 21, 15))] + confetti([
                ("dot", "c2", 40, 76, 7, 0), ("dash", "c3", 262, 52, 11, -30), ("tri", "c1", 268, 132, 10, -10),
                ("dash", "c1", 34, 150, 9, 40), ("dot", "c3", 238, 18, 5, 0)]), ("happy", 0, 0))
        if name == "baca":
            return Pose(name, b + [EYES] + book(150, 196), ("lid", 0.1, 1))
        raise KeyError(name)


class Heksa(Species):
    """Segi enam lime bersudut bulat. Mata titik, tanpa tangan dan kaki."""
    key = "heksa"
    name = "Heksa"
    concept = "Segi enam lime, si kalem: rapi mencatat dan mengurus tugas harian. Mata titik"
    eye_mode = "dot"
    eye_spots = ((123.0, 146.0, 13.5), (177.0, 146.0, 13.5))
    lid_cut = 0.0
    arc = (1.3, 0.55, 7.0)
    icon_bg = INK
    icon_tf = (-40.0, -26.0, 1.38)
    icon_look = (0.8, -0.6)
    light = {"body": LIME}
    dark = {"body": LIME}

    @staticmethod
    def hexagon(squash=1.0, cx=150.0, cy=168.0, size=108.0, rad=26.0) -> P:
        pts = [(cx + size * math.cos(math.radians(a)), cy + size * math.sin(math.radians(a)))
               for a in (0, 60, 120, 180, 240, 300)]
        p = P(sy=squash, pivot=(150, 262))
        n = len(pts)
        for i in range(n):
            prev, cur, nxt = pts[i - 1], pts[i], pts[(i + 1) % n]
            def toward(a, b, d):
                length = math.hypot(b[0] - a[0], b[1] - a[1])
                return a[0] + (b[0] - a[0]) * d / length, a[1] + (b[1] - a[1]) * d / length
            a = toward(cur, prev, rad)
            b = toward(cur, nxt, rad)
            if i == 0:
                p.M(*a)
            else:
                p.L(*a)
            p.Q(cur[0], cur[1], *b)
        return p.Z()

    def body(self, squash=1.0) -> list[Layer]:
        return [Layer("body", self.hexagon(squash))]

    def icon_layers(self):
        return self.body() + [EYES]

    def pose(self, name) -> Pose:
        b = self.body()
        if name == "normal":
            return Pose(name, b + [EYES, Layer("mouth", smile(150, 180, 9, 7), stroke=6)], ("open", 0.5, -0.3))
        if name == "halo":
            return Pose(name, b + [EYES, Layer("mouth", open_mouth(150, 178, 13, 10)),
                                   deco("mark", waves(246, 62), stroke=6)], ("open", 0, 0), tilt=8)
        if name == "senang":
            return Pose(name, self.body(1.04) + [EYES, Layer("mouth", open_mouth(150, 176, 20, 15))] + confetti([
                ("dot", "c2", 38, 70, 7, 0), ("dash", "c3", 258, 52, 11, 30), ("tri", "c2", 272, 130, 10, 15),
                ("dash", "c3", 30, 150, 9, -40)]), ("happy", 0, 0))
        if name == "mikir":
            hook, dot = qmark(252, 50)
            return Pose(name, b + [EYES, Layer("mouth", P().M(152, 184).L(168, 180), stroke=6),
                                   deco("mark", hook, stroke=7), deco("mark", dot)], ("open", -0.8, -1), tilt=-6)
        if name == "panik":
            return Pose(name, self.body(0.97) + [EYES, Layer("mouth", wobble(150, 190, 17), stroke=6),
                                                 deco("drop", drop(246, 74, 11))], ("wide", 0, 0))
        if name == "tidur":
            return Pose(name, self.body(0.96) + [EYES, Layer("mouth", P().E(150, 186, 6, 7)),
                                                 deco("mark", zz(234, 66, 8), stroke=5),
                                                 deco("mark", zz(262, 32, 11), stroke=6)], ("closed", 0, 0))
        if name == "juara":
            return Pose(name, self.body(1.04) + [EYES, Layer("mouth", open_mouth(150, 176, 20, 15)),
                                                 Layer("c3", crown(150, 78, 70, 50, rot=8))] + confetti([
                ("dot", "c3", 36, 76, 7, 0), ("dash", "c2", 262, 56, 11, -30), ("tri", "c3", 272, 140, 10, -10),
                ("dash", "c2", 30, 156, 9, 40)]), ("happy", 0, 0))
        if name == "baca":
            return Pose(name, b + [EYES] + book(150, 190), ("lid", 0, 1))
        raise KeyError(name)


class Koko(Species):
    """Kartu lomba yang hidup: kotak membulat tegak, tanpa tangan dan kaki. Kedua mata menempel."""
    key = "koko"
    name = "Koko"
    concept = "Kartu lomba coral, si heboh: gampang panik, paling semangat merayakan. Matanya menempel"
    eye_spots = ((129.0, 130.0, 21.0), (171.0, 130.0, 21.0))  # jarak pusat = 2 x jari-jari: menempel
    pupil_ratio = 0.46
    arc = (0.8, 0.5, 6.5)
    icon_bg = BLUE
    icon_tf = (-36.0, 2.0, 1.3)
    light = {"body": CORAL}
    dark = {"body": CORAL}

    @staticmethod
    def card(squash=1.0) -> P:
        return rrect(80, 66, 220, 262, 40, P(sy=squash, pivot=(150, 262)))

    def body(self, squash=1.0) -> list[Layer]:
        return [Layer("body", self.card(squash))]

    def icon_layers(self):
        return self.body() + [EYES]

    def pose(self, name) -> Pose:
        b = self.body()
        if name == "normal":
            return Pose(name, b + [EYES, Layer("mouth", smile(150, 174, 10, 8), stroke=6)], ("open", 0.4, 0.25))
        if name == "halo":
            return Pose(name, b + [EYES, Layer("mouth", open_mouth(150, 170, 13, 11)),
                                   deco("mark", waves(246, 66), stroke=6)], ("open", 0, 0), tilt=-7)
        if name == "senang":
            return Pose(name, self.body(1.04) + [EYES, Layer("mouth", open_mouth(150, 168, 19, 14))] +
                        confetti([("dot", "c1", 52, 54, 7, 0), ("dash", "c3", 248, 46, 11, 30),
                                  ("tri", "c1", 268, 160, 10, 15), ("dash", "c3", 30, 160, 9, -40)]), ("happy", 0, 0))
        if name == "mikir":
            hook, dot = qmark(256, 54)
            return Pose(name, b + [EYES, Layer("mouth", P().M(144, 180).L(160, 176), stroke=6),
                                   deco("mark", hook, stroke=7), deco("mark", dot)], ("open", -0.7, -1), tilt=-5)
        if name == "panik":
            return Pose(name, self.body(0.98) + [EYES, Layer("mouth", P().E(150, 182, 9, 11)),
                                                 deco("drop", drop(248, 58, 11))], ("wide", 0, 0))
        if name == "tidur":
            return Pose(name, self.body(0.97) + [EYES, Layer("mouth", P().E(150, 178, 5, 6)),
                                                 deco("mark", zz(240, 60, 8), stroke=5),
                                                 deco("mark", zz(266, 30, 10), stroke=6)], ("closed", 0, 0))
        if name == "juara":
            return Pose(name, self.body(1.04) + [Layer("trophy", crown(150, 66, 72, 52, rot=-8)), EYES,
                                                 Layer("mouth", open_mouth(150, 168, 19, 14))] +
                        confetti([("dot", "c3", 46, 56, 7, 0), ("dash", "c2", 256, 50, 11, -30),
                                  ("dash", "c1", 30, 160, 9, 40), ("tri", "c3", 270, 160, 10, -10)]), ("happy", 0, 0))
        if name == "baca":
            return Pose(name, b + [EYES] + book(150, 184), ("lid", 0, 1))
        raise KeyError(name)


SPECIES = {s.key: s for s in (Semi(), Heksa(), Koko())}


# ---------------------------------------------------------------------------
# Render cairo (pratinjau dan ikon). Harus sama dengan _MascotPainter di Dart.
# ---------------------------------------------------------------------------

def hex_rgb(h):
    h = h.lstrip("#")
    return tuple(int(h[i:i + 2], 16) / 255 for i in (0, 2, 4))


def trace(ctx, path: P):
    for c in path.cmds:
        k = c[0]
        if k == "M":
            ctx.move_to(c[1], c[2])
        elif k == "L":
            ctx.line_to(c[1], c[2])
        elif k == "C":
            ctx.curve_to(*c[1:])
        elif k == "Q":
            x0, y0 = ctx.get_current_point()
            x1, y1, x, y = c[1:]
            ctx.curve_to(x0 + 2 / 3 * (x1 - x0), y0 + 2 / 3 * (y1 - y0),
                         x + 2 / 3 * (x1 - x), y + 2 / 3 * (y1 - y), x, y)
        elif k == "Z":
            ctx.close_path()
        elif k == "E":
            cx, cy, rx, ry = c[1:]
            ctx.new_sub_path()
            ctx.save()
            ctx.translate(cx, cy)
            ctx.scale(rx, ry)
            ctx.arc(0, 0, 1, 0, 2 * math.pi)
            ctx.restore()
            ctx.close_path()


def draw_layer(ctx, layer: Layer, colors):
    ctx.new_path()
    trace(ctx, layer.path)
    r, g, b = hex_rgb(colors.get(layer.role, "#FF00FF"))
    ctx.set_source_rgba(r, g, b, layer.alpha)
    if layer.stroke > 0:
        ctx.set_line_width(layer.stroke)
        ctx.set_line_cap(1)
        ctx.set_line_join(1)
        ctx.stroke()
    else:
        ctx.fill()


def _fill(ctx, colors, role, mono, punch=False):
    if mono:
        ctx.save()
        if punch:
            ctx.set_operator(0)  # CLEAR: lubang di siluet
        else:
            ctx.set_source_rgb(0, 0, 0)
        ctx.fill()
        ctx.restore()
    else:
        ctx.set_source_rgb(*hex_rgb(colors[role]))
        ctx.fill()


def draw_eyes(ctx, sp: Species, eyes, colors, mono=False):
    style, dx, dy = eyes
    if style == "none":
        return
    half_k, lift_k, width = sp.arc
    for (ex, ey, r) in sp.eye_spots:
        ctx.new_path()
        if style in ("happy", "closed"):
            half = r * half_k
            lift = half * lift_k * 2
            if style == "happy":
                ctx.move_to(ex - half, ey + lift / 2)
                ctx.curve_to(ex - half * 0.6, ey - lift, ex + half * 0.6, ey - lift, ex + half, ey + lift / 2)
            else:
                ctx.move_to(ex - half, ey)
                ctx.curve_to(ex - half * 0.6, ey + lift, ex + half * 0.6, ey + lift, ex + half, ey)
            ctx.set_line_width(width)
            ctx.set_line_cap(1)
            if mono:
                ctx.save()
                ctx.set_operator(0)
                ctx.stroke()
                ctx.restore()
            else:
                ctx.set_source_rgb(*hex_rgb(colors["eyeStroke"]))
                ctx.stroke()
            continue
        ctx.save()
        if style == "lid":
            ctx.rectangle(ex - r * 2, ey - r * sp.lid_cut, r * 4, r * 3)
            ctx.clip()
        if style == "wide":
            rw = r * (1.12 if sp.eye_mode == "sclera" else 1.75)
            ctx.arc(ex, ey, rw, 0, 2 * math.pi)
            _fill(ctx, colors, "eyeWhite", mono, punch=True)
            ctx.arc(ex, ey, rw * 0.28, 0, 2 * math.pi)
            _fill(ctx, colors, "pupil", mono)
        elif sp.eye_mode == "sclera":
            ctx.arc(ex, ey, r, 0, 2 * math.pi)
            _fill(ctx, colors, "eyeWhite", mono, punch=True)
            pr = r * sp.pupil_ratio
            ctx.arc(ex + dx * (r - pr), ey + dy * (r - pr), pr, 0, 2 * math.pi)
            _fill(ctx, colors, "pupil", mono)
        else:
            ctx.save()
            ctx.translate(ex + dx * r * 0.35, ey + dy * r * 0.35)
            ctx.scale(1, 1.15)
            ctx.arc(0, 0, r, 0, 2 * math.pi)
            ctx.restore()
            _fill(ctx, colors, "pupil", mono, punch=True)
        ctx.restore()


def draw_pose(ctx, sp: Species, pose: Pose, variant="terang", props=True, look_at=None):
    colors = sp.colors(variant)
    eyes = pose.eyes
    if look_at is not None and eyes[0] in ("open", "lid"):
        eyes = (eyes[0], *look(*look_at))
    if pose.tilt:
        ctx.translate(150, 262)
        ctx.rotate(math.radians(pose.tilt))
        ctx.translate(-150, -262)
    for layer in pose.layers:
        if layer.role == "eyes":
            draw_eyes(ctx, sp, eyes, colors)
        elif props or not layer.prop:
            draw_layer(ctx, layer, colors)


def group_layout(n, size):
    """Sama dengan MascotGroup di Dart: (kiri, ukuran) tiap anggota, dan urutan gambar."""
    front = n // 2 if n % 2 else n - 1
    sizes = [size if (i == front or n < 3) else size * GROUP_SIDE for i in range(n)]
    lefts, x = [], 0.0
    for sz in sizes:
        lefts.append(x)
        x += sz * (1 - GROUP_OVERLAP)
    width = lefts[-1] + sizes[-1]
    order = [i for i in range(n) if i != front] + [front]
    return lefts, sizes, width, order, front


GROUP_SIDE = 0.8      # anggota samping lebih kecil (trio)
GROUP_OVERLAP = 0.42  # kotak tiap maskot saling tumpuk 42% (badan saling menempel)


def draw_group(ctx, members, x, y, size, variant="terang"):
    """members: daftar (kunci maskot, pose). Hiasan hanya untuk anggota depan;
    anggota lain melirik ke arah anggota depan."""
    lefts, sizes, width, order, front = group_layout(len(members), size)
    for i in order:
        key, pose_name = members[i]
        sp = SPECIES[key]
        sz = sizes[i]
        look_at = None if i == front else ((0.85, -0.35) if i < front else (-0.85, -0.35))
        ctx.save()
        ctx.translate(x + lefts[i], y + size - sz)
        ctx.scale(sz / 300, sz / 300)
        draw_pose(ctx, sp, sp.pose(pose_name), variant, props=(i == front), look_at=look_at)
        ctx.restore()
    return width


def squircle(ctx, x, y, s, n=5.0):
    pts = []
    for i in range(361):
        t = math.radians(i)
        c, si = math.cos(t), math.sin(t)
        px = abs(c) ** (2 / n) * (1 if c >= 0 else -1)
        py = abs(si) ** (2 / n) * (1 if si >= 0 else -1)
        pts.append((x + s / 2 + px * s / 2, y + s / 2 + py * s / 2))
    ctx.move_to(*pts[0])
    for p in pts[1:]:
        ctx.line_to(*p)
    ctx.close_path()


def icon_foreground(ctx, key: str, size, mono=False):
    """Ikon: satu maskot mengintip dari kiri bawah, atau trio mengintip dari bawah."""
    if key == "trio":
        _trio_foreground(ctx, size, mono)
        return
    sp = SPECIES[key]
    variant = "gelap" if sp.icon_bg == INK else "terang"
    colors = sp.colors(variant)
    tx, ty, sc = sp.icon_tf
    ctx.save()
    ctx.scale(size / 300, size / 300)
    ctx.translate(tx, ty)
    ctx.scale(sc, sc)
    _icon_body(ctx, sp, colors, sp.icon_look, mono)
    ctx.restore()


def _icon_body(ctx, sp, colors, gaze, mono):
    for layer in sp.icon_layers():
        if layer.role == "eyes":
            draw_eyes(ctx, sp, ("open", *look(*gaze)), colors, mono=mono)
        elif mono:
            ctx.new_path()
            trace(ctx, layer.path)
            ctx.set_source_rgb(0, 0, 0)
            ctx.fill()
        else:
            draw_layer(ctx, layer, colors)


# Trio di ikon: (kunci, geser x, geser y, skala, arah pandang). Semi di depan.
TRIO_ICON = (("heksa", -66.0, 104.0, 0.8, (0.9, -0.45)),
             ("koko", 112.0, 95.0, 0.9, (-0.9, -0.45)),
             ("semi", 22.0, 86.0, 0.86, (0.2, -1.0)))
TRIO_ICON_BG = INK


def _trio_foreground(ctx, size, mono):
    ctx.save()
    ctx.scale(size / 300, size / 300)
    for key, tx, ty, sc, gaze in TRIO_ICON:
        sp = SPECIES[key]
        ctx.save()
        ctx.translate(tx, ty)
        ctx.scale(sc, sc)
        if mono:
            # Monokrom: siluet anggota depan dilubangi tipis supaya tetap terbaca terpisah.
            ctx.save()
            for layer in sp.icon_layers():
                if layer.role != "eyes":
                    ctx.new_path()
                    trace(ctx, layer.path)
                    ctx.set_line_width(14)
                    ctx.set_operator(0)
                    ctx.stroke()
            ctx.restore()
        _icon_body(ctx, sp, sp.colors("gelap"), gaze, mono)
        ctx.restore()
    ctx.restore()


def icon_bg(key):
    return TRIO_ICON_BG if key == "trio" else SPECIES[key].icon_bg


def icon_png(key: str, n: int):
    import cairocffi as cairo
    surf = cairo.ImageSurface(cairo.FORMAT_ARGB32, n, n)
    ctx = cairo.Context(surf)
    squircle(ctx, n * 0.04, n * 0.04, n * 0.92)
    ctx.set_source_rgb(*hex_rgb(icon_bg(key)))
    ctx.fill_preserve()
    ctx.clip()
    ctx.translate(n * 0.04, n * 0.04)
    icon_foreground(ctx, key, n * 0.92)
    return surf


# ---------------------------------------------------------------------------
# Keluaran
# ---------------------------------------------------------------------------

def _dart_pose(pose: Pose, indent: str) -> list[str]:
    style, gx, gy = pose.eyes
    out = [f"{indent}Pose.{pose.name}: _PoseData(",
           f"{indent}  eyes: _Eyes('{style}', {float(gx)}, {float(gy)}),",
           f"{indent}  tilt: {float(pose.tilt)},",
           f"{indent}  layers: ["]
    for layer in pose.layers:
        extra = ""
        if layer.stroke:
            extra += f", stroke: {float(layer.stroke)}"
        if layer.alpha != 1.0:
            extra += f", alpha: {layer.alpha}"
        if layer.prop:
            extra += ", prop: true"
        out.append(f"{indent}    _Layer('{layer.role}', '{layer.path.d()}'{extra}),")
    out += [f"{indent}  ],", f"{indent}),"]
    return out


def write_dart():
    lines = [
        "// DIBUAT OTOMATIS oleh tool/mascot.py. Jangan diedit manual:",
        "// ubah bentuknya di tool/mascot.py lalu jalankan ulang.",
        "",
        "part of 'mascot.dart';",
        "",
        "/// Trio maskot Hihu Lomba.",
        "enum Cast {",
    ]
    for sp in SPECIES.values():
        lines.append(f"  /// {sp.concept}.")
        lines.append(f"  {sp.key},")
    lines += ["}", "", "const _cast = <Cast, _CastData>{"]
    for sp in SPECIES.values():
        half_k, lift_k, width = sp.arc
        spots = ", ".join(f"_EyeSpot({float(x)}, {float(y)}, {float(r)})" for x, y, r in sp.eye_spots)
        lines += [
            f"  Cast.{sp.key}: _CastData(",
            f"    name: '{sp.name}',",
            f"    eyeMode: '{sp.eye_mode}',",
            f"    eyeSpots: [{spots}],",
            f"    pupilRatio: {float(sp.pupil_ratio)},",
            f"    lidCut: {float(sp.lid_cut)},",
            f"    arcHalf: {float(half_k)},",
            f"    arcLift: {float(lift_k)},",
            f"    arcStroke: {float(width)},",
            "    variants: {",
        ]
        for variant in ("terang", "gelap"):
            lines.append(f"      '{variant}': {{")
            for role, hexv in sorted(sp.colors(variant).items()):
                lines.append(f"        '{role}': 0xFF{hexv.lstrip('#').upper()},")
            lines.append("      },")
        lines += ["    },", "    poses: {"]
        for name in POSES:
            lines += _dart_pose(sp.pose(name), "      ")
        lines += ["    },", "  ),"]
    lines += ["};", "",
              "/// Ukuran anggota samping dan tumpukan kotak dalam MascotGroup (sama dengan pratinjau).",
              f"const _groupSide = {GROUP_SIDE};",
              f"const _groupOverlap = {GROUP_OVERLAP};"]
    out = ROOT / "lib/ui/mascot_data.dart"
    out.write_text("\n".join(lines) + "\n", encoding="utf-8")
    print("tulis", out.relative_to(ROOT), f"({', '.join(sp.name for sp in SPECIES.values())})")


def _text(ctx, x, y, s, size, bold=False, color=INK):
    ctx.select_font_face("Plus Jakarta Sans", 0, 1 if bold else 0)
    ctx.set_font_size(size)
    ctx.set_source_rgb(*hex_rgb(color))
    ctx.move_to(x, y)
    ctx.show_text(s)


def _cell(ctx, sp, pose_name, x, y, w, variant, bg):
    ctx.save()
    ctx.rectangle(x, y, w, w)
    ctx.set_source_rgb(*hex_rgb(bg))
    ctx.fill()
    ctx.translate(x + 6, y + 6)
    ctx.scale((w - 12) / 300, (w - 12) / 300)
    draw_pose(ctx, sp, sp.pose(pose_name), variant)
    ctx.restore()


# Contoh tampil bersama di app (sama dengan pemakaian di lib/ui).
TRIO_SCENES = (
    ("Layar masuk, belum punya tim", (("heksa", "normal"), ("semi", "halo"), ("koko", "normal")), "terang"),
    ("Card juara", (("heksa", "senang"), ("koko", "juara"), ("semi", "senang")), "gelap"),
    ("Card finalis", (("semi", "senang"), ("koko", "senang")), "gelap"),
)

ROLES = {
    "semi": "Tab Tim: tim, anggota, undangan",
    "heksa": "Tab Hari ini dan catatan: tugasmu, catatan, simpan dari WA",
    "koko": "Tab Lomba dan isi card: tahap, deadline, hasil. Juga saat ada error",
}


def render_previews():
    import cairocffi as cairo
    docs = ROOT / "docs/gambar"
    docs.mkdir(parents=True, exist_ok=True)

    # 1. Semua pose ketiga maskot + mode gelap.
    cw, left = 150, 24
    rh = cw + 92
    width = left * 2 + (cw + 8) * (len(POSES) + 1)
    surf = cairo.ImageSurface(cairo.FORMAT_ARGB32, width, 90 + rh * len(SPECIES))
    ctx = cairo.Context(surf)
    ctx.set_source_rgb(*hex_rgb(PAPER))
    ctx.paint()
    _text(ctx, left, 46, "Trio maskot Hihu Lomba", 28, bold=True)
    _text(ctx, left, 72, "Semua pose, latar terang dan gelap", 15, color="#4A4954")
    for r, sp in enumerate(SPECIES.values()):
        y0 = 94 + r * rh
        _text(ctx, left, y0 + 22, sp.name, 21, bold=True)
        _text(ctx, left, y0 + 44, f"{sp.concept}. {ROLES[sp.key]}.", 14, color="#4A4954")
        y = y0 + 60
        for i, name in enumerate(POSES):
            x = left + (cw + 8) * i
            _cell(ctx, sp, name, x, y, cw, "terang", WHITE)
            _text(ctx, x + 8, y + cw - 10, POSE_LABELS[name], 12, color="#8E8D98")
        x = left + (cw + 8) * len(POSES)
        _cell(ctx, sp, "halo", x, y, cw, "gelap", INK)
        _text(ctx, x + 8, y + cw - 10, "Mode gelap", 12, color="#8E8D98")
    surf.write_to_png(str(docs / "maskot.png"))

    # 2. Tampil bersama.
    gs = 210
    total = 24 + sum(group_layout(len(m), gs)[2] + 64 for _, m, _ in TRIO_SCENES)
    surf = cairo.ImageSurface(cairo.FORMAT_ARGB32, int(total), 140 + gs + 70)
    ctx = cairo.Context(surf)
    ctx.set_source_rgb(*hex_rgb(PAPER))
    ctx.paint()
    _text(ctx, 24, 46, "Tampil bersama, tidak selalu bertiga", 28, bold=True)
    _text(ctx, 24, 72, "Hiasan hanya untuk yang di depan; yang lain melirik ke arahnya.", 15, color="#4A4954")
    x = 24
    for title, members, variant in TRIO_SCENES:
        lefts, sizes, w, order, front = group_layout(len(members), gs)
        box = w + 40
        ctx.rectangle(x, 100, box, gs + 40)
        ctx.set_source_rgb(*hex_rgb(WHITE if variant == "terang" else INK))
        ctx.fill()
        draw_group(ctx, members, x + 20, 116, gs, variant)
        _text(ctx, x, 100 + gs + 66, title, 15, bold=True)
        x += box + 24
    surf.write_to_png(str(docs / "trio.png"))

    # 3. Ikon app terpilih dan semua pilihan ikon.
    icon_png(IKON_APP, 512).write_to_png(str(docs / "ikon.png"))
    keys = ["trio"] + list(SPECIES)
    cell = 200
    surf = cairo.ImageSurface(cairo.FORMAT_ARGB32, 24 * 2 + (cell + 20) * len(keys), cell + 130)
    ctx = cairo.Context(surf)
    ctx.set_source_rgb(*hex_rgb(PAPER))
    ctx.paint()
    _text(ctx, 24, 46, "Pilihan ikon app", 28, bold=True)
    _text(ctx, 24, 72, f"Ganti di tool/mascot.py: IKON_APP = \"...\"   (sekarang: {IKON_APP})", 15, color="#4A4954")
    for i, key in enumerate(keys):
        x = 24 + i * (cell + 20)
        ctx.set_source_surface(icon_png(key, cell), x, 90)
        ctx.paint()
        _text(ctx, x + 12, 90 + cell + 26, f"\"{key}\"" + ("  (dipakai)" if key == IKON_APP else ""), 15, bold=True)
    surf.write_to_png(str(docs / "opsi-ikon.png"))
    print("tulis docs/gambar/maskot.png, trio.png, ikon.png, opsi-ikon.png")


ICON_KEYS = ("semi", "heksa", "koko", "trio")


def _launcher_set(key: str, base: str):
    """Satu set ikon launcher bernama [base] (mis. ic_launcher atau ic_launcher_koko)."""
    import cairocffi as cairo
    res = ROOT / "assets/launcher/res"
    for name, f in {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4}.items():
        d = res / f"mipmap-{name}"
        d.mkdir(parents=True, exist_ok=True)
        icon_png(key, int(48 * f)).write_to_png(str(d / f"{base}.png"))
        n = int(108 * f)
        for suffix, mono in (("foreground", False), ("monochrome", True)):
            surf = cairo.ImageSurface(cairo.FORMAT_ARGB32, n, n)
            ctx = cairo.Context(surf)
            ctx.rectangle(0, 0, n, n)
            ctx.clip()
            ctx.translate(n * 0.12, n * 0.12)
            icon_foreground(ctx, key, n * 0.76, mono=mono)
            surf.write_to_png(str(d / f"{base}_{suffix}.png"))
    anydpi = res / "mipmap-anydpi-v26"
    anydpi.mkdir(parents=True, exist_ok=True)
    (anydpi / f"{base}.xml").write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n'
        '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
        f'    <background android:drawable="@color/{base}_background" />\n'
        f'    <foreground android:drawable="@mipmap/{base}_foreground" />\n'
        f'    <monochrome android:drawable="@mipmap/{base}_monochrome" />\n'
        '</adaptive-icon>\n', encoding="utf-8")


def render_launcher(key: str):
    """Ikon utama ([key]) + empat ikon pilihan untuk Akun > Ikon app.

    Ikon pilihan dipasang sebagai <activity-alias> oleh tool/patch_android.py;
    yang aktif bawaan adalah [key]. Pratinjaunya juga ditulis ke assets/ikon/
    supaya bisa ditampilkan di app.
    """
    res = ROOT / "assets/launcher/res"
    _launcher_set(key, "ic_launcher")
    for k in ICON_KEYS:
        _launcher_set(k, f"ic_launcher_{k}")
    values = res / "values"
    values.mkdir(parents=True, exist_ok=True)
    colors = "".join(f'    <color name="ic_launcher_{k}_background">{icon_bg(k)}</color>\n' for k in ICON_KEYS)
    (values / "hihu_colors.xml").write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n<resources>\n'
        f'    <color name="ic_launcher_background">{icon_bg(key)}</color>\n'
        f'{colors}'
        '    <color name="hihu_paper">#F3F3F7</color>\n'
        '</resources>\n', encoding="utf-8")
    (values / "hihu_icon.xml").write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n<resources>\n'
        f'    <!-- Ikon bawaan (IKON_APP di tool/mascot.py) -->\n'
        f'    <string name="hihu_icon_default" translatable="false">{key}</string>\n'
        '</resources>\n', encoding="utf-8")
    preview = ROOT / "assets/ikon"
    preview.mkdir(parents=True, exist_ok=True)
    for k in ICON_KEYS:
        icon_png(k, 192).write_to_png(str(preview / f"{k}.png"))
    print("tulis assets/launcher/res/* dan assets/ikon/*", f"(ikon bawaan: {key})")


if __name__ == "__main__":
    if IKON_APP not in ("trio", *SPECIES):
        sys.exit(f"IKON_APP harus salah satu dari: trio, {', '.join(SPECIES)}")
    write_dart()
    try:
        render_previews()
        render_launcher(IKON_APP)
    except (ImportError, OSError) as e:
        print(f"Gambar dan ikon dilewati ({e}). Pasang: pip install cairocffi", file=sys.stderr)
        sys.exit(1 if "--wajib-gambar" in sys.argv else 0)
