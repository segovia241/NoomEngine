# Mochila, objetos y datos de partida

Cada proyecto que crea Nova trae la mochila completa. Funciona como en pokeemerald y Essentials,
con el aspecto de las últimas generaciones, y se usa tanto en el mapa como en combate. También
trae los datos de la partida del jugador (mochila, equipo y dinero) y un menú de depuración.

## Clases (addons/nova_rpg/game/)

| Clase | Qué es |
|---|---|
| `GameItem` (Resource) | Un objeto: nombre, plural, bolsillo, precio, descripción, icono, usos (`field_use`, `battle_use`), si se gasta, MT/MO (`move`), etiquetas, efecto (`effect` + `effect_params`) y su `BattleItem` de combate (`battle_item`) |
| `PlayerBag` | La mochila: 8 bolsillos con huecos `{id, qty}` (máx. 999 por hueco), registrados, favoritos, orden (manual/nombre/número/cantidad) y cursor por bolsillo |
| `PartyPokemon` (Resource) | Un Pokémon del jugador con su estado entre combates: PS, estado, PP y Más PP, objeto equipado, EV/IV, naturaleza, habilidad y experiencia. `to_showdown_set()` para combatir |
| `PlayerData` | La partida: `PlayerData.current` (sobrevive a los cambios de escena), dinero, mochila, equipo (6), repelente y destino de la Cuerda Huida. `save()` / `load_game()` en `user://save.json` |
| `ItemEffects` | Qué hace cada efecto, fuera y dentro de combate. Se puede ampliar con `ItemEffects.register(&"mi_efecto", callable)` |
| `BattleBagBridge` | La mochila en un combate de Showdown: pasa al combate los PS, estados y PP de la partida (y al revés), aplica el objeto con su mensaje en el log y gasta el turno |

## En el proyecto generado

| Ruta | Qué es |
|---|---|
| `data/items/<id>.tres` | Los 790 objetos de Essentials, en español. Sin iconos de momento |
| `data/text/items_index.json` | Índice id → [nombre, bolsillo], para listas rápidas |
| `data/text/moves_es.json` | Nombres de los movimientos en español (para las MT) |
| `scenes/ui/bag/bag_screen.tscn` | La mochila (plantilla) |
| `scenes/ui/bag/bag_item_row.tscn`, `bag_pocket_tab.tscn` | Fila de objeto y pestaña de bolsillo (sustituibles) |
| `scenes/ui/debug/debug_menu.tscn` | Menú de depuración |

## Bolsillos
Son los de Essentials: Objetos, Medicinas, Poké Balls, MT y MO, Bayas, Cartas, Obj. Batalla y
Obj. Clave. Las MT/MO tienen su propio bolsillo: no se gastan (Gen 5+), no se pueden tirar ni
dar, y al elegir Pokémon aparece APTO / NO APTO / APRENDIDO.

## Cómo se usa
- **Dos estados** (en el mapa y en combate):
  1. **Elegir bolsillo** (al abrir): ↑/↓ cambian de bolsillo y se ve su contenido; A entra
     (si tiene objetos) y B cierra la mochila.
  2. **Elegir objeto** dentro del bolsillo: ↑/↓ recorren la lista (manteniendo, avanza rápido),
     ←/→ saltan una página atrás/adelante, A abre el menú del objeto y B vuelve a la elección de
     bolsillo. Si se gasta o se tira lo último del bolsillo, vuelve sola a los bolsillos.
- **Mapa** (Start > MOCHILA): en la lista, Start cambia el orden y Select marca o desmarca
  favorito (los favoritos van arriba).
  - **Usar**: sobre un Pokémon (medicinas, MT, piedras, vitaminas…) o directo (Repelente, Bici,
    Cuerda Huida…).
  - **Dar**: equipar; si ya llevaba algo, pregunta si se intercambian.
  - **Registrar**: objetos clave de uso directo (Select).
  - **Tirar**: con selector de cantidad.
  - **Leer**: cartas.
- **Combate** (MOCHILA en el menú de acción):
  - Solo se ven los bolsillos de combate (Medicinas, Poké Balls, Bayas y Obj. Batalla), y lo que
    no sirve en combate sale apagado.
  - Si se usa un objeto, se gasta el turno, como en los juegos.
  - **Poké Ball:** contra salvajes intenta atraparlo (la mochila se cierra y el combate lo cuenta:
    `docs/BATTLE_STAGE.md`, *Captura*); contra un entrenador se bloquea y no se gasta.
    Como en B2W2 (`BBagMain_CheckUse`), la mochila no la deja lanzar y dice por qué si el equipo y el
    PC están llenos, si quedan dos salvajes, si el rival está fuera de la vista (Vuelo, Excavar…) o
    si el combate no admite Poké Balls (`BTL_SETUP_FLAG_NO_BALLS`): `no_balls` en la escena de
    combate o la bandera `FLAG_NO_BALLS` de los scripts (`BattleBagBridge.ball_error`).
  - **Fuera de combate no se pueden usar:** Ataque X, Crítico X, Protección X, Poké Ball, Poké
    Muñeco y Poké Flauta.
  - **En combate no se pueden usar:** Repelente, Cuerda Huida, Bici, MT, vitaminas, mentas, etc.
- **Elegir un objeto** (`Mode.GIVE` o `Mode.CHOOSE`): emite `item_chosen`.

### Qué no hace todavía
- **Poké Muñeco:** solo funciona en combates salvajes.
- **Caramelos Exp.:** usan una curva de experiencia aproximada (nivel³).
- **Hooks del juego:** Caña, Mapa, Buscaobjetos y similares avisan con `field_action(item,
  "field_hook")` para que cada juego decida qué hacen.

