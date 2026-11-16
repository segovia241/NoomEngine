# El simulador de combates en Godot

Guía para entender cómo funciona el simulador de combates de Nova: qué hay en cada carpeta,
cómo pasa un combate de principio a fin, cómo funcionan las mecánicas especiales y qué hay
que hacer para añadir un movimiento (o una habilidad, objeto o condición) nuevo.

> El historial del port (fases, decisiones y verificación contra Showdown) está en
> [`BATTLE_PORT.md`](BATTLE_PORT.md). Este documento explica **cómo está construido hoy**.

---

## 1. Idea general

El simulador es **Pokémon Showdown portado a GDScript**. No es una reimplementación libre:
el código de Showdown (`sim/*.ts`, `data/*.ts`, los mods y los generadores de equipos) se
traduce automáticamente a GDScript con un transpilador. Así el motor hace exactamente lo
mismo que Showdown: mismas fórmulas, mismo orden de eventos, mismo generador aleatorio y el
mismo protocolo de salida (`|move|p1a: Pikachu|Thunderbolt|p2a: Snorlax`). Las pruebas
comparan cientos de combates línea a línea contra el Showdown real.

En tiempo de ejecución **no hay Node ni JavaScript**: todo es GDScript. Node solo se usa en
Nova, como herramienta de desarrollo, para volver a transpilar o regenerar los fixtures de
las pruebas.

El sistema tiene cinco capas:

```
┌─────────────────────────────────────────────────────────────────────────────┐
│ 5. UI / herramientas      main/Tool/battle_sim, battle_lab, battle_test     │
│    (escenas que muestran el combate y piden elecciones al usuario)          │
├─────────────────────────────────────────────────────────────────────────────┤
│ 4. Capa escrita a mano    addons/nova_battle/sim/hand/                      │
│    PSBattleStream, PSBattleRunner, PSPRNG, PSMechBot, PSDexBridge…          │
├─────────────────────────────────────────────────────────────────────────────┤
│ 3. Motor transpilado      addons/nova_battle/sim/ps/                        │
│    PSBattle, PSSide, PSPokemon, PSField, PSBattleQueue, PSBattleActions,    │
│    Dex, validador, estado, equipos aleatorios, 50 mods (sim/ps/mods/)       │
├─────────────────────────────────────────────────────────────────────────────┤
│ 2. Runtime de JS          addons/nova_battle/sim/js/                        │
│    JS (null/undefined, getp/setp, aritmética JS), JSFunction, JSMap,        │
│    JSSet, JSRegExp, PSObject                                                │
├─────────────────────────────────────────────────────────────────────────────┤
│ 1. Datos (Dex)            res://data/dex/**.tres  +  addons/nova_battle/    │
│    Resources de Godot      data/*.gd (clases), dex/**.gd (lógica de cada    │
│                            movimiento/habilidad/objeto/condición)           │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## 2. Dónde está cada cosa

```
addons/nova_battle/                    ← addon (se copia igual a cada proyecto generado)
├── data/                              ← CLASES de los resources del Dex
│   ├── battle_dex_entry.gd            BattleDexEntry: base (id, name, num, gen, extra…)
│   ├── battle_event_effect.gd         BattleEventEffect: base de lo que tiene eventos
│   ├── battle_move.gd                 BattleMove
│   ├── battle_ability.gd              BattleAbility
│   ├── battle_item.gd                 BattleItem
│   ├── battle_condition.gd            BattleCondition (estados, clima, volátiles…)
│   ├── battle_species.gd              BattleSpecies (stats, tipos, formas, learnset…)
│   ├── battle_type.gd / battle_nature.gd
│   ├── battle_secondary.gd            BattleSecondary (efecto secundario de un movimiento)
│   ├── pokemon_set.gd / battle_team.gd   PokemonSet y BattleTeam (equipos como resource)
│   ├── battle_dex.gd                  BattleDex: acceso a los .tres (get_move, get_species…)
│   ├── battle_dex_schema.gd           conversión resource ⇄ datos crudos de Showdown
│   ├── battle_stats.gd                cálculo de stats
│   └── showdown/data/                 datos JSON que no son resources (sets de random battles…)
├── dex/                               ← LÓGICA de cada entrada (un script por entrada)
│   ├── moves/<id>.gd                  420 movimientos con lógica propia
│   ├── abilities/<id>.gd              306 habilidades
│   ├── items/<id>.gd                  326 objetos
│   └── conditions/<id>.gd             34 condiciones (brn, par, raindance, dynamax…)
├── effects/                           ← componentes de efecto reutilizables (sin código)
│   ├── battle_effect.gd               BattleEffect: base de los componentes
│   ├── battle_events.gd               lista de eventos válidos (GENERADO)
│   └── common/                        StatModifierEffect, BasePowerModifierEffect,
│                                      TypeAbsorbEffect, ResidualHealEffect…
└── sim/
    ├── js/                            ← runtime con la semántica de JavaScript
    │   ├── js.gd                      JS: NULL, getp/setp, truthy, add, json…
    │   ├── js_function.gd             JSFunction: función con `this`
    │   ├── js_map.gd / js_set.gd / js_regexp.gd
    │   └── ps_object.gd               PSObject: base de las clases transpiladas
    ├── ps/                            ← Showdown TRANSPILADO (no editar a mano)
    │   ├── battle.gd                  PSBattle (sim/battle.ts)
    │   ├── battle_actions.gd          PSBattleActions (uso de movimientos, daño, mecánicas)
    │   ├── battle_queue.gd            PSBattleQueue (orden de acciones)
    │   ├── side.gd / pokemon.gd / field.gd
    │   ├── dex_*.gd, modded_dex.gd    el Dex de Showdown (lee las tablas del puente)
    │   ├── team_validator.gd, teams.gd, state.gd
    │   ├── random_*_teams.gd          generadores de equipos aleatorios
    │   ├── random_player_ai.gd        IA (RandomPlayerAI de Showdown)
    │   ├── conditions_*.gd, rulesets.gd, formats_list.gd …
    │   └── mods/                      los 50 mods de Showdown (gen1…gen8, champions, ssb…)
    ├── hand/                          ← capa escrita a mano
    │   ├── ps_battle_stream.gd        PSBattleStream (BattleStream de Showdown)
    │   ├── ps_battle_runner.gd        PSBattleRunner: combate con bots y/o humanos
    │   ├── ps_battle_player.gd        jugador base
    │   ├── ps_mech_bot.gd             bot que además usa Tera
    │   ├── ps_dex_bridge.gd           PSDexBridge: resources → tablas de Showdown
    │   ├── ps_prng.gd                 PSPRNG (PRNG de Showdown, sfc32 / Gen5)
    │   ├── ps_utils.gd, ps_multiset.gd
    ├── battle_prng.gd, battle_utils.gd

