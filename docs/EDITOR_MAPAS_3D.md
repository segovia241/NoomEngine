# Editor de mapas 3D

Los mapas 3D de B2W2 (`scenes/maps3d/<zona>.tscn`, ver `docs/MAPA_3D_BW2.md`) se editan en Nova,
en la pestaña **Mapas**, marcando la casilla **Vista 3D** de la barra. La idea es que sea casi
igual de fácil que el 2D: elegir un modelo de la paleta, hacer clic en el mapa, moverlo, girarlo y
guardar. Quitar la casilla vuelve al editor 2D.

![Editor de mapas 3D](screenshots/editor_mapas_3d.png)

## Por tiles, como el 2D (lo recomendado)
Un mapa 3D se hace como uno 2D: **una rejilla de casillas donde se pintan tiles 3D** (suelo, agua con
su orilla, montaña con su acantilado, hierba alta, árboles, vallas, rocas) con la **paleta de tiles** de
la izquierda. Los bordes salen solos al pintar (autotile de 47 piezas: la orilla del agua, la hierba que
asoma sobre el camino, el bordillo), cada casilla tiene su altura (Subir / Bajar: montañas con su pared
de roca y su cornisa, rampas, escaleras) y la colisión sale del tile (el agua es de Surf, la hierba alta
da encuentros, el árbol bloquea). Sin trozos de B2W2 ni Blender: los tiles nuevos se crean en Nova
desde PNG (**Nuevo tile…**). Todo lo de los tiles: [`EDITOR_MAPAS_3D_TILES.md`](EDITOR_MAPAS_3D_TILES.md).

Pasos para hacer un mapa:
1. **Nuevo…** (por tiles): zona, nombre, tamaño y el tile del suelo. Se abre con el **Pincel** de tiles.
2. Elige un tile en la paleta (izquierda) y pinta: **Pincel** (P), **Rectángulo** (Q), **Relleno** (L),
   **Goma** (E), **Cuentagotas** (I o Alt + clic). El tamaño del pincel va debajo de la paleta.
3. **Subir** sobre una zona hace una montaña (paso 16: acantilado; 8: escalón que se anda); **Rampa** o
   **Escalera** en una casilla junto a la meseta hace la subida.
4. Agua: pinta el tile **Agua** (sale la orilla sola). Objetos (**Árbol**, **Valla**, **Peña**…) encima
   del suelo; la goma los quita primero.
5. **Colisiones** para ver lo que bloquea; **Bloquear** / **Liberar** / **Por tile** para cambiarlo.
6. **Probar aquí** (Ctrl+F5): se juega desde la casilla del cursor. **Guardar** (Ctrl+S).

La plantilla trae el tileset **Básico** (13 tiles de B2W2: hierba, hierba alta, flores, camino, arena,
baldosa, agua animada con orilla, montaña, roca, árbol, pino, valla y peña;
`tools/rpg/build_tiles3d_basico.gd`) y el mapa de ejemplo **ejemplo_tiles** (DEBUG > Mapas 3D), hecho
solo con estas herramientas (`tools/rpg/build_mapa_tiles_ejemplo.gd`). El tileset **Teselia** (27 tiles con
texturas sueltas de pokebw2) y el mapa de demostración **ruta_tiles** («Ruta de Teselia», 48 × 44, con
montaña, río, lago, casa, NPC, carteles y warp), en `EDITOR_MAPAS_3D_TILES.md`, secciones 10 y 11.

### La barra de herramientas
Todas las herramientas están en la segunda fila, por grupos; a la izquierda la paleta de tiles y a la
derecha el panel de la herramienta (la paleta de modelos y el inspector con las de Modelos, los
personajes con Personajes; con las de tiles se esconde para dejar más vista):

| Grupo | Herramientas |
|---|---|
| **Tiles** | Pincel (P), Goma (E), Relleno (L), Rectángulo (Q), Cuentagotas (I, o Alt + clic) |
| **Altura** | Subir, Bajar, Aplanar, Rampa, Escalera (el paso, 16 u 8, debajo de la paleta) |
| **Colisión** | Bloquear, Liberar, Por tile |
| **Eventos** | Personajes (5) |
| **Modelos** | Elegir (1), Colocar (2), Pincel (3), Goma (4) y la rejilla (los .glb de la paleta de modelos) |
| **B2W2…** | Enseña la fila de los mapas de B2W2: la capa de terreno de antes (Subir, Pintar materiales…), Recortar y Restaurar lo de los trozos |

