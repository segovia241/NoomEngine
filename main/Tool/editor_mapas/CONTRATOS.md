# Editor de mapas: contratos entre paquetes

Firmas que comparten los paquetes del editor de mapas (diseño: `docs/EDITOR_MAPAS_DISENO.md`,
secciones 3 y 5; decisiones en la 6). **Dueño de este archivo: INT.** Un paquete no cambia una
firma de aquí por su cuenta: la pide a INT, que actualiza el contrato (y la tabla de cambios del
final) antes de que nadie la use.

- **Fijo** (fases 0 y 1): se implementa tal cual. Se pueden añadir métodos privados (`_x`) y
  públicos *nuevos* que nadie más use; no se cambian ni se quitan los de aquí.
- **Provisional** (fases 2 a 8): nombres, archivos y dueños fijos; los detalles se cierran al
  lanzar la fase (INT los pasa a «fijo»).

Versión del contrato: **2** (2026-11-21).

Índice:
1. Convenciones comunes
2. Escenas: `TscnDocumento`, `TscnSeccion`, `TscnValor`
3. Modelo de mapa: `MapaDoc` y sus partes
4. Tilesets: `LectorTileset`, `CatalogoMetatiles`
5. Historial: `Comando`, `Historial`, comandos base
6. Herramientas, sesión e interfaz de pintar: `Herramienta`, `SeleccionMetatiles`, `SesionEditor`, `LienzoMapa`, `PaletaMetatiles`
7. Proyecto: `ProyectoMapas`, `IndiceMapas`, `ClasesProyecto`, `EscenasProtegidas`
8. Interfaces de fases posteriores
9. Tabla de dueños y usuarios
10. Cambios del contrato

---

## 1. Convenciones comunes

### 1.1 Carpetas, archivos y clases

```
main/Tool/editor_mapas/
├─ CONTRATOS.md                  (INT)
├─ editor_mapas.tscn / .gd       (1D) la pestaña
├─ nucleo/                       sin Control: se prueba en --headless
│  ├─ tscn/  mapa/  eventos/  tileset/  proyecto/  historial/ (comandos/)  herramientas/
│  ├─ encuentros/  plugins/      (fases 4 y 8)
│  └─ sesion_editor.gd, navegacion.gd, pks_etiquetas.gd, validador_mapas.gd, prefabs.gd,
│     exportar_imagen.gd
└─ ui/  lista/ lienzo/ paleta/ inspector/ cabecera/ conexiones/ encuentros/ tileset/ region/
        scripts/ problemas/ dialogos/
```

- Archivos en `snake_case`, **un `class_name` por archivo**, en español y en `PascalCase`, igual
  que el nombre del archivo (`mapa_doc.gd` → `MapaDoc`). Por eso `TscnSeccion` va en su propio
  `tscn_seccion.gd` (el diseño la ponía dentro de `tscn_documento.gd`; GDScript no deja dos
  `class_name` en un archivo). Las clases internas (`class X:`) no se usan entre paquetes.
- Ningún nombre choca hoy con los ~6000 `class_name` del repositorio (comprobado). Si un paquete
  necesita una clase nueva compartida, la pide a INT; las que solo usa él, sin `class_name` o con
  un prefijo de su paquete.
- Todo con tipos estáticos (`var x: int`, `func f(a: String) -> Error`). Las colecciones tipadas
  donde se pueda (`Array[CapaDoc]`). Los `Dictionary` de este contrato llevan sus claves
  documentadas; nada de claves sin documentar entre paquetes.
- Los `.gd.uid` que genera Godot se suben junto a su `.gd` (los sube el dueño del `.gd`).
- Código, comentarios, textos de la interfaz, mensajes de error, pruebas y commits **en español**.
- Lo de `nucleo/` **no usa** `NovaProject` (el autoload), `Control`, `get_tree()` ni la ventana:
  recibe un `ProyectoMapas` y trabaja con rutas. Sí puede crear `TileMapLayer`, `TileSet` y
  `Texture2D` (no necesitan árbol). Lo de `ui/` sí puede usar `NovaProject`, `NovaEstilo` y el
  resto de la app.
- Estilo de la interfaz: `docs/ESTILO_NOVA.md` (tema global, variantes, `NovaBarraHerramientas`,
  `NovaFilaCampo`; nada de `theme` por nodo ni overrides de estilo).

### 1.2 Unidades y rutas

| Cosa | Tipo | Regla |
|---|---|---|
| Casilla | `Vector2i` | (0, 0) arriba a la izquierda del mapa; puede ser negativa (borde) |
| Píxel de un evento | `Vector2` | `position = Vector2(casilla * RpgMap.TILE)` (16); la casilla se lee como `RpgWarp.tile()`: `floori((p + 0.01) / 16)` |
| Zona | `Rect2i` | en casillas; `Rect2i()` = nada |
| Celda de una capa | `Vector4i` | `(fuente, atlas.x, atlas.y, alternativa)`; vacía = `CapaDoc.VACIA` = `Vector4i(-1, -1, -1, -1)` |
| Permiso | celda de `Permissions` | fuente 0, `atlas = Vector2i(colision, elevacion)` (`colision` 0 pasable / 1 bloqueado; fila = elevación, como `RpgMap.get_collision_at`) |
| Capa | `String` (ruta de nodo) | relativa a la raíz: `"Middle"`, `"Border/Middle"`, `"Permissions"`. **Nunca** por nombre solo |
| Nodo | `String` (ruta de nodo) | `"."` es la raíz; `"Objects/Vecina"` |
| Ruta de recurso | `ruta_res: String` | `res://` **del proyecto** (no de Nova) |
| Ruta en disco | `ruta_abs: String` | absoluta; se pasa de una a otra con `ProyectoMapas.a_abs` / `a_res` |
| Botón del ratón | `MouseButton` | `MOUSE_BUTTON_LEFT`, `MOUSE_BUTTON_RIGHT`, `MOUSE_BUTTON_MIDDLE` |
| Modificadores | `int` | máscara de `KeyModifierMask`: `KEY_MASK_SHIFT`, `KEY_MASK_CMD_OR_CTRL`, `KEY_MASK_ALT` |
| Dirección | `int` | la de `RpgMapConnection.Direction` y `RpgWarp.enter_direction`: 1 sur, 2 norte, 3 oeste, 4 este (0 = ninguna) |
| Id de metatile | `int` | el de pokeemerald (primario `< 0x200`, secundario `>= 0x200`); `-1` = no es un metatile |

### 1.3 Errores

1. **Lo esperable** (archivo que no existe, escena que no se entiende, fecha cambiada en disco,
   nombre repetido) **no** es `push_error`: los objetos tienen `var error: String` (vacío = bien,
   si no, un mensaje en español para el usuario, como `PksProgram.error`).
   - Las fábricas estáticas (`TscnDocumento.leer`, `MapaDoc.abrir`, `LectorTileset.leer`,
     `ProyectoMapas.abrir`, `IndiceMapas.leer`) **nunca devuelven `null`**: devuelven el objeto
     con `error` relleno. Se comprueba con `if not doc.error.is_empty(): ...`.
   - Los métodos que pueden fallar devuelven `Error` (`OK` o un código de Godot) y dejan el
     mensaje en `error` del objeto. Códigos que se usan:

     | Código | Cuándo |
     |---|---|
     | `ERR_FILE_NOT_FOUND` | no existe el archivo o la ruta |
     | `ERR_PARSE_ERROR` | el texto no se entiende (escena, JSON, valor) |
     | `ERR_FILE_CANT_WRITE` | no se pudo escribir o renombrar el `.tmp` |
     | `ERR_INVALID_DATA` | la comprobación previa al guardado falló (el texto nuevo no se relee igual) |
     | `ERR_BUSY` | la escena cambió en disco desde que se abrió (hay que preguntar: recargar o `guardar(true)`) |
     | `ERR_ALREADY_EXISTS` | nombre, nodo o escena que ya existe (y la regla de `EscenasProtegidas`) |
     | `ERR_DOES_NOT_EXIST` | nodo, sección, capa, evento o metatile que no está |
     | `ERR_INVALID_PARAMETER` | argumento fuera de rango que la interfaz debió impedir |
2. **Los mal usos** (índice fuera de rango, llamar sin abrir, tipos que no tocan) son errores de
   programación: `push_error` + `assert` donde ayude. Las pruebas deben acabar sin líneas `ERROR`
   en la salida.
3. **Los comandos no fallan.** Se validan antes de crearlos (en la herramienta o en la
   interfaz). `Comando.hacer` / `deshacer` no devuelven nada.
4. **Al usuario** se le avisa solo desde la sesión: `SesionEditor.estado.emit(texto, tipo)`; la
   interfaz lo pinta con `TextoEstado` / `TextoAviso` / `TextoError` / `TextoExito`.
5. Los problemas de un mapa (validador, fase 4) son `Problema`, no errores.

### 1.4 Señales

- Se emiten **después** de cambiar el estado, una vez por operación (un `poner_celdas` de 500
  casillas emite **una** `celdas_cambiadas` con el rectángulo que las cubre).
- Las emite el dueño del dato: `MapaDoc` (y sus partes), `Historial`, `SesionEditor`,
  `ProyectoMapas`. La interfaz solo escucha; no reemite señales del núcleo con otros nombres.
- Los parámetros son los de este contrato, con tipo.

### 1.5 Pruebas

- Nombre: `tests/test_editor_mapas_<parte>.gd` + su `tests/test_editor_mapas_<parte>.tscn`
  (raíz `Node` con el script, como `tests/test_layout_collision.tscn`). Partes de la fase 0:
  `tscn`, `modelo_tileset`, `modelo_proyecto`, `modelo_mapa`, `historial`; después, las de la
  tabla 3.8 del diseño (`herramientas`, `ui`, `eventos`, `pks`, `jugar`, `cabecera`,
  `conexiones`, `borde`, `encuentros`, `proyecto`, `validador`, `importar`, `tileset`, `region`).
- Forma (la de `tests/test_layout_collision.gd`):
  - comentario `##` al principio: qué prueba y cómo se lanza;
  - `check(cond: bool, etiqueta: String)` que imprime `"  OK   "` o `"  FAIL "` + etiqueta y
    cuenta los fallos;
  - al final `print("\nRESULTADO: %s (%d fallos)" % ["PASA" if failures == 0 else "FALLA", failures])`
    y `get_tree().quit(1 if failures > 0 else 0)`;
  - una prueba que no puede correr (por ejemplo, sin `../pokeemerald`) imprime
    `"  SALTADA <motivo>"` y no cuenta como fallo.
- **Proyecto temporal:** `OS.get_temp_dir().path_join("nova_editor_mapas_<parte>_%d" % Time.get_ticks_usec())`
  y `NovaProjectManager.new().create_project(base, "<Nombre>")`. Las escenas de partida se
  copian de `_templates/project_base/` (ya vienen en el proyecto nuevo) o de
  `tests/fixtures/editor_mapas/<paquete>/` (carpeta de cada paquete). Nunca se escribe en
  `_templates/` ni en el repositorio desde una prueba.
- **Hay que borrar la carpeta entera, incluidas `.godot/` y los ocultos**, en todas las salidas
  (también si algo falla a medias: un único `_terminar()` que borra y sale). El
  `_remove_recursive` de las pruebas antiguas usa `DirAccess.get_directories_at`, que se salta los
  ocultos y deja `.godot/`: **no se copia**. Usar esto:

  ```gdscript
  func _borrar_carpeta(ruta: String) -> void:
  	if not ruta.begins_with(OS.get_temp_dir()):
  		push_error("Solo se borran carpetas temporales: " + ruta)
  		return
  	var d := DirAccess.open(ruta)
  	if d == null:
  		return
  	d.include_hidden = true
  	for sub in d.get_directories():
  		_borrar_carpeta(ruta.path_join(sub))
  	for f in d.get_files():
  		DirAccess.remove_absolute(ruta.path_join(f))
  	DirAccess.remove_absolute(ruta)
  ```
  Y al final se comprueba: `check(not DirAccess.dir_exists_absolute(base), "carpeta temporal borrada")`.
