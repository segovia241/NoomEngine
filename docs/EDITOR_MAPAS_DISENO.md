# Editor de mapas de Nova: diseño

Diseño (sin implementar) de un editor de mapas dentro de la app Nova que haga todo lo que hace
**Porymap** (`../porymap`, el editor de los decomps de GBA), adaptado al formato de Nova: un mapa es
una escena `.tscn` con raíz `RpgMap`, capas `TileMapLayer`, la capa `Permissions`, nodos
`ObjectEvent`, `RpgWarp`, `RpgCoordEvent`, scripts `.pks`, tablas `EncounterTable`, estaciones y
el custom data `behavior` de los TileSet.

Contenido:
1. [Inventario de Porymap](#1-inventario-de-porymap) (144 funciones, con su archivo)
2. [Estado en Nova](#2-estado-en-nova) (qué existe, qué es parcial, qué falta)
3. [Arquitectura propuesta](#3-arquitectura-propuesta)
4. [Interfaz](#4-interfaz)
5. [Plan por fases y paquetes para agentes](#5-plan-por-fases)
6. [Decisiones abiertas](#6-decisiones-abiertas)

Documentos relacionados: `docs/MAPS_TRAVEL.md` (warps, conexiones, música, cartel),
`docs/RPG_BASE.md` (casillas, colisión, elevación, comportamientos, modo Collision del editor de
layouts), `docs/CONVERTIR_EMERALD.md` y `docs/guia_claude/10_tilesets_emerald.md` (formato de
pokeemerald y su traducción), `docs/ESTILO_NOVA.md` (tema y componentes), `docs/JUGAR_EN_NOVA.md`
(pestaña Jugar), `docs/SANDBOX.md`.

---

## 1. Inventario de Porymap

Fuente: el manual (`docsrc/manual/*.rst`, leído entero) y el código (`src/`, `include/`, `forms/`).
Rutas relativas a `../porymap`. La columna «Dónde» cita el archivo y, cuando ayuda, la clase,
función o acción (`actionX` de `forms/mainwindow.ui`).

### A. Proyecto y lista de mapas

| # | Función | Dónde | Qué hace |
|---|---|---|---|
| A1 | Abrir / cerrar / recargar proyecto | `src/mainwindow.cpp` (`action_Open_Project` Ctrl+O, `action_Close_Project` Ctrl+W, `action_Reload_Project`), `src/project.cpp` | Lee el decomp entero (map_groups.json, layouts.json, headers de tilesets, constantes) |
| A2 | Abrir el último proyecto al arrancar | `src/ui/preferenceeditor.cpp`, `src/config.cpp` | Preferencia «Open recent project on launch» |
| A3 | Lista por **grupos** `[AA.BB]` | `src/ui/maplistmodels.cpp` (`MapGroupModel`) | Árbol grupo → mapas, con número de grupo y de mapa (`MAP_GROUP`/`MAP_NUM`) |
| A4 | Lista por **secciones** (Locations, `MAPSEC_*`) | `maplistmodels.cpp` (`MapLocationModel`) | Agrupa por la sección de la cabecera (la del mapa de región) |
| A5 | Lista por **layouts** | `maplistmodels.cpp` (`LayoutTreeModel`) | Agrupa por layout; permite abrir y editar un layout sin mapa (solo pestaña Map) |
| A6 | Filtro de la lista | `src/ui/filterchildrenproxymodel.cpp` | Muestra carpetas y mapas que contienen el texto |
| A7 | Barra de la lista | `src/ui/maplisttoolbar.cpp`, `forms/maplisttoolbar.ui` | Nueva carpeta, ocultar vacías, expandir/plegar todo, candado para renombrar y reordenar grupos |
| A8 | Menú contextual de la lista | `src/mainwindow.cpp` | Nuevo mapa en la carpeta, duplicar mapa, borrar carpeta vacía |
| A9 | Iconos de estado | `maplistmodels.cpp`, `docsrc/manual/navigation.rst` | Sin cargar / cargado / abierto / sin guardar / error |
| A10 | Atrás / adelante entre mapas | `include/core/history.h` (`History<T>`), `actionBack`/`actionForward` (Alt+←/→) | Historial de navegación de mapas abiertos |
| A11 | Nuevo mapa | `src/ui/newmapdialog.cpp`, `newlayoutform.cpp`, `forms/newmapdialog.ui` (Ctrl+N) | Nombre, grupo (o grupo nuevo), layout nuevo o existente, tamaño, borde, tilesets, «Can Fly To» (heal location), cabecera plegable; recuerda los últimos valores |
| A12 | Nuevo layout | `src/ui/newlayoutdialog.cpp` (`action_NewLayout`) | Layout sin mapa |
| A13 | Duplicar mapa / layout | `actionDuplicate_Current_Map`, `actionDuplicate_Current_Layout` | Copia con nombre nuevo |
| A14 | Nuevo grupo / nueva sección | `src/ui/newmapgroupdialog.cpp`, `newlocationdialog.cpp` | Crea `MAP_GROUP` o `MAPSEC_*` |
| A15 | Nueva constante | `src/ui/newdefinedialog.cpp` | Crea un `#define` (flags, vars…) desde los desplegables |
| A16 | Guardar mapa / guardar todo | `src/project.cpp`, `action_Save` (Ctrl+S), `action_Save_Project` (Ctrl+Shift+S) | Escribe map.json, map.bin, border.bin, layouts.json, map_groups.json… |
| A17 | Vigilar archivos | `src/mainwindow.cpp` (`monitorFiles`, `fileWatcherWarning`) | Avisa y ofrece recargar si un archivo cambia fuera de Porymap |
| A18 | Abrir el proyecto en un editor de texto, la carpeta de config y el log | `actionOpen_Project_in_Text_Editor`, `actionOpen_Config_Folder`, `actionOpen_Log_File` | Atajos al sistema |

### B. Pintar metatiles

| # | Función | Dónde | Qué hace |
|---|---|---|---|
| B1 | Paleta de metatiles | `src/ui/metatileselector.cpp` | Primario + secundario seguidos, con zoom (deslizador) |
| B2 | Selección múltiple en la paleta y vista previa | `metatileselector.cpp`, `currentselectedmetatilespixmapitem.cpp` | Arrastrar elige un rectángulo; el panel «Selection» lo enseña |
| B3 | Seleccionar desde el mapa | `src/ui/layoutpixmapitem.cpp` (`updateMetatileSelection`, `select`) | Clic derecho (con lápiz o cubo) toma el metatile; arrastrando, un rectángulo **con su colisión y elevación** |
| B4 | Lápiz (N) | `layoutpixmapitem.cpp` (`paint`, `paintNormal`) | Pinta la selección; al arrastrar, el patrón encaja en la rejilla de su tamaño |
| B5 | Puntero (P) | `editor.cpp` | No pinta; selecciona (y en Eventos mueve) |
| B6 | Cubo (B) | `layoutpixmapitem.cpp` (`floodFill`) | Rellena la zona contigua igual, con el patrón de la selección |
| B7 | Relleno mágico (Ctrl + cubo) | `layoutpixmapitem.cpp` (`magicFill`) | Cambia **todas** las casillas iguales del mapa |
| B8 | Cuentagotas (E) | `layoutpixmapitem.cpp` (`pick`) | Toma el metatile de una casilla |
| B9 | Mover / desplazar la vista (M) | `src/ui/graphicsview.cpp` | Arrastrar; también botón central y rueda |
| B10 | Desplazar el mapa (S) | `layoutpixmapitem.cpp` (`shift`), `editcommands.cpp` (`ShiftMetatiles`) | Mueve todos los metatiles con vuelta al otro lado |
| B11 | Smart paths | `layoutpixmapitem.cpp` (`paintSmartPath`, `floodFillSmartPath`, `smartPathTable`) | Con una selección 3×3 (borde + centro) pinta caminos, estanques y montañas con sus bordes; casilla o Shift |
| B12 | Líneas rectas (Ctrl) | `layoutpixmapitem.cpp` (`lockNondominantAxis`) | Bloquea el eje según la dirección inicial; vale para colisión y shift |
| B13 | Prefabs | `src/ui/prefab.cpp`, `prefabcreationdialog.cpp`, `prefabframe.cpp` | Selecciones guardadas (crear desde selección con casillas activables, nombre), filtradas por par de tilesets, prefabs por defecto, `prefabs.json` |
| B14 | Cambiar el layout del mapa | `src/mainwindow.cpp` (desplegable Layout) | Un mapa puede alternar layouts (Route111) |
| B15 | Cambiar tilesets | `mainwindow.cpp` (desplegables primario/secundario) | Cambia el par del layout |
| B16 | Metatiles de triple capa | `src/ui/projectsettingseditor.cpp` («Enable Triple Layer Metatiles») | Metatiles con 3 capas de 4 tiles |

### C. Colisión y elevación

| # | Función | Dónde | Qué hace |
|---|---|---|---|
| C1 | Selector de 32 tipos | `src/ui/movementpermissionsselector.cpp` | Columna pasable / bloqueado × fila de elevación (0 transición, 1 surf, F multinivel) |
| C2 | Opacidad de la colisión | `src/ui/collisionpixmapitem.cpp` | Deslizador sobre el selector |
| C3 | Pintar colisión | `collisionpixmapitem.cpp`, `editcommands.cpp` (`ID_PaintCollision`, `ID_BucketFillCollision`, `ID_MagicFillCollision`) | Mismas herramientas (sin smart paths), con deshacer |
| C4 | Valores arbitrarios | `movementpermissionsselector.cpp`, ajustes «Collision Graphics», «Max Collision/Elevation» | Spinners de colisión y elevación; imagen del selector configurable |
| C5 | Tomar colisión del mapa | `collisionpixmapitem.cpp` | Clic derecho en el mapa |

### D. Borde y dimensiones

| # | Función | Dónde | Qué hace |
|---|---|---|---|
| D1 | Pintar el borde | `src/ui/bordermetatilespixmapitem.cpp`, `editcommands.cpp` (`PaintBorder`) | El 2×2 que se repite fuera del mapa |
| D2 | Tamaño de borde propio | `projectsettingseditor.cpp` («Enable Custom Border Size»), `forms/resizelayoutpopup.ui` | Ancho/alto del borde |
| D3 | Ver/ocultar borde y conexiones | `mainwindow.cpp` (casilla Border) | |
| D4 | Redimensionar | `src/ui/resizelayoutpopup.cpp`, `editcommands.cpp` (`ResizeLayout`) | Ventana interactiva: arrastrar los lados, mover el mapa dentro, spinners, reiniciar; lo que queda fuera se borra |
| D5 | Valores por defecto de mapa nuevo | `projectsettingseditor.cpp` («New Map Defaults») | Metatiles de borde, metatile, colisión y elevación iniciales |

### E. Conexiones

| # | Función | Dónde | Qué hace |
|---|---|---|---|
| E1 | Lista de conexiones | `src/ui/connectionslistitem.cpp`, `newmapconnectiondialog.cpp` | Añadir, quitar, abrir el destino; dirección, mapa, offset |
| E2 | Arrastrar para cambiar el offset | `src/ui/connectionpixmapitem.cpp`, `editcommands.cpp` (`MapConnectionMove`) | El vecino se arrastra a lo largo del borde |
| E3 | Cambiar dirección o mapa | `MapConnectionChangeDirection`, `MapConnectionChangeMap`, `MapConnectionAdd/Remove` | Con deshacer |
| E4 | Doble clic en el vecino | `editor.cpp` | Abre ese mapa (también desde Map y Events) |
| E5 | Espejo en el mapa conectado | `src/core/mapconnection.cpp` («Mirror to Connecting Maps») | Mantiene la conexión de vuelta (dirección contraria, offset con el signo cambiado) |
| E6 | Mapas de buceo / emerger | `src/ui/divingmappixmapitem.cpp` | Dive/Emerge sin offset y superposición con opacidad |
| E7 | Dibujo de los vecinos | `connectionpixmapitem.cpp`, `editor.cpp` | Los mapas conectados se ven alrededor (atenuados) |

### F. Eventos

| # | Función | Dónde | Qué hace |
|---|---|---|---|
| F1 | Objeto | `include/core/events.h` (`ObjectEvent`), `src/ui/eventframes.cpp` (`ObjectFrame`) | Nombre de local id, sprite, movimiento, radio X/Y, script, flag, tipo de entrenador, rango de visión / id de baya, elevación |
| F2 | Objeto clon | `events.h` (`CloneObjectEvent`) | Copia un objeto de otro mapa (FRLG) |
| F3 | Warp | `events.h` (`WarpEvent`), `WarpFrame` | Id, mapa destino, warp destino; aviso si no está sobre un metatile de warp («Warp Behaviors») |
| F4 | Disparador | `events.h` (`TriggerEvent`) | Script, var y valor |
| F5 | Disparador de clima | `events.h` (`WeatherTriggerEvent`) | Cambia el clima al pisarlo |
| F6 | Cartel | `events.h` (`SignEvent`) | Dirección en la que debe mirar el jugador, script |
| F7 | Objeto oculto | `events.h` (`HiddenItemEvent`) | Objeto, flag, cantidad, requiere Buscaobjetos |
| F8 | Base secreta | `events.h` (`SecretBaseEvent`) | Entrada de base secreta |
| F9 | Punto de curación | `events.h` (`HealLocationEvent`) | Id (para `setrespawn`), mapa de reaparición, NPC |
| F10 | Seleccionar | `src/ui/eventpixmapitem.cpp`, `editor.cpp` | Clic, Ctrl+clic para varios, spinner de índice; por sprite o por rectángulo (preferencia) |
| F11 | Mover | `eventpixmapitem.cpp`, `editcommands.cpp` (`EventMove`) | Arrastrar; spinners X, Y, Z |
| F12 | Crear, duplicar, borrar | `src/ui/neweventtoolbutton.cpp`, `EventCreate`, `EventDuplicate` (Ctrl+D), `EventDelete` (Supr) | Botón + con su tipo; aviso al borrar eventos con id |
| F13 | Lápiz de eventos | `editor.cpp` | Clic en vacío crea un evento del tipo del seleccionado bajo el cursor; clic derecho vuelve al puntero |
| F14 | Mover varios (Shift) | `editcommands.cpp` (`ID_EventShift`) | Arrastra todos los elegidos (o todos si se pulsa en vacío) |
| F15 | Doble clic para navegar | `editor.cpp` | Warp → abre el destino y elige su warp; clon → su objetivo; base secreta → su mapa |
| F16 | Desplegable de scripts | `eventframes.cpp`, preferencia «Script label autocomplete» | Scripts del mapa y los ya usados; se puede escribir cualquiera |
| F17 | Abrir scripts | `editor.cpp`, preferencias «Goto Line Command» / «Open Directory Command» | Abre el `.inc`/`.pory` del mapa o el archivo del script en su línea |
| F18 | Iconos y sprites | `projectsettingseditor.cpp` («Default Icons»), `src/project.cpp` (gráficos de `object_event_graphics_info*.h`) | Sprite real del objeto o icono por tipo; «N» azul si es dinámico |
| F19 | Eventos en la vista Mapa | `actionShow_Events_In_Map_View` | Los ve también al pintar |
| F20 | Regla | `src/ui/mapruler.cpp` | Con el puntero, clic derecho: mide casillas; clic izquierdo la fija |
| F21 | Copiar / pegar eventos | `editcommands.cpp` (`ID_EventPaste`) | Entre mapas |

### G. Encuentros salvajes

| # | Función | Dónde | Qué hace |
|---|---|---|---|
| G1 | Tabla por campo | `src/core/wildmoninfo.cpp`, `src/ui/encountertablemodel.cpp`, `encountertabledelegates.cpp`, `montabwidget.cpp` | land, water, rock_smash, fishing: especie, nivel mín/máx por hueco, % calculado, tasa |
| G2 | Activar / quitar / copiar campo | `montabwidget.cpp` | Botones + / − / copiar en cada pestaña |
| G3 | Grupos de encuentros | `wildmoninfo.cpp` | Varias tablas por mapa (versiones, hora del día), copiar desde la actual |
| G4 | Configurar campos | `src/mainwindow.cpp` (ventana «Configure JSON») | Huecos y su peso por campo, campos nuevos (headbutt) |
| G5 | Gráficas de resumen | `src/ui/wildmonchart.cpp` | Distribución de especies y de niveles, modo individual, temas |
| G6 | Buscar especie en todos los mapas | `src/ui/wildmonsearch.cpp` | Resultados ordenables; doble clic abre la tabla |
| G7 | Iconos de Pokémon | `projectsettingseditor.cpp` («Pokémon Icons») | En la tabla |

### H. Cabecera del mapa

| # | Función | Dónde | Qué hace |
|---|---|---|---|
| H1 | Música | `src/ui/mapheaderform.cpp`, `src/core/mapheader.cpp` | Canción al entrar |
| H2 | Sección y nombre del lugar | `mapheaderform.cpp` | `MAPSEC_*` y su nombre (compartido por la sección) |
| H3 | Requiere Destello | `mapheaderform.cpp` | Visión limitada |
| H4 | Clima | `mapheaderform.cpp` | `WEATHER_*` |
| H5 | Tipo de mapa | `mapheaderform.cpp` | `MAP_TYPE_*` (interior, ruta, ciudad…) |
| H6 | Escena de combate | `mapheaderform.cpp` | Fondo del combate |
| H7 | Mostrar nombre | `mapheaderform.cpp` | Cartel al entrar |
| H8 | Permitir correr, bici, Excavar/Cuerda Huida | `mapheaderform.cpp` | Activables en ajustes |
| H9 | Número de planta | `mapheaderform.cpp` | Sufijo del cartel (B1, Azotea) |
| H10 | Atributos personalizados de la cabecera | `src/ui/customattributestable.cpp` | Campos libres en el map.json |

### I. Editor de tilesets y metatiles

| # | Función | Dónde | Qué hace |
|---|---|---|---|
| I1 | Lista de metatiles del par | `src/ui/tileseteditormetatileselector.cpp` | Primario y secundario con divisor (`actionShow_Tileset_Divider`) |
| I2 | Composición con tiles de 8×8 | `src/ui/metatilelayersitem.cpp`, `tileseteditortileselector.cpp` | Cada capa: 4 tiles con volteo y paleta |
| I3 | Tipo de capa | `tileseteditor.cpp` | Normal / Covered / Split |
| I4 | Comportamiento | `tileseteditor.cpp` | `MB_*` de `metatile_behaviors.h` |
| I5 | Tipo de encuentro / terreno | `tileseteditor.cpp` | Solo FRLG |
| I6 | Etiqueta | `tileseteditor.cpp` | `METATILE_*` de `metatile_labels.h`, con copiar |
| I7 | Atributos en bruto y máscaras | `actionShow_Raw_Metatile_Attributes`, ajustes «Attribute masks» | |
| I8 | Importar / exportar imágenes | `actionImport_Primary_Tiles_Image`, `actionExport_*_Tiles_Image`, `actionExport_Metatiles_Image`, `src/ui/metatileimageexporter.cpp`, `actionExport_*_Porytiles_Layer_Images` | Tiles indexados, hoja de metatiles, capas para Porytiles |
| I9 | Importar metatiles de AdvanceMap | `src/core/advancemapparser.cpp` (`.bvd`) | |
| I10 | Cambiar número de metatiles / paletas | `actionChange_Metatiles_Count`, `actionChange_Palettes` | |
| I11 | Sin usar y recuentos | `actionShow_Unused`, `actionShow_UnusedTiles`, `actionShow_Counts` | Usos de metatiles y tiles en todo el proyecto |
| I12 | Cortar, copiar, pegar, intercambiar, deshacer | `actionCut/Copy/Paste`, `actionSwap_Metatiles`, `actionUndo/Redo` | |
| I13 | Rejillas y disposición | `actionLayer_Grid`, `actionMetatile_Grid`, `actionLayer_Arrangement_Horizontal/Vertical` | |
| I14 | Editor de paletas | `src/ui/paletteeditor.cpp`, `palettecolorsearch.cpp`, `colorpicker.cpp` | 24/15 bits, deslizadores, cuentagotas de pantalla, importar JASC/ACT/TLP/APE, colores sin usar, buscar uso |
| I15 | Nuevo tileset | `src/ui/newtilesetdialog.cpp` (Ctrl+Shift+N) | |
| I16 | Render de transparentes / capa sin usar | ajustes «Transparent Pixel Rendering», «Unused Layer Rendering» | |

### J. Mapa de región

| # | Función | Dónde | Qué hace |
|---|---|---|---|
| J1 | Configurar mapas de región | `src/ui/regionmappropertiesdialog.cpp`, `src/core/regionmap.cpp` | Varios por proyecto: alias, formato del tilemap, tamaño, rutas, layout con offsets |
| J2 | Pintar el fondo | `src/ui/regionmappixmapitem.cpp`, `tilemaptileselector.cpp` | Tiles con paleta y volteos; clic derecho toma; limpiar |
| J3 | Layout de secciones | `src/ui/regionmaplayoutpixmapitem.cpp` | Sección por casilla; limpiar, intercambiar, reemplazar, borrar casilla (Supr) |
| J4 | Entradas | `src/ui/regionmapentriespixmapitem.cpp` | Posición y tamaño de cada sección, arrastrables (`region_map_sections.json`) |
| J5 | Mapas de ciudad | `src/ui/citymappixmapitem.cpp` (`action_Import_CityMap_ImageTiles`) | |
| J6 | Redimensionar, deshacer, guardar | `action_RegionMap_Resize` (Ctrl+R), `src/core/regionmapeditcommands.cpp` | |

### K. Deshacer e historial

| # | Función | Dónde | Qué hace |
|---|---|---|---|
| K1 | Deshacer / rehacer | `src/core/editcommands.cpp` (14 `QUndoCommand`: `PaintMetatile`, `PaintBorder`, `ShiftMetatiles`, `ResizeLayout`, `EventMove/Create/Delete/Duplicate`, `ScriptEditLayout`, `MapConnectionMove/ChangeDirection/ChangeMap/Add/Remove`) | Un `QUndoStack` por mapa en un `QUndoGroup` (Ctrl+Z, Ctrl+Y / Ctrl+Shift+Z) |
| K2 | Fusión de trazos | `editcommands.cpp` (`mergeWith` por `ID_*`) | Un trazo de lápiz es una sola entrada |
| K3 | Ventana de historial | `src/mainwindow.cpp` (`QUndoView`, Ctrl+E) | Lista de acciones; saltar a cualquiera |
| K4 | Propiedades sin deshacer | `docsrc/manual/editing-map-events.rst` | Limitación: lo del panel de un evento no se deshace |

### L. Vista

| # | Función | Dónde | Qué hace |
|---|---|---|---|
| L1 | Zoom | `actionZoom_In/Out` (Ctrl++/−, Ctrl+rueda), Ctrl+0 | |
| L2 | Rejilla | `actionShow_Grid` (Ctrl+G), `src/ui/gridsettings.cpp` | Tamaño, desplazamiento, estilo y color |
| L3 | Cursor | `src/ui/cursortilerect.cpp`, `actionCursor_Tile_Outline` (C), `actionBetter_Cursors` | Contorno de lo que se pinta; icono por herramienta |
| L4 | Vista del jugador | `src/ui/movablerect.cpp`, `actionPlayer_View_Rectangle` (V), ajuste «Player View Distance» | Rectángulo de lo que ve el jugador |
| L5 | Barra de estado | `src/mainwindow.cpp` | Casilla, metatile, comportamiento bajo el cursor |
| L6 | Ancho del selector | ajuste «Metatile Selector Width» | |
| L7 | Orden y opacidad de capas | `src/scriptapi/apimap.cpp` (`setMetatileLayerOrder/Opacity`) | |

### M. Importar / exportar

| # | Función | Dónde | Qué hace |
|---|---|---|---|
| M1 | Exportar imagen del mapa | `src/ui/mapimageexporter.cpp` (`paintEvents`, `paintConnections`, `paintGrid`, `paintCollision`, `paintBorder`) | Con eventos por grupo, conexiones por lado, rejilla, colisión, borde |
| M2 | Imagen cosida | `actionExport_Stitched_Map_Image` | Todos los mapas conectados en una imagen |
| M3 | Timelapse | `actionExport_Map_Timelapse_Image`, `ImageExporterMode::Timelapse` | GIF que reproduce el historial de edición |
| M4 | Importar de AdvanceMap | `src/core/advancemapparser.cpp` (`.map`) | |
| M5 | PNG indexado | `src/core/imageexport.cpp` (`exportIndexed4BPPPng`) | |

### N. Scripting y plugins

| # | Función | Dónde | Qué hace |
|---|---|---|---|
| N1 | Editor de scripts propios | `src/ui/customscriptseditor.cpp` | Lista de `.js`, activar, recargar |
| N2 | Callbacks | `src/scriptapi/scripting.cpp` | `onProjectOpened`, `onMapOpened`, `onLayoutOpened`, `onBlockChanged`, `onBorderMetatileChanged`, `onBlockHoverChanged`, `onMapResized`, `onBorderResized`, `onMapShifted`, `onTilesetUpdated`, `onMainTabChanged`, `onMapViewTabChanged`, `onBorderVisibilityToggled` |
| N3 | API del mapa | `src/scriptapi/apimap.cpp` | get/setBlock, metatile, colisión, elevación, rellenos y relleno mágico, shift, dimensiones, borde, `commit` |
| N4 | API de la cabecera | `apimap.cpp` | get/set de cada campo |
| N5 | API de tilesets | `apimap.cpp` | Paletas (y previsualizaciones), atributos, tiles de metatiles, etiquetas |
| N6 | Superposiciones | `src/scriptapi/apioverlay.cpp`, `src/ui/overlay.cpp` | Texto, rectángulos, caminos, imágenes, tiles, metatiles; por capa con escala, giro, posición, recorte, opacidad |
| N7 | Utilidades | `src/scriptapi/apiutility.cpp` | Registrar acciones con atajo, temporizadores, log, diálogos, listas de nombres (mapas, tilesets, canciones, climas…) |

### O. Atributos personalizados

| # | Función | Dónde | Qué hace |
|---|---|---|---|
| O1 | Tabla de atributos | `src/ui/customattributestable.cpp`, `customattributesdialog.cpp`, `customattributesframe.cpp` | Campos libres (nombre, tipo, valor) en eventos y cabecera; van al map.json |

### P. Preferencias y configuración

| # | Función | Dónde | Qué hace |
|---|---|---|---|
| P1 | Preferencias | `src/ui/preferenceeditor.cpp`, `src/config.cpp` | Actualizaciones, último proyecto, vigilar archivos, tema, espacio de color, fuentes, mensajes de estado, aviso al borrar, autocompletado de scripts, modo de selección, comandos de editor de texto |
| P2 | Ajustes del proyecto | `src/ui/projectsettingseditor.cpp` (`porymap.project.cfg`, `porymap.user.cfg`) | Juego base, Poryscript, encuentros sí/no, prefabs, gráficos de colisión, valores por defecto, borde, tilesets por defecto, triple capa, máscaras, iconos, warp behaviors, clones/bases/clima, archivos e identificadores |
| P3 | Editor de atajos | `src/ui/shortcutseditor.cpp`, `shortcut.cpp`, `multikeyedit.cpp` | Hasta 2 por acción, conflictos, restaurar |
| P4 | Buscar actualizaciones | `src/core/network.cpp`, `src/ui/updatepromoter.cpp` | |
| P5 | Manual y «Acerca de» | `actionOpen_Manual`, `src/ui/aboutporymap.cpp` | |

### Q. Validación

| # | Función | Dónde | Qué hace |
|---|---|---|---|
| Q1 | Identificadores | `src/core/validator.cpp` (`IdentifierValidator`, `PrefixValidator`) | Nombres válidos en todos los campos |
| Q2 | Warp fuera de su metatile | `eventframes.cpp` (`WarpFrame`) | Aviso |
| Q3 | Mapas con error | `maplistmodels.cpp`, log | Icono de error; el mapa no se usa en otros sitios |
| Q4 | Límites | ajustes «Maximum Events per Event group», `fieldmap.h` | Eventos, metatiles, tiles |

**Total: 144 funciones** (A 18, B 16, C 5, D 5, E 7, F 21, G 7, H 10, I 16, J 6, K 4, L 7, M 5, N 7,
O 1, P 5, Q 4).

---

## 2. Estado en Nova

### Qué hay hoy

**En la app (`main/Tool/`)** hay tres pestañas que tocan mapas (`main/Tool/Tool.tscn`: «Regions»,
«Layout Map», «Maps»):

- **Layout Map** (`main/Tool/layout/`): un editor de tiles de verdad.
  - `layout_board/layout_board.gd` (`layout_board_control`, 1067 líneas): capas `TileMapLayer`,
    herramientas `BRUSH, ERASER, RECT, FILL, PICKER`, pincel aleatorio, deshacer/rehacer (pila de
    200, un trazo = una entrada), autoguardado, foco en la capa activa, modo **Collision** (capa
    `Permissions` con `res://data/tilesets/permissions.tres`, opacidad).
  - Lee la escena como texto (`layout_scene_reader.gd`) y la guarda reescribiendo solo los bloques
    `TileMapLayer` (`save_current_layout`): los demás nodos quedan intactos.
  - Los TileSet del proyecto se leen a mano (`tile_set_cache.gd`), porque los `res://` del proyecto
    no son los de Nova. Solo texturas y regiones: no lee custom data ni animaciones, y la paleta
    (`tile_palette.gd`) enseña solo la fuente 0.
  - `layout_board_controls.gd`: zoom 0,25–8 con la rueda, pan, ajustar a la vista.
  - `board_overlay.gd`: rejilla, contorno del cursor, vista previa del pincel y del rectángulo.
  - `tileset_importer.gd` (`TilesetImporter.import_atlas`): PNG → `TileSet` `.tres` escrito a
    mano. Nunca sobrescribe. Prueba: `tests/test_tileset_importer.gd`.
  - `btn_create_layout.gd`: crea `data/layouts/<n>.tres` (`layout_entity`: nombre, `size_map`,
    `scene_path`) y una escena `scenes/layouts/<n>/<n>.tscn` con raíz `RpgMap`.
  - Atajos: B pincel, E borrador, R rectángulo, F relleno, I cuentagotas, H rejilla, Ctrl+S,
    Ctrl+Z, Ctrl+Y.
  - Prueba: `tests/test_layout_collision.gd`.
- **Maps** (`main/Tool/map/map_tool.gd`): lista con buscador de `data/maps/*.tres` (`map_entity`:
  nombre, región, layout, grupo, location y una imagen de vista previa elegida a mano), con un
  formulario para crear, borrar y guardar. No toca la escena. Las pestañas internas de
  `MapTool.tscn` («Layout Editor», «Locations / Groups», «Overworlds») no tienen lógica.
- **Regions** (`main/Tool/region/region_tool.gd`): `region_entity` (nombre, nombre visible,
  descripción, listas de `location_entity` y `group_map_entity`).
- Los recursos de datos (`map_entity`, `layout_entity`, `region_entity`, `group_map_entity`,
  `location_entity`) están en `addons/NovaTest/`, que viaja a cada proyecto
  (`scripts/nova_template_source.gd`, `SOURCE_ADDON_DIRS`). Rutas en
  `scripts/nova_project_manager_autoload.gd`: `data/maps`, `data/layouts`, `data/regions`,
  `data/groups`, `data/locations`, `scenes/layouts`, `data/tilesets`, `graphics/tilesets`.

**Lo que no encaja hoy:**
- **Los mapas reales de la plantilla no salen en ninguna de las tres pestañas.** Están en
  `_templates/project_base/scenes/maps/` (`map_test`, `route_1`, `pokecenter`, `emerald_town`,
  `emerald_pokecenter`, `emerald_mart`) y no tienen `layout_entity` ni `map_entity`: la plantilla
  ni siquiera trae `data/layouts` ni `data/maps`.
- **Hay dos verdades sobre el tamaño:** `layout_entity.size_map` y `RpgMap.map_size`.
- **Fallo latente en el guardado de layouts:** `LayoutSceneReader.read_scene` toma todas las
  `TileMapLayer`, sea cual sea su padre, y `save_current_layout` las casa por nombre
  (`existing_layers[block["name"]]`). En una escena convertida de Esmeralda, `Middle` y
  `Border/Middle` se llaman igual y el borde pisaría a la capa del mapa.
- **Los textos de varias líneas no se leen.** El lector va línea a línea; los
  `message = "...\n..."` de `emerald_town.tscn` ocupan varias. Para las capas da igual, pero para
  los eventos no.

**En el motor (`addons/nova_rpg/`):**
- `rpg_map.gd` (`RpgMap`): `map_size`, `layer_priorities` ([3, 2, 1] = BG3, BG2, BG1), capa
  `Permissions` (columna 0/1 = pasable/bloqueado, fila = elevación), capas gráficas = las
  `TileMapLayer` **hijas directas** (`_collect_layers`), eventos buscados en todo el árbol
  (`_collect_objects`).
  - Cabecera: `map_name`, `name_icon`, `show_map_name`, `name_popup_scene`, `music`, `weather`,
    `weather_fade_time`, `environment` (ground/cave/indoor), `b2w2_camera`, `camera_settings`,
    `post_fx`, `post_fx_material`, `party_followers`, `start_menu_items`, `sound_effects`,
    `rng_seed`.
  - Viajes y encuentros: `connections`, `encounter_table`, `wild_encounters`, `warm_distance`.
  - Scripts: `script_file`, `map_scripts_label`.
  - Estaciones: `seasonal`, `season_textures`, `season_encounter_tables`.
- `rpg_map_connection.gd`: `direction` (SOUTH 1, NORTH 2, WEST 3, EAST 4), `map`, `offset`.
- `rpg_warp.gd`: `id`, `kind` (DOOR, ARROW, STEP, NONE), `target_map`, `target_warp`,
  `enter_direction`, `exit_direction`, `door_*`, sonidos, `fade_time`.
- `object_event.gd`: `graphics`, `movement_type`, `range_x/y`, `elevation`, `trainer_type`,
  `trainer_range`, `message`, `local_id`, `script_label`, `event_flag`.
- `rpg_coord_event.gd`: `script_label`, `size` (rectángulo: más que Porymap), `trigger_var`,
  `trigger_value`, `done_flag`.
- `player_avatar.gd`: `map_allows_running`, `map_allows_cycling` (en el nodo `Player` de cada mapa).
- `encounters/encounter_table.gd`: tipos de B2W2 (`grass`, `dark_grass`, `shaking_grass`, `surf`,
  `rippling_surf`, `fishing`, `rippling_fishing`), `rates`; los huecos y sus % son constantes
  (`ODDS_12`, `ODDS_SURF`, `ODDS_FISHING`).
- `season/rpg_season.gd`: estaciones; `tileset_for` / `texture_for` (variantes por nombre).
- `weather/rpg_weather.gd`: `Kind` (CLEAR … SUNNY).
- `addons/nova_script`: `PksProgram.from_source` compila un `.pks` y da sus `labels`; `setrespawn`
  (`runtime/pks_commands.gd`) y `setweather` / `doweather` / `resetweather`.
- Tilesets convertidos de Esmeralda (`tools/emerald/convert_emerald_tileset.py`): metatile `N` en
  la columna `N % 8`, fila `N / 8`, en 4 fuentes (`bottom`, `top`, `anim_bottom`, `anim_top`), con
  custom data `behavior`, `metatile`, `layer_type`, `collision` y `elevation` (las dos últimas,
  sugeridas). Más un `tileset.json` con todo. La escena lleva `Bottom/Middle/Top`, `Permissions`,
  un nodo `Border` con sus propias capas (fuera de las del mapa), `Objects/Player` y `Warps`.

### Tabla funcionalidad → estado

✅ existe · 🟡 parcial · ❌ falta · — no aplica a Nova (con el motivo)

| # | Estado | Dónde / notas |
|---|---|---|
| A1 abrir proyecto | ✅ | `scripts/nova_project_manager.gd` (`open_project`), `NovaProject.path_project` |
| A2 último proyecto | 🟡 | Recientes en `user://projects.sav` (`nova_project_manager_autoload.gd`); no se reabre solo |
| A3 grupos | 🟡 | `group_map_entity` y `map_entity.group` (`map_tool.gd`); lista plana, sin orden ni números |
| A4 secciones | 🟡 | `location_entity` y su lista en `region_tool.gd`; `RpgMap.map_name` es un texto suelto |
| A5 layouts | 🟡 | `layout_entity` + pestaña Layout Map; no ve las escenas de la plantilla |
| A6 filtro | ✅ | `map_tool.gd` (`SearchMaps`) |
| A7 barra de la lista | ❌ | |
| A8 menú contextual | ❌ | |
| A9 iconos de estado | 🟡 | Solo «Save *» en el editor de layouts |
| A10 atrás/adelante | ❌ | |
| A11 nuevo mapa | 🟡 | `map_tool.gd` (solo el `.tres`), `btn_create_layout.gd` (escena `RpgMap` con nombre y tamaño) |
| A12 nuevo layout | ✅ | `btn_create_layout.gd` |
| A13 duplicar | ❌ | |
| A14 grupo / sección nuevos | 🟡 | `region_tool.gd` (`_add_location`, `_add_group`), `btn_create_location.gd` |
| A15 constantes | — | Flags y vars de los `.pks` son nombres, no `#define` |
| A16 guardar | 🟡 | Guardar y autoguardado del layout; «Save map» del `.tres`. Sin «guardar todo» |
| A17 vigilar archivos | 🟡 | `TileSetCache` recarga si cambia la fecha del archivo; nada más |
| A18 abrir fuera | 🟡 | Escenas > «Editar la plantilla en Godot» (`docs/SANDBOX.md`) |
| B1 paleta | 🟡 | `tile_palette.gd`: solo la fuente 0 del TileSet |
| B2 selección múltiple | ✅ | `tile_palette.gd` (arrastrar) y vista previa en `board_overlay.gd` |
| B3 seleccionar del mapa | ❌ | El cuentagotas toma un solo tile de una capa (`_pick_tile`) |
| B4 lápiz | 🟡 | `_apply_at` sella la selección entera en cada casilla; no encaja en la rejilla del patrón |
| B5 puntero | ❌ | |
| B6 cubo | ✅ | `_flood_fill` con patrón (`pattern_coords`) |
| B7 relleno mágico | ❌ | |
| B8 cuentagotas | ✅ | `Tool.PICKER` |
| B9 pan / zoom | ✅ | `layout_board_controls.gd` |
| B10 desplazar mapa | ❌ | |
| B11 smart paths | ❌ | |
| B12 líneas rectas | ❌ | Hay interpolación de trazo (`_line_cells`), sin bloqueo de eje |
| B13 prefabs | ❌ | |
| B14 cambiar layout | 🟡 | Desplegable de `map_entity.layout`; no cambia la escena |
| B15 cambiar tileset | 🟡 | Por capa (`apply_tile_set_to_selected`) |
| B16 triple capa | 🟡 | El motor tiene siempre 3 capas (+ las que se quieran); el editor no entiende «metatile» (no pinta Bottom/Middle/Top de una vez según `layer_type`) |
| C1 selector de colisión | ✅ | Modo Collision con la paleta de `permissions.tres` |
| C2 opacidad | ✅ | Deslizador |
| C3 pintar colisión | ✅ | Mismas herramientas, deshacer, guardar (`test_layout_collision.gd`) |
| C4 valores arbitrarios | 🟡 | Solo pasable/bloqueado (Esmeralda tiene colisión 0..3; Nova usa 0/1, `get_collision_at`) |
| C5 tomar del mapa | ❌ | |
| D1 borde | ❌ | El convertidor hornea `Border` (`border_cells`); nadie lo edita |
| D2 tamaño de borde | ❌ | |
| D3 ver borde | ❌ | |
| D4 redimensionar | ❌ | `size_map` solo al crear |
| D5 valores por defecto | ❌ | |
| E1 lista de conexiones | 🟡 | `RpgMapConnection` se edita en el inspector de Godot |
| E2–E5 arrastrar, cambiar, abrir, espejo | ❌ | |
| E6 buceo | — | Nova no tiene Buceo (`docs/RPG_BASE.md`, «Lo que no está portado») |
| E7 vecinos | 🟡 | El motor los monta (`docs/MAPS_TRAVEL.md`); el editor no los dibuja |
| F1 objeto | 🟡 | Motor ✅ (`ObjectEvent`); editor ❌ (inspector de Godot) |
| F2 clon | — | Nova precarga el mapa vecino con sus NPC (`RpgMapTravel.warm`) |
| F3 warp | 🟡 | Motor ✅ (`RpgWarp`, con tipo y puerta animada); editor ❌ |
| F4 disparador | 🟡 | Motor ✅ (`RpgCoordEvent`, con rectángulo y `done_flag`); editor ❌ |
| F5 disparador de clima | ❌ | Solo por script (`setweather` + `doweather`) |
| F6 cartel | 🟡 | `ObjectEvent` invisible (`movement_type` 76) con `message` o `script_label`; sin dirección del jugador |
| F7 objeto oculto | 🟡 | `ObjectEvent` invisible con script y `event_flag`; como objeto activo ocupa su casilla (`RpgMap.get_object_at` no mira si es invisible) |
| F8 base secreta | — | No portado (`docs/RPG_BASE.md`) |
| F9 punto de curación | 🟡 | Solo `setrespawn(MAPA, X, Y)` en scripts |
| F10–F21 selección, arrastre, crear, duplicar, navegar, scripts, regla, copiar | ❌ | Hoy, en el editor de Godot |
| F18 sprites | 🟡 | `RpgObjectGraphics` (`rpg_object_graphics.gd`) tiene la hoja y el tamaño de fotograma |
| G1 tabla | 🟡 | Motor ✅ (`EncounterTable`, `data/encounters/*.tres`); editor ❌ |
| G2 campos | ❌ | |
| G3 grupos de encuentros | 🟡 | `season_encounter_tables` (una tabla por estación) |
| G4 configurar campos | — | Huecos y % fijos de B2W2 (`ODDS_*` en `encounter_table.gd`) |
| G5 gráficas | ❌ | |
| G6 buscar especie | ❌ | |
| G7 iconos | ❌ | |
| H1 música | 🟡 | Motor ✅ (`music`); editor ❌ |
| H2 sección y nombre | 🟡 | `map_name` + `name_icon` (motor), `location_entity` (app), sin unir |
| H3 Destello | ❌ | |
| H4 clima | 🟡 | Motor ✅ (`weather`) |
| H5 tipo de mapa | 🟡 | `environment` (ground/cave/indoor) |
| H6 escena de combate | 🟡 | `environment` → `EncounterEffects.zone_for`; `GameState.battle_stage_id` |
| H7 mostrar nombre | 🟡 | Motor ✅ (`show_map_name`) |
| H8 correr / bici / huir | 🟡 | `PlayerAvatar.map_allows_running` y `map_allows_cycling` (en el `Player`); huir ❌ |
| H9 planta | ❌ | |
| H10 atributos de cabecera | 🟡 | `metadata/*` de Godot (la plantilla ya usa `metadata/overworld_species`) |
| I1 lista de metatiles | 🟡 | `tile_palette.gd` (una fuente) |
| I2 tiles 8×8 | — | Los metatiles de Nova son imágenes RGBA de 16×16 ya compuestas (`bottom.png`/`top.png`) |
| I3 tipo de capa | 🟡 | Custom data `layer_type` en los convertidos; sin editor |
| I4 comportamiento | 🟡 | Custom data `behavior`; hoy se pinta en el editor de TileSet de Godot (`docs/RPG_BASE.md`) |
| I5 encuentro / terreno | — | FRLG |
| I6 etiqueta | 🟡 | Custom data `metatile` (id); el convertidor lee `metatile_labels.h` pero no guarda el nombre |
| I7 atributos en bruto | 🟡 | Custom data |
| I8 importar / exportar | 🟡 | Importar atlas PNG (`TilesetImporter`) |
| I9 AdvanceMap | ❌ | |
| I10 número de metatiles / paletas | — | Sin límites de VRAM ni paletas |
| I11 sin usar / recuentos | ❌ | El convertidor cuenta colisiones (`usage_stats`), no usos |
| I12 cortar/copiar/pegar | ❌ | |
| I13 rejillas | ❌ | |
| I14 paletas | — | PNG en color, sin `.pal` (`docs/CONVERTIR_EMERALD.md`) |
| I15 nuevo tileset | 🟡 | «Import atlas (PNG)…» |
| I16 render de transparentes | — | |
| J1–J6 mapa de región | ❌ | Ni motor ni editor (`docs/MVP.md`, punto 19: «Mapa de la región / Vuelo ❌»). Solo los datos de `region_entity` |
| K1 deshacer | 🟡 | Solo tiles (`_undo_stack`, `MAX_HISTORY` 200) |
| K2 fusión de trazos | ✅ | `_stroke` → una entrada |
| K3 ventana de historial | ❌ | |
| L1 zoom | ✅ | Más «Fit» y «100%» |
| L2 rejilla | 🟡 | Activar/desactivar (H); sin ajustes |
| L3 cursor | 🟡 | Contorno y vista previa (`board_overlay.gd`); sin iconos |
| L4 vista del jugador | ❌ | (En Nova es la cámara de B2W2: `camera_settings`) |
| L5 barra de estado | 🟡 | «Cell: x, y»; sin metatile ni comportamiento |
| L6 ancho del selector | 🟡 | Zoom de la paleta |
| L7 opacidad de capas | 🟡 | «Focus active layer» (atenúa las demás) |
| M1–M5 exportar / importar | ❌ | Solo la vista previa elegida a mano de `map_entity` |
| — importar de Esmeralda | 🟡 | `convert_emerald_tileset.py` (línea de comandos): tilesets, layouts, mapas con warps, carteles y conexiones; sin objetos, coord_events, cabecera ni encuentros |
| N1–N7 scripting | ❌ | |
| O1 atributos | 🟡 | `metadata/*` en el inspector de Godot |
| P1 preferencias | 🟡 | `user://settings.cfg` (ruta de Godot, `project_runner.gd`) |
| P2 ajustes del proyecto | 🟡 | Project Settings `nova_rpg/season/*` |
| P3 atajos | ❌ | |
| P4 actualizaciones | — | |
| P5 manual | ❌ | Los `docs/` del repo |
| Q1 identificadores | 🟡 | Caracteres prohibidos en `map_tool.gd` y `btn_create_layout.gd` |
| Q2–Q4 avisos | ❌ | |

**Lo que Nova tiene y Porymap no:** rectángulo, borrador, pincel aleatorio, foco en la capa
activa, autoguardado, capas libres con tiles de 8 px, disparadores de varias casillas, `done_flag`,
warps con tipo y puerta animada, estaciones (texturas y encuentros), cámara y acabado por mapa,
probar el juego dentro de la app (pestaña Jugar).

**Resumen:** de las 144 funciones, Nova tiene ~14 enteras, ~50 a medias (casi siempre: el motor ya
lo soporta y falta la interfaz) y ~65 sin hacer; ~15 no aplican.

---

## 3. Arquitectura propuesta

### 3.1 Principios

1. **La escena es la verdad.** Todo lo que lee el juego sigue en el `.tscn` del mapa, con las
   mismas propiedades de hoy. El editor no inventa un formato nuevo: un mapa editado en Nova se
   abre igual en el editor de Godot, y uno tocado en Godot se abre igual en Nova.
2. **Escritura quirúrgica.** El editor solo reescribe lo que cambió. Lo que no entiende (nodos
   instanciados, scripts propios, conexiones de señales, `unique_id`, `uid`, comentarios) queda
   byte a byte igual. Es lo que ya hace `save_current_layout`, pero a nivel de toda la escena.
3. **Núcleo sin interfaz.** El modelo, los comandos y las herramientas no dependen de ningún
   `Control`. Se prueban en `--headless` sin abrir la pestaña.
4. **Dos formas de pintar.** Con un tileset de metatiles (los convertidos de Esmeralda, que tienen
   custom data `layer_type`), un clic pinta el **bloque** entero, como Porymap: la capa de abajo y
   la de arriba en `Bottom`/`Middle`/`Top` según el tipo de capa (`cells_for_blocks` del
   convertidor), y opcionalmente la colisión y elevación sugeridas en `Permissions`. Con un atlas
   normal (los de B2W2/PokeDestiny, también de 8 px) se pinta **por capa**, como hoy.

### 3.2 Modelo de datos: qué se guarda dónde

| Dato | Dónde | Formato |
|---|---|---|
| Tiles, colisión, elevación | escena: `TileMapLayer` hijas de la raíz + `Permissions` | `tile_map_data` (igual que hoy) |
| Tamaño | `RpgMap.map_size` | `Vector2i` (pasa a ser la única verdad; `layout_entity.size_map` queda como dato antiguo) |
| Borde | escena: nodo `Border` (lo que se ve) + `metadata/nova_borde` en la raíz (lo que se edita) | `{"tam": Vector2i(2, 2), "bloques": [...]}`; el editor regenera `Border` al guardar, sin dibujar en los lados con conexión, como `border_cells` |
| Cabecera | propiedades de la raíz `RpgMap` (y `map_allows_running/cycling` del `Player`) | las que existen |
| Conexiones | `RpgMap.connections` (`sub_resource` `RpgMapConnection`) | las que existen |
| Eventos | nodos `ObjectEvent`, `RpgWarp`, `RpgCoordEvent` (en `Objects`, `Warps`, `Eventos`; se leen en cualquier sitio, como `_collect_objects`) | nodos con su `position` = casilla × 16 |
| Encuentros | `RpgMap.encounter_table` y `season_encounter_tables` → `data/encounters/*.tres` | `EncounterTable` |
| Scripts | `RpgMap.script_file` → `scripts/maps/<mapa>.pks` | Poryscript |
| Grupo, sección, orden en la lista, nombre interno | `data/mapas/indice.json` del proyecto | ver abajo |
| Atributos personalizados | `metadata/<clave>` del nodo | Godot los conserva al editar en su editor |
| Prefabs | `data/mapas/prefabs.json` | por tileset |
| Etiquetas de metatiles | custom data nueva `label` (String) en el TileSet, o `tileset.json` | ver fase 6 |
| Preferencias del usuario | `user://settings.cfg`, sección `editor_mapas` | rejilla, zoom, atajos, último mapa |

**Índice del proyecto (`data/mapas/indice.json`):** lo que Porymap tiene en `map_groups.json` y
en las secciones. JSON (y no `.tres`) para que Nova lo escriba sin los problemas de rutas `res://`
que obligan a escribir los TileSet a mano (`tileset_importer.gd`), y para que se mezcle bien en git.

```json
{
  "version": 1,
  "grupos": [
    {"nombre": "Pueblos", "mapas": ["res://scenes/maps/map_test.tscn", "res://scenes/maps/emerald_town.tscn"]},
    {"nombre": "Interiores", "mapas": ["res://scenes/maps/pokecenter.tscn"]}
  ],
  "secciones": {"res://scenes/maps/map_test.tscn": "PUEBLO_PRUEBA"},
  "generados": {"res://scenes/maps/emerald_town.tscn": "tools/emerald/build_emerald_town.py"}
}
```

Una sección (`location`) es una `location_entity` de `data/locations/` (la de la pestaña
Regions). Al elegirla en la cabecera se propone su nombre como `map_name`.

**Equivalencias con Porymap:**

| Porymap | Nova |
|---|---|
| Mapa (`map.json`) | Escena `.tscn` con raíz `RpgMap` (o un script que la extiende, como `map_test.gd`) |
| Layout (tamaño, tilesets, `map.bin`, `border.bin`) | La parte de tiles de esa escena. Un layout compartido se resuelve **duplicando**: ver decisión 2 |
| Grupo | `indice.json` → `grupos` |
| Sección (`MAPSEC_*`) | `location_entity` + `indice.json` → `secciones` |
| Bloque (metatile + colisión + elevación) | Celdas de `Bottom/Middle/Top` + celda de `Permissions` |
| Par primario + secundario | Un TileSet por par (`pokeemerald_<primario>_<secundario>.tres`) |
| `object_events` / `warp_events` / `coord_events` / `bg_events` | `ObjectEvent` / `RpgWarp` / `RpgCoordEvent` / `RpgBgEvent` (nuevo, fase 5) |
| `heal_locations.json` | `RpgHealLocation` (nodo nuevo, fase 5) |
| `wild_encounters.json` | `EncounterTable` |
| `region_map_sections.json`, `region_map_layout.h` | `RpgRegionMap` (recurso nuevo, fase 7) |

**Descubrir los mapas:** se recorre el proyecto (sin `.godot/`, `addons/` ni `.sandbox/`) y se
toma cada `.tscn` cuya raíz tenga un script que sea `RpgMap` o que lo extienda. Para eso se lee la
línea `extends` del `.gd` y se sigue la cadena (por ruta o por `class_name`), con caché por fecha
de archivo. Lo mismo sirve para saber si un nodo es un `ObjectEvent`, aunque su script sea propio.
Los mapas que no están en `indice.json` salen en un grupo «Sin grupo». Los `layout_entity` y
`map_entity` antiguos se leen para proponer grupo y sección la primera vez (migración). No se
borran.

**Compatibilidad con los mapas de la plantilla:**
- `emerald_*`: tienen `Border` sin `metadata/nova_borde`. El editor deduce el 2×2 de las celdas
  del borde (patrón `(x & 1) + 2 * (y & 1)`) y, si no cuadra, lo enseña como «borde sin patrón»
  (se puede repintar).
- `map_test`: capa extra `Buildings` de 8 px, `unique_id` en los nodos, un script propio en la
  raíz. Se pinta por capa; los `unique_id` se conservan.
- Escenas generadas por `tools/` (`emerald_town` por `build_emerald_town.py`; las `route_1` y
  `pokecenter` por `tools/rpg/build_town_maps.gd`): por la regla del repo se cambian en su script,
  no a mano. El índice las marca en `generados` y el editor las abre **en solo lectura**, con
  «Editar igualmente» (decisión 6).

### 3.3 Leer y escribir escenas sin romperlas

Godot no puede cargar las escenas del proyecto desde Nova: sus `res://` son los del proyecto, no
los de Nova. Por eso el editor de layouts ya lee y escribe texto. Se generaliza en
`TscnDocumento`:

```gdscript
class_name TscnDocumento extends RefCounted
## Una escena .tscn como lista de secciones ([gd_scene], [ext_resource], [sub_resource], [node],
## [connection], [editable]). Cada sección guarda su texto original; solo las tocadas se reescriben.
static func leer(ruta_abs: String) -> TscnDocumento
func texto() -> String                       # sin cambios = byte a byte el original
func guardar(ruta_abs: String) -> Error      # escribe a .tmp y renombra (no deja medio archivo)
func ext_por_ruta(ruta_res: String) -> String           # id o ""
func anadir_ext(tipo: String, ruta_res: String) -> String  # id nuevo («N_nova»), sin uid
func sub(id: String) -> TscnSeccion
func anadir_sub(tipo: String, props: Array) -> String
func nodos() -> Array[TscnSeccion]
func nodo(ruta: String) -> TscnSeccion       # «.», «Objects/Vecina», «Border/Middle»
func anadir_nodo(nombre: String, tipo: String, padre: String, props: Array, antes_de := "") -> TscnSeccion
func quitar_nodo(ruta: String) -> void       # con sus hijos y sus [connection]
func renombrar_nodo(ruta: String, nombre: String) -> void   # actualiza padres de los hijos

class_name TscnSeccion extends RefCounted
var cabecera: String                 # «node», «ext_resource»…
var atributos: Dictionary            # name, type, parent, instance, unique_id… (orden conservado)
var propiedades: Array               # [[clave, texto_crudo], ...] en su orden
var original: String                 # texto tal cual
var modificada := false
func valor(clave: String) -> Variant           # TscnValor.leer
func poner(clave: String, valor: Variant) -> void
func crudo(clave: String) -> String
func poner_crudo(clave: String, texto: String) -> void
func quitar(clave: String) -> void
func ruta() -> String
```

`TscnValor` traduce valores:
- Los básicos (`int`, `float`, `bool`, `String` con saltos de línea y comillas escapadas,
  `Vector2/2i`, `Rect2`, `Color`, `StringName`, `PackedInt32Array`, `PackedStringArray`,
  `Dictionary` y `Array` simples) con `str_to_var` / `var_to_str`, comprobado en la prueba de ida
  y vuelta.
- Los que son del archivo, con un analizador propio: `ExtResource("id")`, `SubResource("id")`,
  `Array[ExtResource("x")]([SubResource("a"), ...])` (las `connections`) y
  `PackedByteArray("base64")` (`tile_map_data`, como hoy `_packed_byte_array_to_text`).
- El analizador entiende cadenas de **varias líneas**: una propiedad sigue hasta cerrar sus
  comillas, corchetes y llaves.

Sobre `TscnDocumento`, `MapaDoc` da la vista de mapa:

```gdscript
class_name MapaDoc extends RefCounted
signal celdas_cambiadas(capa: StringName, rect: Rect2i)
signal eventos_cambiados                       # alta, baja, orden
signal evento_cambiado(evento: EventoDoc, propiedad: StringName)
signal cabecera_cambiada(propiedad: StringName)
signal conexiones_cambiadas
signal borde_cambiado
signal tamano_cambiado(tamano: Vector2i)
signal sucio_cambiado(sucio: bool)

var ruta_res: String
var doc: TscnDocumento
var tamano: Vector2i
var capas: Array[CapaDoc]          # gráficas, en orden (hijas directas, como _collect_layers)
var permisos: CapaDoc              # o null
var borde: BordeDoc
var eventos: Array[EventoDoc]      # ObjetoDoc, WarpDoc, DisparadorDoc, CartelDoc…
var conexiones: Array[ConexionDoc]
var cabecera: CabeceraDoc          # lee y escribe propiedades de la raíz y del Player

static func abrir(ruta_res: String, proyecto: ProyectoMapas) -> MapaDoc
func guardar() -> Error            # vuelca CapaDoc → tile_map_data, eventos → nodos, Border
func bloque(c: Vector2i) -> Bloque # {metatile, colision, elevacion} si el tileset es de metatiles
func poner_bloque(c: Vector2i, b: Bloque) -> void   # sin historial: lo llaman los comandos
func casilla_libre(c: Vector2i) -> bool
```

- `CapaDoc` tiene la `TileMapLayer` viva que pinta el lienzo (la de verdad, rápida) y su sección.
  Al guardar se escribe `tile_map_data` desde la capa, como hoy `_build_layer_block`. Las capas se
  identifican por **ruta**, no por nombre (arregla lo de `Border/Middle`).
- `EventoDoc` (base) sabe su sección, su tipo, su casilla, y leer y escribir sus propiedades.
  Cada subclase lista sus campos con tipo y ayuda (para el inspector).

Los TileSet se leen con un `LectorTileset` (sucesor de `TileSetCache`) que entiende todas las
fuentes, las animaciones (`animation_columns`, `animation_frame_*`) y las capas de custom data
(`N:M/0/custom_data_K = valor`). Construye un `TileSet` vivo para el lienzo y un
`CatalogoMetatiles`: id de metatile → celdas de abajo y arriba, `layer_type`, `behavior`,
colisión y elevación sugeridas y etiqueta. Así se pasa de «celdas de tres capas» a «metatile N» (el
cuentagotas, el relleno mágico y la barra de estado lo necesitan). Si existe el `tileset.json` del
convertidor, se usa también.

**Guardado seguro:** antes de escribir se valida que el documento se vuelve a leer igual. Se
escribe a `.tmp` y se renombra. En las pruebas, además, se abre la escena con Godot en un proyecto
real (`ResourceLoader.load` dentro del proyecto temporal) y se comprueba que `RpgMap` lee lo
mismo. Si el archivo cambió en disco desde que se abrió (fecha distinta), se pregunta: recargar o
sobrescribir.

### 3.4 Núcleo de edición

```
SesionEditor  (estado de la pestaña, sin Control)
├─ proyecto: ProyectoMapas      descubrir mapas, índice, grupos, secciones, tilesets, scripts
├─ abiertos: {ruta: MapaDoc}    varios mapas cargados (el vecino de una conexión se edita igual)
├─ historiales: {ruta: Historial}
├─ mapa: MapaDoc                el activo
├─ modo: MAPA | COLISION | EVENTOS | CABECERA | CONEXIONES | ENCUENTROS
├─ herramienta: Herramienta     estrategia activa
├─ seleccion: SeleccionMetatiles  rectángulo de bloques (metatile + colisión + elevación) o de tiles de una capa
├─ eventos_elegidos: Array[EventoDoc]
├─ navegacion: Navegacion       atrás / adelante (A10)
└─ opciones: rejilla, borde, smart paths, eventos en la vista, cursor, vista del jugador…
signals: mapa_abierto(ruta), mapa_cerrado(ruta), modo_cambiado, herramienta_cambiada,
         seleccion_cambiada, eventos_elegidos_cambiados, cursor_movido(casilla, valido),
         estado(texto, tipo)
```

**Comandos con deshacer** (equivalen a los 14 `QUndoCommand` de `editcommands.cpp`):

```gdscript
class_name Comando extends RefCounted
var id := 0                 # para fusionar (como los ID_* de Porymap)
func hacer(mapa: MapaDoc) -> void
func deshacer(mapa: MapaDoc) -> void
func nombre() -> String     # «Pintar 12 casillas», para la ventana de historial
func fusionar(otro: Comando) -> bool

class_name Historial extends RefCounted
signal cambiado
func ejecutar(c: Comando) -> void      # hace y apila (o fusiona con el último)
func deshacer() -> void ; func rehacer() -> void
func puede_deshacer() -> bool ; func puede_rehacer() -> bool
func marcar_guardado() -> void ; func sucio() -> bool
func entradas() -> PackedStringArray ; func ir_a(indice: int) -> void   # ventana de historial (K3)
```

| Comando | Guarda |
|---|---|
| `CmdPintar` | por capa, `{casilla: [antes, después]}` (también `Permissions`); un trazo = un comando |
| `CmdRedimensionar` | `map_size`, origen y los `tile_map_data` de antes y de después (mapas pequeños: barato) |
| `CmdDesplazar` | delta (se deshace con el delta contrario) |
| `CmdBorde` | bloques de antes y de después |
| `CmdEventoCrear` / `Borrar` / `Duplicar` / `Pegar` | texto de las secciones del nodo (y su posición en el archivo) |
| `CmdEventoMover` | eventos y delta (se fusionan mientras se arrastra) |
| `CmdPropiedad` | objetivo (evento, cabecera o conexión), clave, antes y después. **Todo** lo del inspector se deshace (Porymap no: K4) |
| `CmdConexion*` | añadir, quitar, mover, cambiar dirección o mapa; con espejo, el comando lleva también el cambio del otro mapa (dos historiales: se apila en los dos) |
| `CmdGrupo` | varios comandos como uno (relleno con colisión, crear mapa con su `.pks`…) |

**Herramientas como estrategias:** cada una recibe la casilla y los modificadores, y produce
comandos y una vista previa. No sabe nada de la interfaz.

```gdscript
class_name Herramienta extends RefCounted
var sesion: SesionEditor
func pulsar(c: Vector2i, boton: int, mods: int) -> void
func arrastrar(c: Vector2i, mods: int) -> void
func soltar(c: Vector2i, mods: int) -> void
func cancelar() -> void
func vista_previa() -> Array      # [{casilla, metatile|celda, color}] para la superposición
func cursor() -> int              # forma del cursor (L3)
```

`HerrLapiz` (encaja el patrón en su rejilla como Porymap, B4; con Shift o casilla, smart paths,
B11; con Ctrl, línea recta, B12), `HerrCubo` (B6; con Ctrl, relleno mágico, B7), `HerrRectangulo`
(de Nova), `HerrBorrador` (de Nova), `HerrCuentagotas` (B8; con arrastre, selección del mapa con
colisión, B3), `HerrPuntero` (B5; en eventos: elegir y arrastrar, F10–F11; clic derecho, regla,
F20), `HerrMover` (B9), `HerrDesplazar` (B10 y F14), `HerrEventoLapiz` (F13). El clic derecho
con lápiz o cubo hace de cuentagotas, como en Porymap.

### 3.5 Lienzo y rendimiento

- Las capas se dibujan con `TileMapLayer` reales (Godot ya las agrupa en cuadrantes) bajo un
  `Node2D` dentro del propio lienzo, un **`Control` con `clip_contents`** y filtro *nearest*
  (`LienzoMapa`, `ui/lienzo/lienzo_mapa.gd`). El zoom es la escala del `Node2D` y el pan su
  posición: no se reconstruye nada al hacer zoom. Se reutiliza la lógica de
  `layout_board_controls.gd`. *Corregido en la fase 1:* no es un `SubViewportContainer` (como
  decía este diseño) porque Nova usa el stretch `canvas_items` (base 1920×1080 escalada a la
  ventana): un `SubViewport` se dibuja a tamaño lógico y luego se reduce, con lo que las líneas de
  1 px de la rejilla desaparecen y los tiles pierden píxeles. Dibujando en el canvas de la ventana
  con `clip_contents`, todo sale a la resolución real y sin textura intermedia.
- La colisión, como hoy: una `TileMapLayer` con el TileSet de permisos y su opacidad.
- Rejilla, cursor, vista previa, selección, regla, vista del jugador y eventos elegidos: **una**
  superposición que dibuja solo el rectángulo visible. Hoy `board_overlay.gd` dibuja todas las
  líneas de la rejilla en cada redibujado; en un mapa de 200×200 con zoom bajo pasa a ser una línea
  cada N casillas, o ninguna.
- Eventos: un `Sprite2D` por evento con el primer fotograma de su `RpgObjectGraphics` (o un icono
  por tipo), con caché de texturas por ruta.
- Vecinos (E7): sus capas montadas alrededor, atenuadas, como hace `RpgMap` al jugar.
- Pintar no toca el texto: `set_cell` en la capa viva y el comando guarda el diff. El texto solo se
  genera al guardar.
- Medidas de aceptación: abrir el mapa más grande de Esmeralda (convertido) en menos de 1 s; un
  trazo de lápiz a 60 fps con zoom 400 %; guardar en menos de 200 ms.

### 3.6 Integraciones

**Pestaña Jugar («probar desde aquí», Ctrl+F5):** guarda lo pendiente y lanza el mapa abierto con
el jugador en la casilla del cursor (o en la del último clic), mirando al sur.
- Nova: `PlayTool.jugar_mapa(ruta_res, casilla, direccion)` (nuevo, en `main/Tool/play/play_tool.gd`).
  Elige la escena (`select_scene`), añade `--nova-inicio=<ruta>@x,y,dir` a las opciones del juego y
  llama a `run()`. Cambia a la pestaña Jugar.
- Motor: `addons/nova_rpg/rpg_inicio_depuracion.gd` (clase `RpgInicioDepuracion`, nuevo) lee
  `OS.get_cmdline_user_args()` una vez. En `RpgMap._finish_setup`, si la escena coincide, mueve
  al jugador (`move_to_map_coords` + `object_event_turn`) antes de `_on_map_ready`. No necesita
  `GameState` (que solo existe en la plantilla) y vale para cualquier mapa, también los que no
  llaman a `GameState.restore_player`.
- Si el juego ya está abierto con ese mapa: «Recargar escena» del protocolo (`docs/JUGAR_EN_NOVA.md`).
- Con el sandbox activado, el runner ya sincroniza antes de lanzar (`project_runner.gd`).

**Sandbox:** el editor trabaja sobre el proyecto abierto (`NovaProject.path_project`). Para editar
los mapas de la **plantilla** hay un selector «Proyecto / Plantilla (sandbox)». En modo plantilla:
- antes de abrir, `NovaSandbox.sync()` pone el sandbox al día;
- se edita `.sandbox/`;
- al guardar se vuelve a sincronizar y lo cambiado vuelve a `_templates/project_base` (`docs/SANDBOX.md`).
Recordatorio en la barra: hay que regenerar el `.novatpl`.

**Convertidor de pokeemerald (importar mapas de Esmeralda):** un asistente «Importar de Esmeralda»:
- lee la carpeta (por defecto `../pokeemerald`), lista grupos y mapas de
  `data/maps/map_groups.json` y elige uno, varios o un grupo;
- lanza `python3 tools/emerald/convert_emerald_tileset.py mapa <pe> <Mapa> --proyecto <proyecto>`
  con `OS.execute` en un hilo (como la importación de `project_runner.gd`), con la salida en un
  registro;
- refresca la lista y mete los mapas en su grupo de Esmeralda del índice.

Lo que falta en el convertidor (paquete propio, fase 5):
- `object_events` → `ObjectEvent` (con una tabla `OBJ_EVENT_GFX_*` → `data/characters/*.tres` y
  sustituto si falta) y `local_id`;
- `coord_events` → `RpgCoordEvent`;
- `bg_events` de tipo `hidden_item` → objetos ocultos;
- cabecera: `music` por tabla de `MUS_*`, `weather`, `map_type` → `environment`, `show_map_name`,
  `allow_*`;
- `wild_encounters.json` → `EncounterTable` (`land` → `grass`, `water` → `surf`,
  `fishing` → `fishing`; las de B2W2 que no existen, vacías);
- `heal_locations.json`;
- un fragmento para el índice (grupo y sección).
Los scripts se dejan como etiquetas: no se traducen los `.inc` a `.pks`.

**Scripts `.pks`:**
- Desplegable «Script» de cada evento: las etiquetas de `script_file` del mapa
  (`PksProgram.from_source(texto).labels`), más las ya usadas por los eventos, más texto libre
  (`res://otro.pks:Etiqueta` también vale, como en `ObjectEvent.script_label`). Si la etiqueta no
  existe, aviso.
- Botón «Abrir»: abre el `.pks` en la etiqueta. Por defecto en un panel interno (`CodeEdit` con
  resaltado por `CodeHighlighter`, guardar y compilar al vuelo con los errores del compilador);
  opcional, un comando externo de preferencias (`code --goto %F:%L`, como el «Goto Line Command»
  de Porymap).
- Botón «Nuevo script»: añade al `.pks` (lo crea y pone `script_file` si el mapa no tiene) un
  esqueleto con el estilo de `scripts/maps/emerald_town.pks`
  (`script <Mapa>_EventScript_<Nodo> { lock faceplayer msgbox("...") release end }`) y lo enlaza.
- Al renombrar un nodo con `local_id` 0, se avisa si algún script lo nombra.

### 3.7 Carpetas y clases

Nueva herramienta en `main/Tool/editor_mapas/` (`snake_case` para los archivos y `class_name` en
español con prefijo, como `NovaEstilo` o `NovaBarraHerramientas`):

```
main/Tool/editor_mapas/
├─ editor_mapas.tscn / editor_mapas.gd   EditorMapas: la pestaña; arma la UI y la conecta a SesionEditor
├─ nucleo/                               sin Control (se prueba en --headless)
│  ├─ tscn/        tscn_documento.gd (TscnDocumento, TscnSeccion), tscn_valor.gd (TscnValor)
│  ├─ mapa/        mapa_doc.gd, capa_doc.gd, borde_doc.gd, cabecera_doc.gd, conexion_doc.gd, bloque.gd
│  ├─ eventos/     evento_doc.gd + objeto_doc.gd, warp_doc.gd, disparador_doc.gd, cartel_doc.gd,
│  │               oculto_doc.gd, curacion_doc.gd (los campos de cada tipo, para el inspector)
│  ├─ tileset/     lector_tileset.gd (LectorTileset), catalogo_metatiles.gd, escritor_tileset.gd (fase 6)
│  ├─ proyecto/    proyecto_mapas.gd (ProyectoMapas: descubrir, índice, migración), clases_proyecto.gd
│  │               (cadena de extends), indice_mapas.gd
│  ├─ historial/   comando.gd, historial.gd, comandos/cmd_*.gd
│  ├─ herramientas/ herramienta.gd, herr_*.gd, smart_paths.gd, seleccion_metatiles.gd
│  ├─ sesion_editor.gd (SesionEditor), navegacion.gd
│  ├─ validador_mapas.gd (fase 4), prefabs.gd (fase 4), pks_etiquetas.gd
│  └─ exportar_imagen.gd (fase 8)
└─ ui/
   ├─ lista/       lista_mapas.gd (Tree con pestañas Grupos / Secciones / Tilesets)
   ├─ lienzo/      lienzo_mapa.gd, superposicion.gd, capa_eventos.gd, capa_vecinos.gd, controles_vista.gd
   ├─ paleta/      paleta_metatiles.gd, selector_permisos.gd, panel_borde.gd, panel_prefabs.gd
   ├─ inspector/   inspector_evento.gd, campos.gd (fábrica de controles por tipo de campo)
   ├─ cabecera/    pestana_cabecera.gd
   ├─ conexiones/  pestana_conexiones.gd
   ├─ encuentros/  pestana_encuentros.gd, grafica_encuentros.gd, buscar_especie.gd
   ├─ tileset/     editor_tileset.gd (fase 6)
   ├─ region/      editor_region.gd (fase 7)
   ├─ scripts/     panel_pks.gd
   └─ dialogos/    nuevo_mapa.gd, redimensionar.gd, nueva_conexion.gd, historial.gd, importar_esmeralda.gd,
                   ajustes_rejilla.gd, exportar_imagen.gd, atajos.gd
```

Motor (fases 2, 5 y 7): `addons/nova_rpg/rpg_inicio_depuracion.gd`, `rpg_bg_event.gd`,
`rpg_heal_location.gd`, `region/rpg_region_map.gd` y una propiedad `weather` en
`rpg_coord_event.gd`. Cada cambio en `addons/` obliga a regenerar la plantilla
(`build_template.gd`).

Lo que se reutiliza de `main/Tool/layout/`: `LayoutBoardControls` (zoom y pan),
`TilesetImporter` (tal cual), `TilePalette` (como base de la paleta por capa) y la escritura de
`tile_map_data`. Cuando la pestaña nueva cubra a «Layout Map» y «Maps», estas se ocultan
(`ToolData.visible = false`) y se borran después (decisión 1).

### 3.8 Cómo se prueba cada pieza

Todas las pruebas, con el patrón de `tests/test_layout_collision.gd`: proyecto temporal creado con
`NovaProjectManager.create_project`, `check(cond, etiqueta)`, salida `OK`/`FAIL` y `RESULTADO`.
Se registran en `tests/run_all.sh`, pero al integrar se lanzan **solo las del sistema tocado**.

| Prueba | Qué comprueba |
|---|---|
| `test_editor_mapas_tscn.gd` | Ida y vuelta **byte a byte** de las 6 escenas de `scenes/maps/` y de las de prueba; textos de varias líneas; añadir y quitar nodos, ext y sub; los valores de `TscnValor`; la escena guardada la carga Godot en el proyecto temporal |
| `test_editor_mapas_modelo.gd` | `MapaDoc` lee capas, permisos, borde (deducido en `emerald_town`), eventos (número, tipo, casilla, propiedades), cabecera y conexiones; `CatalogoMetatiles` con el TileSet de Esmeralda (behavior y layer_type del metatile 0x061) |
| `test_editor_mapas_herramientas.gd` | Cada herramienta sobre un mapa pequeño: patrones, cubo, relleno mágico, smart paths (la tabla de `smartPathTable`), línea recta, rectángulo, desplazar con vuelta, cuentagotas con colisión; el resultado frente a una rejilla esperada |
| `test_editor_mapas_historial.gd` | Hacer/deshacer/rehacer de cada comando deja el documento igual (comparando `texto()`), fusión de trazos, marca de guardado |
| `test_editor_mapas_eventos.gd` | Crear, mover, duplicar, borrar, cambiar propiedades; que el `RpgMap` real (cargado en el proyecto) los encuentre en su casilla; desplegable de scripts |
| `test_editor_mapas_ui.gd` | La pestaña abre `map_test`, pinta con eventos de ratón simulados, guarda; atajos; entra sola en `test_nova_theme.gd` |
| `test_editor_mapas_jugar.gd` | `RpgInicioDepuracion` coloca al jugador; `PlayTool.jugar_mapa` arma los argumentos (sin ventana; lo embebido ya lo prueba `test_play_tab.gd`) |
| `test_editor_mapas_conexiones.gd` | Espejo, arrastre del offset, borde que no se dibuja en el lado conectado; cruzar andando sigue funcionando (reutiliza lo de `test_town_travel.gd`) |
| `test_editor_mapas_importar.gd` | El asistente lanza el convertidor (se salta si no hay `../pokeemerald`) y el mapa aparece en la lista y en su grupo |
| `tools/emerald/test_convert_emerald_tileset.py` | Ampliado con objetos, coord events, cabecera y encuentros |

---

## 4. Interfaz

Una sola pestaña nueva en la barra de arriba, **«Mapas»** (icono `map-regular.png`), con
pestañas internas `PestanasSeccion`. Todo con el tema global: nada de `theme` por nodo.

### 4.1 Disposición general

```
┌ Regions │ Mapas │ Escenas │ Recursos │ Jugar ─────────────────────────────────────────── [ Run ] ┐
├────────────────────┬──────────────────────────────────────────────────────┬──────────────────────┤
│ Mapas          [+] │ Mapa · Eventos · Cabecera · Conexiones · Encuentros · │ PALETA / INSPECTOR   │
│ [Buscar mapas…   ] │ Tileset · Región                         (Pestanas…)  │                      │
│ Grupos│Secc.│Tiles │ ┌BarraHerramientas───────────────────────────────────┐│ (según la pestaña)   │
│ ▾ Pueblos          │ │💾 ↶ ↷ │ ✎ ▢ ◩ ▣ ⌖ ✥ ⇆ │ Smart ▢ Rejilla ▣ Borde ▣ ││                      │
│   ● Pueblo prueba  │ │ Metatile|Capa ▾  Colisión ▢ ──○── │ − 100% + Fit │▶ ││                      │
│   ○ P. Esmeralda   │ └────────────────────────────────────────────────────┘│                      │
│ ▾ Rutas            │ ┌PanelHundido────────────────────────────────────────┐│                      │
│   ○ Ruta 1         │ │                                                    ││                      │
│ ▾ Interiores       │ │         (vecino norte, atenuado)                   ││                      │
│   ◌ Centro Pokémon │ │      ┌──────────────────────────────┐              ││                      │
│ ▸ Sin grupo (2)    │ │      │                              │              ││                      │
│                    │ │      │        LIENZO DEL MAPA       │              ││                      │
│ ‹ ›  ⊞ ⊟ 👁 🔒     │ │      │                              │              ││                      │
│                    │ │      └──────────────────────────────┘              ││                      │
│ Proyecto ▾         │ └────────────────────────────────────────────────────┘│                      │
│ (Proyecto/Plantilla)│ Casilla 12,8 · metatile 0x061 · MB_ANIMATED_DOOR ·   │                      │
│                    │ col 1 elev 3 · Zoom 200%       Guardado ✓ (TextoEstado)│                      │
└────────────────────┴──────────────────────────────────────────────────────┴──────────────────────┘
```

- **Columna izquierda** (`PanelContainer`): título `Titulo` «Mapas», `BotonIcono` + (nuevo mapa),
  buscador `CampoTexto`, `TabBar` `PestanasSeccion` (Grupos / Secciones / Tilesets) y un `Tree`
  con iconos de estado: ● abierto, ○ cargado, ◌ sin cargar, `*` sin guardar, ⚠ error (A9). Abajo,
  `BotonPlano` para atrás/adelante, expandir/plegar, ocultar vacíos y el candado de reordenar (A7,
  A10). Menú contextual (A8).
- **Centro:** pestañas internas, barra (`NovaBarraHerramientas`, con `BotonIcono` de conmutar
  para las herramientas y `BotonPrimario` solo para Guardar), lienzo en `PanelHundido` y barra de
  estado (`TextoSecundario` y `TextoEstado`).
- **Derecha:** cambia con la pestaña. Se puede plegar.

Iconos: hoy `assets/graphics/ui/` solo tiene `plus`, `trash-can`, `eye`, `lock`, `layer-group`,
`map`, `floppy-disk`, `play`, `chevron-*`, `clock`, `dice-six`, `earth-oceania`, `icon-folder` e
`icon-browser`, en el estilo «-solid/-regular» de Font Awesome Free. Hay que añadir lápiz, cubo,
cuentagotas, puntero, mano, flechas de desplazar, rectángulo, borrador, varita (relleno mágico),
regla, deshacer y rehacer, con la misma fuente y licencia (lo pide INT; conviene apuntar de dónde
salen, porque hoy no hay ningún documento sobre los iconos de la app).

### 4.2 Pestaña Mapa (metatiles, colisión, prefabs)

```
│ PALETA ──────────────────────────────── │
│ Tileset: pokeemerald_general_petalburg ▾│
│ ┌Borde──┐  ┌Selección─────┐             │
│ │▦▦     │  │ ▦▦▦          │ 3×3 · smart │
│ │▦▦     │  │ ▦▦▦          │             │
│ └───────┘  └──────────────┘             │
│ Metatiles │ Colisión │ Prefabs          │  ← PestanasSeccion
│ ┌─────────────────────────────────────┐ │
│ │▦▦▦▦▦▦▦▦  (primario)                 │ │
│ │▦▦▦▦▦▦▦▦                             │ │
│ │──────── secundario ────────          │ │
│ │▦▦▦▦▦▦▦▦                             │ │
│ └─────────────────────────────────────┘ │
│ Zoom ──○──   Pintar colisión sugerida ▣ │
```

- En **Metatiles**, con un tileset por capas: un selector de capa (las del mapa, con ojo y
  candado, como la tarjeta de capas de hoy) y la paleta de esa capa. Con un tileset de metatiles
  la capa se elige sola.
- **Colisión:** la rejilla de permisos (columna pasable/bloqueado, fila de elevación con su
  nombre: 0 transición, 1 agua, 3 suelo, F multinivel), su opacidad y dos `SpinBox` de valor.
- **Prefabs:** lista de miniaturas (`BotonTarjeta`), «Crear desde la selección».

### 4.3 Pestaña Eventos

```
│ EVENTO ─────────────────────────────── │
│ [Objeto ▾][+]  [⧉] [🗑]     ‹ 3 / 18 › │
│ Nombre      Vecina                     │  ← NovaFilaCampo
│ Casilla     X [10] Y [11]  Elev. [3]   │
│ Gráfico     pokedestiny_player_ow_b ▾  │
│ Movimiento  MOVEMENT_TYPE_WANDER… ▾    │
│ Rango       X [2] Y [0]                │
│ Local id    [1]                        │
│ Script      EmeraldTown_EventScript_… ▾│ [Abrir] [Nuevo]
│ Mensaje     ┌──────────────────────┐   │
│             └──────────────────────┘   │
│ Flag        FLAG_…                     │
│ Entrenador  Tipo [0 ▾] Rango [0]       │
│ ▸ Atributos personalizados (metadata)  │
```

- El tipo del botón + elige qué se crea: Objeto, Warp, Disparador, Disparador de clima, Cartel,
  Objeto oculto, Punto de curación.
- Warps: tipo, destino (desplegable de mapas) y warp de destino (los `id` de ese mapa), puerta
  (vista previa de la hoja y su columna). Doble clic abre el destino (F15).
- Disparadores: el rectángulo se ve y se estira en el lienzo.

### 4.4 Pestaña Cabecera

Formulario con `NovaFilaCampo` en tres tarjetas (`PanelTarjeta`):
- **Lugar:** sección (location), nombre, escudo con vista previa, mostrar cartel, escena del cartel.
- **Ambiente:** música (con ▶ para escucharla), clima y su fundido, entorno, cámara B2W2 y sus
  ajustes, acabado, estación sí/no y variantes.
- **Juego:** scripts del mapa y etiqueta de mapscripts, encuentros sí/no, seguidores, correr/bici
  (del `Player`), menú de Start, sonidos, distancia de precarga.

Más «Atributos personalizados».

### 4.5 Pestaña Conexiones

```
│ CONEXIONES ──────────── Espejo en el otro mapa ▣ │
│ ┌Norte  route_1.tscn        offset [ 24] [↗][🗑]┐ │
│ └Sur    emerald_town.tscn   offset [-21] [↗][🗑]┘ │
│ [+ Conexión]                                     │
```

En el lienzo, el vecino se arrastra a lo largo del lado; Supr lo quita.

### 4.6 Pestaña Encuentros

```
│ Tabla: pueblo_prueba.tres ▾ [Nueva] │ Estación: Todas │ Prim. │ Ver. │ Oto. │ Inv. │
│ Hierba │ Hierba oscura │ Se mueve │ Surf │ Burbujas │ Pesca │ Pesca burbujas │ [+][−][⧉]
│ Tasa [ 10 ]                                                         [📊] [🔍 Especie]
│ #  %   Especie          Mín  Máx                                                     │
│ 1  20  patrat ▾         2    4                                                       │
│ 2  20  lillipup ▾       2    4                                                       │
```

Los % salen de `EncounterTable.ODDS_*`. Las gráficas (G5) y la búsqueda de especie en todos los
mapas (G6), en diálogos.

### 4.7 Tileset y Región

- **Tileset:** la cuadrícula de metatiles a la izquierda; a la derecha la ficha del elegido
  (vista de abajo/arriba, `layer_type`, `behavior` con nombre `MB_*`, colisión y elevación
  sugeridas, etiqueta, animación) y un recuento de usos. Detalle en la fase 6.
- **Región:** fondo, rejilla de secciones y lista de entradas, como las tres pestañas de Porymap.
  Detalle en la fase 7.

### 4.8 Atajos

Los de Porymap (`docsrc/manual/shortcuts.rst`), más los propios de Nova. Hoy el editor de layouts
usa B = pincel, E = borrador, F = relleno, I = cuentagotas, H = rejilla: con la pestaña nueva se
pasa a los de Porymap (decisión 4).

| Acción | Atajo | Porymap |
|---|---|---|
| Lápiz / Puntero / Cubo / Cuentagotas / Mover / Desplazar | N / P / B / E / M / S | igual |
| Rectángulo / Borrador (de Nova) | R / D | — |
| Relleno mágico | Ctrl + clic con el cubo | igual |
| Smart paths momentáneo / línea recta | Shift / Ctrl al pintar | igual |
| Tomar del mapa | clic derecho (y arrastrar) | igual |
| Guardar mapa / guardar todo | Ctrl+S / Ctrl+Shift+S | igual |
| Deshacer / rehacer | Ctrl+Z / Ctrl+Y, Ctrl+Shift+Z | igual |
| Historial | Ctrl+E | igual |
| Atrás / adelante | Alt+← / Alt+→ | igual |
| Nuevo mapa | Ctrl+N | igual |
| Editor de tilesets / mapa de región | Ctrl+T / Ctrl+M (cambian de pestaña interna) | igual |
| Zoom + / − / 100 % / ajustar | Ctrl++ (Ctrl+=) / Ctrl+− / Ctrl+0 / Ctrl+9 | Ctrl+9 es de Nova |
| Rejilla / cursor / vista del jugador | Ctrl+G / C / V | igual |
| Duplicar / borrar eventos | Ctrl+D / Supr | igual |
| Copiar / pegar eventos o selección | Ctrl+C / Ctrl+V | — |
| Pestañas internas | Ctrl+1 … Ctrl+7 | — |
| **Probar desde aquí** | Ctrl+F5 | — (F5 sigue siendo el Run global) |

Los atajos solo valen con la pestaña visible y sin foco en un campo de texto (como hace
`layout_editor.gd` en `_unhandled_key_input`). Se pueden cambiar (fase 8, P3) y se guardan en
`user://settings.cfg`.

---

## 5. Plan por fases

Ordenadas por valor: primero poder pintar y guardar los mapas que ya existen, luego darles vida
(eventos y probar), luego el mundo (cabecera, conexiones, borde), y al final lo de mantenimiento.
Cada fase se puede usar sola.

**Reglas para trabajar en paralelo:**
- Cada paquete es dueño de sus carpetas: nadie más las toca en esa fase.
- Los **archivos comunes** tienen un solo dueño, el paquete **INT** (integración) de cada fase:
  `main/Tool/Tool.tscn`, `tests/run_all.sh`, `main/components/nova_estilo.gd`,
  `tools/ui/build_nova_theme.gd`, `themes/nova_theme.tres`, `assets/graphics/ui/` y
  `docs/EDITOR_MAPAS.md` (la guía de uso). Los demás le piden lo que necesiten (una variante, un
  icono).
- Las interfaces de la sección 3 (firmas de `TscnDocumento`, `MapaDoc`, `Comando`,
  `Herramienta`, `SesionEditor` y sus señales) se fijan **antes** de lanzar la fase 0, en un
  archivo de contratos (`main/Tool/editor_mapas/CONTRATOS.md`, dueño: INT). Un cambio de firma
  pasa por INT.
- Lo que toque `addons/` o `_templates/project_base/` lo hace un paquete «motor» y solo él
  regenera la plantilla.
- Cada paquete entrega su prueba y la lanza; al integrar se lanzan solo las del sistema tocado.

### Fase 0: cimientos (sin interfaz)

**Alcance:** `TscnDocumento`/`TscnValor`, `MapaDoc` (solo lectura y guardado de capas, permisos,
eventos como secciones, cabecera como propiedades), `LectorTileset` + `CatalogoMetatiles`,
`Historial` + `Comando` + `CmdPintar`, `ProyectoMapas` (descubrir mapas, cadena de `extends`,
`indice.json`, migración de `map_entity`/`layout_entity`).

**Aceptación:**
- Las 6 escenas de la plantilla dan el mismo texto al leer y escribir sin cambios.
- Pintar 1 casilla y guardar solo cambia el `tile_map_data` de esa capa (diff de una línea).
- Godot carga la escena guardada en un proyecto temporal y `RpgMap` lee el tile.
- `ProyectoMapas` encuentra los 6 mapas de un proyecto nuevo y no encuentra escenas que no son
  mapas.

| Paquete | Archivos que posee | Prueba |
|---|---|---|
| 0A Escenas | `nucleo/tscn/` | `test_editor_mapas_tscn.gd` |
| 0B Tilesets | `nucleo/tileset/lector_tileset.gd`, `catalogo_metatiles.gd` | `test_editor_mapas_modelo.gd` (parte tileset) |
| 0C Historial | `nucleo/historial/` | `test_editor_mapas_historial.gd` |
| 0D Proyecto | `nucleo/proyecto/` | en `test_editor_mapas_modelo.gd` (parte proyecto; sección propia) |
| 0E Modelo de mapa | `nucleo/mapa/` (depende de 0A y 0B por contrato; empieza con dobles de prueba) | `test_editor_mapas_modelo.gd` (parte mapa) |
| INT | `CONTRATOS.md`, `run_all.sh` | — |

`test_editor_mapas_modelo.gd` tiene tres secciones con dueño distinto: para que no choquen, al
principio son tres archivos (`test_editor_mapas_modelo_tileset.gd`, `_proyecto.gd`, `_mapa.gd`).

### Fase 1: pintar (el imprescindible)

**Alcance:** la pestaña «Mapas» con:
- lista por grupos con buscador;
- lienzo con zoom, pan, rejilla y cursor;
- paleta de metatiles (todas las fuentes) y por capa;
- selector de colisión;
- lápiz con patrón en rejilla, cubo, relleno mágico, rectángulo, borrador, cuentagotas con
  selección del mapa, puntero, mover;
- modo metatile (Bottom/Middle/Top + permisos sugeridos) y modo capa;
- deshacer y rehacer;
- guardar y guardar todo, con aviso al cambiar de mapa con cambios;
- barra de estado con metatile y comportamiento;
- atajos de Porymap.

Las pestañas «Layout Map» y «Maps» pasan a `visible = false`.

**Aceptación:**
- Abrir `emerald_town`, pintar una casilla de hierba alta, guardar y jugarla: hay encuentros.
- Abrir `map_test` (capa `Buildings` de 8 px) y pintar en ella sin tocar las demás.
- Deshacer todo deja el archivo como estaba.
- `test_layout_collision.gd` y `test_emerald_tileset.tscn` siguen pasando.

| Paquete | Archivos que posee | Prueba |
|---|---|---|
| 1A Lienzo | `ui/lienzo/` | `test_editor_mapas_ui.gd` (sección lienzo: zoom, pan, conversión píxel→casilla, rendimiento) |
| 1B Paleta | `ui/paleta/` (menos `panel_prefabs.gd` y `panel_borde.gd`) | sección paleta |
| 1C Herramientas | `nucleo/herramientas/` (menos `smart_paths.gd`), `nucleo/historial/comandos/cmd_pintar*.gd`, `nucleo/sesion_editor.gd` | `test_editor_mapas_herramientas.gd` |
| 1D Pestaña y lista | `editor_mapas.tscn/.gd`, `ui/lista/` | `test_editor_mapas_ui.gd` (sección pestaña) |
| INT | `Tool.tscn`, iconos, variantes, `run_all.sh`, `docs/EDITOR_MAPAS.md` | `test_nova_theme.gd` |

### Fase 2: eventos y probar

**Alcance:**
- capa de eventos con sprites;
- puntero y lápiz de eventos, arrastre de uno o varios, crear, duplicar, borrar, copiar y pegar;
- inspector con todos los campos de `ObjectEvent`, `RpgWarp` y `RpgCoordEvent`, con deshacer;
- doble clic en un warp: abre el destino;
- scripts `.pks`: desplegable, abrir, nuevo;
- **probar desde aquí** (Ctrl+F5).

**Aceptación:**
- Crear un NPC con «Nuevo script» y probarlo desde su casilla: dice su texto.
- Mover el warp del Centro, probar, entrar y salir.
- Un disparador de 3×1 salta al pisar cualquiera de sus casillas.
- **Sprites de overworld (petición del usuario):** al crear o editar un PNJ/objeto se elige su
  sprite en un selector con vista previa (todos los `RpgObjectGraphics` del proyecto:
  `ProyectoMapas.graficos_personajes()`, incluidos los de B2W2 de `data/characters/bw2/` — Nate,
  Rosa, joven, chica, montañero, enfermera, dependientes, científico, rival, Bel) y su dirección;
  el lienzo lo dibuja con ese sprite y mirando a esa dirección.
- **Scripts `.pks` (petición del usuario):** a cada evento que admite script (PNJ, cartel, objeto
  oculto, disparador de casillas, y al mapa: scripts de entrada) se le asigna archivo `.pks` y
  etiqueta desde una lista sacada del archivo (`PksEtiquetas`), con «Nuevo script» (crea el
  archivo/la etiqueta con una plantilla), «Abrir» y aviso si la etiqueta no existe.
- Prueba de punta a punta: crear un PNJ en el editor, ponerle un sprite de B2W2 y un script nuevo,
  guardar, jugar el mapa y comprobar que se ve con ese sprite y que al hablarle ejecuta el script.

| Paquete | Archivos que posee | Prueba |
|---|---|---|
| 2A Eventos (núcleo) | `nucleo/eventos/`, `nucleo/historial/comandos/cmd_evento*.gd`, `cmd_propiedad.gd`, `herramientas/herr_evento*.gd` | `test_editor_mapas_eventos.gd` |
| 2B Inspector | `ui/inspector/`, `ui/lienzo/capa_eventos.gd` (cedido por 1A) | sección inspector en `test_editor_mapas_ui.gd` |
| 2C Scripts | `nucleo/pks_etiquetas.gd`, `ui/scripts/` | `test_editor_mapas_pks.gd` |
| 2D Motor: probar aquí | `addons/nova_rpg/rpg_inicio_depuracion.gd` (+ 3 líneas en `rpg_map.gd`), `main/Tool/play/play_tool.gd` (`jugar_mapa`), regenerar plantilla | `test_editor_mapas_jugar.gd`, `test_play_tab.gd` |
| INT | atajo Ctrl+F5, docs | — |

### Fase 3: cabecera, conexiones, borde y tamaño

**Alcance:**
- pestaña Cabecera completa;
- pestaña Conexiones: lista, arrastre, espejo, doble clic para abrir, vecinos dibujados;
- borde: panel, `metadata/nova_borde`, regenerar `Border` sin los lados conectados, ver/ocultar;
- redimensionar (diálogo interactivo, con borrado de eventos fuera, con aviso);
- desplazar el mapa con vuelta.

**Aceptación:**
- Conectar dos mapas nuevos con espejo; probar y cruzar sin cortes (lo de `test_town_travel.gd`).
- Agrandar `route_1` 4 casillas al norte: eventos y conexiones siguen en su sitio.
- Cambiar la música y el clima desde la cabecera y que suenen y se vean al probar.

| Paquete | Archivos que posee | Prueba |
|---|---|---|
| 3A Cabecera | `ui/cabecera/`, `nucleo/mapa/cabecera_doc.gd` | `test_editor_mapas_cabecera.gd` |
| 3B Conexiones | `ui/conexiones/`, `nucleo/mapa/conexion_doc.gd`, `cmd_conexion*.gd`, `ui/lienzo/capa_vecinos.gd` | `test_editor_mapas_conexiones.gd` |
| 3C Borde y tamaño | `nucleo/mapa/borde_doc.gd`, `cmd_borde.gd`, `cmd_redimensionar.gd`, `cmd_desplazar.gd`, `herr_desplazar.gd`, `ui/paleta/panel_borde.gd`, `ui/dialogos/redimensionar.gd` | `test_editor_mapas_borde.gd` |

### Fase 4: encuentros, proyecto y pintura avanzada

**Alcance:**
- Encuentros: tabla por tipo, por estación, nueva tabla, gráficas, buscar especie.
- Lista: pestañas Secciones y Tilesets, iconos de estado, menú contextual, atrás/adelante, nuevo
  mapa (con grupo, sección, tileset, tamaño, borde por defecto, `.pks` y `Player`), duplicar,
  borrar (con confirmación), grupos y secciones nuevos.
- Validador: warps sin destino o con `target_warp` que no existe, conexiones sin vuelta o con
  offset distinto, etiquetas que no están en el `.pks`, `local_id` repetidos, eventos en casillas
  bloqueadas o fuera del mapa, `DOOR` sin metatile de puerta, `map_size` frente a `Permissions`.
  Panel «Problemas» con clic para ir.
- Smart paths, prefabs, regla, vista del jugador (según `camera_settings`), ventana de historial.

| Paquete | Archivos que posee | Prueba |
|---|---|---|
| 4A Encuentros | `ui/encuentros/` | `test_editor_mapas_encuentros.gd` |
| 4B Proyecto y lista | `nucleo/proyecto/`, `ui/lista/`, `ui/dialogos/nuevo_mapa.gd`, `nucleo/navegacion.gd` | `test_editor_mapas_proyecto.gd` |
| 4C Validador | `nucleo/validador_mapas.gd`, `ui/problemas/` | `test_editor_mapas_validador.gd` |
| 4D Pintura avanzada | `nucleo/herramientas/smart_paths.gd`, `nucleo/prefabs.gd`, `ui/paleta/panel_prefabs.gd`, regla y vista del jugador en `ui/lienzo/superposicion.gd` (cedido por 1A), `ui/dialogos/historial.gd` | `test_editor_mapas_herramientas.gd` (sección propia) |

### Fase 5: Esmeralda y eventos nuevos del motor

**Alcance:**
- El convertidor: objetos, coord events, objetos ocultos, cabecera, encuentros, puntos de
  curación, fragmento del índice.
- Asistente «Importar de Esmeralda».
- Motor:
  - `RpgBgEvent` (cartel con dirección del jugador; objeto oculto que no ocupa la casilla, con
    `item`, `quantity` y `flag`; se comprueba al pulsar A frente a la casilla, como
    `GetInteractedBackgroundEventScript`);
  - `RpgHealLocation` (y `setrespawn(HEAL_ID)` en `pks_commands.gd`);
  - `weather` en `RpgCoordEvent`.
  - El editor ofrece los tipos nuevos.

**Aceptación:**
- Importar `OldaleTown` con sus NPC, su música y su hierba con encuentros, y jugarlo.
- Un objeto oculto se recoge sin bloquear el paso.

| Paquete | Archivos que posee | Prueba |
|---|---|---|
| 5A Convertidor | `tools/emerald/` | `test_convert_emerald_tileset.py` |
| 5B Motor | `addons/nova_rpg/rpg_bg_event.gd`, `rpg_heal_location.gd`, `rpg_coord_event.gd`, `addons/nova_script/runtime/pks_commands.gd` (solo `setrespawn`), regenerar plantilla, `docs/MAPS_TRAVEL.md` | `test_field_events.gd` ampliada |
| 5C Asistente | `ui/dialogos/importar_esmeralda.gd`, `nucleo/eventos/cartel_doc.gd`, `oculto_doc.gd`, `curacion_doc.gd` | `test_editor_mapas_importar.gd` |

### Fase 6: editor de tilesets

**Alcance:**
- Ficha del metatile: `behavior` con nombres de `RpgConst.MB_*`, `layer_type`, colisión y
  elevación sugeridas, etiqueta.
- Vista de abajo/arriba y de la animación.
- Recuento de usos en todos los mapas y metatiles sin usar.
- Importar atlas (el de hoy) y exportar la hoja.
- Variantes por estación (vista previa con `RpgSeason.texture_for`).
- Escritura del `.tres` (`EscritorTileset`, a mano como `TilesetImporter`).
- Para los atlas normales: custom data `behavior` por tile (hoy hay que ir al editor de Godot).
- No hay paletas ni tiles de 8×8 (decisión 7).

| Paquete | Archivos que posee | Prueba |
|---|---|---|
| 6A Escritura | `nucleo/tileset/escritor_tileset.gd` | `test_editor_mapas_tileset.gd` |
| 6B Interfaz | `ui/tileset/` | sección UI |

### Fase 7: mapa de región

Depende del sistema de juego (`docs/MVP.md`, punto 19: mapa y Vuelo).

**Alcance:**
- Motor: `RpgRegionMap` (recurso en `data/region_maps/*.tres`): imagen de fondo, tamaño de
  casilla, rejilla de secciones (ids de `location_entity`), entradas (rectángulo por sección).
- Editor: pintar el fondo (si es un tilemap) o elegir una imagen; pintar secciones (limpiar,
  intercambiar, reemplazar); arrastrar entradas; varios mapas de región.
- La pestaña Regions actual se integra como pestaña interna.

| Paquete | Archivos que posee | Prueba |
|---|---|---|
| 7A Motor | `addons/nova_rpg/region/` | `test_region_map.gd` |
| 7B Editor | `ui/region/`, `main/Tool/region/` | `test_editor_mapas_region.gd` |

### Fase 8: extras

**Alcance:** exportar imagen (con eventos, conexiones, rejilla, colisión, borde), imagen cosida
del mundo, timelapse (secuencia PNG o WebP animado, desde el historial), atributos personalizados
(tabla de `metadata/*`), editor de atajos, preferencias (rejilla, color, modo de selección, editor
externo), vigilar archivos (avisar si la escena cambió en disco, por ejemplo al editarla en
Godot), plugins en GDScript (`res://nova_plugins/*.gd` del proyecto, con las callbacks de N2
traducidas: `al_abrir_mapa`, `al_cambiar_bloque`… y una API `EditorMapasAPI` sobre `SesionEditor`
y `MapaDoc`), y AdvanceMap (`.map`/`.bvd`) si alguien lo pide.

Paquetes independientes (8A exportar, 8B preferencias y atajos, 8C plugins, 8D atributos), cada
uno con su carpeta (`nucleo/exportar_imagen.gd`, `ui/dialogos/atajos.gd`, `nucleo/plugins/`,
`ui/inspector/atributos.gd`).

### Riesgos

| Riesgo | Mitigación |
|---|---|
| **Formato de escenas**: un `.tscn` mal escrito rompe el mapa (y Godot a veces lo «arregla» en silencio) | Edición quirúrgica de secciones; prueba de ida y vuelta byte a byte sobre todas las escenas; carga con Godot en un proyecto real en las pruebas; guardado atómico (`.tmp` + renombrar); git |
| Valores que `str_to_var` no lee igual que el cargador de escenas (cadenas con `\n`, `StringName`, arrays tipados) | Lista cerrada de tipos en `TscnValor` con prueba de cada uno; lo desconocido se guarda **crudo** y no se edita |
| Cambios de formato entre versiones de Godot (`unique_id`, `uid`, `load_steps`) | No se generan; se conservan si están. Las secciones nuevas van sin `uid` (como hace el convertidor) |
| Escenas tocadas a la vez en el editor de Godot | Fecha del archivo al abrir y al guardar; preguntar (y vigilar archivos en la fase 8) |
| **Rendimiento del lienzo** con mapas grandes o muchas capas | `TileMapLayer` reales, superposición limitada al rectángulo visible, sin redibujar la rejilla entera, caché de texturas; medidas en la prueba de la fase 1 |
| **Deshacer** con varios mapas (espejo de conexiones, renombrar warps de destino) | Un historial por mapa; los comandos que tocan dos mapas se apilan en los dos y se avisa si se deshace solo uno |
| Deshacer que crece sin fin | Diffs por casilla; tope configurable (200 como hoy) |
| **Compatibilidad** con los mapas actuales y con el código que los genera | Los generados se abren en solo lectura; la prueba de la fase 1 juega los mapas de la plantilla tras editarlos |
| Mapas con nodos instanciados o scripts propios en eventos | Cadena de `extends`; lo instanciado se ve como un recuadro de solo posición |
| Dos maneras de pintar (metatile y capa) que confundan | El modo sale del tileset (custom data `layer_type`); se ve en la barra; en modo metatile las capas no se eligen |
| Que la pestaña nueva tarde y convivan tres editores | Fase 1 ya sustituye a «Layout Map» y «Maps» (ocultas, no borradas) |
| Agentes que pisan archivos comunes | Dueño único (INT) y contratos fijados antes de la fase 0 |

---

## 6. Decisiones tomadas

El usuario decidió el 2026-11-21:

| # | Decisión |
|---|---|
| 1 | «Layout Map» y «Maps» se **ocultan** al acabar la fase 1 y se **borran** tras la fase 4. |
| 2 | **Cada mapa con sus propios tiles**; «Duplicar mapa» y «Copiar tiles de otro mapa» en vez de layouts compartidos. |
| 3 | Grupos, secciones y orden en **`data/mapas/indice.json`** (recomendación). |
| 4 | **Atajos de Porymap** (N, P, B, E, M, S…) más R y D: B pasa a ser el cubo. |
| 5 | Nodo nuevo **`RpgBgEvent`** para carteles y objetos ocultos (recomendación). |
| 6 | Las escenas que hoy genera `tools/` (`emerald_town`, `emerald_pokecenter`, `emerald_mart`, `route_1`, `pokecenter`…) **dejan de generarse**: pasan a hechas a mano y se editan solo en Nova. Las herramientas siguen generando tilesets, gráficos y datos, y pueden crear escenas *nuevas*, pero nunca reescriben una que ya exista (la fase 0D lo implementa y lo prueba). |
| 7 | **Sin** paletas ni tiles de 8×8 en el editor de tilesets (recomendación). |

## Decisiones abiertas originales (contexto)

1. **¿Sustituir «Layout Map» y «Maps» por la pestaña nueva?** Recomiendo **sí**: ocultarlas al
   acabar la fase 1 (`ToolData.visible = false`) y borrarlas con sus datos antiguos tras la fase 4.
   Mientras tanto, leer sus `.tres` para migrar grupos y secciones.
2. **Layouts compartidos** (un Centro Pokémon para muchos mapas). Opciones:
   - (a) cada mapa tiene sus propios tiles y «compartir» es duplicar;
   - (b) una escena de layout instanciada dentro del mapa, que obliga a cambiar
     `RpgMap._collect_layers` (hoy solo toma las capas hijas directas) y la precarga de vecinos.

   Recomiendo **(a)**, con «Duplicar mapa» y «Copiar tiles de otro mapa». Los interiores de Nova
   ya son escenas sueltas (`pokecenter.tscn`, `emerald_pokecenter.tscn`).
3. **Dónde guardar grupos, secciones y orden.** Recomiendo **`data/mapas/indice.json`** (texto,
   fácil de escribir desde Nova y de mezclar en git), con lo propio de cada mapa en la escena
   (`metadata/nova_borde`). La alternativa es seguir con `map_entity` `.tres` por mapa.
4. **Atajos.** Recomiendo **los de Porymap** (N, P, B, E, M, S…), más R y D para lo propio de
   Nova. Así B pasa a ser el cubo en vez del pincel del editor de layouts de hoy.
5. **Carteles y objetos ocultos.** Recomiendo un **nodo nuevo `RpgBgEvent`** (fase 5). Hoy son
   `ObjectEvent` invisibles, y un objeto oculto bloquea su casilla, cosa que en Esmeralda no pasa.
   Los de la plantilla se migran con el editor.
6. **Escenas generadas por `tools/`** (`emerald_town`, `route_1`, `pokecenter`). Recomiendo
   abrirlas **en solo lectura**, con «Editar igualmente» y un aviso: lo editado se pierde al
   regenerar. La alternativa es dejar de generarlas y pasarlas a hechas a mano.
7. **Paletas y tiles de 8×8 en el editor de tilesets.** Recomiendo **no**: Nova trabaja con PNG
   en color y los metatiles ya compuestos. Para dibujar se usa un programa de dibujo, y el editor
   se queda con atributos, animaciones y usos.
