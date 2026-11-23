#!/usr/bin/env python3
"""Gráficos de la ficha del Pokémon (Summary) desde pokebw2, para la pantalla SummaryScreen de Nova.

De la ficha de B2W2 (overlay 207, src/ov207/p_sta_*.c; res/graphics/p_status) y de los iconos comunes
de las aplicaciones (src/system/app_menu_common.c; res/graphics/app_menu_common), a
`graphics/ui/resumen/`:

  fondo.png                 el fondo de cuadrícula de la ficha (p_status 072.nscr con 010.png, 000.pal),
                            256×256, se repite
  cabecera.png              la barra de arriba de la ficha (073.nscr con 012.png y 001.pal, filas 0-2)
  tipos/<tipo>.png          etiquetas de tipo (app_menu_common 034-050 + tipo, celdas 061/064, paleta
                            033 con el banco de sTypeIconPalettes); `fairy` no está en B2W2 (Gen 6): la
                            dibuja Nova (SummaryTypeBadge) con la fuente
  concursos/<cat>.png       las cinco categorías de concurso (051-055: carisma, belleza, dulzura,
                            ingenio, dureza)
  categorias/<cat>.png      físico, especial, estado (056-058, sIconPalettes)
  balls/<ball>.png          la Ball de cada Pokémon (chars 112 + ball, paleta 087 + ball - 1, celdas
                            139/142), por el id de Nova (pokeball, greatball...)
  marcas/<marca>_<on|off>.png  las seis marcas (144.png, 149.ncer, 152.nanr, 143.pal)
  variocolor.png            la estrella roja de los variocolor (la secuencia 12 de las marcas)
  pokerus_curado.png        la carita del Pokérus ya pasado (la secuencia 13 de las marcas;
                            PSTA_SUB_ICON_POKERUS de p_sta_sub.c, al lado de la estrella)
  estados/<estado>.png      problemas de estado (012.png, 015.ncer, 018.nanr, 011.pal; la secuencia
                            de cada uno es APP_STATUS_ICON_*, app_menu_common.h)
  pokerus.png               la etiqueta «PKRS» del Pokérus activo (154.png, 159.ncer, 162.nanr,
                            153.pal; el pokerusIcon de p_sta_sub.c)
  cintas/<n>.png            los iconos de las cintas (p_status 018-063 con 008.pal y la paleta de cada
                            cinta, ribbon.c), con `cintas.json` (nombre e icono de cada una)

Y los textos de B2W2 que la ficha enseña (en inglés: pokebw2 es la versión americana) en
`data/resumen/textos_bw2.json`: descripciones de movimientos y habilidades por id de Showdown.

  python3 tools/rpg/build_bw2_resumen.py
"""
import json
import re
import sys
from pathlib import Path

RAIZ = Path(__file__).resolve().parents[2]
BW2 = RAIZ.parent / "pokebw2"
sys.path.insert(0, str(RAIZ / "tools" / "rpg"))
sys.path.insert(0, str(RAIZ / "tools" / "battle"))
sys.path.insert(0, str(BW2))
from build_bw2_equipo import pantalla, recorte, celda  # noqa: E402
from build_b2w2_hud import write_png_rgba, read_jasc  # noqa: E402
from tools.data.nitro_cells import read_nitro  # noqa: E402

PS = BW2 / "res" / "graphics" / "p_status"
COMUN = BW2 / "res" / "graphics" / "app_menu_common"
DESTINO = RAIZ / "_templates" / "project_base" / "graphics" / "ui" / "resumen"

# Orden de los tipos de B2W2 (PokeType) -> nombre de Showdown en minúsculas.
TIPOS = ["normal", "fighting", "flying", "poison", "ground", "rock", "bug", "ghost", "steel", "fire",
         "water", "grass", "electric", "psychic", "ice", "dragon", "dark"]
