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
| Girar | R (90°) · Mayús+R (−90°) · el campo «Giro» del inspector |
| Poner un modelo | Elegirlo en la **paleta** (pasa a **Colocar**, 2) y clic en el mapa; se ve dónde quedará |
| Duplicar / borrar | Ctrl+D (al lado, un paso de rejilla) · Supr |
| Deshacer / rehacer | Ctrl+Z · Ctrl+Y o Ctrl+Mayús+Z (todo se puede deshacer) |
| Ver colisiones | Casilla **Colisiones**: en rojo las casillas que bloquean |
| Guardar | Ctrl+S (**Guardar*** si hay cambios) |
| Probar | **Probar aquí** (Ctrl+F5): guarda y lo juega en la pestaña Jugar desde la casilla del cursor; Mayús+Ctrl+F5 en ventana aparte |

El inspector (abajo a la derecha) enseña el prop elegido: nombre, modelo, posición X, altura Y, Z y
giro, que se pueden escribir, y botones para girar, poner en el suelo, duplicar y borrar.

## Añadir modelos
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
- **Mapas nuevos** desde el editor (hoy, con `build_bw2_mapa3d.py`) y **trozos** (cambiar o mover
  el terreno de un trozo).
- Importar `.gltf` (con su `.bin`) y otros formatos, además de `.glb`.