## Personalizar la mochila
- **Desde el inspector** (en `BagScreen`):
  - **Aspecto:** `background_texture`, `background_color`, `bag_textures` (una imagen por
    bolsillo, o una para todos), `pocket_icons`, `pocket_names`, `pocket_captions`,
    `title_text`, `show_clock`, `show_money`, `money_format` y `rows_visible`.
  - **Bolsillos visibles:** `field_pockets` y `battle_pockets`.
  - **Sonidos:** cursor, elegir, cancelar, cambiar de bolsillo y error.
  - **Textos de ayuda.**
- **Los nodos** de la escena son Controls normales: se pueden mover y cambiar sus estilos en el
  editor sin tocar código.
- **Fila y pestaña:** `item_row_scene` y `pocket_tab_scene` aceptan cualquier escena con
  `setup()`.
- **Callbacks** (señales):
  - `item_used`, `item_given`, `item_tossed`, `item_registered`, `item_chosen`,
    `battle_item_used` y `closed`;
  - `field_action`, para los objetos que actúan en el mapa;
  - `menu_requested(item, entries)`, para añadir opciones propias al menú de un objeto.
- **Abrirla encima de cualquier escena:**
  `BagScreen.open_overlay(self, BagScreen.Mode.FIELD)`.
- **Pestaña de bolsillo propia:** cualquier escena con `setup(nombre, icono, seleccionada)`;
  si acepta un 4.º argumento `activa`, recibe si el cursor está en los bolsillos.
- **Abrirla sola** (F6 en Godot, o la pestaña **Escenas** de Nova): carga la partida guardada y,
  si la mochila está vacía, pone los objetos de `preview_items` y un equipo de prueba
  (`preview_demo_items`). Al cerrarla se cierra la ventana.

## Efectos (GameItem.effect)
- **Sobre un Pokémon:**
  - `heal_hp` (amount / fraction / full)
  - `full_restore`
  - `cure_status` (status: psn, par… o all)
  - `revive` (fraction)
  - `restore_pp` (amount / full, all_moves)
  - `pp_up` (stages)
  - `ev_up` / `ev_down` (stat, amount)
  - `ev_reset`
  - `mint` (nature)
  - `level_up`: sube de nivel, aprende movimientos si hay hueco (los que no caben quedan en
    `r["aprender"]` y la mochila los ofrece con `AprenderMovimiento`: olvidar uno o desistir) y
    evoluciona por nivel (también `exp_candy`)
  - `exp_candy`
  - `ability_capsule`, `ability_patch`
  - `evolution_item`, con las evoluciones del Dex
  - las MT/MO/DT, por `field_use`: si ya sabe 4 movimientos (`needs_replace`), la mochila hace la
    secuencia de B2W2 (`AprenderMovimiento`: la ficha en modo olvidar, «1, 2 y... ¡Puf!»)
- **Directos:** `repel` (steps), `escape_rope`, `bicycle`, `field_hook`.
- **Solo en combate:** `x_item` (stat, stages), `dire_hit`, `guard_spec` (Neblina),
  `escape_battle`, `poke_flute`, `poke_ball`.

Los valores son los de Essentials con mecánicas de Gen 9: Poción 20, Superpoción 60,
Hiperpoción 120 y objetos X +2. Se cambian en el `.tres` de cada objeto.

## Menú de depuración (Start > DEBUG)
- **Objetos:** buscar por nombre o id y filtrar por bolsillo; añadir N, añadir 99 de cada uno de
  la lista o vaciar la mochila.
- **Pokémon:** buscar una especie y añadirla al equipo con el nivel elegido; quitar, curar el
  equipo o dañarlo (para probar las medicinas); dar Pokérus al elegido (cepa y días, como B2W2; ver
  `docs/FICHA_POKEMON.md`).
- **Partida:** dinero, guardar, cargar o empezar una partida nueva.

## Combates con el equipo del jugador
Si el jugador tiene Pokémon que puedan luchar, la simulación de batalla usa su equipo:
- usa los PS, estados, PP y objetos equipados de la partida;
- al terminar, los PS, estados y PP quedan como acabó el combate.

**PP en el combate.** Showdown da a todos los movimientos 3 Más PP (PP × 8/5). El puente
(`BattleBagBridge`) lo corrige como en B2W2: al crearse cambia `calculatePP` del combate por
`base_pp` (sin Más PP: los del rival, salvaje o entrenador), y a los del jugador les pone el máximo
de su `PartyPokemon` (`move_max_pp`, con sus Más PP). Al volver a la partida, al capturar y al
cargar una partida (`PartyPokemon.clamp_pp`), los PP nunca pasan del máximo.

**IVs.** `PartyPokemon.create` sortea los seis IVs de 0 a 31 (`PokeParty_CreatePkm` con
`PKM_IVS_RANDOM`): salvajes, regalos, intercambios. Los de un entrenador son todos iguales según la
dificultad de su ficha, `PartyPokemon.trainer_iv(dificultad)` = dificultad × 31 / 255 (`tr_tool.c`),
con `set_all_ivs`; en los equipos de Showdown (`TrainerData.team`) se escriben con `IVs:` (sin esa
línea, 31).

Sin equipo, usa uno aleatorio como antes.

## Regenerar desde Essentials
`python3 tools/rpg/build_items.py [ruta de Essentials]` (por defecto `../LA BASE DE SKY`).
Después, volver a generar la plantilla:
`godot --headless --editor --path . --script res://tools/battle/build_template.gd`.

Prueba: `tests/test_bag.tscn`, de extremo a extremo en un proyecto nuevo.
