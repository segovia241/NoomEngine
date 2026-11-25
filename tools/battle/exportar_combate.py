#!/usr/bin/env python3
"""Monta la exportación del sistema de combate (docs/EXPORTAR_COMBATE.md, opción B + fachada).

    python3 tools/battle/exportar_combate.py [--out export/combate] [--raiz res://combate]

Pasos (todo se hace aquí; en el proyecto de destino no se regenera nada):
  1. Transpila Showdown con el perfil recortado (ts2gd.js --perfil exportar): motor y callbacks.
  2. Copia la parte escrita a mano (runtime JS, PRNG, puente de datos, clases de los Resources) y
     los .tres del Dex, cambiando las rutas res:// de Nova por las de la exportación.
  3. Copia la fachada, las pruebas y el ejemplo (tools/battle/exportar/), los combates de
     referencia singles_ y doubles_ de Nova y genera los de mecánicas en gen 9
     (gen_mech_fixtures.js --gen9).
  4. En un proyecto de paso (NovaTemp: ~/.cache/nova_pruebas) importa la carpeta y genera el
     índice del Dex (dex_data/index.res) con las rutas definitivas.
  5. Escribe MANIFIESTO.md con las tablas calculadas (carpetas, rutas, class_name).
Necesita Node, ../pokemon-showdown compilado y godot 4.7 en el PATH.
"""
import argparse
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

NOVA = Path(__file__).resolve().parents[2]
SRC = NOVA / "tools/battle/exportar"
ADDON = NOVA / "addons/nova_battle"
SHOWDOWN = NOVA.parent / "pokemon-showdown"
TEMP = Path(os.environ.get("NOVA_TEMP_DIR") or Path.home() / ".cache/nova_pruebas")
GODOT = [str(NOVA / "tests/godot_limitado.sh")]

# Lo que no se copia de la parte escrita a mano, y por qué (va también al manifiesto).
HAND_SKIP = {
    "sim/hand/ps_battle_runner.gd": "lo sustituye BattleEngine (y generaba equipos aleatorios)",
    "sim/hand/ps_mech_bot.gd": "la IA de Showdown ya teracristaliza; RandomBattleAI usa PSRandomPlayerAI",
    "data/pokemon_set.gd": "recurso del editor de equipos de Nova",
    "data/battle_team.gd": "recurso del editor de equipos de Nova",
    "data/battle_stats.gd": "solo lo usa pokemon_set.gd",
}


def paths_map(root):
    return [
        ("res://addons/nova_battle/", root + "/"),
        ("res://data/dex_mods", root + "/dex_mods"),
        ("res://data/dex", root + "/dex_data"),
        ("res://tools/battle/data/gen9/", root + "/build_order/"),
    ]


def relocate(text, mapping):
    for a, b in mapping:
        text = text.replace(a, b)
    return text


def copy_text(src, dst, mapping):
    dst.parent.mkdir(parents=True, exist_ok=True)
    dst.write_text(relocate(src.read_text(encoding="utf-8"), mapping), encoding="utf-8")
    uid = src.with_name(src.name + ".uid")
    if uid.exists():
        shutil.copyfile(uid, dst.with_name(dst.name + ".uid"))


def run(cmd, **kw):
    print("$", " ".join(str(c) for c in cmd), flush=True)
    subprocess.run([str(c) for c in cmd], check=True, **kw)


