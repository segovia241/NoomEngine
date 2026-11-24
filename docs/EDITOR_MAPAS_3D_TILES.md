# Editor de mapas 3D por tiles (como el 2D)

Objetivo: que un mapa 3D se haga **igual que uno 2D**: una rejilla de casillas donde se pintan
**tiles 3D** (suelo, agua con su orilla, montaña con su acantilado, rampa, hierba alta, árbol,
valla…), con **bordes automáticos** (autotile) que salen solos al pintar, **alturas por casilla** y la
**colisión que sale del tile**. Sin depender de los «trozos» horneados de B2W2 ni de Blender: los tiles
se crean dentro de Nova a partir de **PNG** (texturas o sprites 2D).

Este documento es el plan (fases, formato, decisiones) y, al final, el estado de cada fase.

## 1. Lo que hay (análisis)

| Pieza | Dónde | Qué hace | Problema para «hacerlo como el 2D» |
|---|---|---|---|
| Trozos de B2W2 | `Trozos` de la escena, `data/mapas3d/<zona>.json` | Mallas fijas de 32×32 casillas con todo horneado (suelo, bordes, árboles, vallas) y su terreno (planos + tipo de casilla) | No se pintan: sus bordes, orillas y montañas son parte de la malla. Recortar / Restaurar solo quita cosas |
| Capa de terreno editable | `TerrenoEditableBW2` (juego) + copia `CapaTerreno3D` (editor) | Casillas con altura, material (7 fijos en `MATERIALES`), rampa/escalera y tipo de B2W2; paredes, bordes automáticos (`FRANJAS`, pie de las paredes) | Materiales **fijos en el código** (texturas de Ciudad Hiún); no se pueden crear tiles nuevos; código duplicado editor/juego |
| Props y Naturaleza | `Props`, `CatalogoModelos3D`, `build_bw2_naturaleza.py` | Modelos .glb sueltos; árboles y hierba recortados de los trozos con un script de Python | Hace falta un .glb para cada cosa; el pincel pone modelos, no tiles |
| Nuevo mapa | `NuevoMapa3D` | Mapa sin trozos: un rectángulo de la capa de terreno | Solo con los 7 materiales fijos |
| Interfaz | `EditorMapas3D` | Barra con 4 herramientas de props, otra fila con 11 pinceles de terreno + material + tamaño + paso + 2 casillas, paleta de modelos, inspector, panel de personajes | Opciones dispersas en dos filas, sin paleta de tiles, sin relleno ni rectángulo |

Lo que **se reutiliza**: la cámara de B2W2 y el jugador (`Mapa3DBW2`, `Jugador3DBW2`), `Campo3DBW2`
(NPC, Surf, hierba y encuentros: todo sale del **tipo de casilla** de B2W2), el material de la DS
(texel exacto), el cálculo de rampas, paredes y paso de la capa editable, el documento de la escena
(`Mapa3DDoc` con `TscnDocumento`), el historial (`Historial3D`: deshacer por texto de la escena), la
vista (`VistaMapa3D`: cámara, rayo, cursor), «Probar aquí», los personajes y los props.

## 2. Decisiones

1. **Un addon nuevo, `addons/nova_tiles3d/`**, compartido por Nova y por los juegos (los addons se
   copian a cada proyecto con sus `.uid`, `NovaTemplateSource.SOURCE_ADDON_DIRS`). Así el cálculo de
   la malla, la altura, el paso y el tipo **es el mismo código** en el editor y en el juego (sin la
   copia que tiene hoy la capa de terreno). No depende de nada de la plantilla.
2. **Tileset 3D = un JSON + una carpeta de PNG**, editable sin Godot (Nova no importa recursos del
   proyecto). Las texturas se cargan con `Image.load_from_file` en Nova y con `load()` en el juego.
3. **La malla se genera por código** (no `GridMap` ni `MultiMesh`): una `ArrayMesh` por mapa con una
   superficie por textura, como la capa de terreno actual. `GridMap` necesitaría un `MeshLibrary` con
   cada combinación de autotile × altura × rampa, y no sabe hacer paredes entre alturas ni bordes que
   dependen de las vecinas. Con la malla generada, las paredes, las rampas y los bordes salen de las
   vecinas, igual que en la capa de terreno. Para mapas grandes se trocea en bloques de 16×16 casillas
   (una `MeshInstance3D` por bloque; al pintar solo se rehacen los bloques tocados).
