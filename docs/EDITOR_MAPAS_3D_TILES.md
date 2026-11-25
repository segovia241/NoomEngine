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

### Calidad como B2W2 (25/11/2026)
Comparado con capturas de los mapas de B2W2 (Ruta 19, Ciudad Hiún, Floccesy) desde la misma cámara; todo
sale solo al pintar, sin pasos nuevos en el editor:
- **Agua hundida**: el agua queda `RejillaTiles3D.HUNDIDO_AGUA` (8) por debajo de la altura de su casilla
  (`hundido` en el tile lo cambia; 0 = a ras). Es altura real (se pisa y se surfea ahí, como en B2W2:
  suelo a 32, agua a 24). Entre el suelo y el agua sale la cornisa de 8 del tile de al lado: hierba dentada
  sobre tierra (`gake1_1`), arena (`gake1_2`) o la viga del puente.
- **Esquinas redondeadas**: el autotile genera las esquinas de fuera con un arco y las de dentro con un
  cuarto de círculo (`Autotile3D.generar_pieza`). En la malla, las esquinas de fuera de mesetas y orillas
  van achaflanadas (`MallaTiles3D.CHAFLAN`) y los rincones se rellenan (`_rincon`). Un tile de obra puede
  pedir esquinas rectas con `"esquinas_rectas": true` (Puente, Baldosa).
- **Sombras horneadas** (color de vértice): el suelo al pie de una pared, el pie de las paredes y el suelo
  bajo los árboles salen más oscuros.
- **Alturas de B2W2**: sus acantilados miden 48-80, no 16. Los mapas de ejemplo usan 48 y 80, con rampas de
  una casilla por cada 16 metidas en la montaña.

Capturas: `docs/screenshots/mapas_tiles/`.

### Ciudad Hiún con tiles: la comparación con B2W2 (25/11/2026)
`hiun_tiles` («Ciudad Hiún (tiles)», DEBUG > Mapas 3D) es Ciudad Hiún rehecha solo con tiles, casilla a
casilla, para medir cuánto se parece al original (`aspertia_city`, con los trozos de B2W2):
- `tools/rpg/extraer_casillas_bw2_probe.gd.txt` saca de los trozos, por casilla, altura, tipo, textura del
  suelo, árbol, calca y lo que se ve fuera del terreno → `tools/rpg/datos/hiun_casillas.json`.
- `tools/rpg/build_mapa_hiun_tiles.gd` lo pinta con el tileset Teselia y copia los props (casas, gimnasio,
  farolas no: van en los trozos).
- `tools/dev/comparar_hiun_tiles_probe.gd.txt` captura los dos mapas desde las mismas casillas; la igualdad
  es el SSIM de cada par (ffmpeg), en %. Pares en `docs/screenshots/hiun_tiles/`.

**Objetos con forma `modelo`**: un tile objeto puede ser un `.glb` del proyecto (`modelo`, `huella` en
casillas). Los árboles de B2W2 («Árbol de Hiún», «Árbol de monte») son sus modelos recortados de los trozos
(`build_bw2_naturaleza.py`), de 2 × 2 casillas: se pintan como cualquier tile y se ven igual que en B2W2.
`MallaTiles3D.modelos` los lista; los ponen `CapaTiles3D` (juego) y `HerrTiles3D` (Nova).

Igualdad el 25/11: media 53,7 % (bosque 92 %, agua 67 %, acantilados 48-55 %, hierba alta 51 %, llegada,
plaza y escalera 37-42 %). Los árboles van en el sitio y a la altura de su tronco en B2W2 (el «ancla»). Lo que falta, por orden: barandillas, farolas y bancos (van en los trozos, no son
props), la pared de roca con sus salientes, las calcas (sombra `kage_out`, orla `ue_grass`), los peldaños.

**Los bordes como B2W2** (`MallaTiles3D._lado` decide el modo de cada lado más alto que su vecina, el «pie»;
medido en los modelos de B2W2):
- **FUERA** (el pie bloquea, no es rampa ni obra, desnivel ≥ 16): el **labio** (la cornisa `gake1_1` tumbada)
  avanza 8 y baja 4; con 32 o más de desnivel, la **pared vertical** a 8 del canto, en paños de ~53,5 con la
  textura entera estirada, y el **pie** (`pie`: `gake01a`, cuesta que avanza hasta 16 en los últimos 16);
  con menos, una sola cuesta (`pared_baja`: `gake01a2`). Las esquinas de fuera van en diagonal (un triángulo
  de labio, la pared sobre la diagonal y el pie en abanico).
- **DENTRO** (el pie se pisa o es de obra): el labio va metido 8 dentro de la casilla (la tapa se encoge) y
  la pared, vertical, en el límite. Así es el canto de la meseta junto a la escalera de la plaza.
