#!/usr/bin/env python3
"""Ratio de captura de cada especie (PERSONAL_CATCH_RATE de B2W2), para la fórmula de captura
(CaptureCalc, addons/nova_rpg/game/capture_calc.gd).

Escribe _templates/project_base/data/pokemon/catch_rates.json:
  {"pikachu": 190, "mrmime": 45, ...}   (id de Showdown -> ratio de captura, 3..255)

De dónde sale:
  1. ../pokebw2/res/pokemon/<especie>/data.json, campo "catch_rate" (los datos personales de
     Black 2 / White 2: las 649 especies de la 5.ª generación). La carpeta da el id
     ("mr_mime" -> "mrmime", "nidoran_f" -> "nidoranf").
  2. Las especies que B2W2 no tiene (6.ª generación en adelante): CatchRate de Pokémon Essentials
     (PBS/pokemon.txt de ../LA BASE DE SKY).
Las formas usan el de su especie (en B2W2 todas las formas tienen el mismo).

Uso: python3 tools/rpg/build_catch_rates.py [ruta de pokebw2] [ruta de Essentials]
"""
import json
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
PARENT = os.path.dirname(ROOT)
# Desde un worktree (.claude/worktrees/<x>), los repositorios vecinos están más arriba.
for _ in range(4):
    if os.path.isdir(os.path.join(PARENT, "pokebw2")):
        break
    PARENT = os.path.dirname(PARENT)
BW2 = sys.argv[1] if len(sys.argv) > 1 else os.path.join(PARENT, "pokebw2")
ESS = sys.argv[2] if len(sys.argv) > 2 else os.path.join(PARENT, "LA BASE DE SKY")
OUT = os.path.join(ROOT, "_templates", "project_base", "data", "pokemon", "catch_rates.json")


def sid(name):
    return re.sub(r"[^a-z0-9]", "", name.lower())


def from_essentials(data):
    path = os.path.join(ESS, "PBS", "pokemon.txt")
    if not os.path.isfile(path):
        return 0
    n = 0
    cur = None
    with open(path, encoding="utf-8-sig") as f:
        for line in f:
            line = line.strip()
            if line.startswith("["):
                cur = sid(line[1:-1])
            elif cur and line.startswith("CatchRate") and "=" in line:
                if cur not in data:
                    data[cur] = int(line.split("=", 1)[1])
                    n += 1
    return n


def main():
    data = {}
    src = os.path.join(BW2, "res", "pokemon")
    for d in sorted(os.listdir(src)):
        p = os.path.join(src, d, "data.json")
        if not os.path.isfile(p):
            continue
        with open(p, encoding="utf-8") as f:
            j = json.load(f)
        if not j.get("name") or "catch_rate" not in j:
            continue   # bad_egg
        data[sid(d.replace("_", ""))] = int(j["catch_rate"])
    n_bw2 = len(data)
    n_ess = from_essentials(data)
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with open(OUT, "w", encoding="utf-8") as f:
        json.dump(data, f, separators=(",", ":"), sort_keys=True)
    print(f"{n_bw2} de pokebw2 + {n_ess} de Essentials -> {OUT}")


if __name__ == "__main__":
    main()