4. **Autotile 47 (blob) generado desde dos PNG**: la textura base se pinta en coordenadas del mundo
   (como B2W2: 1 texel = 1 unidad, una textura grande no se repite cada casilla) y **encima** un atlas
   de 47 piezas de borde (8 × 6 celdas) que genera Nova a partir del PNG del borde. Cada casilla elige
   su pieza por sus 8 vecinas (las diagonales cuentan solo si los dos lados lo hacen, el «blob» clásico);
   16 piezas = lo mismo sin diagonales. La pieza se dibuja un poco por encima (`ALZA`), como las franjas
   de la capa actual. Una vecina «es igual» si es del mismo tile (o de `une_con`) y está a la misma altura.
5. **Colisión y tipo desde el tile**: cada tile lleva su tipo de casilla de B2W2 (suelo, hierba alta con
   encuentros, agua de surf, roca que bloquea…) y los objetos (árbol, valla, roca) pueden bloquear. El
   juego no cambia: `Campo3DBW2`, el Surf y los encuentros leen el tipo como siempre.
6. **Convive con lo de ahora**: un mapa puede tener trozos, capa de terreno y tiles a la vez. Los tiles
   mandan en sus casillas (`Mapa3DBW2.terreno_en`: tiles → capa de terreno → trozos). Los mapas viejos
   no cambian. Los mapas nuevos de «Nuevo…» se crean por defecto con tiles.

## 3. Formato

### Tileset 3D: `data/tiles3d/<nombre>.json`
```json
{
  "nombre": "Básico",
  "carpeta": "res://graphics/tiles3d/basico",
  "texels": 1,
  "pared": "pared.png", "cornisa": "cornisa.png", "escalon": "escalon.png",
  "tiles": [
    {"id": 1, "nombre": "Hierba", "clase": "suelo", "tapa": "hierba.png", "tipo": 8388608},
    {"id": 4, "nombre": "Agua", "clase": "agua", "tapa": "agua.png", "fotogramas": 4, "fps": 4,
     "borde": "agua_borde47.png", "piezas": 47, "tipo": 5636157},
    {"id": 6, "nombre": "Montaña", "clase": "suelo", "tapa": "hierba.png", "pared": "roca.png",
     "cornisa": "cornisa_hierba.png", "tipo": 8388608},
    {"id": 20, "nombre": "Árbol", "clase": "objeto", "forma": "cruz", "sprite": "arbol.png", "bloquea": true}
  ]
}
```
- `clase`: `suelo` (tapa de la casilla), `agua` (suelo animado; su tipo lleva el flag de agua → Surf),
  `objeto` (va en la segunda capa de la casilla, encima del suelo).
- Suelo: `tapa` (PNG que se repite en el mundo, `texels` por unidad), `capas` (planos por encima, como
  la hierba alta: `[[png, altura]]`), `borde` (atlas de 47 o 16 piezas) y `une_con` (ids que no ponen
  borde), `pared` y `cornisa` (las caras del acantilado cuando la vecina queda más baja; si no tiene, las
  del tileset), `fotogramas` y `fps` (la tapa es una tira horizontal de fotogramas), `tipo` (de B2W2).
- Objeto: `forma` `cruz` (dos planos cruzados: árboles, flores), `plano` (uno, en medio: vallas,
  carteles), `bloque` (caja con `pared` a los lados y `tapa` arriba: rocas, cajas, setos); `sprite`, `alto`
  (unidades; por defecto el alto del PNG), `bloquea` y `tipo` (p. ej. hierba alta con encuentros).
- Los ids no cambian al borrar o reordenar tiles (las casillas guardan el id).

### Mapa: nodo `Tiles3D` de la escena
```
[node name="Tiles3D" type="Node3D" parent="."]
script = ExtResource("…")      ; res://addons/nova_tiles3d/capa_tiles_3d.gd
tileset = "res://data/tiles3d/basico.json"
celdas = PackedInt32Array(x, z, altura, suelo, objeto, …)
colisiones = PackedInt32Array(x, z, valor, …)   ; solo si hay
```
5 enteros por casilla, ordenadas por fila y columna: casilla del mundo (`x`, `z`), `altura` (unidades de
la DS, múltiplo de 8; 16 = una casilla), `suelo` (bits 0-15 id del tile; bits 16-18 rampa hacia 1 N,
2 E, 3 S, 4 O; bit 19 escalera) y `objeto` (id del tile objeto, 0 ninguno; bits 16-17 giro en cuartos de
vuelta). `colisiones`: 1 bloquea / 0 libre, encima de lo que diga el tile.

