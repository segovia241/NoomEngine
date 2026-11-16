#!/usr/bin/env python3
"""Cámara de cada movimiento según Pokémon Black 2 / White 2 (descompilación pokebw2).

Lee los guiones de animación de los movimientos (res/battle/animations/moves/*.s) y saca, por
movimiento, lo que hace la cámara (btlv_effvm.c, BtlvEffvm_CmdCameraMovePreset y
btlv_camera.c):

  focus   a quién va la cámara al empezar: "defender" (preset 11/12), "attacker" (9/10),
          "wide" (14/20/21: todo el campo en dobles; en individual se queda), "none"
  frames  fotogramas de la transición (a 60 fps) y brake: a los `brake` pasos el paso se
          reduce a la mitad (BtlvCamera_Update), así que acaba más despacio
  shots   todos los encuadres en orden: [[focus, frames, brake], ...] (sin la vuelta final)
  shakes  temblores [horizontal, amplitud (unidades 3D), fotogramas por paso, espera, vueltas]
          (BtlvCamera_Shake: cada vuelta son 4 pasos)

Escribe _templates/project_base/data/battle/move_camera.json (id de Showdown -> datos).
Uso: python3 tools/battle/build_b2w2_camera.py [ruta de pokebw2]
"""
import json
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SRC = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(ROOT), "pokebw2")
OUT = os.path.join(ROOT, "_templates", "project_base", "data", "battle", "move_camera.json")

FOCUS = {9: "attacker", 10: "attacker", 11: "defender", 12: "defender", 14: "wide", 20: "wide",
         21: "attacker", 15: "attacker", 16: "defender"}
# Ids de B2W2 que en Showdown se escriben distinto.
RENAME = {"vice_grip": "visegrip", "hi_jump_kick": "highjumpkick", "feint_attack": "feintattack",
          "smelling_salts": "smellingsalts", "selfdestruct": "selfdestruct", "softboiled": "softboiled",
          "thunder_punch": "thunderpunch", "solar_beam": "solarbeam", "sand_attack": "sandattack"}


def num(tok):
    tok = tok.strip()
    return int(tok, 0)


def parse(path):
    text = open(path, encoding="utf-8").read()
    info = {"focus": "none", "frames": 16, "brake": 8, "shots": [], "shakes": []}
    first = True
    for line in text.splitlines():
        line = line.strip()
        m = re.match(r"CameraMovePreset\s+(.*)", line)
        if m:
            args = [num(a) for a in m.group(1).split(",")]
            move_type, pos_type, frames, _wait, brake = args[:5]
            if pos_type != 8 and pos_type in FOCUS:
                shot = [FOCUS[pos_type], frames, brake]
                if not info["shots"] or info["shots"][-1][0] != shot[0]:
                    info["shots"].append(shot)
            if first and pos_type != 8:
                info["focus"] = FOCUS.get(pos_type, "none")
                info["frames"] = frames
                info["brake"] = brake
                first = False
            continue
        m = re.match(r"CameraShake\s+(.*)", line)
        if m:
            d, amp, _u, frames, wait, count = [num(a) for a in m.group(1).split(",")]
            info["shakes"].append([d, round(amp / 4096.0, 3), frames, wait, count])
    return info


def main():
    moves_dir = os.path.join(SRC, "res", "battle", "animations", "moves")
    out = {}
    for f in sorted(os.listdir(moves_dir)):
        if not f.endswith(".s") or f[0].isdigit():
            continue
        name = f[:-2]
        mid = RENAME.get(name, name.replace("_", ""))
        out[mid] = parse(os.path.join(moves_dir, f))
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with open(OUT, "w", encoding="utf-8") as fh:
        json.dump(out, fh, separators=(",", ":"), sort_keys=True)
    counts = {}
    for v in out.values():
        counts[v["focus"]] = counts.get(v["focus"], 0) + 1
    print(f"{len(out)} movimientos: {counts}, {sum(1 for v in out.values() if v['shakes'])} con temblor")


if __name__ == "__main__":
    main()
