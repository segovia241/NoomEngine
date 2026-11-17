#!/usr/bin/env python3
"""Tabla de formas de Essentials (ESPECIE_N, como CHARIZARD_1.png) -> id de Showdown (charizardmegax),
para el importador de recursos de Nova (NovaAssetImporter).

Las formas de PBS/pokemon_forms.txt se emparejan con las de Showdown (tools/battle/data/gen9/
species.json) por sus datos, no por el nombre (que va traducido): tipos, estadísticas base y la
Megapiedra (X/Y). Si varias formas de Showdown encajan igual (formas estéticas: gorras de Pikachu,
letras de Unown, dibujos de Vivillon), se usa el orden de formas de Showdown entre ellas.
Salida: tools/rpg/data/essentials_forms.json  {"CHARIZARD_1": "charizardmegax", ...}

Uso: python3 tools/rpg/build_essentials_forms.py [ruta de Essentials]
"""
import json
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SRC = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(ROOT), "LA BASE DE SKY")
OUT = os.path.join(ROOT, "tools", "rpg", "data", "essentials_forms.json")


def sid(s):
    return re.sub(r"[^a-z0-9]", "", s.lower())


# Palabras de los nombres de forma (traducidos) -> forma de Showdown, para desempatar formas estéticas.
WORDS = {"teselia": "unova", "mundial": "world", "companero": "partner", "companera": "starter",
         "roquera": "rockstar", "aristocrata": "belle", "superstar": "popstar", "erudita": "phd",
         "enmascarada": "libre", "coqueta": "cosplay", "alola": "alola", "galar": "galar", "hisui": "hisui",
         "paldea": "paldea"}


def plain(s):
    import unicodedata
    return "".join(c for c in unicodedata.normalize("NFD", s.lower()) if unicodedata.category(c) != "Mn")


def name_match(form_name, forme):
    """¿El nombre de forma de Essentials (traducido) habla de esta forma de Showdown?"""
    words = re.findall(r"[a-z0-9]+", plain(form_name))
    text = "".join(WORDS.get(w, w) for w in words)
    f = sid(forme)
    return bool(f) and f in text


def sections(path):
    cur = None
    for line in open(path, encoding="utf-8-sig"):
        line = line.strip()
        m = re.match(r"^\[(.+)\]$", line)
        if m:
            if cur:
                yield cur
            cur = {"_key": m.group(1)}
        elif cur is not None and "=" in line and not line.startswith("#"):
            k, v = line.split("=", 1)
            cur[k.strip()] = v.strip()
    if cur:
        yield cur


def main():
    sd = json.load(open(os.path.join(ROOT, "tools", "battle", "data", "gen9", "species.json")))
    base_data = {}
    for s in sections(os.path.join(SRC, "PBS", "pokemon.txt")):
        base_data[s["_key"]] = s
    out = {}
    unsure = 0
    for s in sections(os.path.join(SRC, "PBS", "pokemon_forms.txt")):
        name, _, num = s["_key"].partition(",")
        base_id = sid(name)
        base_id = {"nidoranfe": "nidoranf", "nidoranma": "nidoranm"}.get(base_id, base_id)
        if base_id not in sd or not num.isdigit():
            continue
        n = int(num)
        b = base_data.get(name, {})
        types = s.get("Types", b.get("Types", ""))
        stats = s.get("BaseStats", b.get("BaseStats", ""))
        order = sd[base_id].get("formeOrder") or []
        cands = [sid(f) for f in order[1:] if sid(f) in sd]
        def score(cid):
            e = sd[cid]
            sc = 0
            if types and [t.upper() for t in e.get("types", [])] == types.split(","):
                sc += 2
            if stats:
                hp, atk, de, spe, spa, spd = [int(x) for x in stats.split(",")]
                bs = e.get("baseStats", {})
                if [bs.get(k) for k in ("hp", "atk", "def", "spa", "spd", "spe")] == [hp, atk, de, spa, spd, spe]:
                    sc += 3
            stone = s.get("MegaStone", "")
            if stone:
                forme = (e.get("forme") or "").lower()
                if forme.startswith("mega"):
                    sc += 2
                    if stone.endswith("X") and forme.endswith("x") or stone.endswith("Y") and forme.endswith("y"):
                        sc += 2
            return sc
        if not cands:
            continue
        best = max(score(c) for c in cands)
        tied = [c for c in cands if score(c) == best]
        if len(tied) > 1 and s.get("FormName"):
            named = [c for c in tied if name_match(s["FormName"], sd[c].get("forme") or "")]
            if len(named) == 1:
                out["%s_%d" % (name, n)] = named[0]
                continue
        if len(tied) == 1 and best >= 3:
            out["%s_%d" % (name, n)] = tied[0]
        else:
            # Estéticas o dudosas: por orden entre las que encajan.
            idx = n - 1
            pick = tied[idx] if 0 <= idx < len(tied) else (order[n] if n < len(order) else None)
            if pick:
                out["%s_%d" % (name, n)] = sid(pick)
                unsure += 1
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with open(OUT, "w") as f:
        json.dump(out, f, indent=0, sort_keys=True)
    print("%d formas (%d por orden entre iguales) -> %s" % (len(out), unsure, OUT))
    for k in ["CHARIZARD_1", "CHARIZARD_2", "RATTATA_1", "SNEASEL_1", "PIKACHU_1", "PIKACHU_9", "MEOWTH_2", "TAUROS_2"]:
        print("  ", k, "->", out.get(k))


if __name__ == "__main__":
    main()