## 4. Generación de la malla (`MallaTiles3D`)
Por casilla, con las 8 vecinas:
1. **Tapa**: cuadro (o rampa) con la textura del tile en coordenadas del mundo; el agua anima la tira de
   fotogramas en el shader (`TIME`).
2. **Borde (autotile)**: si el tile tiene `borde` y alguna vecina es distinta, la pieza del atlas de su
   máscara, a `ALZA` sobre la tapa.
3. **Capas** (hierba alta): cuadros encima de la tapa a su altura.
4. **Paredes**: en cada lado cuya vecina está más baja (o vacía: baja 16), la `pared` del tile (o del
   tileset) con la `cornisa` arriba (8 de alto), uv en unidades del mundo.
5. **Rampas y escaleras**: como la capa de terreno (sube hasta la vecina hacia la que mira; la escalera
   usa `escalon`).
6. **Objetos**: cruz, plano o bloque centrados en la casilla, apoyados en la tapa.
Material: el de la DS (texel exacto, sin luz, repetición por eje, recorte del alfa) en un shader del
addon (`material_tiles_3d.gd`), con fotogramas para el agua.

## 5. Altura, paso y tipo
- `terreno_en(pos)` → `{altura, tipo, normal}` (rampa interpolada), igual que la capa de terreno.
- Paso: no se cruza un desnivel de más de 8 entre esquinas (acantilado de 16 no; escalón de 8 sí;
  rampa por sus extremos). Bloquea: el tipo del suelo o el objeto que bloquea, salvo `colisiones`.
- Agua: tipo con el flag de agua → `Surf3DBW2` (A mirando al agua; a pie no se entra).

## 6. Creador de tiles (en Nova)
Diálogo **Nuevo tile…** de la paleta: nombre, clase y PNG:
- **Suelo**: una textura (la tapa). Opcional: un PNG de **borde** (la tira del borde, de fuera hacia
  dentro de arriba abajo) → genera el atlas de 47 (o 16) piezas; y PNG de pared y cornisa (montaña).
- **Agua**: una textura o varias (fotogramas) + borde (la orilla) → tira animada + atlas.
- **Objeto**: un sprite → cruz, plano o bloque.
- Tipo de casilla con nombres (Suelo, Hierba alta, Agua (surf), Bloquea, Arena…).
Copia los PNG a `graphics/tiles3d/<tileset>/`, escribe el atlas y añade el tile al JSON. Lo mismo sin
interfaz: `GeneradorTiles3D` (lo usan la prueba y `tools/rpg/build_tiles3d_basico.gd`, que hace el
tileset **Básico** de la plantilla con texturas de B2W2: hierba, camino, arena, agua con orilla
`shore01`, montaña `yamagake01` + `gake1_1`, hierba alta, árbol, valla, roca).

## 7. Interfaz (reorganizada)
- **Fila 1, el mapa y la vista**: Vista 3D, mapa, Nuevo…, Guardar, Deshacer, Rehacer, Colisiones,
  Vista B2W2, Centrar, Probar aquí.
- **Fila 2, todas las herramientas por grupos**: *Tiles* — Pincel (P), Goma (E), Relleno (L),
  Rectángulo (Q), Cuentagotas (I o Alt + clic); *Altura* — Subir, Bajar, Aplanar, Rampa, Escalera;
  *Colisión* — Bloquear, Liberar, Por tile; *Eventos* — Personajes (5); *Modelos* — Elegir (1),
  Colocar (2), Pincel (3), Goma (4) y la rejilla; **B2W2…** (plegado) enseña la fila de la capa de
  terreno de B2W2 y Recortar / Restaurar los trozos.
- **Izquierda: paleta de tiles** (`PaletaTiles3D`, como la de tiles del 2D): tileset, miniaturas por
  grupos (Suelos, Agua, Objetos) con su ayuda (borde, animado, tipo, bloquea), «Nuevo tile…» y debajo el
  tamaño del pincel (1, 2, 3, 5) y el paso de altura (16 acantilado, 8 escalón).
