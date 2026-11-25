#!/usr/bin/env python3
"""Objetos de la mochila (GameItem) de la plantilla de proyecto, desde Pokémon Essentials.

Lee PBS/items.txt (nombres y descripciones en español, bolsillo, precio, usos y etiquetas) y
escribe un GameItem por objeto en _templates/project_base/data/items/<id>.tres, con su efecto
(`effect` + `effect_params`) según los ItemHandlers de Essentials (041_Items/003 y 004). Los
iconos se dejan vacíos (se asignarán después).

También escribe data/text/moves_es.json (id de Showdown -> nombre en español, de PBS/moves.txt
más los Movimientos Dinamax y Gigamax de MAX_MOVES_ES)
y data/text/abilities_es.json (lo mismo para las habilidades, de PBS/abilities.txt)
para las MT/MO, y data/text/items_index.json (id -> [nombre, bolsillo]).

Uso: python3 tools/rpg/build_items.py [ruta de Essentials]   (por defecto ../LA BASE DE SKY)
"""
import json
import os
import re
import shutil
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
BASE = os.path.join(ROOT, "_templates", "project_base")
SRC = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(ROOT), "LA BASE DE SKY")
BATTLE_DEX_ITEMS = os.path.join(ROOT, "data", "dex", "items")

FIELD_USE = {"OnPokemon": 1, "Direct": 2, "TM": 3, "HM": 4, "TR": 5}
BATTLE_USE = {"OnPokemon": 1, "OnMove": 2, "OnBattler": 3, "OnFoe": 4, "Direct": 5}
STAT_BY_WORD = {"attack": "atk", "defense": "def", "defend": "def", "spatk": "spa", "special": "spa",
                "spdef": "spd", "speed": "spe", "accuracy": "accuracy"}

# Movimientos Dinamax y Gigamax (Espada/Escudo): Essentials no los trae en PBS/moves.txt. Nombres
# oficiales en español (WikiDex: «Movimiento Dinamax» y «Movimiento Gigamax»).
MAX_MOVES_ES = {
    "maxguard": "Maxibarrera", "maxstrike": "Maxiataque", "maxflare": "Maxignición",
    "maxgeyser": "Maxichorro", "maxovergrowth": "Maxiflora", "maxlightning": "Maxitormenta",
    "maxhailstorm": "Maxihelada", "maxknuckle": "Maxipuño", "maxooze": "Maxiácido",
    "maxquake": "Maxitemblor", "maxairstream": "Maxiciclón", "maxmindstorm": "Maxionda",
    "maxflutterby": "Maxinsecto", "maxrockfall": "Maxilito", "maxphantasm": "Maxiespectro",
    "maxwyrmwind": "Maxidraco", "maxdarkness": "Maxisombra", "maxsteelspike": "Maximetal",
    "maxstarfall": "Maxiestela",
    "gmaxwildfire": "Gigallamarada", "gmaxbefuddle": "Gigaestupor", "gmaxvoltcrash": "Gigatronada",
    "gmaxgoldrush": "Gigamonedas", "gmaxchistrike": "Gigapuñición", "gmaxterror": "Gigaaparición",
    "gmaxfoamburst": "Gigaespuma", "gmaxresonance": "Gigamelodía", "gmaxcuddle": "Gigaternura",
    "gmaxreplenish": "Gigarreciclaje", "gmaxmalodor": "Gigapestilencia", "gmaxmeltdown": "Gigafundido",
    "gmaxwindrage": "Gigahuracán", "gmaxgravitas": "Gigabóveda", "gmaxstonesurge": "Gigatrampa rocas",
    "gmaxvolcalith": "Gigarroca ígnea", "gmaxtartness": "Gigacorrosión", "gmaxsweetness": "Giganéctar",
    "gmaxsandblast": "Gigapolvareda", "gmaxstunshock": "Gigadescarga", "gmaxcentiferno": "Gigacienfuegos",
    "gmaxsmite": "Gigacastigo", "gmaxsnooze": "Gigasopor", "gmaxfinale": "Gigacolofón",
    "gmaxsteelsurge": "Gigatrampa acero", "gmaxdepletion": "Gigadesgaste", "gmaxvinelash": "Gigalianas",
    "gmaxcannonade": "Gigacañonazo", "gmaxdrumsolo": "Gigarredoble", "gmaxfireball": "Gigaesfera ígnea",
    "gmaxhydrosnipe": "Gigadisparo", "gmaxoneblow": "Gigagolpe brusco", "gmaxrapidflow": "Gigagolpe fluido",
}

