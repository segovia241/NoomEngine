# Port del simulador de Pokémon Showdown a GDScript nativo

Objetivo: replicar la lógica de combate de `pokemon-showdown/sim` en Godot, sin

Para llevar el sistema a otro proyecto, recortarlo o refactorizarlo: `docs/EXPORTAR_COMBATE.md`.
Node, usando `Callable` para los callbacks de movimientos, habilidades, objetos
y condiciones. Código en `addons/nova_battle/`.

## Magnitud (referencia: pokemon-showdown @ 965a535)

| Origen | Líneas | Naturaleza |
|---|---|---|
| `sim/battle.ts` | 3428 | Núcleo: cola, eventos (`runEvent`, `singleEvent`), turnos |
| `sim/pokemon.ts` | 2319 | Estado del Pokémon, stats, boosts, volátiles |
| `sim/battle-actions.ts` | 2024 | Cálculo de daño, uso de movimientos, cambios |
| `sim/side.ts`, `field.ts`, `battle-queue.ts` | ~2100 | Elecciones, clima/terreno, orden de acciones |
| `data/moves.ts` | 21305 | Datos + callbacks por movimiento |
| `data/abilities.ts`, `items.ts`, `conditions.ts` | ~15000 | Datos + callbacks |
| `data/pokedex.ts`, `typechart.ts`, `natures.ts` | ~21700 | Datos estáticos |

Un port "completo" son ~100k líneas, se hace por fases y cada fase se verifica.

## Decisiones de diseño

- **Determinismo primero.** `BattlePRNG` replica bit a bit el PRNG de Showdown
  (sodium/ChaCha20 y Gen5). Mismo seed + mismos inputs => mismo combate.
- **Port nativo, sin Node.** El objetivo es un port completo a GDScript. Node
  solo se usa en Nova como herramienta de desarrollo (exportar datos y oráculo de
  las pruebas diferenciales); nunca en los proyectos generados.
- **Datos = Resources de Godot.** Cada entrada del Dex es un `.tres` en
  `res://data/dex/<tabla>/<id>.tres` (types, natures, abilities, items,
  conditions, moves, species), misma ruta en Nova y en cada proyecto. Se generan
  desde los JSON de Showdown (`tools/battle/data/gen9/`) con
  `tools/battle/build_dex.gd`; no se escriben a mano. Para añadir contenido basta
  con crear otro `.tres` en la carpeta de su tabla (`BattleDex` lo descubre solo).
- **Efectos (callbacks de Showdown)**, dos niveles con el mismo despacho:
  1. *Script propio del resource*: el `.tres` usa un script que extiende su clase
     (`dex/abilities/technician.gd`, `extends BattleAbility`) y define métodos con el
     nombre del evento en snake_case (`onBasePower` → `on_base_power`). Primer
     argumento `battle` (el `this` de Showdown); devolver `null` = undefined;
     `BattleEvents.NULL` = el `return null` de Showdown.
  2. *Componentes sin código*: `effects: Array[BattleEffect]` con efectos
     parametrizables (`effects/common/`: StatModifierEffect, TypeAbsorbEffect,
     ResidualHealEffect, ContactDamageEffect...), editables en el inspector.
  Prioridades y órdenes (`onResidualOrder`...) en `event_priorities`; manejadores
  constantes (`onCriticalHit: false`) en `event_constants`; lo aún no portado en
  `pending_callbacks`. `BattleEvents` (generado) lista los 433 eventos válidos.
- **Protocolo de salida** igual al de Showdown (`|move|...`, `|-damage|...`)
  para poder comparar logs y reutilizar visores existentes.
- **Generación**: se empieza por Gen 9 (la base de `sim/`); los mods de
  `data/mods/genN` se añaden después como overrides.

## Fases

1. **Fundaciones** (hecho): `BattlePRNG` + `BattleUtils` (`trunc`, `modify`, `chain`).
2. **Datos** (hecho): Dex completo como Resources (`res://data/dex`, 3.333
   entradas: 1416 especies con learnsets, 935 movimientos, 318 habilidades, 585
   objetos, 35 condiciones, 19 tipos, 25 naturalezas) + `PokemonSet`/`BattleTeam`
   + contrato de efectos (`BattleEventEffect`, `BattleEffect`, `BattleEvents`).
3. **Modelo**: `BattlePokemon` (stats, boosts, estados, volátiles), `BattleSide`,
   `BattleField`.
4. **Motor de eventos**: `Battle.single_event/run_event/each_event`, prioridad y
   orden por velocidad, `BattleQueue`.
5. **Acciones y daño**: `BattleActions` (`use_move`, `get_damage`,
   `try_move_hit`, switches), fórmula de daño completa y modificadores.
