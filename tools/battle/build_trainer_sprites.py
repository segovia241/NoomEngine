#!/usr/bin/env python3
"""Entrenadores de Black 2 / White 2 (pokebw2) -> plantilla: sus sprites de combate animados y la
música de «te ha visto».

Los sprites se hornean con tools/extract/bw2_trainers.py (el mismo código que el extractor general,
tools/extract/extract_bw2.py, que saca los 219 a extraido/bw2/); aquí solo los que usa la plantilla:

  graphics/battle/trainers/back/<sprite>/frames.png + anim.json
      pkmn_trainer_nate, pkmn_trainer_rosa: el jugador (chico / chica, PlayerData.appearance), que
      lanza la Poké Ball al empezar el combate (secuencia 1; efectos BTLV_EFFECT_FIRST + 1 y + 3).
  graphics/battle/trainers/front/<sprite>/frames.png + anim.json + portrait.png
      los rivales de FRONT (TrainerData.sprite), con su animación de aparecer (secuencia 0; efecto
      BTLV_EFFECT_FIRST + 6).

Y la música de «te ha visto» de esas clases (tr_tool.c TRAINER_CLASS_RESOURCES, SEQ_BGM_EYE_*),
para TrainerData.encounter_music (tools/rpg/nds_sseq.py, una vuelta del bucle):

  audio/bgm/trainer/eye_NN.ogg + data/music/trainer_eye_NN.tres

Y la tabla de clases (tr_tool.c, enceff.c, btl_setup.c) para TrainerData.class_id: el sprite y la
música de «te ha visto», de combate y de victoria de cada clase de B2W2:

  data/trainer_classes.json

Uso: python3 tools/battle/build_trainer_sprites.py [ruta de pokebw2]   (necesita ffmpeg)
     --solo-graficos para no volver a tocar la música.
"""
import json
import os
import shutil
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
sys.path.insert(0, os.path.join(ROOT, "tools", "extract"))
sys.path.insert(0, os.path.join(ROOT, "tools", "rpg"))
import bw2_trainers  # noqa: E402

args = [a for a in sys.argv[1:] if not a.startswith("--")]
BW2 = args[0] if args else os.path.join(os.path.dirname(ROOT), "pokebw2")
BASE = os.path.join(ROOT, "_templates", "project_base")
OUT = os.path.join(BASE, "graphics", "battle", "trainers")

BACK = ["pkmn_trainer_nate", "pkmn_trainer_rosa"]
# Los de la plantilla (data/trainers/*.tres) y algunos de ejemplo para el menú de depuración.
FRONT = ["youngster", "lass", "hiker", "pkmn_trainer_rival", "pkmn_trainer_bianca"]
EYE = {"eye_01": "Te ha visto un entrenador (pokebw2 SEQ_BGM_EYE_01)",
       "eye_02": "Te ha visto una entrenadora (pokebw2 SEQ_BGM_EYE_02)"}


def main():
    read_nitro = bw2_trainers._nitro_reader(BW2)
    base = os.path.join(BW2, "res", "trainers", "sprites")
    if os.path.isdir(OUT):
        shutil.rmtree(OUT)
    for side, names in (("back", BACK), ("front", FRONT)):
        for name in names:
            info = bw2_trainers.write_sprite(os.path.join(base, side, name), os.path.join(OUT, side, name),
                                             read_nitro)
            print(f"{side}/{name}: {info['frame_count']} fotogramas")
    classes = bw2_trainers.read_classes(BW2)
    with open(os.path.join(BASE, "data", "trainer_classes.json"), "w", encoding="utf-8") as f:
        json.dump(classes, f, indent=1, ensure_ascii=False, sort_keys=True)
        f.write("\n")
    print(f"trainer_classes.json: {len(classes)} clases")
    if "--solo-graficos" in sys.argv:
        return
    from nds_sseq import render
    snd = os.path.join(BW2, "res", "sound")
    os.makedirs(os.path.join(BASE, "audio", "bgm", "trainer"), exist_ok=True)
    for seq, title in EYE.items():
        loop = render(snd, seq, os.path.join(BASE, "audio", "bgm", "trainer", seq + ".ogg"))
        with open(os.path.join(BASE, "data", "music", "trainer_" + seq + ".tres"), "w", encoding="utf-8") as f:
            f.write('[gd_resource type="Resource" script_class="RpgMusicTrack" format=3]\n\n'
                    '[ext_resource type="Script" path="res://addons/nova_rpg/rpg_music_track.gd" id="1"]\n'
                    '[ext_resource type="AudioStream" path="res://audio/bgm/trainer/%s.ogg" id="2"]\n\n'
                    '[resource]\nscript = ExtResource("1")\nstream = ExtResource("2")\nloop_offset = %.4f\n'
                    'title = "%s"\n' % (seq, loop, title))
        print(f"{seq}.ogg: bucle en {loop:.2f} s")


if __name__ == "__main__":
    main()