- **Derecha: panel de la herramienta**: la paleta de modelos y el inspector con las de Modelos, los
  personajes con Personajes; con las de tiles se esconde (más vista).
- Un mapa sin trozos se abre con el Pincel de tiles; la barra de estado dice el tile de la casilla.

## 8. Fases
| Fase | Qué | Prueba |
|---|---|---|
| (a) | Addon `nova_tiles3d`: tileset (leer/escribir), generador de atlas 47/16 desde PNG, creador de tiles, tileset Básico de la plantilla | `tests/test_tiles3d.gd` |
| (b) | Rejilla y malla (tapa, borde, paredes, rampas, objetos), altura/paso/tipo, nodo `Tiles3D` en el juego (`Mapa3DBW2`), pintar en el editor con autotile y alturas, colisión; en un proyecto nuevo el jugador anda, choca y surfea | `tests/test_tiles3d.gd` (+ sonda en el juego) |
| (c) | Interfaz reorganizada con la paleta de tiles, Pincel / Goma / Relleno / Rectángulo / Altura / Colisión | `tests/test_tiles3d.gd`, `test_editor_mapas_3d`, `test_terreno_editable_3d`, `test_nuevo_mapa_3d`, `test_personajes_3d` |
| (d) | Mapa de ejemplo hecho solo con tiles (sin trozos): agua con orilla y montaña con bordes | sonda del juego sobre ese mapa |

## 9. Estado (23/11/2026)
Las cuatro fases están hechas y probadas (`tests/test_tiles3d.gd`, que también juega el mapa en un
proyecto nuevo; y siguen pasando `test_editor_mapas_3d`, `test_terreno_editable_3d`,
`test_nuevo_mapa_3d` y `test_personajes_3d`).

| Fase | Estado | Archivos |
|---|---|---|
| (a) Tileset y generador desde PNG | Hecha | `addons/nova_tiles3d/` (`Tileset3D`, `Autotile3D`, `GeneradorTiles3D`); `tools/rpg/build_tiles3d_basico.gd` → `data/tiles3d/basico.json` y `graphics/tiles3d/basico/` de la plantilla |
| (b) Rejilla, malla, autotile, alturas, colisión y juego | Hecha | `RejillaTiles3D`, `MallaTiles3D`, `MaterialTiles3D`, `CapaTiles3D`; `Mapa3DBW2` (tiles → capa → trozos); editor: `Terreno3D.tiles`, `Tiles3DDoc`, `ComandoTiles3D`, `NuevoMapa3D.crear_con_tiles` |
| (c) Interfaz reorganizada con paleta | Hecha | `EditorMapas3D` (barras), `HerrTiles3D`, `PaletaTiles3D`, `DialogoNuevoTile3D`, `DialogoNuevoMapa3D` (por tiles por defecto) |
| (d) Mapa de ejemplo solo con tiles | Hecha | `tools/rpg/build_mapa_tiles_ejemplo.gd` → `scenes/maps3d/ejemplo_tiles.tscn` (lago con orilla de arena, montaña de dos pisos con rampa y escalera, camino, hierba alta, flores, árboles, vallas, peñas) |

Regenerar lo de la plantilla (en este orden):
```
godot --headless --path . --script res://tools/rpg/build_tiles3d_basico.gd
godot --headless --path . --script res://tools/rpg/build_tiles3d_teselia.gd      # necesita ../pokebw2 (o POKEBW2=…)
godot --headless --path . --script res://tools/rpg/build_mapa_tiles_ejemplo.gd
godot --headless --path . --script res://tools/rpg/build_mapa_ruta_tiles.gd
godot --headless --editor --path . --script res://tools/battle/build_template.gd
timeout 900 godot --headless --path . res://tests/test_tiles3d.tscn
timeout 900 godot --headless --path . res://tests/test_ruta_tiles3d.tscn
```

## 10. Recursos de pokebw2 (tileset Teselia)
`tools/rpg/build_tiles3d_teselia.gd` hace el tileset **Teselia** (`data/tiles3d/teselia.json`, 27 tiles,
`graphics/tiles3d/teselia/`) con **texturas sueltas** de pokebw2, una por pieza, pasadas por
`GeneradorTiles3D` (lo mismo que «Nuevo tile…»): nada de trozos horneados ni de modelos de mapa. Busca
pokebw2 subiendo desde el repositorio (también desde un worktree) o en `POKEBW2=<ruta>`.

