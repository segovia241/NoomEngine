# Llevar el sistema de combate a otro proyecto, recortarlo o refactorizarlo

Instrucciones para quien (persona u otra IA) tenga que sacar el sistema de combate de Nova a otro
proyecto de Godot, mejorarlo o rehacerlo más limpio. El objetivo de referencia es un proyecto que
solo necesite **combates individuales, combates dobles y todas las mecánicas** (Megaevolución,
Regresión Primigenia, Movimientos Z, Ultraexplosión, Dinamax, Gigamax y Teracristalización), sin
el resto de formatos de Pokémon Showdown.

Antes de tocar nada, léete también:
- `docs/BATTLE_PORT.md`: cómo se hizo el port, el transpilador y las pruebas diferenciales.
- `docs/BATTLE_SIMULATOR.md`: arquitectura, eventos, cómo añadir movimientos o habilidades.
- `docs/BATTLE_MECHANICS.md`: las mecánicas especiales y su presentación.

## 1. Qué es el sistema (capas)

El sistema tiene cinco capas. Solo las tres primeras son "el simulador"; las otras dos son de Nova.

| Capa | Dónde | Qué es | ¿Se lleva? |
|---|---|---|---|
| 0. Runtime JS | `addons/nova_battle/sim/js/` | `JS`, `JSMap`, `JSSet`, `JSRegExp`, `JSFunction`, `PSObject`: semántica de JavaScript en GDScript (veracidad, `undefined`/`null`, igualdad, closures). | Sí, siempre: el código generado depende de ella. |
| 1. Motor | `addons/nova_battle/sim/ps/` (GENERADO) y `sim/hand/` (a mano) | Showdown transpilado: `PSBattle`, `PSPokemon`, `PSSide`, `PSField`, `PSBattleActions`, `PSBattleQueue`, Dex, formatos, mods, validador, estado, IA bot. A mano: PRNG, utilidades, `PSBattleStream`, `PSBattleRunner`, puente con los datos. | Sí. |
| 2. Datos | `data/dex/` (`.tres`), `addons/nova_battle/data/` (clases), `addons/nova_battle/dex/` (GENERADO: callbacks por entrada), `addons/nova_battle/effects/` | Pokédex, movimientos, habilidades, objetos, condiciones, tipos y naturalezas como Resources de Godot, con el código de cada efecto. | Sí. |
| 3. Escenario | `addons/nova_battle/stage/` | Escenario 3D de B2W2: cámara, sprites animados, sombras, animaciones de ataques y partículas. Usa assets fuera del addon (`res://graphics/...`, `res://data/battle/...`, `res://audio/...`). | Opcional. |
| 4. Juego | `_templates/project_base/scripts/battle/` (`battle_scene.gd` y compañía) y `addons/nova_rpg/game/` (`PartyPokemon`, `BattleBagBridge`, `MecanicasCombate`) | Interfaz de B2W2, menús, mochila, Poké Balls, experiencia, evolución y textos en español. Depende de `PlayerData`, `NovaScript`, `PartyScreen`, etc. | No tal cual: hay que reescribirla para el otro juego (sección 6). |

Las capas 0, 1 y 2 **no dependen de nada de Nova**: ningún script de `sim/`, `data/`, `effects/` o
`dex/` usa clases del escenario, del juego ni de NovaTest. Se pueden copiar solas.

Herramientas y pruebas (solo para desarrollo, no se llevan al juego):
- `tools/battle/transpiler/ts2gd.js`: el transpilador TypeScript → GDScript, más `overrides/` (7 métodos escritos a mano).
- `tools/battle/export_data.js`, `build_dex.gd`, `dex_builder.gd`, `build_dex_index.gd`: datos de Showdown → `.tres`.
- `tools/battle/gen_*_fixtures.js`: generan combates de referencia con Showdown real (Node).
- `tests/test_battle_*.gd` y `tests/fixtures/`: las pruebas diferenciales.

## 2. Reglas que no se pueden saltar

1. **Showdown es la fuente de verdad.** El motor reproduce el log de Showdown línea a línea
   (586 combates en `tests/fixtures/battles`). Cualquier cambio en las capas 0-2 se acepta solo
   si `test_battle_native` sigue dando todos los combates idénticos.
