# Mecánicas especiales del combate

Megaevolución, Regresión Primigenia, Ultraexplosión, Movimientos Z, Dinamax/Gigamax y
Teracristalización: en qué juegos existen, cómo las decide el simulador y cómo se usan en la
escena de combate de la plantilla (`scenes/battle/battle_scene.tscn`).

## Cuándo están disponibles

| Mecánica | Juegos (generación) | Qué hace falta | Veces por combate | Cómo se activa |
|---|---|---|---|---|
| **Megaevolución** | X/Y, ROZA (Gen 6), Sol/Luna, USUL (Gen 7), Let's Go | Megapiedra equipada + Mega Aro (objeto clave) | Una por entrenador | Botón al elegir movimiento |
| **Mega-Rayquaza** | ROZA, Gen 7 | Conocer **Ascenso Draco**; no necesita Megapiedra. En Gen 7 no puede si lleva un Cristal Z | Comparte el límite de Mega | Botón |
| **Regresión Primigenia** | ROZA, Gen 7 | Kyogre con **Prisma Azul** o Groudon con **Prisma Rojo** | Automática | Al salir al campo, sin botón |
| **Movimientos Z** | Sol/Luna, USUL (Gen 7) | Cristal Z equipado + Pulsera Z; un movimiento del tipo del cristal (o el exclusivo de la especie) | Uno por entrenador | Botón: los movimientos pasan a su versión Z |
| **Ultraexplosión** | USUL (Gen 7) | Necrozma Melena Crepuscular / Alas del Alba con **Ultranecrozium Z** | Una | Botón (como la Mega) |
| **Dinamax** | Espada/Escudo (Gen 8), solo en puntos de poder (estadios, Incursiones) | Maximuñequera | Uno por entrenador, 3 turnos | Botón: los movimientos pasan a Movimientos Max |
| **Gigamax** | Espada/Escudo | Dinamax de un Pokémon con factor Gigamax | Igual que Dinamax | Igual que Dinamax (forma `-Gmax`) |
| **Teracristalización** | Escarlata/Púrpura (Gen 9) | Teraorbe cargado | Una por entrenador | Botón |

Las mecánicas no se mezclan entre generaciones. Gen 8 no tiene Megas ni Movimientos Z, y Gen 9
no tiene Dinamax. Lo decide el **formato** de Showdown del combate (`BattleScene.battle_format`):

| Formato | Mecánicas |
|---|---|
| `gen6…` | Mega, Primigenia |
| `gen7…` | Mega, Primigenia, Z, Ultraexplosión |
| `gen8…` | Dinamax/Gigamax |
| `gen9…` (el de la plantilla) | Teracristalización |

Dentro del formato, el simulador (port nativo de Showdown) decide en cada turno qué puede usar el
Pokémon activo. Lo comunica en la petición del jugador con estos campos: `canMegaEvo`,
`canMegaEvoX`/`canMegaEvoY`, `canUltraBurst`, `canZMove` (un movimiento Z o `null` por
movimiento), `canDynamax` (más `maxMoves`) y `canTerastallize`. Luego aplica la mecánica con la
elección `move N mega|megax|megay|ultra|zmove|dynamax|terastallize`.

## El botón de acción

En el menú de movimientos, si el Pokémon puede usar alguna mecánica este turno, aparece
`%ActionButton` (`scenes/battle/battle_action_button.tscn`):
- **Activar:** **Select** o un clic. Si hay varias (Mega X y Mega Y, por ejemplo), cada pulsación
  pasa a la siguiente y luego a ninguna.
- **Movimientos:** con Z o Dinamax activos, el menú enseña los Movimientos Z o Max.
- **Usar:** el movimiento elegido lleva la mecánica.

**Imagen por defecto:** el botón **ACCIÓN** de Essentials (`Graphics/UI/Battle/cursor_mega.png`,
copiado a `graphics/ui/battle/action_button.png`), con el estado apagado arriba y el activo
abajo. Se personaliza desde el inspector del botón:
- `textures`: imagen propia por mecánica.
- `tints`: tinte de la imagen por defecto.
- `names`: texto de la etiqueta.

La escena es sustituible por cualquier otra con `setup(kind, active)` y la señal `pressed`.

