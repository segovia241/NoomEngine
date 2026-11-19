# Menú de inicio y Opciones

Después de la pantalla de título viene el **menú de inicio** de Pokémon Black 2 / White 2
(pokebw2 `src/ov162/startmenu.c`). Desde él se abren las **Opciones** (pokebw2
`src/ov140/config_panel.c`). Los gráficos y sonidos salen de pokebw2 con
`tools/rpg/build_start_menu_assets.py`, y todo se monta en escenas pequeñas que se pueden cambiar
por separado.

```
title_screen.tscn ──A──▶ start_menu/start_menu.tscn ──CONTINUAR──▶ sitio guardado
                              │  ▲                    ──NUEVA PARTIDA──▶ new_game_intro.tscn ──▶ map_test.tscn
                              B  └── OPCIONES ──▶ options/options_menu.tscn (encima)
```

## Archivos (en cada proyecto)

| Escena | Script | Qué es |
|---|---|---|
| `scenes/system/start_menu/start_menu.tscn` | `StartMenu` | El menú: fondo, lista que se desplaza y acciones |
| `scenes/system/start_menu/start_menu_item.tscn` | `StartMenuItem` | Una opción: marco (normal, cursor, parpadeo), texto y marca NEW |
| `scenes/system/start_menu/start_menu_continue_item.tscn` | `StartMenuContinueItem` | El panel grande de CONTINUAR: nombre, tiempo, Pokédex y medallas |
| `scenes/system/options/options_menu.tscn` | `OptionsMenu` | Las Opciones |
| `scenes/system/options/option_row.tscn` | `OptionRow` | Una fila de las Opciones |
| `scenes/system/common/menu_dialog.tscn` | `MenuDialog` | Aviso con A / B («¿Guardar los cambios?», el de NUEVA PARTIDA) |
| — | `StartMenuEntry` (recurso) | Una opción del menú: id, texto, cuándo sale y qué hace |
| — | `OptionEntry` (recurso) | Una fila de las Opciones: ajuste, texto, explicación y valores |
| — | `GameSettings` (addon) | Los ajustes del jugador, en `user://settings.cfg` |

## Menú de inicio

B2W2 tiene CONTINUAR, NUEVA PARTIDA, REGALO MISTERIOSO, BATALLA DE COMPETICIÓN, ajustes de Game
Sync y de Nintendo WFC, PRUEBA DEL MICRÓFONO y UNOVA LINK (casi todo, conexión). Aquí vienen:

| id | Texto | Sale | Qué hace |
|---|---|---|---|
| `continue` | CONTINUAR | Con partida guardada | Carga `user://save.json` y vuelve al sitio guardado |
| `new_game` | NUEVA PARTIDA | Siempre | Si hay partida guardada, avisa; después, partida nueva y `new_game_scene` |
| `mystery_gift` | REGALO MISTERIOSO | Nunca (preparada) | Lo que le registres |
| `options` | OPCIONES | Siempre | Abre las Opciones encima (en B2W2 están en el menú de pausa) |

Como en B2W2, la lista se desplaza para seguir al cursor y la opción elegida parpadea dos veces
antes de entrar. Con B se vuelve a la pantalla de título.

**Cambiar las opciones sin código:** `StartMenu.entries` en el inspector. Cada `StartMenuEntry`
tiene:
- `id` y `text` (clave de `translations/nova.csv` o texto tal cual).
- `show`: cuándo sale (siempre, con partida, sin partida o nunca).
- `item_scene`: su escena. Si está vacía, usa la normal.
- `open_scene`: se abre encima y el menú espera su señal `closed`.
- `go_to_scene`: cambia a esa escena.
- `is_new`: enseña la marca NEW.

**Desde código** (por ejemplo, en un script que extienda `StartMenu`):

```gdscript
menu.register_action(&"mystery_gift", func(m: StartMenu) -> void:
	await m.open_over(preload("res://scenes/mi_regalo.tscn")))
menu.register_visibility(&"mystery_gift", func(m: StartMenu) -> bool: return hay_regalos())
menu.item_chosen.connect(func(id): print("elegida ", id))
```

Qué hace una opción, por orden: la acción registrada, lo de serie según el id (`continue`,
`new_game`), `open_scene` y `go_to_scene`.

- **Señales:** `item_focused`, `item_chosen`, `new_game_started`, `game_continued`,
  `back_requested` y `scene_requested(path)`.
- **Transición propia:** con `change_scene = false`, el menú no cambia de escena y solo emite
  `scene_requested`.
- **Otras exportaciones:** `new_game_scene`, `continue_fallback_scene`, `title_scene`,
  `confirm_dialog_scene`, `save_path`, los sonidos, la música y los tiempos del desplazamiento y
  del parpadeo.
- **White 2:** cambia el fondo del nodo `Background` por `graphics/ui/start_menu/background_w2.png`.
- **Otra forma de opción:** una escena con `StartMenuItem` (o un script que lo extienda) y los
  nodos `%Frame` y `%Label`.

### Partida guardada

CONTINUAR necesita saber dónde y cuánto se jugó, así que `PlayerData` guarda también:
- `play_time` (`play_seconds()` y `play_time_text()` dan el tiempo actual),
- `badges` (ids libres),
- `location_scene`, `location_coords` y `location_facing`.

