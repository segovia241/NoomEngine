#!/usr/bin/env python3
"""Índice ligero de la Pokédex de la plantilla: lo que necesita la lista para abrirse sin cargar
los .tres de las especies (cada uno lleva learnset, habilidades y tipos: leer las 1025 de la
Nacional costaba ~3 s la primera vez que se abría la Pokédex).

Lee data/dex/species/*.tres y data/dex/types/*.tres (el Dex de combate) y
_templates/project_base/data/pokedex/entries.json (las especies de la Nacional), y escribe
_templates/project_base/data/pokedex/index.json:

  {"version": 1,
   "species": [[id, número nacional, nombre, [tipos]], ...]   en el orden de la Nacional
                                                             (por número; sin número, al final)
   "forms":   {id: id de su especie base, ...}               las demás especies del Dex (formas:
                                                             Mega-Charizard X -> charizard)
  }

Hay que volver a ejecutarlo si cambian las especies del Dex (data/dex/species) o entries.json
(lo llama también tools/rpg/build_pokedex.py al terminar).

Uso: python3 tools/rpg/build_pokedex_index.py
"""
import json
import os
import re

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
DEX = os.path.join(ROOT, "data", "dex")
OUT_DIR = os.path.join(ROOT, "_templates", "project_base", "data", "pokedex")

EXT_RE = re.compile(r'^\[ext_resource [^\]]*path="([^"]+)"[^\]]*id="([^"]+)"')
PROP_RE = re.compile(r'^(\w+) = (.*)$')


def to_id(name):
    return re.sub(r"[^a-z0-9]", "", name.lower())


def parse_tres(path):
    """Devuelve ({id de ext_resource: ruta}, {propiedad: valor en texto}) de la sección [resource]."""
    ext, props, in_res = {}, {}, False
    with open(path, encoding="utf-8") as f:
        for line in f:
            line = line.rstrip("\n")
            if line.startswith("[ext_resource"):
                m = EXT_RE.match(line)
                if m:
                    ext[m.group(2)] = m.group(1)
            elif line.startswith("[resource]"):
                in_res = True
            elif line.startswith("["):
                in_res = False
            elif in_res:
                m = PROP_RE.match(line)
                if m:
                    props[m.group(1)] = m.group(2)
    return ext, props


def gd_string(v):
    v = v.strip()
    if v.startswith("&"):
        v = v[1:]
    return json.loads(v) if v.startswith('"') else v


def type_names():
    out = {}
    tdir = os.path.join(DEX, "types")
    for fn in os.listdir(tdir):
        if fn.endswith(".tres"):
            _, props = parse_tres(os.path.join(tdir, fn))
            out["res://data/dex/types/" + fn] = gd_string(props.get("name", '"%s"' % fn[:-5].capitalize()))
    return out


def main():
    types = type_names()
    species = {}
    sdir = os.path.join(DEX, "species")
    for fn in sorted(os.listdir(sdir)):
        if not fn.endswith(".tres"):
            continue
        ext, props = parse_tres(os.path.join(sdir, fn))
        sid = fn[:-5]
        tlist = []
        if "types" in props:
            # types = Array[ExtResource("6_x")]([ExtResource("7_a"), ExtResource("8_b")])
            inner = props["types"].split("(", 2)[-1] if "]([" in props["types"] else ""
            for rid in re.findall(r'ExtResource\("([^"]+)"\)', inner):
                tlist.append(types.get(ext.get(rid, ""), ""))
        species[sid] = {
            "name": gd_string(props.get("name", '"%s"' % sid)),
            "num": int(props.get("num", "0") or 0),
            "base": to_id(gd_string(props["base_species"])) if "base_species" in props else "",
            "types": [t for t in tlist if t],
        }
    with open(os.path.join(OUT_DIR, "entries.json"), encoding="utf-8") as f:
        national = list(json.load(f).keys())
    national = [i for i in national if i != "_"]

    def num(i):
        s = species.get(i)
        return s["num"] if s and s["num"] > 0 else 99999

    national.sort(key=lambda i: (num(i), i))
    rows = []
    for i in national:
        s = species.get(i, {"name": i, "num": 0, "types": []})
        rows.append([i, s["num"], s["name"], s["types"]])
    # Todas las especies del Dex que no son de la Nacional, con su base (o ellas mismas si no
    # tienen: las de CAP, MissingNo.): así PokedexState no carga ningún .tres para saberlo.
    in_national = set(national)
    forms = {i: (s["base"] or i) for i, s in sorted(species.items()) if i not in in_national}
    out = {"version": 1, "species": rows, "forms": forms}
    with open(os.path.join(OUT_DIR, "index.json"), "w", encoding="utf-8") as f:
        json.dump(out, f, ensure_ascii=False, separators=(",", ":"))
    print("índice: %d especies de la Nacional, %d formas" % (len(rows), len(forms)))


if __name__ == "__main__":
    main()