## Uso
| Para | Cómo |
|---|---|
| Elegir mapa | El desplegable de la barra (los de `data/mapas3d/` con su escena) |
| Crear un mapa | **Nuevo…**: zona, nombre, tamaño, texturas y suelo (ver «Mapas nuevos») |
| Mirar | Rueda: acercar · botón derecho: girar · botón central o Mayús + derecho: desplazar · **Vista B2W2** (B): la cámara del juego · **Centrar** (F) |
| Elegir props | **Seleccionar** (1) y clic; Ctrl o Mayús + clic añade o quita; Esc suelta |
| Mover | Arrastrar por el suelo (ajusta a la **rejilla**: media casilla, casilla o libre) · flechas: un paso · RePág / AvPág: subir y bajar · G: al suelo |
| Ver si toca el suelo | Al elegir, colocar, arrastrar o subir y bajar, la **huella** del prop sobre el terreno y una línea de su base al suelo: **verde** apoyado, **naranja** flotando, **rojo** enterrado; el inspector lo dice con números |
| Girar | R (90°) · Mayús+R (−90°) · el campo «Giro» del inspector |
| Poner un modelo | Elegirlo en la **paleta** (pasa a **Colocar**, 2) y clic en el mapa; se ve dónde quedará (apoyado en el suelo) |
| Pintar árboles, hierba, flores | **Pincel** (3): con un modelo de la paleta (categoría **Naturaleza**), arrastrar pinta uno por celda, como tiles en el 2D |
| Borrar a brochazos | **Goma** (4): arrastrar quita los props bajo el pincel (con «solo ese modelo», solo los del modelo de la paleta) |
| Duplicar / borrar | Ctrl+D (al lado, un paso de rejilla) · Supr |
| Deshacer / rehacer | Ctrl+Z · Ctrl+Y o Ctrl+Mayús+Z (todo se puede deshacer) |
| Ver colisiones | Casilla **Colisiones**: en rojo las casillas que bloquean y los bordes de la capa de terreno que no se cruzan andando |
| Pintar tiles, montañas, agua | La paleta de tiles y los grupos **Tiles** y **Altura** (arriba, «Por tiles») |
| Montañas, desniveles, suelo con la capa de B2W2 | **B2W2…** > la fila **Terreno** (ver abajo) |
| Bordes del agua, del camino, pie de las montañas | Solos al pintar (**Bordes automáticos**, abajo); la casilla **Bordes** de la fila Terreno los quita |
| Poner o quitar colisiones | **Bloquear** / **Liberar** en la fila Terreno (detrás de «Colisión:»): sin tocar el suelo |
| Borrar árboles y adornos que vienen en el mapa de B2W2 | **Recortar** (con «y su colisión» deja pisar donde estaban); **Restaurar** lo devuelve |
| Personajes (NPC, los OW) y warps | **Personajes** (5): se ven siempre; clic elige, arrastrar cambia de casilla, panel a la derecha (ver abajo) |
| Guardar | Ctrl+S (**Guardar*** si hay cambios) |
| Probar | **Probar aquí** (Ctrl+F5): guarda y lo juega en la pestaña Jugar desde la casilla del cursor; Mayús+Ctrl+F5 en ventana aparte |

El inspector (abajo a la derecha) enseña el prop elegido: nombre, modelo, **Sobre el suelo**
(«apoyado», «flotando +N», «enterrado −N»), posición X, altura Y, Z y giro, que se pueden escribir,
y botones para girar, poner en el suelo, duplicar y borrar. Sin nada elegido se vacía.