- **Godot dentro de la prueba** (importar el proyecto temporal, cargar la escena guardada con
  `RpgMap`): siempre con `OS.execute("timeout", ["<segundos>", OS.get_executable_path(), "--headless", ...], salida, true)`,
  como `test_layout_collision.gd` (300 s para `--import`, 120 s para una sonda).
- **Cómo se lanzan:** siempre con `timeout` y solo las del sistema tocado (nunca
  `tests/run_all.sh` entero):

  ```
  timeout 900 godot --headless --path . res://tests/test_editor_mapas_tscn.tscn
  ```
  La salida útil se filtra con `| grep -E "FAIL|SALTADA|RESULTADO"`.
- `tests/run_all.sh` (dueño: INT). Al integrar la fase 0, INT añade, **después** del bucle
  actual, este bloque; cada paquete añade su prueba como **una línea propia** dentro de la lista
  (no en la línea larga del bucle de arriba). Si dos paquetes chocan ahí, lo resuelve INT.

  ```bash
  # Editor de mapas (docs/EDITOR_MAPAS_DISENO.md): una prueba por línea; cada paquete añade la suya.
  EDITOR_MAPAS=(
  	test_editor_mapas_tscn
  	test_editor_mapas_historial
  )
  for t in "${EDITOR_MAPAS[@]}"; do
  	echo "=== $t"
  	timeout 1800 godot --headless --path . "res://tests/$t.tscn" 2>&1 | grep -E "FAIL|RESULTADO"
  	[ "${PIPESTATUS[0]}" -eq 0 ] || rc=1
  done
  ```
- Las pruebas en Python (convertidor) siguen en `tools/emerald/test_convert_emerald_tileset.py`
  (`timeout 600 python3 tools/emerald/test_convert_emerald_tileset.py`).

### 1.6 Propiedad de archivos

- Cada paquete es dueño de los archivos que le da la sección 5 del diseño (y la tabla 9 de aquí)
  **durante su fase**. Nadie más los toca en esa fase; en la siguiente, el dueño puede cambiar
  (lo dice la tabla).
- **Archivos comunes, dueño único INT:** `main/Tool/Tool.tscn`, `tests/run_all.sh`,
  `main/components/nova_estilo.gd`, `tools/ui/build_nova_theme.gd`, `themes/nova_theme.tres`,
  `assets/graphics/ui/` (iconos), `docs/EDITOR_MAPAS.md` (guía de uso),
  `docs/EDITOR_MAPAS_DISENO.md`, este `CONTRATOS.md`, `CLAUDE.md` y los `docs/` generales.
  - Excepción: un paquete **puede** añadir su prueba a `run_all.sh` en una línea aparte, dentro de
    la lista `EDITOR_MAPAS` (1.5). Nada más de ese archivo.
  - Lo demás (una variante de tema, un icono, una pestaña en `Tool.tscn`, un párrafo en la guía)
    se pide a INT con: qué, para qué y dónde se usa. Mientras llega, el paquete usa un sustituto
    (texto en el botón, variante existente) y lo apunta en su informe.
- **`sesion_editor.gd`** lo crea 1C (fase 1) con **todas** las propiedades y señales de la
  sección 6.3, también las de fases futuras. Desde la fase 2, los cambios en ese archivo
  (registrar una herramienta, rellenar un modo) los hace INT a petición del paquete.
- **`addons/` y `_templates/project_base/`**: solo los paquetes «motor» (2D, 5B, 7A); solo ellos
  regeneran la plantilla (`godot --headless --editor --path . --script res://tools/battle/build_template.gd`).
- **`tools/`**: en la fase 0, 0D toca solo lo de la regla de escenas existentes (7.4); en la
  fase 5, `tools/emerald/` es de 5A.
- Commits: cada paquete hace commit de **sus** archivos (más su línea de `run_all.sh`), en
  español, sin push. INT integra.

---

## 2. Escenas (`nucleo/tscn/`)

Dueño: **0A** (fase 0; después, cambios vía INT). Usan: 0B (`.tres` de TileSet), 0D (raíz y
`extends`, migración de `.tres`), 0E, 2A, 3A–3C, 4A (tablas `.tres`), 4B, 5C, 6A, 7B, 8D.

Lee y escribe `.tscn` **y** `.tres` (mismo formato: `[gd_scene]` o `[gd_resource]`). Cada sección
guarda su texto original; solo las modificadas se reescriben. Sin cambios, `texto()` es **byte a
byte** el archivo leído (incluidos `uid`, `unique_id`, `format=3` o `4`, comentarios y líneas en
blanco).

### 2.1 `TscnDocumento` — `nucleo/tscn/tscn_documento.gd` (fijo)

```gdscript
class_name TscnDocumento
extends RefCounted

var ruta_abs: String = ""             # de dónde se leyó ("" si se creó de un texto)
var error: String = ""
var fecha_mod: int = 0                # FileAccess.get_modified_time al leer o guardar
var secciones: Array[TscnSeccion] = []  # todas, en orden del archivo (la 0 es gd_scene / gd_resource)

static func leer(ruta_abs: String) -> TscnDocumento         # nunca null; error si falla
static func desde_texto(texto: String) -> TscnDocumento     # nunca null
## Solo la raíz, sin leer el archivo entero (para descubrir mapas deprisa):
## {"nombre": String, "tipo": String, "script": String (ruta_res o ""), "instancia": String (ruta_res o "")}
## o {} si no es una escena.
static func leer_raiz(ruta_abs: String) -> Dictionary

func texto() -> String                 # sin cambios = el original byte a byte
## Escribe a <ruta>.tmp y renombra. Antes vuelve a leer el texto nuevo y comprueba que da las
## mismas secciones (si no: ERR_INVALID_DATA y no escribe). Actualiza fecha_mod.
func guardar(ruta_abs: String = "") -> Error
func cambio_en_disco() -> bool         # la fecha del archivo ya no es fecha_mod

func es_escena() -> bool               # [gd_scene] (si no, [gd_resource])
func modificado() -> bool              # alguna sección modificada, añadida o quitada

# Recursos externos e internos
func ext_por_ruta(ruta_res: String) -> String              # id o ""
func ext(id: String) -> TscnSeccion                         # o null
## Reutiliza el que haya con esa ruta; si no, añade uno sin uid, con id «<n>_nova».
func anadir_ext(tipo: String, ruta_res: String) -> String
func sub(id: String) -> TscnSeccion                         # o null
## props: [[clave, valor], ...] con valores de TscnValor. Id «<Tipo>_nova<n>». Se coloca tras
## los sub_resource que haya (antes del primer [node]).
func anadir_sub(tipo: String, props: Array) -> String
func quitar_sub(id: String) -> void
## Quita los ext_resource y sub_resource que ya nadie nombra (lo llama MapaDoc.guardar).
func limpiar_huerfanos() -> void

# Nodos
func nodos() -> Array[TscnSeccion]
func raiz() -> TscnSeccion
func nodo(ruta: String) -> TscnSeccion                      # «.», «Objects/Vecina», o null
func hijos(ruta: String) -> Array[TscnSeccion]              # directos, en orden
## Añade un [node] (padre «.» o ruta). antes_de: ruta de un hermano ("" = al final de los hijos
## del padre, tras el último descendiente). Error ERR_ALREADY_EXISTS → null y error relleno.
func anadir_nodo(nombre: String, tipo: String, padre: String, props: Array, antes_de: String = "") -> TscnSeccion
## Igual, pero con instance=ExtResource(id) en vez de type.
func anadir_instancia(nombre: String, ext_id: String, padre: String, props: Array, antes_de: String = "") -> TscnSeccion
func quitar_nodo(ruta: String) -> void                      # con sus hijos y sus [connection]
func renombrar_nodo(ruta: String, nombre: String) -> Error  # actualiza parent= de los descendientes y las [connection]
func mover_nodo(ruta: String, padre: String, antes_de: String = "") -> Error
## Texto de un nodo y sus descendientes (y sus [connection]), para copiar, borrar y deshacer.
func bloque_nodo(ruta: String) -> String
## Vuelve a meter un bloque_nodo (deshacer un borrado, pegar). Error si el nombre ya existe.
func insertar_bloque(texto: String, padre: String, antes_de: String = "") -> Error
func conexiones_de(ruta: String) -> Array[TscnSeccion]      # [connection] con from o to = ruta
```

### 2.2 `TscnSeccion` — `nucleo/tscn/tscn_seccion.gd` (fijo)

```gdscript
class_name TscnSeccion
extends RefCounted

var cabecera: String = ""        # «gd_scene», «gd_resource», «ext_resource», «sub_resource», «resource», «node», «connection», «editable»
var atributos: Dictionary = {}   # name, type, parent, instance, unique_id, id, path, uid… (texto crudo; orden conservado)
var propiedades: Array = []      # [[clave: String, texto_crudo: String], ...] en orden
var original: String = ""        # el texto tal cual (incluye las líneas en blanco que lo siguen)
var modificada: bool = false

func valor(clave: String, defecto: Variant = null) -> Variant   # TscnValor.leer(crudo); defecto si no está
func poner(clave: String, valor: Variant) -> void               # TscnValor.escribir; añade al final si no estaba
func crudo(clave: String) -> String                             # "" si no está
func poner_crudo(clave: String, texto: String) -> void
func tiene(clave: String) -> bool
func quitar(clave: String) -> void
func atributo(nombre: String) -> String                         # sin comillas: atributo("name") → "Vecina"
func poner_atributo(nombre: String, valor: String) -> void
func ruta() -> String            # solo nodos: «.» la raíz, «Objects/Vecina»…
func nombre() -> String
func tipo() -> String            # type= o «» si es una instancia
func texto() -> String           # original si no se modificó; si no, regenerado (atributos en su orden)
```

- `poner` con el mismo valor que ya había **no** marca la sección (así deshacer deja el texto igual).
- `metadata/<clave>` es una propiedad más (`valor("metadata/nova_borde")`).

### 2.3 `TscnValor` — `nucleo/tscn/tscn_valor.gd` (fijo)

```gdscript
class_name TscnValor
extends RefCounted

## Texto crudo de una propiedad → valor. Lo que no se entiende vuelve como TscnCrudo (y se
## escribe tal cual): nunca se pierde.
static func leer(texto: String) -> Variant
static func escribir(valor: Variant) -> String
static func es_editable(texto: String) -> bool    # false si leer() daría un TscnCrudo
## Para el analizador de secciones: largo de un valor que empieza en `desde` (cadenas de varias
## líneas, corchetes y llaves anidados).
static func largo_valor(texto: String, desde: int) -> int
```

Tipos que entiende (cada uno con su prueba de ida y vuelta en `test_editor_mapas_tscn.gd`):
`int`, `float`, `bool`, `String` (con `\n`, comillas y saltos reales), `StringName` (`&"x"`),
`NodePath`, `Vector2`, `Vector2i`, `Vector3`, `Vector3i`, `Vector4i`, `Rect2`, `Rect2i`, `Color`,
`PackedInt32Array`, `PackedFloat32Array`, `PackedStringArray`, `PackedVector2Array`,
`PackedByteArray("base64")` (como `tile_map_data`), `Array` y `Dictionary` de lo anterior, y:

```gdscript
# nucleo/tscn/tscn_ref.gd
class_name TscnRef
extends RefCounted
var clase: StringName = &""      # &"ExtResource" o &"SubResource"
var id: String = ""
static func ext(id: String) -> TscnRef
static func sub(id: String) -> TscnRef

# nucleo/tscn/tscn_array_tipado.gd    Array[ExtResource("4_kunct")]([SubResource("Resource_1")])
class_name TscnArrayTipado
extends RefCounted
var tipo: String = ""            # crudo de dentro de Array[...]: «ExtResource("4_kunct")», «int», «Dictionary»
var elementos: Array = []        # valores de TscnValor (TscnRef, int…)

# nucleo/tscn/tscn_crudo.gd
class_name TscnCrudo
extends RefCounted
var texto: String = ""
```

---