2. **No se edita a mano el código generado.** Los archivos de `sim/ps/` y `dex/` dicen
   `GENERADO por ts2gd.js`. Se cambian modificando el transpilador, sus `overrides/` o la copia
   de Showdown, y regenerando. Una edición a mano se pierde en la siguiente regeneración.
   Si un refactor abandona el transpilador (sección 5, opción C), esta regla pasa a ser: ya no
   se regenera nunca y las pruebas diferenciales son la única garantía.
3. **Versión de Showdown fija.** Todo está generado desde `pokemon-showdown` en el commit
   `965a535` (10-11-2026), que es el que hay al lado del repositorio. Para actualizar Showdown hay
   que regenerar a la vez el motor, los datos y los fixtures (sección 7).
4. **Determinismo.** `PSPRNG`/`BattlePRNG` replican bit a bit el generador de Showdown. La misma
   semilla y las mismas elecciones dan el mismo combate. No se puede cambiar por `randi()` ni
   por `RandomNumberGenerator`.
5. **El protocolo de texto es el contrato.** El motor emite líneas como `|move|p1a: Pikachu|Thunderbolt|p2a: Gyarados`
   y `|-damage|p2a: Gyarados|0 fnt` (`../pokemon-showdown/sim/SIM-PROTOCOL.md`), y recibe elecciones como
   `>p1 move 1 terastallize`. La presentación solo habla con el motor por ahí. Mantenerlo
   permite comparar con Showdown y cambiar la interfaz sin tocar el motor.
6. **Godot 4.5 o superior** (Nova usa 4.7): el puente de datos usa funciones con argumentos
   variables (`func run(this_arg, ...args: Array)`).

## 3. Opción A: llevarlo tal cual (lo más rápido y seguro)

Para tener en otro proyecto exactamente el mismo motor, con todos los formatos.

### Qué copiar

```
addons/nova_battle/sim/            (runtime JS + motor)
addons/nova_battle/data/           (clases de los Resources + JSON de Showdown en data/showdown/)
addons/nova_battle/effects/
addons/nova_battle/dex/            (callbacks generados)
addons/nova_battle/battle_warmup.gd
data/dex/                          (los .tres y data/dex/index.res)
addons/nova_battle/stage/          (solo si quieres el escenario 3D de B2W2, con sus assets)
```

Copia también los `.gd.uid`. Las rutas son fijas (`res://data/dex`, `res://addons/nova_battle/...`):
deja los archivos en la misma ruta, o cambia esas constantes en `sim/hand/ps_dex_bridge.gd`,
`data/battle_dex.gd`, `battle_warmup.gd` y los `overrides/PSDexMod.*.gd`, y regenera.

### Pasos

1. Copia las carpetas anteriores al otro proyecto.
2. Registra las clases: `godot --headless --editor --path <proyecto> --quit`. Sin esto, Godot no
   conoce `PSBattle`, `PSBattleRunner`, etc., y el registro de módulos (`PSRequireRegistry`, que
   carga por nombre de clase) falla.
3. Comprueba que compila: copia `tools/battle/transpiler/check_scripts.gd` y ejecútalo.
4. Prueba de humo con el ejemplo de abajo (un combate de bots hasta el final).
5. Copia también `tests/test_battle_native.*` y, como mínimo, los fixtures
   `tests/fixtures/battles/singles_*`, `doubles_*` y `mech_*`, y ejecútalo. Si da todos
   idénticos, el port ha llegado entero.

### Uso mínimo

```gdscript
var r := PSBattleRunner.new()
r.update.connect(func(lines: PackedStringArray) -> void: for l in lines: print(l))
r.request.connect(func(side: String, rq: Variant) -> void: pending = rq)   # petición para el humano
r.choice_error.connect(func(side: String, msg: String) -> void: push_warning(msg))
# Equipos: texto de exportación de Showdown, equipo empaquetado o "" (aleatorio del formato).
r.start("gen9customgame", "1,2,3,4", {"p1": texto_equipo_jugador, "p2": texto_equipo_rival})
r.set_bot("p2", "5,6,7,8")   # la IA de Showdown (aleatoria) para el rival
r.run()                      # avanza hasta que haga falta una elección de p1
r.choose("p1", "move 1")     # o "switch 3", "move 2 mega", "move 1 terastallize", "move 3 dynamax"...
```