6. **Condiciones y efectos**: estados (`brn`, `par`...), clima, terreno, hazards.
7. **Contenido por lotes**: movimientos / habilidades / objetos con callbacks,
   priorizados por uso (OU primero).
8. **Verificación diferencial**: mismos seeds y equipos en Showdown (Node) y en
   Godot, comparar los logs línea a línea. Es la prueba definitiva.
9. **Integración con Nova**: UI de combate y entidades del proyecto.

## Estructura del addon y distribución a proyectos nuevos

```
addons/nova_battle/
  sim/      battle_prng.gd  battle_utils.gd             (motor; irá creciendo)
  data/     clases Resource: battle_dex_entry, battle_event_effect, battle_type,
            battle_nature, battle_ability, battle_item, battle_condition,
            battle_move, battle_secondary, battle_species, pokemon_set,
            battle_team; battle_dex.gd (acceso) y battle_stats.gd
  effects/  battle_effect.gd, battle_events.gd (generado), common/ (componentes)
  dex/      ports de callbacks por entrada: abilities/ moves/ conditions/ ...
data/dex/   <tabla>/<id>.tres  (generado; mismo sitio en Nova y en los proyectos)
tools/battle/
  data/gen9/*.json   export de Showdown (fuente)
  export_data.js     Showdown -> JSON          build_dex.gd / dex_builder.gd  JSON -> .tres
```

`scripts/executable/prepare_template.gd` empaqueta `addons/NovaTest` y `addons/nova_battle`
(extensiones `gd`, `uid` y `json`), `data/dex` (`.tres`) y `_templates/project_base` en un
único archivo, `_templates/nova_template.novatpl` (formato en
`scripts/nova_template_archive.gd`: un `Dictionary` ruta → bytes comprimido con Zstandard).
`NovaProjectManager.create_project` lo extrae en la raíz de cada proyecto nuevo (~0,2 s),
con los archivos byte a byte iguales a los de Nova. Se usa un archivo empaquetado y no una
copia directa de `res://` porque en Nova exportado los `.gd` van compilados y los `.tres`
convertidos a binario; los presets de exportación lo incluyen con
`include_filter="*.novatpl"`. Ver o extraer su contenido:
`godot --headless --path . --script res://tools/template_archive_tool.gd -- list [filtro]`.
**Tras cambiar el addon o el Dex hay que regenerar la plantilla:**

```
godot --headless --editor --path . --script res://tools/battle/build_template.gd
```

Los proyectos ya creados no reciben el addon automáticamente (hay que copiarlo
o regenerarlos).

## Regenerar datos y fixtures (requiere Node)

```
node tools/battle/export_data.js        # datos Gen 9 -> tools/battle/data/gen9 (luego build_dex.gd)
node tools/battle/gen_fixtures.js       # valores de referencia de Showdown real
```

Showdown debe estar compilado (`npm install && node build` en su carpeta).
Nota: `gen9customgame` usa `Math.trunc`; los formatos reales (`gen9ou`) usan
`>>> 0`. El port y los fixtures siguen el comportamiento de los formatos reales.

## Requisitos que faltan en esta máquina

- Node ya está instalado (v26). Showdown compilado en `../pokemon-showdown/dist`.

## Pruebas

```
tests/run_all.sh        # prng, núcleo vs Showdown, importador, proyecto nuevo
```

`test_battle_core` compara contra Showdown real: 5 510 combinaciones de tipos,
400 sets de stats (naturaleza y boosts), 500 casos de `modify`/`chain` y 5
semillas del PRNG.

## Regenerar el Dex (resources)

```
node tools/battle/export_data.js                       # solo si cambia Showdown (requiere Node)
godot --headless --editor --path . --quit              # registra clases nuevas
godot --headless --editor --path . --script res://tools/battle/build_dex.gd
godot --headless --editor --path . --script res://tools/battle/build_template.gd
```

`build_dex.gd` conserva los UID de los `.tres` existentes (regenerar da archivos
idénticos). Si existe `addons/nova_battle/dex/<tabla>/<id>.gd` se usa como script
del resource (port del callback); la condición embebida de un movimiento/habilidad/
objeto usa `dex/<tabla>/<id>_condition.gd`.

Distribución: `nova_template.novatpl` lleva `addons/` (`.gd` + `.gd.uid`, así los UID de
los scripts coinciden en todos los proyectos), la escena de título y `data/dex/` en la
misma ruta que en Nova.

## Motor nativo (fase 2): Showdown transpilado a GDScript

El simulador de Showdown (`sim/*.ts`, ~20k líneas) y TODOS los callbacks de datos
(`data/moves.ts`, `abilities.ts`, `items.ts`, `conditions.ts`, `rulesets.ts`,
`config/formats.ts`) se convierten automáticamente a GDScript con un transpilador que usa
el type checker de TypeScript. No se mantiene a mano: si Showdown cambia, se regenera.