| Tile | Textura de pokebw2 | De dónde |
|---|---|---|
| Hierba, Hierba alta, Montaña, Roca | `grass01ax` (+ `kusa_ec2`, `kusa_ec1`), `yamagrs01`, `gake01a` | `res/field/maps/textures/aspertia_city/` (las comunes de todas las áreas) |
| Pared y cornisa de los acantilados, escalones | `yamagake01`, `gake1_1`, `kaidan01a` | ídem |
| Flores (animadas, 4 fotogramas) | `hana01.1`–`hana01.4` | paquete de animaciones de patrón 0 (`res/field/maps/pattern_animations/0`, ya en RGBA en `graphics/bw2_campo/mapas/animaciones_patron/0/`) |
| Hierba del bosque | `out25_kusa01` | `textures/entree_forest/` (bosque Azulino) |
| Camino, Camino de piedra, Sendero (con su borde) | `michi01b`+`michi01a`, `michi02b`+`michi02a`, `michi03b`+`michi03a` | `textures/aspertia_city/` |
| Arena (playa) | `sea_jimen` | `textures/shared_dansa01a_102/` |
| Baldosa con bordillo, Puente | `C12_tile`+`C12_tile04`, `hashi01a` | `textures/aspertia_city/` |
| Lago, Río, Mar (animados desplazando la textura, con orilla de 47 piezas) | `ike01`, `kawa01b`, `sea_mizu1`; orilla `kawa_fuchi.1`+`shore01` y `sea_zanami2` | `textures/aspertia_city/` |
| Árbol, Árbol redondo, Pino | `C12_ki01`, `ki03ax`, `ki02ax` | `textures/aspertia_city/` |
| Pino alto | `ki00a2` | `textures/lostlorn_forest/` |
| Arbusto, Flores rosas | `out25_ki01`, `out25_hana01` | `textures/entree_forest/` |
| Valla, Peña | `fence_01`; `gake01a` + `yamagake01` (bloque) | `textures/aspertia_city/` |
| Roca grande | `rock01` | `res/field/props/exterior/textures/aspertia_city/` (textura del prop) |
| Cartel | `sign04a` (tablero) sobre dos postes de `plant_tex2`, compuesto en un sprite de 24 × 24 | ídem |
| Pared de casa, Puerta de casa (bloques de 32 de alto) | `c12_b_01_kabe` (fachada), `door_n_01` (puerta), `c12_b_01_yane` (tejado) | ídem |

Para añadir otra: una línea más en el script (`suelo.call` u `objeto.call`) con la textura y el juego de
texturas de pokebw2 (`_t("nombre", "juego")`). Hay unas 400 carpetas de texturas por área en
`res/field/maps/textures/`; las de casi todas las áreas son las mismas (las de arriba).

## 11. Mapa de demostración: la Ruta de Teselia
`ruta_tiles` («Ruta de Teselia», DEBUG > Mapas 3D) es un mapa completo de 48 × 44 casillas hecho **solo
con tiles** del tileset Teselia, sin trozos, sin capa de terreno y sin modelos. Lo genera
`tools/rpg/build_mapa_ruta_tiles.gd` con las mismas APIs que usa el editor (`NuevoMapa3D.crear_con_tiles`,
`RejillaTiles3D` —rectángulo, pincel, subir, rampa, escalera, objetos—, `ComandoTiles3D`,
`Personajes3D.Crear`, `Mapa3DDoc.poner_warps`):

- **Bosque** de dos casillas de pinos y árboles redondos que cierra la ruta, como en B2W2, con la salida
  al sur.
- **Montaña** al noreste: un piso a 16 con hierba alta y peñas, y otro a 32; **rampa** desde el camino y
  **escalera** al segundo piso; acantilados con su pared y su cornisa.
- **Río** al oeste de norte a sur con su **puente** y su orilla; **lago** al sureste con **playa** de arena,
  una roca y su orilla: los dos de Surf.
- **Caminos** (camino, camino de piedra, sendero), **hierba alta** con encuentros, **flores** animadas y
  flores rosas, arbustos y árboles sueltos.
