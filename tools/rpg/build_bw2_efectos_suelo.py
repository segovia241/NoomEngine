#!/usr/bin/env python3
"""Efectos de suelo de B2W2 para los mapas 3D (Suelo3DBW2): la hierba que se sacude al pisarla.

De pokebw2 (`src/ov036/fldeff_grass.c`, `src/ov012/field_actor_tool.c` ActorTerrainEffect_GetGrassKind):
  - las texturas de los 8 tipos de hierba por estación (`res/field/effects/field_effect/NNN/`) a
    graphics/bw2_campo/effects/hierba/NNN/;
  - un EfectoSueloBW2 por clase de casilla de hierba (data/efectos_suelo/<nombre>.tres) con su
    SpriteFrames (una animación por estación; velocidad 30 y la duración de cada cuadro de B2W2:
    3, 3, 3, 4 la sacudida; 2 × 6 la de la hierba muy alta) y su cuadro de reposo;
  - la lista data/efectos_suelo/bw2.tres (EfectosSueloBW2) que usa Mapa3DBW2 por defecto;
  - el tipo de casilla de la hierba alta de la paleta (props/naturaleza/hierba_alta/data.json
    `tipo_casilla`) y del JSON de los mapas 3D (`tipo_casilla_modelos`): la hierba colocada en el
    editor da animación y encuentros.

  python3 tools/rpg/build_bw2_efectos_suelo.py
"""
import json
import shutil
import sys
from pathlib import Path

RAIZ = Path(__file__).resolve().parents[2]
EFECTOS = RAIZ.parent / "pokebw2" / "res" / "field" / "effects" / "field_effect"
PLANTILLA = RAIZ / "_templates" / "project_base"
TEXTURAS = "graphics/bw2_campo/effects/hierba"
DATOS = PLANTILLA / "data" / "efectos_suelo"
ESTACIONES = ["primavera", "verano", "otono", "invierno"]
# Tipo de casilla de la hierba alta (TILE_CLASS_GRASS 0x04 + flags 0x20 efecto de hierba y 0x04 encuentros).
TIPO_HIERBA = 0x240004
HIERBA_ALTA = "res://graphics/bw2_campo/props/naturaleza/hierba_alta/model.glb"

SACUDIDA = [3, 3, 3, 4]            # GRASS_ANIM_SHAKE (cuadros 0-3), reposo 3
LARGA = [(0, 2), (1, 2), (0, 2), (1, 2), (0, 2), (1, 2)]  # GRASS_ANIM_SHAKE_LONG, reposo 5

# nombre, clases, texturas por estación (GRASS_TEXTURES según ActorTerrainEffect_GetGrassKind),
# larga, encuentro
TIPOS = [
    ("hierba", [0x04], [1, 2, 3, 4], False, "grass"),
    ("hierba_b", [0x05], [1, 2, 3, 5], False, "grass"),
    ("hierba_doble", [0x06], [6, 7, 8, 9], False, "dark_grass"),
    ("hierba_doble_b", [0x07], [6, 7, 8, 10], False, "dark_grass"),
    ("hierba_muy_alta", [0x08], [11, 12, 13, 14], True, "grass"),
    ("hierba_muy_alta_doble", [0x09], [15, 16, 17, 18], True, "dark_grass"),
    ("hierba_c", [0x21], [1, 1, 1, 1], False, "grass"),
    ("hierba_doble_c", [0x22], [6, 6, 6, 6], False, "dark_grass"),
]


def copiar_texturas() -> dict[int, list[str]]:
    out = {}
    usados = sorted({n for t in TIPOS for n in t[2]})
    for n in usados:
        origen = EFECTOS / f"{n:03d}"
        destino = PLANTILLA / TEXTURAS / f"{n:03d}"
        destino.mkdir(parents=True, exist_ok=True)
        cuadros = []
        for png in sorted(origen.glob("*.png"), key=lambda p: int(p.stem.split(".")[-1])):
            shutil.copyfile(png, destino / png.name)
            cuadros.append(f"res://{TEXTURAS}/{n:03d}/{png.name}")
        out[n] = cuadros
    return out