- **AGUA**: la orilla; el labio avanza 8 y baja hasta el agua.
- **VERTICAL**: la pared de siempre con la cornisa de pie (obra con `esquinas_rectas`, rampas, sin cornisa).
Las tiras de borde van como en B2W2: 1 texel por unidad a lo largo, la textura entera de arriba abajo y
recortada en vertical (`_tira`, material `solo_h`). No hay luz por vértice (en B2W2 todos los vértices son
blancos: la sombra está pintada en las texturas y en las calcas). Campos nuevos del tileset y de cada tile:
`pie` y `pared_baja`. En `hiun_tiles`, las casillas que son cara de acantilado en B2W2 se pintan como pie y
todas van a la altura del suelo que se ve.

**El decorado de los trozos** (`tools/rpg/build_bw2_decorado.py`): en B2W2 las barandillas, farolas, el banco,
las jardineras, las vallas, las piedras, las calcas del suelo (sombras, matas de hierba, desgaste del camino) y
el fondo (montañas, bruma, borde del bosque) van dentro del modelo de cada trozo, no son props. El script junta
los triángulos de esos materiales (por familias), los separa en piezas (los que comparten vértices) y junta
las piezas iguales —también giradas— en un solo modelo: de Ciudad Hiún salen 229 piezas con 131 modelos
(`graphics/bw2_campo/props/decorado/<familia>_<NN>/model.glb`, carpeta «decorado» del catálogo del editor) y
dónde va cada una (`tools/rpg/datos/hiun_decorado.json`). `hiun_tiles` las pone como props. La nieve
(`kisetu_yuki`) queda fuera: solo tiene dibujo con las texturas de invierno.

Con el decorado, las escaleras como cuestas de B2W2 y los cantos de la plaza con sus texturas (losa gris
`C12_tile05` y roca `c12_gake01`), la igualdad media es 61,4 % (bosque 94 %, agua 69 %, acantilados 59-63 %,
hierba alta 62 %, escalera 56 %, llegada 45 %, plaza 44 %). Con los bordes como B2W2, 67,5 % (acantilado 2 80 %,
hierba alta 79 %, agua 70 %, acantilado 64 %, escalera 58 %, llegada 50 %, plaza 46 %).

**Los árboles, con el decorado** (25/11): `build_bw2_decorado.py` saca también los árboles (familias `arbol` y
`arbol_monte`): los sueltos son un mismo modelo y cada bosquecillo —que B2W2 dibuja con capas de copa
compartidas— sale entero, todos en su sitio exacto (670 piezas, 286 modelos en total). `hiun_tiles` ya no
pinta árboles como tiles (solo su colisión). Igualdad media: 76,1 % (bosque 92 %, hierba alta 84 %,
acantilados 75-79 %, agua 73 %, escalera 71 %, plaza 70 %, llegada 67 %).

**Escaleras y cantos de la plaza** (25/11), medidos en los trozos de B2W2:
- **Escalera de obra** (`MallaTiles3D._escalera`): los peldaños (`escalon`: `c12_step`, dos peldaños por ancho
  de textura) avanzan un ancho cada `escalon_paso` (12,15) desde lo alto de la escalera y van en espejo
  desde los costados (`escalon_ancho`: 30); a cada lado, un `bordillo` (`C12_tile05`) de `bordillo_ancho`
  (11) en las casillas del borde. Las casillas de las barandillas también son peldaño (llevan el bordillo).
  El muro de sus costados (y el de sus rellanos) es esa losa gris, no la roca de la plaza.
  En los rellanos (`_rellano`), la casilla llana que sigue a un peldaño del borde lleva el mismo bordillo
  por ese costado y el resto con el suelo de la casilla de dentro.
- **La obra sobre un acantilado** (el canto sur de la plaza): debajo va el canto natural del tileset (labio
  de hierba, pared, pie), si el canto sigue más de una casilla; si no, su pared de obra.
- **El labio metido** sigue junto a una cuesta o escalera que llega arriba y, a ras de una obra a su misma
  altura, `LABIO_SIGUE` (4) casillas más; donde un lado con el labio metido se junta con un talud, la esquina
  va en diagonal (triángulo de labio y pared en diagonal).
- Fuera del terreno de B2W2 las casillas también van a la altura del suelo que se ve (antes, al más bajo),
  y la tierra de los huertos tiene su tile («Tierra», al final del tileset).

Igualdad media: 80,3 % (bosque 92 %, hierba alta 84 %, llegada 83 %, plaza 82 %, acantilados 75-79 %,
escalera 76 %, agua 73 %); las vistas nuevas del rellano y de debajo de la plaza, 82 %.