- Una **casa** (bloques con la fachada, la puerta y el tejado de B2W2) con su jardín de flores y su valla.
- **NPC** con mensajes (excursionista en lo alto de la montaña, chica junto al lago, joven junto al puente,
  científico que mira alrededor junto a la casa) y dos **carteles** (`cartel = true` en
  `Personaje3DBW2`: no se ve ni se gira; el dibujo es el tile Cartel de su casilla; estilo `cartel_0`).
- **Warp** de pisar al sur (dos casillas) hacia el mapa de ejemplo `ejemplo_tiles`, que trae la vuelta.

Verlo: en el juego, F6 > DEBUG > Mapas 3D > Ruta de Teselia; en Nova, pestaña Mapas > Vista 3D > el mapa
`ruta_tiles` (y «Probar aquí»). Prueba: `tests/test_ruta_tiles3d.gd` (el tileset, el mapa en el editor y,
en un proyecto nuevo, recorrerlo: andar, chocar con el bosque, rampa y escalera, hierba alta, hablar,
leer el cartel, surfear y el warp de ida y vuelta).

Los bordes del autotile ya **no salen en el canto de una meseta**: una vecina más baja (o el borde del
mapa) cuenta como igual (`RejillaTiles3D.igual_para_borde`); allí ya está la cornisa de la pared.

### Cómo ampliarlo
- **Un tile nuevo** sin interfaz: `GeneradorTiles3D.anadir_suelo(ts, {...})` / `anadir_objeto` y
  `ts.guardar()`; con interfaz, «Nuevo tile…». Un campo nuevo del tile se lee en `MallaTiles3D._casilla`
  (y su tipo en `RejillaTiles3D.tipo_en`).
- **Una herramienta nueva**: un valor en `HerrTiles3D.Herr`, su fila en `HERRAMIENTAS` (sale sola en la
  barra, en su grupo) y su caso en `HerrTiles3D._aplicar`.
- **Una forma de objeto nueva**: `Tileset3D.FORMAS` y su caso en `MallaTiles3D._objeto`.
- El editor y el juego usan el mismo código del addon: no hay copia que mantener.

### Lo que falta
- Editar o borrar un tile ya creado desde Nova (hoy: «Nuevo tile…» y el JSON a mano).
- Saltos de salientes (`TILE_CLASS_LEDGE_*`) y puentes (dos alturas en una casilla).
- Objetos de varias casillas (un edificio de 3 × 2 como tile) y billboards que miran a la cámara.
- Importar autotiles ya hechos (atlas de 47 de otros editores) además de generarlos.
- Mezclar tiles encima de un mapa con trozos de B2W2 funciona (los tiles mandan en sus casillas), pero
  no tiene prueba propia.

## 12. Fase 2: todo desde Nova
Lo que hacía falta para hacer un mapa completo sin tocar scripts ni archivos a mano.

### Warps (herramienta **Warps**, tecla 6, grupo Eventos)
- **Poner**: clic en una casilla sin warp (la apunta) y **Añadir warp**. **Mover**: arrastrar el warp.
  **Borrar**: Supr o **Borrar warp**. En la vista son las cajas cian con su destino; el elegido, en amarillo.
- **Lleva a**: cualquier mapa 3D (`data/mapas3d`) o 2D (`scenes/maps`) del proyecto. Llega **al warp**
  de destino (3D: lista de sus warps; 2D: el nombre de su `RpgWarp`) o, con **A una casilla**, a una
  casilla X, Z del destino mirando hacia donde se diga.
- **Tipo**: Pisar, Puerta, Entrar (empujando), Felpudo, **Borde** (se coge empujando desde encima hacia su
  dirección: el borde de un mapa; al llegar por él se mira hacia dentro), Acceso, Baldosa. **Dirección**,
  **ancho** y **alto**.
- **Transición**: la automática de B2W2 (las tablas según el tipo de las dos zonas) o una fija: fundido a
  negro o a blanco, la del edificio, cortinilla hacia donde se mira o hacia un lado.
- Todo se deshace: el historial guarda también el JSON del mapa (`Comando3D.antes_info` / `despues_info`),
  y Guardar lo escribe si cambió. Núcleo: `nucleo/warps_3d.gd` (`Warps3D`, comandos `Crear`, `Cambiar`,
  `Borrar`); panel: `ui/herr_warps_3d.gd` (`HerrWarps3D`).