# Objetos clave de las mecánicas de combate que Essentials no trae (el Mega Aro sí). Los pide
# MecanicasCombate en modo normal; nombres oficiales en español.
EXTRA_ITEMS = [
    {"ID": "ZRING", "Name": "Pulsera Z", "NamePlural": "Pulseras Z", "Pocket": "8", "Price": "0",
     "Description": "Pulsera que permite usar movimientos Z si el Pokémon lleva un cristal Z.",
     "Flags": "KeyItem,ZRing"},
    {"ID": "DYNAMAXBAND", "Name": "Maximuñequera", "NamePlural": "Maximuñequeras", "Pocket": "8",
     "Price": "0", "Description": "Muñequera que permite dinamizar a los Pokémon en las zonas Dinamax.",
     "Flags": "KeyItem,DynamaxBand"},
    {"ID": "TERAORB", "Name": "Teraorbe", "NamePlural": "Teraorbes", "Pocket": "8", "Price": "0",
     "Description": "Orbe que permite teracristalizar a un Pokémon. Se recarga en los Centros Pokémon.",
     "Flags": "KeyItem,TeraOrb"},
]

# Efectos de Essentials (REBALANCED_HEALING_ITEM_AMOUNTS, Gen 7+).
EFFECTS = {}


def put(ids, effect, **params):
    for i in ids.split():
        EFFECTS[i] = (effect, params)


put("potion berryjuice sweetheart", "heal_hp", amount=20)
put("superpotion", "heal_hp", amount=60)
put("hyperpotion", "heal_hp", amount=120)
put("maxpotion", "heal_hp", full=True)
put("freshwater", "heal_hp", amount=30)
put("sodapop", "heal_hp", amount=50)
put("lemonade", "heal_hp", amount=70)
put("moomoomilk", "heal_hp", amount=100)
put("oranberry", "heal_hp", amount=10)
put("sitrusberry", "heal_hp", fraction=0.25)
put("energypowder", "heal_hp", amount=60)
put("energyroot", "heal_hp", amount=120)
put("fullrestore", "full_restore")
put("antidote pechaberry", "cure_status", status=["psn", "tox"])
put("burnheal rawstberry", "cure_status", status=["brn"])
put("paralyzeheal parlyzheal cheriberry", "cure_status", status=["par"])
put("iceheal aspearberry", "cure_status", status=["frz"])
put("awakening chestoberry blueflute", "cure_status", status=["slp"])
put("fullheal healpowder lavacookie oldgateau casteliacone lumiosegalette shaloursable "
    "bigmalasada ragecandybar lumberry pewtercrunchies jubilifemuffin", "cure_status", status=["all"])
put("revive", "revive", fraction=0.5)
put("maxrevive revivalherb maxhoney", "revive", fraction=1.0)
put("ether leppaberry", "restore_pp", amount=10)
put("maxether", "restore_pp", full=True)
put("elixir", "restore_pp", amount=10, all_moves=True)
put("maxelixir", "restore_pp", full=True, all_moves=True)
put("ppup", "pp_up", stages=1)
put("ppmax", "pp_up", stages=3)
for stat, ids in {"hp": "hpup healthmochi", "atk": "protein musclemochi", "def": "iron resistmochi",
                  "spa": "calcium geniusmochi", "spd": "zinc clevermochi", "spe": "carbos swiftmochi"}.items():
    put(ids, "ev_up", stat=stat, amount=10)
