# Sistema de combate exportado (motor de Pokémon Showdown en GDScript)

Copia recortada del sistema de combate de Nova para otro proyecto de Godot 4.7: solo combates
**individuales** (`gen9customgame`) y **dobles** (`gen9doublescustomgame`) con todas las mecánicas
(Megaevolución, Regresión Primigenia, Movimientos Z, Ultraexplosión, Dinamax, Gigamax y
Teracristalización). Es GDScript y Resources de Godot, sin dependencias: ni GDExtension, ni C#, ni
binarios nativos, ni plugins del editor, ni nada de Nova fuera de esta carpeta.

Este archivo lo genera `tools/battle/exportar/build/manifiesto.py` de Nova al montar la exportación
(`python3 tools/battle/exportar_combate.py`). No se edita a mano: las tablas salen de la carpeta tal como quedó.

## Uso

1. Copia esta carpeta en la raíz del proyecto, de modo que quede en **`res://combate/`** (todas las
   rutas internas lo dan por hecho; para otra ubicación, ver «Rutas fijas»).
2. Abre el proyecto (o `godot --headless --editor --path . --quit`): Godot importa la carpeta y
   registra las clases. No hay ningún otro paso.
3. Comprueba que todo está bien:
   - `godot --headless --path . --script res://combate/tests/check_scripts.gd`: compila todos los scripts.
   - `godot --headless --path . --script res://combate/tests/run_tests.gd [-- filtro]`: pruebas
     diferenciales. Sale con código 1 si algún combate difiere de Showdown.
   - `godot --headless --path . --script res://combate/example/example.gd`: un combate individual y uno doble.

```gdscript
var engine := BattleEngine.new()
engine.update.connect(func(events: Array[BattleEvent]) -> void: for e in events: print(e.line))
engine.request.connect(func(side: String, rq: BattleRequest) -> void: pass)  # menús del jugador
engine.ended.connect(func(winner: String) -> void: print("winner: ", winner))
engine.set_ai("p2", RandomBattleAI.new())
engine.start(BattleEngine.SINGLES, {"p1": showdown_text_team, "p2": other_team})
engine.choose("p1", "move 1 mega")   # "switch 3", "move 2 terastallize", "move 1 dynamax"...
```

- `start(format, teams, seed = "", options = {})`. Los equipos son texto de exportación de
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

| Carpeta | Tamaño | Archivos | Qué es |
|---|---:|---:|---|
| `engine/` | 15 KB | 10 | Fachada escrita a mano (inglés, sin comentarios): BattleEngine, BattleRequest, BattleEvent, BattleAI, RandomBattleAI. Es lo único que el juego tiene que usar. |
| `sim/js/` | 49 KB | 12 | Capa 0. Runtime de semántica JavaScript (JS, JSMap, JSSet, JSRegExp, JSFunction, PSObject). Escrito a mano; el código generado depende de él. |
| `sim/hand/` | 30 KB | 18 | Capa 1, escrita a mano: PRNG de Showdown (PSPRNG), utilidades, flujo de entrada/salida (PSBattleStream), puente con los datos (PSDexBridge, PSDexIndex, PSLazyTable, PSDeferredHandler), BattlePlayer. |
| `sim/ps/` | 861 KB | 96 | Capa 1, GENERADA por ts2gd.js --perfil exportar: Battle, Pokemon, Side, Field, BattleActions, BattleQueue, Dex, formatos, reglas, Teams (importar/empaquetar) y la IA aleatoria de Showdown. |
| `sim/` (raíz) | 8 KB | 4 | (solo los dos archivos de su raíz) BattlePRNG y BattleUtils: el generador de números aleatorios bit a bit igual que Showdown y trunc/modify/chain. |
| `data/` | 47 KB | 24 | Capa 2: clases de los Resources del Dex (BattleMove, BattleSpecies, BattleAbility...), BattleDex (acceso) y BattleDexSchema (resource <-> datos crudos de Showdown). |
| `effects/` | 23 KB | 4 | Capa 2: BattleEffect y BattleEvents (los 433 eventos válidos). |
| `dex/` | 729 KB | 2172 | Capa 2, GENERADA: un script por movimiento, habilidad, objeto o condición con sus callbacks de Showdown (extends BattleMove, BattleAbility...). |
| `dex_data/` | 12.2 MB | 3460 | Capa 2: el Dex como .tres (tipos, naturalezas, habilidades, objetos, condiciones, movimientos, especies con learnsets) y dex_data/index.res, el índice que carga los combates rápido sin compilar cada .tres. |
| `tests/` | 2.6 MB | 532 | check_scripts.gd (compila todo), run_tests.gd (pruebas diferenciales), benchmark.gd y benchmark_cold.gd (rendimiento) y fixtures/ (combates de referencia de Showdown). |
| `example/` | 2 KB | 2 | example.gd: un combate de bots individual y otro doble usando solo la fachada. |
| **Total** | **16.5 MB** | **6336** | Incluye los `.uid` y estos documentos. |

