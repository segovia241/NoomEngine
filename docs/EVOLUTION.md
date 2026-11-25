# Evolución

## Árboles de evolución (recursos editables)
Cada familia es un `EvolutionTree` en `data/evolutions/<raíz>.tres` del proyecto (422 familias),
por ejemplo `eevee.tres` o `charmander.tres`. Se edita en el inspector de Godot:
- **`evolutions`:** las ramas (`Evolution`). Cada una tiene especie origen (`species`), especie
  destino (`into`), método (`method`), parámetro (`parameter`: nivel, objeto, movimiento, tipo,
  especie, lugar o número) y una nota.
- **`megas`:** los cambios de forma en combate (`MegaEvolution`), con la forma, el tipo (`mega`,
  `primal`, `ultra` o `gigantamax`) y el objeto (Megapiedra, Prisma) o movimiento (Ascenso Draco)
  que necesita. Ver `docs/BATTLE_MECHANICS.md`.

**Una especie propia:** se crea un `EvolutionTree` nuevo en esa carpeta (clic derecho > Create
New > Resource > EvolutionTree) y se le añaden sus ramas. `EvolutionTree.for_species(id)` lo
encuentra solo.

**Regenerar** desde el Dex de combate (datos de Showdown con los métodos de Essentials):
`godot --headless --path . --script res://tools/rpg/build_evolutions.gd` (en Nova).

## Métodos de evolución
Son los de Pokémon Essentials (`GameData::Evolution`), que cubren todos los de los juegos
oficiales. Su parámetro va en `parameter`.

