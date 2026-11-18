"""Leer y escribir PNG como filas de píxeles RGBA (8 bits; RGBA, RGB o con paleta), sin dependencias."""
import struct, zlib
def read_png_rgba(path):
    d = open(path, "rb").read()
    assert d[:8] == b"\x89PNG\r\n\x1a\n"
    i = 8; idat = b""; plte = None; trns = None
    while i < len(d):
        n = struct.unpack(">I", d[i:i+4])[0]; t = d[i+4:i+8]; c = d[i+8:i+8+n]; i += 12 + n
        if t == b"IHDR": w, h, bd, ct, _, _, il = struct.unpack(">IIBBBBB", c)
        elif t == b"PLTE": plte = [tuple(c[j:j+3]) for j in range(0, len(c), 3)]
        elif t == b"tRNS": trns = c
        elif t == b"IDAT": idat += c
    raw = zlib.decompress(idat)
    bpp = {6: 4, 2: 3, 3: 1, 0: 1, 4: 2}[ct]
    assert bd == 8 or (ct == 3 and bd in (1, 2, 4)), bd
    # Con paleta de 1, 2 o 4 bits: filas de (w * bd + 7) // 8 bytes, filtro con 1 byte por píxel.
    stride = w * bpp if bd == 8 else (w * bd + 7) // 8
    if bd != 8:
        bpp = 1
    out = []; prev = bytearray(stride); p = 0
    for y in range(h):
        f = raw[p]; p += 1; line = bytearray(raw[p:p+stride]); p += stride
        for x in range(stride):
            a = line[x - bpp] if x >= bpp else 0; b = prev[x]; c = prev[x - bpp] if x >= bpp else 0
            if f == 1: line[x] = (line[x] + a) & 255
            elif f == 2: line[x] = (line[x] + b) & 255
            elif f == 3: line[x] = (line[x] + (a + b) // 2) & 255
            elif f == 4:
                pa, pb, pc = abs(b - c), abs(a - c), abs(a + b - 2 * c)
                line[x] = (line[x] + (a if pa <= pb and pa <= pc else b if pb <= pc else c)) & 255
        prev = line
        row = []
        for x in range(w):
            if ct == 6: row.append(tuple(line[x*4:x*4+4]))
            elif ct == 2: row.append(tuple(line[x*3:x*3+3]) + (255,))
            elif ct == 3:
                if bd == 8:
                    k = line[x]
                else:
                    per = 8 // bd
                    k = (line[x // per] >> (8 - bd * (x % per + 1))) & ((1 << bd) - 1)
                a_ = trns[k] if trns and k < len(trns) else 255
                row.append(plte[k] + (a_,))
        out.append(row)
    return w, h, out

def write_png_rgba(path, w, h, rows):
    raw = b"".join(b"\x00" + bytes(v for px in r for v in px) for r in rows)
    def chunk(t, c): return struct.pack(">I", len(c)) + t + c + struct.pack(">I", zlib.crc32(t + c) & 0xffffffff)
    open(path, "wb").write(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 6, 0, 0, 0)) + chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b""))
