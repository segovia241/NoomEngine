#!/usr/bin/env python3
"""Efectos de combate de Black 2 / White 2 (pokebw2) -> plantilla: el clima al empezar y la subida y
bajada de características, con sus partículas, sonidos, fundidos y cámara.

En B2W2 son guiones de la máquina de efectos del combate (res/battle/animations/effects/NNN.s, el
efecto BTLV_EFFECT_FIRST (0x231) + NNN; btlv_effvm.c) que cargan partículas SPL
(res/particles/btlv_effvm_particles/N: particles.json + texturas) y las sueltan con EmitterAddOrtho:

  rain      055  BTLV_EFFECT_RAIN  (0x268)  sWeatherStartTable de src/ov167/btl_client.c
  hail      056  BTLV_EFFECT_HAIL  (0x269)
  sandstorm 057  BTLV_EFFECT_SAND  (0x26a)
  sun       058  BTLV_EFFECT_SHINE (0x26b)
  stat_up   048  0x261  BtlvCore_StartRankUpEffect
  stat_down 049  0x262

Escribe en _templates/project_base:
  graphics/battle/particles/<N>/particles.json + textureNN.png   (copia tal cual)
  audio/sfx/battle/effects/<se>.ogg                               (tools/rpg/nds_sseq.py, enteros)
  data/battle/bw2_effects.json   id -> {"effect": NNN, "commands": [...]} con los comandos del guion:
    ["palette_fade", target, evy, target_evy, wait, color]   (BtlvEffect_StartPaletteFade; 2 = escenario
                                                               y campo; color BGR555; evy de 16)
    ["mcss_pal_fade", targets, evy, target_evy, wait, color]  (los Pokémon; EFFVM_ALL = todos)
    ["camera", camera, frames, wait, brake]                    (CameraMovePreset 1: 15 al atacante,
                                                               17 al encuadre normal)
    ["se", nombre, pan, volumen]                               (PlaySE)
    ["emitter", partícula, recurso, from, offset_x, offset_y, offset_z, radius_scale, life_scale,
     scale_scale, camera_scale, posiciones]                    (EmitterAddOrtho)
    ["wait_frames", n]  ["wait"]                               (WaitFrames / Wait EFFVM_WAIT_ALL)
  Las posiciones del emisor se proyectan aquí como en BtlvEffvm_ProjectToScreen (cámara de combate por
  defecto de btlv_camera.c, puestos de btlv_mcss.c): "positions" da, por puesto de B2W2 (0/1
  individual, 2-5 dobles), el punto en unidades de la proyección ortográfica de las partículas
  (x de -4 a 4, y de -3 a 3; 1 unidad = 32 píxeles de la DS) y el de los pies del Pokémon, para
  colocarlo respecto al puesto de Nova.

Uso: python3 tools/battle/build_bw2_effects.py [ruta de pokebw2]     (necesita ffmpeg)
"""
import json
import math
import os
import re
import shutil
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SRC = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(ROOT), "pokebw2")
BASE = os.path.join(ROOT, "_templates", "project_base")
sys.path.insert(0, os.path.join(ROOT, "tools", "rpg"))

EFFECTS = {"stat_up": 48, "stat_down": 49, "rain": 55, "hail": 56, "sandstorm": 57, "sun": 58}

F = 4096.0
# btlv_camera.c: CAMERA_DEFAULT_POS / TARGET; perspectiva de sin/cos 0x399/0xf97 y aspecto 1.35.
CAM_POS = (6.7, 6.7, 17.3)
CAM_TARGET = (0.0, 2.6, 0.0)
TAN_FOVY = 0x399 / 0xF97
ASPECT = 1.35
# btlv_mcss.c: DEFAULT_POS_SINGLE y DEFAULT_POS_DOUBLE (puestos 0-1 y 2-5).
MON_POS = [(0x800, 0x666, 0x7000), (0x4CD, 0x666, -0xA000),
           (-0x1B00, 0x666, 0x6600), (0x26CD, 0x666, -0xA600), (0x2800, 0x666, 0x7A00), (-0x2333, 0x666, -0xB900)]

CONSTS = {"EFFVM_EMIT_ATTACKER": 9, "EFFVM_EMIT_ATTACKER_MIRRORED": 10, "EFFVM_EMIT_DEFENDER": 11,
          "EFFVM_EMIT_DEFENDER_MIRRORED": 12, "EFFVM_ALL": "all", "EFFVM_ATTACKER": "attacker",
          "EFFVM_PAN_CENTER": "center", "EFFVM_DEFENDER": "defender"}


