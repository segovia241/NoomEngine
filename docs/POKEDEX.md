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
- **Consultas** (`Pokedex`): `entry(id)`, `national_number(id)`, `national_list()`,
  `height_text(id)`, `weight_text(id)`.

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
- filas visibles;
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
- **Iconos de menú de los Pokémon:** la fila enseña el sprite en pequeño. Sin sprite (solo hay
  sprites de algunas especies de muestra), el hueco queda vacío.
- **Comparar tamaños y hábitats de B2W2:** no están.

## Fuentes
- pokebw2: `src/ov296` a `src/ov304` (`pokedex_*`) y `res/graphics/pokedex_gra`.
- Pokémon Essentials: `PBS/pokemon.txt`, `PBS/regional_dexes.txt` y `Settings.pokedex_names`.
- [Pokémon Database: Escarlata/Púrpura](https://pokemondb.net/pokedex/game/scarlet-violet) y
  [GamesRadar](https://gamesradar.com/pokemon-scarlet-and-violets-new-look-pokedex-is-amazing):
  visto/capturado, variocolores vistos, hábitat/zona, número y tipos.