CONCURSOS = ["cool", "beauty", "cute", "smart", "tough"]
CATEGORIAS = ["physical", "special", "status"]
# sTypeIconPalettes y sIconPalettes (app_menu_common.c).
PALETAS_TIPO = [0, 0, 1, 1, 0, 0, 2, 1, 0, 0, 1, 2, 0, 1, 1, 2, 0, 0, 1, 1, 2, 0]
PALETAS_CATEGORIA = [0, 0, 1]
# Balls de B2W2 por su número (1 = Master...) -> id de objeto de Nova.
BALLS = ["masterball", "ultraball", "greatball", "pokeball", "safariball", "netball", "diveball",
         "nestball", "repeatball", "timerball", "luxuryball", "premierball", "duskball", "healball",
         "quickball", "cherishball", "fastball", "levelball", "lureball", "heavyball", "loveball",
         "friendball", "moonball", "sportball", "dreamball"]
MARCAS = ["circulo", "triangulo", "cuadrado", "corazon", "estrella", "rombo"]
# Las secuencias de 018.nanr, en su orden.
ESTADOS = ["pkrs", "par", "frz", "slp", "psn", "brn", "fnt", "tox"]


def guardar(rel, img):
    ruta = DESTINO / rel
    ruta.parent.mkdir(parents=True, exist_ok=True)
    write_png_rgba(str(ruta), len(img[0]), len(img), img)


def celda_sec(ncer, nanr, png, paleta, secuencia, banco=0, unidad=4):
    """La celda del primer cuadro de una secuencia, con la paleta (lista de colores) y el banco."""
    celdas = read_nitro(Path(ncer).read_bytes())["cells"]
    anims = read_nitro(Path(nanr).read_bytes())["sequences"]
    indice = anims[secuencia]["frames"][0]["content"]["index"]
    img, _, _ = celda(celdas[indice], png, paleta, banco_base=banco, unidad=unidad)
    return img


def secuencias(nanr) -> int:
    return len(read_nitro(Path(nanr).read_bytes())["sequences"])


def tipos():
    pal = read_jasc(str(COMUN / "033.pal"))
    for i, t in enumerate(TIPOS + CONCURSOS):
        img = celda_sec(COMUN / "061.ncer", COMUN / "064.nanr", COMUN / f"{34 + i:03d}.png", pal, 0, PALETAS_TIPO[i])
        guardar(("tipos/" if i < len(TIPOS) else "concursos/") + t + ".png", img)
    for i, c in enumerate(CATEGORIAS):
        img = celda_sec(COMUN / "061.ncer", COMUN / "064.nanr", COMUN / f"{56 + i:03d}.png", pal, 0, PALETAS_CATEGORIA[i])
        guardar("categorias/" + c + ".png", img)


def balls():
    for i, b in enumerate(BALLS):
        n = i + 1
        pal = read_jasc(str(COMUN / f"{0x56 + n:03d}.pal"))
        img = celda_sec(COMUN / "139.ncer", COMUN / "142.nanr", COMUN / f"{0x6f + n:03d}.png", pal, 0)
        guardar("balls/" + b + ".png", img)


def marcas():
    pal = read_jasc(str(COMUN / "143.pal"))
    n = secuencias(COMUN / "152.nanr")
    for i, m in enumerate(MARCAS):
        # Las secuencias van de dos en dos (apagada, encendida) por marca.
        for estado, sec in (("off", i * 2), ("on", i * 2 + 1)):
            if sec < n:
                guardar(f"marcas/{m}_{estado}.png", celda_sec(COMUN / "149.ncer", COMUN / "152.nanr", COMUN / "144.png", pal, sec, unidad=1))
    # La estrella roja del variocolor (la secuencia 12, tras las seis marcas): así marca B2W2 a los
    # Pokémon variocolor en la ficha.
    guardar("variocolor.png", celda_sec(COMUN / "149.ncer", COMUN / "152.nanr", COMUN / "144.png", pal, 12, unidad=1))
    # La carita del Pokérus que ya pasó (la secuencia 13: sIconSequences[PSTA_SUB_ICON_POKERUS] de p_sta_sub.c,
    # visible si doesPokeHavePokerus: cepa sin días).
    guardar("pokerus_curado.png", celda_sec(COMUN / "149.ncer", COMUN / "152.nanr", COMUN / "144.png", pal, 13, unidad=1))
    print(f"  marcas: {n} secuencias")


