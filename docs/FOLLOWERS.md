# Seguidores en el mapa

El jugador puede llevar detrás:
- un **NPC acompañante**, como Cheren o Matís en las rutas de Black 2 / White 2;
- **Pokémon del equipo**, como en HeartGold/SoulSilver.

Van en fila, cada uno detrás del anterior: jugador → NPC → Pokémon 1 → Pokémon 2…

## Qué hay en B2W2 (pokebw2)
B2W2 no tiene Pokémon que sigan al jugador. Sí tiene dos piezas que Nova reutiliza:
- **NPC acompañante** (`src/ov012/pair_sys.c`):
  - Un script convierte un NPC en seguidor con `ActorPairSet` y lo suelta con `ActorPairEnd`.
  - Se mueve con `MOVE_CODE_FOLLOW_PLAYER` (`src/ov036/field_actor_movecode_pair.c`): cuando el
    jugador cambia de casilla, da un paso hacia la que dejó copiando su orden de movimiento (correr
    pasa a andar rápido).
  - Se actualiza justo después del jugador (prioridad +1), así que da el paso en el mismo
    fotograma.
  - Una flag (`0x966`) y una variable (`0x4043`) guardan quién te sigue. Si es persistente, vuelve a
    aparecer detrás del jugador al cambiar de mapa (`TryRespawnFollowActor`); si no, se acaba
    (`ShutdownFollowWork`).
  - Puede combatir a tu lado en dobles (`ActorPairGetTrID`).
- **Sprites de Pokémon para el mapa** (`res/field/actors/pokemon/`, tabla `TPOKE`): 620 sprites
  de 546 especies. En B2W2 solo se usan en los Claros ocultos y en el Bosque Zona Nexo.

## Pokémon seguidores
**Cuántos:** los primeros Pokémon del equipo con PS (los debilitados y los huevos no salen), hasta
el valor `followers` (0 a 6).
- Se cambia en el menú **DEBUG > Flags** (un SpinBox) y se guarda con la partida.
- Valor por defecto: la propiedad del proyecto `nova_rpg/overworld/followers` (1).
- Desde el código: `GameFlags.value("followers")` y `GameFlags.set_value("followers", 3)`.
  `GameFlags.define_int(...)` define otros valores enteros.

**Cuándo se actualiza la fila:** al entrar en el mapa y al cerrar la mochila, el DEBUG o la
Pokédex. Si un Pokémon se debilita, deja de salir. Llama a `map.followers.refresh()` si cambias
el equipo por otro camino.

**Movimiento** (`ObjectEvent.start_following`):
- Cada seguidor pisa la casilla que deja el de delante, a su misma velocidad (andar, correr, bici,
  deslizarse).
- Si se queda atrás, va un punto más rápido para alcanzarlo.
- Salta los bordillos detrás del jugador.
- Si el líder aparece lejos (teletransporte), aparece en su casilla.
- **Media vuelta:** los seguidores no bloquean al jugador; el jugador les pasa por encima. La fila
  se pliega unos pasos y vuelve a quedar recta, como en RPG Maker.
- **Surf:** mientras el jugador hace Surf se ocultan. Al bajar salen a su lado, en tierra.
- **Al aparecer:** detrás del líder; si no se puede, a un lado o delante (sin colisión, a su altura,
  sin agua). Si no hay sitio, ocultos en su casilla hasta que se mueva.
- **Parados:** se mueven en el sitio, como en HGSS.

**Al hablarles:** «X parece contento de ir contigo.». Se cambia con
`map.followers.pokemon_message = func(pkmn): return "..."`.

**Por mapa:** `RpgMap.party_followers = false` los desactiva en ese mapa (interiores
pequeños, por ejemplo).

## En los mapas 3D de B2W2
`Seguidor3DBW2` (`scripts/maps3d/seguidor3d_bw2.gd`) hace lo mismo en un mapa 3D (`Mapa3DBW2`):
- Lo crea y mueve `Campo3DBW2` (`refrescar_seguidores`, `colocar_seguidores`, `_mover_seguidor`):
  los mismos Pokémon (`RpgFollowers.eligible`, `GameFlags «followers»`) con su hoja de mapa, dibujados
  como el jugador (billboard a escala entera, sombra).
