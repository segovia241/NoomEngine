"""Lectura/escritura mínima de PNG sin dependencias (zlib + filtros), para las herramientas del RPG.
read_png(path) -> (ancho, alto, filas) con filas = lista de listas de píxeles:
   - imágenes indexadas: índice de paleta (int) y además .palette (lista de (r,g,b)) y .trns
   - el resto: tuplas (r, g, b, a)
write_png_rgba(path, ancho, alto, filas) con filas de tuplas (r, g, b, a)."""
import struct, zlib


class Png:
    pass


def _paeth(a, b, c):
    p = a + b - c
    pa, pb, pc = abs(p - a), abs(p - b), abs(p - c)
    if pa <= pb and pa <= pc:
        return a
    return b if pb <= pc else c


def read_png(path):
    data = open(path, 'rb').read()
    assert data[:8] == b'\x89PNG\r\n\x1a\n', path
    i = 8
    idat = b''
    palette, trns = [], None
    while i < len(data):
        n = struct.unpack('>I', data[i:i + 4])[0]
        kind = data[i + 4:i + 8]
        body = data[i + 8:i + 8 + n]
        i += 12 + n
        if kind == b'IHDR':
            w, h, depth, ctype, _, _, interlace = struct.unpack('>IIBBBBB', body)
            assert interlace == 0, 'PNG entrelazado no soportado'
        elif kind == b'PLTE':
            palette = [tuple(body[j:j + 3]) for j in range(0, len(body), 3)]
        elif kind == b'tRNS':
            trns = body
        elif kind == b'IDAT':
            idat += body
    raw = zlib.decompress(idat)
    channels = {0: 1, 2: 3, 3: 1, 4: 2, 6: 4}[ctype]
    bpp = max(1, channels * depth // 8)
    stride = (w * channels * depth + 7) // 8
    rows, prev, pos = [], bytearray(stride), 0
    for _ in range(h):
        f = raw[pos]
        line = bytearray(raw[pos + 1:pos + 1 + stride])
        pos += 1 + stride
        for x in range(stride):
            a = line[x - bpp] if x >= bpp else 0
            b = prev[x]
            c = prev[x - bpp] if x >= bpp else 0
            if f == 1: line[x] = (line[x] + a) & 255
            elif f == 2: line[x] = (line[x] + b) & 255
            elif f == 3: line[x] = (line[x] + ((a + b) >> 1)) & 255
            elif f == 4: line[x] = (line[x] + _paeth(a, b, c)) & 255
        prev = line
        if depth < 8:
            per = 8 // depth
            mask = (1 << depth) - 1
            px = []
            for x in range(w):
                byte = line[x // per]
                shift = 8 - depth * (x % per + 1)
                px.append((byte >> shift) & mask)
        elif ctype == 3 or ctype == 0:
            px = list(line[:w])
        elif ctype == 2:
            px = [(line[3 * x], line[3 * x + 1], line[3 * x + 2], 255) for x in range(w)]
        elif ctype == 6:
            px = [tuple(line[4 * x:4 * x + 4]) for x in range(w)]
        else:
            px = [(line[2 * x], line[2 * x], line[2 * x], line[2 * x + 1]) for x in range(w)]
        rows.append(px)
    img = Png()
    img.w, img.h, img.rows, img.palette, img.trns, img.indexed = w, h, rows, palette, trns, ctype == 3
    img.gray = ctype == 0
    return img


def write_png_rgba(path, w, h, rows):
    raw = bytearray()
    for r in rows:
        raw.append(0)
        for p in r:
            raw.extend(p)
    def chunk(kind, body):
        c = struct.pack('>I', len(body)) + kind + body
        return c + struct.pack('>I', zlib.crc32(kind + body) & 0xffffffff)
    out = b'\x89PNG\r\n\x1a\n' + chunk(b'IHDR', struct.pack('>IIBBBBB', w, h, 8, 6, 0, 0, 0))
    out += chunk(b'IDAT', zlib.compress(bytes(raw), 9)) + chunk(b'IEND', b'')
    open(path, 'wb').write(out)
