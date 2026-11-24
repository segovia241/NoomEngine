# Datos del juego en Nova (pestaña «Datos»)

Editar los datos del juego sin el inspector de Godot (FALTA_FANGAME B3): entrenadores, tablas de
encuentros, tiendas, objetos y regalos. Cada sección tiene su **lista** (con buscador), su
**formulario** y **Guardar** (Ctrl+S), y escribe en los recursos del proyecto abierto.

Prueba: `godot --headless --path . res://tests/test_nova_datos.tscn`.

## Uso

1. Abre o crea un proyecto en Nova y entra en la pestaña **Datos**.
2. Elige la sección arriba (Entrenadores, Encuentros, Tiendas, Objetos, Regalos).
3. Elige un elemento en la lista y cambia el formulario. Los cambios se quedan en memoria al pasar
   de uno a otro (los que tienen cambios llevan «●» en la lista); **Guardar** escribe todos.
4. **Nuevo**: escribe un id en la barra y pulsa Nuevo (se normaliza: minúsculas, sin tildes, `_`).

Nova no carga los recursos con `ResourceLoader` (las rutas `res://` del proyecto no existen en
Nova): los lee y escribe como texto con `TscnDocumento` (el del editor de mapas). Lo que el
formulario no toca queda igual byte a byte; poner el valor por defecto quita la línea, como Godot.

## Secciones

### Entrenadores (`data/trainers/<id>.tres`, `TrainerData`)
- Nombre, clase (texto), **clase de B2W2** (`class_id`, de `data/trainer_classes.json`: pone sola el
  sprite, el dinero base y las músicas), **sprite** (las carpetas de
  `graphics/battle/trainers/front/` del proyecto, con su retrato).
- **Equipo**: hasta 6 Pokémon con especie, nivel, objeto, habilidad, naturaleza y 4 movimientos
  (listas del Dex de combate). Se guarda en el formato de Showdown (`team`); las líneas que el
  formulario no edita (EVs, IVs, Shiny…) se conservan.
- **Combate**: dobles (`double_battle`), formato, **dificultad** (0-255 como el «pow» de B2W2:
  IV = dificultad × 31 / 255 en los Pokémon sin IVs; -1 = IV 31) e **IA** (`ai_flags`, los bits
  `AI_FLAG_*` de B2W2; se guardan para la IA de combate, hoy el rival usa la del simulador).
- **Premio**: dinero base y premio fijo; muestra lo que dará (nivel del último × base × 4).
- **Música**: te ha visto, combate y victoria (los `.tres` de `data/music`; vacío = la de su clase).
- **Frases**: antes (`intro_text`), al perder (`lose_text`) y después (`after_text`).

En los scripts basta `trainerbattle_single(TRAINER_<ID>)`: sin textos usa las frases de aquí y,
ya vencido, dice su `after_text`. Con textos en el script, mandan los del script.

### Encuentros (`data/encounters/<id>.tres`, `EncounterTable`)
- Los tipos de B2W2: hierba (12 huecos), hierba oscura (12, dobles), hierba que se mueve (12),
  surf (5), agua que burbujea (5), pesca (5) y pesca en agua que burbujea (5). Las cuevas usan
  «Hierba». Cada hueco: especie, nivel mínimo y máximo, y su **probabilidad fija** de B2W2
  (`EncounterTable.ODDS_*`). «Hay encuentros» activa o quita el tipo; **Tasa** es la de B2W2.
- **Mapas**: qué mapas usan la tabla (todo el año o por estación) y «Usar en el mapa» para ponerla
  (todo el año o en una estación: `RpgMap.season_encounter_tables`). Esto guarda la escena del mapa
  con `MapaDoc` (no toca nada más de la escena).
- Núcleo: `EncuentrosDoc` (`main/Tool/editor_mapas/nucleo/encuentros/`, contrato 8.4 de
  `main/Tool/editor_mapas/CONTRATOS.md`), con `tablas_de_mapa`, `asignar_a_mapa` y `buscar_especie`.

### Tiendas (bloques `mart` de los `.pks`)
- Las tiendas son los `mart Nombre { ITEM_X … ITEM_NONE }` de los scripts (lo que abre
  `pokemart(Nombre)`). Lista de objetos con icono, nombre y precio; añadir, quitar, subir y bajar.
- Solo se reescribe el cuerpo del bloque; las constantes ya escritas se conservan (`ITEM_POKE_BALL`).
- Nueva: elige el script en la barra, escribe el nombre y Nuevo: se añade al final de ese `.pks`.

### Objetos (`data/items/<id>.tres`, `GameItem`)
- Nombre, plural, bolsillo, precio y venta, descripción, **icono** (vacío = `graphics/items/<id>.png`),
  usos fuera y dentro de combate, si se gasta, **efecto** (los de `ItemEffects` y los que ya usan los
  objetos del proyecto) con sus parámetros en JSON (`{"amount": 20}`), movimiento (MT) y objeto de
  combate, y etiquetas.

### Regalos (`givemon` de los `.pks`)
- Cada `givemon(SPECIES_X, NIVEL[, ITEM_Y])` de los scripts, con su especie, nivel y objeto. Se cambia
  solo esa llamada en su línea. Los regalos nuevos se escriben en los scripts.

## Huecos
- **Elegir el inicial**: la plantilla aún no lo tiene (FALTA_FANGAME A, «Elegir el inicial»); hoy el
  primer Pokémon es un `givemon`. Cuando exista su estructura de datos, irá en Datos > Regalos.
- **Regalos como datos**: no hay un recurso de regalos (huevos, Pokémon de evento); se editan en los
  scripts (sección Regalos).
- **IA de combate**: `ai_flags` se guarda pero el combate aún no lo usa.
- **Estaciones de la hierba**: las tablas por estación sí; la hierba que cambia de aspecto, no.

## Código
| Archivo | Qué hace |
|---|---|
| `main/Tool/datos/datos_tool.gd` (`Datos.tscn`) | la pestaña y sus secciones |
| `main/Tool/datos/ui/seccion_datos.gd` | base: lista, formulario, Nuevo, Guardar, «●» |
| `main/Tool/datos/ui/seccion_*.gd` | una por sección |
| `main/Tool/datos/ui/selector_dex.gd` | lista filtrable del Dex (carga el catálogo al abrirla) |
| `main/Tool/datos/nucleo/recurso_datos.gd` | un `.tres` leído y escrito como texto |
| `main/Tool/datos/nucleo/proyecto_datos.gd` | rutas y listas del proyecto |
| `main/Tool/datos/nucleo/entrenador_doc.gd`, `equipo_showdown.gd` | entrenadores y su equipo |
| `main/Tool/datos/nucleo/objeto_doc.gd`, `tienda_doc.gd`, `regalo_doc.gd` | objetos, tiendas, regalos |

Para añadir una sección: hereda de `SeccionDatos`, rellena `_ids`, `_texto_fila`, `_abrir_doc`,
`_crear_doc` y `_construir_formulario` (los documentos tienen `error`, `modificado()` y
`guardar()`), y añádela a `DatosTool.SECCIONES`. Estilo: `docs/ESTILO_NOVA.md`.
