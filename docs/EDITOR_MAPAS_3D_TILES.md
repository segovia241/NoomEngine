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
- **Izquierda: paleta de tiles** (como la de tiles del 2D): tileset, cuadrícula de miniaturas por
  grupos (Suelos, Agua, Objetos), «Nuevo tile…».
- **Barra única de herramientas** con grupos claros: *Tiles* — Pincel, Goma, Relleno,
  Rectángulo; *Altura* — Subir, Bajar, Aplanar, Rampa; *Colisión* — Bloquear, Liberar; *Eventos*
  (personajes); *Modelos* — Seleccionar, Colocar, Pincel y Goma de modelos. Las herramientas de la capa
  de terreno de B2W2 y de los trozos (Recortar, Restaurar) pasan a un grupo **B2W2 (avanzado)** plegado.
- **Derecha: panel de la herramienta** (opciones del pincel —tamaño, paso de altura—, el inspector del
  prop o el de personajes).

## 8. Fases
| Fase | Qué | Prueba |
|---|---|---|
| (a) | Addon `nova_tiles3d`: tileset (leer/escribir), generador de atlas 47/16 desde PNG, creador de tiles, tileset Básico de la plantilla | `tests/test_tiles3d.gd` |
| (b) | Rejilla y malla (tapa, borde, paredes, rampas, objetos), altura/paso/tipo, nodo `Tiles3D` en el juego (`Mapa3DBW2`), pintar en el editor con autotile y alturas, colisión; en un proyecto nuevo el jugador anda, choca y surfea | `tests/test_tiles3d.gd` (+ sonda en el juego) |
| (c) | Interfaz reorganizada con la paleta de tiles, Pincel / Goma / Relleno / Rectángulo / Altura / Colisión | `tests/test_tiles3d.gd`, `test_editor_mapas_3d`, `test_terreno_editable_3d`, `test_nuevo_mapa_3d`, `test_personajes_3d` |
| (d) | Mapa de ejemplo hecho solo con tiles (sin trozos): agua con orilla y montaña con bordes | sonda del juego sobre ese mapa |

## 9. Estado
(Se va completando al cerrar cada fase.)
