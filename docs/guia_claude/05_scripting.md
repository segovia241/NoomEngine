# Scripts .pks: cómo está hecho y cómo seguir

Guía de proceso del sistema de scripts (rama `claude-scripting`). Para usarlo: la introducción,
[`docs/SCRIPTING.md`](../SCRIPTING.md), y la referencia de todo, [`docs/SCRIPTING_REFERENCIA.md`](../SCRIPTING_REFERENCIA.md).
Al añadir un comando o cambiar cómo se resuelve algo, actualiza las dos.

**Qué es:** el lenguaje de [Poryscript](https://github.com/huderlem/poryscript) con extensión
`.pks`, compilado y ejecutado dentro de Godot, sin binarios externos. Funciona en Nova y en cada
proyecto que genera, en Windows y en Linux.

## La idea en 5 líneas

1. **El compilador es Poryscript, portado a GDScript** (`addons/nova_script/compiler/`). Saca
   **el mismo ensamblador `.inc`, letra a letra**, que el binario de Go; una prueba lo compara en
   759 casos.
2. **Del `.inc` sale el programa** (`PksProgram`): instrucciones, etiquetas, textos, movimientos y
   mapscripts. Por eso también funcionan los bloques `raw` con ensamblador de pokeemerald.
3. **Lo ejecuta una VM** (`PksScriptContext`), el `ScriptContext` de pokeemerald hecho tarea del
   mapa (`RpgTask`). Va instrucción a instrucción y espera a mensajes, movimientos y demás.
4. **Los comandos están en un diccionario** (`NovaScript.commands`). Los de pokeemerald están en
   `PksCommands`; el juego registra los suyos con `NovaScript.register_command`.
5. **Un combate saca al juego del mapa.** El script se guarda (`NovaScript.pending`) y se retoma
   al volver (`NovaScript.resume_pending`).

## Archivos

```
addons/nova_script/                     (va en cada proyecto: NovaTemplateSource.SOURCE_ADDON_DIRS)
  compiler/                             port de poryscript (mismos nombres de funciones, en snake_case)
    pks_token.gd      token/token.go        tipos de token (los mismos textos: salen en los errores)
    pks_lexer.gd      lexer/lexer.go        cadenas AUTOSTRING (\n \l \p), STRINGTYPE, raw
    pks_ast.gd        ast/ast.go            nodos como clases internas (el emitter los usa de clave)
    pks_parser.gd     parser/parser.go      errores en `error` ("line N: ..."); textos/movimientos en línea
    pks_font_config.gd parser/formattext.go format() y textReplacements (sin el lint de anchos)
    pks_emitter.gd    emitter/*.go          trozos (chunks), ramas y orden optimizado
    pks_compiler.gd   main.go               PksCompiler.compile(texto, opciones)
  runtime/
    nova_script.gd       NovaScript: fachada estática (cargar, ejecutar, flags/vars, constantes,
                         registros, combates pendientes, clima de script, textos)
    pks_program.gd       PksProgram: .inc -> instrucciones + etiquetas
    pks_script_context.gd PksScriptContext: la VM (RpgTask), movimientos, combates
    pks_commands.gd      PksCommands: los comandos de pokeemerald
    pks_choice_box.gd    caja Sí/No y multichoice
  config/
    command_config.json  de Poryscript (comandos autovar)
    font_config.json     de Poryscript (format() y reemplazos de texto)
    constants.json       tools/script/build_script_config.py (MSGBOX_*, B_OUTCOME_*...)
    movements.json       tools/script/build_script_config.py (walk_left -> MOVEMENT_ACTION_...)
  LICENSE_poryscript.md  MIT de Poryscript (el compilador es un port)

addons/nova_rpg/game/trainer_data.gd    TrainerData (data/trainers/<id>.tres = TRAINER_<ID>)
tools/script/
  pks_reference/        generador en Go de tests/data/pks_reference.json (necesita ../poryscript y Go)
  build_script_config.py  constants.json y movements.json desde ../pokeemerald
  build_vscode_grammar.py coloreado de VS Code desde los comandos
tools/vscode/pks-language/  extensión de VS Code (gramática TextMate, fragmentos, instaladores)
_templates/project_base/
  scripts/maps/map_test.pks   ejemplos (entrenador, Pokémon fijo, regalo, clima, vars)
  data/trainers/joven_teo.tres
tests/test_pks_compiler.gd   compilador == Poryscript (en Nova, sin proyecto)
tests/test_scripting.gd      integración en un proyecto nuevo (NPC con A, combates, flags...)
tests/test_field_events.gd   cinemáticas: cámara de evento, globos, disparadores (11_eventos_mapa.md)
```

**Cinemáticas** (cámara de evento, globos de emoción, `walkto`/`approachplayer`, disparadores de
casillas `RpgCoordEvent`): cómo son en B2W2 y cómo se replican en [`11_eventos_mapa.md`](11_eventos_mapa.md).

## Dónde se engancha con el resto de Nova

| Dónde | Qué hace |
|---|---|
| `RpgMap.script_file` / `map_scripts_label` | El `.pks` del mapa y sus mapscripts |
| `RpgMap._start_object_interaction` | Si el NPC tiene `script_label`, corre su script (`_run_object_script`); si no, lo de siempre (`InteractionScript` con su `message`) |
| `RpgMap._finish_setup` → `_run_arrival_map_scripts` | Antes de `refresh_weather`: borra temporales y clima de script, y corre `ON_TRANSITION` y `ON_LOAD`. Al volver de un combate no (`NovaScript.returning_from_battle`) |
| `RpgMap._finish_setup` (al final) | `NovaScript.resume_pending(self)` |
| `RpgMap.step` → `_check_frame_scripts` | `ON_FRAME_TABLE` con el jugador libre |
| `RpgMap.current_weather` | Forzado DEBUG > clima de script (`NovaScript.map_weather`) > el del mapa |
| `RpgMap.request_battle` / señal `battle_requested` | El juego empieza el combate (plantilla: `map_test.gd`, `_on_battle_requested`) |
| `RpgMap._collect_objects` | No crea los objetos con su `event_flag` puesto |
| `ObjectEvent.local_id`, `script_label`, `event_flag` | Los campos del objeto en pokeemerald |
| `RpgMessageBox.show_message(texto, hold)`, `is_printed`, `close` | `message` / `waitmessage` / `closemessage` |
| `battle_scene.gd`: `_finish_battle`, `_flee`, `_leave` | `NovaScript.battle_outcome` y `returning_from_battle` |

## Combates desde un script

1. **El comando pide el combate:** `dowildbattle` o `trainerbattle_single` llaman a
   `ctx.start_battle(info)`.
   - Guarda en `NovaScript.pending` el estado: archivo, `pc`, pila, `comparison`, mapa, objeto y
     `data` sin nodos (`save_state`).
   - Llama a `map.request_battle(info)`, que emite `battle_requested`.
   - Devuelve `STOP`.
   - Si nadie atiende la señal, sigue al momento con el resultado que diga el comando.
2. **El juego pelea:** el mapa del juego (`map_test.gd`) hace la transición y abre el combate.
   Al acabar, la escena de combate pone `battle_outcome` y `returning_from_battle`, y vuelve al
   mapa.
3. **El mapa retoma el script:** carga la escena, `_finish_setup` → `resume_pending`, que crea un
   contexto nuevo con `restore`.
4. **`after_battle` según el tipo:**
   - **Salvaje:** `VAR_RESULT`.
   - **Entrenador:** lo marca vencido si se ganó; salta al script de después o acaba.

**Un tipo nuevo** (dobles, multi, Torre…):
- un comando que llame a `start_battle({"kind": "nuevo", ...})`;
- su caso en `after_battle`;
- quien atienda `battle_requested` en el juego.

## Añadir un comando de pokeemerald

1. **Leer el original:** su macro en `../pokeemerald/asm/macros/event.inc` (nombre y orden de
   argumentos) y su `ScrCmd_*` en `../pokeemerald/src/scrcmd.c` (qué hace).
2. **Escribirlo** en `PksCommands.register_all()`: `c["nombre"] = func(ctx, a): ...`. Los
   argumentos llegan como textos (`_arg(a, i)`); los números se sacan con `NovaScript.value()`.
   - `null` sigue con la siguiente instrucción;
   - un `Callable -> bool` espera hasta que devuelva `true`;
   - `PksScriptContext.STOP` para.
3. **Si guarda un resultado en VAR_RESULT** (`checkX`, `getX`), comprobar que está en
   `config/command_config.json` como autovar. Si no, añadirlo; es el mismo formato que Poryscript.
4. **Coloreado:** lanzar `python3 tools/script/build_vscode_grammar.py`.
5. **Documentarlo** en la tabla de `docs/SCRIPTING.md`.
6. **Probarlo:** usarlo en `map_test.pks` o en un `.pks` de la prueba y comprobarlo en
   `tests/data/scripting_probe.gd.txt`. Lanzar `test_scripting` (y `test_map_battles` si se tocan
   los NPC de combate).

**No hace falta tocar el compilador** para un comando nuevo: Poryscript no conoce los comandos y
los pasa tal cual.

## Mantener el compilador igual que Poryscript

- **La referencia:** `tests/data/pks_reference.json`. Son las entradas de las pruebas de
  Poryscript, cada una con 3 configuraciones (optimizado sí/no y con marcadores de línea), y la
  salida o el error que da el binario de Go.
- **Regenerarla** (si se actualiza `../poryscript`):
  `cd tools/script/pks_reference && GOFLAGS=-mod=mod go run . ../../../tests/data/pks_reference.json`.
  Se le pueden pasar `.pks` extra como argumentos.
- **Comprobarla:** `godot --headless --path . res://tests/test_pks_compiler.tscn`. Tarda menos de 1 s.
- **Para portar un cambio de Poryscript**, cada archivo `.gd` sigue a su `.go`, función a
  función. Copia la misma lógica y los mismos mensajes de error: la prueba compara también el texto
  del error.
- **Diferencias que ya se tienen en cuenta:**
  - posiciones de columna: no se guardan, solo las líneas;
  - el lint de anchos de `format()`: no está;
  - la lista de fuentes del error de `format()`: Go la da en el orden aleatorio de su mapa, y la
    prueba la compara como conjunto.
- **Trampas de GDScript que ya mordieron:**
  - `script` es un nombre reservado de `Object`, así que en el AST es `script_stmt`;
  - los tokens son `Dictionary`: `duplicate()` antes de cambiarlos;
  - en un `.tscn`, las propiedades de un script van después de `script = ...`.

## Probar

| Prueba | Qué cubre | Tiempo |
|---|---|---|
| `test_pks_compiler` | Compilador = Poryscript (759 casos) | ~1 s |
| `test_scripting` | En un proyecto nuevo: los 5 NPC de `map_test.pks` con A (regalo, vars, clima, entrenador, salvaje, persistencia) | ~2 min |
| `test_map_battles` | Volumen del clima y Poké Balls en los combates de los NPC | ~2 min |
| `test_field_events` | Los 3 eventos de ejemplo (cámara, globos, disparador, música, fundidos) | ~2 min |

**Solo hay que lanzar las pruebas de lo que se toca** (memoria del usuario). **Tras tocar `addons/`
o `_templates/project_base/`** hay que regenerar la plantilla antes de las pruebas de proyecto:
`godot --headless --editor --path . --script res://tools/battle/build_template.gd`.

## Por dónde seguir

Está en `docs/PENDIENTES.md` («Scripts»). Lo siguiente útil:
- **`warp` / `warpsilent`:** con `RpgMapTravel.pending` y `go_through`.
- **`pokemart`:** con el `mart` del programa (`PksProgram.mart(label)`) y la mochila.
- **`trainerbattle_double` y los demás tipos.** El entrenador que te ve y viene ya está
  (`RpgTrainerSight`, docs/ENTRENADORES.md): falta que dos que te ven a la vez luchen juntos.
- **Un importador de editor** (`EditorImportPlugin`) que compile los `.pks` al importar. Hoy se
  compilan al cargarlos y se guardan en caché.
