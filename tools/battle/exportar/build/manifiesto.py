#!/usr/bin/env python3
"""Escribe MANIFIESTO.md de la exportación del combate (lo lanza tools/battle/exportar_combate.py).

    python3 manifiesto.py <carpeta exportada> <raíz res://>
"""
import re
import subprocess
import sys
from collections import defaultdict
from pathlib import Path

out = Path(sys.argv[1])
root = sys.argv[2]
nova = Path(__file__).resolve().parents[4]
showdown = nova.parent / "pokemon-showdown"

FOLDERS = [
    ("engine", "Fachada escrita a mano (inglés, sin comentarios): BattleEngine, BattleRequest, BattleEvent, BattleAI, RandomBattleAI. Es lo único que el juego tiene que usar."),
    ("sim/js", "Capa 0. Runtime de semántica JavaScript (JS, JSMap, JSSet, JSRegExp, JSFunction, PSObject). Escrito a mano; el código generado depende de él."),
    ("sim/hand", "Capa 1, escrita a mano: PRNG de Showdown (PSPRNG), utilidades, flujo de entrada/salida (PSBattleStream), puente con los datos (PSDexBridge, PSDexIndex, PSLazyTable, PSDeferredHandler), BattlePlayer."),
    ("sim/ps", "Capa 1, GENERADA por ts2gd.js --perfil exportar: Battle, Pokemon, Side, Field, BattleActions, BattleQueue, Dex, formatos, reglas, Teams (importar/empaquetar) y la IA aleatoria de Showdown."),
    ("sim", "(solo los dos archivos de su raíz) BattlePRNG y BattleUtils: el generador de números aleatorios bit a bit igual que Showdown y trunc/modify/chain."),
    ("data", "Capa 2: clases de los Resources del Dex (BattleMove, BattleSpecies, BattleAbility...), BattleDex (acceso) y BattleDexSchema (resource <-> datos crudos de Showdown)."),
    ("effects", "Capa 2: BattleEffect y BattleEvents (los 433 eventos válidos)."),
    ("dex", "Capa 2, GENERADA: un script por movimiento, habilidad, objeto o condición con sus callbacks de Showdown (extends BattleMove, BattleAbility...)."),
    ("dex_data", "Capa 2: el Dex como .tres (tipos, naturalezas, habilidades, objetos, condiciones, movimientos, especies con learnsets) y dex_data/index.res, el índice que carga los combates rápido sin compilar cada .tres."),
    ("tests", "check_scripts.gd (compila todo), run_tests.gd (pruebas diferenciales), benchmark.gd y benchmark_cold.gd (rendimiento) y fixtures/ (combates de referencia de Showdown)."),
    ("example", "example.gd: un combate de bots individual y otro doble usando solo la fachada."),
]


def size_count(path, top_only=False):
    files = [p for p in (path.iterdir() if top_only else path.rglob("*")) if p.is_file()]
    return sum(p.stat().st_size for p in files), len(files)


def human(n):
    return f"{n / 1048576:.1f} MB" if n >= 1048576 else f"{n / 1024:.0f} KB"


lines_folders = ["| Carpeta | Tamaño | Archivos | Qué es |", "|---|---:|---:|---|"]
for folder, what in FOLDERS:
    p = out / folder
    if not p.exists():
        continue
    size, count = size_count(p, top_only=(folder == "sim"))
    label = f"`{folder}/` (raíz)" if folder == "sim" else f"`{folder}/`"
    lines_folders.append(f"| {label} | {human(size)} | {count} | {what} |")
total_size, total_count = size_count(out)
lines_folders.append(f"| **Total** | **{human(total_size)}** | **{total_count}** | Incluye los `.uid` y estos documentos. |")

# Rutas res:// en el código (.gd) y en los datos (.tres agrupados por carpeta).
paths_gd = defaultdict(set)
paths_tres = defaultdict(lambda: defaultdict(int))
comment_files = set()
rx = re.compile(r'res://[^"\'\s)\]]*')
for f in sorted(out.rglob("*")):
    if f.suffix not in (".gd", ".tres") or not f.is_file():
        continue
    text = f.read_text(encoding="utf-8", errors="replace")
    rel = str(f.relative_to(out))
    if f.suffix == ".gd":
        for line in text.splitlines():
            for m in rx.findall(line):
                if line.strip().startswith("#"):
                    comment_files.add(rel)
                else:
                    paths_gd[m.rstrip(".")].add(rel)
    else:
        for m in rx.findall(text):
            base = re.sub(r"/[^/]+\.(gd|tres)$", lambda x: "/*." + x.group(1), m)
            paths_tres[base][str(f.parent.relative_to(out))] += 1
