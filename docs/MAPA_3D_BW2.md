# Mapas 3D de Black 2 / White 2

Un mapa de B2W2 recreado en Godot con sus propios recursos: los modelos del mapa, sus texturas, los
edificios y objetos (props), el terreno (alturas y colisiones) y la cámara del campo. El primero es
**Ciudad Hiún** (Aspertia City, `aspertia_city`).

![Ciudad Hiún](screenshots/mapa3d_ciudad_hiun.png)

## Probarlo
- **Partida nueva:** tras la presentación (elegir chico o chica y nombre) la partida empieza en
  Ciudad Hiún 3D, delante de la puerta de la casa del jugador (casilla 47,762 mirando al sur: la de
  Vuelo de la zona, justo debajo del warp de `ZONE_ASPERTIA_CITY_2`, la casa). El mapa de inicio es
  `next_scene` de `NewGameIntro` (`scenes/system/new_game_intro.tscn`, o el `next_scene` del paso
  `IntroStepFinish`); para empezar en un mapa 2D se cambia ahí.
- En el juego: **F6 (DEBUG) > Mapas 3D > Ciudad Hiún**. Cruceta para andar, B para correr, A para
  hablar / Surf, Start para el menú. Esc vuelve a la escena de antes **solo si se abrió desde DEBUG**
  (o desde «Probar aquí» del editor de Nova); en una partida normal no saca del mapa.
- Desde Nova: pestaña Jugar (o Escenas > el menú DEBUG suelto) y lo mismo.
- Prueba: `tests/test_mapa3d_bw2.gd` (`godot --headless --path . res://tests/test_mapa3d_bw2.tscn`):
  además del mapa, los NPC, las sombras, hablar, el agua y Surf, el menú, guardar / continuar y que la
  presentación acaba en el mapa 3D.

## Qué hay en la plantilla
| Archivo | Qué es |
|---|---|
| `graphics/bw2_campo/maps/models/<trozo>/model.glb` | Modelo de cada trozo de la matriz (32×32 casillas) |
| `graphics/bw2_campo/maps/textures/<juego>/*.png` | Texturas del mapa que usan esos modelos |
| `graphics/bw2_campo/props/exterior/models/<lote>/<prop>/model.glb` | Edificios y objetos (casas, carteles, cielo, nubes...) y sus texturas en `props/exterior/textures/` |
| `graphics/bw2_campo/props/naturaleza/<nombre>/model.glb` | Árboles, hierba alta, flores y jardinera recortados de los trozos para pintarlos con el editor (`tools/rpg/build_bw2_naturaleza.py`, ver `docs/EDITOR_MAPAS_3D.md`) |
| `data/mapas3d/<zona>.json` | Terreno de cada trozo, cámara, color de fondo, casilla de llegada, nombre, música, cartel y clima de la zona |
| `audio/bgm/field/aspertia_city.ogg`, `data/music/aspertia_city.tres` | La música de Ciudad Hiún (`SEQ_BGM_SW_C_12`) y su `RpgMusicTrack` con el bucle |
| `scenes/maps3d/<zona>.tscn` | El mapa: los trozos (`Trozos`) y los props colocados (`Props`); se puede abrir y editar en Godot |
| `scripts/maps3d/mapa3d_bw2.gd` | `Mapa3DBW2`: terreno, cámara, jugador, aspecto de la DS |
| `scripts/maps3d/jugador3d_bw2.gd` | `Jugador3DBW2`: el jugador (billboard) andando por casillas |
| `scripts/maps3d/campo3d_bw2.gd` | `Campo3DBW2`: el juego encima del mapa (NPC, hablar, Surf, menú de Start, guardar / continuar) |
| `scripts/maps3d/personaje3d_bw2.gd` | `Personaje3DBW2`: un NPC (quieto, mirar alrededor, deambular) |
| `scripts/maps3d/billboard3d_bw2.gd` | `Billboard3DBW2`: un cuadro de píxeles que mira a la cámara (sombra, Pokémon de Surf) |
| `scripts/maps3d/sombra3d_bw2.gd` | `Sombra3DBW2`: la sombra de los actores |
| `scripts/maps3d/surf3d_bw2.gd` | `Surf3DBW2`: agua, orillas y Surf |
| `graphics/bw2_campo/effects/kage.png` | La textura de la sombra de B2W2 |
| `scripts/maps3d/warps3d_bw2.gd`, `scripts/maps3d/transicion_bw2.gd` | `Warps3DBW2` y `TransicionBW2`: entrar y salir por los warps (ver «Warps») |
| `data/mapas3d/aspertia_gate.json`, `data/mapas3d/route_19.json` (y sus escenas) | El acceso a la Ruta 19 (interior) y la Ruta 19 |
| `audio/sfx/field/warp_salida.ogg`, `warp_acceso.ogg` | `SEQ_SE_KAIDAN` y `SEQ_SE_FLD_102` |
| `scripts/maps3d/terreno_editable_bw2.gd` | `TerrenoEditableBW2`: la capa de terreno editable (el nodo `TerrenoEditable` de la escena, ver abajo) |

Todo lo genera `tools/rpg/build_bw2_mapa3d.py` desde `../pokebw2/res/field` (no se edita a mano;
si hace falta cambiar algo, se cambia el script y se vuelve a generar):