## 3. Modelo de mapa (`nucleo/mapa/`, `nucleo/eventos/evento_doc.gd`)

Dueño: **0E** (fase 0; en la fase 1 lo usan sin cambiarlo). En la fase 3 pasan a **3A**
`cabecera_doc.gd`, a **3B** `conexion_doc.gd` y a **3C** `borde_doc.gd` (y lo de redimensionar
y desplazar de `mapa_doc.gd`, vía INT). `evento_doc.gd` (la base) lo crea 0E y pasa a **2A** en la
fase 2. Usan: 1A, 1B, 1C, 1D, 2A–2D, 3A–3C, 4B–4D, 5C, 6B, 8A, 8C.

### 3.1 `MapaDoc` — `nucleo/mapa/mapa_doc.gd` (fijo)

```gdscript
class_name MapaDoc
extends RefCounted

signal celdas_cambiadas(capa: String, rect: Rect2i)          # capa = ruta (también «Permissions» y las de «Border/…»)
signal eventos_cambiados                                      # alta, baja u orden
signal evento_cambiado(evento: EventoDoc, propiedad: StringName)   # &"casilla" al moverlo
signal cabecera_cambiada(propiedad: StringName)               # nombre de la propiedad de RpgMap (o de PlayerAvatar)
signal conexiones_cambiadas
signal borde_cambiado
signal tamano_cambiado(tamano: Vector2i)
signal sucio_cambiado(sucio: bool)

const TILE := 16                       # = RpgMap.TILE
const PERMISOS := "Permissions"        # = RpgMap.PERMISSIONS_LAYER
const BORDE := "Border"

var ruta_res: String = ""
var proyecto: ProyectoMapas
var doc: TscnDocumento
var error: String = ""
var clase_raiz: StringName = &""       # &"RpgMap" o el class_name / ruta del script que lo extiende
var tamano: Vector2i = Vector2i.ZERO   # RpgMap.map_size (la única verdad del tamaño)
var capas: Array[CapaDoc] = []         # gráficas: TileMapLayer hijas DIRECTAS de la raíz menos Permissions (= RpgMap._collect_layers), en orden
var permisos: CapaDoc                  # o null si la escena no tiene Permissions
var capas_borde: Array[CapaDoc] = []   # las TileMapLayer hijas de «Border» (no son capas del mapa)
var borde: BordeDoc
var eventos: Array[EventoDoc] = []     # ObjectEvent, RpgWarp, RpgCoordEvent… en todo el árbol (= RpgMap._collect_objects), sin el jugador
var jugador: EventoDoc                 # el PlayerAvatar (o null)
var conexiones: Array[ConexionDoc] = []
var cabecera: CabeceraDoc
var tileset_metatiles: LectorTileset   # el de las capas Bottom/Middle/Top si es de metatiles; si no, null

static func abrir(ruta_res: String, proyecto: ProyectoMapas) -> MapaDoc   # nunca null
## Vuelca capas → tile_map_data (solo las cambiadas), eventos → nodos, borde → Border y
## metadata/nova_borde, y guarda con TscnDocumento.guardar. forzar = sobrescribir aunque haya
## cambiado en disco (si no, ERR_BUSY).
func guardar(forzar: bool = false) -> Error
func recargar() -> Error               # vuelve a leer del disco (pierde lo no guardado)
func sucio() -> bool                   # hay cambios sin guardar (lo lleva el Historial; ver 5.2)
func marcar_sucio(sucio: bool) -> void # lo llama el Historial

# Capas
func capa(ruta: String) -> CapaDoc                     # gráfica, Permissions o de Border; o null
func es_de_metatiles() -> bool                          # tileset_metatiles != null
func dentro(c: Vector2i) -> bool                        # 0 <= c < tamano

# Celdas sueltas (sin historial: lo llaman los comandos)
func celda(capa: String, c: Vector2i) -> Vector4i
func poner_celdas(capa: String, celdas: Dictionary) -> void     # {Vector2i: Vector4i}; una señal

# Bloques (modo metatile): metatile en Bottom/Middle/Top según layer_type + permiso
func bloque(c: Vector2i) -> Bloque                      # metatile -1 si las celdas no forman uno conocido
func poner_bloques(bloques: Dictionary, con_permisos: bool) -> void   # {Vector2i: Bloque}
func colision(c: Vector2i) -> int                       # 0/1; fuera del mapa o sin Permissions: 1
func elevacion(c: Vector2i) -> int

# Eventos (los crea/borra 2A con comandos; aquí, la lectura)
func evento_en(c: Vector2i) -> EventoDoc                # el de encima (o null); RpgCoordEvent por su rectángulo
func eventos_en(rect: Rect2i) -> Array[EventoDoc]
func evento_por_ruta(ruta: String) -> EventoDoc
func casilla_libre(c: Vector2i) -> bool                 # dentro, pasable y sin ObjectEvent

# Para las fases 2 y 3 (ver 8.1 y 8.3): anadir_evento, quitar_evento, anadir_conexion,
# quitar_conexion, redimensionar, desplazar. Las firmas están allí.
```

Reglas:
- Pintar no toca el texto: escribe en la `TileMapLayer` viva. El texto se genera en `guardar`.
- Una capa vuelta a su contenido original (deshacer) **conserva su texto original**:
  `CapaDoc.cambiada()` compara celdas, no la marca.
- Lo que no entiende el modelo (nodos propios, `unique_id`, scripts, señales) no se toca.
- `abrir` no carga recursos con `load()` de las rutas del proyecto: las texturas y tilesets salen
  de `ProyectoMapas` (que lee con `Image.load_from_file` y `LectorTileset`).

### 3.2 `CapaDoc` — `nucleo/mapa/capa_doc.gd` (fijo)

```gdscript
class_name CapaDoc
extends RefCounted

const VACIA := Vector4i(-1, -1, -1, -1)

var ruta: String = ""                 # «Middle», «Border/Top», «Permissions»
var nombre: String = ""
var seccion: TscnSeccion
var capa: TileMapLayer                # la viva: la dibuja el lienzo (sin árbol hasta que el lienzo la añade)
var tileset_ruta: String = ""         # ruta_res del TileSet (ext_resource de tile_set)
var tileset: LectorTileset            # o null si no se pudo leer (entonces error en el MapaDoc y la capa no se edita)
var es_permisos: bool = false
var es_borde: bool = false
var instanciada: bool = false         # viene de una escena instanciada: solo lectura

func celda(c: Vector2i) -> Vector4i
func poner(c: Vector2i, v: Vector4i) -> void          # sin señal (la emite MapaDoc)
func usadas() -> Array[Vector2i]
func rect_usado() -> Rect2i
func cambiada() -> bool                                # celdas distintas de las leídas
func datos() -> PackedByteArray                        # tile_map_data de lo actual (formato de Godot)
static func leer_datos(datos: PackedByteArray) -> Dictionary   # {Vector2i: Vector4i}
```

### 3.3 `Bloque` — `nucleo/mapa/bloque.gd` (fijo)

```gdscript
class_name Bloque
extends RefCounted
var metatile: int = -1        # id de pokeemerald, -1 = ninguno
var colision: int = 0         # 0 pasable, 1 bloqueado
var elevacion: int = 3        # 0..15 (fila de Permissions)
static func crear(metatile: int, colision: int = 0, elevacion: int = 3) -> Bloque
func igual(otro: Bloque) -> bool
func copia() -> Bloque
```

### 3.4 `BordeDoc` — `nucleo/mapa/borde_doc.gd` (fijo en 0E; 3C lo amplía)

Lo que se edita va en `metadata/nova_borde` de la raíz; lo que se ve, en el nodo `Border` (sus
`TileMapLayer`). Formato de la metadata:
`{"tam": Vector2i(2, 2), "bloques": [int, ...]}` (ids de metatile fila a fila, tilesets de
metatiles) o `{"tam": Vector2i, "celdas": {"Middle": [Vector4i, ...], ...}}` (atlas por capas).

```gdscript
class_name BordeDoc
extends RefCounted
enum Origen { NINGUNO, METADATA, DEDUCIDO, SIN_PATRON }
var origen: Origen = Origen.NINGUNO
var tam: Vector2i = Vector2i(2, 2)
var bloques: PackedInt32Array = []     # tam.x * tam.y ids, fila a fila (o vacío)
var celdas: Dictionary = {}            # {nombre_capa: Array[Vector4i]} (atlas por capas)
var margen: int = 8                    # casillas que se dibujan alrededor (como el convertidor)

## Lee la metadata o lo deduce de las celdas de Border con el patrón (x & 1) + 2 * (y & 1).
static func leer(mapa: MapaDoc) -> BordeDoc
func bloque_en(c: Vector2i) -> int     # el del patrón para una casilla de fuera
## (3C) Rehace las celdas de las capas de Border sin los lados con conexión (como border_cells).
func regenerar(mapa: MapaDoc) -> void
func a_metadata() -> Dictionary
```

### 3.5 `CabeceraDoc` — `nucleo/mapa/cabecera_doc.gd` (fijo en 0E; 3A añade la interfaz)

Lee y escribe propiedades de la raíz `RpgMap` y dos del `Player` (`PlayerAvatar`). Si una
propiedad no está en la escena, su valor es el **por defecto del script** (`DEFECTOS`; la prueba
lo compara con `RpgMap.new()` y `PlayerAvatar.new()`). Poner el valor por defecto **quita** la
línea, como hace Godot.

```gdscript
class_name CabeceraDoc
extends RefCounted

## Propiedades de RpgMap que edita la cabecera (nombres exactos de addons/nova_rpg/rpg_map.gd).
const PROPIEDADES: Array[StringName] = [
	&"map_name", &"name_icon", &"show_map_name", &"name_popup_scene",          # Lugar
	&"music", &"weather", &"weather_fade_time", &"environment",                  # Ambiente
	&"b2w2_camera", &"camera_settings", &"post_fx", &"post_fx_material",
	&"seasonal", &"season_textures", &"season_encounter_tables",
	&"script_file", &"map_scripts_label", &"encounter_table", &"wild_encounters", # Juego
	&"party_followers", &"start_menu_items", &"sound_effects", &"warm_distance",
	&"layer_priorities", &"rng_seed",
]
## De PlayerAvatar (nodo jugador del mapa).
const PROPIEDADES_JUGADOR: Array[StringName] = [&"map_allows_running", &"map_allows_cycling"]
## Las que son recursos: se leen y escriben como ruta_res (ext_resource).
const RECURSOS: Array[StringName] = [&"name_icon", &"name_popup_scene", &"music",
	&"camera_settings", &"post_fx_material", &"encounter_table"]
const DEFECTOS: Dictionary = {&"map_name": "", &"show_map_name": true, &"weather": 0, &"environment": "ground"}   # … y el resto de PROPIEDADES y PROPIEDADES_JUGADOR, copiados de los scripts

var mapa: MapaDoc

func valor(prop: StringName) -> Variant          # recursos: ruta_res (String) o ""; season_encounter_tables: PackedStringArray de rutas
func poner(prop: StringName, valor: Variant) -> void   # sin historial (CmdPropiedad la llama); emite mapa.cabecera_cambiada
func es_recurso(prop: StringName) -> bool
func metadata() -> Dictionary                    # metadata/* de la raíz menos nova_* (atributos personalizados, 8D)
func poner_metadata(clave: String, valor: Variant) -> void   # null = quitar
```

Valores: `weather` es un `int` de `RpgWeather.Kind` (CLEAR 0 … SUNNY 10); `environment` uno de
`"ground"`, `"cave"`, `"indoor"`; `season_textures` el `Dictionary` tal cual.

### 3.6 `ConexionDoc` — `nucleo/mapa/conexion_doc.gd` (fijo en 0E; 3B lo amplía)

Cada elemento de `RpgMap.connections` (`Array[ExtResource(rpg_map_connection.gd)]([SubResource(...)])`).