res://data/dex/<tabla>/<id>.tres       ← DATOS del Dex (moves 954, species 1518, items 587,
                                         abilities 321, conditions 35, natures 25, types 19)
res://data/teams/*.tres                ← equipos guardados (BattleTeam), p. ej. desde el Battle Lab

main/Tool/                             ← herramientas de Nova (no se copian a los proyectos)
├── battle_sim/battle_sim.gd           BattleSimTool: muestra el combate y pide elecciones
├── battle_lab/                        Battle Lab: constructor de equipos + combate
│   ├── battle_lab.gd, team_editor.gd, search_picker.gd
└── battle_test/battle_test.gd         visor de datos del Dex

tools/battle/                          ← solo desarrollo (Node + scripts de Godot)
├── transpiler/ts2gd.js                transpilador TypeScript → GDScript
├── transpiler/overrides/              trozos escritos a mano que sustituyen métodos
├── export_data.js, build_dex.gd, dex_builder.gd   Showdown → .tres
├── gen_*_fixtures.js                  generan los combates de referencia de las pruebas
└── build_template.gd                  regenera la plantilla de proyecto (.novatpl)

tests/                                 ← pruebas (tests/run_all.sh)
```

**Qué se copia a un proyecto generado:** `addons/nova_battle/` y `res://data/dex/`, byte a
byte, desde `_templates/nova_template.novatpl` (ver `scripts/nova_template_archive.gd`). Las rutas son las mismas en Nova y en cada
proyecto, así que las referencias entre `.tres` funcionan igual en todos.

---

## 3. Capa 1: los datos (resources del Dex)

### 3.1 Un resource por entrada

Cada movimiento, especie, objeto, habilidad, condición, tipo y naturaleza es un `.tres` en
`res://data/dex/<tabla>/<id>.tres`. Por ejemplo, `data/dex/moves/acrobatics.tres`:

```
[resource]
script = ExtResource("…/dex/moves/acrobatics.gd")   ← script con su lógica (opcional)
type = ExtResource("res://data/dex/types/flying.tres")  ← referencia a otro resource
category = "Physical"
base_power = 55
pp = 15
target = "any"
flags = PackedStringArray("contact", "protect", "mirror", "distance", "metronome")
id = &"acrobatics"
name = "Acrobatics"
num = 512
extra = { "contestType": "Cool" }          ← campos de Showdown sin propiedad propia
```

Jerarquía de clases:

```
Resource
└── BattleDexEntry          id, name, num, gen, is_nonstandard, extra
    ├── BattleType          damage_taken, hp_ivs…
    ├── BattleNature        plus, minus
    └── BattleEventEffect   effects[], event_priorities, event_constants, pending_callbacks
        ├── BattleMove      type, category, base_power, accuracy, pp, priority, target,
        │                   flags, secondaries[], self_effect, boosts, drain/recoil/heal,
        │                   multihit, condition (BattleCondition), datos Z/Max…
        ├── BattleAbility   rating, flags…
        ├── BattleItem      fling, natural_gift, mega_stone, z_move…
        ├── BattleCondition duration…
        └── BattleSpecies   types, base_stats, abilities, formas, evos, learnset…
```