| Grupo | Métodos | Cuándo se comprueba |
|---|---|---|
| **Nivel** | `Level`, `LevelMale`/`Female`, `LevelDay`/`Night`/`Morning`/`Afternoon`/`Evening`, `LevelRain`/`Sun`/`Snow`/`Sandstorm`/`NoWeather`, `LevelDarkInParty`, `LevelCycling`/`Surfing`/`Diving`/`Darkness` | Al subir de nivel |
| **Estadísticas y personalidad** | `AttackGreater`, `DefenseGreater`, `AtkDefEqual` (Tyrogue); `Silcoon`, `Cascoon` (Wurmple); `Ninjask` y `Shedinja` (Nincada: Shedinja aparece si hay hueco en el equipo y una Poké Ball) | Al subir de nivel |
| **Amistad** | `Happiness` (amistad ≥ 220, la de B2W2; `Evolutions.happiness_threshold` lo cambia: 160 desde la Gen 8), `HappinessMale`/`Female`/`Day`/`Night`, `HappinessMove`, `HappinessMoveType` (Sylveon: un movimiento Hada), `HappinessHoldItem`, `MaxHappiness`, `Beauty` | Al subir de nivel |
| **Objeto equipado** | `HoldItem` (+ `Male`/`Female`), `DayHoldItem`, `NightHoldItem`, `HoldItemHappiness`. El objeto se gasta al evolucionar | Al subir de nivel |
| **Movimiento, equipo y lugar** | `HasMove`, `HasMoveType`, `HasInParty` (Mantyke con Remoraid), `Location`, `LocationFlag` (`Magnetic`: Magneton y Nosepass; `MossRock`: Leafeon; `IceRock`: Glaceon), `Region` | Al subir de nivel |
| **Belleza** | `Beauty` (condición «belleza» ≥ parámetro, `PartyPokemon.contest`) | Al subir de nivel |
| **Objeto usado** | `Item` (piedras evolutivas), `ItemMale`/`Female` (Piedra Alba), `ItemDay`/`Night`, `ItemHappiness` | Al usarlo desde la mochila |
| **Intercambio** | `Trade`, `TradeMale`/`Female`/`Day`/`Night`, `TradeItem` (con objeto equipado, que se gasta), `TradeSpecies` (Karrablast ↔ Shelmet) | Al intercambiar (`Evolutions.trade_target`) |
| **Contadores** | `LevelWalk` (1000 pasos en el equipo: Pawmot, Brambleghast), `LevelUseMoveCount` (20 veces Puño Furia, Asalto Barrera o Mil Púas Tóxicas), `LevelRecoilDamage` (294 PS de retroceso: Basculegion, macho o hembra), `LevelDefeatItsKindWithItem` (3 Bisharp con el Distintivo de Líder: Kingambit), `LevelCoins` (999 monedas, ctx `coins` o `PlayerData.coins`; se gastan) | Al subir de nivel, con `PartyPokemon.evo_counters` |
| **Después del combate** | `BattleDealCriticalHit` (3 golpes críticos en un combate: Sirfetch'd), `AfterBattleCounter` (49 PS perdidos sin debilitarse: Runerigus) | Al terminar el combate (`Evolutions.after_battle_target`) |
| **Eventos** | `Event` (Milcery, Kubfu) | Cuando lo pide el juego (`Evolutions.event_target(pkmn, valor)`) |

El contexto (`ctx`) dice la hora, el clima, el lugar, las marcas de lugar, el equipo, la mochila y
las monedas; `Evolutions.game_context()` lo rellena con la partida y el mapa actual (lo usan el
combate y los objetos). Sin hora (`time`), día y noche son los de la estación de B2W2
(`IsDayPeriodNight`: `CaptureCalc.is_night(estación, hora)`; `season` y `hour` los cambian).

### Como B2W2 (`CheckEvolveSpecies`, pokebw2 `src/system/evolution_check.c`)
- **Piedra Eterna:** no evoluciona por nivel ni por intercambio (con objetos sí), salvo Kadabra. Si
  el Pokémon que llega a cambio la lleva (ctx `trade_partner`), Karrablast y Shelmet no evolucionan.
- **Amistad:** 220.
- **Wurmple:** la parte alta de su personalidad (`PartyPokemon.personality`) % 10 < 5 da Silcoon.
- **Lugar:** en B2W2 Magneton y Nosepass evolucionan en la Cueva Electrolito, Eevee en Leafeon junto
  a la Roca Musgo del Bosque Azulejo y en Glaceon junto a la Roca Hielo del Monte Tuerca. Cada mapa
  dice sus marcas en `RpgMap.evolution_flags` (inspector, grupo «Lugar»: `Magnetic`, `MossRock`,
  `IceRock`); al entrar quedan en `Evolutions.location` y `location_flags`. Las ramas de B2W2 se
  añaden a las de los datos modernos (las piedras siguen valiendo; `tools/rpg/build_evolutions.gd`,
  `B2W2_LOCATION_EVOLUTIONS`).

### Contadores
`PartyPokemon.evo_counters` (se guarda con la partida): `steps`, `move:<id>`, `recoil` y
`crest:<objeto>`. Los suben:
- **El mapa:** cada paso, `PlayerData.count_step()` (todos los del equipo que no estén debilitados).
- **El combate, al terminar:** `BattleBagBridge.record_battle_counters()` lee el registro del
  simulador: movimientos usados, PS de retroceso, rivales de su especie con su mismo objeto que
  debilita. Devuelve también los golpes críticos y los PS perdidos en ese combate para
  `after_battle_target`.
- **Desde código:** `Evolutions.count(pkmn, clave, n)`.
Al evolucionar, los contadores del método se gastan.

**Prioridad:** gana la primera rama que se cumple, en el orden del árbol. Por ejemplo, un Eevee
con amistad alta y un movimiento Hada es Sylveon aunque sea de noche, como en los juegos modernos.

## API
```gdscript
var evo := Evolutions.level_up_target(pkmn, ctx)     # tras subir de nivel (o null)
var evo := Evolutions.item_target(pkmn, &"firestone") # al usar un objeto
var evo := Evolutions.trade_target(pkmn, "shelmet", {"trade_partner": otro})   # al intercambiar
var evo := Evolutions.after_battle_target(pkmn, {"crits": 3})   # al terminar un combate
var evo := Evolutions.event_target(pkmn, "urshifurapidstrike")  # un evento del juego
var ctx := Evolutions.game_context()                   # equipo, mochila, monedas y lugar
var result := Evolutions.evolve(pkmn, evo, ctx)        # la aplica sin escena
var scene := EvolutionScene.open_overlay(self, pkmn, evo, ctx)
var evolved: bool = await scene.finished
```
`Evolutions.evolve` hace lo siguiente:
- cambia la especie y la habilidad (mismo hueco);
- conserva el daño recibido;
- gasta el objeto equipado si el método lo pide;
- enseña sus **movimientos de evolución** (los de «nivel 0» de los datos, desde la Gen 7) y los de
  su nivel actual (en B2W2, solo estos), si tiene hueco; los que no caben quedan en `result["aprender"]`
  y la escena de evolución los ofrece con `AprenderMovimiento` (olvidar uno en la ficha o desistir);
- gasta los contadores del método (y las monedas de `LevelCoins`);
- crea a Shedinja si corresponde.

## Escena de evolución
`scenes/evolution/evolution_scene.tscn` (`EvolutionScene`). Usa los recursos de B2W2
(`pokebw2 res/graphics/evolution_demo`): rayas del fondo, brillo, destellos, rayos y anillos. La
música es de Essentials (`BGM/Evolution`, `ME/Evolution start` y `success`). Se generan con
`tools/rpg/build_evolution_assets.py`.

**Secuencia** (la de `evolution_demo_view.c` de B2W2):
1. El Pokémon grita: «¿Eh? ¡X está evolucionando!».
2. Se vuelve blanco.
3. Su silueta y la de la nueva forma se alternan cada vez más rápido, entre destellos, rayos y
   anillos.
4. Destello blanco, aparece la nueva forma, se le quita el blanco y grita.
5. «¡Enhorabuena! ¡Tu X ha evolucionado en Y!», y los movimientos nuevos.

**Cancelar con B:** en las evoluciones por nivel, si el flag `evolution_cancel` está activado.
Las piedras no se cancelan.

**Personalizar** (inspector de la escena):
- colores del fondo, de las rayas, del brillo y de las partículas;
- texturas de destello, rayo y anillo;
- escala del sprite;
- música y jingles;
- número de pasos y velocidad de la metamorfosis;
- tiempos de blanqueo y de los mensajes;
- textos.

Los nodos (`%Background`, `%Stripes`, `%Glow`, `%Before`, `%After`, `%Flash`, `%MessageLabel`…)
se mueven y se cambian en el editor.

**Callbacks:**
- Señales `started`, `canceled`, `evolved(pkmn, de, a)`, `move_learned(pkmn, movimiento)` y
  `finished(evolucionó)`.
- `before_evolve: Callable`: `func(pkmn, evo) -> bool`; con `false`, se impide (Piedra Eterna,
  por ejemplo).
- `custom_sequence: Callable`: `func(scene)` con `await`, para sustituir la metamorfosis por otra
  animación.

**Abierta sola** (F6 o la pestaña Escenas de Nova): enseña a Eevee evolucionando con la Piedra
Fuego.

## Dónde se evoluciona
- **Mochila:** piedras evolutivas (`ItemEffects`, efecto `evolution_item`) y Caramelo Raro y
  Caramelos Exp. (si llegan al nivel). La mochila abre la escena de evolución y después vuelve a
  la lista.
- **Combate, al subir de nivel por experiencia:**
  - **Flag `battle_evolution` activado:** evoluciona en ese momento. La escena aparece encima del
    combate. El Pokémon del simulador cambia de especie, tipos, estadísticas y habilidad (y de
    nombre si no tiene mote), y cambian su sprite y su cuadro de PS
    (`BattleBagBridge.apply_evolution`, señal `evolved_in_battle`).
  - **Flag desactivado (por defecto, como en los juegos):** queda apuntado y evoluciona al terminar
    el combate, antes de volver al mapa. Los debilitados no evolucionan.
  - **Al terminar** también se cuentan los contadores del combate y se miran las evoluciones de
    después del combate (Sirfetch'd, Runerigus).
- **Menú DEBUG > Pokémon:**
  - un desplegable con las ramas del Pokémon elegido;
  - «Evolucionar», que fuerza una evolución con la escena sin comprobar condiciones;
  - «Kit Eevee + piedras», que añade un Eevee de nivel 25 y una de cada piedra que le sirve.

## Flags (GameFlags)
Se cambian en el menú DEBUG > Flags y se guardan con la partida.

| Flag | Propiedad del proyecto | Por defecto |
|---|---|---|
| `exp_gain` | `nova_rpg/battle/exp_gain` | Sí |
| `exp_share` | `nova_rpg/battle/exp_share` | Sí |
| `battle_evolution` | `nova_rpg/battle/evolution_in_battle` | No |
| `evolution_cancel` | `nova_rpg/evolution/can_cancel` | Sí |
| `battle_camera` | `nova_battle/camera/enabled` | Sí |

Flags propios del juego: `GameFlags.define("mi_flag", "nova_rpg/flags/mi_flag", false, "Texto")`.

## Sprites de prueba
La plantilla trae los sprites y gritos de la familia de Eevee (además de las 6 especies de
muestra) para probar las piedras. Los demás Pokémon se ven como silueta hasta importar sus
sprites.

## Fuentes
- Pokémon Essentials: `Data/Scripts/025_Hardcoded data/008_Evolution.rb` y `PBS/pokemon.txt`.
- pokebw2: `src/ov284/evolution_demo*.c` y `res/graphics/evolution_demo/`.
- [Bulbapedia: Methods of evolution](https://bulbapedia.bulbagarden.net/wiki/Methods_of_evolution) ·
  [Pokémon Database: evolution guide](https://pokemondb.net/evolution).