```gdscript
class_name ConexionDoc
extends RefCounted
const SUR := 1
const NORTE := 2
const OESTE := 3
const ESTE := 4                      # = RpgMapConnection.Direction
var sub_id: String = ""              # id del sub_resource
var direccion: int = NORTE           # propiedad «direction»
var mapa: String = ""                # «map» (ruta_res .tscn)
var offset: int = 0                  # «offset»
static func opuesta(direccion: int) -> int
func espejo() -> Dictionary          # {"direccion": opuesta, "offset": -offset} para el otro mapa
```

### 3.7 `EventoDoc` (base) — `nucleo/eventos/evento_doc.gd` (fijo en 0E; 2A lo amplía)

```gdscript
class_name EventoDoc
extends RefCounted

var mapa: MapaDoc
var seccion: TscnSeccion
var ruta: String = ""                # ruta del nodo («Objects/Vecina»)
var nombre: String = ""
var clase: StringName = &""          # la del motor de la que deriva: &"ObjectEvent", &"PlayerAvatar", &"RpgWarp", &"RpgCoordEvent" (y &"RpgBgEvent", &"RpgHealLocation" en la fase 5)
var script_ruta: String = ""         # ruta_res del script del nodo (puede ser uno propio que extiende)
var instanciado: bool = false        # nodo de una escena instanciada: solo casilla editable

## Crea el EventoDoc de la subclase que toque (ObjetoDoc, WarpDoc… desde la fase 2; antes, la base).
static func desde_seccion(mapa: MapaDoc, seccion: TscnSeccion, clase: StringName) -> EventoDoc
func casilla() -> Vector2i            # de position
func poner_casilla(c: Vector2i) -> void
func tamano() -> Vector2i             # (1, 1); RpgCoordEvent: size
func valor(prop: StringName) -> Variant      # crudo leído con TscnValor; si no está, el por defecto del campo
func poner(prop: StringName, valor: Variant) -> void   # sin historial; emite mapa.evento_cambiado
func campos() -> Array[CampoEvento]   # base: []; cada subclase da los suyos (2A)
```

---

## 4. Tilesets (`nucleo/tileset/`)

Dueño: **0B** (fase 0); `escritor_tileset.gd` es de **6A**. Usan: 0E, 1A, 1B, 1C, 4D, 6A, 6B,
8A.

### 4.1 `LectorTileset` — `nucleo/tileset/lector_tileset.gd` (fijo)

Sucesor de `TileSetCache`: lee el `.tres` como texto (los `res://` son del proyecto) y entiende
**todas** las fuentes, las animaciones (`animation_columns`, `animation_frame_<n>/duration`…) y
las capas de custom data (`custom_data_layer_<k>/name`, `N:M/0/custom_data_<k> = valor`). Los
TileSet de pokeemerald tienen 4 fuentes (`bottom`, `top`, `anim_bottom`, `anim_top`) y custom data
`behavior`, `metatile`, `layer_type`, `collision`, `elevation`.

```gdscript
class_name LectorTileset
extends RefCounted

var ruta_res: String = ""
var error: String = ""
var fecha_mod: int = 0
var tile_set: TileSet                 # vivo, con sus texturas (Image.load_from_file), para las TileMapLayer del lienzo
var tam_tile: Vector2i = Vector2i(16, 16)
var json: Dictionary = {}             # tileset.json del convertidor (junto a los PNG) si existe; si no, {}

## Con caché por ruta y fecha: dos llamadas sin cambios en disco devuelven el mismo objeto.
static func leer(ruta_res: String, proyecto: ProyectoMapas) -> LectorTileset   # nunca null
static func vaciar_cache() -> void
func cambio_en_disco() -> bool

func fuentes() -> PackedInt32Array                       # ids de fuente
func nombre_fuente(fuente: int) -> String                # «bottom», «top»… (nombre del PNG sin extensión)
func textura(fuente: int) -> Texture2D
func tiles(fuente: int) -> Array[Vector2i]               # coords de atlas que existen
func region(fuente: int, atlas: Vector2i) -> Rect2i      # en píxeles de la textura
func capas_custom_data() -> PackedStringArray            # nombres, en orden de índice
func custom_data(celda: Vector4i, nombre: String) -> Variant    # null si no hay
## {"columnas": int, "separacion": Vector2i, "fotogramas": PackedFloat32Array (duración de cada uno)}
## o {} si no está animado.
func animacion(fuente: int, atlas: Vector2i) -> Dictionary
func es_de_metatiles() -> bool                           # tiene custom data «layer_type»
func catalogo() -> CatalogoMetatiles                     # null si no es de metatiles
```

### 4.2 `CatalogoMetatiles` — `nucleo/tileset/catalogo_metatiles.gd` (fijo)

Id de metatile ↔ celdas. El metatile `N` está en la columna `N % 8`, fila `N / 8` de las fuentes
de abajo y de arriba (o donde diga la custom data `metatile`, que manda). Reparto en capas
(`cells_for_blocks` del convertidor): NORMAL → abajo en `Middle`, arriba en `Top`; COVERED →
abajo en `Bottom`, arriba en `Middle`; SPLIT → abajo en `Bottom`, arriba en `Top`.

```gdscript
class_name CatalogoMetatiles
extends RefCounted

const NORMAL := 0
const COVERED := 1
const SPLIT := 2
const CAPAS: PackedStringArray = ["Bottom", "Middle", "Top"]
const PRIMARIOS := 0x200          # ids < 0x200: tileset primario

var lector: LectorTileset

func ids() -> PackedInt32Array                    # todos, ordenados
func existe(id: int) -> bool
func es_primario(id: int) -> bool
func abajo(id: int) -> Vector4i                   # celda de la fuente de abajo (VACIA si no hay)
func arriba(id: int) -> Vector4i
func tipo_capa(id: int) -> int                    # NORMAL / COVERED / SPLIT
func comportamiento(id: int) -> int               # custom data «behavior» (RpgConst.MB_*)
func colision(id: int) -> int                     # sugerida
func elevacion(id: int) -> int                    # sugerida
func etiqueta(id: int) -> String                  # custom data «label» o tileset.json; "" si no hay
## {"Bottom": Vector4i, "Middle": Vector4i, "Top": Vector4i} (VACIA en la que no se usa).
func celdas(id: int) -> Dictionary
## Al revés: de las celdas de una casilla al id (o -1). Mira la celda de abajo y luego la de arriba.
func id_de(celdas: Dictionary) -> int
func id_de_celda(celda: Vector4i) -> int
```

---

## 5. Historial (`nucleo/historial/`)

Dueño: **0C** (fase 0). En la fase 1, `comandos/cmd_pintar*.gd` pasa a **1C**. Cada comando
nuevo es del paquete de su fase (tabla 9). Usan: todos los que cambian un mapa.

### 5.1 `Comando` — `nucleo/historial/comando.gd` (fijo)

```gdscript
class_name Comando
extends RefCounted

## Para fusionar (como los ID_* de Porymap). 0 = no se fusiona.
enum Id { NINGUNO, PINTAR, MOVER_EVENTOS, PROPIEDAD, CONEXION_MOVER, BORDE }

var id: int = Id.NINGUNO

func hacer(mapa: MapaDoc) -> void          # aplica (sin historial, por las funciones de MapaDoc)
func deshacer(mapa: MapaDoc) -> void       # deja el MapaDoc exactamente como antes de hacer()
func nombre() -> String                    # «Pintar 12 casillas», para la ventana de historial
## El historial llama a ultimo.fusionar(nuevo) si los dos tienen el mismo id != 0 y la fusión está
## abierta. true = «me lo quedo» (ultimo ya incluye lo de nuevo; nuevo ya está hecho).
func fusionar(otro: Comando) -> bool
## Rutas de otros mapas que también cambia (espejo de conexiones). Por defecto, ninguno.
func otros_mapas() -> PackedStringArray
func vacio() -> bool                       # no cambia nada (el historial no lo apila)
```

Regla de oro (la comprueba `test_editor_mapas_historial.gd` con cada comando):
`hacer` + `deshacer` deja `mapa.doc.texto()` tras `guardar` **igual** que antes; `deshacer` +
`hacer` deja lo mismo que el primer `hacer`.

### 5.2 `Historial` — `nucleo/historial/historial.gd` (fijo)

Uno por mapa abierto.

```gdscript
class_name Historial
extends RefCounted

signal cambiado                       # tras ejecutar, deshacer, rehacer, ir_a, marcar_guardado o limpiar

var mapa: MapaDoc
var tope: int = 200                   # entradas máximas; las viejas se descartan (y el guardado deja de alcanzarse)

func _init(mapa: MapaDoc) -> void
func ejecutar(c: Comando) -> void     # c.hacer(mapa) y apila (o fusiona con el último)
func apilar_hecho(c: Comando) -> void # apila uno ya aplicado (vista en vivo); mismas reglas de fusión
func abrir_fusion() -> void           # al pulsar: los siguientes del mismo id se funden en uno
func cerrar_fusion() -> void          # al soltar
func deshacer() -> bool               # false si no había nada
func rehacer() -> bool
func puede_deshacer() -> bool
func puede_rehacer() -> bool
func marcar_guardado() -> void        # el punto actual es el del archivo
func sucio() -> bool                  # el punto actual no es el guardado (llama a mapa.marcar_sucio al cambiar)
func entradas() -> PackedStringArray  # nombres, de la más vieja a la más nueva
func indice() -> int                  # entradas hechas (0 = nada)
func ir_a(indice: int) -> void        # deshace o rehace hasta ahí (K3)
func limpiar() -> void
```

### 5.3 Comandos base (fijos)

```gdscript
# nucleo/historial/comandos/cmd_pintar.gd  (0C crea, 1C mantiene)
class_name CmdPintar
extends Comando                       # id = Id.PINTAR
var cambios: Dictionary = {}          # {ruta_capa: {Vector2i: [antes: Vector4i, despues: Vector4i]}} (Permissions es una capa más)
var etiqueta: String = "Pintar"       # «Pintar», «Rellenar», «Relleno mágico», «Borrar», «Rectángulo»…
## Lee el «antes» del mapa. Las casillas que no cambian no se guardan.
static func desde_mapa(mapa: MapaDoc, ruta_capa: String, celdas: Dictionary, etiqueta: String = "Pintar") -> CmdPintar
func anadir(ruta_capa: String, c: Vector2i, antes: Vector4i, despues: Vector4i) -> void
func casillas() -> int
# fusionar: junta cambios conservando el «antes» más viejo de cada casilla.

# nucleo/historial/comandos/cmd_grupo.gd  (0C)
class_name CmdGrupo
extends Comando                       # varios como uno; deshace en orden inverso
var comandos: Array[Comando] = []
var etiqueta: String = ""
static func de(comandos: Array[Comando], etiqueta: String) -> CmdGrupo
```

`CmdPropiedad` (2A) y los demás: sección 8.

---

## 6. Herramientas y sesión (`nucleo/herramientas/`, `nucleo/sesion_editor.gd`)

Dueño: **1C** (fase 1). `smart_paths.gd` es de **4D**; `herr_evento*.gd` de **2A**;
`herr_desplazar.gd` de **3C**. Usan: 1A, 1B, 1D, 2B, 4D, 8C.

### 6.1 `Herramienta` — `nucleo/herramientas/herramienta.gd` (fijo)

Estrategia: recibe casillas y modificadores, produce comandos (por `sesion.ejecutar` o
`historial.apilar_hecho`) y una vista previa. No sabe nada de la interfaz.