### Reglas y callbacks (en `BattleScene`)
- **Exports:** `allow_mega`, `allow_ultra_burst`, `allow_zmove`, `allow_dynamax`, `allow_tera`
  (quitan la mecánica en esa escena, pase lo que pase con los flags).
- **Flags de las mecánicas** (abajo): el modo de cada una y su objeto clave (`key_items`).
- **`mechanic_filter: Callable`:** `func(kind: String, request: Dictionary) -> bool`, para reglas
  propias. Por ejemplo, permitir el Dinamax solo en estadios:
  `battle.mechanic_filter = func(k, rq): return k != "dynamax" or en_estadio`.
- **Señales:**
  - `mechanic_available(kinds)`: al abrir el menú de movimientos.
  - `mechanic_toggled(kind, active)`.
  - `mechanic_triggered(kind, side, slot, info)`: cuando ocurre en el combate, de cualquier lado,
    con `kind` = `mega`, `primal`, `ultra`, `zmove`, `dynamax` o `tera`.

### Flags de las mecánicas (`MecanicasCombate`)
Cada mecánica tiene un flag del juego con tres modos. Se cambia en **DEBUG > Combate** (columna
«Mecánicas»: No / Normal / Forzada, la zona Dinamax, la carga del Teraorbe, «Dar objetos clave» y qué
se ofrecerá y por qué no), en los `.pks` con `setvar(VAR_MECANICA_*, modo)` (`docs/SCRIPTING_REFERENCIA.md`
§4) o en GDScript con `MecanicasCombate.set_modo("dynamax", 2)`. Va en la partida; el valor por defecto
es la propiedad del proyecto `nova_battle/mechanics/*` (1 si no está).

| Flag (GameFlags) | Var de los .pks | 1 = normal pide |
|---|---|---|
| `mecanica_mega` | `VAR_MECANICA_MEGA` | Mega Aro (`megaring`) |
| `mecanica_ultra` | `VAR_MECANICA_ULTRA` | Pulsera Z (`zring`) |
| `mecanica_zmove` | `VAR_MECANICA_Z` | Pulsera Z (`zring`) |
| `mecanica_dynamax` | `VAR_MECANICA_DINAMAX` | Maximuñequera (`dynamaxband`) **y** zona Dinamax |
| `mecanica_tera` | `VAR_MECANICA_TERA` | Teraorbe (`teraorb`) **con carga** |

- **0 = desactivada**, **1 = normal** (como en los juegos), **2 = forzada** (sin objeto, zona ni carga).
- **Zona Dinamax** (Espada y Escudo: solo en estadios, guaridas y la Liga): `RpgMap.dynamax_zone` en los
  mapas 2D (grupo «Lugar»), `"zona_dinamax": true` en el JSON de un mapa 3D, o `setflag(FLAG_ZONA_DINAMAX)`
  desde un script para un combate.
- **Carga del Teraorbe** (Escarlata y Púrpura): en modo normal, teracristalizar la gasta
  (`FLAG_TERAORBE_SIN_CARGA`); la recargan curar el equipo (`PlayerData.heal_party`: Centro Pokémon,
  `HealPlayerParty`, volver a casa tras perder) y `special(RecargarTeraorbe)`.
- **Lo que decide Showdown, siempre**: que el Pokémon pueda (Megapiedra, Cristal Z, especie, `teraType`,
  generación: la Tera solo en gen 9), una vez por combate y lado cada mecánica, y que un Pokémon no
  combine dos (no se dinamiza un Mega, un Primigenio, un Ultra ni uno con Cristal Z o que pueda
  megaevolucionar; no teracristaliza con Cristal Z o si puede megaevolucionar). Varias distintas en un
  mismo combate con Pokémon distintos, sí, como en National Dex.
- Solo filtran lo que se ofrece al **jugador**: el rival hoy no usa mecánicas (su bot va con
  probabilidad 0).
- Los objetos clave que Essentials no trae (Pulsera Z, Maximuñequera, Teraorbe) los añade
  `tools/rpg/build_items.py` (`EXTRA_ITEMS`); aún sin icono.
- Prueba: `tests/test_mecanicas_combate.gd`. Las pruebas de las animaciones (mega, Dinamax, dobles,
  efectos) las ponen todas en forzada.