## Mapas nuevos
**Nuevo…** (junto al desplegable de mapas) crea un mapa 3D sin trozos de B2W2. Por defecto **por tiles**
(`NuevoMapa3D.crear_con_tiles`: un rectángulo llano del tile de suelo elegido del tileset; ver «Por
tiles»). Con «Cómo se hace: Capa de terreno de B2W2», como antes: un rectángulo llano de
casillas de la capa de terreno editable (de 1 a 128 por lado, del material elegido, a altura 0) con el
juego de texturas elegido (los del proyecto que tienen las texturas de la capa). Escribe
`data/mapas3d/<zona>.json` (cámara y fondo de B2W2, llegada en medio y, si el proyecto las tiene, las
animaciones de patrón, para la orilla animada) y `scenes/maps3d/<zona>.tscn`
(Mapa3DBW2 con Trozos, Props, Personajes y la capa), lo abre y sale en DEBUG > Mapas 3D. Se sigue con la
fila Terreno: el ratón apunta también al vacío hasta 32 casillas alrededor de la capa, así que **Subir**,
**Pintar**… ahí amplían el mapa. Núcleo: `nucleo/nuevo_mapa_3d.gd` (`NuevoMapa3D`); diálogo:
`ui/dialogo_nuevo_mapa_3d.gd`. Prueba: `tests/test_nuevo_mapa_3d.gd`.

## Personajes y warps
Los personajes del mapa (los OW: nodos de `Personajes` en la escena, script `Personaje3DBW2`) se ven en
la vista con su gráfico, de pie en su casilla y mirando a su dirección (el cuadro quieto de la hoja); los
warps del JSON, como cajas cian con su destino («→ aspertia_gate»).

Con la herramienta **Personajes** (5) la derecha pasa a ser el panel de personajes:
- **Clic** en un personaje lo elige; **arrastrarlo** lo lleva a otra casilla (un paso de deshacer; no
  se ponen dos en la misma casilla).
- **Clic en una casilla vacía** la apunta: **Añadir personaje en (x, z)** pone uno ahí (con el gráfico
  `youngster` si lo hay).
- **Es un cartel**: no se ve ni se gira; es lo que se lee al pulsar A delante (el dibujo es el tile
  o el modelo de su casilla; estilo `cartel_0`…`cartel_3`).
- El panel: **Nombre** (renombra el nodo), **Gráfico** (los `RpgObjectGraphics` de `data/characters/`),
  **Casilla X / Z**, **Mirando**, **Hace** (quieto, mirar alrededor, deambular), **Radio** (al deambular),
  **Estilo** de la caja de mensajes y **lo que dice** (una línea en blanco separa páginas), y **Borrar**.
- **Supr** borra el elegido. Todo se deshace.

Como Godot, no escribe en la escena las propiedades que quedan con su valor por defecto. Los warps de
momento solo se ven (vienen de B2W2, `tools/rpg/build_bw2_mapa3d.py`). Núcleo: `nucleo/personajes_3d.gd`
(`Personajes3D`, con los comandos `Crear`, `Cambiar` y `Borrar`); vista y panel: `ui/herr_eventos_3d.gd`.

## Contacto con el suelo
- Se compara el **punto de apoyo** del prop con la altura del terreno bajo su origen; apoyado si
  la diferencia es menor de 0,5 (`Apoyo3D`).
- El punto de apoyo es el más bajo entre el **origen** del modelo y la **base de su caja**. En
  B2W2 el origen de los props está en el suelo y la malla empieza 2 o 3 unidades más arriba (casas,
  carteles, fuentes: lo comprobado en los 35 props de Ciudad Hiún; el generador los pone con el origen
  a la altura del terreno), así que en ellos apoya el origen: si «Al suelo» bajara la base, se
  enterrarían 2 o 3. Los de Naturaleza también tienen el origen en el suelo. Un modelo importado con
  el origen en el centro (su caja baja del origen) apoya la base de la caja.
- **Al suelo** (G), **Colocar** y el **Pincel** ponen el punto de apoyo en el terreno.

## Pincel y goma
- **Pincel** (3) pinta el modelo elegido en la paleta: arrastrar pone una instancia en el centro de
  cada celda bajo el pincel, sobre el terreno, saltando las celdas que ya tienen ese modelo (repasar
  no duplica). Mientras se arrastra se ve lo que se va a poner; al soltar se aplica.
- Opciones (debajo de la barra): **tamaño** 1 × 1, 3 × 3 o 5 × 5 celdas; **celda**: la del modelo
  (16 la hierba, las flores y la jardinera, 32 los árboles: `celda` de su `data.json`; para otros
  modelos, su caja redondeada a casillas), 8, 16, 32 o la **rejilla** de la barra; **giro al azar**
  (0, 90, 180 o 270°).
