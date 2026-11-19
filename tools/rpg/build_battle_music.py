#!/usr/bin/env python3
"""Música de combate de Black 2 / White 2 (pokebw2 res/sound) -> plantilla.

  audio/bgm/battle/vs_trainer.ogg  + data/music/battle_trainer.tres      SEQ_BGM_VS_TRAINER
      la de los entrenadores normales: empieza de golpe al verte / hablarle, antes de la
      transición (EventBattleCall_DecideEnvTrainer de enceff.c; BATTLE_CALL_STEP_PLAY_BGM).
  audio/bgm/battle/win_wild.ogg    + data/music/battle_win_wild.tres     SEQ_BGM_WIN1
      la del combate salvaje: suena al debilitarse el último Pokémon salvaje, antes de la
      experiencia (btl_server_flow.c, SC_PLAY_BGM con GetWinBGM; btl_setup.c: winBgm = WIN1).
  audio/bgm/battle/win_trainer.ogg + data/music/battle_win_trainer.tres  SEQ_BGM_WIN2
      la de los entrenadores normales: suena con «¡Has vencido a…!» (BattleClient_ExitTrainerBattle;
      btl_setup.c: winBgm = WIN2; WIN3 a WIN6 son de líderes, Alto Mando, Campeón...).

(La de los salvajes, SEQ_BGM_VS_NORAPOKE, la hace build_encounters.py.)

Uso: python3 tools/rpg/build_battle_music.py     (necesita ffmpeg)
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from nds_sseq import render as render_bgm  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(HERE))
BW2 = os.path.join(os.path.dirname(ROOT), "pokebw2")
BASE = os.path.join(ROOT, "_templates", "project_base")

TRACKS = [
    ("vs_trainer", "vs_trainer", "battle_trainer", "Combate contra entrenador (pokebw2 SEQ_BGM_VS_TRAINER)"),
    # (secuencia, ogg, tres, título)
    ("win1", "win_wild", "battle_win_wild", "Victoria contra Pokémon salvaje (pokebw2 SEQ_BGM_WIN1)"),
    ("win2", "win_trainer", "battle_win_trainer", "Victoria contra entrenador (pokebw2 SEQ_BGM_WIN2)"),
]


def main():
    snd = os.path.join(BW2, "res", "sound")
    for seq, ogg, tres, title in TRACKS:
        loop = render_bgm(snd, seq, os.path.join(BASE, "audio", "bgm", "battle", ogg + ".ogg"))
        with open(os.path.join(BASE, "data", "music", tres + ".tres"), "w", encoding="utf-8") as f:
            f.write('[gd_resource type="Resource" script_class="RpgMusicTrack" format=3]\n\n'
                    '[ext_resource type="Script" path="res://addons/nova_rpg/rpg_music_track.gd" id="1"]\n'
                    '[ext_resource type="AudioStream" path="res://audio/bgm/battle/%s.ogg" id="2"]\n\n'
                    '[resource]\nscript = ExtResource("1")\nstream = ExtResource("2")\nloop_offset = %.4f\n'
                    'title = "%s"\n' % (ogg, loop, title))
        print(f"{ogg}.ogg: bucle en {loop:.2f} s")


if __name__ == "__main__":
    main()