### Qué se ve
| Mecánica | Animación | Cuadro de PS | Mensaje |
|---|---|---|---|
| Mega | La transición propia `MegaEvolutionEffect` (abajo); sin su escena, `mega_evolution` de Essentials | Icono Mega (`icon_mega.png`) | «¡X reacciona a la Megapiedra!» / «¡X ha megaevolucionado!» |
| Primigenia | `primal_kyogre` / `primal_groudon` | Icono Primigenio (`icon_primal_*.png`) | «¡Regresión Primigenia de X!…» |
| Ultraexplosión | `ultra_burst` | — | «¡Una luz deslumbrante emana de X!…» |
| Movimiento Z | `zpower` | — | «¡X se rodea de su poder Z!» |
| Dinamax/Gigamax | La transición propia `DynamaxEffect` (abajo): Ball gigante, sale gigante (`BattleStageView.set_dynamax`, ×`dynamax_scale`) con nubes eléctricas; aura mientras dura y encoge al acabar | — | «¡X se ha dinamizado!» / «…gigamaxizado!», y al acabar «…ha vuelto a su tamaño normal!» |
| Teracristalización | `rainbow_t` (destello arcoíris de Essentials) | «TERA <TIPO>» | «¡X se ha teracristalizado en tipo …!» |

Showdown escribe el cambio de forma (`detailschange`) antes de la línea de la mecánica. La escena
lo guarda y pone el sprite nuevo **después** de la animación.

### Transición de la megaevolución
`scenes/battle/mega_evolution_effect.tscn` (`scripts/battle/mega_evolution_effect.gd`,
`MegaEvolutionEffect`), en `mega_effect_scene` de la escena de combate. Tres pasos que la escena va
encadenando con sus mensajes:

1. **Oscurecer** (`darken`): el fondo y las bases se funden hacia `dim_color` (`dim_amount`) y los
   demás Pokémon pasan a `others_modulate`; el que megaevoluciona y los cuadros de PS no cambian.
   Aparece el símbolo Mega (`symbol_texture`) con su anillo arcoíris y rayos. Mientras, «¡X reacciona a
   la Megapiedra!».
2. **Envolver y cambiar** (`transform`): estelas elípticas orbitan al Pokémon (la mitad de atrás por
   detrás de él), cometas cruzan la pantalla curvándose hacia él, suben haces de luz desde el suelo y
   giran partículas en estela y destellos en estrella. El Pokémon se tiñe de lila con un contorno de luz
   (`tint_color`, `outline_*`), se vuelve blanco y una esfera de luz **por delante** crece hasta taparlo
   (`orb_cover`). Tapado del todo, cambia a la forma mega (el `detailschange` de Showdown): fogonazo
   blanco, onda expansiva y estallido de destellos (`burst_*`, `flash_time`, `shockwave_time`), y la
   nueva forma pierde el blanco (`reveal_time`). Sonidos: `PRSFX- Mega Evolution1/2.wav`.
3. **Volver** (`restore`): tras «¡X ha megaevolucionado!» vuelve la luz y el efecto se borra.

**Capas:** el efecto va en `BattleStageView.world` en dos capas con `z_index` absoluto: `Detras`, justo
por debajo del Pokémon y por encima de las bases (z 3), y `Delante` (`front_z`, 61), por encima de todo.
Todo se ajusta en el inspector de la escena del efecto. Sin animaciones de combate (Opciones), la forma
cambia sin transición. Prueba: `tests/test_megaevolucion.tscn`.

### Transición del Dinamax y del Gigamax
`scenes/battle/dynamax_effect.tscn` (`scripts/battle/dynamax_effect.gd`, `DynamaxEffect`), en
`dynamax_effect_scene` de la escena de combate. Como en Espada/Escudo, paso a paso:

1. **Frase del entrenador** (solo el jugador): entra la franja roja `scenes/battle/dynamax_cutin.tscn`
   (el mismo script que la de la mega, `MegaCutin`) debajo de la caja de mensajes y dice
   `dynamax_call_texts` (o `gigamax_call_texts` en el Gigamax), una página por texto, cada una
   esperando a A. Se editan en el inspector de la escena de combate.
2. **Oscurecer** (`darken`): el fondo y las bases se funden hacia rojo oscuro (`dim_color`,
   `dim_amount`) y los demás Pokémon pasan a `others_modulate`. La caja de mensajes se oculta durante
   toda la animación.