- `extra` guarda cualquier campo de Showdown que no tenga propiedad propia, para no perder datos.
- `key_order` y `raw_keys` (ocultos en el inspector) conservan el orden de las claves de
  Showdown, que en algunos casos importa (p. ej. el orden de los boosts de Shell Smash).

### 3.2 Acceso: `BattleDex`

```gdscript
var mv := BattleDex.get_move("thunderbolt")        # carga res://data/dex/moves/thunderbolt.tres
var sp := BattleDex.get_species("Charizard")       # acepta nombre o id
var ids := BattleDex.get_all_ids("moves")          # lista la carpeta: incluye los .tres nuevos del proyecto
```

Un `.tres` nuevo que se cree en `data/dex/moves/` aparece solo: `BattleDex` lista la carpeta.

### 3.3 La lógica de cada entrada: scripts en `addons/nova_battle/dex/`

Los datos (potencia, precisión…) están en el `.tres`. El **comportamiento** (lo que en
Showdown son funciones como `onHit` o `basePowerCallback`) está en un script que extiende la
clase del resource y que el `.tres` usa como `script`:

```gdscript
# addons/nova_battle/dex/moves/acrobatics.gd   (GENERADO desde data/moves.ts)
extends BattleMove

func base_power_callback(battle, pokemon = null, target = null, move = null):
	if not (JS.truthy(pokemon.item)):
		battle.debug("BP doubled for no item")
		return (JS.getp(move, "basePower") * 2)
	return JS.getp(move, "basePower")
```

Cómo se escriben estos métodos:

| Showdown (TypeScript) | GDScript |
|---|---|
| `onHit(target, source, move)` | `func on_hit(battle, target, source, move)` |
| `basePowerCallback(pokemon, target, move)` | `func base_power_callback(battle, pokemon, target, move)` |
| `condition: { onStart(...) }` | `func condition__on_start(battle, ...)` |
| `secondaries[0].onHit` | `func secondaries_0__on_hit(battle, ...)` |
| `this` (la batalla) | el primer argumento, `battle` |
| `return;` / `return undefined` | `return null` (no cambia el valor del evento) |
| `return null` (bloquear sin mensaje) | `return BattleEvents.NULL` (= `JS.NULL`) |
| `onBasePowerPriority: 15` | `event_priorities["onBasePowerPriority"] = 15` en el `.tres` |

Los nombres válidos de evento están en `BattleEvents.METHODS`
(`addons/nova_battle/effects/battle_events.gd`). `test_battle_resources` comprueba que ningún
script tenga un método con un nombre de evento mal escrito.

### 3.4 Componentes reutilizables: `BattleEffect`

Para efectos simples no hace falta escribir código: cada `BattleEventEffect` tiene
`@export var effects: Array[BattleEffect]`, y en el inspector se le añaden componentes
configurables:

| Componente | Ejemplo de uso |
|---|---|
| `BasePowerModifierEffect` | Charcoal (×1.2 a Fuego), Iron Fist (flag `punch`) |
| `StatModifierEffect` | Choice Band, Huge Power |
| `TypeAbsorbEffect` | Volt Absorb, Water Absorb |
| `StatusImmunityEffect` | Limber, Insomnia |
| `SwitchInBoostFoesEffect` | Intimidate |
| `SwitchInWeatherEffect` | Drought, Drizzle |
| `ResidualHealEffect` | Leftovers |
| `ContactDamageEffect` | Rough Skin, Rocky Helmet |

Un componente es un script `extends BattleEffect` con `@export` para sus parámetros y los
mismos métodos de evento:

```gdscript
class_name BasePowerModifierEffect
extends BattleEffect
@export var multiplier: float = 1.2
@export var move_type: String = ""

func on_base_power(battle, _base_power, _user, _target, move) -> Variant:
	if not move_type.is_empty() and JS.string(JS.getp(move, "type")) != move_type:
		return null
	return battle.chainModify(multiplier)
```

Si el script de la entrada y un componente manejan el mismo evento, se **encadenan**: el
valor que devuelve el primero pasa como primer argumento al segundo, como el `relayVar` de
Showdown.

---

## 4. Capa 4 (puente): de los resources al motor — `PSDexBridge`

El motor transpilado espera las tablas de datos de Showdown (`dex.data.Moves`,
`dex.data.Pokedex`…), que en Showdown salen de `data/*.ts`. `PSDexBridge`
(`sim/hand/ps_dex_bridge.gd`) las construye a partir de los `.tres`:

1. Para cada `.tres` de cada tabla, `BattleDexSchema.to_showdown()` produce el diccionario
   crudo de Showdown (`base_power` → `basePower`, `type` → `"Flying"`, `flags` → `{contact: 1, …}`).
2. `attach_handlers()` recorre los métodos del script del resource y de sus componentes y
   los añade como `JSFunction`: `on_hit` → `data.onHit`,
   `condition__on_start` → `data.condition.onStart`, etc.