- **Goma** (4) quita los props cuyo origen cae bajo el pincel; con **solo ese modelo** (por defecto),
  solo los del modelo elegido en la paleta.
- Cada trazo (pulsar, arrastrar, soltar) es **un** paso de deshacer (`ComandoPincel3D`).
- La hierba alta pintada es solo lo que se ve: los encuentros salen del **tipo de casilla** del
  terreno, que se pinta aparte.

## Biblioteca de B2W2 y carpetas
- **Todos los recursos de mapas de B2W2** están en la biblioteca de Nova, `extraido/bw2/mapas3d/`
  (no se versiona; se crea con `python3 tools/rpg/extraer_bw2_mapas.py`, ~130 MB): 671 props
  únicos (de las 6.331 copias de pokebw2, quitando repetidos) y los 1.065 trozos de mapa.
- **Ordenados por carpetas** (`tools/rpg/bw2_biblioteca.py`): `props/exterior/<carpeta>/<nombre>/` y
  `props/interior/<carpeta>/<nombre>/`, donde la carpeta es un tipo cuando el nombre lo dice
  (`puertas`, `carteles`, `rocas`, `arboles`, `warps`, `cielo`, `mobiliario`, `vallas`), `comunes` si el
  mismo modelo está en varios lugares, `compartidos` si es de un lote compartido de pokebw2, o el
  lugar (`aspertia_city`…); los trozos, en `mapas/<juego de texturas>/<trozo>/`.
- **La paleta** enseña cada modelo con **su carpeta entre paréntesis** («c12_house_01
  (aspertia_city)», «door01 (puertas)», «arbol (naturaleza)», «mi_fuente (modelos3d)»). Los de la
  biblioteca salen más tenues: al elegirlos se **copian al proyecto** (con sus texturas, a la misma
  ruta en `graphics/bw2_campo/`), así cada juego solo lleva lo que usa.
- La plantilla usa la misma organización (`build_bw2_mapa3d.py` usa `bw2_biblioteca.py`).

## Añadir modelos
- **Naturaleza** (árboles, hierba alta, flores, jardinera): en B2W2 la vegetación no son props, va
  dentro del modelo de cada trozo (un árbol de Ciudad Hiún son tres capas horizontales de 32 × 32 y
  dos planos verticales cruzados; un bosquecillo es una sola capa grande con la textura repetida).
  `tools/rpg/build_bw2_naturaleza.py` recorta de los trozos de pokebw2 los triángulos de esos
  materiales dentro de una caja (cortando los polígonos por la caja, así que salen las mismas UV),
  los centra con el origen en el suelo y escribe
  `graphics/bw2_campo/props/naturaleza/<nombre>/model.glb` (con su `data.json`) y las texturas en
  `naturaleza/textures/`, con sus materiales y samplers (modo de repetición): se ven igual que en el
  mapa (puesta encima de la original, la copia cambia 0 píxeles en las flores; solo las capas
  translúcidas, que se mezclan dos veces, cambian algunos). Hay `arbol`, `arbol_monte`,
  `hierba_alta`, `flores`, `flores_ruta` y `jardinera`; para sacar otro, una entrada más en
  `MODELOS` del script (trozo, materiales, caja, origen, celda).
- **Los de B2W2**: la paleta lista todos los props de la plantilla
  (`graphics/bw2_campo/props/exterior/models/<lote>/<prop>/model.glb`), por lote (`aspertia_city`…).
  Para tener los de otro lugar, se genera su mapa con `tools/rpg/build_bw2_mapa3d.py --zona <zona>`.
- **Los tuyos**: **Importar .glb…** en la paleta. Copia el modelo a
  `graphics/modelos3d/<nombre>/<nombre>.glb` con las texturas que use (las rutas del GLB pasan a
  ser las de la carpeta nueva) y sale en la categoría **Importados**. También vale copiarlo a mano a
  esa carpeta y pulsar **Refrescar**.
- Se ven y se juegan con el material de la DS (sin filtrar, con el color de vértice y el modo de
  repetición de cada eje). Al guardar, el editor apunta en `data/mapas3d/<zona>.json`
  (`repeticion`) el modo de repetición de los modelos nuevos: Godot lo pierde al importar y el
  juego lo necesita.
