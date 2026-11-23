# Encuentros salvajes

Los encuentros de Pokémon Black 2 / White 2, portados de pokebw2:
- `src/ov036/field_encount.c`: cuándo hay encuentro;
- `enc_pokeset.c`: qué Pokémon sale;
- `effect_encount.c`: la hierba que se mueve y el agua que burbujea;
- `src/ov033/event_fishing.c`: la pesca.

Con la música de combate desde el encuentro y la transición de entrada de B2W2.

## Tipos de encuentro

| Tipo | Dónde | Huecos | % de cada hueco (B2W2) |
|---|---|---|---|
| `grass` | Hierba alta (`MB_TALL_GRASS`) | 12 | 20, 20, 10, 10, 10, 10, 5, 5, 4, 4, 1, 1 |
| `dark_grass` | Hierba oscura (`MB_LONG_GRASS`): el 40 % es doble si hay dos Pokémon que puedan luchar | 12 | igual |
| `shaking_grass` | Al pisar hierba que se mueve | 12 | igual |
| `surf` | Andando por el agua con Surf | 5 | 60, 30, 5, 4, 1 |
| `rippling_surf` | Al pasar con Surf por agua que burbujea | 5 | igual |
| `fishing` | Pescando | 5 | 40, 40, 15, 4, 1 |
| `rippling_fishing` | Pescando en agua que burbujea (siempre pica) | 5 | igual |

**Cuándo hay encuentro** (`EncSys_UpdateEncountRate`, `EncSys_CheckRNGEncounter`):
- **La tasa:** la tasa de cada tipo en la tabla elige una fila de `ENCOUNT_RATE_CONFIGS`, con sus
  valores `[sube, cada, máximo, pasos]`.
- **Cómo sube:** pasados `pasos` pasos, cada `cada` pasos la probabilidad sube `sube` hasta `máximo`.
- **En cada paso:** sale un número de 0 a 99; si es menor o igual que la probabilidad, hay combate.
- **Vuelve a 0:** al cambiar de terreno y tras cada encuentro.
- **Repelente:** si queda, no salen los Pokémon de nivel menor que el primero del equipo.

**Hierba que se mueve y agua que burbujea** (fenómenos):
- **Cuándo:** cada 20 pasos, con un 10 % de probabilidad.
- **Dónde:** en una casilla de hierba o de agua de alrededor (11×11, o la mitad hacia un lado al
  azar).
- **Cómo se ve:** la hierba se sacude con hojas que saltan; el agua hace anillos y burbujas.
- **Al pisarla**, o al pescar en ella, sale un Pokémon de su tabla y el fenómeno se va.
- **API:** `RpgEncounters.place_spot(casilla, agua)` la pone a mano; `phenomena = false` las apaga.

## Pesca

Se usa cualquier caña desde la mochila (en B2W2 solo hay una), mirando al agua (`RpgMap.start_fishing()`):
1. **Lanzar:** el jugador saca la caña (`SEQ_SE_FLD_19`) y a los 15 fotogramas lanza el sedal. Ya
   se sabe si picará: el % de la tasa de pesca (50 en B2W2); en agua que burbujea, siempre.
2. **Esperar la picada:** 30–119 fotogramas. Pulsar A antes: «¡Has tirado de la caña demasiado
   pronto!».
3. **Picada:** sale «!» sobre el jugador y hay 30 fotogramas para pulsar A. A tiempo: «¡Has
   pescado un Pokémon!» y combate. Tarde: «¡Has tirado de la caña demasiado tarde!».
4. **Sin picada:** a los 120 fotogramas, «Ni siquiera pican...».

La animación es la hoja de pesca de Brendan de pokeemerald (`graphics/characters/brendan/fishing.png`,
como la bici y el Surf): sacar la caña, picada y guardarla.

## Del encuentro al combate

`RpgMap` emite `wild_encounter(info)` con:

```gdscript
{"kind": "grass", "pokemon": [{"species": "patrat", "level": 3}], "double": false,
 "zone": "grass", "stage": "grass"}
```

`zone` es el efecto de transición de `EncounterEffects`:

| `zone` | Encuentro |
|---|---|
| `grass` | Hierba |
| `grass_double` | Hierba oscura doble |
| `water` | Surf |
| `fishing` | Pesca |
| `strong` | Hierba que se mueve |

`stage` es el escenario de combate (`grass` o `water`).

En la plantilla lo atiende `map_test.gd` (`_on_wild_encounter`):
- **Música:** la de combate salvaje de B2W2 (`SEQ_BGM_VS_NORAPOKE`, `data/music/battle_wild.tres`)
  empieza de golpe con el encuentro, como en B2W2, y no al abrir el combate (`use_encounter_music()`
  hace que el escenario no ponga la suya).
- **Transición:** la de B2W2 de esa zona.
- **Combate:** debajo, el combate salvaje con esos Pokémon (doble si toca) y su escenario.
- **Los Pokémon salvajes** se crean con `PartyPokemon.create` como `FieldEncount_CreateWildPkm`
  (`PokeParty_CreatePkm` con `PKM_IVS_RANDOM`): IVs aleatorios de 0 a 31 en cada estadística,
  naturaleza, habilidad y sexo al azar, y los PP de sus movimientos sin Más PP. Se pasan al combate
  como texto (`wild_team`) y como objetos (`wild_party`): al atrapar uno se guarda ese mismo
  `PartyPokemon` (con sus IVs) con los PS, estado y PP que le quedan.
- **Al ganar:** suena la música de victoria de B2W2 (`SEQ_BGM_WIN1`) al debilitarse el último
  salvaje, y al acabar se vuelve sola al mapa (`docs/BATTLE_STAGE.md`, *Final del combate*).
- **Al volver al mapa:** la pantalla se aclara desde negro en 8 fotogramas y su música entra con el
  fundido de siempre.

Sin nadie escuchando `wild_encounter`, no pasa nada.

## Tablas

Cada mapa tiene la suya, `RpgMap.encounter_table`, un **`EncounterTable`**:
- huecos `{"species", "min", "max"}` de cada tipo;
- `rates`, la tasa de cada tipo como en B2W2.

`wild_encounters = false` apaga los encuentros al andar.

`python3 tools/rpg/build_encounters.py` las saca de pokebw2 (`res/field/encounters/<zona>.json`) y
trae a la plantilla los sprites animados, las hojas de mapa y los gritos de sus especies:

| Tabla | De | Mapa |
|---|---|---|
| `data/encounters/route_1.tres` | Ruta 20 de B2W2 (la primera ruta del juego: niveles 2–4; hierba oscura 9–11) | Ruta 1 |
| `data/encounters/pueblo_prueba.tres` | Hierba de la Ruta 19 y agua de Ciudad Aspertia | Pueblo de Prueba (la zona de pruebas tiene hierba alta y un estanque) |

La Ruta 1 tiene un trozo de hierba alta y otro de hierba oscura. Su `Outside.png` no trae hierba
alta, así que es la de pokeemerald, en una capa propia de 16 px. La oscura es el mismo tile más
oscuro, como alternativa con `MB_LONG_GRASS`, en `data/tilesets/emerald.tres`.

## Prueba

`tests/test_wild_encounters.tscn`, en un proyecto nuevo:
- **Tablas:** las probabilidades de los huecos.
- **Hierba:** hierba y hierba oscura (con dobles), el repelente y la hierba que se mueve (al
  pisarla y apareciendo sola).
- **Agua:** surf en el estanque del pueblo, y pesca a tiempo, demasiado pronto y en agua que
  burbujea.
- **Combate de verdad:** la música de combate desde el encuentro, la transición y el combate
  salvaje.