```gdscript
class_name Herramienta
extends RefCounted

signal vista_previa_cambiada

enum Cursor { FLECHA, LAPIZ, CUBO, CUENTAGOTAS, MANO, MOVER, CRUZ, BORRADOR, RECTANGULO }

var sesion: SesionEditor

func id() -> StringName               # &"lapiz", &"puntero", &"cubo", &"cuentagotas", &"mover", &"desplazar", &"rectangulo", &"borrador", &"evento_lapiz"
func nombre() -> String               # «Lápiz»
func atajo() -> Key                   # KEY_N, KEY_P, KEY_B, KEY_E, KEY_M, KEY_S, KEY_R, KEY_D (decisión 4)
func modos() -> Array[int]            # SesionEditor.Modo en los que vale
func pulsar(c: Vector2i, boton: MouseButton, mods: int) -> void
func arrastrar(c: Vector2i, mods: int) -> void
func soltar(c: Vector2i, mods: int) -> void
func mover_cursor(c: Vector2i, mods: int) -> void    # sin botón: actualiza la vista previa
func cancelar() -> void               # Esc o cambiar de herramienta en mitad de un trazo: deshace lo del trazo
## Lo que pinta la superposición. Cada elemento:
##   {"casilla": Vector2i, "capa": String, "celda": Vector4i}   una celda de una capa
##   {"casilla": Vector2i, "metatile": int}                      un metatile entero
##   {"casilla": Vector2i, "color": Color}                       casilla coloreada (borrador, permisos, regla)
func vista_previa() -> Array[Dictionary]
func contorno() -> Rect2i             # rectángulo a recuadrar (selección, rectángulo); Rect2i() = nada
func cursor() -> Cursor
```

- El clic derecho con lápiz o cubo hace de cuentagotas (como Porymap): lo resuelve cada
  herramienta llamando a `sesion.herramienta_por_id(&"cuentagotas")`.
- Un trazo: `pulsar` llama a `sesion.historial().abrir_fusion()`, `soltar` a `cerrar_fusion()`.
- Clases de la fase 1 (1C), todas `extends Herramienta` en `nucleo/herramientas/herr_<id>.gd`:
  `HerrLapiz`, `HerrCubo`, `HerrRectangulo`, `HerrBorrador`, `HerrCuentagotas`, `HerrPuntero`,
  `HerrMover`.

### 6.2 `SeleccionMetatiles` — `nucleo/herramientas/seleccion_metatiles.gd` (fijo)

Lo que se pinta: un rectángulo de bloques (modo metatile), de celdas de una capa (modo capa) o
de permisos.

```gdscript
class_name SeleccionMetatiles
extends RefCounted
enum Tipo { BLOQUES, CELDAS, PERMISOS }
var tipo: Tipo = Tipo.BLOQUES
var tam: Vector2i = Vector2i.ONE
var bloques: Array[Bloque] = []       # BLOQUES: tam.x * tam.y, fila a fila
var con_permisos: bool = false        # BLOQUES: pintar también colisión y elevación (las del bloque)
var capa: String = ""                 # CELDAS: ruta de la capa
var celdas: Array[Vector4i] = []      # CELDAS: tam.x * tam.y
var permiso: Vector2i = Vector2i(0, 3)   # PERMISOS: (colision, elevacion)
static func de_bloque(b: Bloque) -> SeleccionMetatiles
static func de_celda(capa: String, celda: Vector4i) -> SeleccionMetatiles
static func de_permiso(colision: int, elevacion: int) -> SeleccionMetatiles
## Lo que va en la casilla c si el patrón empieza en origen (encaja en la rejilla de su tamaño, B4).
func en(c: Vector2i, origen: Vector2i) -> Variant     # Bloque, Vector4i o Vector2i según tipo
func es_smart_path() -> bool                           # 3×3 de bloques
```

### 6.3 `SesionEditor` — `nucleo/sesion_editor.gd` (fijo; 1C lo crea con todo lo de aquí)

Estado de la pestaña sin `Control`. Una por pestaña.

```gdscript
class_name SesionEditor
extends RefCounted

signal mapa_abierto(ruta: String)
signal mapa_cerrado(ruta: String)
signal mapa_activado(ruta: String)              # cambia el activo (también a "" si no queda ninguno)
signal mapa_sucio_cambiado(ruta: String, sucio: bool)
signal modo_cambiado(modo: int)                 # Modo
signal herramienta_cambiada(id: StringName)
signal seleccion_cambiada(seleccion: SeleccionMetatiles)
signal eventos_elegidos_cambiados(eventos: Array[EventoDoc])
signal cursor_movido(casilla: Vector2i, valida: bool)
signal opcion_cambiada(clave: StringName, valor: Variant)
signal estado(texto: String, tipo: int)         # TipoEstado
signal historial_cambiado(ruta: String)

enum Modo { MAPA, COLISION, EVENTOS, CABECERA, CONEXIONES, ENCUENTROS, TILESET, REGION }
enum TipoEstado { INFO, EXITO, AVISO, ERROR }

## Claves de opciones y su valor inicial (la interfaz las guarda en user://settings.cfg,
## sección «editor_mapas»).
const OPCIONES: Dictionary = {
	&"rejilla": true, &"borde": true, &"vecinos": true, &"smart_paths": false,
	&"eventos_en_mapa": false, &"cursor": true, &"vista_jugador": false,
	&"opacidad_colision": 0.5, &"pintar_colision_sugerida": true, &"capa_activa": "",
	&"foco_capa": false,
}

var proyecto: ProyectoMapas
var abiertos: Dictionary = {}          # {ruta_res: MapaDoc}
var historiales: Dictionary = {}       # {ruta_res: Historial}
var mapa: MapaDoc                      # el activo, o null
var modo: int = Modo.MAPA
var herramienta: Herramienta
var seleccion: SeleccionMetatiles
var eventos_elegidos: Array[EventoDoc] = []
var navegacion: Navegacion             # null hasta la fase 4 (4B)
var cursor: Vector2i = Vector2i.ZERO
var cursor_valido: bool = false

func _init(proyecto: ProyectoMapas) -> void

# Mapas
func abrir_mapa(ruta_res: String) -> Error            # abre (o reutiliza) y lo activa; ERR_* + estado()
func activar(ruta_res: String) -> void
func cerrar_mapa(ruta_res: String, descartar: bool = false) -> Error   # ERR_BUSY si está sucio y no se descarta
func guardar(ruta_res: String = "", forzar: bool = false) -> Error     # "" = el activo
func guardar_todo() -> Error                          # el primer error que haya (sigue con los demás)
func sucios() -> PackedStringArray
func historial(ruta_res: String = "") -> Historial    # "" = el del activo

# Edición
func ejecutar(c: Comando) -> void                     # en el historial del activo (y en los de c.otros_mapas())
func deshacer() -> void
func rehacer() -> void

# Modo, herramienta, selección, eventos, cursor, opciones
func poner_modo(m: int) -> void
func registrar_herramienta(h: Herramienta) -> void    # pone h.sesion = self
func herramienta_por_id(id: StringName) -> Herramienta
func herramientas() -> Array[Herramienta]
func poner_herramienta(id: StringName) -> void
func poner_seleccion(s: SeleccionMetatiles) -> void
func elegir_eventos(eventos: Array[EventoDoc]) -> void
func mover_cursor(c: Vector2i) -> void                # emite cursor_movido(c, mapa.dentro(c))
func opcion(clave: StringName) -> Variant
func poner_opcion(clave: StringName, valor: Variant) -> void
func avisar(texto: String, tipo: int = TipoEstado.INFO) -> void   # emite estado
```

La pestaña (`EditorMapas`, 1D) crea la sesión, registra las herramientas y conecta la interfaz.
`EditorMapas` no tiene API pública para otros paquetes salvo `var sesion: SesionEditor`.

Públicos añadidos por 1C (fijos desde la versión 2): `registrar_herramientas_base()` (las 7 de la
fase 1 y el lápiz), `herramienta_por_atajo(tecla) -> Herramienta`, `pulsar_atajo(tecla, mods) -> bool`,
`seleccion_activa() -> SeleccionMetatiles` (la de permisos en Colisión, la de pintura en Mapa) y
`liberar()` (rompe el ciclo sesión ↔ herramientas; la pestaña la llama al liberarse o al cambiar de
proyecto). `navegacion` va como `RefCounted` hasta que 4B cree `Navegacion`. En `Herramienta`:
`en_trazo()`, `vale_en(modo)` y `color_permiso(colision, elevacion)` (estática).

Rejilla de trabajo (INT, versión 2): en modo capa, la herramienta trabaja en la rejilla de la capa
(la de la selección de celdas o la capa activa): en una capa de 8 px (`Buildings` de `map_test`) las
casillas que recibe son celdas de 8 px y el límite del mapa es `tamano * 16 / 8`
(`Herramienta._tam_rejilla()`, `_dentro(c)`), igual que `LienzoMapa.tam_rejilla()`. Los bloques
`-1` de una selección (huecos de la paleta, casillas sin metatile conocido del cuentagotas) no se
pintan; el borrador sí vacía con `Bloque.crear(-1)`.

### 6.4 `LienzoMapa` — `ui/lienzo/lienzo_mapa.gd` (fijo; 1A)

`Control` con `clip_contents` (no un `SubViewportContainer`: ver el diseño, 3.5) que dibuja las
`TileMapLayer` reales del `MapaDoc` bajo un `Node2D` (zoom = escala, desplazamiento = posición) y
una superposición de pantalla (rejilla, cursor, vista previa, contorno, números). Va dentro de un
`PanelHundido` (no pinta fondo). Las capas son del `MapaDoc`: las mete en su árbol y las saca al
cambiar de mapa o al liberarse (nunca las libera).

```gdscript
class_name LienzoMapa
extends Control

signal vista_cambiada(zoom: float, desplazamiento: Vector2)

var vista                              # controles_vista.gd: zoom, desplazamiento, mundo_a_pantalla, pantalla_a_mundo
var sesion: SesionEditor               # la pone conectar_sesion (null = opciones locales)
var mapa: MapaDoc
var ver_colision: bool                 # superposiciones de datos propias del lienzo
var ver_elevacion: bool
var ver_comportamientos: bool
var atajos_propios: bool = true        # false = la pestaña reparte los atajos y llama a manejar_atajo

func conectar_sesion(s: SesionEditor) -> void   # escucha mapa_activado, modo, herramienta, selección, cursor y opciones
func mostrar_mapa(m: MapaDoc) -> void           # null = nada; recuerda el zoom de cada mapa; la primera vez ajusta
func zoom() -> float                            # 1.0 = 100 %
func poner_zoom(z: float, punto: Vector2 = Vector2(-1, -1)) -> void
func acercar(punto := Vector2(-1, -1)) -> void
func alejar(punto := Vector2(-1, -1)) -> void
func zoom_100() -> void
func ajustar() -> void                          # el mapa entero a la vista
func desplazar(delta: Vector2) -> void
func centrar_en(c: Vector2i) -> void
func pixel_a_casilla(p: Vector2) -> Vector2i    # casillas de 16 px
func casilla_a_pixel(c: Vector2i) -> Vector2
func pixel_a_celda(p: Vector2, ruta_capa: String) -> Vector2i   # en la rejilla de esa capa (8 px en Buildings)
func rect_casillas_visible() -> Rect2i
func tam_rejilla() -> Vector2i                  # la de la opción «capa_activa» (8 o 16 px)
func poner_capa_visible(ruta: String, visible_: bool) -> void
func capa_visible(ruta: String) -> bool
func opcion(clave: StringName) -> Variant       # la de la sesión, o la local sin sesión
func poner_opcion(clave: StringName, valor: Variant) -> void
func manejar_atajo(ev: InputEvent) -> bool      # Ctrl++/−/0/9, Ctrl+G, C, Esc (cancela el trazo)
func vista_previa_actual() -> Array
func contorno_actual() -> Rect2i
func cursor_visible() -> bool
func rect_cursor() -> Rect2i                    # con el lápiz, del tamaño de la selección
func comportamiento_en(c: Vector2i) -> int      # custom data «behavior» (RpgConst.MB_*)
func estadisticas() -> Dictionary               # para la prueba de rendimiento
static func color_elevacion(e: int) -> Color
static func color_comportamiento(b: int) -> Color
```

Ratón: rueda = zoom en el puntero (Mayús: horizontal); botón central, Espacio + arrastrar o la
herramienta Mover = desplazar; botones izquierdo y derecho a la herramienta (`pulsar` / `arrastrar`
/ `soltar` en la rejilla de `tam_rejilla()`) y cada casilla nueva a `SesionEditor.mover_cursor` y
`Herramienta.mover_cursor`. Uso (`EditorMapas._montar`):
`var l := LienzoMapa.new(); l.atajos_propios = false; zona_lienzo.add_child(l); l.conectar_sesion(sesion)`.