3. De las especies salen además `Learnsets`, `FormatsData` (tiers) y `PokemonGoData`.

Las tablas se construyen **una vez por proceso** y se comparten entre combates. Un override
del transpilador (`ModdedDex.loadDataFile`) hace que el Dex de Showdown las pida al puente
en lugar de leer archivos `.ts`. Los mods (gen1…gen8, champions…) no usan resources: sus
tablas están transpiladas en `sim/ps/mods/` y se aplican encima del mod base con la misma
herencia que en Showdown (`inherit: true`).

```
 data/dex/moves/acrobatics.tres ─┐
 dex/moves/acrobatics.gd ────────┼─► PSDexBridge ─► dex.data.Moves["acrobatics"] = {
 effects[] (componentes) ────────┘                     basePower: 55, type: "Flying", …,
                                                       basePowerCallback: JSFunction }
                                                    ─► PSModdedDex / PSBattle (Showdown)
```

---

## 5. Capas 2 y 3: el motor transpilado y su runtime

### 5.1 El transpilador

`tools/battle/transpiler/ts2gd.js` usa el compilador de TypeScript (con su verificador de
tipos) para traducir cada archivo de Showdown a una clase GDScript:

- `sim/battle.ts` → `sim/ps/battle.gd` (`class_name PSBattle`), etc.
- `data/moves.ts` → los callbacks de cada movimiento → `addons/nova_battle/dex/moves/<id>.gd`
- `data/mods/<mod>/*.ts` → `sim/ps/mods/mod_<mod>_<tabla>.gd`

Los archivos generados dicen `GENERADO por ts2gd.js`: **no se editan a mano**. Para cambiar
su comportamiento se cambia el transpilador o se añade un override en
`tools/battle/transpiler/overrides/<Clase>.<método>.gd`, que sustituye el cuerpo de ese
método. Esa carpeta tiene un `.gdignore` porque sus archivos son trozos de código, no scripts.

### 5.2 Semántica de JavaScript (`sim/js/`)

El código transpilado se comporta como JavaScript gracias a un runtime pequeño:

| JavaScript | GDScript |
|---|---|
| `undefined` | `null` |
| `null` | `JS.NULL` (centinela) |
| `obj.prop` sobre un objeto dinámico | `JS.getp(obj, "prop")` / `JS.setp(obj, "prop", v)` |
| `if (x)` (truthiness) | `JS.truthy(x)` |
| `a + b` con tipos mezclados | `JS.add(a, b)` |
| `a === b` | `JS.seq(a, b)` |
| funciones con `this` | `JSFunction` (`this_first = true`: el `this` es el primer argumento) |
| `Map`, `Set`, `RegExp` | `JSMap`, `JSSet`, `JSRegExp` |
| propiedades añadidas en tiempo de ejecución | `PSObject._dyn` (diccionario) |

`PSObject` es la base de todas las clases transpiladas. Su `_dyn` guarda las propiedades
dinámicas, y cada método empieza con `if _dyn.has("método"): …`. Así un mod o formato
puede sustituir un método en tiempo de ejecución, como en Showdown, donde
`data/mods/*/scripts.ts` reemplaza métodos de `Battle`, `Pokemon` o `BattleActions`.

### 5.3 Las clases del motor

| Clase (archivo) | Equivale a | Responsabilidad |
|---|---|---|
| `PSBattle` (`battle.gd`) | `sim/battle.ts` | bucle del combate, eventos (`runEvent`, `singleEvent`), turnos, peticiones, log |
| `PSSide` (`side.gd`) | `sim/side.ts` | un jugador: equipo, activos, condiciones de lado, interpretar elecciones (`chooseMove`, `chooseSwitch`) |
| `PSPokemon` (`pokemon.gd`) | `sim/pokemon.ts` | estado del Pokémon: HP, stats, boosts, volátiles, tipos, formas (`formeChange`) |
| `PSField` (`field.gd`) | `sim/field.ts` | clima, terreno, pseudoclimas |
| `PSBattleQueue` (`battle_queue.gd`) | `sim/battle-queue.ts` | cola de acciones y su orden (prioridad, velocidad) |
| `PSBattleActions` (`battle_actions.gd`) | `sim/battle-actions.ts` | usar movimientos, aciertos, daño, secundarios, cambios **y las mecánicas especiales** |
| `PSModdedDex` + `PSDex*` | `sim/dex*.ts` | Dex por generación/mod (`PSDexMod.Dex.forGen(8)`, `.mod("gen7")`) |
| `PSTeamValidator` | `sim/team-validator.ts` | legalidad de equipos |
| `PSStateMod.State` | `sim/state.ts` | guardar/cargar un combate a mitad |
| `PSTeamsMod.Teams` | `sim/teams.ts` | importar/exportar/empaquetar equipos y generarlos al azar |
| `PSRandomPlayerAI` | `sim/tools/random-player-ai.ts` | IA de los bots |

---

## 6. Capa 4: cómo se ejecuta un combate