```
python3 tools/rpg/build_bw2_mapa3d.py                          # Ciudad Hiún
python3 tools/rpg/build_bw2_mapa3d.py --zona aspertia_gate     # el acceso a la Ruta 19 (interior)
python3 tools/rpg/build_bw2_mapa3d.py --zona route_19          # la Ruta 19
godot --headless --editor --path . --script res://tools/battle/build_template.gd
```

Con `--solo-lugar` solo toca la música de la zona y añade al JSON que ya hay el lugar (música,
cartel, clima; ver «Lugar, música y clima») y los warps (ver «Warps»), sin regenerar lo demás ni
perder lo editado en Nova.

Interiores y accesos: su matriz es de un solo mapa y no trae `zones` (todo es de la zona) y sus props
son de `props/interior/` (el lote del área es `FIELD_PROPS_INTERIOR_...`). Como hay lotes con el
mismo nombre fuera y dentro, el índice de props va por `exterior/<lote>` e `interior/<lote>`.

Un trozo cargado desde otra zona se dibuja con el juego de texturas del área del jugador (como en
B2W2): si es distinto del suyo, su copia va en `mapas/<juego>/<trozo>/`, para no cambiarle el aspecto
al mapa que lo tiene como propio (p. ej. los trozos de la Ruta 19 vistos desde Ciudad Hiún y al
revés). Un prop que comparten varios lotes y ya está copiado no se vuelve a copiar (se quedaría con
las texturas del otro lote).
Si `pokebw2` no está al lado del repositorio (un worktree), se le dice dónde con `POKEBW2=<ruta>`.

`--zona` es el nombre de `res/field/zones/<zona>.json`; `--vecinos N` carga también los trozos de
alrededor (1 por defecto). Cada zona que se genere sale sola en DEBUG > Mapas 3D. De momento solo
está probada Ciudad Hiún; otras zonas pueden necesitar lo de «Lo que falta» (capa 2, animaciones).

## Cómo lo hace B2W2 y cómo se replica
### Modelos y texturas
- pokebw2 ya trae cada trozo del archivo `a/0/0/8` como `.glb` (`res/field/maps/models/`) con
  rutas relativas a sus PNG; el script los copia con la misma estructura de carpetas.
- Los materiales son **sin iluminación** (`KHR_materials_unlit`) con **color por vértice**, que es la
  luz que la DS lleva horneada, y las texturas usan muestreo **NEAREST**.
- **Repetición por eje: repetir, espejo o recortar.** La DS refleja mucho las texturas (tejados,
  fachadas, el gimnasio: una textura pequeña reflejada cubre el doble) y mezcla modos por eje. Godot
  no tiene el espejo y solo un modo para los dos ejes, así que se veían mal. El generador guarda el
  modo de cada material (`repeticion` del JSON) y `Mapa3DBW2.material_ds` cambia cada material por
  un shader que lee el texel exacto (`texelFetch`) con el modo de cada eje, por el color de vértice;
  los texels transparentes no se dibujan y los translúcidos se mezclan.
- Todos los trozos cargados se dibujan con el **juego de texturas del área del jugador**
  (`areas/<área>.json`, `texture_set`): el de la Ruta 19 sale con las texturas de Ciudad Hiún, como
  en el juego.

### Props
- El GLB de cada trozo coloca sus props como nodos vacíos `bw2_prop_NNNN_id_XXXXX`; el número final
  es el `res_id` del modelo, que se busca en el **lote de props del área**
  (`prop_bundle`, `res/field/props/exterior/models/<lote>/*/data.json`).
- Se colocan en la escena con su posición (centro del trozo + traslación del nodo) y su giro en Y.

### Terreno
- `terrain_0.csv` tiene, por casilla, una forma (plano o dos triángulos), el índice de pendiente y el
  de altura, y el tipo de casilla. El script lo convierte a planos `[nx, ny, nz, desplazamiento]` con
  las tablas `MAP_HEIGHT_SLOPE_TABLE` y `MAP_HEIGHT_OFFSET_TABLE` de
  `src/ov036/field_map_chunk_height.c`.
- `Mapa3DBW2.terreno_en(pos)` es `FieldChunkAccessor_GetTerrainCore`: elige el plano (o la mitad del
  corte según la diagonal) y calcula `altura = -(desplazamiento + nx·x + nz·z) / ny`, con x y z
  relativos al centro del trozo. Escaleras y rampas salen con su altura exacta.
- **Colisión** (`MapTile_BlocksCollision`, `src/ov036/map_attr.c`): bloquea si el tipo es
  `0xffffffff`, si su clase (16 bits de abajo) es `0xff` o si tiene el flag de colisión
  (`TILE_FLAG_COLLISION`, bit 0 de los 16 de arriba). Fuera de los trozos cargados también bloquea.

### Capa de terreno editable
Los trozos son una malla fija; para levantar montañas, acantilados, rampas o escaleras, pintar el
tipo de suelo o ampliar el mapa en celdas vacías de la matriz, el editor de mapas 3D de Nova pinta una
**capa por casillas** que va en la propia escena: el nodo `TerrenoEditable` (`TerrenoEditableBW2`),
con `casillas` (5 enteros por casilla: x, z, altura, forma y tipo de B2W2) y `texturas` (el juego de
texturas del área). Formato y pinceles: `docs/EDITOR_MAPAS_3D.md`, «Terreno».

![Terreno editable en el juego](screenshots/mapa3d_terreno_editable.png)