- Se recomienda la escala de B2W2: una casilla mide 16 unidades.

## Terreno: elevaciones, acantilados, rampas y tipo de suelo
Los trozos de B2W2 son una malla fija y no se pueden recortar, así que el terreno editable es una
**capa propia por casillas** encima de ellos: cada casilla pintada tiene su altura, su material y su
tipo de casilla de B2W2. Sirve para levantar sobre el suelo de la ciudad y para construir zonas
nuevas en las celdas vacías de la matriz alrededor (ampliar el mapa: el ratón también apunta al
vacío junto a los trozos, a altura 0).

![Pinceles de terreno](screenshots/editor_mapas_3d_terreno.png)

Se pinta como los tiles del 2D, con la segunda fila de la barra:

| Pincel | Qué hace |
|---|---|
| **Subir** / **Bajar** | Sube o baja las casillas del pincel un **paso** (16 = una casilla: acantilado; 8 = escalón que se anda) |
| **Aplanar** | Deja las casillas a la altura de la casilla donde empieza el trazo (y quita rampas) |
| **Pintar** | Pone el **material** y su tipo de casilla |
| **Rampa** / **Escalera** | La casilla sube hacia su vecina más alta de la capa (se elige sola); se anda por sus extremos, no por los lados |
| **Quitar** | Saca las casillas de la capa (vuelve el suelo de B2W2) |

- **Material**: Hierba, Hierba alta (encuentros), Camino, Arena, Baldosa, Agua (surf), Roca (bloquea).
  Es también el de las casillas nuevas al subir o bajar.
- **Pincel** 1×1, 3×3 o 5×5, con su contorno sobre el terreno bajo el ratón.
- Clic y arrastrar: cada casilla cambia **una vez por trazo** (arrastrar Subir no la sigue subiendo) y
  el trazo entero es **un paso de deshacer**. Mientras se arrastra solo cambia la vista.
- Se ve como en el juego: las tapas con las texturas del juego de texturas del área (hierba
  `grass01ax`, camino `michi01b`, arena `out65_zimen1`, baldosa `C12_tile`, agua `ike01`, roca `gake01a`,
  escalones `kaidan01a`, hierba alta con las capas `kusa_ec2` y `kusa_ec1`) y, donde la vecina queda
  más baja, una pared de acantilado `yamagake01` con el borde de arriba `gake1_1` (hierba) o `gake1_3`
  (camino); texel exacto y sin luz, como los trozos (1 texel = 1 unidad, como en B2W2). Y los
  **bordes automáticos** (abajo).
- Al juego le llega en la misma escena: alturas, colisión (no se cruza un desnivel de más de 8) y el
  tipo de casilla (agua para el surf, hierba alta para los encuentros). `docs/MAPA_3D_BW2.md`.
- Bajar por debajo del suelo de un trozo no se ve (la malla del trozo queda encima): para un estanque
  o un foso, primero se sube alrededor (o se hace en una zona nueva).

### Bordes automáticos
Al pintar, la malla pone sola los bordes que en B2W2 vienen montados en los trozos (sin pinceles
aparte): basta pintar el agua, el camino o subir una meseta. La casilla **Bordes** de la fila Terreno
los quita (un paso de deshacer; en la escena, `bordes = false`).

![Bordes automáticos: orilla del estanque, hierba sobre el camino y la arena, bordillo y pie de la meseta](screenshots/editor_mapas_3d_bordes.png)

