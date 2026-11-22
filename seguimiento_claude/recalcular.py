#!/usr/bin/env python3
"""Recalcula los porcentajes de seguimiento_claude/INTEGRACIONES.md.

Las hojas (detalles sin hijos) mandan: cada integración con detalles pasa a ser la media de sus
hijos, cada área (`## N. Área — X %`) la media de sus integraciones y el total la media de las áreas.
Uso: python3 seguimiento_claude/recalcular.py   (reescribe el archivo y enseña el total)
"""
import re
import sys
from pathlib import Path

RUTA = Path(__file__).with_name("INTEGRACIONES.md")
ITEM = re.compile(r"^(?P<sangria> *)- (?P<texto>.*?) — (?P<pct>\d+) %(?P<resto>.*)$")
AREA = re.compile(r"^## (?P<texto>.*?) — (?P<pct>\d+) %$")
TOTAL = re.compile(r"^\*\*Nova en total: \d+ %\*\*$")


def media(valores: list[int]) -> int:
    return round(sum(valores) / len(valores)) if valores else 0


def main() -> int:
    lineas = RUTA.read_text(encoding="utf-8").splitlines()
    # Nodo: [índice de línea, nivel, valor, hijos]
    raiz: list = [None, -2, 0, []]
    pila = [raiz]
    for i, linea in enumerate(lineas):
        if m := AREA.match(linea):
            nodo = [i, -1, int(m["pct"]), []]
            pila = [raiz]
        elif m := ITEM.match(linea):
            nodo = [i, len(m["sangria"]) // 2, int(m["pct"]), []]
            while pila[-1][1] >= nodo[1]:
                pila.pop()
        else:
            continue
        pila[-1][3].append(nodo)
        pila.append(nodo)

    def calcular(nodo) -> int:
        if nodo[3]:
            nodo[2] = media([calcular(h) for h in nodo[3]])
        return nodo[2]

    total = calcular(raiz)

    def escribir(nodo) -> None:
        if nodo[0] is not None:
            linea = lineas[nodo[0]]
            if m := AREA.match(linea):
                lineas[nodo[0]] = f"## {m['texto']} — {nodo[2]} %"
            elif m := ITEM.match(linea):
                lineas[nodo[0]] = f"{m['sangria']}- {m['texto']} — {nodo[2]} %{m['resto']}"
        for h in nodo[3]:
            escribir(h)

    escribir(raiz)
    lineas = [f"**Nova en total: {total} %**" if TOTAL.match(l) else l for l in lineas]
    RUTA.write_text("\n".join(lineas) + "\n", encoding="utf-8")
    print(f"Nova en total: {total} %")
    return 0


if __name__ == "__main__":
    sys.exit(main())