### 6.1 Arranque

```gdscript
var r := PSBattleRunner.new()
r.update.connect(func(lines): …)              # líneas nuevas del log
r.request.connect(func(side, req): …)         # el motor pide una elección a un humano
r.start("gen9customgame", "1,2,3,4",          # formato y seed
	{"p1": texto_showdown_o_empaquetado, "p2": ""},   # "" = equipo aleatorio
	{"p1": "Tú", "p2": "IA"})
r.set_bot("p2", "5,6,7,8", 0.3, true)         # p2 lo juega la IA (30 % de uso de mecánicas)
r.run()                                       # avanza hasta que haga falta una elección humana
r.choose("p1", "move 1 terastallize")         # elección del humano
```

`PSBattleRunner` es el equivalente síncrono de `getPlayerStreams` de Showdown: escribe en un
`PSBattleStream` las mismas órdenes de texto que Showdown recibe por su stream
(`>start {...}`, `>player p1 {...}`, `>p1 move 1`). Las elecciones de los bots se encolan
para que el combate no se reprocese a sí mismo mientras emite.

### 6.2 El bucle de un turno

```
>start / >player          PSBattle.new(format) → setPlayer() → start()
        │                  (team preview si el formato lo tiene)
        ▼
makeRequest("move")       cada lado recibe |request|{active:[…], side:{…}}
        │                  con los movimientos y las mecánicas disponibles
        ▼
>p1 move 2 mega, move 1 2  PSSide.choose() → chooseMove()/chooseSwitch() valida la elección
        │
        ▼ (cuando todos los lados han elegido)
commitChoices()           PSBattleQueue.addChoice() → resolveAction() → sort()
        │                  (orden: equipo, inicio, cambios, mega 104, dynamax 105,
        │                   tera 106, movimientos por prioridad y velocidad, residual 300)
        ▼
go() → runAction(action)   para cada acción de la cola:
        │                   "switch" → actions.switchIn()
        │                   "move"   → actions.runMove() → useMove() → trySpreadMoveHit()
        │                              → hitStepMoveHitLoop() → getDamage() → spreadDamage()
        │                              → secondaries() …
        │                   "megaEvo"/"runDynamax"/"terastallize" → ver sección 7
        ▼
residual → nextTurn()     efectos de final de turno (clima, quemadura, Leftovers…)
        │                  y una nueva petición
        ▼
checkWin()                |win|… al quedarse un lado sin Pokémon
```

### 6.3 El sistema de eventos

Todo lo que modifica un combate pasa por eventos, igual que en Showdown:

- `battle.runEvent("BasePower", source, target, move, basePower)` reúne **todos** los
  manejadores `onBasePower` relevantes: la habilidad y el objeto del atacante, sus volátiles,
  las condiciones de lado y de campo, el clima, los efectos `onFoe…`/`onAlly…`/`onAny…`
  del resto de Pokémon… (`findEventHandlers`).
- Los ordena por `order`, `priority` y `subOrder` (las claves `on<Evento>Priority`,
  `on<Evento>Order` y `on<Evento>SubOrder` de los datos, que en el resource son
  `event_priorities`) y por velocidad (`speedSort`).
- Los llama en cadena: lo que devuelve uno es el valor que recibe el siguiente.
- `battle.singleEvent("Start", effect, …)` llama al manejador de **un** solo efecto.

Dentro de un manejador, `battle.effect` es el efecto dueño y `battle.effectState` su estado.

### 6.4 Protocolo de salida

El log es el protocolo de Showdown, línea a línea (`|switch|`, `|move|`, `|-damage|`,
`|-terastallize|`, `|turn|`, `|win|`…). `PSBattleRunner.omniscient()` resuelve los bloques
`|split|` (información privada) para tener la vista completa. Las herramientas de Nova
(`BattleSimTool`) solo interpretan este texto para dibujar el estado: **la UI no toca el motor**.

### 6.5 Herramientas que lo usan

Battle Test, Battle Sim y Battle Lab están ocultas en la barra de Nova (`visible = false` en su
`ToolData` de `main/Tool/Tool.tscn`), pero siguen funcionando. Para volver a verlas, pon
`visible = true` en el inspector, o abre su escena con F6.

- **Battle Sim** (`main/Tool/battle_sim/`): reproduce un combate con velocidad ajustable;
  cada lado es un bot o el usuario, y el usuario tiene botones para movimientos, objetivos,
  cambios y mecánicas.
- **Battle Lab** (`main/Tool/battle_lab/`): constructor de equipos (aleatorio o propio;
  importar/exportar, `.tres`, validar) y un Battle Sim incrustado para jugar contra la IA en
  individual o dobles.

---

## 7. Cómo están implementadas las mecánicas

Las cinco mecánicas son las de Showdown, sin cambios. El patrón es siempre el mismo:

1. **Disponibilidad**: al empezar, cada `PSPokemon` calcula si puede usarla (`canMegaEvo`,
   `canUltraBurst`, `canTerastallize`; `canGigantamax` sale de la especie y del set).
