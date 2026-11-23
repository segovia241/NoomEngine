#!/usr/bin/env python3
"""Extractor de recursos de Black 2 / White 2 (pokebw2) a archivos fáciles de usar en Godot.

Lo deja todo en NoomEngine/extraido/bw2/ (no se versiona: .gitignore; y con .gdignore, para que el
editor de NoomEngine no lo importe). De ahí se copia a un juego lo que haga falta; la plantilla
toma lo suyo con sus propios scripts (tools/battle/build_trainer_sprites.py).

Categorías:

  entrenadores   Sprites de combate de los entrenadores, de frente (los rivales) y de espalda (el
                 jugador y sus compañeros), con todas sus animaciones horneadas a fotogramas
                 (tools/extract/bw2_trainers.py):
                   extraido/bw2/entrenadores/front/<sprite>/frames.png + anim.json + portrait.png
                   extraido/bw2/entrenadores/back/<sprite>/...
                   extraido/bw2/entrenadores/classes.json   clase -> sprite, espalda, música «te vio»
                 Y su música (tools/rpg/nds_sseq.py, una vuelta del bucle):
                   extraido/bw2/musica/entrenadores/<secuencia>.ogg
                     eye_*  (te ha visto un entrenador; SEQ_BGM_EYE_*, tr_tool.c)
                     vs_*   (combates contra entrenadores, líderes, Alto Mando, campeones, rivales…)
                     win*   (victorias)
                   extraido/bw2/musica/entrenadores/musica.json   {secuencia: {"loop_offset": s}}

  overworld      Los sprites del mapa (personajes, el jugador en todas sus formas, objetos y Pokémon
                 que pasean) en hojas PNG en el orden de fotogramas de Nova (tools/extract/bw2_overworld.py):
                   extraido/bw2/overworld/<carpeta de pokebw2>/andar.png, correr.png, andar_correr.png,
                     quieto.png, direcciones.png, ow.png (Pokémon) y original.png
                   extraido/bw2/overworld/overworld.json        el índice (hojas, celdas, jugador)
                   extraido/bw2/overworld/animaciones_bw2.json  los juegos de animaciones de B2W2

  pokemon        Los sprites de combate de las especies (y sus formas), con su animación de B2W2
                 horneada a hojas de fotogramas iguales, y sus iconos (tools/extract/bw2_pokemon.py),
                 con la forma de res://graphics/pokemon/ de un proyecto:
                   extraido/bw2/pokemon/animated/<id>/front.png, front_shiny.png, front_female*.png,
                     back*.png y front.json / back.json (geometría y línea de tiempo)
                   extraido/bw2/pokemon/icons/<id>.png
                 Con --destino RUTA_DEL_PROYECTO se escriben directamente en su graphics/pokemon/.

  objetos        Los iconos de los objetos (32 × 32, con su paleta; tools/extract/bw2_items.py):
                   extraido/bw2/objetos/<id>.png   (id de Nova / Showdown: pokeball, lightball...)
                 Con --destino RUTA_DEL_PROYECTO, en su graphics/items/ (GameItem.get_icon).

Uso:
  python3 tools/extract/extract_bw2.py entrenadores [--solo-graficos | --solo-musica] [-j N]
  python3 tools/extract/extract_bw2.py entrenadores --sprites front/hiker,back/pkmn_trainer_nate
  python3 tools/extract/extract_bw2.py entrenadores --solo-musica --pistas eye_01,vs_rival
  python3 tools/extract/extract_bw2.py overworld [--sprites hero,youngster,pokemon/axew]
  python3 tools/extract/extract_bw2.py pokemon [--sprites pikachu,rotomwash,unownb] [--destino PROYECTO]
  python3 tools/extract/extract_bw2.py objetos [--sprites potion,charcoal] [--destino PROYECTO]
  (pokebw2 se busca al lado de NoomEngine; otra ruta con --pokebw2 RUTA. La música necesita ffmpeg.)
"""
import argparse
import json
import os
import sys
from concurrent.futures import ProcessPoolExecutor

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(ROOT, "tools", "rpg"))

OUT = os.path.join(ROOT, "extraido", "bw2")

# Música de combate de Pokémon (salvajes y legendarios), que no es de entrenadores.
NOT_TRAINER_MUSIC = {"vs_norapoke", "vs_movepoke", "vs_setpoke", "vs_tsuyopoke", "vs_regi", "vs_rai",
                     "vs_kyuramu", "vs_kyuromu", "vs_dplegend", "vs_uma", "vs_mu"}


def default_pokebw2():
    """pokebw2 al lado de NoomEngine; desde una copia de trabajo (.claude/worktrees/...), el de más arriba."""
    d = ROOT
    while True:
        cand = os.path.join(os.path.dirname(d), "pokebw2")
        if os.path.isdir(cand) or os.path.dirname(d) == d:
            return cand
        d = os.path.dirname(d)


def trainer_music(pokebw2):
    names = sorted(os.listdir(os.path.join(pokebw2, "res", "sound", "sequences", "bgm")))
    return [n for n in names
            if n.startswith("eye_") or n.startswith("win") or (n.startswith("vs_") and n not in NOT_TRAINER_MUSIC)]