- **Malla**: al cargar, `Mapa3DBW2._ready` llama a `TerrenoEditableBW2.construir` con la altura de los
  trozos. Tapas con la textura del material (o `kaidan01a` en las escaleras, y las capas `kusa_ec2` y
  `kusa_ec1` encima de la hierba alta), y paredes donde la vecina queda más baja: `yamagake01` con el
  borde de hierba `gake1_1` arriba (`gake1_3` en el camino; como los acantilados de los trozos); junto a
  una celda vacía la pared baja 16. 1 texel = 1 unidad, como en B2W2, y el material de la DS
  (`Mapa3DBW2.material_ds`). Con **bordes automáticos** (`bordes`, por defecto sí): la orilla del agua
  (`kawa_fuchi.1` animada y `shore01`), la hierba sobre el camino y la arena (`michi01a`), el bordillo de
  la baldosa (`C12_tile04`) y el pie de roca `gake01a` de las paredes, como los montan los trozos
  (`docs/EDITOR_MAPAS_3D.md`, «Bordes automáticos»). La capa se construye antes de las animaciones de
  patrón, así su orilla se anima como la de los trozos.
- **Altura y tipo**: `Mapa3DBW2.terreno_en` mira primero la capa; si la casilla no es suya, los
  trozos (`terreno_base_en`, el cálculo de antes). Las rampas y escaleras suben en línea hasta la
  altura de la vecina hacia la que miran. `bloquea` no cambia: usa el tipo que da `terreno_en`
  (roca = flag de colisión; agua con el flag de agua para el surf; hierba alta con el de encuentro).
- **Paso** (`Mapa3DBW2.puede_pasar`): si alguna de las dos casillas es de la capa, no se cruza un
  desnivel de más de 8 en ninguna de las dos esquinas del borde común (`TerrenoEditableBW2.permite_paso`):
  un acantilado de 16 no se sube ni se baja, un escalón de 8 sí, y una rampa o escalera solo por sus
  extremos. Entre casillas de los trozos no cambia nada.
- El editor tiene una copia de este cálculo (`CapaTerreno3D`); `tests/test_terreno_editable_3d.gd`
  comprueba que el editor y el juego dan las mismas alturas, tipos, paso y triángulos (vértices y uv).

### Cámara
`res/field/cameras/setups/<camera de la zona>.json` (la 0 en Ciudad Hiún):

| Valor | B2W2 | En Godot |
|---|---|---|
| Distancia | 237 | 237 (mismas unidades) |
| Inclinación (`pitch`) | 9688 / 65536 | 53,2° sobre la horizontal |
| Medio campo de visión (`fov`) | 3640 / 65536 | 20°: 40° vertical, ajustado para la escala del jugador (ver Jugador) |
| Objetivo | el jugador + (0, 4, 0) | igual |
| Cerca / lejos | 1 / 1024 | igual |

El ojo es `objetivo + distancia · (sin yaw · cos pitch, sin pitch, cos yaw · cos pitch)`
(`FieldCameraApply_TransRot`, `src/ov036/field_camera.c`). La DS es 4:3 y Nova 16:9: se conserva el
campo vertical, así que se ve lo mismo de arriba abajo y algo más a los lados.

### Jugador
- Billboard como los actores de B2W2 (`BillboardActorScene_Draw`, `src/gfl/billboard.c`): mira
  siempre a la cámara (es el hijo `sprite` de `Jugador3DBW2`; el nodo es el pie del jugador).
- **Tamaño:** B2W2 usa un cuadro de ±1 con escala 2 (`BILLBOARD_SCALES[0]`) en una escena de escala
  7: 28 unidades para un sprite de 32 px (0,875 por píxel). En la DS eso es casi 1 píxel de
  pantalla por píxel del sprite; aquí casi nunca sale entero (1,8 a 360 líneas, como en la pestaña
  Jugar de Nova; 3,65 a 720), y sin entero el pixel art se ve o redimensionado (píxeles de distinto
  tamaño) o desproporcionado (si se redondea solo el sprite). Por eso **se ajusta el campo de
  visión** (`Mapa3DBW2._ajustar_campo_de_vision`): sin mover la cámara (misma posición, inclinación
  y perspectiva que B2W2, solo otro encuadre) se amplía o reduce la imagen hasta que el tamaño de
  B2W2 dé el entero más cercano (2 a 360 líneas, con un encuadre un 10 % más cerrado; 4 a 720).
  El jugador queda en la proporción exacta de B2W2 respecto al mapa, con el texel exacto (sin
  filtrar) y el pie alineado a la rejilla de la pantalla: cada píxel de la hoja es un cuadrado
  igual. `Mapa3DBW2.escala_sprite` fuerza otra escala (y el encuadre que le toca).
- **Profundidad:** el billboard se inclina hacia atrás con la cámara y su cabeza se metía en el
  edificio de detrás. B2W2 dibuja los actores con la proyección movida hacia la cámara
  (`objectProjectionMatrixOffset`, `FieldRenderPhase2_Fieldmap` en `src/ov036/fieldmap.c`); aquí el
  sprite se acerca 28 unidades a la cámara por la línea de visión y se encoge en la misma
  proporción, así que se ve en el mismo sitio y del mismo tamaño, pero por delante de la pared.
- La hoja es la de Nate o Rosa (`graphics/characters/bw2/`, según `PlayerData.appearance`), 3×8.
- Anda por casillas: 16 fotogramas por casilla (B2W2 hace 8 a 30 por segundo), 8 corriendo con B;
  al pulsar otra dirección primero se gira. La altura sigue al terreno en cada fotograma.