for stat, word in {"hp": "health", "atk": "muscle", "def": "resist", "spa": "genius", "spd": "clever", "spe": "swift"}.items():
    put(f"{word}feather {word}wing", "ev_up", stat=stat, amount=1)
for stat, ids in {"hp": "pomegberry", "atk": "kelpsyberry", "def": "qualotberry", "spa": "hondewberry",
                  "spd": "grepaberry", "spe": "tamatoberry"}.items():
    put(ids, "ev_down", stat=stat, amount=10)
put("freshstartmochi", "ev_reset")
for nat in ("lonely adamant naughty brave bold impish lax relaxed modest mild rash quiet calm gentle "
            "careful sassy timid hasty jolly naive serious").split():
    put(nat + "mint", "mint", nature=nat.capitalize())
put("rarecandy", "level_up", levels=1)
put("expcandyxs", "exp_candy", exp=100)
put("expcandys", "exp_candy", exp=800)
put("expcandym", "exp_candy", exp=3000)
put("expcandyl", "exp_candy", exp=10000)
put("expcandyxl", "exp_candy", exp=30000)
put("abilitycapsule", "ability_capsule")
put("abilitypatch", "ability_patch")
put("repel", "repel", steps=100)
put("superrepel", "repel", steps=200)
put("maxrepel", "repel", steps=250)
put("escaperope", "escape_rope")
put("bicycle machbike acrobike", "bicycle")
put("guardspec", "guard_spec")
put("direhit", "dire_hit", stages=2)
put("direhit2", "dire_hit", stages=2)
put("direhit3", "dire_hit", stages=3)
put("pokedoll fluffytail poketoy", "escape_battle")
put("pokeflute", "poke_flute")
BALL_RATE = {"greatball": 1.5, "ultraball": 2.0, "masterball": 255.0, "safariball": 1.5, "sportball": 1.5}


def parse(path):
    out, cur = [], None
    with open(path, encoding="utf-8-sig") as f:
        for line in f:
            line = line.strip()
            if line.startswith("["):
                cur = {"ID": line[1:-1]}
                out.append(cur)
            elif cur is not None and "=" in line and not line.startswith("#"):
                k, v = (s.strip() for s in line.split("=", 1))
                cur[k] = v
    return out


def gd_str(s):
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n") + '"'


def gd_value(v):
    if isinstance(v, bool):
        return "true" if v else "false"
    if isinstance(v, (int, float)):
        return repr(v)
    if isinstance(v, str):
        return gd_str(v)
    if isinstance(v, list):
        return "[" + ", ".join(gd_value(x) for x in v) + "]"
    if isinstance(v, dict):
        return "{\n" + ",\n".join(f"{gd_str(k)}: {gd_value(x)}" for k, x in v.items()) + "\n}"
    raise TypeError(v)


def effect_for(iid, it, flags):
    if iid in EFFECTS:
        return EFFECTS[iid]
    if "PokeBall" in flags:
        return "poke_ball", {"rate": BALL_RATE.get(iid, 1.0)}
    if "XItem" in flags and iid.startswith("x"):
        m = re.match(r"x([a-z]+?)(\d?)$", iid)
        stat = STAT_BY_WORD.get(m.group(1)) if m else None
        if stat:
            return "x_item", {"stat": stat, "stages": int(m.group(2)) if m.group(2) else 2}
    if "EvolutionStone" in flags:
        return "evolution_item", {}
    if it.get("FieldUse") == "Direct":
        return "field_hook", {}
    return "", {}