```
tools/battle/transpiler/
  ts2gd.js        transpilador (TypeScript 5, npm install en esa carpeta)
  overrides/      métodos escritos a mano (carga de datos desde resources, formatos)
  check_scripts.gd  compila todos los scripts generados
  errs.sh         prueba diferencial con errores agrupados (depuración)
addons/nova_battle/sim/
  js/             runtime de semántica JS (JS, JSMap, JSSet, JSRegExp, JSFunction, PSObject)
  hand/           PSPRNG (sobre BattlePRNG), PSUtils, PSDexBridge, PSBattleStream
  ps/             GENERADO: PSBattle, PSPokemon, PSSide, PSField, PSBattleActions,
                  PSBattleQueue, PSModdedDex, PSDataMove, PSSpecies, PSFormat, PSRuleTable...
addons/nova_battle/dex/<tabla>/<id>.gd   GENERADO: callbacks de cada movimiento/habilidad/...
```

Regenerar el motor:
```
cd tools/battle/transpiler && npm install && node ts2gd.js
godot --headless --editor --path . --quit
godot --headless --editor --path . --script res://tools/battle/build_dex.gd
```

### Puntos clave del runtime

- `undefined` = `null` de GDScript; el `null` de JS = `JS.NULL` (centinela falso).
- Veracidad: nativa para texto, booleanos y objetos; `JS.truthy` para números (NaN),
  arrays y diccionarios (vacíos son verdaderos en JS).
- Igualdad: `JS.seq` salvo comparaciones con literales de texto (en GDScript `int == bool`
  da error en ejecución).
- Acceso a miembros: directo cuando el receptor es una clase transpilada; dinámico
  (`JS.getp/setp/call_method`) para interfaces, uniones de clases y casts `as`.
- Closures que reasignan variables capturadas: se "encajonan" (`[valor]`), porque las
  lambdas de GDScript capturan por valor.
- Cortocircuito: las asignaciones/llamadas dentro de `&&`, `||`, `??`, `?:` y cadenas `?.`
  se bajan a `if` para conservar el orden de evaluación de JS.
- `JSFunction` mantiene una referencia fuerte a su objeto (un `Callable` no lo hace).

### Datos: resources ⇄ Showdown

`BattleDexSchema` convierte en los dos sentidos entre los datos CRUDOS de `data/*.ts` y los
resources; `PSDexBridge` construye con él las tablas `dex.data.*` del simulador y enlaza los
manejadores. Se conserva el orden original de las claves (`key_order`; Godot ordena las
claves al guardar un `.tres` y Showdown depende de ese orden, p. ej. los boosts de Shell
Smash) y qué claves existían (`raw_keys`). `test_battle_resources` comprueba que las 3.459
entradas vuelven EXACTAS a sus datos crudos.

### Verificación diferencial

`node tools/battle/gen_battle_fixtures.js --count N` juega combates reales en Showdown (bots
que usan Tera) y guarda la entrada exacta de cada jugador, las entradas que Showdown rechaza
y el log. `tests/test_battle_native.gd` repite cada uno en el motor nativo y exige el MISMO
log línea a línea y las mismas elecciones rechazadas.

Estado: **364/364 combates idénticos a Showdown**:
- Gen 9 singles y dobles (Tera), Gen 8 (Dynamax, Gigamax), Gen 7 (Mega, Z, Ultra Burst,
  Primal), Gen 1-6, en singles y dobles (198 combates con equipos fijos o aleatorios).
- Todos los formatos que generan sus propios equipos (`--formats random`, 102 combates):
  random battles de Gen 1-9, dobles, FFA y multi de 4 jugadores, Let's Go, BDSP, Champions,
  Baby, Monotype, Blitz, 9 for 9, Chimera, Reset-mons, ChatBats, Mix and Mega Limited Supply,
  Shared Power, Mayhem, Super Staff Bros Ultimate, April Fools, Battle Factory, BSS Factory,
  1v1/Draft Factory, Hackmons Cup, Broken Cup y Challenge Cup.
- Formatos de mods de reglas y de juegos concretos (`--formats rules`, 64 combates): Mix and
  Mega, Pokébilities, Shared Power, Biomechmons, Full Potential, Linked, Partners in Crime,
  Passive Aggressive, Pokémoves, Sharing is Caring, Tera Override, The Card Game, Trademarked,
  Champions, Stadium, Japanese OU, Colosseum, ADV 200, B/W1, Platinum, BDSP OU, Let's Go OU,
  VGC 2014/2017/2020/2023.

Random Roulette no se puede comparar: Showdown elige sus equipos con `PRNG.generateSeed()`
(aleatorio de verdad), así que ni Showdown repite el mismo combate. El port es igual de fiel.

