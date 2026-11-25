# Elegir el Pokémon inicial

Como en Black 2 / White 2: en la partida nueva te dan una caja de regalo con tres Poké Balls; se abre,
miras a cada Pokémon, eliges uno y confirmas. En B2W2 es un evento delante de la casa del protagonista
(`res/field/scripts/aspertia_city.s`, `L_0538`): Bianca dice «¡Ta-chán! Aquí dentro está el Pokémon que
será tu compañero», fundido a negro, la pantalla de la caja (`callPoke3Select`, overlay 316
`src/ov316/psel.c`), fundido desde blanco, la fanfarria `SEQ_ME_POKEGET` con «¡X eligió a Y!», el
Pokémon al equipo a nivel 5 y «¿Quieres ponerle un mote?». El rival (Hugh) se queda luego con el que
tiene ventaja de tipo.

## Configurarlo (por proyecto)
`data/inicial/inicial.tres` (`ConfigInicial`, `scripts/system/inicial/config_inicial.gd`), en el
inspector:

| Campo | Qué es |
|---|---|
| `especies` | Los tres, de izquierda a derecha (ids o nombres del Dex; por defecto Snivy, Tepig, Oshawott) |
| `nivel`, `objeto`, `ball` | Cómo se recibe (5, nada, Poké Ball) |
| `rival_elige_ventaja` | El rival se queda con el que pega muy eficaz al tuyo (Planta → Fuego → Agua → Planta, con cualquier trío); si no, con el siguiente de la caja |
| `rival_especies` | Para fijarlo a mano: la especie del rival para cada elección (vacío = lo de arriba) |
| `var_eleccion`, `var_rival`, `flag_recibido` | Dónde se apunta: `VAR_STARTER_MON` (0-2), `VAR_RIVAL_STARTER` (el índice del rival) y `FLAG_RECEIVED_STARTER` |
| `texto_elige`, `texto_quieres`, `texto_tipo`, `texto_eligio`, `texto_mote` | Los textos (`texto_mote` vacío = no pregunta el mote) |

Desde código: `ConfigInicial.cargar()`, `especie(i)`, `nombre(i)`, `tipo(i)`, `indice_rival(i)`,
`especie_rival(i)` y `dar(i)` (da el Pokémon al equipo o al PC y apunta las variables).

## Dónde se elige
- **En la presentación** (por defecto): el paso `IntroStepStarter` de `new_game_intro.tscn`, tras el
  nombre (`docs/NEW_GAME_INTRO.md`). Parámetros: `config` (vacío = el del proyecto), `lines` (lo que
  se dice antes), `fade_frames`, `scene`. Se quita o desactiva como cualquier paso, p. ej. para
  hacerlo con un script en el mapa.
- **En un script** (`.pks`), como el evento de B2W2, con el comando `choosestarter`:

  ```
  script Casa_Caja {
      lock
      msgbox("¡Ta-chán! Aquí dentro está el Pokémon que será tu compañero.")
      choosestarter
      msgbox("¡{STR_VAR_1} y tú hacéis muy buena pareja!")
      release
  }
  ```
  Abre la caja, da el Pokémon, la fanfarria con «¡X eligió a Y!» y el mote en la caja de mensajes del
  mapa. Pone `VAR_RESULT` (0, 1 o 2), `VAR_STARTER_MON`, `VAR_RIVAL_STARTER`, `STR_VAR_1` (el elegido) y
  `STR_VAR_2` (el del rival). Lo hace la pantalla «starter» que registra el mapa
  (`NovaScript.register_screen("starter", EleccionInicial.open_for_script)` en `map_test.gd`).
- **Desde código**: `var e := EleccionInicial.open_overlay(self)`, `var i: int = await e.elegido` y
  `await EleccionInicial.recibir(self, config, i, ui)` (con `ui` como en `AprenderMovimiento`: "decir" y
  "preguntar").

## La pantalla (`EleccionInicial`, `scenes/system/eleccion_inicial.tscn`)
Lo de `PselSeq_Main`, paso a paso:
1. **La caja se abre** (`PSEL_MAIN_STEP_INTRO`, 278 fotogramas): en el 160 suenan
   `SEQ_SE_SW_BELLBOX_01` y `_02` con un destello blanco, en el 162 salen las Balls, en el 202
   `_BELLBOX_03`.
2. «**Elige un Pokémon.**» mientras aparecen los tres en el escenario, atrás y pequeños.
3. **Elegir** (`PSEL_MAIN_STEP_CHOOSE`): empieza sin ninguno (el modo táctil); la primera tecla elige el
   del medio y enseña la mano; izquierda / derecha (sin dar la vuelta). Al elegir uno, su Pokémon salta
   al frente en dos saltos (`sPselPokeMoves`: atrás, en medio, delante, escala 8/16, 12/16 y 16/16), los
   otros vuelven atrás oscurecidos (`palDark`) y el fondo toma el color de esa Ball
   (`sPselBGPaletteFiles`); al llegar, «**Pokémon de tipo X / Nombre**» y su grito. Con el ratón: un
   clic en una Ball la elige y otro en la misma confirma.
4. A: «**¿Es este el Pokémon que quieres?**» con la Ball que crece (la cámara se acerca) y Sí / No. No:
   vuelve a 2. Sí: `SEQ_SE_SDEMO_03`, la Ball sale volando y la pantalla se funde a negro.

En B2W2 la caja es la pantalla táctil y el escenario la de arriba; en los 640 × 360 de Nova van juntas:
el escenario (×2) detrás, las Balls arriba con la mano y la banda negra con el texto abajo
(`PselBand_LoadScreens`). Todo en el inspector de la escena: tiempos, disposición, oscurecido, sonidos.
Los Pokémon son sus sprites de combate (`SpeciesSprites`), así que vale cualquier trío (el arte propio de
Snivy, Tepig y Oshawott de psel no se usa).

Recursos: `python3 tools/rpg/build_bw2_inicial.py` (`res/graphics/psel` y `res/sound` de pokebw2):
`graphics/ui/inicial/fondo_0..3.png` (el escenario de 8 bpp, 16.png con 19.nscr y 20.nscr, con la paleta
de cada Ball y la de ninguna), `cursor_*.png` + `cursor.json` (la mano, 17.png / 24.ncer / 28.nanr),
`audio/sfx/ui/inicial_caja_1..3.ogg`, `inicial_elegido.ogg` y `audio/me/pokemon_get.ogg`.

## Qué falta
- La caja y las Balls en 3D con la cámara que sigue su curva (`PSEL_ARC_BOX_NSBMD`, `CAMERA_CURVE`): aquí
  son las Balls en 2D.
- Bianca, su casa y el rival del ejemplo: el evento de la plantilla está en la presentación.

Prueba: `tests/test_eleccion_inicial.gd` (y el paso en `tests/test_new_game_intro.gd`).