- **Individuales:** `gen9customgame`. **Dobles:** `gen9doublescustomgame` (en dobles, una
  elección por puesto separada por comas, con el objetivo: `move 1 2, move 3 -1`).
- La petición (`request`) es el JSON de Showdown: `active` (movimientos y si puede usar cada
  mecánica: `canMegaEvo`, `canZMove`, `canDynamax`, `canTerastallize`, `canUltraBurst`),
  `side.pokemon` (el equipo), `forceSwitch`, `wait`, `teamPreview`.
- El log que interesa a la interfaz es el omnisciente (`PSBattleRunner.omniscient`).
- La primera vez que se usa, el motor tarda unos 2 s en compilar y cargar datos. Después cada
  combate se prepara en unos 0,25 s. `BattleWarmup.start()` hace esa carga en un hilo durante una
  pantalla que espera (la de título).
- Las mecánicas por generación son las de Showdown: Tera solo en gen 9 y Dinamax solo en gen 8.
  Nova permite Dinamax en gen 9 sustituyendo `canDynamaxNow` del lado del jugador
  (`battle_scene.gd`, `_mecanicas_en_el_sim`). Mega, Z y Ultraexplosión funcionan en gen 9 si el
  Pokémon lleva su objeto.

## 4. Opción B: versión recortada (individuales, dobles y mecánicas)

Para un proyecto que solo quiere eso, sobra la mayor parte del tamaño: `sim/ps` pesa 24 MB y
muchos de sus 343 scripts son generadores de equipos aleatorios, formatos raros y mods.

### Qué se queda y qué sobra

| Pieza | Para individuales, dobles y mecánicas | Notas |
|---|---|---|
| `sim/js/` | Se queda | Imprescindible. |
| Núcleo (`battle`, `battle_actions`, `battle_queue`, `pokemon`, `side`, `field`, `dex*`, `teams`) | Se queda | `teams` hace falta para importar y empaquetar equipos. |
| `sim/hand/` | Se queda | `PSBattleRunner` llama a `Teams.generate` cuando un equipo va vacío: quita esa rama si no hay equipos aleatorios. |
| Datos base de gen 9 (`data/dex`, `addons/nova_battle/dex`) | Se quedan enteros | Incluyen megapiedras, cristales Z y formas Gigamax: no se recortan por mecánica. |
| `config/formats.ts` → `PSFormatsList` | Se recorta | Basta con `gen9customgame` y `gen9doublescustomgame` (y las reglas que usen). |
| `data/rulesets.ts` → `PSRulesets` | Se queda | Las reglas de los formatos (cláusulas, `Standard`...). |
| Mods `gen1`…`gen8` | Opcional | Solo si quieres combates con las reglas de cada generación (Mega con las reglas de gen 7, Dinamax con las de gen 8). Con gen 9 y las mecánicas activadas a mano (como Nova) no hacen falta. |
| Resto de mods (`gen9ssb`, `afd`, `champions`, `mixandmega`...) | Sobra | |
| Generadores de equipos aleatorios (`random_*`, `mod_random_battles_*`) | Sobra | Salvo que el juego quiera equipos aleatorios (Nova los usa para salvajes sin equipo definido). |
| `PSTeamValidator` | Opcional | Útil en un editor de equipos; en el juego, no. |
| `PSStateMod` (guardar a mitad de combate) | Opcional | Solo si el juego guarda dentro del combate. |
| `PSRandomPlayerAI` / `PSMechBot` | Se queda hasta tener otra IA | Es la única IA que hay (elige al azar). |
| `stage/` | Opcional | Presentación de B2W2. |

### Cómo recortar (sin romper la fidelidad)

**No borres archivos a mano de `sim/ps/`.** El código generado está enlazado por nombre de
clase (`PSRequireRegistry`, `PSModsRegistry`, `PSFormatsList`), y borrar un archivo deja
referencias colgando que solo fallan en ejecución. Recorta en el transpilador y regenera:

1. En `tools/battle/transpiler/ts2gd.js`:
   - `SIM_FILES`: quita los `data/random-battles/*/teams.ts`, `data/mods/*/random-teams.ts` y,
     si no los quieres, `sim/team-validator.ts` y `sim/state.ts`.
   - `MODS`: en lugar de leer todos los de `data/mods`, una lista fija (vacía, o `gen1`…`gen8`).
   - `MODULE_DATA_FILES['config/formats.ts']`: filtra la lista de formatos a los que uses.
     `dex_formats.gd` ya salta los formatos cuyo mod no esté portado, pero es más limpio no generarlos.
2. Regenera (sección 7) y compila (`check_scripts.gd`).
3. Quita de `PSBattleRunner.start` la generación de equipos aleatorios si ya no existe.
4. Pasa las pruebas diferenciales **solo** con los fixtures que siguen teniendo sentido:
   `singles_*` (40), `doubles_*` (40), `mech_*` (222: cada megapiedra, Primigenio, cristal Z,
   Ultraexplosión, Gigamax y teratipo) y, si conservas los mods, `gen1_*`…`gen8doubles_*`. Los
   `fmt_*` son de formatos que ya no existen y se borran. `test_battle_native` acepta un filtro:
   `godot --headless --path . res://tests/test_battle_native.tscn -- mech_`.
5. Los fixtures de `singles_*` y `doubles_*` usan equipos aleatorios de Showdown, pero ya van
   empaquetados en su `inputLog`, así que siguen sirviendo aunque el motor recortado no sepa
   generarlos.

### La exportación ya montada (`export/combate/`)

Todo lo anterior, más la fachada de la opción C (paso 1), está automatizado:

```
python3 tools/battle/exportar_combate.py [--out export/combate] [--raiz res://combate]
```

- **Motor y callbacks:** `node tools/battle/transpiler/ts2gd.js --perfil exportar --out <carpeta> --raiz <res://...>`.
  Genera solo los dos formatos, sin mods, sin generadores de equipos, sin validador y sin `state.ts`
  (también quita los `toJSON` que lo usan). Cambia las rutas `res://` de Nova por las de la exportación.
  Sin `--perfil`, la salida de Nova no cambia.
- **Combates de referencia:** `node tools/battle/gen_mech_fixtures.js --gen9 1 --out <carpeta>`.
  Genera las mismas mecánicas que los `mech_*` de Nova, pero en `gen9customgame` y
  `gen9doublescustomgame`, porque los de Nova son de gen 7, gen 8 y Champions. Usa la regla `+Past`
  (Mega Rayquaza) y el Dinamax permitido en gen 9, como hace la fachada.
- **Fuentes de lo escrito a mano para la exportación:** `tools/battle/exportar/` (con `.gdignore`):
  - `engine/`: la fachada, en inglés y sin comentarios.
  - `tests/`: pruebas y rendimiento.
  - `example/`: el ejemplo.
  - `build/`: el índice del Dex y el manifiesto.
  - `RENDIMIENTO.md`.
- **Índice y manifiesto:** el script importa la carpeta en un proyecto de paso
  (`~/.cache/nova_pruebas/combate_exportacion_paso`), compila todos los scripts, genera
  `dex_data/index.res` con las rutas definitivas y escribe `MANIFIESTO.md`.
- **Para que Nova no la importe:** `export/` lleva `.gdignore`, porque la copia tiene los mismos
  `class_name` que `addons/nova_battle`.

Qué hay dentro, rutas, clases y qué se quitó: `export/combate/MANIFIESTO.md`. Medidas:
`export/combate/RENDIMIENTO.md`.

## 5. Opción C: refactorizar (para una IA que lo rehaga más limpio)

El código generado es correcto pero no es GDScript idiomático: va lleno de `JS.getp`,
`JS.truthy`, `JS.to_num`, listas "encajonadas" (`[valor]`) para emular closures, comprobaciones
`_dyn` para que los mods sustituyan métodos, etc. Es lento de leer y algo más lento de ejecutar.

### Estrategia recomendada (de menos a más riesgo)

