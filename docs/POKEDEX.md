# Pokédex

Cada proyecto trae una Pokédex con el estilo gráfico de la de Pokémon Black 2 / White 2 y las
funciones de las últimas generaciones. Se abre con Start > POKéDEX en el mapa, o sola (F6 o la
pestaña Escenas de Nova) con la partida guardada o una de ejemplo.

## Datos de la partida (vistos y capturados)
`PlayerData.current.pokedex` (`PokedexState`, `addons/nova_rpg/pokedex/`) se guarda con la partida:
- **Especies vistas y capturadas.** Las formas cuentan como su especie base: ver a Mega-Charizard X
  es ver a Charizard.
- **Formas, sexos y variocolores vistos.**
- **Última especie consultada**, para que la lista se abra donde se dejó.

Se registra solo:

| Cuándo | Qué |
|---|---|
| Sale un rival en combate | Visto (con su sexo y si es variocolor) |
| Un Pokémon entra en el equipo (`PlayerData.add_to_party`: captura, regalo, DEBUG) | Capturado |
| Un Pokémon evoluciona | Capturada la nueva especie |
| Se carga una partida anterior a la Pokédex | Se registra su equipo |

A mano: `pokedex.register_seen(id, sexo, variocolor)` y `register_caught(...)`. La señal
`changed(especie)` avisa de las novedades.

## Datos de la Pokédex
- **Fichas** (`data/pokedex/entries.json`): categoría, altura, peso, color, forma, hábitat,
  descripción en español y generación de las 1025 especies, sacadas de `PBS/pokemon.txt` de
  Essentials con `tools/rpg/build_pokedex.py`.
- **Pokédex regionales** (`data/pokedex/regional/*.tres`, `RegionalDex`): Kanto, Johto, Hoenn,
  Sinnoh, Teselia, Kalos, Alola, Galar y Paldea (de `PBS/regional_dexes.txt`). Se editan en el
  inspector (nombre y lista ordenada de especies), y se pueden crear nuevas para la región del
  juego.
- **Qué Pokédex tiene el juego** (`data/pokedex/pokedex_config.tres`, `PokedexConfig`): la lista de
  regionales, si hay Nacional, hasta qué número llega la Nacional y cuál se ve primero.
- **Índice ligero** (`data/pokedex/index.json`): número, nombre y tipos de cada especie de la
  Nacional, en orden, y la especie base de las demás especies del Dex (formas). Lo escribe
  `tools/rpg/build_pokedex_index.py` desde `data/dex/species` y `entries.json` (también lo llama
  `build_pokedex.py`). Hay que volver a generarlo si cambian las especies del Dex.
- **Consultas** (`Pokedex`): `national_list()`, `national_number(id)`, `display_name(id)`,
  `types_of(id)` y `base_of(id)` (del índice); `entry(id)`, `height_text(id)` y `weight_text(id)`
  (de las fichas); `entries_loaded()`.

## Carga y lista virtual
Abrir la Pokédex tardaba unos 6 s la primera vez, con toda la Nacional vista. La lista leía los
.tres de combate de las 1025 especies (cada uno con su learnset, habilidades y tipos) tres veces:
- para ordenar la Nacional;
- para saber la especie base de cada una al comprobar si estaba vista;
- para el número y el nombre de cada fila.

Godot suelta esos recursos en cuanto nadie los usa, así que cada fila que entraba al bajar volvía a
leerlos: unos 36 ms por paso.

**Qué se carga y cuándo:**

| Dato | De dónde | Cuándo |
|---|---|---|
| Lista: número, nombre, visto/capturado | `index.json` (~50 KB) y la partida | Al abrir (una vez por sesión) |
| Búsqueda por tipo | `index.json` | Al abrir |
| Búsqueda por color, peso o altura; ficha (categoría, altura, peso, descripción) | `entries.json` | Al buscar así o al abrir la primera ficha |
| Tipos de la ficha, formas | `index.json` y el .tres de la especie elegida | Al abrir su ficha |
| Icono de cada fila | `graphics/pokemon/icons/<id>.png` | En un hilo, antes de que la fila entre |
| Sprite grande del elegido | `SpeciesSprites` | Al elegirlo. Si se mantiene ↑/↓, al soltar |

Todo queda en caché (variables estáticas) entre aperturas. Las especies que no están en el índice
(las añadidas en el proyecto) se consultan en `BattleDex`, como antes. Un proyecto sin `index.json`
sigue funcionando, aunque más lento.

**Lista virtual (reciclado de filas).** Solo existen `rows_visible + 2` filas (8), sea cual sea el
largo de la lista. La entrada `N` va siempre en la fila `N % 8`. Al bajar una fila, la que sale por
arriba se mueve abajo y se rellena con la especie que entra; las demás solo cambian de posición.

La vista se desplaza por píxeles. Una fila tarda 0,05 s en deslizarse, el ritmo de repetición de
↑/↓, así que manteniendo pulsado la lista corre sin parones. El cursor nunca queda más de media
fila fuera de la vista. Pasado un rato manteniendo ↑/↓, la repetición acelera a una fila por
fotograma para poder recorrer la Nacional entera.

La barra de la derecha (`%ScrollBar` y `%ScrollKnob`) marca la posición y el tamaño de la vista
sobre el total. La rueda del ratón mueve la vista una fila. Arrastrar con el ratón o el dedo mueve
la lista, y al soltar encaja en una fila entera. Tocar una fila la elige, y tocar la elegida abre
su ficha.