def _sub(a, b):
    return [a[i] - b[i] for i in range(3)]


def _dot(a, b):
    return sum(a[i] * b[i] for i in range(3))


def _cross(a, b):
    return [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]]


def _norm(a):
    n = math.sqrt(_dot(a, a))
    return [x / n for x in a]


def project(p):
    """BtlvEffvm_ProjectToScreen: punto 3D (unidades) -> unidades de la vista ortográfica."""
    f = _norm(_sub(CAM_TARGET, CAM_POS))
    s = _norm(_cross(f, (0.0, 1.0, 0.0)))
    u = _cross(s, f)
    d = _sub(p, CAM_POS)
    z = _dot(d, f)
    return [round(_dot(d, s) / (z * TAN_FOVY * ASPECT) * 4.0, 4), round(_dot(d, u) / (z * TAN_FOVY) * 3.0, 4)]


def positions(offset):
    out = []
    for pos in MON_POS:
        feet = [pos[0] / F, pos[1] / F, (pos[2] + 0x500) / F]
        at = [feet[0] + offset[0] / F, feet[1] + offset[1] / F, feet[2] + offset[2] / F]
        out.append({"at": project(at), "feet": project(feet)})
    return out


def arg(tok):
    tok = tok.strip()
    if tok in CONSTS:
        return CONSTS[tok]
    if re.match(r"^-?(0x[0-9a-fA-F]+|\d+)$", tok):
        return int(tok, 0)
    return tok


def parse(num):
    path = os.path.join(SRC, "res", "battle", "animations", "effects", "%03d.s" % num)
    cmds, particles, sounds = [], set(), set()
    for line in open(path, encoding="utf-8"):
        line = line.split("//")[0].strip()
        if not line or line.endswith(":") or line.startswith((".", "#", "Script")):
            continue
        op, _, rest = line.partition(" ")
        a = [arg(t) for t in rest.split(",")] if rest.strip() else []
        if op == "PaletteFade":
            cmds.append(["palette_fade"] + a)
        elif op == "McssPalFade":
            cmds.append(["mcss_pal_fade"] + a)
        elif op == "CameraMovePreset":
            cmds.append(["camera"] + a[1:])
        elif op == "PlaySE":
            se = a[0].removeprefix("SEQ_SE_").lower()
            sounds.add(se)
            cmds.append(["se", se, a[2], a[5]])
        elif op == "EmitterAddOrtho":
            particles.add(a[0])
            cmds.append(["emitter"] + a[:3] + a[4:11] + [positions(a[4:7])])
        elif op == "WaitFrames":
            cmds.append(["wait_frames", a[0]])
        elif op == "Wait":
            cmds.append(["wait"])
        elif op == "End":
            break
        # ParticleLoad, SetYield, SetVar e IfVarConst (atacante oculto) no cambian nada aquí.
    return cmds, particles, sounds


def main():
    from nds_sseq import render
    data, all_particles, all_sounds = {}, set(), set()
    for name, num in EFFECTS.items():
        cmds, particles, sounds = parse(num)
        data[name] = {"effect": num, "commands": cmds}
        all_particles |= particles
        all_sounds |= sounds
    for n in sorted(all_particles):
        src = os.path.join(SRC, "res", "particles", "btlv_effvm_particles", str(n))
        dst = os.path.join(BASE, "graphics", "battle", "particles", str(n))
        os.makedirs(dst, exist_ok=True)
        for f in sorted(os.listdir(src)):
            if f.endswith((".json", ".png")):
                shutil.copyfile(os.path.join(src, f), os.path.join(dst, f))
    snd = os.path.join(SRC, "res", "sound")
    for se in sorted(all_sounds):
        render(snd, se, os.path.join(BASE, "audio", "sfx", "battle", "effects", se + ".ogg"), "se", one_shot=True)
    out = os.path.join(BASE, "data", "battle", "bw2_effects.json")
    with open(out, "w", encoding="utf-8") as fh:
        json.dump(data, fh, ensure_ascii=False, indent=1)
        fh.write("\n")
    print("efectos:", ", ".join(EFFECTS), "| partículas:", sorted(all_particles), "| sonidos:", sorted(all_sounds))


if __name__ == "__main__":
    main()