**Suelos que no siguen las casillas, como calcas** (25/11): el camino de tierra de la ruta (`michi01a/b`: su
borde va en diagonal y redondeado) y el pavimento del pueblo (`C12_tile*`: sus franjas quedan a 3-6 de las
líneas de casilla) no se pueden seguir con tiles de 16. `build_bw2_decorado.py` los saca como calcas del
suelo (familias `camino` y `pavimento`, 7 piezas) que `hiun_tiles` pone encima de los tiles; los tiles
siguen debajo (altura, colisión, edición) y bajo el camino hay hierba. La hierba alta va a la altura del
terreno (sus capas `kusa_ec*` no son suelo). Igualdad media de las 8 vistas: 83,4 %; en el recorrido en
rejilla de todo el mapa (23 vistas con contenido), 77,1 % → 83,3 % (pueblo 95-97 %).

### Villa Raíz: un pueblo de Esmeralda con el aspecto de B2W2 (25/11/2026)

`tools/rpg/build_mapa_villa_raiz.gd` genera `villa_raiz` (DEBUG > Mapas 3D): Littleroot Town de pokeemerald
rehecho **solo con tiles 3D** del tileset Teselia (sin props sueltos). El diseño se lee del mapa de pokeemerald
(`data/layouts/LittlerootTown/map.bin`, 20 × 20 bloques) y cada cosa va en su misma casilla: hierba, flores
(metatile 0x004 → «Flores»), cada árbol de 2 × 2 (→ «Árbol de Hiún»), las dos casas («Casa de tejado azul»,
iguales como en Esmeralda) y el laboratorio («Casa de ladrillo», con el letrero de la Poké Ball) con la
puerta en la casilla de Esmeralda, buzones y carteles que se leen, y los tres vecinos.

La remasterización (lo que Esmeralda no tiene, constantes `CAMINOS`, `ESTANQUE`, `JARDIN`, `OBJETOS`): calles
de tierra de dos casillas («Camino», con su borde de autotile) de la salida del norte a las casas y al
laboratorio, un estanque con su orilla hundida, un jardín de flores, bancos, arbustos, rocas, y el bosque de
alrededor (6 casillas) sobre un escalón de 16 con su labio de hierba, abierto al norte (la Ruta 101).

Para que todo se pinte como tiles, Teselia trae (al final) objetos «modelo» nuevos: «Casa de tejado azul»,
«Casa de Arenisca», «Casa de ladrillo», «Cartel de madera», «Letrero», «Buzón», «Banco», «Jardinera», las
puertas («Puerta azul», «Puerta de madera»: en B2W2 la puerta es un modelo aparte de la casa; se pinta en la
casilla de la puerta), las rocas de B2W2 («Peñasco», «Piedra») y la «Farola». El buzón y la farola son
modelos compuestos (`COMPUESTOS` en `build_bw2_decorado.py`: la caja con su poste; el pie, el farol y el halo),
porque en B2W2 son piezas sueltas y un tile lleva un solo modelo. Un objeto «modelo» puede llevar
`desplazamiento` [x, y, z] desde el centro de su huella (así encaja la puerta en su marco).
Dos cosas del sistema que salieron de este mapa: un objeto «modelo» que bloquea ocupa toda su `huella`
(`RejillaTiles3D._bajo_modelo`: un árbol de 2 × 2 bloquea sus cuatro casillas sin pintar colisiones), y los
modelos de los tiles guardan su modo de repetición en el JSON del mapa como los props (`Mapa3DDoc.guardar`;
sin él, las texturas en espejo —el portal de la casa— salían mal en el juego).
Prueba: `tests/test_ruta_tiles3d.gd` («Villa Raíz»).
No tiene interiores (las puertas no llevan warp) ni la salida a otro mapa. Capturas:
`docs/screenshots/villa_raiz/` (`esmeralda.png`, el original; `villa_raiz.png`, el resultado).

### El escalón bajo, en talud (25/11/2026)

Un desnivel de menos de 32 cuyo pie se pisa (los salientes de la Ruta 101) salía como una caja: labio y pared
vertical, con las esquinas a 90°. Ahora va en talud dentro de la casilla (`MallaTiles3D._talud_bajo`): la tapa
acaba `BAJO_TAPA` (10) antes del borde, el labio baja hasta `BAJO_LABIO` (5) y una cuesta con la pared baja
llega al pie en el borde. Las esquinas que sobresalen se cortan en diagonal (`BAJO_CHAFLAN`) y en los
rincones la casilla de la esquina corta su tapa en diagonal y pone la pieza que une los dos taludes
(`_rincon_bajo`). Los desniveles de 32 o más siguen como estaban.

