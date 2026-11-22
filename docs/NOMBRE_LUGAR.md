# Cartel del nombre del lugar (como B2W2)

Al entrar en una zona con otro nombre, Black 2 / White 2 enseña un cartel de **dos bandas**: una arriba
con el escudo de la zona y el nombre, y otra abajo con la estación del año. Nova lo replica con
`RpgMapNamePopup` (`addons/nova_rpg/rpg_map_name_popup.gd`) y la escena
`scenes/ui/map_name_popup.tscn` de la plantilla; los gráficos salen de pokebw2 con
`tools/rpg/build_place_name.py`.

![Cartel del lugar](screenshots/nombre_lugar.png)

Fuentes en pokebw2: `src/ov036/field_place_name.c` (cuándo y los modos), `src/ov036/place_name_letter.c`
(las dos bandas y su animación), gráficos en `res/graphics/field_place_name/` (`ARCID_FIELD_PLACE_NAME`).

## Cómo es en B2W2

- **Dos piezas** (`PlaceName_CreateLetters`): `objects[0]` = `PLACE_NAME_LETTER_TEXT` (la banda de
  arriba) y `objects[1]` = `PLACE_NAME_LETTER_FRAME` (la de abajo).
- **La placa es un fondo quieto.** El BG3 (Black 2: `000.png` + `001.pal` + `002.nscr`, oscura de
  puntos; White 2: `003.png` + `004.pal` + `005.nscr`, clara) solo se ve dentro de la ventana de OBJ
  (`GX_WNDMASK_OW`). La **forma** de cada banda la dan sprites en modo ventana
  (`ClActor_SetObjMode(..., 2)`) con las celdas `007.ncer` / `006.nanr` / `008.png`: la secuencia 0 es la
  banda de arriba (más gruesa a la izquierda, con la parte de abajo en diagonal) y la 1 la de abajo
  (en diagonal al revés). Al entrar y salir **se mueve la forma, no la textura**.
- **Arriba:** el escudo de la zona (celdas `024.ncer`/`023.nanr`, paleta `026.pal`; sus piezas se cambian
  por el archivo `name_icon + 2` de la zona) en (16, 8) y el nombre en (30, 3), impreso en un mapa de bits
  de 200×16 con la fuente de los mensajes y el color 0x440 en B2 (letra blanca, sombra gris de `010.pal`)
  o 0x3c40 en W2 (letra negra).
- **Abajo:** el icono de la estación (secuencia `season + 2` de `006.nanr`, `009.pal`) en (226, 188).
- **Animación** (fotogramas del mapa, a 30 por segundo; `PlaceName_Main` sube el contador al principio de
  cada fotograma y `PlaceName_SetState` lo pone a 0):

  | Fase | Fotogramas | Qué pasa |
  |---|---|---|
  | Preparar (`PLACE_NAME_MODE_PREPARE`) | 1 + 14 | carga el nombre, la pantalla y la ventana; imprime el nombre |
  | Entrar (`FADE_IN`) | 10 (+4 hasta que acaban) | el 60 % en línea recta (arriba desde y −32, abajo desde +32) y el 40 % con medio seno de amplitud 3 (arriba −3, abajo +3) |
  | Quieto (`FADE_IN_WAIT`) | hasta que el contador pasa de 30 | |
  | Lanzar (`LETTERS_LAUNCH`) | 2 | |
  | Salir (`LETTERS_LAND`) | 12 (+2) | en línea recta: arriba hasta −64, abajo hasta +32 |
  | Oculto (`FADE_OUT`) | hasta pasar de 5 | |

  En total 85 fotogramas (~2,8 s) desde que se pide. Sin sonido. Detalles que se copian tal cual: el
  desplazamiento empieza en el cuadro 1 (se salta un paso: −32, −22, −16, −11, −6, 0), el balanceo
  siempre empieza en el cuadro 0 (un fallo de `PlaceNameSwing_Init`) y, como `FX_SinIdx(0x7fff)` no es
  0 sino 6/4096 y `>> 12` redondea hacia abajo, la banda de arriba se queda 1 px más arriba (−1).
- **Otro nombre a medias** (`PlaceName_Interrupt`): si está entrando, sale ya desde donde esté (con el
  contador a `12 · (1 − t / 10)`); si está quieto, sale; si aún se preparaba, se descarta. Después entra
  el nuevo.
- **Cuándo sale** (`PlaceName_OnZoneChange`, `CheckPopupPlaceNameDispAuto`): solo si cambia el nombre de
  la zona (`IsLocNameIdxChanged`) y según su `place_display`: 0 nunca, 1 siempre, 2 solo al continuar la
  partida, 3 nunca al continuar. Al continuar sale aunque el nombre no cambie. Sin nombre (`PLACE_NONE`),
  no sale.