def escribir_efecto(nombre, clases, texs, larga, encuentro, cuadros) -> str:
    exts = {}
    lineas_ext = ['[ext_resource type="Script" path="res://scripts/maps3d/efecto_suelo_bw2.gd" id="s"]']

    def ext(ruta: str) -> str:
        if ruta not in exts:
            exts[ruta] = f"t{len(exts) + 1}"
            lineas_ext.append(f'[ext_resource type="Texture2D" path="{ruta}" id="{exts[ruta]}"]')
        return exts[ruta]

    anims = []
    for est, n in zip(ESTACIONES, texs):
        tex = cuadros[n]
        if larga:
            fr = [(tex[i], d) for i, d in LARGA]
        else:
            fr = [(tex[i], d) for i, d in enumerate(SACUDIDA)]
        frames = ", ".join(f'{{"duration": {float(d)}, "texture": ExtResource("{ext(t)}")}}' for t, d in fr)
        anims.append(f'{{"frames": [{frames}], "loop": false, "name": &"{est}", "speed": 30.0}}')
    clases_txt = ", ".join(str(c) for c in clases)
    cuerpo = "\n".join([
        f'[gd_resource type="Resource" script_class="EfectoSueloBW2" load_steps={len(exts) + 3} format=3]',
        "",
        *lineas_ext,
        "",
        '[sub_resource type="SpriteFrames" id="animacion"]',
        f"animations = [{', '.join(anims)}]",
        "",
        "[resource]",
        'script = ExtResource("s")',
        f'nombre = "{nombre}"',
        f"clases = PackedInt32Array({clases_txt})",
        "flags = 32",
        'animacion = SubResource("animacion")',
        f"cuadro_reposo = {5 if larga else 3}",
        # GRASS_ENDS_ON_LEAVE: la hierba muy alta se va en cuanto el actor sale de la casilla.
        *(["acaba_al_salir = true"] if larga else []),
        f'encuentro = "{encuentro}"',
        "",
    ])
    (DATOS / f"{nombre}.tres").write_text(cuerpo)
    return f"res://data/efectos_suelo/{nombre}.tres"


def main() -> int:
    if not EFECTOS.is_dir():
        raise SystemExit(f"no encuentro {EFECTOS}")
    DATOS.mkdir(parents=True, exist_ok=True)
    cuadros = copiar_texturas()
    rutas = [escribir_efecto(*t, cuadros) for t in TIPOS]
    ext = "\n".join(f'[ext_resource type="Resource" path="{r}" id="e{i}"]' for i, r in enumerate(rutas))
    lista = ", ".join(f'ExtResource("e{i}")' for i in range(len(rutas)))
    (DATOS / "bw2.tres").write_text(
        f'[gd_resource type="Resource" script_class="EfectosSueloBW2" load_steps={len(rutas) + 2} format=3]\n\n'
        '[ext_resource type="Script" path="res://scripts/maps3d/efectos_suelo_bw2.gd" id="s"]\n'
        f"{ext}\n\n[resource]\nscript = ExtResource(\"s\")\n"
        f'efectos = Array[Resource]([{lista}])\n')
    # La hierba alta de la paleta pone su tipo de casilla.
    dj = PLANTILLA / "graphics/bw2_campo/props/naturaleza/hierba_alta/data.json"
    if dj.exists():
        d = json.loads(dj.read_text())
        d["tipo_casilla"] = TIPO_HIERBA
        dj.write_text(json.dumps(d, ensure_ascii=False, indent=4) + "\n")
    for mj in (PLANTILLA / "data" / "mapas3d").glob("*.json"):
        d = json.loads(mj.read_text())
        d.setdefault("tipo_casilla_modelos", {})[HIERBA_ALTA] = TIPO_HIERBA
        mj.write_text(json.dumps(d, ensure_ascii=False, separators=(",", ":")))
    print(f"{len(rutas)} efectos de suelo -> {DATOS.relative_to(RAIZ)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
