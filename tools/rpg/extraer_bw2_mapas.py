#!/usr/bin/env python3
"""Extrae TODOS los recursos de mapas de B2W2 (pokebw2 res/field) a la biblioteca de Nova,
extraido/bw2/mapas3d/ (sin versionar), ordenados por carpetas como dice tools/rpg/bw2_biblioteca.py:
props de exterior e interior por tipo, comunes o lugar, y trozos de mapa por juego de texturas.

El editor de mapas 3D de Nova enseña la biblioteca en su paleta (la carpeta entre paréntesis) y, al
usar un modelo, lo copia al proyecto (graphics/bw2_campo/, misma ruta). Unos 400 MB.

  python3 tools/rpg/extraer_bw2_mapas.py              # todo
  python3 tools/rpg/extraer_bw2_mapas.py --solo props # o: trozos
"""
import argparse
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import bw2_biblioteca as bib  # noqa: E402

DESTINO = bib.RAIZ_NOVA / "extraido" / "bw2" / "mapas3d"


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--solo", choices=["props", "trozos"], default="")
    ap.add_argument("--destino", default=str(DESTINO))
    args = ap.parse_args()
    destino = Path(args.destino)
    if not bib.CAMPO.is_dir():
        raise SystemExit(f"no encuentro {bib.CAMPO}")
    indice = bib.Indice()
    hechos: dict[str, str] = {}
    repeticion: dict[str, dict] = {}
    if args.solo in ("", "props"):
        for (tipo, lote, nombre), rel in sorted(indice.props.items()):
            if rel in hechos:
                continue
            origen = bib.CAMPO / "props" / tipo / "models" / lote / nombre / "model.glb"
            bib.copiar_modelo(origen, rel, destino)
            hechos[rel] = f"{tipo}/{lote}/{nombre}"
            repeticion[rel] = bib.repeticion(bib.leer_glb(origen)[0])
        print(f"props: {len(hechos)} modelos")
    if args.solo in ("", "trozos"):
        n = 0
        for carpeta, rel in sorted(indice.trozos.items()):
            origen = bib.CAMPO / "maps" / "models" / carpeta / "model.glb"
            bib.copiar_modelo(origen, rel, destino)
            hechos[rel] = f"maps/{carpeta}"
            repeticion[rel] = bib.repeticion(bib.leer_glb(origen)[0])
            n += 1
        print(f"trozos: {n} modelos")
    destino.mkdir(parents=True, exist_ok=True)
    # Índice de la biblioteca: de dónde sale cada modelo y su modo de repetición (el editor lo
    # apunta en el JSON del mapa al copiarlo a un proyecto).
    previo = {}
    f = destino / "indice.json"
    if f.exists():
        previo = json.loads(f.read_text())
    previo.setdefault("origen", {}).update(hechos)
    previo.setdefault("repeticion", {}).update(repeticion)
    f.write_text(json.dumps(previo, ensure_ascii=False, separators=(",", ":")))
    print(f"-> {destino}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
