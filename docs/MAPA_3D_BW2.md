# Mapas 3D de Black 2 / White 2

Un mapa de B2W2 recreado en Godot con sus propios recursos: los modelos del mapa, sus texturas, los
edificios y objetos (props), el terreno (alturas y colisiones) y la cámara del campo. El primero es
**Ciudad Hiún** (Aspertia City, `aspertia_city`).

![Ciudad Hiún](screenshots/mapa3d_ciudad_hiun.png)

## Probarlo
- En el juego: **F6 (DEBUG) > Mapas 3D > Ciudad Hiún**. Cruceta para andar, B para correr y Esc para
  volver a la escena de antes.
- Desde Nova: pestaña Jugar (o Escenas > el menú DEBUG suelto) y lo mismo.
- Prueba: `tests/test_mapa3d_bw2.gd` (`godot --headless --path . res://tests/test_mapa3d_bw2.tscn`).

## Qué hay en la plantilla
| Archivo | Qué es |
|---|---|
| `graphics/bw2_campo/maps/models/<trozo>/model.glb` | Modelo de cada trozo de la matriz (32×32 casillas) |
| `graphics/bw2_campo/maps/textures/<juego>/*.png` | Texturas del mapa que usan esos modelos |
| `graphics/bw2_campo/props/exterior/models/<lote>/<prop>/model.glb` | Edificios y objetos (casas, carteles, cielo, nubes...) y sus texturas en `props/exterior/textures/` |
| `data/mapas3d/<zona>.json` | Terreno de cada trozo, cámara, color de fondo, casilla de llegada |
| `scenes/maps3d/<zona>.tscn` | El mapa: los trozos (`Trozos`) y los props colocados (`Props`); se puede abrir y editar en Godot |
| `scripts/maps3d/mapa3d_bw2.gd` | `Mapa3DBW2`: terreno, cámara, jugador, aspecto de la DS |
| `scripts/maps3d/jugador3d_bw2.gd` | `Jugador3DBW2`: el jugador (billboard) andando por casillas |
| `scripts/maps3d/terreno_editable_bw2.gd` | `TerrenoEditableBW2`: la capa de terreno editable (el nodo `TerrenoEditable` de la escena, ver abajo) |

Todo lo genera `tools/rpg/build_bw2_mapa3d.py` desde `../pokebw2/res/field` (no se edita a mano;
si hace falta cambiar algo, se cambia el script y se vuelve a generar):

```
python3 tools/rpg/build_bw2_mapa3d.py                          # Ciudad Hiún
godot --headless --editor --path . --script res://tools/battle/build_template.gd
```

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
  borde de hierba `gake1_1` arriba (como los acantilados de los trozos); junto a una celda vacía la
  pared baja 16. 1 texel = 1 unidad, como en B2W2, y el material de la DS (`Mapa3DBW2.material_ds`).
- **Altura y tipo**: `Mapa3DBW2.terreno_en` mira primero la capa; si la casilla no es suya, los
  trozos (`terreno_base_en`, el cálculo de antes). Las rampas y escaleras suben en línea hasta la
  altura de la vecina hacia la que miran. `bloquea` no cambia: usa el tipo que da `terreno_en`
  (roca = flag de colisión; agua con el flag de agua para el surf; hierba alta con el de encuentro).
- **Paso** (`Mapa3DBW2.puede_pasar`): si alguna de las dos casillas es de la capa, no se cruza un
  desnivel de más de 8 en ninguna de las dos esquinas del borde común (`TerrenoEditableBW2.permite_paso`):
  un acantilado de 16 no se sube ni se baja, un escalón de 8 sí, y una rampa o escalera solo por sus
  extremos. Entre casillas de los trozos no cambia nada.
- El editor tiene una copia de este cálculo (`CapaTerreno3D`); `tests/test_terreno_editable_3d.gd`
  comprueba que el editor y el juego dan las mismas alturas, tipos, paso y triángulos.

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

## Piezas planas
Árboles, estatuas, banderas y otros adornos son en B2W2 tarjetas planas fijas dentro del modelo
(planos verticales cruzados y capas horizontales); ningún modelo de mapa o prop tiene nodos que
miren a la cámara. Se ven igual que en la DS, pero hacia los lados de la pantalla la perspectiva
los enseña de canto, y a 16:9 se ve más de los lados que en la 4:3 de la DS.

## Lo que falta
- Música de la zona (`SEQ_BGM_SW_C_12`): la plantilla no trae la música de las ciudades.
- NPC, warps, carteles y scripts sobre el mapa 3D (los de los mapas 2D de Nova aún no se usan aquí).
- Animaciones de texturas (agua, flores: `maps/pattern_animations`, `srt_animation` del área).
- Luces de los actores por hora del día y bordes (`edge_colors`): el jugador va sin sombrear.
- Capa 2 del terreno (`terrain_1.csv`, los 60 trozos `GC` con puentes) y saltos de salientes.
- Límites de la cámara (`cam_bound` de la zona; Ciudad Hiún no tiene).
