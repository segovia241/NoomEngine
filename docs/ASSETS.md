# Recursos de especies y objetos

Cómo poner sprites de combate (fijos o animados), sprites del mapa, iconos, gritos e iconos de
objetos en un proyecto. Se puede hacer de uno en uno o por lotes de miles, a especies concretas o
a muchas a la vez.

## La forma cómoda: pestaña «Recursos» de Nova
1. **Abre el proyecto.** O usa «Probar plantilla» en la pantalla de inicio para probar en el
   sandbox.
2. **Suelta archivos o carpetas** en la ventana, o usa «Añadir archivos…» / «Añadir carpeta…».
   Valen carpetas enteras de Essentials (`Graphics/Pokemon`, `Graphics/Items`, `Audio/SE/Cries`,
   `Graphics/Characters/Followers`), de PokemonGodotPersonal (`animatedPokemonSprites`) o tuyas.
3. **Revisa la vista previa.** Nova detecta solo qué es cada archivo y a qué especie u objeto va:

   | Color | Significa |
   |---|---|
   | Verde | Bien |
   | Amarillo | Con aviso (pasa el ratón para ver por qué) |
   | Gris | Se salta: ya existe, o hay otro archivo para el mismo sitio |
   | Rojo | No se puede (dice por qué) |

   La casilla de cada fila la incluye o la quita. Al elegir una fila se puede corregir su especie,
   su tipo o su variante.
4. **«Importar».** Al ejecutar el proyecto, Godot importa lo nuevo.

**Opciones** (los valores por defecto sirven casi siempre):
- **Solo lo que falta:** no sobrescribe lo que el proyecto ya tiene (activado).
- **Tipo:** «Automático», o fija el mismo tipo para todo el lote.
- **A quién va cada archivo:**
  - **«Especie según el nombre del archivo; solo estas:»** con el campo vacío, todas. Con texto,
    filtra: `gen 1`, `1-151`, `pikachu, eevee`, `todas`, `base` (sin formas).
  - **«Cada archivo a estas especies:»** aplica cada archivo a las especies del campo, sin mirar su
    nombre. Sirve, por ejemplo, para un grito o un sprite provisional para toda la generación 9:
    `gen 9`.
- **Variocolor / Hembra:** variante para los archivos que no la dicen.
- **Formas:** importar también las formas (Mega, regionales…).

Arriba se ve qué tiene ya el proyecto: cuántas especies tienen sprite, animado, mapa, icono y
grito, y cuántos objetos tienen icono.

## Desde la terminal (lotes grandes)
```
tools/dev/import_assets.sh --dest PROYECTO CARPETAS_O_ARCHIVOS...            # solo el plan
tools/dev/import_assets.sh --dest PROYECTO "../LA BASE DE SKY/Graphics" --apply
tools/dev/import_assets.sh --sandbox ARCHIVOS... --only "gen 1-3" --apply
tools/dev/import_assets.sh --dest PROYECTO grito.ogg --to "gen 9" --kind cry --apply
```
Opciones:

| Opción | Para qué |
|---|---|
| `--apply` | Importar; sin ella solo enseña el plan |
| `--overwrite` | Sobrescribir lo que ya existe |
| `--kind` | `front`, `back`, `anim_front`, `anim_back`, `overworld`, `icon`, `cry` o `item_icon` |
| `--to` | Aplicar cada archivo a esas especies |
| `--only` | Importar solo esas especies |
| `--shiny`, `--female` | Variante de los archivos que no la dicen |
| `--no-shiny`, `--no-female`, `--no-forms` | No importar esas variantes |

## Requisitos de cada tipo