## Rutas fijas (res://)

Todo da por hecho que la carpeta está en `res://combate/`. Para moverla hay dos opciones: volver a montar la
exportación con `--raiz res://otra/ruta`, o sustituir el texto `res://combate/` por la ruta nueva en todos
los `.gd` y `.tres` y regenerar `dex_data/index.res`. Esto último pide el script `build_index.gd` de
Nova y los JSON de orden: es más fácil volver a montarla.

En el código (`.gd`):

| Ruta | Archivos |
|---|---|
| `res://combate/build_order/` | `sim/hand/ps_dex_index.gd` |
| `res://combate/data/battle_ability.gd` | `data/battle_dex_schema.gd` |
| `res://combate/data/battle_condition.gd` | `data/battle_dex_schema.gd` |
| `res://combate/data/battle_item.gd` | `data/battle_dex_schema.gd` |
| `res://combate/data/battle_move.gd` | `data/battle_dex_schema.gd` |
| `res://combate/data/battle_nature.gd` | `data/battle_dex_schema.gd` |
| `res://combate/data/battle_species.gd` | `data/battle_dex_schema.gd` |
| `res://combate/data/battle_type.gd` | `data/battle_dex_schema.gd` |
| `res://combate/data/showdown` | `sim/js/js.gd` |
| `res://combate/dex_data` | `data/battle_dex.gd`, `sim/ps/mod_dex.gd` |
| `res://combate/dex_data/%s/%s.tres` | `sim/hand/ps_dex_index.gd` |
| `res://combate/dex_data/index.res` | `sim/hand/ps_dex_index.gd` |
| `res://combate/dex_mods` | `sim/ps/mod_dex.gd` |

Además, 12 archivos nombran rutas `res://combate/...` solo en comentarios (no afectan al funcionamiento).

`res://combate/build_order/` (orden de las claves de Showdown) solo se usa al generar el índice en Nova y no
existe en la exportación. `res://combate/data/showdown` y `res://combate/dex_mods` tampoco existen: solo los pedirían
los generadores de equipos aleatorios y los mods, que se han quitado.

En los datos, cada `.tres` enlaza su script por `uid://` y por ruta (`ext_resource`):

| Ruta (en `ext_resource`) | Dónde |
|---|---|
| `res://combate/data/*.gd` | `dex_data/abilities/` (21), `dex_data/conditions/` (1), `dex_data/items/` (263), `dex_data/moves/` (1611), `dex_data/natures/` (25), `dex_data/species/` (4554), `dex_data/types/` (19) |
| `res://combate/dex/abilities/*.gd` | `dex_data/abilities/` (306) |
| `res://combate/dex/conditions/*.gd` | `dex_data/conditions/` (34) |
| `res://combate/dex/items/*.gd` | `dex_data/items/` (326) |
| `res://combate/dex/moves/*.gd` | `dex_data/moves/` (420) |
| `res://combate/dex_data/abilities/*.tres` | `dex_data/species/` (3215) |
| `res://combate/dex_data/types/*.tres` | `dex_data/moves/` (954), `dex_data/species/` (2310) |
| `res://combate/effects/*.gd` | `dex_data/abilities/` (321), `dex_data/conditions/` (35), `dex_data/items/` (587), `dex_data/moves/` (954), `dex_data/species/` (1518) |

`dex_data/index.res` es binario de Godot y guarda la ruta de `sim/hand/ps_dex_index.gd`. Si un `.tres`
cambia, su huella MD5 deja de coincidir y esa entrada se lee del `.tres` (más lento) en vez del índice.

Los `.uid` son los mismos que en Nova. Si el proyecto de destino tuviera también una copia de
`addons/nova_battle` de Nova, chocarían los `uid` y los `class_name`.