### 6.5 `PaletaMetatiles` — `ui/paleta/paleta_metatiles.gd` (fijo; 1B)

Columna derecha de la pestaña Mapa: tileset y selección actual con vista previa; pestaña
«Metatiles» (metatiles compuestos con primario / secundario, o el atlas de una capa en modo capa,
con selector de capa y de fuente, buscador, zoom e «Pintar colisión sugerida») y pestaña
«Colisión» (selector de permisos, colisión y elevación, opacidad). Lo elegido va a
`SesionEditor.poner_seleccion`; la capa elegida es la opción «capa_activa» ("" = metatiles);
cambiar de pestaña cambia el modo (MAPA / COLISION) y al revés.

```gdscript
class_name PaletaMetatiles
extends VBoxContainer

signal elemento_senalado(texto: String)          # lo que hay bajo el ratón ("" al salir)

var sesion: SesionEditor
var mapa: MapaDoc
var rejilla                                      # rejilla_paleta.gd (pública para las pruebas)

func conectar(s: SesionEditor) -> void           # null = desengancha
func mostrar_mapa(m: MapaDoc) -> void            # lo llama ella misma con mapa_activado
func mostrar_capa(ruta: String, elegir: bool = true) -> void   # "" = metatiles; pone «capa_activa»
func seleccionar_rect(r: Rect2i) -> void         # como si se arrastrara en la rejilla
func seleccionar_id(id: int) -> bool             # un metatile por id (modo metatile)
func buscar(texto: String) -> PackedInt32Array   # id («0x61») o etiqueta / comportamiento («TALL_GRASS»)
func zoom() -> float
func poner_zoom(z: float) -> void
func ir_a_pestana(i: int) -> void                # 0 Metatiles, 1 Colisión
func ir_a(p: Vector2i) -> void
func texto_metatile(id: int) -> String
static func nombre_comportamiento(mb: int) -> String
```

Uso: `var p := PaletaMetatiles.new(); columna_derecha.add_child(p); p.conectar(sesion)`.

---

## 7. Proyecto (`nucleo/proyecto/`)

Dueño: **0D** (fase 0) y **4B** (fase 4). Usan: 0E, 1D, 2A (destinos de warp), 2C, 3B, 4A, 4B,
4C, 5C, 6B, 7B, 8A, 8C.

### 7.1 `ProyectoMapas` — `nucleo/proyecto/proyecto_mapas.gd` (fijo)

```gdscript
class_name ProyectoMapas
extends RefCounted

signal mapas_cambiados                 # tras descubrir(), crear, duplicar, borrar o mover de grupo
signal indice_cambiado

## Carpetas que no se recorren al descubrir.
const EXCLUIDAS: PackedStringArray = [".godot", "addons", ".sandbox", ".git", ".import"]
const RUTA_INDICE := "res://data/mapas/indice.json"

var raiz_abs: String = ""              # carpeta del proyecto (la de project.godot)
var error: String = ""
var indice: IndiceMapas
var clases: ClasesProyecto
var mapas: Array[EntradaMapa] = []     # tras descubrir()

static func abrir(raiz_abs: String) -> ProyectoMapas   # lee el índice y descubre; nunca null

func a_abs(ruta_res: String) -> String
func a_res(ruta_abs: String) -> String                 # "" si está fuera del proyecto
func existe(ruta_res: String) -> bool
func leer_texto(ruta_res: String) -> String            # "" si no existe
func textura(ruta_res: String) -> Texture2D            # Image.load_from_file, con caché por fecha; null si no hay
func tileset(ruta_res: String) -> LectorTileset        # = LectorTileset.leer(ruta_res, self)

## Recorre el proyecto y toma cada .tscn cuya raíz tenga un script que sea RpgMap o lo extienda
## (cadena de extends con ClasesProyecto). Rápido: TscnDocumento.leer_raiz, caché por fecha.
func descubrir() -> void
func entrada(ruta_res: String) -> EntradaMapa          # o null
func es_mapa(ruta_res: String) -> bool

# Listas para desplegables
func tilesets() -> PackedStringArray                   # ruta_res de los .tres con [gd_resource type="TileSet"]
func scripts_pks() -> PackedStringArray                # ruta_res de los .pks
func tablas_encuentros() -> PackedStringArray          # .tres de EncounterTable (data/encounters/)
func secciones_disponibles() -> PackedStringArray      # location_name de data/locations/*.tres
func pistas_musica() -> PackedStringArray              # .tres de RpgMusicTrack (data/music/)
func graficos_personajes() -> PackedStringArray        # .tres de RpgObjectGraphics (data/characters/)

## Migración (una vez): lee data/maps/*.tres (map_entity: map_name, group, location, layout) y
## data/layouts/*.tres (layout_entity: scene_path) y propone grupo y sección en el índice para
## los mapas que aún no están. No borra nada. Devuelve cuántos mapas colocó.
func migrar_entidades_antiguas() -> int
```

```gdscript
# nucleo/proyecto/entrada_mapa.gd
class_name EntradaMapa
extends RefCounted
enum Estado { SIN_CARGAR, CARGADO, ABIERTO, SIN_GUARDAR, ERROR }   # iconos A9 (lo actualiza la sesión)
var ruta_res: String = ""
var nombre: String = ""               # nombre del nodo raíz
var archivo: String = ""              # «emerald_town»
var clase_raiz: StringName = &""      # &"RpgMap" o el class_name del script propio («» si es una ruta sin class_name)
var script_raiz: String = ""          # ruta_res
var grupo: String = ""                # «» = «Sin grupo»
var seccion: String = ""              # id de location («» = ninguna)
var estado: Estado = Estado.SIN_CARGAR
var error: String = ""
var fecha_mod: int = 0
```

### 7.2 `IndiceMapas` — `nucleo/proyecto/indice_mapas.gd` (fijo)

`res://data/mapas/indice.json` del proyecto (decisión 3). Formato, versión 1:

```json
{
  "version": 1,
  "grupos": [
    {"nombre": "Pueblos", "mapas": ["res://scenes/maps/map_test.tscn", "res://scenes/maps/emerald_town.tscn"]},
    {"nombre": "Interiores", "mapas": ["res://scenes/maps/pokecenter.tscn"]}
  ],
  "secciones": {"res://scenes/maps/map_test.tscn": "PUEBLO_PRUEBA"}
}
```

- Sin la clave `generados` del borrador del diseño: por la decisión 6 no hay escenas de solo
  lectura (si aparece, se conserva y se ignora).
- Las claves desconocidas se conservan al reescribir. Se escribe con `JSON.stringify(datos, "\t")`
  y un salto de línea final, con las claves en el orden de arriba (para que git mezcle bien).
- Un mapa está como mucho en un grupo. El orden de `mapas` es el de la lista.

```gdscript
class_name IndiceMapas
extends RefCounted
signal cambiado
var ruta_abs: String = ""
var error: String = ""
var version: int = 1
var grupos: Array[Dictionary] = []    # [{"nombre": String, "mapas": PackedStringArray}]
var secciones: Dictionary = {}        # {ruta_res: id de location}
static func leer(ruta_abs: String) -> IndiceMapas   # si no existe: vacío, sin error
func guardar() -> Error                             # .tmp + renombrar; crea data/mapas/
func nombres_grupos() -> PackedStringArray
func grupo_de(ruta_res: String) -> String           # «» = sin grupo
func mapas_de(grupo: String) -> PackedStringArray
func crear_grupo(nombre: String, posicion: int = -1) -> Error      # ERR_ALREADY_EXISTS
func renombrar_grupo(nombre: String, nuevo: String) -> Error
func borrar_grupo(nombre: String) -> Error          # solo si está vacío (si no, ERR_BUSY)
func mover_grupo(nombre: String, posicion: int) -> void
func poner_en_grupo(ruta_res: String, grupo: String, posicion: int = -1) -> void   # «» = sacarlo
func seccion_de(ruta_res: String) -> String
func poner_seccion(ruta_res: String, seccion: String) -> void      # «» = quitar
func renombrar_mapa(ruta_res: String, nueva: String) -> void       # cambia la ruta en grupos y secciones
func quitar_mapa(ruta_res: String) -> void
```

### 7.3 `ClasesProyecto` — `nucleo/proyecto/clases_proyecto.gd` (fijo)

La cadena de `extends` de los `.gd` del proyecto (por ruta o por `class_name`), con caché por
fecha. Sirve para saber si una raíz es un mapa y si un nodo con script propio es un `ObjectEvent`.

```gdscript
class_name ClasesProyecto
extends RefCounted
## Clases del motor que el editor reconoce, de la más concreta a la más general.
const DEL_MOTOR: Array[StringName] = [&"PlayerAvatar", &"ObjectEvent", &"RpgWarp", &"RpgCoordEvent",
	&"RpgBgEvent", &"RpgHealLocation", &"RpgMap"]
var proyecto: ProyectoMapas
func _init(proyecto: ProyectoMapas) -> void
func class_name_de(ruta_script: String) -> StringName       # el class_name del archivo o &""
func padre_de(ruta_script: String) -> String                # ruta_res del script del que extiende, o "" si extiende una clase nativa
## La primera de DEL_MOTOR en la cadena de extends (también por la ruta de addons/nova_rpg/…), o &"".
func clase_motor(ruta_script: String) -> StringName
func extiende(ruta_script: String, clase: StringName) -> bool
func vaciar_cache() -> void
```

### 7.4 `EscenasProtegidas` — `nucleo/proyecto/escenas_protegidas.gd` (fijo)

Decisión 6: las escenas que hoy generan las herramientas de `tools/` pasan a hechas a mano y se
editan solo en Nova. **Las herramientas pueden crear escenas nuevas, pero nunca reescriben una
`.tscn` que ya exista.** No hay modo «solo lectura» en el editor.

```gdscript
class_name EscenasProtegidas
extends RefCounted
static func puede_escribir(ruta_abs: String) -> bool               # false si es una .tscn que ya existe
## Escribe solo si no existe (a .tmp y renombra). ERR_ALREADY_EXISTS si existe (no toca nada).
static func escribir_nueva(ruta_abs: String, texto: String) -> Error
```

Lo implementa 0D también en las herramientas (solo estas líneas; lo demás de `tools/` no se toca):
- `tools/rpg/build_town_maps.gd` y `tools/rpg/build_map_test.gd`, en `_copy_files`: las `.tscn`
  que ya existan en `_templates/project_base/` no se copian (se avisa con `print`); los `.tres`
  se siguen copiando.
- `tools/emerald/convert_emerald_tileset.py`: función nueva
  `escribir_escena_nueva(project, res_path, text) -> str | None` (devuelve `None` e imprime
  «ya existe, no se reescribe» si existe). `convert_layout`, `convert_map` y
  `tools/emerald/build_emerald_town.py` la usan para las escenas; `write_text` sigue para lo demás.
- Prueba: sección en `test_editor_mapas_modelo_proyecto.gd` (llama a `EscenasProtegidas` y, con
  `OS.execute("timeout", ["60", "python3", "-c", ...])`, a `escribir_escena_nueva` sobre el
  proyecto temporal) y un caso en `tools/emerald/test_convert_emerald_tileset.py`.

---

## 8. Interfaces de fases posteriores

Provisionales: nombres, archivos y dueños fijos; INT cierra los detalles al lanzar la fase.

### 8.1 Eventos (fase 2: 2A; tipos nuevos en la fase 5: 5C)

```gdscript
# nucleo/eventos/campo_evento.gd (2A): un campo para el inspector (2B)
class_name CampoEvento
extends RefCounted
enum Tipo { ENTERO, REAL, BOOL, TEXTO, TEXTO_LARGO, NOMBRE, CASILLA, TAMANO, ENUM, RECURSO, ETIQUETA_PKS, MAPA, WARP_DESTINO, FLAG, VAR }
var prop: StringName                  # propiedad exacta del nodo
var etiqueta: String                  # «Movimiento»
var tipo: Tipo
var defecto: Variant
var ayuda: String = ""
var opciones: PackedStringArray = []  # ENUM: nombres (índice = valor) o «Nombre:valor»
var tipo_recurso: String = ""         # RECURSO: «RpgObjectGraphics», «Texture2D», «AudioStream»
var minimo: int = 0
var maximo: int = 0
```