| Tipo | Requisitos | Dónde queda en el proyecto |
|---|---|---|
| Combate fijo (frente / espalda) | PNG **cuadrado** (Essentials: 192×192; vale cualquier tamaño cuadrado), fondo transparente, el Pokémon con los pies abajo en el centro | `graphics/pokemon/front/<id>.png`, `back/<id>.png` |
| Combate animado (frente / espalda) | PNG con fotogramas de **160×160** leídos de izquierda a derecha y de arriba abajo: ancho y alto, múltiplos de 160. Las animaciones largas van en varias filas porque Godot no admite texturas de más de 16384 px; una tira más larga se reparte sola al importarla. Los fotogramas vacíos del final se ignoran; va a 0,12 s por fotograma. El 160 es la propiedad del proyecto `nova_battle/sprites/animated_frame_size` | `graphics/pokemon/animated/<id>/front.png`, `back.png` |
| Mapa (Pokémon que te sigue) | Fotogramas cuadrados de 32×32 o 64×64, en uno de estos formatos; se convierte solo al de Nova (ver debajo) | `graphics/pokemon/overworld/<id>/ow.png` |
| Icono de menú | **2 fotogramas cuadrados** en fila (Essentials: 128×64) o en columna (PokemonGodotPersonal: 32×64); con uno solo, no se anima | `graphics/pokemon/icons/<id>.png` |
| Grito | **.ogg** (recomendado), .wav o .mp3. «_faint» en el nombre: el grito al debilitarse | `audio/cries/<id>.ogg` |
| Icono de objeto | PNG cuadrado y pequeño (Essentials: 48×48). El nombre es el id del objeto | `graphics/items/<id>.png`; `GameItem.get_icon()` lo usa si el `.tres` no tiene icono |

**Formatos de mapa:**
- fila de 6 (abajo ×2, arriba ×2, izquierda ×2; Nova y PokemonGodotPersonal);
- fila de 8 (arriba, abajo, izquierda, derecha ×2; pokebw2);
- cuadrícula 4×4 de Essentials (filas abajo, izquierda, derecha, arriba).

**Variantes:** el sufijo va antes de `.png`:
- `_shiny` en los sprites fijos e iconos, y `front_shiny.png` / `ow_shiny.png` en los animados y
  los de mapa;
- `_female` (con o sin `_shiny`) para las hembras.

El juego usa la variante más cercana que haya: hembra variocolor → hembra → variocolor → normal.

## Cómo se reconocen los archivos
- **Tipo**, por este orden:
  1. por la **carpeta** (`Front`, `Back`, `Front shiny`, `Icons`, `Items`, `Cries`, `Followers`,
     `overworld`…);
  2. por el **nombre** (`anim_front`, `back`, `overworld`, `icon` de PokemonGodotPersonal);
  3. por el **tamaño** de la imagen. Una imagen cuadrada es un sprite fijo y una tira de
     fotogramas un animado.
- **Especie:**
  - por el nombre del archivo (`pikachu`, `PIKACHU`, `Pikachu-Alola`, `025` como número de la
    Pokédex);
  - en PokemonGodotPersonal, por la carpeta (`charizard/`, y su forma en `charizard/mega_x`);
  - las **formas numeradas de Essentials** (`CHARIZARD_1`) con `tools/rpg/data/essentials_forms.json`
    (`tools/rpg/build_essentials_forms.py`, que empareja las formas por tipos, estadísticas y
    Megapiedra). Si alguna no está, se usa el orden de formas de Showdown, con aviso.
- **Variante:** `_shiny` o una carpeta con «shiny» = variocolor; `_female` o una carpeta `female`
  = hembra.
- **Se ignoran:** las huellas (`footprint`), los Pokémon oscuros (`_shadow`) y la imagen de relleno
  `000.png`.
- **Mismo destino:** si dos archivos van al mismo sitio, se queda el primero y el otro se salta,
  explicado.

## Personajes (jugador y NPC)
No pasan por el importador. La hoja (3×4 fotogramas, 96×128) va en `graphics/characters/` y se
crea un `RpgObjectGraphics` en `data/characters/` (`RpgObjectGraphics.from_sheet_3x4`).