### Resolución (`Mapa3DBW2.resolucion`)
- **VENTANA** (por defecto): el 3D a la resolución real de la ventana (la interfaz 2D sigue escalada
  como siempre) con antialiasing 4× en los bordes; las texturas siguen sin filtrar. Es como verlo en
  la DS pero nítido. Al salir del mapa se deja el escalado como estaba. **Dentro de la pestaña Jugar
  de Nova** se queda en JUEGO: allí la ventana real está escondida y mide 64×64 (Nova recibe el
  viewport a la resolución del juego y lo escala por enteros), y con ella el zoom salía casi ×3.
- **JUEGO**: a la resolución interna del proyecto (640×360), ampliada sin filtrar.
- **DS**: a 320×180 ampliado ×2: el pixelado de las 192 líneas de la DS.
- Fondo: el color `clear` del tramo de día de las luces del área (`res/lighting/field/<lights>.json`).

## El juego sobre el mapa (Campo3DBW2)

![NPC y sombras](screenshots/mapa3d_npc_sombras.png)

`Mapa3DBW2` crea al final de su `_ready` un `Campo3DBW2` (hijo `Campo`). Reutiliza las piezas del
overworld 2D que no dependen de `RpgMap`: la caja de mensajes (`RpgMessageBox`), la de Sí / No de los
scripts (`PksChoiceBox`), el menú de Start (`RpgStartMenu`) y las pantallas (mochila, Pokédex, PC,
guardar, opciones, DEBUG). Mientras hay un mensaje, el menú o una pantalla, el jugador
(`Jugador3DBW2.bloqueado`) y los NPC se paran.

- **Paso:** `Mapa3DBW2.puede_pasar(desde, hacia)` sigue siendo el único sitio que decide; ahora es
  `not bloquea(hacia) and campo.permite_paso(desde, hacia)`. Quien se mueve es quien está en
  `desde`: el jugador entra al agua solo surfeando y a tierra solo a pie; los NPC nunca al agua;
  nadie a una casilla ocupada (la del jugador, la de un NPC o la que este deja mientras anda).
- **Menú de Start:** POKéDEX, MOCHILA, PC, GUARDAR, OPCIONES, DEBUG y SALIR.
- **Guardar / Continuar:** GUARDAR apunta en la partida este mapa, la casilla, la dirección y si se
  surfea (`PlayerData.location_*` y el flag `mapa3d_surfeando`; `GameState.save_game` solo lo hace
  con un `RpgMap`). Continuar (`GameState.resume_location`) vuelve al mapa 3D y el campo pone al
  jugador donde guardó (y surfeando si lo estaba). Guardar desde DEBUG > Partida no apunta el sitio
  en el mapa 3D.

### Personajes (NPC)
Van en la escena bajo el nodo **`Personajes`** (no en `Props`, que es lo que edita el editor 3D de
Nova), cada uno un `Node3D` con el script `Personaje3DBW2`:

| Propiedad | Qué es |
|---|---|
| `graficos` | Un `RpgObjectGraphics` de `data/characters/bw2/` (hoja 3×4 de B2W2 en el orden de Nova) |
| `en_casilla`, `mirando` | Casilla del mundo donde empieza y hacia dónde mira |
| `comportamiento` | QUIETO (`MOVE_CODE_NONE`), MIRAR (se gira al azar), DEAMBULAR (`MOVE_CODE_WALK_RANDOM`: pasos al azar sin salir de `radio` casillas) |
| `mensaje` | Lo que dice (`{nombre}` = el del jugador; un párrafo en blanco separa páginas) |
| `semilla` | Semilla de sus decisiones al azar (0 = distinta cada vez) |
| `cartel` | Es un cartel: no se ve ni se gira; A delante lee `mensaje` (el dibujo es el tile o el prop de la casilla) |

Es un `Jugador3DBW2` con otro `_physics_process`: el mismo billboard (texel exacto, escala entera,
pie en la rejilla, adelanto hacia la cámara), la misma sombra y los mismos pasos (16 fotogramas por
casilla). Todos van a la escala del jugador (`ajustar_a_pantalla(cam, alto, escala_fija)`), así que
todos los personajes tienen el mismo tamaño de píxel. Esperas entre movimientos: 32, 64, 96 o 128
fotogramas. Hablar: A mirando a un NPC → si estaba andando acaba el paso, se gira hacia el jugador
y dice su mensaje. Ciudad Hiún trae cuatro de prueba: el Vecino (quieto, 43,763), el Joven (quieto,
39,764), la Chica (deambula, 45,752) y el Montañero (mira alrededor junto al estanque, 50,765).