| Dónde | Qué sale | Cómo es en los trozos de B2W2 |
|---|---|---|
| Agua junto a tierra (de la capa o de los trozos, no más baja) | En el agua, a lo largo de la orilla: la sombra `kawa_fuchi.1` (6 de ancho, **animada**: es del paquete de animaciones de patrón del área) y encima la orilla de piedra `shore01` (4 de ancho) | `shore01`: tira de 4 en el borde del estanque de Ciudad Hiún, v de 0 (tierra) a 16 (agua); `kawa_fuchi`: tira de 6 sobre el agua de los ríos, v de 0 (orilla) a 8 |
| Camino junto a hierba (o hierba alta) | `michi01a` (la hierba que asoma sobre el camino), 8 de ancho en el camino | Tira de 16 entre `grass01ax` y `michi01b`, v de 0 (hierba) a 16 (camino), 2 texels por unidad a lo largo |
| Arena junto a hierba | Solo el flequillo de hierba y la raya de tierra de `michi01a` (5 de ancho) | (no hay textura de arena-hierba en el juego de texturas) |
| Baldosa junto a otro suelo | El bordillo `C12_tile04`, 4 de ancho | Tira de 4 al borde de la plaza de Ciudad Hiún |
| Pie de las paredes | La roca `gake01a` (mitad de abajo, que se deshace en el suelo) sale 4 hacia fuera y sube 4 por la pared, si quedan 8 de pared bajo la tira de arriba; no sobre el agua (allí va la orilla) ni en el vacío | Bajo `yamagake01`, `gake01a` baja inclinado de la pared al suelo, v de 0 a 16 |
| Arriba de las paredes | La tira `gake1_1` (hierba) o `gake1_3` (camino), como antes | `gake1_1` / `gake1_3` arriba de `yamagake01` |

- Las franjas van dentro de su casilla y solo junto a vecinas a la misma altura (la orilla: no más
  bajas). Las **esquinas de fuera** (dos lados con borde) se unen a inglete por la diagonal; las **de
  dentro** (la vecina en diagonal pone el borde y las dos de los lados son del mismo material) siguen
  las franjas de las vecinas hasta la esquina. Sin huecos ni solapes (la prueba mide el área de la
  orilla de un estanque en L y la planta del pie de una meseta en L).
- El pie, igual: en una esquina de fuera se alarga hasta unirse a inglete con el del otro lado y en una
  de dentro se acorta para no cruzarse con el de la vecina.
- Las franjas van un poco por encima de la tapa (`ALZA`, 0,125; la orilla en dos capas) con un canto
  hasta la tapa en el borde de fuera, así no se ve rendija ni pelea de profundidad.
- Solo se ponen las texturas de borde que tenga el juego de texturas del mapa (`hay` en `geometria`).
- Están en `FRANJAS` y `PIE*` de `TerrenoEditableBW2` (y la copia de `CapaTerreno3D`): un borde nuevo
  es una fila más de `FRANJAS` (material, materiales vecinos, textura, ancho, escala a lo largo, v del
  borde y del final, capa).

### Colisiones y lo que viene dentro de los trozos
En B2W2 los árboles, setos, flores y muchos adornos no son props: van horneados en el modelo de cada
trozo, y su colisión está en el tipo de casilla. Para cambiarlos sin tapar el suelo, la fila Terreno
tiene, detrás de **Colisión:**:

| Pincel | Qué hace |
|---|---|
| **Bloquear** | La casilla no se puede pisar (el suelo sigue igual) |
| **Liberar** | La casilla se puede pisar aunque su tipo de B2W2 bloquee |
| **Recortar** | Quita de la malla de los trozos lo que **sobresale del suelo** en la casilla (el árbol, el seto); con **y su colisión** (por defecto) también la libera si bloqueaba |
| **Restaurar** | Quita Bloquear, Liberar y Recortar de las casillas: vuelve lo de B2W2 |

Al elegir uno se encienden las **Colisiones**. Recortar corta los triángulos por la rejilla de casillas
(interpolando UV y color, así que lo que queda se ve igual) y quita los trozos cuyo centro está más de 1
unidad por encima del suelo del trozo: el suelo se queda. Es el mismo código en el editor
(`nucleo/recorte_trozos_3d.gd`) y en el juego (`scripts/maps3d/recorte_trozos_bw2.gd`, copia exacta).

### Formato en la escena
Un nodo `TerrenoEditable` (Node3D) hijo de la raíz de `scenes/maps3d/<zona>.tscn`, con el script de
la plantilla `res://scripts/maps3d/terreno_editable_bw2.gd` (`TerrenoEditableBW2`):

```
[node name="TerrenoEditable" type="Node3D" parent="."]
script = ExtResource("22_nova")
casillas = PackedInt32Array(46, 768, 16, 0, 8388608, 47, 768, 16, 1, 2359300, ...)
texturas = "res://graphics/bw2_campo/maps/textures/aspertia_city"
```

`casillas`: 5 enteros por casilla, ordenadas por fila (z) y columna (x):