lines_paths = ["| Ruta | Archivos |", "|---|---|"]
for p in sorted(paths_gd):
    files = sorted(paths_gd[p])
    shown = ", ".join(f"`{x}`" for x in files[:6]) + (f" y {len(files) - 6} más" if len(files) > 6 else "")
    lines_paths.append(f"| `{p}` | {shown} |")
lines_tres = ["| Ruta (en `ext_resource`) | Dónde |", "|---|---|"]
for p in sorted(paths_tres):
    where = ", ".join(f"`{d}/` ({n})" for d, n in sorted(paths_tres[p].items()))
    lines_tres.append(f"| `{p}` | {where} |")

# class_name registrados.
classes = []
for f in sorted(out.rglob("*.gd")):
    m = re.search(r"^class_name\s+(\w+)", f.read_text(encoding="utf-8", errors="replace"), re.M)
    if m:
        classes.append((m.group(1), str(f.relative_to(out))))
by_prefix = defaultdict(list)
for name, rel in classes:
    parts = rel.split("/")
    top = "/".join(parts[:2]) if parts[0] == "sim" and len(parts) > 2 else parts[0]
    by_prefix[top].append(name)
lines_classes = []
for top in sorted(by_prefix):
    names = sorted(by_prefix[top])
    lines_classes.append(f"- `{top}/` ({len(names)}): " + ", ".join(f"`{n}`" for n in names))
dex_scripts = sum(1 for _ in (out / "dex").rglob("*.gd"))

try:
    commit = subprocess.run(["git", "-C", str(showdown), "log", "-1", "--format=%H (%ad, «%s»)", "--date=short"], capture_output=True, text=True, check=True).stdout.strip()
except Exception:
    commit = "desconocido"
fixtures = sorted(p.name for p in (out / "tests/fixtures").glob("*.json"))
count = lambda prefix: sum(1 for f in fixtures if f.startswith(prefix))