### Ruta 101: la primera ruta de Esmeralda, con relieve y estanques (25/11/2026)

`tools/rpg/build_mapa_ruta_101.gd` genera `ruta_101` como Villa Raíz: el diseño se lee de pokeemerald
(`data/layouts/Route101/map.bin`) y va solo con tiles 3D. Hierba alta (0x00D → «Hierba alta»), árboles, el
cartel de la ruta y los dos chicos, en su casilla. Lo que cambia para que parezca B2W2:

- **Los salientes son relieve.** Todo lo que queda al norte del saliente grande está un piso (16) más alto,
  con su canto, y se sube por una cuesta de 7 casillas al este (por donde en Esmeralda se rodea). No se
  salta: el escalón no se cruza. El saliente corto del sur es una loma de «Montaña» que bloquea.
- **Los claros de hierba clara son estanques** de agua nativa (30 casillas, con su misma forma; la orilla
  la redondea `AguaTiles3D`); el claro de la salida norte, un camino de tierra.
- Flores, rocas y el bosque de alrededor sobre un escalón, abierto al norte (Pueblo Escaso, sin mapa) y al
  sur: warp de ida y vuelta con Villa Raíz por las mismas columnas.

No tiene encuentros en la hierba alta todavía. Capturas: `docs/screenshots/ruta_101/`. Prueba:
`tests/test_ruta_tiles3d.gd` («Ruta 101»).

### Agua con shader: la capa de agua nativa (25/11/2026)

`addons/nova_tiles3d/agua_tiles_3d.gd` (`AguaTiles3D`) y `reflejo_agua_3d.gd` (`ReflejoAgua3D`). Un tile de
agua con `"agua_nativa": true` se sigue pintando como cualquier tile (es de Surf, tiene su altura), pero ni su
superficie ni su orilla las dibujan los tiles: las pone UNA malla aparte con un shader de Godot (`spatial`,
sin luces), igual en el juego (`CapaTiles3D.construir`) y en el editor (`herr_tiles_3d`).

**La orilla es redonda.** El agua es la zona «abierta» con un radio (`radio` en el campo `agua` del tile, 10
por defecto): los puntos a menos de ese radio de alguno que esté a radio + `TALUD` (8) o más de la tierra.
Alrededor, un talud de tierra sube del agua al suelo, y lo que queda entre el talud y las casillas (las
esquinas) se rellena de hierba a la altura del suelo, con la textura del suelo de al lado. Los tiles de
tierra no ponen canto contra el agua nativa (`MallaTiles3D._lado`). Un entrante estrecho de un estanque
ancho es orilla; un canal de una casilla conserva la orilla de las casillas. La malla (4 × 4 cuadros por
casilla) lleva ese perfil en la altura y, en el color de cada vértice, lo cerca que está de la tierra y la
distancia con signo a la orilla del agua; el shader las interpola (sin texturas de profundidad: funciona en
el renderizador de compatibilidad).

**El shader:** ondas que avanzan (dos ruidos que se cruzan y una ondulación), brillos, espuma que va y
viene en la orilla y una resaca que se aleja de ella, el talud (tierra seca y mojada) y la hierba con el
borde dentado; todo cuantizado a «texels» (`texel`). Parámetros en el campo `agua` del tile: `color_hondo`,
`color_claro`, `color_nubes`, `color_brillo`, `color_espuma`, `color_tierra`, `color_tierra_mojada` ("#rrggbb"
o [r, g, b]); `texel`, `velocidad`, `nubes`, `espuma`, `radio`, `reflejo`.

**El reflejo** (`reflejo` > 0, solo en el juego): `ReflejoAgua3D` dibuja la escena con una cámara espejo de
la del juego respecto al plano del agua en un SubViewport a media resolución, y el shader lo muestrea por
pantalla, temblando con las ondas. Es un reflejo plano de verdad (farolas, árboles, casas, cielo). El suelo
de los tiles y el agua van en su propia capa de dibujo (`CAPA_SUELO`), que la cámara espejo no mira (desde
debajo lo taparía todo). Sin reflejo (o en el editor), nubes que pasan. Los personajes no se reflejan (sus
sprites miran a la cámara del juego). Vale para un plano de agua por mapa.

De momento lo usa el tile «Estanque» de Teselia (el estanque en cruz de Villa Raíz); «Lago», «Río» y «Mar»
siguen siendo tiles con textura. Capturas: `docs/screenshots/agua_nativa/`. Prueba: `tests/test_ruta_tiles3d.gd`.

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
- Warps editables desde la interfaz de Nova (hoy, `Mapa3DDoc.poner_warps` desde un script).