| Campo | Qué es |
|---|---|
| `x`, `z` | Casilla del mundo (`Mapa3DBW2.casilla_de`) |
| `altura` | Altura de la tapa en unidades de la DS (múltiplo de 8; una casilla mide 16) |
| `forma` | bits 0-7 material (`TerrenoEditableBW2.MATERIALES`), bits 8-10 rampa hacia (0 ninguna, 1 norte −z, 2 este +x, 3 sur +z, 4 oeste −x), bit 11 escalera |
| `tipo` | Tipo de casilla de B2W2 (32 bits con signo): clase en los 16 bits bajos y flags en los altos (colisión 0x1, agua 0x2, encuentro 0x4; `include/field/field_map.h`) |

Y, solo si hay: `bordes = false` (sin bordes automáticos), `colisiones = PackedInt32Array(x, z, valor, …)` (1 bloquea, 0 libre; `Mapa3DBW2.bloquea`
lo mira antes que el tipo) y `recortes = PackedInt32Array(x, z, …)` (casillas recortadas; `Mapa3DBW2` las
quita de las mallas de los trozos al cargar, antes de poner los materiales de la DS).

Los tipos de los materiales son los de Ciudad Hiún: suelo `0x800000`, hierba alta `0x240004`
(`TILE_CLASS_GRASS` + encuentro), arena `0x80000b`, agua `0x56003d` (`TILE_CLASS_WATER_3D` + agua y
encuentro), roca `0x810001` (colisión). La rampa sube hasta la altura de la vecina hacia la que mira
(si no es de la capa o no está más alta, queda llana). Sin casillas, el nodo se quita. Como va en la
escena, el deshacer (texto de la escena) lo cubre y el juego lo carga directo.

## Cómo está hecho (para ampliarlo)
Todo en `main/Tool/editor_mapas/tres_d/`:

| Archivo | Qué hace |
|---|---|
| `nucleo/mapa_3d_doc.gd` (`Mapa3DDoc`) | La escena con `TscnDocumento` (lo que no se toca queda byte a byte) y su JSON. Props: las instancias hijas de `Props` (`props()`, `anadir`, `poner_transform`, `quitar`) |
| `nucleo/comando_3d.gd` (`Comando3D`) | Los cambios: `Crear`, `Borrar`, `Transformar`, `Duplicar` |
| `nucleo/historial_3d.gd` (`Historial3D`) | Deshacer y rehacer: guarda el texto de la escena antes y después de cada comando |
| `nucleo/terreno_3d.gd` (`Terreno3D`) | Altura y colisión (el mismo cálculo que `Mapa3DBW2` en el juego, con la capa editable delante) y el rayo del ratón sobre el terreno |
| `nucleo/capa_terreno_3d.gd` (`CapaTerreno3D`) | La capa de terreno editable: leerla y escribirla en la escena, los cambios de los pinceles y una **copia** del cálculo del juego (`TerrenoEditableBW2`: altura, paso, malla) |
| `nucleo/comando_terreno_3d.gd` (`ComandoTerreno3D`) | Un trazo de pincel de terreno (un paso de deshacer) |
| `ui/herr_terreno.gd` (`HerrTerreno3D`) | La fila de pinceles de terreno, el trazo, la malla de la capa en la vista, el contorno del pincel y los bordes en «Colisiones» |
| `nucleo/modelo_glb.gd` (`ModeloGlb`) | Carga los .glb del proyecto (sin importarlos en Nova), el material de la DS y el modo de repetición de cada material |
| `nucleo/catalogo_modelos_3d.gd` (`CatalogoModelos3D`) | Los modelos que se pueden poner y `importar` |
| `nucleo/apoyo_3d.gd` (`Apoyo3D`) | Si un prop toca el suelo (punto de apoyo, estado, texto) y «Al suelo» |
| `nucleo/pincel_3d.gd` (`Pincel3D`), `nucleo/comando_pincel_3d.gd` (`ComandoPincel3D`) | Pincel y goma sin interfaz: celdas, ocupadas, dónde va cada instancia, qué borra; el trazo como un comando |
| `ui/herr_pincel_3d.gd` (`HerrPincel3D`), `ui/barra_pincel_3d.gd` (`BarraPincel3D`) | El pincel en la vista (contorno, vista previa, trazo) y sus opciones |
| `ui/ayuda_suelo_3d.gd` (`AyudaSuelo3D`) | La huella y la línea de contacto con el suelo, con su color |
| `ui/vista_mapa_3d.gd` (`VistaMapa3D`) | La vista: cámara, cursor, elegir, arrastrar, colocar, colisiones |
| `ui/paleta_modelos_3d.gd`, `ui/editor_mapas_3d.gd` (`EditorMapas3D`) | La paleta y el panel (barras, inspector, atajos, Probar aquí) |
| `addons/nova_tiles3d/` (`Tileset3D`, `RejillaTiles3D`, `MallaTiles3D`, `Autotile3D`, `GeneradorTiles3D`, `CapaTiles3D`, `MaterialTiles3D`) | Los tiles 3D: el mismo código en el editor y en el juego (`docs/EDITOR_MAPAS_3D_TILES.md`) |
| `nucleo/tiles_3d_doc.gd` (`Tiles3DDoc`), `nucleo/comando_tiles_3d.gd` (`ComandoTiles3D`) | Leer y escribir el nodo `Tiles3D` de la escena; un trazo de tiles (un paso de deshacer) |
| `ui/herr_tiles_3d.gd` (`HerrTiles3D`), `ui/paleta_tiles_3d.gd` (`PaletaTiles3D`), `ui/dialogo_nuevo_tile_3d.gd` (`DialogoNuevoTile3D`) | Las herramientas de tiles en la vista, la paleta de la izquierda y el creador de tiles |