3. **Recoger** (`recall`): aparece la Poké Ball del Pokémon (la suya, `_ball_of`). Él se vuelve rojo
   (`recall_color`) y entra en ella encogiendo, siguiendo un haz de luz roja (`beam_width`).
4. **Cargar** (`charge`): la energía roja cae hacia la Ball en rayos largos y ordenados, como en la
   mega (`ray_*`, `energy_colors`). La Ball crece hasta `ball_grow` (×5) sacudiéndose cada vez más
   (`ball_shake`) y la rodea un brillo rojo (`glow_color`).
5. **Lanzar y salir gigante** (`burst`): la Ball sale hacia atrás girando y estalla (fogonazo y onda
   roja). Sale el Pokémon gigante (`set_dynamax`): crece de golpe desde la Ball envuelto en rojo, que
   pierde poco a poco (`red_glow`, `red_glow_time`). Sobre su cabeza se forman **nubes eléctricas
   procedurales**: dos anillos de nubes hechas de varios puffs suaves (cuerpo `cloud_dark`, luz
   `cloud_light` y brillo rojo por debajo `cloud_glow`) que giran despacio y suben y bajan. Las de la
   mitad de atrás van detrás del Pokémon. Entre ellas saltan **rayos** quebrados con alguna rama, que
   parpadean y acaban en un destello (`bolt_*`, sonido `sound_thunder`). La cámara se aleja
   (`camera_zoom_out`) centrada en él y tiembla (`camera_shake`). Luego, «¡X se ha dinamizado!».
6. **Volver** (`settle`): vuelve la luz y la cámara. El efecto **se queda** mientras dura el Dinamax:
   un contorno rojo que late (`aura_*`) y nubecitas eléctricas leves sobre la cabeza (`aura_clouds`,
   `aura_bolt_rate`).
7. **Encoger** (`shrink`), con el «-end» del simulador (a los 3 turnos o al retirarse): la energía
   roja lo envuelve, las nubes se deshacen, vuelve a su forma (si era Gigamax), encoge a su tamaño y
   pierde el rojo. Luego, «¡X ha vuelto a su tamaño normal!». Si se debilita dinamizado, el aura se va
   con él.

**Gigamax:** las mismas fases con otra variante (`gigantamax`): las nubes giran en **remolino** que se
cierra en espiral (`gmax_swirl`, `gmax_spiral`), más oscuras y rosadas (`gmax_cloud_*`), con rayos
magenta (`gmax_bolt_color`). Showdown no manda `detailschange` para el Gigamax, solo
`-start|…|Dynamax|Gmax`, así que la escena pone ella el sprite de `<Especie>-Gmax` bajo el estallido y
el de la especie base al encoger.

**Capas:** como la mega. `Detras` va justo por debajo del Pokémon y por encima de las bases (z 3), y
`Delante` (`front_z`, 61) por encima de todo. Todo se ajusta en el inspector. Sin animaciones de combate
(Opciones), o sin `dynamax_effect_scene`, crece y cambia de forma sin transición.

### Reglas del Dinamax (las aplica el simulador)
- **Una vez por combate** y por entrenador (`side.canDynamaxNow`), solo en formatos `gen8…`. No pueden
  las Megas, Primigenios, Ultra, los que llevan Cristal Z o pueden megaevolucionar, ni las especies
  `cannotDynamax` (Zacian, Zamazenta, Eternatus).
- **3 turnos** (condición `dynamax`: `turns = 3`, baja en el residual). Acaba antes si se retira
  (`onBeforeSwitchOut`).
- **PS:** al empezar, actuales y máximos × (1,5 + 0,05 × nivel Dinamax) (0-10). Al acabar, vuelve
  a sus PS máximos y los actuales en proporción (`getUndynamaxedHP`). El nivel sale de
  `PartyPokemon.dynamax_level`, que se pone en el simulador en `BattleBagBridge.apply_party_state`
  (el importador de sets no lee «Dynamax Level:»). Con 0 (sin dato) se queda el 10 de Showdown: ×2.
  La escena actualiza los PS máximos del jugador con el `-heal … [silent]` del simulador, sin la
  animación de curar. Si el combate acaba dinamizado, a la partida vuelven los PS sin multiplicar.