1. **Fachada primero.** Antes de tocar el motor, define la API que el juego verá y haz que todo
   pase por ella:
   ```
   BattleEngine   start(format, teams, seed) / choose(side, choice) / señales update, request, ended
   BattleRequest  envoltorio tipado del JSON de petición (movimientos, mecánicas disponibles, cambios)
   BattleEvent    una línea del protocolo ya separada (tipo, actor, argumentos, [from]/[of])
   BattleAI       interfaz de IA: recibe la petición y devuelve la elección
   ```
   Con eso el resto del juego deja de depender de `PSBattleRunner`, `JS` o el formato interno,
   y el motor se puede cambiar por debajo sin tocar la interfaz.
2. **Recortar** (opción B) dentro del transpilador. Menos código que refactorizar.
3. **Mejorar el transpilador, no la salida.** Casi todo lo feo del código generado (accesos
   dinámicos, conversiones numéricas, `_dyn`) se puede reducir enseñando al transpilador más
   tipos: si sabe que un receptor es una clase concreta, emite acceso directo. Así la mejora
   sobrevive a las regeneraciones y se puede actualizar Showdown.
4. **Reescritura a mano, por módulos**, solo si se decide abandonar el transpilador:
   - Orden: datos y Dex → `Field` → `Side` → `Pokemon` → `BattleQueue` → `BattleActions`
     (daño, uso de movimientos) → `Battle` (eventos, turnos). Cada módulo con las mismas
     funciones públicas que el generado, para poder cambiar uno solo cada vez.
   - Después de cada módulo, `test_battle_native` con todos los fixtures que se conserven. Si
     un solo combate cambia una línea, el módulo está mal.
   - Mantén el sistema de eventos de Showdown (`runEvent`, `singleEvent`, prioridades,
     `onResidualOrder`...). Todos los movimientos, habilidades y objetos dependen de él, y su
     orden exacto decide el resultado.
   - Mantén el orden de las claves de los datos (`key_order` en `BattleDexSchema`): Showdown
     depende de él (por ejemplo, el orden de las subidas de Rompecoraza).
   - Traslada las sutilezas de JS que el runtime resuelve hoy (`docs/BATTLE_PORT.md`, «Puntos
     clave del runtime»): arrays y diccionarios vacíos son verdaderos, `undefined` frente a
     `null`, `int == bool` (en GDScript da error), truncado `>>> 0` en la fórmula de daño,
     closures que reasignan variables, orden de evaluación de `&&`, `||` y `??`.
   - Los callbacks de `addons/nova_battle/dex/` (miles) se pueden dejar generados aunque el
     núcleo se reescriba, mientras se respete la misma firma (`battle` como primer argumento).

### Qué no hacer

- No "simplificar" la fórmula de daño, el orden por velocidad ni los empates: los decide el PRNG
  y cualquier cambio rompe la comparación con Showdown.
- No cambiar el protocolo de salida por señales con datos propios **dentro** del motor. Si se
  quieren eventos tipados, se parsean las líneas en la fachada (`BattleEvent`).
- No mezclar presentación con motor: nada de animaciones, textos o UI en las capas 0-2.
- No borrar las pruebas ni los fixtures para que algo pase.

## 6. La capa del juego: qué tiene que hacer el otro proyecto

`battle_scene.gd` (unas 3.300 líneas) es la referencia de cómo Nova integra el motor. Lo que
hace y que el otro juego tendrá que rehacer a su manera:

- **Equipos:** convierte el equipo de la partida a texto de Showdown
  (`PartyPokemon.to_showdown_set()`) y, al acabar, devuelve PS, estados, PP, experiencia y
  evolución a la partida. Showdown no sabe nada de experiencia, captura ni evolución.
- **Peticiones y elecciones:** lee `request` y monta los menús (luchar, mochila, Pokémon, huir;
  mecánicas disponibles por Pokémon; en dobles y triples, una elección por puesto y el objetivo).
- **Mochila y Poké Balls:** `BattleBagBridge` (`addons/nova_rpg/game/`) usa objetos y lanza
  Balls, cosas que Showdown no tiene en sus combates.
- **Mecánicas permitidas:** `MecanicasCombate` decide qué mecánicas puede usar el jugador
  (objeto clave, zona, flags) y `_mecanicas_en_el_sim` lo aplica al motor.