- En el juego (`Warps3DBW2`): los campos nuevos `casilla_destino`, `direccion_destino`, `mapa2d`, `warp_2d`
  y `transicion`, y el tipo `borde`. A un mapa 2D se va como con el comando `warp` de los scripts
  (`RpgMapTravel.pending` «script_warp»).
- Prueba: `tests/test_warps_editor_3d.gd` (con la UI del editor y, en el juego, un warp de pisar a una casilla
  de otro mapa 3D y uno de borde a un mapa 2D).

### Cabecera del mapa (botón **Mapa…** de la barra)
Lo que en un mapa 2D son las propiedades del `RpgMap`, en el JSON del mapa: **nombre** del lugar, **cartel**
(nunca, siempre, solo al continuar, nunca al continuar), **escudo** (name_icon de B2W2), **música**
(`data/music`), **clima** (`RpgWeather`), **tipo** (exterior o interior), **zona** para las transiciones de
los warps (ciudad o ruta, cueva, acceso o edificio…), **combates** (entorno: exterior, cueva, interior),
**encuentros** (la tabla de `data/encounters` de la hierba alta y el agua), **cámara** (distancia,
inclinación y campo de visión), **llegada** (la casilla donde se empieza si no se llega por un warp) y
**fondo**. Solo se escribe lo que cambia y es un paso de deshacer.
`Mapa3DBW2` lee del JSON la tabla de encuentros (`encuentros`) y el entorno (`entorno`) si la escena no los
dice. Núcleo: `nucleo/cabecera_3d.gd` (`Cabecera3D`); diálogo: `ui/dialogo_cabecera_3d.gd`. Prueba:
`tests/test_cabecera_3d.gd`.

### Carteles y scripts .pks
- **Carteles**: en la herramienta **Personajes**, **Añadir cartel** pone en la casilla apuntada un cartel
  (`Personaje3DBW2.cartel`: no se ve ni se gira, estilo `cartel_0`); su **texto** se escribe en el panel
  («Lo que dice») y el dibujo es el tile **Cartel** (o un modelo) de la casilla.
- **Script de un NPC o un cartel**: en su panel, **Script** (el .pks del mapa, `scripts/maps3d/<zona>.pks`,
  u otro del proyecto) y **Etiqueta** (los `script <Nombre>` del archivo). **Nueva etiqueta** añade una con
  un ejemplo (mensaje de NPC, de cartel o de casilla) y la elige; **Editar script…** abre el .pks en Nova y
  Guardar lo pasa por el compilador del juego (si no compila, lo dice; se guarda igual). Con etiqueta, al
  hablarle corre el script en vez de decir el mensaje.
- **Casillas disparadoras** (herramienta **Disparadores**, tecla 7): un rectángulo de casillas que corre una
  etiqueta al pisarlo (`Disparador3DBW2`, nodos de «Disparadores» en la escena; como los disparadores de
  casillas del 2D). Para que salga una vez, el script lo apunta con un flag (`if (!flag(…)) { … setflag(…) }`).
  Poner, elegir, arrastrar, Supr, ancho y alto, y su script con el mismo selector. Cajas magenta en la vista.
- En el juego, `ScriptMapa3DBW2` (hijo «Scripts» del campo) hace de mapa para el VM de NovaScript
  (`PksScriptContext`, que ya no exige un `RpgMap`): caja de mensajes, jugador y objetos (con los nombres de
  `ObjectEvent`: `facing_direction`, `freeze`, `face_player`…), tareas y teclas. Funcionan los mensajes de
  todos los tipos, sí/no y menús, lock/release, faceplayer, flags y vars, objetos, música, sonidos, clima,
  esperas, fundidos, warps a mapas 2D, specials y pantallas. **Aún no**: `applymovement` sobre los NPC 3D,
  la cámara de evento, los globos y los combates de entrenador lanzados desde el script.
- Núcleo: `nucleo/scripts_pks_3d.gd` (`ScriptsPks3D`), `nucleo/disparadores_3d.gd` (`Disparadores3D`);
  interfaz: `ui/selector_script_3d.gd`, `ui/dialogo_script_pks.gd`, `ui/herr_disparadores_3d.gd`. Prueba:
  `tests/test_scripts_3d.gd`.

