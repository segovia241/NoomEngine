#!/usr/bin/env python3
"""Lector de animaciones de huesos de la DS (.nsbca, BCA0/JNT0), para pasarlas a Godot.

Formato (NitroSystem G3D, como lo documentan apicula y la propia NitroSystem):
  JNT0 -> diccionario de animaciones -> 'J\\0AC': fotogramas, objetos (huesos), datos de
  rotaciones comprimidas (pivote y base) y, por hueso, flags y pistas de traslación, rotación y escala.
read_bca(ruta) -> [{"name", "frames", "joints": [{"t": [[x,y,z]...], "r": [[3x3]...], "s": [[x,y,z]...]}]}]
con un valor por fotograma (None si el hueso no lo cambia). Las matrices son por filas, como la DS
(vector fila * matriz).
"""
import struct
import sys

FX = 4096.0


def _dict(b, off):
    """Diccionario de NitroSystem: [(nombre, desplazamiento relativo al bloque)]."""
    count = b[off + 1]
    ptree_size = struct.unpack_from("<H", b, off + 6)[0]
    data = off + ptree_size
    unit, dsize = struct.unpack_from("<HH", b, data)
    entries = [struct.unpack_from("<I", b, data + 4 + i * unit)[0] for i in range(count)]
    names_off = data + dsize
    names = [b[names_off + i * 16: names_off + i * 16 + 16].split(b"\0")[0].decode() for i in range(count)]
    return list(zip(names, entries))


def _pivot(info, a, c):
    sel = info & 0xF
    one = -1.0 if info & 0x10 else 1.0
    A = a / FX
    B = c / FX
    C = -B if info & 0x20 else B
    D = -A if info & 0x40 else A
    m = [[0.0] * 3 for _ in range(3)]
    r, col = divmod(sel, 3)
    m[r][col] = one
    rows = [i for i in range(3) if i != r]
    cols = [i for i in range(3) if i != col]
    m[rows[0]][cols[0]] = A
    m[rows[0]][cols[1]] = B
    m[rows[1]][cols[0]] = C
    m[rows[1]][cols[1]] = D
    return m


def _basis(d):
    s = [x if x < 0x8000 else x - 0x10000 for x in d]
    r0 = [s[0] >> 3, s[1] >> 3, s[2] >> 3]
    f = ((s[4] & 7) << 12) | ((s[0] & 7) << 9) | ((s[1] & 7) << 6) | ((s[2] & 7) << 3) | (s[3] & 7)
    if f & 0x4000:
        f -= 0x8000
    r1 = [s[3] >> 3, s[4] >> 3, f]
    r0 = [v / FX for v in r0]
    r1 = [v / FX for v in r1]
    r2 = [r0[1] * r1[2] - r0[2] * r1[1], r0[2] * r1[0] - r0[0] * r1[2], r0[0] * r1[1] - r0[1] * r1[0]]
    return [r0, r1, r2]


def read_bca(path):
    b = open(path, "rb").read()
    assert b[:4] == b"BCA0", "no es BCA0"
    blk = struct.unpack_from("<I", b, 0x10)[0]
    assert b[blk:blk + 4] == b"JNT0"
    out = []
    for name, rel in _dict(b, blk + 8):
        a = blk + rel
        assert b[a:a + 4] == b"J\0AC", b[a:a + 4]
        frames, nobj = struct.unpack_from("<HH", b, a + 4)
        pivot_off, basis_off = struct.unpack_from("<II", b, a + 12)
        objs = [struct.unpack_from("<H", b, a + 20 + i * 2)[0] for i in range(nobj)]

        def rot(idx):
            if idx & 0x8000:
                i = idx & 0x7FFF
                info, va, vc = struct.unpack_from("<Hhh", b, a + pivot_off + i * 6)
                return _pivot(info, va, vc)
            i = idx & 0x7FFF
            return _basis(struct.unpack_from("<5H", b, a + basis_off + i * 10))

        def curve(p, kind):
            """Valores por fotograma de una pista (kind: t, r, s)."""
            info, doff = struct.unpack_from("<II", b, p)
            start = info & 0xFFFF
            end = (info >> 16) & 0x1FFF
            half = (info >> 29) & 1
            rate = (info >> 30) & 3
            n = max(1, ((end - start) >> rate) + (0 if rate else 0))
            vals = []
            for k in range(n):
                q = a + doff
                if kind == "r":
                    vals.append(rot(struct.unpack_from("<H", b, q + k * 2)[0]))
                elif kind == "t":
                    vals.append(struct.unpack_from("<h", b, q + k * 2)[0] / FX if half
                                else struct.unpack_from("<i", b, q + k * 4)[0] / FX)
                else:
                    vals.append(struct.unpack_from("<h", b, q + k * 4)[0] / FX if half
                                else struct.unpack_from("<i", b, q + k * 8)[0] / FX)
            res = []
            for f in range(frames):
                if f < start:
                    v = vals[0]
                else:
                    k = min((f - start) >> rate, len(vals) - 1)
                    v = vals[k]
                res.append(v)
            return res, 8

        joints = []
        for o in objs:
            p = a + o
            flags = struct.unpack_from("<H", b, p)[0]
            p += 4
            j = {"t": None, "r": None, "s": None, "flags": flags}
            if flags & 1:
                joints.append(j)
                continue
            if not flags & 2:   # traslación
                comps = []
                for c in range(3):
                    if flags & (8 << c):
                        comps.append([struct.unpack_from("<i", b, p)[0] / FX] * frames)
                        p += 4
                    else:
                        v, step = curve(p, "t")
                        comps.append(v)
                        p += step
                j["t"] = [[comps[0][f], comps[1][f], comps[2][f]] for f in range(frames)]
            if not flags & 0x40:   # rotación
                if flags & 0x100:
                    m = rot(struct.unpack_from("<H", b, p)[0])
                    p += 4
                    j["r"] = [m] * frames
                else:
                    v, step = curve(p, "r")
                    j["r"] = v
                    p += step
            if not flags & 0x200:   # escala
                comps = []
                for c in range(3):
                    if flags & (0x800 << c):
                        comps.append([struct.unpack_from("<i", b, p)[0] / FX] * frames)
                        p += 8
                    else:
                        v, step = curve(p, "s")
                        comps.append(v)
                        p += step
                j["s"] = [[comps[0][f], comps[1][f], comps[2][f]] for f in range(frames)]
            joints.append(j)
        out.append({"name": name, "frames": frames, "joints": joints})
    return out


if __name__ == "__main__":
    for an in read_bca(sys.argv[1]):
        print(an["name"], "fotogramas", an["frames"])
        for i, j in enumerate(an["joints"]):
            print("  hueso", i, "flags %04x" % j["flags"])
            for k in ("t", "r", "s"):
                if j[k]:
                    v = j[k]
                    sample = [v[0], v[len(v) // 2], v[-1]]
                    print("   ", k, [[[round(x, 3) for x in r] if isinstance(r, list) else round(r, 3) for r in s] for s in sample])