2. **Petición**: `PSPokemon.getMoveRequestData()` las incluye en el `|request|`
   (`canMegaEvo`, `canMegaEvoX/Y`, `canUltraBurst`, `canZMove`, `canDynamax` + `maxMoves`,
   `canTerastallize`).
3. **Elección**: el jugador añade una palabra a la orden: `move 1 mega`, `move 1 megax`,
   `move 1 ultra`, `move 1 zmove`, `move 1 dynamax`, `move 1 terastallize`.
   `PSSide.chooseMove()` la valida: que esté disponible y que el lado no la haya usado ya.
4. **Cola**: `PSBattleQueue.resolveAction()` inserta una acción propia **antes** de los
   movimientos del turno, con su orden: `megaEvo` 104 → `runDynamax` 105 → `terastallize` 106.
5. **Ejecución**: `PSBattle.runAction()` llama al método de `PSBattleActions`.
6. **Una vez por combate**: al usarla se desactiva en todo el equipo
   (`ally.canMegaEvo = false`, `side.zMoveUsed = true`, `side.dynamaxUsed = true`,
   `ally.canTerastallize = JS.NULL`).

### 7.1 Megaevolución (Gen 6-7 y formatos que la permiten)

- **Disponible** (`PSBattleActions.canMegaEvo`): el objeto tiene `megaStone` y su entrada
  para la especie da la forma Mega (`Charizardite X` → `Charizard-Mega-X`). Excepción:
  Rayquaza, por movimiento (`requiredMove: Dragon Ascent`). Las piedras dobles dan
  `canMegaEvoX/Y`.
- **Ejecución** (`runMegaEvo`): `pokemon.formeChange(forma_mega, objeto, true)` (cambio
  permanente: nuevos stats, tipos y habilidad) → log `|detailschange|` y `|-mega|`
  → evento `AfterMega`.
- Las Regresiones Primigenias (Groudon/Kyogre) no se eligen: las aplica el objeto
  (Red Orb / Blue Orb) al entrar, desde su script en `dex/items/`.
- **Datos**: `BattleItem.mega_stone` y las formas `-Mega` en `data/dex/species/`.

### 7.2 Ultraexplosión (Gen 7)

- **Disponible** (`canUltraBurst`): Necrozma-Dawn-Wings o Necrozma-Dusk-Mane con
  `Ultranecrozium Z` → `Necrozma-Ultra`.
- **Ejecución**: va por la misma acción que la Mega (`runMegaEvo` usa `canUltraBurst` si no
  hay `canMegaEvo`) → log `|-burst|`.

### 7.3 Movimientos Z (Gen 7)

- **Disponible** (`canZMove` → `getZMove(move, pokemon)` para cada movimiento):
  - Cristal Z genérico (`zMoveType`): un movimiento de ese tipo se convierte en el Z de su
    tipo (`Z_MOVES["Electric"]` = `Gigavolt Havoc`); si es de estado, se usa con su efecto Z
    (`zMove.effect` / `zMove.boost`).
  - Cristal Z exclusivo (`zMoveFrom` + `itemUser`): un movimiento concreto de una especie
    concreta (Pikanium Z: Volt Tackle → Catastropika).
- **Ejecución**: la acción de movimiento lleva `zmove`; `runMove` usa
  `getActiveZMove()` (potencia `move.zMove.basePower`, que se calcula a partir de la
  potencia base en `PSDataMove`) y `runZPower()` aplica el efecto Z de los de estado
  → log `|-zpower|`.
- **Datos**: `BattleMove.z_move_power`, `z_move_effect`, `z_move_boosts`;
  `BattleItem.z_move`, `z_move_type`, `z_move_from`, `item_user`.

### 7.4 Dinamax y Gigamax (Gen 8)

- **Disponible** (`PSPokemon.getDynamaxRequest`): el lado no ha dinamaxizado
  (`side.canDynamaxNow()`), el Pokémon no es Mega/Primigenio/Ultra, no lleva cristal Z y la
  especie no tiene `cannotDynamax`. La petición lleva `maxMoves`, el movimiento Max de cada
  movimiento (`getMaxMove`): el del tipo (`MAX_MOVES["Fire"]` = `Max Flare`), `Max Guard`
  para los de estado, o el **G-Max** si el set tiene `gigantamax` y la especie
  `canGigantamax` del mismo tipo.
- **Ejecución**: acción `runDynamax` → `pokemon.addVolatile("dynamax")`. Todo lo demás está
  en la **condición** `dynamax` (`data/dex/conditions/dynamax.tres` +
  `addons/nova_battle/dex/conditions/dynamax.gd`):
  - `on_start`: duplica los PS (y la forma Gmax) → `|-start|…|Dynamax`;
  - `on_try_add_volatile`: inmune a flinch, etc.; `on_drag_out`: no se le puede forzar el cambio;
  - `on_source_modify_damage`, `on_before_switch_out`;
  - `on_residual` / `on_end`: tras 3 turnos vuelve a su tamaño → `|-end|…|Dynamax`.
