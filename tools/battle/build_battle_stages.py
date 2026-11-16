#!/usr/bin/env python3
"""Escenarios de combate de la plantilla de proyecto, a partir de Pokémon Essentials.

Copia a _templates/project_base:
  graphics/battlebacks/   fondos (<n>_bg.png) y suelos (<n>_base0.png jugador, <n>_base1.png rival)
  audio/bgm/              battle_wild.ogg y battle_trainer.ogg
  graphics/pokemon/       sprites de muestra (front/ y back/, por id de Showdown) para la vista previa
  data/battle/pokemon_metrics.json   desplazamientos de los sprites (PBS/pokemon_metrics.txt)
y escribe un BattleBackdrop (data/battle_backdrops/<id>.tres) y un BattleStage
(data/battle_stages/<id>.tres) por escenario.

Uso: python3 tools/battle/build_battle_stages.py [ruta de Essentials]   (por defecto ../LA BASE DE SKY)
"""
import json
import os
import shutil
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
BASE = os.path.join(ROOT, "_templates", "project_base")
SRC = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(ROOT), "LA BASE DE SKY")
BB = os.path.join(SRC, "Graphics", "Battlebacks")

SAMPLE_SPECIES = ["PIKACHU", "CHARIZARD", "GARCHOMP", "GENGAR", "LUCARIO", "GYARADOS",
                  # Familia de Eevee, para probar las evoluciones con piedras.
                  "EEVEE", "VAPOREON", "JOLTEON", "FLAREON", "ESPEON", "UMBREON", "LEAFEON", "GLACEON", "SYLVEON"]

NAMES = {
    "field": "Campo", "grass": "Hierba", "sand": "Arena", "ice": "Hielo", "snow": "Nieve",
    "forest": "Bosque", "city": "Ciudad", "rocky": "Roca", "water": "Agua", "underwater": "Bajo el agua",
    "indoor1": "Interior 1", "indoor2": "Interior 2", "indoor3": "Interior 3",
    "cave1": "Cueva 1", "cave2": "Cueva 2", "cave3": "Cueva 3", "distortion": "Mundo Distorsión",
    "champion1": "Campeón 1", "champion2": "Campeón 2",
}
TIMES = {"eve": "atardecer", "night": "noche"}
# Suelos sin fondo propio (backdropBase de Essentials): con qué fondo van.
BASE_ONLY_BG = {"grass": "field", "sand": "field", "ice": "snow"}


def display_name(sid):
    parts = sid.split("_")
    time = parts.pop() if parts[-1] in TIMES else None
    head = parts[0]
    if head.startswith("elite"):
        name = "Alto Mando " + head[5:]
    else:
        name = NAMES.get(head, head.capitalize())
    if len(parts) > 1:
        name += " (" + {"ice": "hielo", "water": "agua"}.get(parts[1], parts[1]) + ")"
    if time:
        name += ", " + TIMES[time]
    return name


def stage_list(files):
    """[(id, bg, bases)] como pbCreateBackdropSprites: el suelo con hora si existe, si no el normal."""
    bgs = sorted(f[:-7] for f in files if f.endswith("_bg.png"))
    bases = sorted(f[:-10] for f in files if f.endswith("_base0.png") and f.replace("_base0", "_base1") in files)
    out = []
    for bg in bgs:
        base = bg if bg in bases else bg.rsplit("_", 1)[0]
        if base not in bases:
            base = None
        out.append((bg, bg, base))
    for base in bases:
        if base in bgs:
            continue
        head, _, rest = base.partition("_")
        if head.startswith("cave"):       # cave1_ice, cave1_water -> fondo cave1
            bg = head
        else:                            # grass_eve -> field_eve
            bg = BASE_ONLY_BG.get(head, "field") + ("_" + rest if rest else "")
        if bg in bgs:
            out.append((base, bg, base))
    return sorted(out)


def write(path, text):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8") as f:
        f.write(text)