`GameState.save_game(map)` guarda la partida con el sitio del jugador; el botón «Guardar partida»
de DEBUG ya lo usa. Al continuar, `GameState.resume_location()` deja preparada la vuelta, y el
mapa coloca al jugador con `GameState.restore_player(self)`, como hace `map_test.gd`.
`PlayerData.read_save()` lee una partida sin cambiar la activa.

### DEBUG > Combate

Un combate de prueba con los equipos que se quieran
(`scripts/ui/debug/debug_menu.gd`, `_build_battle_tab`):
- **Mi equipo:** se busca la especie, se elige el nivel y «→ Mi equipo» la mete en el equipo de la
  partida.
- **Rival:** «→ Rival» la añade a su lista (`DebugMenu.battle_foe`).
- **Tipo:** salvaje o entrenador (con su nombre), individual o doble.
- **Comenzar combate:** `start_battle()` arma el combate con `battle_info()` y lo lanza con
  `map.request_battle()`, con la misma transición que uno de verdad. Sin mapa, abre la escena de
  combate directamente.

Comprueba antes que el rival tenga Pokémon, que tu equipo pueda luchar y que en dobles cada lado
tenga al menos dos. Prueba: `tests/test_debug_battle.tscn`.

## Opciones

Las filas de B2W2 (velocidad del texto, animaciones de combate y sonido estéreo/mono) y además:
volumen general, música, efectos, clima, gritos, idioma y pantalla completa. «Guardar antes de
infrarrojos» y «estilo de combate» no se incluyen: el motor no tiene infrarrojos y el combate
aún no pregunta si cambiar de Pokémon.

- **Teclas:** ↑/↓ para elegir fila; ←/→ (o A) para cambiar el valor; Start para confirmar; B para
  salir.
- **Cambios en vivo:** se ven y se oyen al momento. CONFIRMAR los guarda; al salir con cambios
  pregunta si se guardan («Would you like to make these changes?»), y si no, los deshace.
- **Abrirlas desde cualquier escena:** `OptionsMenu.open_overlay(self)`. El menú de Start de
  `map_test` ya tiene OPCIONES.
- **Señales:** `closed(saved)` y `setting_changed(setting, value)`.
- **Cambiar las filas:** `OptionsMenu.entries` en el inspector. Cada `OptionEntry` es un ajuste de
  `GameSettings`:
  - `CHOICE`: textos en `choices` y lo que se guarda en `values` (si está vacío, 0, 1, 2…).
  - `SLIDER`: de `min_value` a `max_value` en pasos de `step`.

### GameSettings

Los ajustes no van en la partida, sino en `user://settings.cfg`, y valen desde la pantalla de
título, que los aplica al empezar.

| Ajuste | Valores | Qué hace |
|---|---|---|
| `text_speed` | 0, 1, 2 | Letras por fotograma de `RpgMessageBox`: 1, 2 o 4 |
| `battle_animations` | sí / no | Con «no», `BattleStageView.play_animation` no anima |
| `sound_mode` | 0 estéreo, 1 mono | Mono: `AudioEffectStereoEnhance` sin lados en el bus Master |
| `volume_master/music/sfx/cries` | 0–100 | Volumen de los buses Master, Music, SFX y Cries |
| `volume_weather` | 0–100 (50 por defecto) | Volumen del bus Weather: lluvia, viento y truenos de `RpgWeather`, aparte de los efectos. Empieza a la mitad porque el clima suena mucho más fuerte que el resto |
| `language` | `""`, `es`, `en`… | Idioma; manda sobre el de la partida (`""` = el de la partida o el del proyecto) |
| `fullscreen` | sí / no | Pantalla completa |

Los buses están en `default_bus_layout.tres`; si faltan, `GameSettings` los crea. Los
reproductores de la plantilla ya tienen su bus (música → Music, efectos → SFX, gritos → Cries, clima → Weather).
Si añades uno, ponle `bus = &"SFX"` (o el que toque).

Para un ajuste propio y su fila:

```gdscript
GameSettings.define("vibration", true, func(v): ...)   # valor por defecto y qué hace al cambiar
```

Después añade a `OptionsMenu.entries` un `OptionEntry` con `setting = "vibration"`.

## Gráficos y sonidos

`python3 tools/rpg/build_start_menu_assets.py [ruta de pokebw2]` los genera (necesita ffmpeg):

- `graphics/ui/start_menu/`:
  - fondo de B2 y de W2, ampliados a 320×180;
  - marcos de opción y de CONTINUAR en sus tres paletas;
  - la marca NEW.
- `graphics/ui/options/`: barra del título, fila (normal y con el cursor) y la rejilla de cruces.
- `audio/sfx/ui/`: `select.ogg`, `decide.ogg` y `cancel.ogg` (`SEQ_SE_SELECT1`, `DECIDE1` y
  `CANCEL1`), tocados desde sus secuencias a la nota, fuerza y duración de cada nota.

## Prueba

`tests/test_start_menu.tscn` crea un proyecto nuevo y, dentro, recorre el menú y las Opciones
(`tests/data/start_menu_probe.gd.txt`).
