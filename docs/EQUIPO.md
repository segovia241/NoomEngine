# Lista del equipo (como B2W2)

La lista del equipo del juego (`PartyScreen`, `scripts/ui/party/party_screen.gd`) replica la de
Pokémon Black 2 / White 2 (overlay 165 de pokebw2: `src/ov165/pokelist.c`, `plist_sys.c`,
`plist_plate.c`, `plist_menu.c`; botones de `src/system/app_taskmenu.c`) con sus gráficos, adaptada a la
pantalla de Nova (320 × 180 a ×2, en una sola pantalla). Se abre con **POKéMON** en el menú de Start del
mapa 2D y del mapa 3D.

![Lista del equipo](screenshots/equipo_lista.png)

## Cómo funciona (como B2W2)
- **Placas** (`PartyPlate`, `plist_plate.c`): seis, en dos columnas (la derecha una pieza más abajo,
  `sPlatePos`); la primera tiene la forma del líder. Cada una: icono, nombre y sexo, nivel, barra y
  números de PS, icono del objeto y del estado alterado. Sin estado y con PS se ve el nivel; si no, el
  icono del estado (también el de debilitado). Los huecos sin Pokémon, con la placa vacía.
- **Estados de la placa** (`PokeListPlate_SetPalette`: una paleta por estado):

  | Estado | Paleta | Cuándo |
  |---|---|---|
  | normal | 3 | sin seleccionar |
  | debilitado | 4 | sin PS |
  | marcado | 5 (verde) | el elegido para cambiar de posición, y los dos mientras se deslizan |
  | seleccionado | 6 (azul) | bajo el cursor |
  | seleccionado y debilitado | 7 | bajo el cursor, sin PS |
  | marcado y seleccionado | 8 | bajo el cursor mientras se elige con quién cambiar |

  Los tres «seleccionados» llevan el **borde que late**: sus colores 2-4 van y vienen entre el cian
  brillante y uno apagado con un seno de 64 fotogramas (`PokeList_Update`); con el menú abierto se
  queda en el brillante.
- **Icono**: anima sus dos cuadros más rápido cuanto más PS (12, 24 o 40 fotogramas por cuadro en verde,
  amarillo o rojo; `icon_animations_128k.nanr`); quieto si está debilitado; con estado alterado, quieto y
  parpadea. Bajo el cursor está un poco más abajo y a la derecha y salta 6 píxeles cada 10 fotogramas.
- **Barra de PS**: el marco del común (`app_menu_common`) y un relleno de 48 píxeles en dos filas con
  los colores de `00.pal` (verde, amarillo por debajo de la mitad, rojo por debajo de un quinto).
- **Cursor** (`PokeList_ReadCursorKeys`): arriba y abajo saltan de fila, izquierda y derecha de columna;
  da la vuelta y se salta los huecos. La cruceta mantenida se repite.
- **Menú** (`plist_menu.c`, `app_taskmenu.c`): A abre DATOS, CAMBIAR, OBJETO, SALIR (y las entradas
  propias), una columna de botones abajo a la derecha; el activo late. El resto se oscurece a la mitad
  (`PokeList_OpenMenu`).
- **Cambiar de posición** (`PokeList_UpdateSwap`): CAMBIAR marca la placa (verde) y pregunta con quién;
  A en otra hace salir las dos 16 pasos de una pieza por su lado (con `SEQ_SE_SYS_02`), las cambia en el
  equipo (con `SEQ_SE_SYS_03`) y vuelven. A en la misma o B lo cancela.
- **Objeto**: DAR abre la mochila en modo GIVE (si ya llevaba uno, vuelve a la mochila); QUITAR lo
  guarda en la mochila.

- **Entrar y salir** (`EventFieldAppCall_Callback`, `PokeList_Main`): el mapa funde a negro
  (`FIELD_TRANSITION_FADE_BLACK`, 16 fotogramas) y la lista aparece desde negro (`GFL_WipeSet` 6, 1). Al
  salir con B suena `SEQ_SE_CANCEL1` y el botón de volver parpadea pulsado (`TOUCHBAR_ANM_BACK_PRESS`:
  pulsado y normal, dos veces, 4 fotogramas cada uno); con Start o el botón × suena `SEQ_SE_CLOSE1` y
  parpadea ese botón. Luego la lista funde a negro (6) y el mapa se aclara (8). Los tiempos son exports
  (grupo «Fundidos»; `con_fundidos = false` los quita). Mientras entra o sale no lee botones.

- **Fondo con paralaje** (no está en B2W2, donde el fondo no se mueve): un `Parallax2D` de Godot
  (`%Fondo`, en la raíz de la pantalla, sin escalar) con la cuadrícula como `Sprite2D` a ×2;
  `repeat_size` es su tamaño en pantalla (512 × 512) y el nodo la repite (`repeat_times = 3`: con 2,
  al cabo de un rato quedaba una franja sin fondo por la derecha) para cubrir todo. `autoscroll` la mueve sola hacia abajo a la izquierda (de la esquina de arriba a la derecha a la
  de abajo a la izquierda; export `autoscroll_fondo`, `paralaje = false` la para). Más capas: otros
  `Parallax2D` antes de `Escenario`.