- Mientras dura, todos sus movimientos son Max (`getActiveMaxMove`, potencia
  `maxMove.basePower`); sus efectos secundarios (subir stats, poner clima…) están en los
  scripts de cada Max/G-Max en `dex/moves/`.

### 7.5 Teracristalización (Gen 9)

- **Disponible** (`canTerastallize`): Gen 9, sin cristal Z ni Mega posible → devuelve el
  `teraType` del set.
- **Ejecución** (`terastallize`): `pokemon.terastallized = tipo`, cambia el tipo aparente
  → log `|-terastallize|` → evento `AfterTerastallization`. Incluye los casos especiales
  de Ogerpon (forma Tera), Terapagos (Stellar) y Morpeko.
- **Efecto en combate**: `PSPokemon.getTypes()` devuelve el teratipo; el STAB lo calcula
  `modifyDamage` (STAB de los tipos originales y del teratipo, ×2 si coinciden, potencia
  mínima 60, Tera Stellar).
- **Datos**: `PokemonSet.tera_type` y la línea `Tera Type:` del texto de Showdown.

### 7.6 Qué mecánicas están activas en cada formato

Las decide el formato y su generación (`gen`, reglas del `ruleTable`):
`side.dynamaxUsed = (gen != 8)` desactiva Dinamax fuera de la Gen 8; las reglas
`Dynamax Clause`, `Terastal Clause`, `Mega Rayquaza Clause`… las quitan; los mods
(`mixandmega`, `champions`…) sustituyen métodos de `PSBattleActions` desde sus `scripts`.

---

## 8. Cómo añadir un movimiento nuevo

Todo se hace en el editor de Godot, en Nova o en un proyecto generado. Sirve igual para una
habilidad (`BattleAbility`, `data/dex/abilities/`), un objeto (`BattleItem`, `data/dex/items/`)
o una condición (`BattleCondition`, `data/dex/conditions/`).

### Paso 1: el resource de datos

1. En el FileSystem, clic derecho en `res://data/dex/moves/` → **Create New → Resource…** →
   `BattleMove`. Nómbralo con el id: minúsculas, solo letras y números (`thunderlance.tres`).
2. Rellena en el inspector:

| Campo | Ejemplo | Notas |
|---|---|---|
| `id` | `thunderlance` | igual que el nombre del archivo (si se deja vacío se usa el archivo) |
| `name` | `Thunder Lance` | nombre visible; es el que se escribe en los equipos |
| `num` | `3000` | número único; para movimientos propios usa uno alto (≥ 2000) |
| `gen` | `9` | generación desde la que existe (si es 0 se deduce de `num`) |
| `type` | `electric.tres` | arrastra el tipo desde `data/dex/types/` |
| `category` | `Special` | `Physical`, `Special` o `Status` |
| `base_power`, `accuracy`, `pp`, `priority` | `90`, `100`, `10`, `0` | `always_hits` = no puede fallar |
| `target` | `normal` | `normal`, `self`, `allAdjacentFoes`, `allySide`… (los de Showdown) |
| `flags` | `protect`, `mirror`, `contact`… | banderas de Showdown (`contact`, `sound`, `punch`, `bite`…) |

3. Efectos **sin código**, solo con datos:
   - `secondaries`: añade un `BattleSecondary` (p. ej. `chance = 30`, `status = "par"`, o
     `boosts`, `volatile_status = "flinch"`, `self_boosts`);
   - `boosts`: cambios de stats al objetivo (movimientos de estado);
   - `self_boost`, `drain` (`[1, 2]` = recupera la mitad), `recoil`, `heal`, `multihit`
     (`[2, 5]`), `self_switch`, `force_switch`;
   - `status`, `volatile_status`, `side_condition`, `weather`, `terrain`, `pseudo_weather`:
     el efecto que aplica (ids de condiciones existentes);
   - `effects`: componentes `BattleEffect` (sección 3.4).

Con esto ya funciona en combate: el motor aplica daño, precisión, secundarios, etc. con la
lógica general de Showdown.

### Paso 2 (opcional): lógica propia con un script

Si el movimiento hace algo que los datos no cubren:

1. Selecciona el `.tres` → en el inspector, en `script`, **Extend Script** (o crea
   `addons/nova_battle/dex/moves/thunderlance.gd`, o el script en la carpeta del proyecto
   que prefieras) con `extends BattleMove`.
2. Escribe los manejadores con los nombres de evento de Showdown en snake_case:

```gdscript
extends BattleMove

## Potencia doble si el objetivo está paralizado.
func base_power_callback(battle, pokemon = null, target = null, move = null):
	if target.status == "par":
		return JS.getp(move, "basePower") * 2
	return JS.getp(move, "basePower")

## Al acertar, sube la Velocidad del usuario.
func on_hit(battle, target = null, source = null, move = null):
	battle.boost({"spe": 1}, source)

## Falla si el usuario no tiene objeto (bloquear sin mensaje = BattleEvents.NULL).
func on_try(battle, source = null, target = null, move = null):
	if not JS.truthy(source.item):
		battle.add("-fail", source)
		return BattleEvents.NULL
```