def _render_one(args):
    snd, name, out = args
    from nds_sseq import render
    try:
        try:
            loop = render(snd, name, out)
        except SystemExit:
            # Sin bucle (alguna corta): entera.
            loop = render(snd, name, out, one_shot=True)
    except Exception as e:   # una pista que el sintetizador no sabe tocar no para las demás
        return name, e
    return name, loop


def extract_trainers(pokebw2, graphics=True, music=True, sprites=None, jobs=4, tracks=None):
    os.makedirs(OUT, exist_ok=True)
    open(os.path.join(ROOT, "extraido", ".gdignore"), "w").close()
    if graphics:
        import bw2_trainers
        print("Sprites de entrenadores:")
        done = bw2_trainers.extract(pokebw2, os.path.join(OUT, "entrenadores"), sprites)
        print(f"  {len(done)} sprites")
    if music:
        snd = os.path.join(pokebw2, "res", "sound")
        out_dir = os.path.join(OUT, "musica", "entrenadores")
        os.makedirs(out_dir, exist_ok=True)
        names = [n for n in trainer_music(pokebw2) if not tracks or n in tracks]
        print(f"Música de entrenadores ({len(names)} pistas):")
        index_path = os.path.join(out_dir, "musica.json")
        index = json.load(open(index_path)) if os.path.exists(index_path) else {}
        work = [(snd, n, os.path.join(out_dir, n + ".ogg")) for n in names]
        with ProcessPoolExecutor(max_workers=jobs) as pool:
            for name, loop in pool.map(_render_one, work):
                if isinstance(loop, Exception):
                    print(f"  {name}: FALLO ({type(loop).__name__}: {loop})")
                    continue
                index[name] = {"sequence": "SEQ_BGM_" + name.upper(),
                               "loop_offset": round(loop, 4) if loop is not None else None}
                print(f"  {name}.ogg" + (f": bucle en {loop:.2f} s" if loop is not None else ": sin bucle"))
        with open(index_path, "w", encoding="utf-8") as f:
            json.dump(index, f, indent=1, sort_keys=True)


def extract_overworld(pokebw2, sprites=None):
    import bw2_overworld
    os.makedirs(OUT, exist_ok=True)
    open(os.path.join(ROOT, "extraido", ".gdignore"), "w").close()
    print("Sprites del mapa (overworld):")
    done = bw2_overworld.extract(pokebw2, os.path.join(OUT, "overworld"), sprites)
    print(f"  {len(done)} sprites")


def extract_pokemon(pokebw2, ids=None, jobs=4, dest=None):
    import bw2_pokemon
    if dest:
        out = os.path.join(dest, "graphics", "pokemon")
    else:
        out = os.path.join(OUT, "pokemon")
        os.makedirs(OUT, exist_ok=True)
        open(os.path.join(ROOT, "extraido", ".gdignore"), "w").close()
    print(f"Sprites de las especies -> {out}:")
    done = bw2_pokemon.extract(pokebw2, out, ids, jobs)
    print(f"  {len(done)} especies y formas")
    return done


def extract_items(pokebw2, ids=None, dest=None):
    import bw2_items
    out = os.path.join(dest, "graphics", "items") if dest else os.path.join(OUT, "objetos")
    if not dest:
        open(os.path.join(ROOT, "extraido", ".gdignore"), "w").close() if os.path.isdir(os.path.join(ROOT, "extraido")) else None
    print(f"Iconos de los objetos -> {out}:")
    done = bw2_items.extract(pokebw2, out, ids)
    print(f"  {len(done)} iconos")
    return done


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("categoria", choices=["entrenadores", "overworld", "pokemon", "objetos"])
    ap.add_argument("--pokebw2", default=default_pokebw2())
    ap.add_argument("--solo-graficos", action="store_true")
    ap.add_argument("--solo-musica", action="store_true")
    ap.add_argument("--sprites", help="solo estos sprites: front/hiker,back/pkmn_trainer_nate (overworld: hero,pokemon/axew; pokemon: pikachu,rotomwash)")
    ap.add_argument("--destino", help="pokemon / objetos: proyecto de Nova donde escribirlos (su graphics/pokemon/ o graphics/items/)")
    ap.add_argument("--pistas", help="solo estas pistas de música: eye_01,vs_rival")
    ap.add_argument("-j", type=int, default=max(1, (os.cpu_count() or 2) - 1))
    a = ap.parse_args()
    if a.categoria == "entrenadores":
        extract_trainers(a.pokebw2, graphics=not a.solo_musica, music=not a.solo_graficos,
                         sprites=set(a.sprites.split(",")) if a.sprites else None, jobs=a.j,
                         tracks=set(a.pistas.split(",")) if a.pistas else None)
    elif a.categoria == "overworld":
        extract_overworld(a.pokebw2, set(a.sprites.split(",")) if a.sprites else None)
    elif a.categoria == "pokemon":
        extract_pokemon(a.pokebw2, set(a.sprites.split(",")) if a.sprites else None, a.j, a.destino)
    elif a.categoria == "objetos":
        extract_items(a.pokebw2, set(a.sprites.split(",")) if a.sprites else None, a.destino)


if __name__ == "__main__":
    main()