def main():
    items = parse(os.path.join(SRC, "PBS", "items.txt"))
    known = {it["ID"].lower() for it in items}
    items += [it for it in EXTRA_ITEMS if it["ID"].lower() not in known]
    out_dir = os.path.join(BASE, "data", "items")
    shutil.rmtree(out_dir, ignore_errors=True)
    os.makedirs(out_dir)
    battle_ids = {f[:-5] for f in os.listdir(BATTLE_DEX_ITEMS) if f.endswith(".tres")}
    stats = {"effects": 0, "battle": 0}
    index = {}
    for it in items:
        iid = it["ID"].lower()
        flags = [f.strip() for f in it.get("Flags", "").split(",") if f.strip()]
        effect, params = effect_for(iid, it, flags)
        props = {
            "id": iid, "name": it.get("Name", iid), "name_plural": it.get("NamePlural", it.get("Name", iid)),
            "pocket": int(it.get("Pocket", 1)), "price": int(it.get("Price", 0)),
            "description": it.get("Description", ""),
        }
        if "SellPrice" in it:
            props["sell_price"] = int(it["SellPrice"])
        if it.get("FieldUse") in FIELD_USE:
            props["field_use"] = FIELD_USE[it["FieldUse"]]
        if it.get("BattleUse") in BATTLE_USE:
            props["battle_use"] = BATTLE_USE[it["BattleUse"]]
        if it.get("Consumable", "true").lower() == "false" or "KeyItem" in flags \
                or it.get("FieldUse") in ("TM", "HM"):   # MT infinitas (Gen 5+)
            props["consumable"] = False
        if "Move" in it:
            props["move"] = it["Move"].lower()
        if iid in battle_ids:
            props["battle_item"] = iid
            stats["battle"] += 1
        if effect:
            props["effect"] = effect
            stats["effects"] += 1
            if params:
                props["effect_params"] = params
        lines = ['[gd_resource type="Resource" script_class="GameItem" format=3]', "",
                 '[ext_resource type="Script" path="res://addons/nova_rpg/game/game_item.gd" id="1_script"]', "",
                 "[resource]", 'script = ExtResource("1_script")']
        for k, v in props.items():
            if k in ("id", "move", "battle_item", "effect"):
                lines.append(f"{k} = &{gd_str(v)}")
            else:
                lines.append(f"{k} = {gd_value(v)}")
        if flags:
            lines.append("flags = PackedStringArray(" + ", ".join(gd_str(f) for f in flags) + ")")
        index[iid] = [props["name"], props["pocket"]]
        with open(os.path.join(out_dir, iid + ".tres"), "w", encoding="utf-8") as f:
            f.write("\n".join(lines) + "\n")
    moves = {}
    for mv in parse(os.path.join(SRC, "PBS", "moves.txt")):
        moves[mv["ID"].lower()] = mv.get("Name", mv["ID"])
    for mid, nombre in MAX_MOVES_ES.items():
        moves.setdefault(mid, nombre)
    text_dir = os.path.join(BASE, "data", "text")
    os.makedirs(text_dir, exist_ok=True)
    with open(os.path.join(text_dir, "moves_es.json"), "w", encoding="utf-8") as f:
        json.dump(moves, f, ensure_ascii=False, separators=(",", ":"), sort_keys=True)
    abilities = {ab["ID"].lower(): ab.get("Name", ab["ID"]) for ab in parse(os.path.join(SRC, "PBS", "abilities.txt"))}
    with open(os.path.join(text_dir, "abilities_es.json"), "w", encoding="utf-8") as f:
        json.dump(abilities, f, ensure_ascii=False, separators=(",", ":"), sort_keys=True)
    # Índice ligero (id -> [nombre, bolsillo]) para listas como el menú de depuración, sin
    # cargar cada .tres. Los objetos nuevos que no estén aquí se listan por su id.
    with open(os.path.join(text_dir, "items_index.json"), "w", encoding="utf-8") as f:
        json.dump(index, f, ensure_ascii=False, separators=(",", ":"), sort_keys=True)
    print(f"{len(items)} objetos ({stats['effects']} con efecto, {stats['battle']} con BattleItem); {len(moves)} movimientos")


if __name__ == "__main__":
    main()