**Iconos sin tirones.** Los iconos de las filas que se ven y de las `preload_margin` filas de más
por arriba y por abajo (8) se piden con `ResourceLoader.load_threaded_request`. Una fila cuyo icono
aún carga se pinta sin él y lo recibe en cuanto llega. Se guardan las 256 texturas más recientes.
La fila elegida alterna los dos fotogramas del icono, como en B2W2. Sin icono de menú, la fila
enseña el sprite en pequeño, como antes.

**Tiempos** (Nacional entera vista, `godot --headless`, plantilla con los sprites de muestra):

| | Antes | Ahora |
|---|---|---|
| Primera apertura | ~6.000 ms (3.300 de la lista + 2.700 de la pantalla) | ~30 ms |
| Segunda apertura | ~2.700 ms | ~12 ms |
| Bajar una fila | ~36 ms (peor caso 52) | ~0,3 ms (peor caso ~11, al cargar un sprite grande) |

`tests/test_pokedex.gd` lo comprueba con toda la Nacional vista:
- la primera apertura tarda menos de 500 ms y no lee `entries.json`;
- hay 8 filas, también después de recorrer la lista;
- la fila N enseña la especie N tras desplazarse;
- la fila del cursor se ve siempre manteniendo ↓;
- la barra de desplazamiento y la rueda;
- el icono precargado;
- elegir una especie lee su ficha.

## La pantalla
`scenes/pokedex/pokedex_screen.tscn` (`PokedexScreen`).

**Lista:**
- Pokédex actual y contadores de vistos/capturados.
- El Pokémon elegido en grande sobre la franja gris.
- Filas de B2W2: Poké Ball en los capturados, círculo en los vistos y «-----» en los que no se han
  visto.
- La Nacional acaba en el último visto, como en los juegos.

**Controles de la lista:**

| Botón | Acción |
|---|---|
| ↑/↓ | Pokémon |
| ←/→ | Página |
| A | Ficha |
| Start | Búsqueda |
| Select | Cambiar de Pokédex (regionales y Nacional) |
| B | Salir |

**Ficha** (de un Pokémon visto). ←/→ cambian de página, ↑/↓ pasan al anterior o siguiente visto y
A reproduce el grito. Cada página tiene su color de fondo, como en B2W2:

| Página | Qué enseña |
|---|---|
| **Información** | Número, nombre, tipos, categoría, altura, peso y descripción. Un Pokémon visto pero no capturado solo enseña nombre y tipos, como en los juegos |
| **Zona** | Dónde vive. El juego lo da con `area_provider` (`func(id) -> Array[String]`); sin él, «Zona desconocida» |
| **Grito** | Lo reproduce con A, con ondas |
| **Formas** | Formas, sexos y variocolores vistos (↑/↓) |

**Búsqueda** (Start). Busca solo entre los vistos, como en los juegos. Opciones:
- **Orden:** número, nombre, más pesado, más ligero, más alto, más bajo.
- **Inicial**, **tipo 1**, **tipo 2** y **color**.
- **Mostrar:** todos, vistos o capturados.

Select borra los filtros.

**Personalizar** (inspector):
- cuadrículas de cada página;
- texturas de las filas (capturado, visto, cursor);
- insignias de tipo;
- escala del sprite y del icono de la fila;
- filas visibles, alto de fila, tamaño del icono y filas que se precargan;
- textos (nombres de página, ayudas, «-----»…);
- sonidos.

Las piezas (`%Background`, la barra superior, `%Rows`, la tarjeta, `%DescBand`, `%SearchPanel`…)
son nodos normales del editor.

**Callbacks:**
- Señales `closed`, `species_selected(id)`, `page_changed(página)` y `search_applied(filtros)`.
- `area_provider`.

```gdscript
var dex := PokedexScreen.open_overlay(self)
dex.area_provider = func(id): return mis_zonas.get(id, [])
```

## Gráficos de B2W2
`tools/rpg/build_pokedex_assets.py` pinta las pantallas de fondo de la DS de pokebw2
(`res/graphics/pokedex_gra`) tal como las carga el juego. Cada pantalla `.nscr` se combina con su
hoja de tiles y su paleta con `tools/rpg/nitro_screen.py`. Las correspondencias salen de
`pokedex_detail_common.c`, `pokedex_info.c` y `pokedex_list_main.c`.

Después recorta las piezas, que se montan a ×2 en la escena de 640×360:
- las cuadrículas roja, naranja, morada y azul de cada página, y la oscura;
- la barra superior con rayas;
- la franja gris del sprite;
- la tarjeta blanca de datos con su recuadro;
- el hexágono;
- la banda de la descripción;
- las filas de la lista.

## Herramientas DEBUG
Pestaña Partida: «Pokédex: ver todos», «Capturar todos» y «Vaciar».

## Qué falta
- **Mapa de zonas:** no hay todavía; usa `area_provider`.
- **Iconos de menú de los Pokémon:** la plantilla solo trae los de algunas especies de muestra; los
  demás salen con el extractor (`docs/guia_claude/15_sprites_especies.md`). Sin icono ni sprite, el
  hueco de la fila queda vacío.
- **Comparar tamaños y hábitats de B2W2:** no están.

## Fuentes
- pokebw2: `src/ov296` a `src/ov304` (`pokedex_*`) y `res/graphics/pokedex_gra`.
- Pokémon Essentials: `PBS/pokemon.txt`, `PBS/regional_dexes.txt` y `Settings.pokedex_names`.
- [Pokémon Database: Escarlata/Púrpura](https://pokemondb.net/pokedex/game/scarlet-violet) y
  [GamesRadar](https://gamesradar.com/pokemon-scarlet-and-violets-new-look-pokedex-is-amazing):
  visto/capturado, variocolores vistos, hábitat/zona, número y tipos.
