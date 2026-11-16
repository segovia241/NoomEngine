#!/usr/bin/env python3
"""Experiencia de cada especie, desde Pokémon Essentials (PBS/pokemon.txt y pokemon_forms.txt).

Escribe _templates/project_base/data/pokemon/exp_data.json:
  {"pikachu": [112, "medium", {"spe": 2}], ...}
  = [experiencia base (la que da al ser derrotado), curva de crecimiento, EV que da]
Curvas: erratic, fast, medium, parabolic (medio lento), slow, fluctuating (GrowthRate de
Essentials). Las formas (pokemon_forms.txt) que cambian algo se guardan con su id de Showdown
("charizardmegax"); si no, usan las de la especie base.

Uso: python3 tools/rpg/build_pokemon_exp.py [ruta de Essentials]
"""
import json
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SRC = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(ROOT), "LA BASE DE SKY")
OUT = os.path.join(ROOT, "_templates", "project_base", "data", "pokemon", "exp_data.json")
STAT = {"HP": "hp", "ATTACK": "atk", "DEFENSE": "def", "SPECIAL_ATTACK": "spa", "SPECIAL_DEFENSE": "spd",
        "SPEED": "spe"}
GROWTH = {"Erratic": "erratic", "Fast": "fast", "Medium": "medium", "MediumFast": "medium",
          "Parabolic": "parabolic", "MediumSlow": "parabolic", "Slow": "slow", "Fluctuating": "fluctuating"}


def sections(path):
    cur = None
    with open(path, encoding="utf-8-sig") as f:
        for line in f:
            line = line.strip()
            if line.startswith("["):
                cur = {"_id": line[1:-1]}
                yield cur
            elif cur is not None and "=" in line and not line.startswith("#"):
                k, v = (s.strip() for s in line.split("=", 1))
                cur[k] = v


def evs(text):
    parts = [p.strip() for p in text.split(",") if p.strip()]
    out = {}
    for i in range(0, len(parts) - 1, 2):
        if parts[i] in STAT:
            out[STAT[parts[i]]] = int(parts[i + 1])
    return out


def sid(name):
    return re.sub(r"[^a-z0-9]", "", name.lower())


def main():
    data = {}
    for s in list(sections(os.path.join(SRC, "PBS", "pokemon.txt"))):
        data[sid(s["_id"])] = [int(s.get("BaseExp", 0)), GROWTH.get(s.get("GrowthRate", "Medium"), "medium"),
                               evs(s.get("EVs", ""))]
    forms = os.path.join(SRC, "PBS", "pokemon_forms.txt")
    nforms = 0
    if os.path.isfile(forms):
        for s in list(sections(forms)):
            base, _, num = s["_id"].partition(",")
            b = data.get(sid(base))
            if b is None or not any(k in s for k in ("BaseExp", "EVs", "GrowthRate")):
                continue
            name = s.get("FormName", "")
            key = sid(base) + sid(name.replace(base.capitalize(), "")) if name else sid(base) + num
            data[key] = [int(s.get("BaseExp", b[0])), GROWTH.get(s.get("GrowthRate", ""), b[1]),
                         evs(s["EVs"]) if "EVs" in s else b[2]]
            nforms += 1
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with open(OUT, "w", encoding="utf-8") as f:
        json.dump(data, f, separators=(",", ":"), sort_keys=True)
    print(f"{len(data)} especies/formas ({nforms} formas) -> {OUT}")


if __name__ == "__main__":
    main()
