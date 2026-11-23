#!/usr/bin/env python3
"""Animaciones comunes del combate de Pokémon Essentials -> plantilla de proyecto.

Lee Data/PkmnAnimations.rxdata (Marshal de Ruby, con tools/battle/ruby_marshal.py) y exporta
las animaciones "Common:*" (subir/bajar características, estados, clima, terrenos, Mega
Evolución, Regresión Primigenia, Ultraexplosión, Poder Z, objetos, bayas...) a:

  _templates/project_base/data/battle/animations/<id>.json   (id: "stat_up", "paralysis"...)
  _templates/project_base/graphics/battle_anims/<hoja>.png   hojas de 192×192 por celda
  _templates/project_base/audio/sfx/anim/<sonido>             sonidos de las animaciones
  _templates/project_base/graphics/ui/battle/                 botón ACCIÓN e iconos Mega/Primigenia
  _templates/project_base/graphics/battle/                    Poké Balls (ball_<id>.png, _open) y
                                                              piezas de su destello (ball_burst_*.png)

Formato del JSON (lo reproduce BattleAnimPlayer en addons/nova_battle/stage/):
  {"name", "graphic", "hue", "position", "speed",
   "frames": [[cel o null, ...], ...],
   "timings": [{"frame", "type", "name", "volume", "pitch", "bg_x", "bg_y", "opacity",
                "color", "duration", "flash_scope", "flash_color", "flash_duration"}]}
  cel = [x, y, zoom_x, angle, mirror, blend, visible, pattern, opacity, zoom_y,
         color_r, color_g, color_b, color_a, tone_r, tone_g, tone_b, tone_gray, priority, focus]
  (pattern -1 = sprite del usuario, -2 = del objetivo; focus 1 objetivo, 2 usuario,
   3 usuario y objetivo, 4 pantalla; priority 0 detrás, 1 delante, 2 justo detrás del foco,
   3 justo delante). Coordenadas de la escena de Essentials (512×384; usuario en (128, 224),
   objetivo en (384, 96)), a 20 fotogramas por segundo.

Uso: python3 tools/battle/build_battle_anims.py [ruta de Essentials]
"""
import json
import os
import re
import shutil
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import ruby_marshal as rm  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
BASE = os.path.join(ROOT, "_templates", "project_base")
SRC = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(ROOT), "LA BASE DE SKY")

# Índices de AnimFrame (008_BattleAnimationPlayer.rb)
X, Y, ZOOMX, ANGLE, MIRROR, BLEND, VISIBLE, PATTERN, OPACITY = 0, 1, 2, 3, 4, 5, 6, 7, 8
ZOOMY, CR, CG, CB, CA, TR, TG, TB, TGRAY = 11, 12, 13, 14, 15, 16, 17, 18, 19
PRIORITY, FOCUS = 25, 26


def anim_id(name):
    """"Common:StatUp" -> "stat_up", "Common:Fade in" -> "fade_in"."""
    n = name.split(":", 1)[1]
    n = re.sub(r"([a-z0-9])([A-Z])", r"\1_\2", n)
    return re.sub(r"[^a-z0-9]+", "_", n.lower()).strip("_")


def num(v, default=0):
    if v is None:
        return default
    if isinstance(v, float):
        return round(v, 2)
    return v


def cel_out(c):
    if c is None:
        return None
    g = lambda i, d=0: num(c[i] if i < len(c) else None, d)
    return [g(X), g(Y), g(ZOOMX, 100), g(ANGLE), g(MIRROR), g(BLEND), g(VISIBLE, 1), g(PATTERN),
            g(OPACITY, 255), g(ZOOMY, 100), g(CR), g(CG), g(CB), g(CA), g(TR), g(TG), g(TB), g(TGRAY),
            g(PRIORITY, 1), g(FOCUS, 4)]


def find(d, name, exts):
    for ext in [""] + exts:
        p = os.path.join(d, name + ext)
        if os.path.isfile(p):
            return p
    return None