### Sombras
Como `fldeff_shadow.c`: B2W2 pone a cada actor un billboard con la textura `kage` (recurso 47 del
archivo de efectos del campo, `res/field/effects/field_effect/047/kage.png`: 16×16, una elipse de
14×9 gris (66, 66, 66)) a opacidad 19/31, en la posición del actor + 1 en Y, y lo esconde mientras
el actor no puede tenerla. Ese billboard es del tipo `BILLBOARD_ACTOR_TYPE_FACE_CAMERA_Y_FLAT`
(`FldeffShadow_Init`): **tumbado en el suelo**, solo girado en horizontal hacia la cámara, de 16 × 16
unidades (escala 1 en la escena de efectos, `FIELD_EFFECT_SCALE` 8, con el cuadro de ±1), y se dibuja
con la mitad del adelanto de los actores (`objectProjectionMatrixOffset / 2`). Aquí es
`Sombra3DBW2` (hijo `Sombra` del actor): un cuadro tumbado de una casilla bajo los pies, acercado a la
cámara 1 unidad y encogido en la misma proporción (se ve en el mismo sitio y tamaño), con la
profundidad de un plano vertical por el pie adelantado `Sombra3DBW2.PLANO` (2, la mitad que los
actores, como los efectos de B2W2): por delante del suelo de alrededor y detrás del personaje. (Antes iba de pie mirando a la
cámara, como un sprite: la elipse subía por detrás de las piernas y los personajes parecían
flotar.) A diferencia de B2W2, que la centra en los pies (la elipse asoma por delante), Nova la
lleva 2,5 unidades hacia atrás, alejándose de la cámara (`Sombra3DBW2.atras`; 0 = como B2W2): el borde
de delante de la elipse queda 2 píxeles por delante de los pies. Como en B2W2, todas las sombras se
giran con la misma dirección (la de la cámara hacia su objetivo), no hacia la cámara desde cada
actor: si no, las de los NPC a los lados de la pantalla salían torcidas. Sigue la altura del terreno (la del pie) y no sube
con los saltos; surfeando se esconde.

### Agua y Surf

![Surf en el estanque](screenshots/mapa3d_surf.png)

En B2W2 el agua lleva `TILE_FLAG_WATER` (0x2 en los 16 bits de arriba del tipo de casilla). En el
estanque de Ciudad Hiún hay dos tipos: el agua (`0x56003d`: flags agua + encuentros + reflejo, clase
0x3d, la de estanques; **no** bloquea) y la orilla (`0xc30041`: con colisión, clase
`TILE_CLASS_SURF_EDGE`), una franja de una casilla entre la tierra y el agua. `Surf3DBW2`:

- `es_agua` = flag de agua y no bloquea; `es_orilla` = clase 0x41 / 0x44; a pie no se entra al agua.
- **Empezar** (`CheckSurfHeightAllow` + `CheckSurfBeginTiles`): A mirando al agua o a una orilla,
  sin surfear, desde una casilla que no bloquea y con el agua a la misma altura o menos de 20 por
  debajo. Si el equipo tiene un Pokémon que sabe Surf (o el flag de DEBUG **«surf_sin_pokemon»**):
  «El agua es de un azul intenso. ¿Quieres usar Surf?» (Sí / No); si no, solo la primera frase.
  Con Sí: «¡X ha usado Surf!», el Pokémon aparece en el agua, 15 fotogramas y el jugador salta
  (`FieldSurfTCB_Callback`): una casilla, o dos por encima de la orilla.
- **Surfeando** solo se anda por el agua, con la hoja `graphics/characters/bw2/<nate|rosa>/surf.png`
  sobre el Pokémon (`graphics/field_effects/surf_blob.png`, el del Surf 2D de Nova), que se mece
  como allí (`UpdateBobbingEffect`: un píxel cada 4 fotogramas, cambia de sentido cada 16).
- **Bajar** (`EventSurfExit`): al empujar hacia tierra (ni colisión ni agua; por encima de la
  orilla si la hay) se baja de un salto.

## Lugar, música y clima
Lo que en los mapas 2D son `environment`, `weather`, `weather_fade_time` y el grupo «Lugar» de
`RpgMap` (`map_name`, `name_icon`, `show_map_name`, `name_popup_scene`, `music`) en `Mapa3DBW2` es
su grupo «Lugar» del inspector. Lo que se deja vacío (o en «Del JSON») sale del JSON del mapa, que
el generador copia de la zona de B2W2 (`res/field/zones/<zona>.json`):

| Export | Del JSON | De la zona de B2W2 | Qué hace |
|---|---|---|---|
| `nombre_lugar` | `nombre` | `place` (`PLACE_ASPERTIA_CITY`) | Nombre del cartel |
| `icono_lugar` | `icono_nombre` | `name_icon` (11) | Escudo: archivo `name_icon + 2` de `field_place_name` (`Mapa3DBW2.icono_de_b2w2`: 11 -> `emblema_011.png`, de `tools/rpg/build_place_name.py`) |
| `mostrar_nombre` | | | Con `false` no sale nunca (como `show_map_name`) |
| `cartel` | `cartel` | `place_display` (1) | 0 nunca, 1 siempre, 2 solo al continuar, 3 nunca al continuar |
| `escena_cartel` | | | El cartel de dos bandas de B2W2 (`RpgMapNamePopup`, ver `docs/NOMBRE_LUGAR.md`); vacío = `scenes/ui/map_name_popup.tscn` |
| `musica` | `pista_musica` (o `musica` en `MUSICA_BW2`) | `bgm` (`SEQ_BGM_SW_C_12`) | `RpgMusicTrack` del mapa |
| `clima`, `fundido_clima` | `clima` | `weather` (0) | `RpgWeather.Kind` (0 despejado, 1 nieve, 2 lluvia...: `CLIMAS` del generador) |
| `entorno` | | | `ground` / `cave` / `indoor`: transición de los combates de entrenador |