- Si el movimiento crea un volátil propio (como Substitute o Leech Seed), rellena
  `volatile_status = "thunderlance"`, crea un `BattleCondition` en `condition` y escribe sus
  manejadores con el prefijo `condition__`: `condition__on_start`, `condition__on_residual`…
- Para orden/prioridad de un manejador (p. ej. `onResidualOrder`), añade la clave a
  `event_priorities`.
- Los movimientos parecidos de Showdown son la mejor referencia: busca en
  `addons/nova_battle/dex/moves/` uno que haga algo similar (`acrobatics.gd`,
  `substitute.gd`, `knockoff.gd`…). La API del motor (`battle.damage`, `battle.heal`,
  `battle.boost`, `battle.add`, `pokemon.addVolatile`, `battle.randomChance`…) tiene los
  mismos nombres que en Showdown; está resumida en `effects/battle_effect.gd`.

### Paso 3: que una especie lo aprenda

- En formatos sin validación (`genNcustomgame`, el Battle Lab y el Battle Sim con equipos
  propios) **basta con escribirlo en el set**: `- Thunder Lance`.
- Para formatos con reglas (OU, VGC…) el validador exige que se pueda aprender: en el
  `.tres` de la especie, añade a `learnset` la clave `thunderlance` con fuentes de
  Showdown, p. ej. `["9M"]` (MT de Gen 9), `["9L30"]` (nivel 30) o `["9E"]` (huevo).

### Paso 4: probarlo

En el **Battle Lab** (pestaña de Nova), pon el movimiento a un Pokémon de tu equipo
(aparece en el buscador de movimientos; si la especie no lo aprende, en gris) y juega
contra la IA. En el registro verás `|move|…|Thunder Lance|…` y sus efectos. Desde código:

```gdscript
var r := PSBattleRunner.new()
r.start("gen9customgame", "1,2,3,4",
	{"p1": "Pikachu\nAbility: Static\n- Thunder Lance\n", "p2": "Snorlax\n- Rest\n"})
r.set_bot("p1", "1,1,1,1"); r.set_bot("p2", "2,2,2,2")
r.run()
print("\n".join(PackedStringArray(r.get_log())))
```

Esta receta está comprobada: un movimiento creado así, con `base_power_callback`, `on_hit`
y un secundario de parálisis, se usa en combate y aplica los tres efectos.

### Cosas a tener en cuenta

- **Los datos se leen una vez por ejecución.** `PSDexBridge` construye las tablas al primer
  combate; un movimiento creado mientras el juego corre no se ve hasta reiniciar.
- **No edites los archivos GENERADOS** de `addons/nova_battle/sim/ps/`. Los `.tres` y los
  scripts de `dex/` de Showdown sí se pueden modificar en un proyecto, pero en Nova se
  sobrescriben al regenerar el Dex desde Showdown (`tools/battle/build_dex.gd`); las
  entradas propias (ids que Showdown no tiene) no se tocan.
- **Mods y otras generaciones**: un movimiento nuevo vive en el mod base (Gen 9). Los
  formatos de otras generaciones lo heredan, salvo que su mod lo marque como no existente.
- **Equipos aleatorios**: los generadores de random battles usan sus propios sets
  (`addons/nova_battle/data/showdown/data/random-battles/`) y no elegirán el movimiento
  nuevo salvo que se añada ahí.

---

## 9. Mantenimiento (solo en Nova, requiere Node)

| Tarea | Comando |
|---|---|
| Exportar datos de Showdown | `node tools/battle/export_data.js` |
| Regenerar los `.tres` del Dex | `godot --headless --editor --path . --script res://tools/battle/build_dex.gd` |
| Volver a transpilar Showdown | `cd tools/battle/transpiler && npm install && node ts2gd.js` |
| Comprobar que todo compila | `godot --headless --path . --script res://tools/battle/transpiler/check_scripts.gd` |
| Regenerar fixtures de prueba | `node tools/battle/gen_battle_fixtures.js` (y los demás `gen_*_fixtures.js`) |
| Regenerar plantillas de proyecto | `godot --headless --editor --path . --script res://tools/battle/build_template.gd` |
| Todas las pruebas | `tests/run_all.sh` |

Pruebas principales: `test_battle_native` (586 combates idénticos a Showdown, 222 de ellos
uno por cada megapiedra, cristal Z, forma Gigamax, teratipo…), `test_battle_dex_full` (el
Dex entero de los 50 mods, campo a campo), `test_battle_species` (todas las especies y formas
en combate),
`test_battle_mechanics` (las 5 mecánicas en individual y dobles), `test_battle_validator`,
`test_battle_state`, `test_battle_dex_mods`, `test_battle_resources` y `test_battle_lab`.