### Editar, borrar e importar tiles (paleta de tiles)
- **Editar tile…** (con un tile elegido): el diálogo del tile con sus datos; se cambia el nombre, el tipo de
  casilla, la colisión, la forma y el alto, y los PNG que se elijan (textura, borde o autotile, pared,
  cornisa, sprite); los que no, se quedan. El tile conserva su id, así que **los mapas que lo usan lo ven
  cambiado** (el editor lo redibuja; el juego lee el tileset al cargar). `GeneradorTiles3D.actualizar`.
- **Borrar…**: dice qué mapas lo usan y en ellos lo **cambia por otro tile de su clase** o lo quita (la
  casilla si es de suelo, el objeto si es un objeto): en el mapa abierto con un paso de deshacer, en los
  demás mapas del proyecto guardando su escena. `Tiles3DDoc.reemplazar`, `usos`, `reemplazar_en_disco`;
  diálogo `ui/dialogo_borrar_tile_3d.gd`. Quitar el tile del tileset no se deshace.
- **Importar autotiles ya hechos** («Autotile» del diálogo; el PNG de «Borde» es entonces el atlas):
  `Autotile3D.importar` con los formatos de `Autotile3D.FORMATOS`:
  | Formato | Qué es |
  |---|---|
  | Atlas de 47 (Nova, 8 × 6) | el que genera Nova: la pieza de cada máscara en el orden de `lista_47()` |
  | Atlas de 16 (4 × 4, Tiled) | pieza = N·1 + E·2 + S·4 + O·8 (bit = la vecina es igual), como un wang de bordes de Tiled |
  | Autotile de RPG Maker (A2) | la hoja de 2 × 3 casillas de RPG Maker VX/Ace/MV/MZ; las 47 piezas se componen por cuartos de casilla como `FLOOR_AUTOTILE_TABLE` de MV |
  Sin textura, la tapa es la pieza rodeada. Si las piezas no miden 16 × texels (32 o 48 px en RPG Maker), el
  tile lleva sus propios `texels` (una casilla = una pieza). Prueba: `tests/test_tiles3d_editar.gd`.

### Salientes, puentes y objetos grandes
- **Salto** (grupo Altura): las casillas del trazo pasan a ser un **saliente** hacia su vecina más baja (la de
  la casilla donde empieza el trazo): desde ellas se **salta** a esa vecina con el arco del salto de B2W2
  (16 fotogramas; el sprite sube y la sombra se queda) y desde abajo **no se sube**, aunque el escalón sea
  de 8. Esa cara de la pared lleva la textura `salto` del tileset (en Básico y Teselia, `dansa01a`, la de los
  salientes de B2W2), sin cornisa. Datos: bits 20-22 del suelo de la casilla (`RejillaTiles3D.salto`).
- **Puente** (grupo Altura): arrastrar desde una orilla por encima de un río (u hondonada) pone un
  **tablero** con el tile de suelo de la paleta a la altura de la casilla donde empieza el trazo, en las
  casillas más bajas que ella, con el eje del trazo (este-oeste o norte-sur). Es un **segundo nivel**: se
  entra por sus extremos desde una casilla a su altura y se sigue el eje (por los lados no se cae); por
  debajo se pasa como siempre (surfeando por el río). El actor lleva su nivel (`Jugador3DBW2.en_puente`) y
  su altura es la del tablero (`Mapa3DBW2.altura_actor`, `puede_pasar(…, en_puente)`). Para que se pase por
  debajo, el tablero tiene que quedar más de 8 por encima de lo de abajo. La goma quita primero el objeto,
  después el puente y después la casilla. En la escena: `puentes` del nodo Tiles3D (x, z, altura, tile, eje).
- **Objetos de varias casillas**: un objeto con **huella** (ancho × fondo; «Ocupa» en el diálogo del tile)
  ocupa y bloquea ese rectángulo desde su casilla hacia el este y el sur: una cruz o un plano centrados en
  él (un árbol grande) o una caja de ese tamaño (una casa). Teselia trae **Casa grande** (3 × 2, fachada y
  tejado de B2W2) y **Árbol grande** (2 × 2). `RejillaTiles3D.huella`, `ancla_de`.
- Prueba: `tests/test_estructuras_3d.gd` (con las herramientas del editor y, en el juego, saltar, cruzar el
  puente por encima, pasar por debajo surfeando y la huella de la casa).