doc = f"""# Sistema de combate exportado (motor de Pokémon Showdown en GDScript)

Copia recortada del sistema de combate de Nova para otro proyecto de Godot 4.7: solo combates
**individuales** (`gen9customgame`) y **dobles** (`gen9doublescustomgame`) con todas las mecánicas
(Megaevolución, Regresión Primigenia, Movimientos Z, Ultraexplosión, Dinamax, Gigamax y
Teracristalización). Es GDScript y Resources de Godot, sin dependencias: ni GDExtension, ni C#, ni
binarios nativos, ni plugins del editor, ni nada de Nova fuera de esta carpeta.

Este archivo lo genera `tools/battle/exportar/build/manifiesto.py` de Nova al montar la exportación
(`python3 tools/battle/exportar_combate.py`). No se edita a mano: las tablas salen de la carpeta tal como quedó.

## Uso

1. Copia esta carpeta en la raíz del proyecto, de modo que quede en **`{root}/`** (todas las
   rutas internas lo dan por hecho; para otra ubicación, ver «Rutas fijas»).
2. Abre el proyecto (o `godot --headless --editor --path . --quit`): Godot importa la carpeta y
   registra las clases. No hay ningún otro paso.
3. Comprueba que todo está bien:
   - `godot --headless --path . --script {root}/tests/check_scripts.gd`: compila todos los scripts.
   - `godot --headless --path . --script {root}/tests/run_tests.gd [-- filtro]`: pruebas
     diferenciales. Sale con código 1 si algún combate difiere de Showdown.
   - `godot --headless --path . --script {root}/example/example.gd`: un combate individual y uno doble.

```gdscript
var engine := BattleEngine.new()
engine.update.connect(func(events: Array[BattleEvent]) -> void: for e in events: print(e.line))
engine.request.connect(func(side: String, rq: BattleRequest) -> void: pass)  # menús del jugador
engine.ended.connect(func(winner: String) -> void: print("winner: ", winner))
engine.set_ai("p2", RandomBattleAI.new())
engine.start(BattleEngine.SINGLES, {{"p1": showdown_text_team, "p2": other_team}})
engine.choose("p1", "move 1 mega")   # "switch 3", "move 2 terastallize", "move 1 dynamax"...
```

- `start(format, teams, seed = "", options = {{}})`. Los equipos son texto de exportación de
  Showdown, equipo empaquetado o un Array de sets. Opciones:
  - `names`: nombres de los jugadores.
  - `dynamax` (por defecto `true`): permite el Dinamax en gen 9. Showdown solo lo deja en gen 8; se
    hace como en Nova, con `dynamaxUsed = false` y `canDynamaxNow = !dynamaxUsed` en los dos lados.
  - `mega_rayquaza` (por defecto `true`): añade la regla `+Past` al formato (`gen9customgame@@@+Past`),
    que es como Showdown deja megaevolucionar a Rayquaza en gen 9. El log empieza con una línea
    `|raw|` que lo dice.
- En dobles, cada elección lleva el objetivo y se separan por comas: `move 1 2, move 3 -1`.
- `BattleRequest` es la petición ya tipada:
  - `kind`: MOVE, SWITCH, TEAM_PREVIEW o WAIT.
  - `active[]`: movimientos, `can_mega_evolve`, `z_moves`, `can_ultra_burst`, `can_dynamax`,
    `max_moves`, `gigantamax`, `can_terastallize`, `trapped`.
  - `force_switch[]` y `team[]` (PS, estado, objeto, habilidad...).
  - `raw`: el JSON original.
- `BattleEvent` es una línea del protocolo ya separada: `type`, `args`, `actor`, `from`, `of`, `tags`.
  Si la línea venía dividida por `|split|`, el evento lleva la versión privada (PS exactos), y
  `private_side` y `public_event` la versión que ve el rival.
- `BattleAI.choose(request) -> String` es la interfaz de IA. `RandomBattleAI` es la IA aleatoria de
  Showdown (`PSRandomPlayerAI`).
- `BattleEngine.warm_up()` compila y carga todo con un combate invisible. Llámalo en una pantalla que
  espere, por ejemplo en un hilo.
- Al cerrar un proceso que ha usado el motor, Godot avisa de `ObjectDB instances were leaked` y
  `resources still in use at exit`. Vienen de las cachés estáticas del Dex (tablas y scripts cargados)
  y también pasan en Nova. No es un error del combate.

## Carpetas

{chr(10).join(lines_folders)}

## Rutas fijas (res://)

Todo da por hecho que la carpeta está en `{root}/`. Para moverla hay dos opciones: volver a montar la
exportación con `--raiz res://otra/ruta`, o sustituir el texto `{root}/` por la ruta nueva en todos
los `.gd` y `.tres` y regenerar `dex_data/index.res`. Esto último pide el script `build_index.gd` de
Nova y los JSON de orden: es más fácil volver a montarla.

En el código (`.gd`):

{chr(10).join(lines_paths)}

Además, {len(comment_files)} archivos nombran rutas `{root}/...` solo en comentarios (no afectan al funcionamiento).

`{root}/build_order/` (orden de las claves de Showdown) solo se usa al generar el índice en Nova y no
existe en la exportación. `{root}/data/showdown` y `{root}/dex_mods` tampoco existen: solo los pedirían
los generadores de equipos aleatorios y los mods, que se han quitado.

En los datos, cada `.tres` enlaza su script por `uid://` y por ruta (`ext_resource`):

{chr(10).join(lines_tres)}

`dex_data/index.res` es binario de Godot y guarda la ruta de `sim/hand/ps_dex_index.gd`. Si un `.tres`
cambia, su huella MD5 deja de coincidir y esa entrada se lee del `.tres` (más lento) en vez del índice.

Los `.uid` son los mismos que en Nova. Si el proyecto de destino tuviera también una copia de
`addons/nova_battle` de Nova, chocarían los `uid` y los `class_name`.

## class_name registrados ({len(classes)})

Para detectar choques de nombres. Además hay {dex_scripts} scripts en `dex/` sin `class_name` (se
cargan por ruta desde los `.tres`).

{chr(10).join(lines_classes)}

## Origen

- pokemon-showdown: commit `{commit}`.
- Motor y callbacks generados con `node tools/battle/transpiler/ts2gd.js --perfil exportar` de Nova.
- Combates de referencia de mecánicas generados con `node tools/battle/gen_mech_fixtures.js --gen9 1`
  sobre Showdown real, con las mismas opciones (`dynamax`, `mega_rayquaza`) que usa la fachada.

## Qué se ha quitado y qué se ha dejado

| Pieza | Estado | Por qué |
|---|---|---|
| Núcleo del simulador (`battle`, `battle-actions`, `battle-queue`, `pokemon`, `side`, `field`, `dex*`) | Dejado | Es el combate. |
| `sim/teams.ts` | Dejado | Importar, exportar y empaquetar equipos. `Teams.generate` existe, pero sin generadores falla con «módulo no portado». |
| `data/rulesets.ts`, `data/tags.ts`, `data/aliases.ts` | Dejados | Reglas de los formatos (`Team Preview`, `+Past`...), etiquetas y alias de nombres. |
| `config/formats.ts` | Recortado a 2 formatos | Solo `gen9customgame` y `gen9doublescustomgame`. |
| IA aleatoria (`sim/tools/random-player-ai.ts`) | Dejada | Es la primera implementación de `BattleAI`. |
| Dex base de gen 9 completo (`dex/`, `dex_data/`) | Dejado entero | Las megapiedras, cristales Z, formas Gigamax y movimientos Max son parte del Dex base: no se recortan por mecánica. |
| Generadores de equipos aleatorios (`data/random-battles/*`, `data/mods/*/random-teams.ts`) | Quitados | Fuera de alcance. |
| Los 48 mods de `data/mods` (gen 1-8, Champions, Let's Go, formatos especiales...) | Quitados | Solo se usa gen 9, que es el Dex base. Con gen 9, Dinamax y Mega Rayquaza activados por las opciones de la fachada, no hace falta ninguno. |
| `sim/team-validator.ts` | Quitado | Fuera de alcance. Las reglas de validación de `rulesets` quedan en el código, pero no se ejecutan en combate. |
| `sim/state.ts` y `toJSON`/`fromJSON` de Battle, Side, Pokemon y Field | Quitados | Guardar a mitad de combate, fuera de alcance. |
| `sim/dex-text.ts`, `data/text/` | No estaban en Nova | Textos de interfaz de Showdown; el juego pone sus propios mensajes. |
""" + "\n".join(f"| `{k}` (Nova) | Quitado | {v} |" for k, v in {
    "sim/hand/ps_battle_runner.gd": "lo sustituye BattleEngine (y generaba equipos aleatorios)",
    "sim/hand/ps_mech_bot.gd": "la IA de Showdown ya teracristaliza; RandomBattleAI usa PSRandomPlayerAI",
    "data/pokemon_set.gd, battle_team.gd, battle_stats.gd": "recursos del editor de equipos de Nova",
    "battle_warmup.gd": "dependía de rutas de Nova; lo sustituye BattleEngine.warm_up()",
    "stage/, battle_scene.gd y demás presentación": "fuera de alcance: solo motor y datos",
}.items()) + f"""

## Pruebas diferenciales incluidas ({len(fixtures)} combates)

- `singles_*` ({count('singles_')}) y `doubles_*` ({count('doubles_')}): combates de bots de Showdown con equipos
  aleatorios de gen 9 (los equipos van ya empaquetados en el fixture). Son los mismos que usa Nova.
- `mech_*` ({count('mech_') - count('mech_doubles_')}) y `mech_doubles_*` ({count('mech_doubles_')}): cada megapiedra
  (Mega Rayquaza incluida), cada Regresión Primigenia, cada cristal Z (de tipo, con movimiento de
  daño y de estado, y exclusivo), la Ultraexplosión, cada forma Gigamax, el Dinamax normal y cada
  teratipo (con Ogerpon y Terapagos), en individual y en doble, todos en gen 9.
  Los `mech_*` de Nova son de gen 7, gen 8 y Champions, formatos que aquí no existen; por eso se
  generaron de nuevo en gen 9.

`run_tests.gd` repite la entrada exacta de cada combate **a través de la fachada** (`BattleEngine`) y
compara el log línea a línea con el de Showdown, y también las entradas rechazadas.
"""
(out / "MANIFIESTO.md").write_text(doc, encoding="utf-8")
print(f"MANIFIESTO.md: {len(classes)} class_name, {len(paths_gd)} rutas en .gd, {len(fixtures)} fixtures")