Al llegar al mapa (`Mapa3DBW2._al_llegar`, como `RpgMap._ready`):
- **Clima:** se borran los temporales y el clima de script (no al volver de un combate) y se pone el
  que toca: DEBUG > Clima (flag `weather_override`), el de script (`NovaScript.map_weather`, que ahora
  acepta también el mapa 3D; `setweather`) o el del mapa. `refresh_weather()`,
  `refresh_weather_with_fade()` y `current_weather()` se llaman igual que en `RpgMap` (el menú DEBUG
  los usa). `RpgWeather` va en **modo pantalla**: sin `Camera2D`, las partículas van en su propia
  `CanvasLayer` (capa 6, bajo la capa de pantalla del clima) con la transformación que haría la
  cámara, centrada en el jugador (`centro_clima`: su X-Z) y con el zoom de sus pies
  (`zoom_clima`: píxeles por unidad, ~2,3 a 360 líneas); así la lluvia se queda en su sitio al andar.
  Con la resolución DS el clima se dibuja a la de la ventana (como la caja de mensajes), encima.
- **Música:** `RpgMusic.play` con la del mapa, también al volver de un combate (como el 2D, que la
  vuelve a poner tras la del combate).
- **Cartel:** como B2W2 (`src/ov036/field_place_name.c`). Al entrar (`PlaceName_OnZoneChange`) solo si
  el nombre es otro que el último enseñado (`IsLocNameIdxChanged`; `RpgMapTravel.last_place_name`, el
  mismo del 2D) y la regla lo permite (`CheckPopupPlaceNameDispAuto`); al continuar la partida
  (`BeginContinuePlaceNameDisp`; lo avisa `RpgMapTravel.continuing`, que pone `GameState.resume_location`) sale aunque el nombre sea el mismo; al volver de un combate no. `mostrar_lugar(continuando,
  forzar)` lo enseña a mano (`forzar`: `BeginForcePlaceNameDisp`, sin mirar la regla).

La música de Ciudad Hiún la toca `tools/rpg/nds_sseq.py` (el mismo que la de Pueblo Arcilla y la
Ruta 1) desde las secuencias de `res/sound`: introducción + una vuelta del bucle (vuelve a 5,58 s).
Para otras zonas el generador hace lo mismo con su `bgm`; un JSON sin `pista_musica` busca la pista en
`MUSICA_BW2` (nombre de B2W2 -> `.tres`) y, si no la hay, sigue la música que suene.

## Warps: interiores, accesos y rutas
`Warps3DBW2` (`scripts/maps3d/warps3d_bw2.gd`, lo crea `Campo3DBW2`) entra y sale de los mapas como
B2W2. Los warps salen de `res/field/events/<zona>.json` (`ZoneWarp`, `include/field/zone.h`) al
`warps` del JSON: casilla, ancho y alto, zona y warp de destino, dirección y tipo:

| `tipo` | B2W2 (`WARP_TRANSITION_*`) | Se coge | Al salir | Al llegar |
|---|---|---|---|---|
| `felpudo` | `MAT` (1) | sobre él, empujando contra la pared al revés de su dirección | música, `SEQ_SE_KAIDAN`, transición | transición; se queda sobre el felpudo |
| `entrar` | `WALK_IN` (4, y 2) | empujando contra él desde delante | música, un paso dentro, `SEQ_SE_KAIDAN`, transición | transición y un paso hacia delante |
| `puerta` | `DOOR` (3) | igual | un paso dentro, música, transición (sin la animación de la puerta aún) | transición y un paso |
| `acceso` | `GATE` (6) | pisándolo | música, `SEQ_SE_FLD_102`, transición del edificio | transición del edificio |
| `ninguno`, `baldosa` | `NONE` (0), `WARP_PAD` (5) | pisándolo | como el felpudo | como el felpudo |

Cuándo (`src/ov036/fieldmap_event.c`): empujando contra una casilla que no deja pasar
(`CheckWallWarpEvent`; el jugador lo avisa con su señal `choque`), el felpudo bajo los pies o el warp
de delante, si se empuja al revés de la dirección del warp (`CheckWarpDirectionMatch`); los de pisar,
al acabar el paso. Un warp de varias casillas lleva a la misma columna del de llegada
(`ZoneWarp_CalcPosWeightBitsGrid`). La salida pone ya la música del destino (`FieldSnd_SetZoneBGM`)
y la llegada enseña el cartel del lugar al acabar (`EventWarpSequenceIn_ShowPlaceName`). Un warp a un
mapa que aún no se ha generado no hace nada (como uno sin destino en B2W2).

La transición (`TransicionBW2`, `scripts/maps3d/transicion_bw2.gd`) la eligen las tablas de
`EventGameTransition_LookupExitEffect` / `LookupEntranceEffect` (`src/ov036/field_transition.c`) con
el tipo de efecto de las dos zonas (`efecto_transicion` del JSON, el `transition` de la zona): de una
ciudad o ruta (0) a un acceso (2), la **cortinilla** hacia donde mira el jugador al salir y el
**fundido a negro** al entrar; del acceso a la ruta, al revés. Las cortinillas son las de
`src/system/wipe_sub.c` (líneas que tapan desde arriba o abajo, un rectángulo que crece o encoge de
lado) en 6 pasos de un fotograma; los fundidos, 8 fotogramas.

Ejemplo, de Ciudad Hiún a la Ruta 19 por su acceso (`tests/test_warps3d_bw2.gd`):
1. En Ciudad Hiún, empujando hacia arriba contra la entrada (52-54, 710): música del acceso, un paso
   dentro, sonido y cortinilla hacia arriba.