Subclases de `EventoDoc` (`nucleo/eventos/`), con sus campos = propiedades exactas del motor:

| Clase (archivo) | Nodo del motor | Campos |
|---|---|---|
| `ObjetoDoc` (`objeto_doc.gd`, 2A) | `ObjectEvent` | `graphics` (recurso `RpgObjectGraphics`), `movement_type` (enum `ObjectEvent.MOVEMENT_TYPE_HINT`), `range_x`, `range_y` (0–15), `elevation` (0–15, def. 3), `trainer_type` (0 ninguno, 1 normal, 3 enterrado), `trainer_range`, `message` (texto largo), `local_id`, `script_label`, `event_flag` |
| `JugadorDoc` (`jugador_doc.gd`, 2A) | `PlayerAvatar` | casilla, `map_allows_running`, `map_allows_cycling` (estos dos los enseña la cabecera) |
| `WarpDoc` (`warp_doc.gd`, 2A) | `RpgWarp` | `id` (StringName, def. `&"door"`), `kind` (DOOR 0, ARROW 1, STEP 2, NONE 3), `target_map`, `target_warp`, `enter_direction` (def. 2), `exit_direction` (def. 1), `door_frames`, `door_column`, `door_size`, `door_offset`, `door_frame_ticks`, `sound_open`, `sound_close`, `fade_time` |
| `DisparadorDoc` (`disparador_doc.gd`, 2A) | `RpgCoordEvent` | `script_label`, `size` (Vector2i, def. 1×1), `trigger_var`, `trigger_value`, `done_flag` (y `weather` en la fase 5) |
| `CartelDoc` (`cartel_doc.gd`, 5C) | `RpgBgEvent` (5B) | provisional: `script_label`, `message`, `player_facing`… (los cierra 5B) |
| `OcultoDoc` (`oculto_doc.gd`, 5C) | `RpgBgEvent` (5B) | provisional: `item`, `quantity`, `flag` |
| `CuracionDoc` (`curacion_doc.gd`, 5C) | `RpgHealLocation` (5B) | provisional: `heal_id`, mapa y casilla de reaparición |

Añadidos a `MapaDoc` (2A, vía INT en `mapa_doc.gd`):

```gdscript
func anadir_evento(clase: StringName, nombre: String, padre: String, c: Vector2i, props: Array = []) -> EventoDoc   # padre «Objects», «Warps» o «Eventos» (lo crea si falta)
func quitar_evento(e: EventoDoc) -> String           # devuelve el bloque_nodo para deshacer
func reinsertar_evento(bloque: String, padre: String, antes_de: String) -> EventoDoc
func nombre_libre(base: String, padre: String) -> String
```

Comandos (2A, `nucleo/historial/comandos/`): `CmdEventoCrear`, `CmdEventoBorrar`,
`CmdEventoDuplicar`, `CmdEventoPegar` (guardan el `bloque_nodo` y su sitio), `CmdEventoMover`
(eventos y delta; `id = MOVER_EVENTOS`, se funde al arrastrar), y:

```gdscript
# cmd_propiedad.gd (2A): todo lo del inspector se deshace (también cabecera y conexiones)
class_name CmdPropiedad
extends Comando                       # id = Id.PROPIEDAD; se funde si mismo objetivo y prop
var objetivo: Object                  # EventoDoc, CabeceraDoc o ConexionDoc
var prop: StringName
var antes: Variant
var despues: Variant
static func de(objetivo: Object, prop: StringName, valor: Variant) -> CmdPropiedad
```

Herramientas (2A): `HerrEventoLapiz` (`herr_evento_lapiz.gd`); el puntero en modo EVENTOS elige y
arrastra (`HerrPuntero` de 1C llama a la sesión; 2A le da `CmdEventoMover`).

Scripts (2C), `nucleo/pks_etiquetas.gd`:

```gdscript
class_name PksEtiquetas
extends RefCounted
var error: String = ""
static func de_mapa(mapa: MapaDoc) -> PksEtiquetas          # compila mapa.cabecera.valor(&"script_file") con PksProgram.from_source
func etiquetas() -> PackedStringArray                        # PksProgram.labels.keys(), ordenadas
func linea_de(etiqueta: String) -> int                       # -1 si no está
func existe(etiqueta: String) -> bool                        # también «res://x.pks:Etiqueta»
## Añade el esqueleto (script <Mapa>_EventScript_<Nodo> { lock faceplayer msgbox("...") release end })
## y crea el .pks y script_file si faltan. Devuelve la etiqueta.
func nuevo_script(mapa: MapaDoc, nodo: String, texto: String) -> String
```

Probar desde aquí (2D): `PlayTool.jugar_mapa(ruta_res: String, casilla: Vector2i, direccion: int = 1) -> Error`
en `main/Tool/play/play_tool.gd`; argumento de usuario `--nova-inicio=<ruta_res>@<x>,<y>,<dir>`;
clase del motor `RpgInicioDepuracion` (`addons/nova_rpg/rpg_inicio_depuracion.gd`):
`static func leer() -> Dictionary` (`{"ruta": String, "casilla": Vector2i, "direccion": int}` o
`{}`) y `static func aplicar(mapa: RpgMap) -> bool`, llamado en `RpgMap._finish_setup`.

### 8.2 Cabecera (fase 3: 3A)

Usa `CabeceraDoc` (3.5) y `CmdPropiedad`. La sección (location) se guarda en el índice
(`IndiceMapas.poner_seccion`) y propone `map_name`. Sin clases compartidas nuevas.

### 8.3 Conexiones, borde y tamaño (fase 3: 3B, 3C)

```gdscript
# MapaDoc (3B vía INT)
func anadir_conexion(direccion: int, mapa_ruta: String, offset: int) -> ConexionDoc
func quitar_conexion(c: ConexionDoc) -> int                 # índice que tenía (para deshacer)
func insertar_conexion(c: ConexionDoc, indice: int) -> void
# MapaDoc (3C vía INT)
## Cambia map_size; origen = dónde queda la casilla (0,0) antigua. Mueve celdas, eventos y borra lo de fuera.
func redimensionar(tamano: Vector2i, origen: Vector2i) -> void
func desplazar(delta: Vector2i) -> void                      # metatiles con vuelta (B10)
```

Comandos: `CmdConexionAnadir`, `CmdConexionQuitar`, `CmdConexionMover` (`id = CONEXION_MOVER`),
`CmdConexionDireccion`, `CmdConexionMapa` (3B; con espejo, `otros_mapas()` devuelve el otro y el
comando lleva también su cambio); `CmdBorde` (`id = BORDE`), `CmdRedimensionar`, `CmdDesplazar`
(3C). Herramienta `HerrDesplazar` (3C, atajo S).

### 8.4 Encuentros (fase 4: 4A)

```gdscript
# nucleo/encuentros/encuentros_doc.gd (4A; carpeta nueva respecto al diseño)
## Una EncounterTable (.tres) leída y escrita con TscnDocumento (gd_resource).
class_name EncuentrosDoc
extends RefCounted
signal cambiado(tipo: String)
const TIPOS: PackedStringArray = ["grass", "dark_grass", "shaking_grass", "surf", "rippling_surf", "fishing", "rippling_fishing"]   # = EncounterTable.TYPES
var ruta_res: String = ""
var error: String = ""
var title: String = ""
var source: String = ""
static func abrir(ruta_res: String, proyecto: ProyectoMapas) -> EncuentrosDoc
static func crear(ruta_res: String, proyecto: ProyectoMapas) -> EncuentrosDoc   # ERR_ALREADY_EXISTS en error si existe
func huecos(tipo: String) -> Array[Dictionary]       # [{"species": String, "min": int, "max": int}]
func poner_hueco(tipo: String, i: int, hueco: Dictionary) -> void
func activar(tipo: String, n_huecos: int) -> void   # 12 (hierba) o 5 (agua, pesca): EncounterTable.odds_for
func quitar(tipo: String) -> void
func tasa(tipo: String) -> int                       # rates[tipo]
func poner_tasa(tipo: String, tasa: int) -> void
static func probabilidades(tipo: String) -> Array[int]   # EncounterTable.ODDS_12 / ODDS_SURF / ODDS_FISHING
func guardar() -> Error
```

Las tablas del mapa: `CabeceraDoc` `encounter_table` y `season_encounter_tables` (una por
estación, orden `RpgSeason.Season`: SPRING, SUMMER, AUTUMN, WINTER). Buscar especie en todos los
mapas: `func buscar_especie(proyecto: ProyectoMapas, especie: String) -> Array[Dictionary]`
(estática en `EncuentrosDoc`; `[{"mapa", "tabla", "tipo", "hueco", "min", "max"}]`).

### 8.5 Proyecto y lista (fase 4: 4B)

```gdscript
# ProyectoMapas (4B)
## opciones: {"nombre": String, "carpeta": String (res://), "grupo": String, "seccion": String,
##   "tileset": String, "tamano": Vector2i, "borde": Array[int], "con_pks": bool, "con_jugador": bool}
func crear_mapa(opciones: Dictionary) -> String      # ruta_res o «» (error); usa EscenasProtegidas.escribir_nueva
func duplicar_mapa(ruta_res: String, nombre: String) -> String
func borrar_mapa(ruta_res: String) -> Error          # al papelera del sistema (OS.move_to_trash) y fuera del índice
func renombrar_mapa(ruta_res: String, nombre: String) -> Error   # actualiza target_map y connections de los demás mapas

# nucleo/navegacion.gd (4B)
class_name Navegacion
extends RefCounted
signal cambiado
func visitar(ruta_res: String) -> void
func atras() -> String                # «» si no hay
func adelante() -> String
func puede_atras() -> bool
func puede_adelante() -> bool
```

### 8.6 Validador (fase 4: 4C)

```gdscript
# nucleo/problema.gd
class_name Problema
extends RefCounted
enum Gravedad { AVISO, ERROR }
var gravedad: Gravedad
var codigo: StringName                # &"warp_sin_destino", &"warp_destino_inexistente", &"conexion_sin_vuelta",
                                      # &"conexion_offset_distinto", &"etiqueta_inexistente", &"local_id_repetido",
                                      # &"evento_bloqueado", &"evento_fuera", &"puerta_sin_metatile", &"tamano_permisos"
var mensaje: String
var mapa: String                      # ruta_res
var casilla: Vector2i = Vector2i(-1, -1)
var evento: String = ""               # ruta del nodo, si va con uno

# nucleo/validador_mapas.gd
class_name ValidadorMapas
extends RefCounted
static func validar_mapa(mapa: MapaDoc) -> Array[Problema]
static func validar_proyecto(proyecto: ProyectoMapas) -> Array[Problema]   # abre lo que haga falta solo para leer
```

### 8.7 Pintura avanzada (fase 4: 4D)

```gdscript
# nucleo/herramientas/smart_paths.gd
class_name SmartPaths
extends RefCounted
## Índice 0..8 de la selección 3×3 para la casilla c según sus 8 vecinas (smartPathTable de Porymap).
static func pieza(mapa: MapaDoc, c: Vector2i, centro: Bloque, vecinas_iguales: Callable) -> int
static func pintar(mapa: MapaDoc, sel: SeleccionMetatiles, casillas: Array[Vector2i]) -> Dictionary   # {Vector2i: Bloque}

# nucleo/prefabs.gd  (data/mapas/prefabs.json: {"version": 1, "prefabs": [{"nombre", "tileset", "tam", "bloques"|"celdas", "activas"}]})
class_name Prefabs
extends RefCounted
signal cambiado
var error: String = ""
static func leer(proyecto: ProyectoMapas) -> Prefabs
func de_tileset(ruta_tileset: String) -> Array[Dictionary]
func crear(nombre: String, sel: SeleccionMetatiles, activas: Array[bool], tileset: String) -> Error
func borrar(nombre: String, tileset: String) -> Error
func seleccion(prefab: Dictionary) -> SeleccionMetatiles
func guardar() -> Error
```