def estados():
    pal = read_jasc(str(COMUN / "011.pal"))
    n = secuencias(COMUN / "018.nanr")
    for i in range(n):
        nombre = ESTADOS[i] if i < len(ESTADOS) else f"estado_{i}"
        guardar(f"estados/{nombre}.png", celda_sec(COMUN / "015.ncer", COMUN / "018.nanr", COMUN / "012.png", pal, i))
    pal = read_jasc(str(COMUN / "153.pal"))
    guardar("pokerus.png", celda_sec(COMUN / "159.ncer", COMUN / "162.nanr", COMUN / "154.png", pal, 0))
    print(f"  estados: {n} secuencias")


def cintas():
    fuente = (BW2 / "src" / "ov207" / "ribbon.c").read_text()
    entradas = re.findall(r"//\s*(.+?)\n\s*\{\s*[^,]+,\s*(\d+),\s*(\d+),\s*(\d+),\s*(\d+),\s*(\w+)\s*\}", fuente)
    pal = read_jasc(str(PS / "008.pal"))
    lista = []
    for n, (nombre, icono, paleta, _, _, categoria) in enumerate(entradas):
        png = PS / f"{int(icono):03d}.png"
        if not png.exists():
            continue
        img = celda_sec(PS / "084.ncer", PS / "135.nanr", png, pal, 0, int(paleta))
        guardar(f"cintas/{n:02d}.png", img)
        lista.append({"n": n, "nombre": nombre.strip(), "icono": f"cintas/{n:02d}.png",
                      "categoria": categoria.removeprefix("RIBBON_CATEGORY_").lower()})
    (DESTINO / "cintas.json").write_text(json.dumps(lista, ensure_ascii=False, indent=1), encoding="utf-8")
    print(f"  cintas: {len(lista)}")


def fondos():
    img = pantalla(PS / "072.nscr", PS / "010.png", read_jasc(str(PS / "000.pal")), opaco0=True)
    guardar("fondo.png", img)
    img = pantalla(PS / "073.nscr", PS / "012.png", read_jasc(str(PS / "001.pal")))
    guardar("cabecera.png", recorte(img, 0, 0, 256, 24))


def textos():
    """Descripciones de movimientos y habilidades de B2W2 (res/moves/*/data.json, res/abilities/*.json; en
    inglés, la versión de pokebw2) por el id de Showdown, para la ficha: data/resumen/textos_bw2.json."""
    def ident(nombre):
        return re.sub(r"[^a-z0-9]", "", nombre.lower())

    def limpio(t):
        return " ".join(t.replace("\n", " ").split())

    movs = {}
    for d in sorted((BW2 / "res" / "moves").glob("*/data.json")):
        m = json.loads(d.read_text())
        if m.get("name") and m.get("description"):
            movs[ident(m["name"])] = limpio(m["description"])
    habs = {}
    for f in sorted((BW2 / "res" / "abilities").glob("*.json")):
        if f.name.endswith("schema.json"):
            continue
        h = json.loads(f.read_text())
        if h.get("name") and h.get("description"):
            habs[ident(h["name"])] = limpio(h["description"])
    destino = RAIZ / "_templates" / "project_base" / "data" / "resumen" / "textos_bw2.json"
    destino.parent.mkdir(parents=True, exist_ok=True)
    destino.write_text(json.dumps({"fuente": "pokebw2 res/moves, res/abilities (tools/rpg/build_bw2_resumen.py)",
                                   "movimientos": movs, "habilidades": habs}, ensure_ascii=False, indent=0), encoding="utf-8")
    print(f"  textos: {len(movs)} movimientos, {len(habs)} habilidades")


def main() -> int:
    if not PS.is_dir():
        raise SystemExit(f"no encuentro {PS}")
    DESTINO.mkdir(parents=True, exist_ok=True)
    fondos()
    tipos()
    balls()
    marcas()
    estados()
    cintas()
    textos()
    print(f"-> {DESTINO.relative_to(RAIZ)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