Mods portados: **los 50** (`data/mods/*/*.ts` -> `addons/nova_battle/sim/ps/mods/`, con
learnsets). `test_battle_dex_mods` compara con Showdown las especies, movimientos,
habilidades, objetos, naturalezas y tipos de cada mod (herencia `inherit`, `Scripts.init`).
Los métodos de las clases que un mod puede sustituir (Battle, Pokemon, Side, Field,
BattleActions, BattleQueue) comprueban primero si la instancia tiene su propia versión
(`Object.assign(this, scripts)` en Showdown).

### Validador de equipos

`PSTeamValidator` (`sim/team-validator.ts` transpilado) valida equipos con las mismas reglas
y los mismos mensajes que Showdown: legalidad de movimientos (learnsets de cada generación y
de juegos externos como BDSP/Legends), eventos, Pokémon GO, cláusulas, EVs/IVs, niveles...
`tests/test_battle_validator.gd` compara 180 equipos (15 formatos, Gen 1-9, VGC, National
Dex, Monotype) con la lista exacta de problemas que devuelve Showdown.

```
var problems = PSTeamValidator.get_("gen9ou").validateTeam(PSTeamsMod.Teams.call("import", texto))
# null = equipo válido; si no, Array de mensajes
```

### Guardar y cargar un combate a mitad

`PSStateMod.State` (`sim/state.ts`) serializa un combate en curso a JSON y lo reconstruye.
`tests/test_battle_state.gd` carga estados guardados por Showdown y por el propio motor y
comprueba que el combate continúa exactamente igual.

```
var json = JS.json_stringify(PSStateMod.State.serializeBattle(stream.battle))
stream.battle = PSStateMod.State.deserializeBattle(json)
```

### Battle Lab (pruebas de combates individuales y dobles)

`main/Tool/battle_lab/BattleLab.tscn` (pestaña «Battle Lab» de Nova, o F6 sobre la escena):

- **Modo y generación**: individual (Gen 1-9) o dobles (Gen 3-9). Usa los formatos
  `genNcustomgame` / `genNdoublescustomgame`.
- **Equipos**: cada lado (tú y la IA) es *Aleatorio*, que el formato genera al empezar, o
  *Personalizado*, con un constructor de hasta 6 miembros (`team_editor.gd`). El constructor
  permite:
  - Elegir especie, mote, nivel, género, shiny, habilidad, objeto, naturaleza, teratipo,
    Gigamax, 4 movimientos y EVs/IVs, con las stats calculadas.
  - Buscar en las listas (`search_picker.gd`): los movimientos que aprende la especie salen
    primero, marcados con ✓.
  - Rellenar el equipo con uno aleatorio del formato y editarlo después, o sortear 4
    movimientos de los que aprende la especie.
  - Importar y exportar texto de Showdown.
  - Guardar y cargar el equipo como recurso `BattleTeam` en `res://data/teams/*.tres`.
  - Validar el equipo contra cualquier formato de esa generación con `PSTeamValidator`.
- **Combate**: se juega en el Battle Sim incrustado (`BattleSimTool.start_with`). Puedes
  jugar contra la IA (eliges las acciones de P1, con todas las mecánicas) o mirar un combate
  de IA contra IA.

`tests/test_battle_lab.gd` comprueba el constructor (crear, sortear, importar/exportar,
`.tres`, validar) y juega un combate individual, uno doble y uno de Gen 4 de IA contra IA.

### Pruebas del motor

| Prueba | Qué compara con Showdown |
|---|---|
| `test_battle_native` | 586 combates línea a línea: 364 de formatos (`gen_battle_fixtures.js`) y 222 de mecánicas, uno por cada megapiedra (también las de Champions), Regresión Primigenia, cristal Z, Ultraexplosión, forma Gigamax y teratipo (`gen_mech_fixtures.js`) |
| `test_battle_ai` | combates de bots con equipos aleatorios nativos (`gen_ai_fixtures.js`) |
| `test_battle_validator` | problemas de 180 equipos (`gen_validator_fixtures.js`) |
| `test_battle_state` | guardar/cargar a mitad de combate (`gen_state_fixtures.js`) |
| `test_battle_dex_mods` | datos de los 50 mods (`gen_dex_fixtures.js`) |
| `test_battle_dex_full` | Dex completo de los 50 mods: cada entrada de especies, movimientos, habilidades, objetos, condiciones, naturalezas, tipos, learnsets y formatsData con todos sus campos y cada callback; alias, formas, megapiedras y cristales Z (`dex_full.js`) |
| `test_battle_species` | las 1.518 especies y formas en combate (Gen 9 y su generación de origen): stats, PS, tipos, habilidad, peso (`gen_species_fixtures.js`) |
| `test_battle_resources` | resources ⇄ datos crudos de Showdown (3.459 entradas) |

Node solo se usa en Nova para regenerar el transpilado y los fixtures; los proyectos
generados y el editor no lo necesitan.
