#!/usr/bin/env python3
"""PNG indexados (8 bits, sin entrelazar) a RGBA con una paleta JASC de pokebw2, sin dependencias.

leer_indices(png) -> (ancho, alto, [índices por fila]); leer_jasc(pal) -> [(r, g, b)];
escribir_rgba(ruta, ancho, alto, filas de bytes RGBA). El índice 0 es transparente (como en la DS).
"""
import struct
import zlib
from pathlib import Path


def leer_indices(ruta: Path):
    datos = Path(ruta).read_bytes()
    assert datos[:8] == b"\x89PNG\r\n\x1a\n", ruta
    pos, idat, ancho, alto, prof, tipo = 8, b"", 0, 0, 0, 0
    while pos < len(datos):
        largo = struct.unpack(">I", datos[pos:pos + 4])[0]
        clase = datos[pos + 4:pos + 8]
        cuerpo = datos[pos + 8:pos + 8 + largo]
        if clase == b"IHDR":
            ancho, alto, prof, tipo, _, _, entre = struct.unpack(">IIBBBBB", cuerpo)
            assert tipo == 3 and entre == 0, f"{ruta}: no es indexado sin entrelazar"
        elif clase == b"IDAT":
            idat += cuerpo
        pos += 12 + largo
    crudo = zlib.decompress(idat)
    bpp = 1
    paso = (ancho * prof + 7) // 8
    filas, prev, i = [], bytearray(paso), 0
    for _ in range(alto):
        filtro = crudo[i]
        fila = bytearray(crudo[i + 1:i + 1 + paso])
        i += 1 + paso
        for x in range(paso):
            a = fila[x - bpp] if x >= bpp else 0
            b = prev[x]
            c = prev[x - bpp] if x >= bpp else 0
            if filtro == 1:
                fila[x] = (fila[x] + a) & 255
            elif filtro == 2:
                fila[x] = (fila[x] + b) & 255
            elif filtro == 3:
                fila[x] = (fila[x] + (a + b) // 2) & 255
            elif filtro == 4:
                p = a + b - c
                pa, pb, pc = abs(p - a), abs(p - b), abs(p - c)
                fila[x] = (fila[x] + (a if pa <= pb and pa <= pc else b if pb <= pc else c)) & 255
        prev = fila
        if prof == 8:
            filas.append(list(fila))
        else:
            por = 8 // prof
            mascara = (1 << prof) - 1
            idx = []
            for x in range(ancho):
                byte = fila[x // por]
                idx.append((byte >> (8 - prof * (x % por + 1))) & mascara)
            filas.append(idx)
    return ancho, alto, filas


def leer_jasc(ruta: Path):
    lineas = Path(ruta).read_text().split()
    n = int(lineas[2])
    v = [int(x) for x in lineas[3:3 + n * 3]]
    return [tuple(v[i * 3:i * 3 + 3]) for i in range(n)]


def a_rgba(filas, paleta, fila_paleta=0, transparente=0):
    out = []
    for f in filas:
        b = bytearray()
        for i in f:
            r, g, bb = paleta[fila_paleta * 16 + i] if fila_paleta * 16 + i < len(paleta) else (255, 0, 255)
            b += bytes((r, g, bb, 0 if i == transparente else 255))
        out.append(bytes(b))
    return out


def escribir_rgba(ruta: Path, ancho: int, alto: int, filas) -> None:
    crudo = b"".join(b"\x00" + f for f in filas)

    def trozo(clase, cuerpo):
        return struct.pack(">I", len(cuerpo)) + clase + cuerpo + struct.pack(">I", zlib.crc32(clase + cuerpo) & 0xffffffff)

    png = b"\x89PNG\r\n\x1a\n" + trozo(b"IHDR", struct.pack(">IIBBBBB", ancho, alto, 8, 6, 0, 0, 0))
    png += trozo(b"IDAT", zlib.compress(crudo, 9)) + trozo(b"IEND", b"")
    Path(ruta).parent.mkdir(parents=True, exist_ok=True)
    Path(ruta).write_bytes(png)