- **Textos y animaciones:** traduce cada línea del log en mensajes y animaciones de B2W2.
- **IA del rival:** `set_bot("p2", ...)` con la IA aleatoria de Showdown.

### Lo que está incompleto (para no copiar huecos sin saberlo)

- **Textos del log.** Muchas líneas del protocolo no producen mensaje en `battle_scene.gd`:
  `-sidestart`/`-sideend` (Reflejo, Pantalla Luz, Trampa Rocas...), `-fieldend`, `-item`,
  `-endability`, `-transform`, `-prepare`, `-mustrecharge`, `-hitcount`, `-clearboost` y
  demás cambios de subidas, `-cureteam`, `-ohko`, `-notarget`, `-nothing`, `-block`, `-hint`,
  `-message`, `-zbroken`, `-center`, `-combine`, `-waiting`, `swap`, `replace`, y la mayoría de
  `-start`/`-end`/`-activate`. Showdown guarda esos textos en `data/text/` (con `sim/dex-text.ts`),
  que **no** se transpiló: Nova usa sus propios `data/text/abilities_es.json` y `moves_es.json`.
  Un proyecto nuevo debería escribir la tabla completa de mensajes línea → texto desde el principio.
- **IA.** Solo la aleatoria de Showdown. No hay IA de entrenadores como la de B2W2.
- **Comandos del flujo.** `PSBattleStream` no implementa `chat`, `eval`, `editbattle`,
  `requestlog`, `requestexport`, `requestteam`, `show-openteamsheets` ni `version`.
- **Combates rotatorios** de B2W2: Showdown no los tiene. Los triples sí.

## 7. Mejorar el sistema dentro de Nova

- **Añadir o cambiar un movimiento, habilidad u objeto propio:** `docs/BATTLE_SIMULATOR.md`
  (un `.tres` en `data/dex/<tabla>/`, con script propio o componentes de `effects/common/`).
- **Arreglar algo del motor:** no en `sim/ps/`. Busca la causa en Showdown; si Nova necesita
  otro comportamiento, crea un override en `tools/battle/transpiler/overrides/<Clase>.<método>.gd`
  o enseña al transpilador.
- **Regenerar todo** (necesita Node y Showdown compilado al lado del repositorio):
  ```
  cd tools/battle/transpiler && npm install && node ts2gd.js && cd -
  node tools/battle/export_data.js
  tests/godot_limitado.sh --headless --editor --path . --quit
  tests/godot_limitado.sh --headless --editor --path . --script res://tools/battle/build_dex.gd
  tests/godot_limitado.sh --headless --editor --path . --script res://tools/battle/build_template.gd
  ```
- **Fixtures nuevos** (tras actualizar Showdown): `node tools/battle/gen_battle_fixtures.js`,
  `gen_mech_fixtures.js`, y los demás `gen_*_fixtures.js` según lo que cambie.
- **Pruebas del motor** (de dos en dos, con `tests/run_paralelo.sh`): `test_battle_native`,
  `test_battle_resources`, `test_battle_dex_full`, `test_battle_species`; si se toca la escena,
  `test_battle_scene` y `test_battle_mechanics`.

## 8. Lista de comprobación para la IA que haga el traslado

1. Lee este documento, `BATTLE_PORT.md` y `BATTLE_SIMULATOR.md`.
2. Elige la opción: A (tal cual), B (recortado) o C (refactor). Si dudas, B y después C.
3. Copia las capas 0-2 (y la 3 si hace falta) a la misma ruta y registra las clases.
4. Compila con `check_scripts.gd` y juega un combate de bots individual y otro doble.
5. Copia `test_battle_native` con los fixtures `singles_*`, `doubles_*` y `mech_*`, y exige que
   todos den idénticos **antes** de refactorizar nada. Guarda ese resultado como línea base.
6. Escribe la fachada (`BattleEngine` y compañía) y conecta la interfaz del juego solo a ella.
7. Recorta o refactoriza en pasos pequeños. Después de cada paso, las pruebas diferenciales.
8. Escribe la tabla de mensajes del protocolo y la IA del rival, que Nova no tiene completas.
9. Documenta en el proyecto nuevo qué commit de Showdown usa y cómo se regenera.