def main():
    anims = rm.load(os.path.join(SRC, "Data", "PkmnAnimations.rxdata"))
    out_dir = os.path.join(BASE, "data", "battle", "animations")
    gfx_dir = os.path.join(BASE, "graphics", "battle_anims")
    se_dir = os.path.join(BASE, "audio", "sfx", "anim")
    for d in (out_dir, gfx_dir, se_dir):
        shutil.rmtree(d, ignore_errors=True)
        os.makedirs(d)
    src_gfx = os.path.join(SRC, "Graphics", "Animations")
    src_se = os.path.join(SRC, "Audio", "SE", "Anim")
    copied_gfx, copied_se = {}, {}

    def copy_gfx(name):
        if not name:
            return ""
        if name not in copied_gfx:
            p = find(src_gfx, name, [".png"])
            if not p:
                copied_gfx[name] = ""
            else:
                dst = os.path.basename(p)
                shutil.copyfile(p, os.path.join(gfx_dir, dst))
                copied_gfx[name] = dst
        return copied_gfx[name]

    def copy_se(name):
        if not name:
            return ""
        if name not in copied_se:
            p = find(src_se, name, [".ogg", ".wav", ".mp3"])
            if not p:
                copied_se[name] = ""
            else:
                dst = os.path.basename(p)
                shutil.copyfile(p, os.path.join(se_dir, dst))
                copied_se[name] = dst
        return copied_se[name]

    index = {}
    for a in anims.get("array"):
        if a is None or not str(a.get("name", "")).startswith("Common:"):
            continue
        aid = anim_id(a.get("name"))
        timings = []
        for t in a.get("timing") or []:
            tt = t.get("timingType") or 0
            name = t.get("name") or ""
            entry = {"frame": t.get("frame") or 0, "type": tt}
            if tt == 0:
                entry["name"] = copy_se(name)        # "" = grito del usuario
                entry["volume"] = t.get("volume") or 80
                entry["pitch"] = t.get("pitch") or 100
                entry["flash_scope"] = t.get("flashScope") or 0
                entry["flash_color"] = rm.color(t.get("flashColor"))
                entry["flash_duration"] = t.get("flashDuration") or 5
            else:
                if tt in (1, 3):
                    entry["name"] = copy_gfx(name)
                for k, src in (("bg_x", "bgX"), ("bg_y", "bgY"), ("opacity", "opacity")):
                    if t.get(src) is not None:
                        entry[k] = num(t.get(src))
                cols = [t.get(c) for c in ("colorRed", "colorGreen", "colorBlue", "colorAlpha")]
                if any(c is not None for c in cols):
                    entry["color"] = [num(c, None) for c in cols]
                entry["duration"] = t.get("duration") or 5
            timings.append(entry)
        data = {
            "name": a.get("name"),
            "graphic": copy_gfx(a.get("graphic") or ""),
            "hue": a.get("hue") or 0,
            "position": a.get("position") or 4,
            "speed": a.get("speed") or 20,
            "frames": [[cel_out(c) for c in fr] for fr in (a.get("array") or [])],
            "timings": timings,
        }
        with open(os.path.join(out_dir, aid + ".json"), "w", encoding="utf-8") as f:
            json.dump(data, f, ensure_ascii=False, separators=(",", ":"))
        index[aid] = a.get("name")
    # Sprites de interfaz de las mecánicas (Graphics/UI/Battle): botón ACCIÓN (normal/elegido),
    # icono de Mega y de Regresión Primigenia para el cuadro de PS.
    ui_dir = os.path.join(BASE, "graphics", "ui", "battle")
    os.makedirs(ui_dir, exist_ok=True)
    for src, dst in (("cursor_mega.png", "action_button.png"), ("icon_mega.png", "icon_mega.png"),
                     ("icon_primal_Groudon.png", "icon_primal_groudon.png"),
                     ("icon_primal_Kyogre.png", "icon_primal_kyogre.png")):
        shutil.copyfile(os.path.join(SRC, "Graphics", "UI", "Battle", src), os.path.join(ui_dir, dst))
    # Poké Balls del lanzamiento al sacar un Pokémon (Battle::Scene::Animation::PokeballPlayerSendOut y
    # BallAnimationMixin#ballBurst): de cada Ball, la hoja de giro (fotogramas de alto/2 × alto, arriba
    # cerrada) y la abierta, como ball_<id>.png / ball_<id>_open.png con el id de GameItem
    # (ball_POKEBALL.png -> ball_pokeball.png); y las piezas del destello (ballBurst_<x>.png ->
    # ball_burst_<x>.png: rayo, partículas, destellos, burbuja, telaraña...). ring4 es un .bmp: donde la captura
    # lo pide, BallBurst usa la partícula en su lugar.
    ball_dir = os.path.join(BASE, "graphics", "battle")
    os.makedirs(ball_dir, exist_ok=True)
    anim_gfx = os.path.join(SRC, "Graphics", "Battle animations")
    n_balls = 0
    for src in sorted(os.listdir(anim_gfx)):
        if not src.endswith(".png"):
            continue
        if src.startswith("ball_"):
            dst = src.lower()
            n_balls += 0 if src.endswith("_open.png") else 1
        elif src.startswith("ballBurst_"):
            dst = "ball_burst_" + src[len("ballBurst_"):].lower()
        else:
            continue
        shutil.copyfile(os.path.join(anim_gfx, src), os.path.join(ball_dir, dst))
    print(f"{n_balls} Poké Balls con su destello")
    ball_burst_table(os.path.join(BASE, "data", "battle", "ball_burst.json"))
    with open(os.path.join(out_dir, "_index.json"), "w", encoding="utf-8") as f:
        json.dump(index, f, ensure_ascii=False, indent=1, sort_keys=True)
    print(f"{len(index)} animaciones, {sum(1 for v in copied_gfx.values() if v)} hojas, "
          f"{sum(1 for v in copied_se.values() if v)} sonidos")