def run_godot(args):
    """Godot con tope de RAM; falla si sale con error o si escribe errores de script."""
    print("$ godot", " ".join(str(c) for c in args), flush=True)
    p = subprocess.run(GODOT + [str(c) for c in args], capture_output=True, text=True)
    text = p.stdout + p.stderr
    errors = [l for l in text.splitlines() if "SCRIPT ERROR" in l or "Parse Error" in l or "Compile Error" in l]
    tail = "\n".join(l for l in text.splitlines() if "update_scripts_classes" not in l and "[ " not in l[:8])[-3000:]
    if p.returncode != 0 or errors:
        print(tail)
        sys.exit(f"godot falló (código {p.returncode}, {len(errors)} errores de script)")
    return text


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", default=str(NOVA / "export/combate"))
    ap.add_argument("--raiz", default="res://combate")
    a = ap.parse_args()
    out = Path(a.out).resolve()
    root = a.raiz.rstrip("/")
    mapping = paths_map(root)
    if out.exists():
        if any(out.iterdir()) and not (out / "MANIFIESTO.md").exists():
            sys.exit(f"{out} no parece una exportación (no tiene MANIFIESTO.md): no se borra")
        shutil.rmtree(out)
    out.mkdir(parents=True)
    # Nova no debe importar la copia (tendría los mismos class_name que addons/nova_battle).
    (out.parent / ".gdignore").touch()

    # 1. Motor y callbacks, recortados en el transpilador.
    run(["node", NOVA / "tools/battle/transpiler/ts2gd.js", "--perfil", "exportar", "--out", out, "--raiz", root])
    for gd in list(out.rglob("*.gd")):
        rel = gd.relative_to(out)
        nova_uid = ADDON / (str(rel) + ".uid")
        if nova_uid.exists():
            shutil.copyfile(nova_uid, gd.with_name(gd.name + ".uid"))

    # 2. Parte escrita a mano y datos.
    hand = [p for p in (ADDON / "sim/js").glob("*.gd")] + [p for p in (ADDON / "sim/hand").glob("*.gd")]
    hand += [ADDON / "sim/battle_prng.gd", ADDON / "sim/battle_utils.gd"]
    hand += list((ADDON / "data").glob("*.gd")) + list((ADDON / "effects").glob("*.gd"))
    for src in hand:
        rel = str(src.relative_to(ADDON))
        if rel in HAND_SKIP:
            continue
        copy_text(src, out / rel, mapping)
    tres = 0
    for src in (NOVA / "data/dex").glob("*/*.tres"):
        copy_text(src, out / "dex_data" / src.parent.name / src.name, mapping)
        tres += 1

    # 3. Fachada, pruebas, ejemplo y combates de referencia.
    for sub in ["engine", "tests", "example"]:
        for src in (SRC / sub).glob("*.gd"):
            copy_text(src, out / sub / src.name, mapping)
    fixtures = out / "tests/fixtures"
    fixtures.mkdir(parents=True, exist_ok=True)
    for src in sorted((NOVA / "tests/fixtures/battles").glob("*.json")):
        if src.name.startswith(("singles_", "doubles_")):
            shutil.copyfile(src, fixtures / src.name)
    run(["node", NOVA / "tools/battle/gen_mech_fixtures.js", "--gen9", "1", "--out", fixtures])
    for doc in ["RENDIMIENTO.md"]:
        if (SRC / doc).exists():
            shutil.copyfile(SRC / doc, out / doc)

    # 4. Índice del Dex en un proyecto de paso, con las rutas definitivas.
    stage = TEMP / "combate_exportacion_paso"
    if stage.exists():
        shutil.rmtree(stage)
    stage.mkdir(parents=True)
    folder = root[len("res://"):]
    (stage / "project.godot").write_text('config_version=5\n\n[application]\n\nconfig/name="Paso"\nconfig/features=PackedStringArray("4.7")\n')
    shutil.copytree(out, stage / folder)
    shutil.copytree(NOVA / "tools/battle/data/gen9", stage / folder / "build_order")
    shutil.copyfile(SRC / "build/build_index.gd", stage / "build_index.gd")
    run_godot(["--headless", "--editor", "--path", stage, "--quit"])
    print([l for l in run_godot(["--headless", "--path", stage, "--script", f"{root}/tests/check_scripts.gd"]).splitlines() if l.startswith("scripts:")][0])
    print(run_godot(["--headless", "--path", stage, "--script", "res://build_index.gd"]).strip().splitlines()[-1])
    shutil.copyfile(stage / folder / "dex_data/index.res", out / "dex_data/index.res")
    created = 0
    for uid in (stage / folder).rglob("*.uid"):
        dst = out / uid.relative_to(stage / folder)
        if not dst.exists() and dst.with_suffix("").exists():
            shutil.copyfile(uid, dst)
            created += 1
    print(f"uid creados en el paso: {created}")

    # 5. Manifiesto.
    run([sys.executable, SRC / "build/manifiesto.py", out, root])
    print(f"Exportación lista en {out} ({tres} .tres)")


if __name__ == "__main__":
    main()
