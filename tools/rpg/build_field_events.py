#!/usr/bin/env python3
"""Recursos de los eventos de script del mapa (cinemáticas), desde pokebw2 (y pokeemerald para el corazón).

Globos de emoción (fldeff_emotion_bubble.c de pokebw2, «fldeff_gyoe.c» en la ROM: los modelos 50-53 del
archivo de efectos de campo; su textura, sisen_ef.png de 16 × 16, es el globo entero):
  graphics/field_effects/emotion_bubble_exclamation.png   res/field/effects/field_effect/050 («!»)
  graphics/field_effects/emotion_bubble_question.png      .../051 («?»)
  graphics/field_effects/emotion_bubble_note.png          .../052 (nota musical)
  graphics/field_effects/emotion_bubble_ellipsis.png      .../053 («...»)
  graphics/field_effects/emotion_bubble_heart.png         pokeemerald emotion_heart.png (B2W2 no tiene corazón)

Sonidos de los globos (FldeffEmotionBubble_PlaySe; el «...» no suena):
  audio/sfx/field/emote_exclamation.ogg   SEQ_SE_FLD_07
  audio/sfx/field/emote_question.ogg      SEQ_SE_SYS_62
  audio/sfx/field/emote_note.ogg          SEQ_SE_SYS_63

Música de evento (BGMPlay en los scripts de B2W2; BGMChangeMap vuelve a la del mapa):
  audio/bgm/event/follow_me.ogg + data/music/event_follow_me.tres   SEQ_BGM_E_TSURETEKE2 («acompáñame»)
  audio/bgm/event/emotion.ogg   + data/music/event_emotion.tres     SEQ_BGM_E_EMOTION (momento emotivo)

Uso: python3 tools/rpg/build_field_events.py     (necesita ffmpeg; pokebw2 y pokeemerald al lado)
"""
import os
import shutil
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from png_rgba import read_png_rgba, write_png_rgba  # noqa: E402
from nds_sseq import render as render_bgm  # noqa: E402
from nds_sequence import render as render_se  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(HERE))
GH = os.path.dirname(ROOT)
# En una copia aislada (.claude/worktrees/...) los repositorios vecinos están más arriba.
while not os.path.isdir(os.path.join(GH, "pokebw2")) and os.path.dirname(GH) != GH:
    GH = os.path.dirname(GH)
BW2 = os.path.join(GH, "pokebw2")
EMERALD = os.path.join(GH, "pokeemerald")
BASE = os.path.join(ROOT, "_templates", "project_base")

# Modelo del archivo de efectos de campo -> nombre del globo (EMOTION_BUBBLE_MODEL_FILES, por tipo).
BUBBLES = {"050": "exclamation", "051": "question", "052": "note", "053": "ellipsis"}
SOUNDS = {"fld_07": "emote_exclamation", "sys_62": "emote_question", "sys_63": "emote_note"}
MUSIC = {
    "e_tsureteke2": ("follow_me", "Evento: acompáñame (pokebw2 SEQ_BGM_E_TSURETEKE2)"),
    "e_emotion": ("emotion", "Evento: momento emotivo (pokebw2 SEQ_BGM_E_EMOTION)"),
}


def bubbles():
    out = os.path.join(BASE, "graphics", "field_effects")
    os.makedirs(out, exist_ok=True)
    for model, name in BUBBLES.items():
        src = os.path.join(BW2, "res", "field", "effects", "field_effect", model, "sisen_ef.png")
        shutil.copyfile(src, os.path.join(out, "emotion_bubble_%s.png" % name))
    # El corazón de pokeemerald: con paleta, el índice 0 (el color de la esquina) es transparente.
    w, h, rows = read_png_rgba(os.path.join(EMERALD, "graphics", "field_effects", "pics", "emotion_heart.png"))
    bg = rows[0][0]
    write_png_rgba(os.path.join(out, "emotion_bubble_heart.png"), w, h,
                   [[(0, 0, 0, 0) if px == bg else px for px in r] for r in rows])
    print("Globos: %s y heart" % ", ".join(BUBBLES.values()))


def sounds():
    snd = os.path.join(BW2, "res", "sound")
    out = os.path.join(BASE, "audio", "sfx", "field")
    os.makedirs(out, exist_ok=True)
    for seq, name in SOUNDS.items():
        try:
            render_se(snd, seq, os.path.join(out, name + ".ogg"))
        except KeyError:
            # Instrumentos que nds_sequence no toca (sin muestra propia, como SEQ_SE_SYS_63): el
            # secuenciador completo, como efecto de una vez.
            render_bgm(snd, seq, os.path.join(out, name + ".ogg"), group="se", one_shot=True)
            print("%s.ogg <- SEQ_SE_%s (secuenciador completo)" % (name, seq.upper()))
    print("Sonidos: %s" % ", ".join(SOUNDS.values()))


def music():
    snd = os.path.join(BW2, "res", "sound")
    os.makedirs(os.path.join(BASE, "audio", "bgm", "event"), exist_ok=True)
    os.makedirs(os.path.join(BASE, "data", "music"), exist_ok=True)
    for seq, (name, title) in MUSIC.items():
        loop = render_bgm(snd, seq, os.path.join(BASE, "audio", "bgm", "event", name + ".ogg"))
        with open(os.path.join(BASE, "data", "music", "event_%s.tres" % name), "w", encoding="utf-8") as f:
            f.write('[gd_resource type="Resource" script_class="RpgMusicTrack" format=3]\n\n'
                    '[ext_resource type="Script" path="res://addons/nova_rpg/rpg_music_track.gd" id="1"]\n'
                    '[ext_resource type="AudioStream" path="res://audio/bgm/event/%s.ogg" id="2"]\n\n'
                    '[resource]\nscript = ExtResource("1")\nstream = ExtResource("2")\nloop_offset = %.4f\n'
                    'title = "%s"\n' % (name, loop, title))
        print("Música: event_%s.tres (bucle desde %.2f s)" % (name, loop))


if __name__ == "__main__":
    bubbles()
    sounds()
    music()
