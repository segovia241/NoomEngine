# Rendimiento del sistema de combate exportado

Medidas reales tomadas el 2026-11-25 con `godot --headless` (Godot 4.7.2, renderer por defecto,
sin ventana), en un proyecto vacío que solo contenía esta carpeta en `res://combate/`, con la
máquina sin otras pruebas corriendo.

**Máquina:** portátil con AMD Ryzen 5 5600H (6 núcleos y 12 hilos, hasta 4,3 GHz), 13 GiB de RAM,
SSD NVMe Samsung y Arch Linux (kernel 7.3.4). El motor corre en **un solo hilo**: solo cuenta la
velocidad de un núcleo.

## Cómo se midió

Todo con los scripts de `tests/`, que se pueden repetir en el proyecto de destino:

```
godot --headless --path . --script res://combate/tests/benchmark_cold.gd -- cold      # carga en frío (proceso nuevo)
godot --headless --path . --script res://combate/tests/benchmark_cold.gd -- compile   # compilar scripts
godot --headless --path . --script res://combate/tests/benchmark.gd -- warm           # combates ya cargados
godot --headless --path . --script res://combate/tests/benchmark.gd -- profile        # dónde se va el tiempo
```

- **Tiempos:** `Time.get_ticks_usec()` dentro del proceso.
- **Memoria:** el RSS del proceso (`ps -o rss`) y `OS.get_static_memory_usage()`.
- **Importación:** el tiempo de pared de `godot --headless --editor --path <proyecto> --quit`, medido
  fuera de Godot y borrando `.godot/` antes de cada vez.
- **Combates:** los equipos son los de los 20 primeros `singles_*` y `doubles_*` de `tests/fixtures`
  (equipos aleatorios de gen 9 de Showdown, 6 contra 6). Los dos lados juegan con `RandomBattleAI`
  y las semillas son fijas.
- **Turno:** el tiempo entre dos líneas `|turn|` seguidas. Incluye las dos IA, la simulación, las
  peticiones y el parseo de la fachada.
- **`benchmark_cold.gd`** no nombra ninguna clase del motor: la carga por ruta, para que la
  compilación caiga dentro del tiempo medido y no al cargar el propio script de medida.

## Resultados

### Importar la carpeta en un proyecto vacío

| | Tiempo |
|---|---:|
| Primera importación (sin `.godot/`), media de 3 | **4,2 s** (4,12–4,22) |
| Volver a abrir el proyecto ya importado | 3,0 s |

Son 6.336 archivos: 1.175 scripts, 3.459 `.tres` y el índice. Los `.tres` y `.gd` no pasan por
ningún importador; Godot solo los escanea y registra los `class_name`. No hay más pasos.

### Primera carga, en frío (proceso nuevo; media de 3)

| Fase | Tiempo |
|---|---:|
| Compilar los scripts del motor (la primera vez que se nombra `BattleEngine`) | **1,29 s** (1,23–1,33) |
| Cargar los datos y preparar el primer combate (`start` hasta la vista previa de equipos) | **0,21 s** (0,20–0,22) |
| Resto del primer combate de bots (35 turnos, compilando el script de cada movimiento u objeto la primera vez que se usa) | 2,43 s |
| **Total hasta terminar el primer combate** | **3,9 s** (3,7–4,1) |

Por separado: los 84 scripts del núcleo compilan en 1,33 s. Los 1.086 scripts de callbacks de
`dex/` (uno por movimiento, habilidad, objeto o condición con código) solo se compilan cuando el
combate los usa, a unos **13 ms cada uno**; nunca se cargan todos.

`BattleEngine.warm_up()` paga la compilación y la carga de datos de una vez, con un combate
invisible. Conviene llamarlo en un hilo durante una pantalla que espere.

### Preparar un combate (ya cargado)

| | Individual | Doble |
|---|---:|---:|
| `start()` hasta la vista previa de equipos | **38 ms** (61 ms con especies que aún no se habían usado) | **38 ms** (47 ms) |

### Turnos (motor ya cargado, 20 combates de cada tipo)

| | Media | Percentil 95 | Máximo |
|---|---:|---:|---:|
| Individual | **57 ms** | 73 ms | 102 ms |
| Doble | **156 ms** | 202 ms | 233 ms |

