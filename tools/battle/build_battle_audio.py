#!/usr/bin/env python3
"""Sonidos genéricos del combate y gritos de la plantilla de proyecto, desde Pokémon Essentials.

Copia de Audio/SE de Essentials (los mismos que usa su Battle::Scene) a
_templates/project_base/audio/sfx/battle/ con nombres en minúscula:

  hit_normal, hit_super, hit_weak   golpe según la eficacia (Animation::BattlerDamage)
  faint                             Pokémon debilitado (Animation::BattlerFaint, "Pkmn faint")
  recall, flee, ability             retirar (y abrir la Poké Ball), huir, habilidad
  throw                             lanzar la Poké Ball
  stat_up, stat_down                subir y bajar características (Anim/increase, decrease)
  heal                              recuperar PS
  exp_gain, level_up                experiencia y subir de nivel

Y los gritos (Audio/SE/Cries/<ESPECIE>[_faint].ogg) a audio/cries/<id>[_faint].ogg (id como los
sprites: "pikachu"). Por defecto solo los de las especies de muestra; con --all, todos (~19 MB).

Uso: python3 tools/battle/build_battle_audio.py [--all] [ruta de Essentials]
"""
import os
import re
import shutil
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
BASE = os.path.join(ROOT, "_templates", "project_base")
args = [a for a in sys.argv[1:] if not a.startswith("--")]
ALL = "--all" in sys.argv
SRC = args[0] if args else os.path.join(os.path.dirname(ROOT), "LA BASE DE SKY")
SE = os.path.join(SRC, "Audio", "SE")

GENERIC = {
    "hit_normal": "Battle damage normal.ogg",
    "hit_super": "Battle damage super.ogg",
    "hit_weak": "Battle damage weak.ogg",
    "faint": "Pkmn faint.ogg",
    "recall": "Battle recall.ogg",
    "throw": "Battle throw.ogg",
    "flee": "Battle flee.ogg",
    "ability": "Battle ability.ogg",
    "stat_up": "Anim/increase.ogg",
    "stat_down": "Anim/decrease.ogg",
    "heal": "Use item in party.ogg",
    "exp_gain": "Pkmn exp gain.ogg",
    "level_up": "Pkmn level up.ogg",
}
SAMPLE_SPECIES = ["PIKACHU", "CHARIZARD", "GARCHOMP", "GENGAR", "LUCARIO", "GYARADOS",
                  # Familia de Eevee, para probar las evoluciones con piedras.
                  "EEVEE", "VAPOREON", "JOLTEON", "FLAREON", "ESPEON", "UMBREON", "LEAFEON", "GLACEON", "SYLVEON"]


def cry_id(name):
    # "PIKACHU" -> "pikachu", "PIKACHU_faint" -> "pikachu_faint", "CHARIZARD_1" -> "charizard_1"
    m = re.match(r"^(.*?)(_faint|_\d+)?$", name)
    return re.sub(r"[^a-z0-9]", "", m.group(1).lower()) + (m.group(2) or "").lower()


def main():
    out = os.path.join(BASE, "audio", "sfx", "battle")
    os.makedirs(out, exist_ok=True)
    for dst, src in GENERIC.items():
        shutil.copyfile(os.path.join(SE, src), os.path.join(out, dst + ".ogg"))
    cries_out = os.path.join(BASE, "audio", "cries")
    shutil.rmtree(cries_out, ignore_errors=True)
    os.makedirs(cries_out)
    n = 0
    for f in sorted(os.listdir(os.path.join(SE, "Cries"))):
        if not f.endswith(".ogg"):
            continue
        name = f[:-4]
        if not ALL and name.split("_")[0] not in SAMPLE_SPECIES:
            continue
        shutil.copyfile(os.path.join(SE, "Cries", f), os.path.join(cries_out, cry_id(name) + ".ogg"))
        n += 1
    print(f"{len(GENERIC)} sonidos de combate, {n} gritos")


if __name__ == "__main__":
    main()