2. En el acceso, sobre el felpudo de la misma columna (5, 14) mirando al norte, fundido desde negro y
   sin cartel (`place_display` 0).
3. Arriba hasta el felpudo del norte (4-6, 1) y contra la pared: música de la Ruta 19 (la de la
   estación), sonido y fundido a negro.
4. En la Ruta 19, cortinilla hacia arriba, un paso al norte de la puerta (53, 702) y el cartel.

## Piezas planas
Árboles, estatuas, banderas y otros adornos son en B2W2 tarjetas planas fijas dentro del modelo
(planos verticales cruzados y capas horizontales); ningún modelo de mapa o prop tiene nodos que
miren a la cámara. Se ven igual que en la DS, pero hacia los lados de la pantalla la perspectiva
los enseña de canto, y a 16:9 se ve más de los lados que en la 4:3 de la DS.

## Usar una MO y encontrar un objeto (poses del jugador)
Como B2W2 (global_10000: «¡X usó Surf!», `PlayerSetSpecialSequence 128` + movimiento 162,
`PlayHMCutInEffect`, `PlayerSetSpecialSequence 8`): `Campo3DBW2.usar_mo(movimiento)` hace la **pose
«mo»** del jugador (saca y alza la Poké Ball: `Jugador3DBW2.reproducir_pose`), el **corte con el
Pokémon** que sabe la MO (`CorteMOBW2`) y vuelve a su hoja (`terminar_pose`); el Surf lo usa antes de
saltar al agua.
- Las poses son tiras de fotogramas **en el orden en que se ven**, en
  `graphics/characters/bw2/<nate|rosa>/pose_mo.png` (4 × 32×32, OBJ_CODE_237 / 246) y `pose_objeto.png`
  (2 × 32×32, OBJ_CODE_234 / 243), con su ritmo en `data/characters/bw2/poses.json` ([fotograma, ticks a
  30 fps], de los juegos de animaciones 11 y 7 de B2W2). Para cambiar una pose basta otra hoja con el
  mismo orden de fotogramas. Las genera `tools/rpg/build_bw2_overworld.py`.
- **El corte** es una aproximación: en B2W2 es una escena 3D propia (`fld3d_ci.c`, el sprite del Pokémon
  como textura, partículas y fundidos); aquí, una banda con el Pokémon animado que entra, se queda
  mientras suena su grito y sale (`scripts/maps3d/corte_mo_bw2.gd`, tiempos y colores exportados).
- **Encontrar un objeto** (`finditem` de los scripts `.pks`, mapas 2D): mientras sale «¡X encontró
  Y!» el jugador alza el objeto (pose «objeto», solo con gráficos de B2W2: `ObjectEvent.reproducir_pose`;
  B2W2 la pide con `PlayerSetSpecialSequence 16` + movimiento 154 en global_7000) y **encima se ve el
  icono del objeto** (esto B2W2 no lo hace; `ObjectEvent.mostrar_icono_encima`).

## Profundidad de los sprites (qué tapa a quién)
Los sprites (jugador, NPC, seguidores, la montura del Surf, la hierba al pisar) son billboards que
miran a la cámara: se inclinan hacia atrás y se meterían en lo que tienen detrás. B2W2 lo resuelve
moviendo solo la profundidad un poco hacia la cámara (`objectProjectionMatrixOffset`, los actores un
paso y los efectos medio). Aquí el sprite se queda en su sitio y su profundidad es la de un **plano
vertical por el pie**, adelantado hacia la cámara (`Billboard3DBW2.VERTEX_PLANO`, en el vertex shader:
la posición en pantalla no cambia, solo la z del clip):
- actores `Jugador3DBW2.PROFUNDIDAD` (4); la montura del Surf la mitad (queda siempre detrás del
  jugador); la hierba al pisar, 6 más que el actor (le tapa las piernas a quien está en ella);
- la sombra, la mitad (2): por delante del suelo, por detrás del actor;
- así una roca o un cartel que el jugador tiene delante lo tapan, y el edificio que tiene detrás no se
  le mete en la cabeza. (Antes se adelantaba el sprite entero 28 unidades por la línea de visión y se
  dibujaba encima de lo que tenía hasta casi dos casillas por delante.)
- **Trampa:** `VERTEX_PLANO` escribe `POSITION` siempre, también sin plano (`plano_activo` falso, la
  proyección de siempre). En cuanto un shader espacial usa `POSITION`, Godot hace
  `gl_Position = position` con `position` empezando en `vec4(1.0)`: si solo se escribe dentro del `if`,
  sin plano todos los vértices caen en el mismo punto y el cuadro no se ve. Así desaparecieron las
  sombras de los actores con el commit que trajo el plano (08efa5e5), porque la sombra no lo usaba; la
  prueba lo comprueba en el código del shader y mira, con la malla del mapa, que el suelo no la tape.

## Animaciones de patrón (flores, orillas, espuma, cascadas)
Como B2W2 (`FieldTerrainAnimator_LoadTexPat`, `field_ground_anime.c`): el área dice qué paquete usa
(`pattern_animation`); cada animación cambia, en bucle a 30 fotogramas por segundo, la textura del mapa
que se llama como su primera textura (`hana01.1`, `sea_simi.1`, `kawa_fuchi.1`…) por la de cada clave.
- El generador copia el paquete a `graphics/bw2_campo/mapas/animaciones_patron/<n>/` (cada fotograma en
  RGBA con su paleta JASC) con un `animaciones.json` (`duracion`, `objetivos`: `textura` y `claves`
  [fotograma, textura]) y pone `animacion_patron` en el JSON del mapa (también con `--solo-lugar`).