- Pisa la casilla que deja el de delante a su misma velocidad; parado, se mueve en el sitio.
- El jugador le pasa por encima; los NPC no. Al hablarle: «X parece contento de ir contigo.».
- Con Surf se oculta; sale en la primera casilla de tierra que deja el jugador al bajar.
- Se rehace al entrar en el mapa y al soltar el campo (mochila, DEBUG, PC...). Por mapa:
  `Mapa3DBW2.pokemon_seguidores = false`.
- Prueba: `tests/test_suelo3d_bw2.gd`.

## Hojas de mapa de los Pokémon
`graphics/pokemon/overworld/<id>/` lleva **las mismas variantes que sus sprites de combate**
(`graphics/pokemon/animated/<id>/`):

| Combate | Mapa |
|---|---|
| `front.png` | `ow.png` |
| `front_shiny.png` | `ow_shiny.png` |
| `front_female.png` | `ow_female.png` |
| `front_female_shiny.png` | `ow_female_shiny.png` |

**Formato:** 6 fotogramas cuadrados en fila, de 32×32 (64×64 los Pokémon grandes): abajo ×2,
arriba ×2, izquierda ×2. La derecha es la izquierda volteada. `OverworldSprites` los traduce a las
imágenes de la tabla de animación de Esmeralda (`STANDARD`).

**Qué hoja usa** (`OverworldSprites.path(especie, variocolor, hembra)`): la de hembra o la
variocolor si la hay; si no, la más cercana. Una forma sin hoja usa la de su especie base.

**Importar** (`tools/rpg/import_overworld_sprites.py`):
- **Fuente principal:** PokemonGodotPersonal (`overworld.png` y `overworld_shiny.png`), con todas
  las generaciones.
- **Hembras:** las de pokebw2 (`<especie>_female`: Pikachu, Garchomp, Hippowdon…), reordenadas. Su
  variocolor se pinta con los colores que cambia la variocolor del macho, comparando pixel a pixel.
- **Variantes que faltan:** se copian de la más cercana, para que siempre haya las mismas hojas
  que en combate.
- **Formas:**
  - Las que pueden salir al mapa (las gorras de Pikachu, por ejemplo) copian la hoja de su especie
    base.
  - Las que solo existen en combate (Mega, Gigamax, Primigenia) no llevan hoja.

```
python3 tools/rpg/import_overworld_sprites.py                          # especies de la plantilla
python3 tools/rpg/import_overworld_sprites.py --dest RUTA_DEL_PROYECTO  # las que tengan sprite de combate
```
Los sprites de combate ya no salen de PokemonGodotPersonal sino de B2W2
(`tools/rpg/build_bw2_pokemon_sprites.py`); las hojas de mapa de la plantilla se quedan como estaban. Los ids de las formas son
los de Showdown: `linoone/galarian` pasa a `linoonegalar` y `pikachu/world_cap` a
`pikachuworld`.

## NPC acompañante (pair_sys)
```gdscript
map.followers.pair_set(npc, true, "id_entrenador")   # ActorPairSet: persistente, aliado en combate
map.followers.pair_set_move_enable(false)            # ActorPairSetMoveEnable: quieto en una escena
map.followers.pair_trainer()                         # ActorPairGetTrID
map.followers.pair_end(RpgConst.MOVEMENT_TYPE_FACE_DOWN)  # ActorPairEnd: se queda donde está
```
- **Cuántos:** solo uno a la vez. Va detrás del jugador, delante de los Pokémon.
- **Al emparejarlo:** sigue desde donde está.
- **Guardado:** en la partida (`PlayerData.npc_follower`).
- **Al volver a su mapa** (después de un combate, por ejemplo): vuelve el mismo nodo, detrás del
  jugador.
- **En otro mapa:**
  - si es persistente, aparece una copia con el mismo gráfico y mensaje (el gráfico tiene que ser
    un `.tres` guardado);
  - si no, se acaba.

**En el mapa de prueba:** el NPC **Acompañante** se une al hablarle y se queda al volver a hablarle.

## Fuentes
- pokebw2:
  - `src/ov012/pair_sys.c`, `src/ov036/field_actor_movecode_pair.c`,
    `src/ov036/field_actor_movedata.c`, `src/ov012/field_actor.c`;
  - `src/system/tpoke_data.c` y `res/field/actors/pokemon/`.
- PokemonGodotPersonal: `assets/graphics/animatedPokemonSprites/<especie>/overworld*.png`.