def backdrop_tres(bg, base):
    res = ['[ext_resource type="Script" path="res://addons/nova_battle/stage/battle_backdrop.gd" id="1_script"]']
    props = ["script = ExtResource(\"1_script\")"]
    for key, name, rid in (("background", f"{bg}_bg", "2_bg"),
                           ("player_base", f"{base}_base0" if base else None, "3_player"),
                           ("enemy_base", f"{base}_base1" if base else None, "4_enemy")):
        if name is None:
            continue
        res.append(f'[ext_resource type="Texture2D" path="res://graphics/battlebacks/{name}.png" id="{rid}"]')
        props.append(f'{key} = ExtResource("{rid}")')
    return ('[gd_resource type="Resource" script_class="BattleBackdrop" format=3]\n\n'
            + "\n".join(res) + "\n\n[resource]\n" + "\n".join(props) + "\n")


def stage_tres(sid, music):
    return f'''[gd_resource type="Resource" script_class="BattleStage" format=3]

[ext_resource type="Script" path="res://addons/nova_battle/stage/battle_stage.gd" id="1_script"]
[ext_resource type="Resource" path="res://data/battle_backdrops/{sid}.tres" id="2_backdrop"]
[ext_resource type="AudioStream" path="res://audio/bgm/{music}.ogg" id="3_music"]

[resource]
script = ExtResource("1_script")
display_name = "{display_name(sid)}"
backdrop = ExtResource("2_backdrop")
music = ExtResource("3_music")
'''


def metrics():
    out = {}
    cur = None
    path = os.path.join(SRC, "PBS", "pokemon_metrics.txt")
    with open(path, encoding="utf-8-sig") as f:
        for line in f:
            line = line.strip()
            if line.startswith("["):
                key = line[1:-1]
                # Formas (PIKACHU,1) no se distinguen en los sprites de Showdown: solo la base.
                cur = None if "," in key else "".join(c for c in key.lower() if c.isalnum())
                if cur:
                    out[cur] = [0, 0, 0, 0, 0]
            elif cur and "=" in line:
                k, v = (s.strip() for s in line.split("=", 1))
                nums = [int(x) for x in v.split(",")]
                if k == "BackSprite":
                    out[cur][0:2] = nums
                elif k == "FrontSprite":
                    out[cur][2:4] = nums
                elif k == "FrontSpriteAltitude":
                    out[cur][4] = nums[0]
    return out


def main():
    files = set(os.listdir(BB))
    stages = stage_list(files)
    gfx = os.path.join(BASE, "graphics", "battlebacks")
    shutil.rmtree(gfx, ignore_errors=True)
    os.makedirs(gfx)
    for d in ("battle_backdrops", "battle_stages"):
        shutil.rmtree(os.path.join(BASE, "data", d), ignore_errors=True)
    used = set()
    for sid, bg, base in stages:
        used.add(f"{bg}_bg.png")
        if base:
            used.update({f"{base}_base0.png", f"{base}_base1.png"})
        music = "battle_trainer" if sid.startswith(("elite", "champion")) else "battle_wild"
        write(os.path.join(BASE, "data", "battle_backdrops", sid + ".tres"), backdrop_tres(bg, base))
        write(os.path.join(BASE, "data", "battle_stages", sid + ".tres"), stage_tres(sid, music))
    for f in sorted(used):
        shutil.copy(os.path.join(BB, f), gfx)
    bgm = os.path.join(BASE, "audio", "bgm")
    for src, dst in (("Battle wild.ogg", "battle_wild.ogg"), ("Battle trainer.ogg", "battle_trainer.ogg")):
        shutil.copy(os.path.join(SRC, "Audio", "BGM", src), os.path.join(bgm, dst))
    for side, sub in (("Front", "front"), ("Back", "back")):
        d = os.path.join(BASE, "graphics", "pokemon", sub)
        os.makedirs(d, exist_ok=True)
        for sp in SAMPLE_SPECIES:
            shutil.copy(os.path.join(SRC, "Graphics", "Pokemon", side, sp + ".png"), os.path.join(d, sp.lower() + ".png"))
    write(os.path.join(BASE, "data", "battle", "pokemon_metrics.json"),
          json.dumps(metrics(), separators=(",", ":"), sort_keys=True))
    print(f"{len(stages)} escenarios, {len(used)} imágenes de escenario")


if __name__ == "__main__":
    main()