- En el juego lo hace `AnimacionesPatronBW2` (`scripts/maps3d/animaciones_patron_bw2.gd`), que crea
  `Mapa3DBW2`: busca los materiales de la DS con esa textura (trozos y props, también la naturaleza
  pintada en el editor y la orilla de la capa de terreno editable, que lleva el material en la malla y
  no como override) y les cambia el parámetro `textura`.
- **Floccesy Town** (`floccesy_town`, área de la Ruta 19): flores y orillas animadas.
  `python3 tools/rpg/build_bw2_mapa3d.py --zona floccesy_town`.

## Lo que falta
- Música por hora y la de la bici / Surf (`cycle_surf_bgm`); la de la estación sí (`pistas_musica`,
  la del calendario).
- Warps: la animación de las puertas (`EntranceEffect`, el prop de la puerta), la cámara de entrada
  (`WARP_TRANSITION_CAMERA`, los 57 y siguientes), las baldosas que giran y los interiores de las casas
  de Ciudad Hiún (sin generar: sus puertas aún no llevan a ningún sitio).
- Carteles y scripts sobre el mapa 3D (los de los mapas 2D de Nova aún no se usan aquí); los NPC de
  prueba solo dicen un mensaje (sin scripts `.pks`) y los de los JSON de eventos no se colocan.
- Animación del agua.
- El Pokémon de Surf es el de Nova (2D); en B2W2 es un modelo propio (`FldeffSurfPokemon`).
- Animaciones SRT de texturas (el agua que se desplaza: `srt_animation` del área, `effects/area_anime_srt/<n>.nsbta`).
  Las de patrón ya están (ver «Animaciones de patrón»).
- Luces de los actores por hora del día y bordes (`edge_colors`): los actores van sin sombrear.
- Capa 2 del terreno (`terrain_1.csv`, los 60 trozos `GC` con puentes) y saltos de salientes.
- Límites de la cámara (`cam_bound` de la zona; Ciudad Hiún no tiene).

## Suelo: hierba alta, sonido y encuentros
Como B2W2 (`fldeff_grass.c`, `ActorTerrainEffect_TallGrass` en `src/ov012/field_actor_tool.c`): al
pisar una casilla de hierba (flag `0x20` del tipo de casilla) sale un billboard de 32×32 que hace su
animación (4 cuadros de 3, 3, 3 y 4 fotogramas a 30; la hierba muy alta, 2 cuadros alternos) y se
queda en su cuadro de reposo hasta que el actor sale de la casilla. Al ir hacia el norte se lanza al
terminar el paso. Lo hacen el jugador y los NPC. B2W2 no pone sonido a la hierba.

- **Personalizable**: cada tipo de suelo es un `EfectoSueloBW2` (`scripts/maps3d/efecto_suelo_bw2.gd`):
  clases de casilla y flags a los que se aplica, su animación (un `SpriteFrames` con una animación por
  estación —primavera, verano, otono, invierno— y la duración de cada cuadro), cuadro de reposo,
  posición, escala, **sonido** opcional y tipo de **encuentro** (`grass`, `dark_grass` para dobles, o
  nada). La lista del mapa es un `EfectosSueloBW2` (`Mapa3DBW2.efectos_suelo`; por defecto
  `data/efectos_suelo/bw2.tres` con los 8 tipos de hierba de B2W2, que genera
  `tools/rpg/build_bw2_efectos_suelo.py`). Para una hierba nueva: un `.tres` más en la lista.
- **Hierba colocada en el editor**: un modelo con `tipo_casilla` en su `data.json` (la hierba alta de la
  paleta lleva `0x240004`: hierba con encuentros) pone ese tipo en su casilla; el editor lo apunta al
  guardar en el JSON del mapa (`tipo_casilla_modelos`) y `Mapa3DBW2.tipos_de_props` lo aplica.
- **Encuentros salvajes**: `Suelo3DBW2` usa `RpgEncounters` (las tasas y la tabla de B2W2 del 2D) con la
  tabla del mapa (`Mapa3DBW2.tabla_encuentros`; Ciudad Hiún lleva `data/encounters/pueblo_prueba.tres`,
  la hierba de la Ruta 19) y también al surfear. `Campo3DBW2.combate_salvaje` lanza el combate con la
  música y la transición de B2W2 y, al acabar, se vuelve al mapa 3D en la misma casilla. El combate
  sale fundiendo a negro y el mapa 3D aclara la pantalla al llegar (`Campo3DBW2._aclarar_al_llegar`,
  con `RpgMapTravel.next_arrival_fade`, como `RpgMap` en 2D); sin eso se quedaba en negro.
- **Combates pedidos desde fuera** (DEBUG > Combate): `Campo3DBW2.pedir_combate` los lanza con su
  transición y apunta este mapa para volver (antes el combate no sabía a qué mapa volver y acababa en
  el 2D de reserva, `map_test`).
- **Pokémon seguidores**: `Seguidor3DBW2` (ver `docs/FOLLOWERS.md`).
- Prueba: `tests/test_suelo3d_bw2.gd`.