## class_name registrados (84)

Para detectar choques de nombres. Además hay 1086 scripts en `dex/` sin `class_name` (se
cargan por ruta desde los `.tres`).

- `data/` (12): `BattleAbility`, `BattleCondition`, `BattleDex`, `BattleDexEntry`, `BattleDexSchema`, `BattleEventEffect`, `BattleItem`, `BattleMove`, `BattleNature`, `BattleSecondary`, `BattleSpecies`, `BattleType`
- `effects/` (2): `BattleEffect`, `BattleEvents`
- `engine/` (5): `BattleAI`, `BattleEngine`, `BattleEvent`, `BattleRequest`, `RandomBattleAI`
- `sim/` (2): `BattlePRNG`, `BattleUtils`
- `sim/hand/` (9): `PSBattlePlayer`, `PSBattleStream`, `PSDeferredHandler`, `PSDexBridge`, `PSDexIndex`, `PSLazyTable`, `PSMultiset`, `PSPRNG`, `PSUtils`
- `sim/js/` (6): `JS`, `JSFunction`, `JSMap`, `JSRegExp`, `JSSet`, `PSObject`
- `sim/ps/` (48): `PSAbility`, `PSAliases`, `PSBasicEffect`, `PSBattle`, `PSBattleActions`, `PSBattleActionsMod`, `PSBattleMod`, `PSBattleQueue`, `PSCondition`, `PSDataMove`, `PSDexAbilities`, `PSDexAbilitiesMod`, `PSDexConditions`, `PSDexConditionsMod`, `PSDexDataMod`, `PSDexFormats`, `PSDexFormatsMod`, `PSDexItems`, `PSDexItemsMod`, `PSDexMod`, `PSDexMoves`, `PSDexMovesMod`, `PSDexNatures`, `PSDexSpecies`, `PSDexSpeciesMod`, `PSDexStats`, `PSDexTypes`, `PSField`, `PSFormat`, `PSFormatsList`, `PSItem`, `PSLearnset`, `PSModdedDex`, `PSModsRegistry`, `PSNature`, `PSPokemon`, `PSPokemonMod`, `PSRandomPlayerAI`, `PSRandomPlayerAiMod`, `PSRequireRegistry`, `PSRuleTable`, `PSRulesets`, `PSSide`, `PSSpecies`, `PSTags`, `PSTeams`, `PSTeamsMod`, `PSTypeInfo`

## Origen

- pokemon-showdown: commit `965a535ef892d13cd68cf75c076db26f9f32842a (2026-11-10, «Mafia: Add Mafia role assignment command (#12289)»)`.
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
| `sim/hand/ps_battle_runner.gd` (Nova) | Quitado | lo sustituye BattleEngine (y generaba equipos aleatorios) |
| `sim/hand/ps_mech_bot.gd` (Nova) | Quitado | la IA de Showdown ya teracristaliza; RandomBattleAI usa PSRandomPlayerAI |
| `data/pokemon_set.gd, battle_team.gd, battle_stats.gd` (Nova) | Quitado | recursos del editor de equipos de Nova |
| `battle_warmup.gd` (Nova) | Quitado | dependía de rutas de Nova; lo sustituye BattleEngine.warm_up() |
| `stage/, battle_scene.gd y demás presentación` (Nova) | Quitado | fuera de alcance: solo motor y datos |

## Pruebas diferenciales incluidas (524 combates)

- `singles_*` (40) y `doubles_*` (40): combates de bots de Showdown con equipos
  aleatorios de gen 9 (los equipos van ya empaquetados en el fixture). Son los mismos que usa Nova.
- `mech_*` (222) y `mech_doubles_*` (222): cada megapiedra
  (Mega Rayquaza incluida), cada Regresión Primigenia, cada cristal Z (de tipo, con movimiento de
  daño y de estado, y exclusivo), la Ultraexplosión, cada forma Gigamax, el Dinamax normal y cada
  teratipo (con Ogerpon y Terapagos), en individual y en doble, todos en gen 9.
  Los `mech_*` de Nova son de gen 7, gen 8 y Champions, formatos que aquí no existen; por eso se
  generaron de nuevo en gen 9.

`run_tests.gd` repite la entrada exacta de cada combate **a través de la fachada** (`BattleEngine`) y
compara el log línea a línea con el de Showdown, y también las entradas rechazadas.