def ball_burst_table(dst):
    """Lo que cambia según la Poké Ball, leído de BallAnimationMixin (008_Battle_Scene_BaseAnimation.rb):

    "colors":    color del Pokémon al salir o entrar (getBattlerColorFromPokeBall), [r, g, b] 0..255;
                 "default" para las que no salen (Poké Ball, Sport Ball, Bonguri...).
    "send_out":  BALL_BURST_VARIANCES, el destello al salir: por Ball
                 {"ray": [tono inicial, final], "top_particle"/"bottom_particle"/"top_glare"/"bottom_glare":
                  [archivo, tono inicial, final]}; tono = Tone de RGSS [r, g, b] (-255..255, se suma).
    "capture":   BALL_BURST_CAPTURE_VARIANCES, el destello al meterse el Pokémon en la Ball al
                 capturar (ballBurstCapture): por Ball {"top_glare"/"middle_glare"/"bottom_glare"/
                  "top_particle"/"bottom_particle": [archivo, tono inicial, final], "ring": [inicial, final]}.
    Ids en minúsculas, como GameItem (POKEBALL -> pokeball).
    """
    src = os.path.join(SRC, "Data", "Scripts", "031_Scene", "008_Battle_Scene_BaseAnimation.rb")
    with open(src, encoding="utf-8") as f:
        rb = f.read()
    colors = {}
    m = re.search(r"def getBattlerColorFromPokeBall.*?\n  end", rb, re.S)
    for ball, r, g, b in re.findall(r"when :(\w+)\s+then return Color\.new\((\d+),\s*(\d+),\s*(\d+)\)", m.group(0)):
        colors[ball.lower()] = [int(r), int(g), int(b)]
    r, g, b = re.search(r"return Color\.new\((\d+),\s*(\d+),\s*(\d+)\)\s+# Poké Ball", m.group(0)).groups()
    colors["default"] = [int(r), int(g), int(b)]
    body = re.search(r"BALL_BURST_VARIANCES = \{(.*?)\n  \}", rb, re.S).group(1)
    tone = r"Tone\.new\((-?\d+),\s*(-?\d+),\s*(-?\d+)\)"
    send_out = {}
    for ball, entry in re.findall(r":(\w+)\s*=>\s*\[(.*?)\]", body, re.S):
        entry = re.sub(r"#[^\n]*", "", entry)   # comentarios
        tones = [[int(x) for x in t] for t in re.findall(tone, entry)]
        files = re.findall(r'"(\w+)"', entry)
        assert len(tones) == 10 and len(files) == 4, ball
        send_out[ball.lower()] = {
            "ray": tones[0:2],
            "top_particle": [files[0]] + tones[2:4],
            "bottom_particle": [files[1]] + tones[4:6],
            "top_glare": [files[2]] + tones[6:8],
            "bottom_glare": [files[3]] + tones[8:10],
        }
    body = re.search(r"BALL_BURST_CAPTURE_VARIANCES = \{(.*?)\n  \}", rb, re.S).group(1)
    capture = {}
    for ball, entry in re.findall(r":(\w+)\s*=>\s*\[(.*?)\]", body, re.S):
        entry = re.sub(r"#[^\n]*", "", entry)
        tones = [[int(x) for x in t] for t in re.findall(tone, entry)]
        files = re.findall(r'"(\w+)"', entry)
        assert len(tones) == 12 and len(files) == 5, ball
        capture[ball.lower()] = {
            "top_glare": [files[0]] + tones[0:2],
            "middle_glare": [files[1]] + tones[2:4],
            "bottom_glare": [files[2]] + tones[4:6],
            "top_particle": [files[3]] + tones[6:8],
            "bottom_particle": [files[4]] + tones[8:10],
            "ring": tones[10:12],
        }
    os.makedirs(os.path.dirname(dst), exist_ok=True)
    with open(dst, "w", encoding="utf-8") as f:
        json.dump({"colors": colors, "send_out": send_out, "capture": capture}, f, ensure_ascii=False,
                  indent=1, sort_keys=True)


if __name__ == "__main__":
    main()
