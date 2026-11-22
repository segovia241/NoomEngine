# Editor de mapas 3D

Los mapas 3D de B2W2 (`scenes/maps3d/<zona>.tscn`, ver `docs/MAPA_3D_BW2.md`) se editan en Nova,
en la pestaña **Mapas**, marcando la casilla **Vista 3D** de la barra. La idea es que sea casi
igual de fácil que el 2D: elegir un modelo de la paleta, hacer clic en el mapa, moverlo, girarlo y
guardar. Quitar la casilla vuelve al editor 2D.

![Editor de mapas 3D](screenshots/editor_mapas_3d.png)

## Uso
| Para | Cómo |
|---|---|
| Elegir mapa | El desplegable de la barra (los de `data/mapas3d/` con su escena) |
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
| Ver colisiones | Casilla **Colisiones**: en rojo las casillas que bloquean |
| Guardar | Ctrl+S (**Guardar*** si hay cambios) |
| Probar | **Probar aquí** (Ctrl+F5): guarda y lo juega en la pestaña Jugar desde la casilla del cursor; Mayús+Ctrl+F5 en ventana aparte |

El inspector (abajo a la derecha) enseña el prop elegido: nombre, modelo, **Sobre el suelo**
(«apoyado», «flotando +N», «enterrado −N»), posición X, altura Y, Z y giro, que se pueden escribir,
y botones para girar, poner en el suelo, duplicar y borrar. Sin nada elegido se vacía.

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

## Cómo está hecho (para ampliarlo)
Todo en `main/Tool/editor_mapas/tres_d/`:

| Archivo | Qué hace |
|---|---|
| `nucleo/mapa_3d_doc.gd` (`Mapa3DDoc`) | La escena con `TscnDocumento` (lo que no se toca queda byte a byte) y su JSON. Props: las instancias hijas de `Props` (`props()`, `anadir`, `poner_transform`, `quitar`) |
| `nucleo/comando_3d.gd` (`Comando3D`) | Los cambios: `Crear`, `Borrar`, `Transformar`, `Duplicar` |
| `nucleo/historial_3d.gd` (`Historial3D`) | Deshacer y rehacer: guarda el texto de la escena antes y después de cada comando |
| `nucleo/terreno_3d.gd` (`Terreno3D`) | Altura y colisión (el mismo cálculo que `Mapa3DBW2` en el juego) y el rayo del ratón sobre el terreno |
| `nucleo/modelo_glb.gd` (`ModeloGlb`) | Carga los .glb del proyecto (sin importarlos en Nova), el material de la DS y el modo de repetición de cada material |
| `nucleo/catalogo_modelos_3d.gd` (`CatalogoModelos3D`) | Los modelos que se pueden poner y `importar` |
| `nucleo/apoyo_3d.gd` (`Apoyo3D`) | Si un prop toca el suelo (punto de apoyo, estado, texto) y «Al suelo» |
| `nucleo/pincel_3d.gd` (`Pincel3D`), `nucleo/comando_pincel_3d.gd` (`ComandoPincel3D`) | Pincel y goma sin interfaz: celdas, ocupadas, dónde va cada instancia, qué borra; el trazo como un comando |
| `ui/herr_pincel_3d.gd` (`HerrPincel3D`), `ui/barra_pincel_3d.gd` (`BarraPincel3D`) | El pincel en la vista (contorno, vista previa, trazo) y sus opciones |
| `ui/ayuda_suelo_3d.gd` (`AyudaSuelo3D`) | La huella y la línea de contacto con el suelo, con su color |
| `ui/vista_mapa_3d.gd` (`VistaMapa3D`) | La vista: cámara, cursor, elegir, arrastrar, colocar, colisiones |
| `ui/paleta_modelos_3d.gd`, `ui/editor_mapas_3d.gd` (`EditorMapas3D`) | La paleta y el panel (barra, inspector, atajos, Probar aquí) |

- **Una operación nueva**: una subclase de `Comando3D` con `aplicar(doc)` (usando las funciones de
  `Mapa3DDoc`) y `nombre()`, y un botón o atajo en `EditorMapas3D` que la pase a `ejecutar()`. El
  deshacer sale solo.
- **Más carpetas de modelos**: `CatalogoModelos3D.CARPETAS`.
- **Una herramienta nueva de la vista**: un valor más en `VistaMapa3D.Herramienta` y su caso en
  `_clic`, que pide el cambio con una señal (la vista no cambia el mapa).
- El juego (plantilla, `scripts/maps3d/`) no depende del editor: la escena que guarda es la misma
  que se ve en Godot y que juega `Mapa3DBW2`. «Probar aquí» pasa la casilla con
  `--nova-mapa3d=<x>,<z>,<dir>` (`Mapa3DBW2.inicio_pedido`).
- `tools/rpg/build_bw2_mapa3d.py` no vuelve a escribir una escena que ya existe (lo editado no se
  pierde) salvo con `--sobrescribir`, y en el JSON conserva los `repeticion` del editor.

Prueba: `tests/test_editor_mapas_3d.gd`.

## Lo que falta (siguientes pasos)
- **Terreno**: pintar colisiones y alturas por casilla (hoy solo se ven, con **Colisiones**).
- **Eventos** sobre el mapa 3D: NPC, warps, carteles y disparadores, como en la pestaña Eventos 2D.
- **Miniaturas** de los modelos en la paleta.
- Más modelos de Naturaleza (setos, vallas, árboles de otras zonas con su juego de texturas).
- **Mapas nuevos** desde el editor (hoy, con `build_bw2_mapa3d.py`) y **trozos** (cambiar o mover
  el terreno de un trozo).
- Importar `.gltf` (con su `.bin`) y otros formatos, además de `.glb`.
