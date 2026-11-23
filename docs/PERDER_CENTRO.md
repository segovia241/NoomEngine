# Perder un combate y el Centro Pokémon

Como en Black 2 / White 2 (`../pokebw2`). Prueba: `tests/test_perder_centro.gd`.

## El Centro Pokémon (`scenes/maps/pokecenter.tscn`)

- **La enfermera** (`Enfermera`, local_id 1, tras el mostrador en la casilla (5, 3)): se le habla
  desde (5, 5) por encima del mostrador (el frente del mostrador tiene `MB_COUNTER` en
  `data/tilesets/unova_pokecenter.tres`). Su script es `PokemonCenter_EventScript_Enfermera` de
  `scripts/maps/pokecenter.pks` (global_2100 Script_1 de B2W2): «¿Quieres que descansen tus
  Pokémon?», se gira a la máquina, `dofieldeffect(FLDEFF_POKECENTER_HEAL)`, cura
  (`special(HealPlayerParty)`), `setrespawn` y «¡Esperamos volver a verte!».
- **La máquina** (`RpgFieldEffects.pokecenter_heal`; `event_pokemon_center.c`, EventPokeCenHeal):
  una Poké Ball por Pokémon cada 15 fotogramas con su sonido (`SEQ_SE_BOWA1`), 10 fotogramas después
  la fanfarria de curar (`SEQ_ME_ASA`, `audio/me/heal.ogg`) con las Balls brillando, y se quitan. Es
  el nodo `MaquinaCuracion` del mapa; sus seis `Marker2D` son los huecos de las Balls.
- **El PC** (`PC` y `PC_2`, invisibles delante de los ordenadores): `PokemonCenter_EventScript_PC`
  enciende el PC y abre las cajas con `special(ShowPokemonStorageSystemPC)` (la pantalla «pc» que
  registra `map_test.gd`: `StorageScreen`).
- Dos personas con las frases del Centro de Ciudad Gres de B2W2.

Otro Centro puede usar la misma enfermera con
`script_label = "res://scripts/maps/pokecenter.pks:PokemonCenter_EventScript_Enfermera"` y su propio
`MaquinaCuracion`. Los sonidos los saca `tools/rpg/build_pokecenter_sounds.py`. El mapa lo genera
`tools/rpg/town_builder.gd` (`_pokecenter_events`), pero se ha retocado a mano igual.

## Perder (`scripts/system/blackout.gd`, clase `Blackout`)

`event_battle_lose.c`, `battle_lose_message.c`, `respawn_zone.c`. La escena de combate, al perder
(`winner == "Rival"`, con `blackout_on_loss`), después de «¡A X no le quedan Pokémon…!», el dinero
perdido y «¡X se ha desmayado!» y del fundido a negro, llama a `Blackout.run`:

1. Sobre el negro sale el texto «X volvió corriendo a un Centro Pokémon…» (o «…a casa» si el sitio no
   tiene enfermera) y espera a A o B.
2. El equipo se cura y se va al sitio de reaparición (`PlayerData.respawn_scene`, `respawn_coords`,
   `respawn_facing`, `respawn_nurse`) con `GameState.return_*`: lo pone `setrespawn` (la enfermera,
   delante de ella) y, al empezar la partida, `NewGameIntro.finish` (el mapa donde empieza, en su
   llegada: casilla (-1, -1)). Sin sitio, el Centro de la plantilla (`Blackout.default_*`).
3. El script que pidió el combate no sigue (`NovaScript.pending` se borra) y el mapa llega como uno
   nuevo. Con enfermera, `NovaScript.arrival_script` lanza `PokemonCenter_EventScript_TrasPerder`
   (global_2000 Script_2: «Primero vamos a curar a tus Pokémon», la máquina y su consejo, distinto
   con medallas) con ella en `VAR_LAST_TALKED`.

Vale igual si el combate empezó en un mapa 2D, en uno 3D (`Mapa3DBW2` / `Campo3DBW2`) o desde un
script; el sitio de reaparición también puede ser un mapa 3D (sin script de llegada).

Los textos, el script y el sitio por defecto son `static var` de `Blackout`, para cambiarlos en un juego.

## Comandos de script nuevos

- `setrespawn` sin argumentos guarda también la enfermera (el objeto del script);
  `setrespawn(MAPA, X, Y[, DIR[, ENFERMERA]])`.
- `dofieldeffect(FLDEFF_POKECENTER_HEAL)` / `waitfieldeffect(FLDEFF_POKECENTER_HEAL)`.
- `special(ShowPokemonStorageSystemPC)`, `specialvar(VAR_RESULT, GetBadgeCount)`.
- `applymovement(VAR_LAST_TALKED, …)` (los ID de objeto pueden ser una var).
- `playse(SE_X)` suena `audio/sfx/field/x.ogg` si el mapa no define ese sonido.