## Adaptación a la pantalla de Nova

B2W2 lo dibuja en la pantalla de arriba (256×192); Nova tiene una sola de 320×180 a ×2 (640×360).
- Todo va en `%Escenario` (320×180, escala ×2), en píxeles de la DS.
- **Las bandas ocupan todo el ancho (320).** Estirarlas a ×1,25 deformaría los píxeles y centrarlas
  dejaría huecos a los lados, así que el script de gráficos **alarga la forma siguiendo su diagonal**
  (escalones de 16 px que suben o bajan uno): la de arriba por la derecha, donde no hay nada, y la de
  abajo por la izquierda. La placa es la misma pieza repetida en cada fila, así que solo se repite.
- **Arriba:** igual que en B2W2 (pegada arriba, escudo en (0, 0), nombre en (30, 3)).
- **Abajo:** pegada al borde de abajo: `%Inferior` está 12 px más arriba (192 − 180) y el icono de la
  estación, 64 px más a la derecha (ancla (290, 188) en vez de (226, 188)), en su esquina.

## Uso

`RpgMap` lo enseña solo al entrar en un mapa (`show_place_name`), con su `map_name`, su `name_icon` y la
estación del mundo (`RpgSeason.current()`). En el mapa:
- `map_name`, `name_icon` (los escudos de `graphics/ui/place_name/`), `show_map_name` (false = nunca);
- `place_display`: Nunca, Siempre (por defecto), Solo al continuar, Nunca al continuar. CONTINUAR del
  menú de inicio lo avisa con `RpgMapTravel.continuing` (lo pone `GameState.resume_location`);
- `name_popup_scene`: otra escena de cartel.

Desde código:

```gdscript
popup.show_name("Ciudad Hiún", load("res://graphics/ui/place_name/icon_city.png"))  # estación del mundo
popup.show_name("Ruta 19", load("res://graphics/ui/place_name/icon_route_19.png"), 2)  # en otoño
popup.is_showing(); popup.ocultar(); popup.finished  # señal al acabar
```

En la escena (todo editable en el inspector): `version` (B2 / W2: placas y color del nombre), las
texturas de las placas y de las estaciones, la posición del icono de la estación, el escudo genérico,
los colores del nombre, los fotogramas de cada fase (`fotogramas_preparar`, `_entrada`, `_espera`,
`_salida`, `_oculto`, y `fotogramas_por_segundo`) y los recorridos (`superior_desde`, `_balanceo`,
`_hasta` y los de la inferior). Los nodos: `%Superior` (con `%VentanaSuperior` → `%PlacaSuperior`,
`%Icon` y `%Name`) e `%Inferior` (con `%VentanaInferior` → `%PlacaInferior` y `%Estacion`). Las ventanas
recortan a su placa (`clip_children`) y el script mueve la placa al revés para que se quede quieta.

## Gráficos (`tools/rpg/build_place_name.py`)

En `graphics/ui/place_name/`:

| Archivo | De pokebw2 |
|---|---|
| `ventana_superior.png`, `ventana_inferior.png` | las formas (secuencias 0 y 1 de `006.nanr` con `007.ncer` y `008.png`), alargadas a 320 |
| `placa_{superior,inferior}_{b2,w2}.png` | el BG3 de cada versión en las filas de cada banda (0-39 y 152-191) |
| `banda_{superior,inferior}_{b2,w2}.png` | la banda montada en reposo (de referencia) |
| `estacion_{primavera,verano,otono,invierno}.png` | los iconos de la estación (celdas 2-5, `009.pal`) |
| `emblema_NNN.png` | el escudo de cada `name_icon` (archivo `NNN + 2`, `026.pal`): 11 ciudad, 15 vacío (cuevas, interiores…), 19 puente, 23-103 y 113/117 rutas, 107 pueblo |
| `icon_city`, `icon_none`, `icon_bridge`, `icon_town`, `icon_route_N` | los mismos escudos con nombre legible |
| `place_name.json` | posiciones, orígenes de las celdas, colores del nombre y la animación |

```
python3 tools/rpg/build_place_name.py [ruta de pokebw2]
godot --headless --editor --path . --script res://tools/battle/build_template.gd
```

## Prueba

`tests/test_nombre_lugar.gd` (sonda `tests/data/nombre_lugar_probe.gd.txt`): las posiciones de las dos
bandas fotograma a fotograma contra las de B2W2, que las placas no se muevan, la espera, la salida, el
icono de la estación (pedida y la del mundo), sin escudo, W2, las tres interrupciones, sin nombre,
`place_display` y la duración en tiempo real. `tests/test_town_travel.gd` lo prueba dentro del mapa.