- **Una operación nueva**: una subclase de `Comando3D` con `aplicar(doc)` (usando las funciones de
  `Mapa3DDoc`) y `nombre()`, y un botón o atajo en `EditorMapas3D` que la pase a `ejecutar()`. El
  deshacer sale solo.
- **Más carpetas de modelos**: `CatalogoModelos3D.CARPETAS`.
- **Un material de terreno nuevo**: una fila más en `MATERIALES` de `TerrenoEditableBW2` (plantilla)
  y la misma en `CapaTerreno3D` (la prueba compara los dos, también el texto: materiales, bordes y
  malla); sus bordes, filas en `FRANJAS`.
- **Una herramienta nueva de la vista**: un valor más en `VistaMapa3D.Herramienta` y su caso en
  `_clic`, que pide el cambio con una señal (la vista no cambia el mapa).
- El juego (plantilla, `scripts/maps3d/`) no depende del editor: la escena que guarda es la misma
  que se ve en Godot y que juega `Mapa3DBW2`. «Probar aquí» pasa la casilla con
  `--nova-mapa3d=<x>,<z>,<dir>` (`Mapa3DBW2.inicio_pedido`).
- `tools/rpg/build_bw2_mapa3d.py` no vuelve a escribir una escena que ya existe (lo editado no se
  pierde) salvo con `--sobrescribir`, y en el JSON conserva los `repeticion` del editor.

Pruebas: de los tiles `tests/test_tiles3d.gd`, `tests/test_editor_mapas_3d.gd`, de los personajes `tests/test_personajes_3d.gd` y, del terreno, `tests/test_terreno_editable_3d.gd` (pinceles,
deshacer de un trazo byte a byte, guardar, bordes automáticos y sus esquinas, y en un proyecto nuevo que el juego da
lo mismo que el editor: vértices y uv, con los bordes, y la orilla animada).

## Lo que falta (siguientes pasos)
- **Terreno**: más bordes (arena con su propia textura, agua translúcida con fondo `mizu_sita2` como el
  estanque de Ciudad Hiún, bordes junto a rampas y escaleras, esquinas redondeadas con `gake1_0`), saltos
  de salientes (`TILE_CLASS_LEDGE_*`) y verla en el editor de Godot (el script de la capa no es `@tool`).
  En el editor la orilla no se anima (sí en el juego).
- **Eventos** sobre el mapa 3D: NPC, warps, carteles y disparadores, como en la pestaña Eventos 2D.
- **Miniaturas** de los modelos en la paleta.
- Más modelos de Naturaleza (setos, vallas, árboles de otras zonas con su juego de texturas).
- **Mapas nuevos** desde el editor (hoy, con `build_bw2_mapa3d.py`) y **trozos** (cambiar o mover
  el terreno de un trozo).
- Importar `.gltf` (con su `.bin`) y otros formatos, además de `.glb`.
