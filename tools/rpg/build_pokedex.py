#!/usr/bin/env python3
"""Datos de la Pokédex de la plantilla de proyecto, desde Pokémon Essentials (PBS).

Escribe en _templates/project_base/data/pokedex/:
  entries.json        id de Showdown -> {category, height (m), weight (kg), color, shape, habitat,
                      text (descripción en español), generation}   (PBS/pokemon.txt)
  regional/<n>.tres   un RegionalDex por Pokédex regional (PBS/regional_dexes.txt, nombres de
                      Settings.pokedex_names: Kanto, Johto, Hoenn, Sinnoh, Teselia, Kalos, Alola,
                      Galar, Paldea)
  pokedex_config.tres PokedexConfig con esas Pokédex y la Nacional
  index.json          índice ligero de la lista (tools/rpg/build_pokedex_index.py)

Uso: python3 tools/rpg/build_pokedex.py [ruta de Essentials]
"""
import json
import os
import re
import shutil
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SRC = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(ROOT), "LA BASE DE SKY")
OUT = os.path.join(ROOT, "_templates", "project_base", "data", "pokedex")
NAMES = ["Kanto", "Johto", "Hoenn", "Sinnoh", "Teselia", "Kalos", "Alola", "Galar", "Paldea"]
SPECIAL = {"nidoranfe": "nidoranf", "nidoranma": "nidoranm"}


def sid(name):
    s = re.sub(r"[^a-z0-9]", "", name.lower())
    return SPECIAL.get(s, s)


def sections(path):
    out, cur = [], None
    for line in open(path, encoding="utf-8-sig"):
        line = line.strip()
        if line.startswith("["):
            cur = {"_id": line[1:-1]}
            out.append(cur)
        elif cur is not None and "=" in line and not line.startswith("#"):
            k, v = (x.strip() for x in line.split("=", 1))
            cur[k] = v
    return out


def gd_str(s):
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"'


def main():
    shutil.rmtree(OUT, ignore_errors=True)
    os.makedirs(os.path.join(OUT, "regional"))
    entries = {}
    for s in sections(os.path.join(SRC, "PBS", "pokemon.txt")):
        entries[sid(s["_id"])] = {
            "category": s.get("Category", ""), "height": float(s.get("Height", 0) or 0),
            "weight": float(s.get("Weight", 0) or 0), "color": s.get("Color", ""), "shape": s.get("Shape", ""),
            "habitat": s.get("Habitat", ""), "text": s.get("Pokedex", ""), "generation": int(s.get("Generation", 0) or 0),
        }
    with open(os.path.join(OUT, "entries.json"), "w", encoding="utf-8") as f:
        json.dump(entries, f, ensure_ascii=False, separators=(",", ":"), sort_keys=True)
    # Pokédex regionales
    dexes, cur = [], None
    for line in open(os.path.join(SRC, "PBS", "regional_dexes.txt"), encoding="utf-8-sig"):
        line = line.strip()
        if line.startswith("["):
            cur = []
            dexes.append(cur)
        elif cur is not None and line and not line.startswith("#"):
            cur += [sid(x) for x in line.split(",") if x.strip()]
    ids = []
    for i, species in enumerate(dexes):
        name = NAMES[i] if i < len(NAMES) else "Regional %d" % i
        rid = name.lower()
        ids.append(rid)
        lines = ['[gd_resource type="Resource" script_class="RegionalDex" format=3]', "",
                 '[ext_resource type="Script" path="res://addons/nova_rpg/pokedex/regional_dex.gd" id="1"]', "",
                 "[resource]", 'script = ExtResource("1")', "id = %s" % gd_str(rid),
                 "name = %s" % gd_str("Pokédex de " + name),
                 "species = PackedStringArray(%s)" % ", ".join(gd_str(x) for x in species)]
        with open(os.path.join(OUT, "regional", rid + ".tres"), "w", encoding="utf-8") as f:
            f.write("\n".join(lines) + "\n")
    ext = "".join('[ext_resource type="Resource" path="res://data/pokedex/regional/%s.tres" id="d%d"]\n' % (r, i)
                  for i, r in enumerate(ids))
    cfg = ('[gd_resource type="Resource" script_class="PokedexConfig" format=3]\n\n'
           '[ext_resource type="Script" path="res://addons/nova_rpg/pokedex/pokedex_config.gd" id="1"]\n' + ext +
           '\n[resource]\nscript = ExtResource("1")\n'
           'regional_dexes = [%s]\n' % ", ".join('ExtResource("d%d")' % i for i in range(len(ids))))
    with open(os.path.join(OUT, "pokedex_config.tres"), "w", encoding="utf-8") as f:
        f.write(cfg)
    print("%d fichas, %d Pokédex regionales" % (len(entries), len(ids)))
    # El índice ligero de la lista (index.json) sale de entries.json y del Dex de combate.
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    import build_pokedex_index
    build_pokedex_index.main()


if __name__ == "__main__":
    main()