- **Movimientos:** los de daño pasan a su Movimiento Max del mismo tipo y los de estado a
  **Maxibarrera**. Si tiene factor Gigamax (`PartyPokemon.gigantamax` y la especie con
  `canGigantamax`), el de su tipo pasa a su **Movimiento G-Max** (Charizard: Gigallamarada). Un
  Pokémon con `gigantamax` cuya especie no lo tiene se dinamiza normal.
- **Inmunidades:** no retrocede, no lo pueden arrastrar (Rugido, Remolino: `-block`) y los movimientos
  de peso no le afectan.
- **Menú:** con el botón activo, o ya dinamizado, el menú enseña los Movimientos Max/G-Max con su
  nombre en español y su tipo (Maxibarrera, Normal). Showdown no tiene un campo «dinamizado»: lo es
  si la petición trae `maxMoves` sin `canDynamax` (`BattleScene.is_dynamaxed()`). Los nombres en español
  de los Movimientos Max y G-Max (WikiDex) están en `MAX_MOVES_ES` de `tools/rpg/build_items.py`, que
  los añade a `data/text/moves_es.json` (Essentials no los trae).

### Sprites Gigamax
De PokemonGodotPersonal, animados, con `tools/rpg/import_animated_sprites.py --species
charizard/gigantamax,…` → `animated/<especie>gmax/`: **Charizard, Pikachu, Eevee, Lapras, Snorlax y
Gengar**. `build_bw2_pokemon_sprites.py` los vuelve a traer al final (en `MEGAS`). Sin hoja propia, el
Gigamax usa la de la especie base.

### Sprites de las megas
B2W2 no tiene megas: vienen de PokemonGodotPersonal con `tools/rpg/import_animated_sprites.py
--species charizard/mega_x,lucario/mega` (con «especie/forma» solo se copia la forma; las hojas de B2W2
de la especie base no se tocan). `build_bw2_pokemon_sprites.py` las vuelve a traer al final (`MEGAS`),
porque borra `graphics/pokemon/animated/`.
- **Mega Charizard X**: hoja animada (111 fotogramas de 160×160) → `animated/charizardmegax/`.
- **Mega Lucario**: PokemonGodotPersonal no tiene hoja animada (su carpeta solo trae el icono); se usa el
  fijo de Essentials de 96×96 (`Pokemon_data_from_essentials/*/lucario/lucario_1/`) → `animated/lucariomega/`.

### Sprites de Essentials que se pueden usar
- **Copiados a la plantilla:** el botón ACCIÓN, el icono Mega y los iconos Primigenios.
- **Animaciones** (con sus hojas y sonidos): Mega (dos variantes), Primigenia de Kyogre y de
  Groudon, Ultraexplosión, Poder Z y PulseEvolution.
- **Otros sprites que trae Essentials:** formas Mega y Gigamax de los Pokémon
  (`Graphics/Pokemon/Front/<ESPECIE>_<forma>.png`, por ejemplo `CHARIZARD_1`, `PIKACHU_gmax`),
  para copiarlos cuando se importen todos los sprites. Sin sprite propio se usa el de la especie
  base.
- **Lo que no tiene:** botón ni icono de Movimiento Z, Dinamax ni Teracristalización, ni
  animaciones de Dinamax ni de Teracristalización. Para estas usamos el botón ACCIÓN con tinte, la
  transición propia del Dinamax (`DynamaxEffect`) y las animaciones de la tabla.

### Probarlo
`tests/test_battle_fx.gd` monta cuatro combates, uno por mecánica:
- `gen7randombattle`: Charizard con Charizardita X y Pikachu con Electrostal Z (Gigavoltio
  Destructor).
- `gen8randombattle`: Lucario con Dinamax.
- `gen9randombattle`: Garchomp con Teracristal Fuego.

En cada uno comprueba el botón, la elección, la señal y lo que se ve.

`tests/test_dinamax.tscn` prueba la transición del Dinamax con un Charizard Gigamax y con un Lucario
(marcado como Gigamax, pero su especie no lo tiene, así que se dinamiza normal). Comprueba la frase que
espera a A, las fases y capas, la Ball gigante, las nubes y los rayos, la cámara, la caja oculta, el
menú de Movimientos Max/G-Max, los PS ×2, los 3 turnos y que encoge. También que sin animaciones
cambia sin transición.

`PartyPokemon` tiene `tera_type` y `gigantamax` para el equipo del jugador. El objeto equipado
pasa al combate aunque no esté en la mochila base (cristales Z): se usa el del Dex de combate.