La regla y la vista del jugador son de la superposición (`ui/lienzo/superposicion.gd`, cedida a
4D); la vista del jugador sale de `camera_settings` (`RpgCameraSettings`) del mapa.

### 8.8 Tileset (fase 6: 6A, 6B)

```gdscript
# nucleo/tileset/escritor_tileset.gd (6A): escribe el .tres a mano (como TilesetImporter), con TscnDocumento
class_name EscritorTileset
extends RefCounted
var error: String = ""
static func de(lector: LectorTileset) -> EscritorTileset
func poner_custom_data(celda: Vector4i, nombre: String, valor: Variant) -> void   # crea la capa de custom data si falta
func poner_etiqueta(id_metatile: int, etiqueta: String) -> void                   # custom data «label»
func guardar() -> Error
# Usos (6B, en ProyectoMapas vía INT):
# func usos_metatiles(ruta_tileset: String) -> Dictionary   # {id: int → veces en todos los mapas}
```

Variantes por estación: `RpgSeason.texture_for(base, estacion, extra)` y
`RpgSeason.tileset_for(base, estacion, extra)` del motor; `extra` = `RpgMap.season_textures`.

### 8.9 Región (fase 7: 7A, 7B)

```gdscript
# addons/nova_rpg/region/rpg_region_map.gd (7A)  →  data/region_maps/*.tres
class_name RpgRegionMap
extends Resource
@export var nombre: String = ""                 # provisional (7A puede ponerlo en inglés como el resto del motor)
@export var fondo: Texture2D
@export var tam_casilla: Vector2i = Vector2i(8, 8)
@export var tam: Vector2i = Vector2i(28, 15)
@export var secciones: PackedStringArray = []   # tam.x * tam.y ids de location_entity («» = nada)
@export var entradas: Dictionary = {}           # {id_location: Rect2i}
```

El editor (7B, `ui/region/editor_region.gd`) lo lee y escribe con `TscnDocumento` (gd_resource) y
su propio comando; integra la pestaña Regions actual (`main/Tool/region/`).

### 8.10 Extras y plugins (fase 8: 8A–8D)

```gdscript
# nucleo/exportar_imagen.gd (8A)
class_name ExportarImagen
extends RefCounted
## opciones: {"eventos": bool, "conexiones": PackedStringArray (lados), "rejilla": bool,
##   "colision": bool, "borde": bool, "escala": int}
static func mapa(mapa: MapaDoc, opciones: Dictionary) -> Image
static func mundo(proyecto: ProyectoMapas, inicio: String, opciones: Dictionary) -> Image   # cosida por conexiones
static func timelapse(historial: Historial, opciones: Dictionary) -> Array[Image]

# nucleo/plugins/editor_mapas_api.gd (8C): lo único que ven los plugins (res://nova_plugins/*.gd del proyecto)
class_name EditorMapasAPI
extends RefCounted
signal al_abrir_proyecto
signal al_abrir_mapa(ruta: String)
signal al_cambiar_bloque(casilla: Vector2i, antes: Bloque, despues: Bloque)
signal al_mover_cursor(casilla: Vector2i)
signal al_redimensionar(tamano: Vector2i)
signal al_desplazar(delta: Vector2i)
signal al_cambiar_borde
signal al_cambiar_pestana(modo: int)
func _init(sesion: SesionEditor) -> void
func mapa_activo() -> String
func bloque(c: Vector2i) -> Bloque
func poner_bloque(c: Vector2i, b: Bloque) -> void      # con historial (CmdPintar); se agrupan hasta confirmar()
func confirmar(nombre: String = "Plugin") -> void      # un CmdGrupo con lo pendiente
func tamano() -> Vector2i
func cabecera(prop: StringName) -> Variant
func poner_cabecera(prop: StringName, valor: Variant) -> void
func registrar_accion(nombre: String, atajo: Shortcut, al_pulsar: Callable) -> void
func avisar(texto: String) -> void
## Un plugin es un .gd con `func iniciar(api: EditorMapasAPI) -> void`.
```

Atributos personalizados (8D): `CabeceraDoc.metadata()` / `poner_metadata()` y lo mismo en
`EventoDoc` (`func metadata() -> Dictionary`, `func poner_metadata(clave, valor)`), con
`CmdPropiedad` (prop `&"metadata/<clave>"`). Preferencias y atajos (8B): `user://settings.cfg`,
sección `editor_mapas` (claves = `SesionEditor.OPCIONES` + `atajo_<accion>`).

---

## 9. Tabla de dueños y usuarios

| Clase / archivo | Estado | Dueño (fase) | La usan |
|---|---|---|---|
| `TscnDocumento`, `TscnSeccion`, `TscnValor`, `TscnRef`, `TscnArrayTipado`, `TscnCrudo` (`nucleo/tscn/`) | fijo | 0A | 0B, 0D, 0E, 2A, 3A–3C, 4A, 4B, 6A, 7B, 8D |
| `MapaDoc`, `CapaDoc`, `Bloque` (`nucleo/mapa/`) | fijo | 0E; añadidos de 2A/3B/3C vía INT | 1A–1D, 2A–2D, 3A–3C, 4B–4D, 5C, 8A, 8C |
| `BordeDoc` | fijo (base) | 0E → 3C | 1A, 3B, 8A |
| `CabeceraDoc` | fijo (base) | 0E → 3A | 2C, 3A, 4A, 4C, 8C, 8D |
| `ConexionDoc` | fijo (base) | 0E → 3B | 1A, 3B, 4C, 8A |
| `EventoDoc` (`nucleo/eventos/evento_doc.gd`) | fijo (base) | 0E → 2A | 2A–2C, 4C, 5C, 8A, 8D |
| `CampoEvento`, `ObjetoDoc`, `JugadorDoc`, `WarpDoc`, `DisparadorDoc` | provisional | 2A | 2B, 4C, 5C |
| `CartelDoc`, `OcultoDoc`, `CuracionDoc` | provisional | 5C | 2B |
| `LectorTileset`, `CatalogoMetatiles` (`nucleo/tileset/`) | fijo | 0B | 0E, 1A–1C, 4D, 6A, 6B, 8A |
| `EscritorTileset` | provisional | 6A | 6B |
| `Comando`, `Historial`, `CmdGrupo` (`nucleo/historial/`) | fijo | 0C | todos los que editan |
| `CmdPintar` | fijo | 0C → 1C | 1C, 4D, 8C |
| `CmdPropiedad`, `CmdEvento*` | provisional | 2A | 2B, 3A, 3B, 8D |
| `CmdConexion*` | provisional | 3B | 3B |
| `CmdBorde`, `CmdRedimensionar`, `CmdDesplazar` | provisional | 3C | 3C |
| `Herramienta`, `SeleccionMetatiles`, `Herr*` de la fase 1 (`nucleo/herramientas/`) | fijo | 1C | 1A, 1B, 1D, 4D |
| `LienzoMapa` (`ui/lienzo/`) | fijo | 1A; desde la fase 2, INT | 1D; las fases que dibujan en el lienzo (eventos, conexiones, borde) |
| `PaletaMetatiles` (`ui/paleta/`) | fijo | 1B; desde la fase 2, INT | 1D, 4D |
| `HerrEventoLapiz` | provisional | 2A | 1D (registro vía INT) |
| `HerrDesplazar` | provisional | 3C | 1D (registro vía INT) |
| `SmartPaths`, `Prefabs` | provisional | 4D | 1C (lápiz), ui/paleta |
| `SesionEditor` (`nucleo/sesion_editor.gd`) | fijo | 1C; desde la fase 2, INT | 1A, 1B, 1D, 2B, 3A, 3B, 4A–4D, 8C |
| `Navegacion` | provisional | 4B | 1D, SesionEditor |
| `ProyectoMapas`, `EntradaMapa`, `IndiceMapas`, `ClasesProyecto`, `EscenasProtegidas` (`nucleo/proyecto/`) | fijo | 0D → 4B | 0E, 1D, 2A, 2C, 3B, 4A–4C, 5C, 6B, 7B, 8A, 8C |
| `PksEtiquetas` | provisional | 2C | 2B, 4C |
| `PlayTool.jugar_mapa`, `RpgInicioDepuracion` | provisional | 2D | 1D (Ctrl+F5, vía INT) |
| `EncuentrosDoc` (`nucleo/encuentros/`) | provisional | 4A | 4C |
| `Problema`, `ValidadorMapas` | provisional | 4C | ui/problemas |
| `RpgBgEvent`, `RpgHealLocation`, `RpgCoordEvent.weather` (motor) | provisional | 5B | 5C, 2A |
| `RpgRegionMap` (motor) | provisional | 7A | 7B |
| `ExportarImagen` | provisional | 8A | ui/dialogos |
| `EditorMapasAPI` | provisional | 8C | plugins del proyecto |
| `EditorMapas` (`editor_mapas.gd`) | fijo (solo `var sesion`) | 1D | INT (`Tool.tscn`) |
| `CONTRATOS.md`, `run_all.sh`, `Tool.tscn`, tema, iconos, docs | — | INT | todos |

Nombres del motor comprobados en `addons/nova_rpg/` (2026-11-21): `RpgMap` (`map_size`,
`layer_priorities`, `rng_seed`, `start_menu_items`, `party_followers`, `environment`,
`b2w2_camera`, `camera_settings`, `post_fx`, `weather`, `weather_fade_time`, `post_fx_material`,
`sound_effects`, `map_name`, `name_icon`, `show_map_name`, `name_popup_scene`, `music`,
`connections`, `encounter_table`, `wild_encounters`, `warm_distance`, `script_file`,
`map_scripts_label`, `seasonal`, `season_textures`, `season_encounter_tables`, `TILE`,
`PERMISSIONS_LAYER`); `RpgMapConnection` (`direction`, `map`, `offset`, `Direction`, `make`);
`RpgWarp` (`id`, `kind`, `target_map`, `target_warp`, `enter_direction`, `exit_direction`,
`door_frames`, `door_column`, `door_size`, `door_offset`, `door_frame_ticks`, `sound_open`,
`sound_close`, `fade_time`, `tile()`, `set_tile()`); `ObjectEvent` (`graphics`, `movement_type`,
`range_x`, `range_y`, `elevation`, `trainer_type`, `trainer_range`, `message`, `local_id`,
`script_label`, `event_flag`, `MOVEMENT_TYPE_HINT`); `PlayerAvatar` (`map_allows_running`,
`map_allows_cycling`); `RpgCoordEvent` (`script_label`, `size`, `trigger_var`, `trigger_value`,
`done_flag`, `tile()`, `covers()`); `EncounterTable` (`title`, `source`, los 7 tipos, `rates`,
`TYPES`, `ODDS_12`, `ODDS_SURF`, `ODDS_FISHING`, `odds_for`); `RpgSeason` (`Season`,
`texture_for`, `tileset_for`, `apply_to_layers`); `RpgWeather.Kind`; `RpgObjectGraphics`
(`texture`, `frame_size`); `PksProgram` (`from_source`, `labels`, `error`).

---

## 10. Cambios del contrato

| Versión | Fecha | Cambio |
|---|---|---|
| 1 | 2026-11-21 | Primera versión (INT). Respecto al diseño: `TscnSeccion` en su propio archivo; `TscnRef`, `TscnArrayTipado`, `TscnCrudo`, `EntradaMapa`, `EscenasProtegidas`, `CampoEvento`, `EncuentrosDoc` (carpeta `nucleo/encuentros/`) y `Problema` nuevos; índice sin `generados` (decisión 6); celdas como `Vector4i`; errores con `error: String` + `Error`. |
| 2 | 2026-11-21 | Integración de la fase 1 (INT): `LienzoMapa` (6.4) y `PaletaMetatiles` (6.5) con su API real; públicos nuevos de 1C en `SesionEditor` y `Herramienta`; rejilla de trabajo de 8 px en modo capa y bloques `-1` que no se pintan (6.3); `EditorMapas` monta lienzo y paleta y tipa `sesion: SesionEditor` (sin sustituto provisional). |