Son cifras de la segunda pasada, con todo compilado. En la primera, con scripts de movimientos que
aún no se habían usado, salen 59 / 83 / 121 ms en individual y 156 / 205 / 251 ms en doble: la
compilación perezosa casi no se nota.

### Combate completo de bots (ya cargado)

| | Media | Máximo | Turnos de media |
|---|---:|---:|---:|
| Individual (6 contra 6) | **2,2 s** | 3,5 s | 37,5 |
| Doble (6 contra 6) | **2,9 s** | 5,3 s | 18,6 |

### Memoria

| | RSS del proceso |
|---|---:|
| Godot vacío, antes de tocar el motor | 116 MiB |
| Tras cargar el motor y jugar el primer combate | **237 MiB** (+121 MiB; la memoria estática de Godot sube 45 MiB) |
| Tras `warm_up()` | 239 MiB |
| Tras 80 combates más (las cachés del Dex van guardando cada especie, movimiento y script usado) | 323 MiB |

## Dónde se va el tiempo

Perfil de la pasada compilada (20 combates de cada tipo). Se tomó envolviendo métodos del
simulador a través de su tabla `_dyn`, la misma por la que los mods sustituyen métodos:
- `runEvent` y `singleEvent` cuentan solo las llamadas de primer nivel (las anidadas van dentro).
- Los porcentajes se solapan: `useMove` va dentro de `runAction`, y `runEvent` dentro de casi todo.

| | Individual | Doble |
|---|---:|---:|
| Tiempo total de los 20 combates | 43,4 s | 55,2 s |
| `Battle.runEvent` (sistema de eventos: reúne y llama a los manejadores de habilidades, objetos, estados y movimientos) | **58,9 %**, 104.059 llamadas | **70,7 %**, 112.768 llamadas |
| `Battle.runAction` (ejecutar cada acción del turno) | 57,4 % | 65,3 % |
| `BattleActions.useMove` (usar un movimiento) | 33,8 % | 35,2 % |
| `BattleActions.getDamage` (fórmula de daño) | 9,7 % | 8,8 % |
| `Battle.makeRequest` (montar las peticiones; el JSON y el parseo de la fachada van aparte) | 7,4 % | 5,6 % |
| `Battle.singleEvent` de primer nivel | 2,9 % | 2,6 % |
| IA (`RandomBattleAI.choose`) | 1,1 % | 0,8 % |

Los cuatro sitios donde más tiempo se va:

1. **El sistema de eventos (`runEvent`)**: del 60 al 70 % del tiempo, con unas 140 llamadas de primer
   nivel por turno en individual y unas 300 en doble. Cada llamada busca los manejadores de todos los
   Pokémon, del campo y de los lados, los ordena por prioridad y velocidad, y los llama a través del
   runtime JS (`JS.getp`, `JS.call_fn`, `JSFunction`). Por eso los dobles, con el doble de Pokémon
   activos, cuestan casi el triple por turno.
2. **Usar movimientos (`useMove`)**: un tercio del tiempo. La mayor parte son los propios eventos
   del movimiento (`BasePower`, `ModifyDamage`, `TryHit`...).
3. **La fórmula de daño (`getDamage`)**: un 9-10 %.
4. **Las peticiones (`makeRequest`)**: un 6-7 %. Se montan después de cada acción y el lado humano
   las recibe como JSON.

Fuera del turno, la carga en frío se va en compilar los scripts del motor (1,3 s) y en compilar en
el primer uso el script de cada movimiento, habilidad u objeto (13 ms cada uno).

Lo más caro en general es el propio runtime JS. El código generado accede a muchos miembros por
nombre (`JS.getp`/`JS.setp`) y comprueba la veracidad al estilo JS en cada expresión. Es el precio
de reproducir Showdown línea a línea. Mejorar el transpilador para que emita acceso directo cuando
conoce el tipo (`docs/EXPORTAR_COMBATE.md`, opción C, paso 3) es la palanca principal. Para un juego,
57 ms por turno en individual y 156 ms en doble caben de sobra entre la elección del jugador y la
animación, pero conviene simular en un hilo para no congelar la pantalla.