## En combate (como `b_plist_main.c`)
POKéMON en el menú del combate y los cambios forzados (al debilitarse) abren la misma lista en modo
**COMBATE** (`BattleScene.use_party_screen`):
- El equipo en el **orden del combate** (`request.side.pokemon`: los que luchan primero) con sus PS y
  estados de ahora (copias: no cambia el equipo de la partida hasta que acaba el combate).
- A en un Pokémon: CAMBIAR, DATOS, SALIR. CAMBIAR comprueba, como `BPlistMain_GetSwitchError`:

  | No puede salir si… | Mensaje |
  |---|---|
  | no le quedan PS | «¡A X no le quedan fuerzas para luchar!» |
  | ya está combatiendo | «¡X ya está combatiendo!» |
  | es un Huevo | «¡Un Huevo no puede combatir!» |
  | en dobles, ya lo eligió el otro puesto este turno | «¡X ya ha sido elegido!» |

  (Atrapado: el combate ya no deja entrar en POKéMON, «¡X no puede cambiarse!».)
- Si puede, se cierra y el combate manda `switch N` para ese puesto; en dobles sigue con el siguiente
  puesto. En un **cambio forzado** no se puede cancelar (B y el botón de volver no la cierran).
- Entra y sale con un fundido de 6 fotogramas (`GFL_WipeSet` 6, 1), sin el fundido largo del mapa.

## Escenas y personalización
| Escena | Script | Qué es |
|---|---|---|
| `scenes/ui/party/party_screen.tscn` | `PartyScreen` | La pantalla: fondo, placas, barra con el mensaje y los botones, menú |
| `scenes/ui/party/party_plate.tscn` | `PartyPlate` | Una placa (`plate_scene` de la pantalla) |
| `scenes/ui/party/party_menu.tscn` | `PartyMenu` | El menú (instancia `Menu` de la pantalla) |

- Todo son nodos editables en el editor (posiciones en píxeles de la DS dentro de `Escenario`, que se
  dibuja a ×2). Las posiciones de las placas, los textos y los sonidos son exports de `PartyScreen`.
- Las texturas de la placa salen de `PartyPlate.carpeta` por su nombre (`placa_<estado>.png`,
  `placa_lider_<estado>.png`, `*_brillo/_apagado.png`, `placa_vacia.png`…): otra carpeta con los mismos
  nombres cambia el aspecto de todas.
- Los textos usan la fuente de B2W2 (`fuente_bw2`, y `fuente_bw2_pequena` para el nivel y los PS) con
  el material `addons/nova_rpg/mensajes/texto_bw2.gdshader` (colores de letra y sombra). El nivel lleva
  `prefijo_nivel` delante: en la fuente pequeña, «L» es el glifo «Lv.» (los datos de pokebw2 son de la
  versión inglesa; no hay «Nv.»).

## Uso desde el código
```gdscript
var lista := PartyScreen.open_overlay(self)                      # modo CAMPO
lista.closed.connect(...)
lista.datos_pedidos.connect(func(i): ...)                         # DATOS (la ficha)
lista.cambiados.connect(func(a, b): ...)
lista.menu_pedido.connect(func(i, entradas):                      # opciones propias
	entradas.append({"texto": "VUELO", "id": &"vuelo", "accion": func(i): ...}))

# Elegir un Pokémon (p. ej. para usar un objeto o en un script):
var e := PartyScreen.open_overlay(self, PartyScreen.Modo.ELEGIR, null,
	func(p: PartyPokemon, i: int) -> bool: return not p.is_fainted())
e.pokemon_elegido.connect(func(i): ...)
```
Señales: `closed`, `pokemon_elegido(indice)`, `datos_pedidos(indice)`, `cambiados(a, b)`,
`objeto_dado(indice, objeto, anterior)`, `objeto_quitado(indice, objeto)`, `menu_pedido(indice, entradas)`.

## Gráficos
`tools/rpg/build_bw2_equipo.py` los saca de pokebw2 (`res/graphics/plist`, `res/graphics/app_menu_common`,
`res/fonts/font/03`, `res/sound`) a `graphics/ui/equipo/` y `audio/sfx/ui/cambio_*.ogg` y `close.ogg`, con
`equipo.json` (las posiciones y colores de B2W2). Iconos de estado y del sexo: los del cuadro de PS del
combate (`graphics/ui/battle/hud`); iconos de los Pokémon: `graphics/pokemon/icons` (`StorageSlot.icon_frames`).

## Qué falta
- **DATOS** abre la ficha del Pokémon (`SummaryScreen`, `docs/FICHA_POKEMON.md`) y emite `datos_pedidos`
  (`abrir_ficha = false` para abrir una propia).
- Los modos de combate (`b_plist`), enseñar MT, los movimientos de campo (VUELO, SURF…) como entradas
  del menú, las cartas y la pantalla de arriba de la DS.

Prueba: `tests/test_party_screen.gd`.
