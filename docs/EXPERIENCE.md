# Experiencia

Al derrotar a un Pokémon rival, los Pokémon del equipo de la partida (`PlayerData.party`) ganan
experiencia y EV, y pueden subir de nivel en mitad del combate. Las reglas por defecto son las de
las últimas generaciones (Gen 7 a 9). Las fuentes son la implementación de Pokémon Essentials con
`MECHANICS_GENERATION = 9` (`Battle#pbGainExp` y `pbGainExpOne`) y la documentación de los juegos
(ver *Fuentes*).

## Activar o desactivar (la flag)
Por defecto está **activada**. Se puede apagar en dos sitios:
- **Todo el juego:** la propiedad del proyecto `nova_rpg/battle/exp_gain`. Nova la escribe en el
  `project.godot` de cada proyecto nuevo con valor `true`.
- **Un combate:** `BattleScene.exp_rules.enabled`. Las reglas son un `ExpRules`
  (`addons/nova_rpg/game/exp_rules.gd`) que se edita en el inspector de la escena de combate.
  Por ejemplo, un combate de exhibición sin experiencia.

La experiencia solo se gana si los dos están activos (`ExpRules.is_active()`).

## Quién la gana (participación)
- **Participantes:** los Pokémon del equipo que estuvieron **en el campo a la vez** que el rival
  derrotado y no se han debilitado. La escena lo apunta al leer el registro: cada vez que sale un
  Pokémon de cualquiera de los dos lados y al empezar cada turno, el Pokémon del jugador que hay
  en el campo queda como participante contra el rival que hay en el campo.
- **Debilitados:** no ganan nada, aunque hayan participado.

Según `ExpRules.share`, los demás:

| `share` | Generación | Participantes | El resto del equipo |
|---|---|---|---|
| `MODERN` (por defecto) | Gen 6-9: Repartir Experiencia siempre activo | 100 % cada uno, sin repartir | 50 % (`share_ratio`) |
| `SPLIT` | Gen 1-5 sin Repartir Exp. | Se reparte a partes iguales entre ellos | Nada |
| `OFF` | — | 100 % cada uno | Nada |

## Cuánta
```
a = nivel del rival × experiencia base del rival          (data/pokemon/exp_data.json)
a = a si participó, a × 0,5 si no (MODERN)
Fórmula escalada (Gen 5, Gen 7+):  exp = floor(a/5 × ((2L+10)/(L+Lp+10))^2,5) + 1
Sin escalar (Gen 1-4, 6):          exp = floor(a/7)
```
`L` es el nivel del rival y `Lp` el del Pokémon que gana. Con la fórmula escalada, uno de nivel
más bajo gana más.

**Multiplicadores** (en `ExpRules`):
- **Contra entrenadores:** ×1,5, solo hasta Gen 6 (`trainer_bonus`, apagado).
- **Huevo Suerte equipado:** ×1,5.
- **Amuleto Exp. en la mochila:** ×1,5.
- **Multiplicador global** (`multiplier`).

Un Pokémon de nivel 100 no gana experiencia, pero sí EV.

**EV:** todo el que gana experiencia (participante o no) gana también los EV del derrotado
(`GainEVs` de Gen 8+), hasta 252 por estadística y 510 en total.

## Curvas de crecimiento
`GrowthRate` (`addons/nova_rpg/game/growth_rate.gd`) tiene las seis curvas oficiales:
- `fast` (4n³/5)
- `medium` (n³)
- `parabolic` (medio lento: 6/5·n³ − 15n² + 100n − 140)
- `slow` (5n³/4)
- `erratic`
- `fluctuating`

Los datos de cada especie (experiencia base, curva y EV que da) salen de `PBS/pokemon.txt` y
`pokemon_forms.txt` de Essentials con `tools/rpg/build_pokemon_exp.py`, y van a
`data/pokemon/exp_data.json` (1164 especies y formas).

`PartyPokemon` usa la curva de su especie:
- `exp_at(nivel)`: experiencia total para estar en ese nivel.
- `exp_progress()`: lo que lleva del nivel actual, para la barra de experiencia.
- `add_exp`: suma experiencia y sube los niveles que toque. Los Caramelos Raros y los Caramelos
  Exp. también la usan.

## En el combate
Como Black 2 / White 2 (pokebw2 `src/ov167/btl_client.c`, `BattleClient_ScExpGain`). Tras «¡X se
debilitó!» (rival):
1. «¡X obtuvo N puntos de experiencia!» por cada participante.
2. **Barra de experiencia** (`BattleHud.animate_exp`): la del Pokémon que está en el campo se
   llena (`exp_fill_time` por barra entera) con `sound_exp` (`SEQ_SE_EXP`, que se corta al parar).
   La barra no se salta con A, como en B2W2.
3. **Por cada nivel:**
   - la barra llena suena (`sound_exp_full`, `SEQ_SE_EXPMAX`);
   - en su cuadro, el nivel nuevo, y los PS suben lo que sube el máximo;
   - el efecto de subida sobre el Pokémon (`level_up_animation`, la animación común `level_up`, sin
     su sonido);
   - «¡X subió al nivel N!» con la fanfarria (`sound_level_up`, `SEQ_ME_LVUP`). La música del
     combate se pausa y sigue al acabar;
   - A o B (o `level_up_wait_frames`, 80 fotogramas): se abre la **ventana de estadísticas** con lo
     que ha subido cada una («PS máx. +2»…);
   - A o B: pasa a los valores nuevos;
   - A o B: se cierra;
   - los movimientos de ese nivel, como `BattleClient_LearnMoveSeq` de B2W2 (`AprenderMovimiento`,
     ver *Aprender y olvidar movimientos* en `FICHA_POKEMON.md`): con hueco, «¡X aprendió Y!» con la
     fanfarria; con cuatro, «¿Quieres que olvide uno para aprender Y?» con el Sí / No del combate, la
     ficha en modo olvidar y «1, 2 y... ... ...», ¡Puf! (`SEQ_SE_KON`), «¡Puf! X olvidó Z.», «Y...»; o
     «¿Dejar de aprender Y?» y «X no aprendió Y.».
4. **Después del último nivel,** la barra sigue desde 0 hasta lo que sobra.
5. «¡Tus otros Pokémon también ganaron puntos de experiencia!» si los hay. Los que no están en el
   campo y suben de nivel tienen su mensaje, su fanfarria y su ventana, sin la barra ni el efecto
   (como en B2W2).
6. **Evolución:** sin el flag `battle_evolution`, al terminar el combate (antes del fundido de
   salida); con él, al momento, sin salir del combate (`docs/EVOLUTION.md`).

### La ventana de estadísticas
Es una escena propia, para darle el diseño que se quiera:
`scenes/battle/battle_level_up_window.tscn` (`BattleLevelUpWindow`). En la escena de combate es
el nodo `Hud/LevelUpWindow`. Si se quita, sirve `level_up_window_scene`.

| Qué | Dónde |
|---|---|
| Marco (color, borde, esquinas) | `Frame`, su StyleBox |
| Filas | `Frame/Margin/Rows`: un `HBoxContainer` por característica, en el orden PS, Ataque, Defensa, At. Esp., Def. Esp., Velocidad, con un Label `Name` y otro `Value` (fuente, color, sombra, tamaño) |
| Textos | `stat_names` (los nombres) y `gain_format` (`"+%d"`) |
| Posición y tamaño | En `battle_scene.tscn` (va a escala de la DS, ×2, a la derecha) |
| Entrar y salir deslizándose | `slide_time` (0 = de golpe, como B2W2) y `slide_offset` |
| Sonidos | `sound_open`, `sound_stats` y `sound_close` (en B2W2 es `SEQ_SE_MESSAGE`, que es mudo) |

**Desde código:** `await win.show_gains({...})`, `win.show_stats({...})` y `await win.close()`.

### Sonidos
`tools/battle/build_level_up_sounds.py` los saca de pokebw2:

| Archivo | Secuencia |
|---|---|
| `audio/me/level_up.ogg` | `SEQ_ME_LVUP` |
| `audio/sfx/battle/exp_gauge.ogg` | `SEQ_SE_EXP` |
| `audio/sfx/battle/exp_full.ogg` | `SEQ_SE_EXPMAX` |

**El nuevo nivel cuenta ya en el combate:** `BattleBagBridge.apply_level_up` le da al Pokémon del
simulador el nuevo nivel y los EV, recalcula sus estadísticas y suma a sus PS lo que crecen los
PS máximos.

**Señales:**
- `exp_gained(party_index, amount, participant)`
- `leveled_up(party_index, new_level)`

Solo ganan experiencia los Pokémon de la partida. Con el equipo aleatorio de la simulación no
hay a quién dársela.

## Qué falta
- **Movimientos aprendidos en combate:** se guardan en la partida, pero el Pokémon no los puede
  usar hasta el siguiente combate.
- **Experiencia al capturar** (Gen 6+): no hay captura todavía. `_award_exp(nombre)` de la escena
  de combate sirve para darla.
- **Pokémon de otro entrenador** (×1,5, o ×1,7 de otro idioma) **y afecto** (×1,2): `PartyPokemon`
  aún no guarda el entrenador original ni el afecto.

## Fuentes
- pokebw2: `src/ov167/btl_client.c` (`BattleClient_ScExpGain`), `src/ov167/btlv_scu.c`
  (`BtlvScu_LevelUpWin*`), `src/ov168/btlv_gauge.c` (barra y sus sonidos), `src/ov167/btl_string.c`
  (textos 0x10 y 0x11 del banco 0020).
- Pokémon Essentials: `Data/Scripts/028_Battle/004_Battle_ExpAndMoveLearning.rb`, `001_Settings/003_BattleSettings.rb`
  (`SCALED_EXP_FORMULA`, `SPLIT_EXP_BETWEEN_GAINERS`, `MORE_EXP_FROM_TRAINER_POKEMON`).
- [Bulbapedia: Exp. Share](https://bulbapedia.bulbagarden.net/wiki/Exp._Share): desde la Gen 6, no se reparte, y los que no
  participan ganan el 50 %.
- [Prima Games: Exp. Share en Escarlata/Púrpura](https://primagames.com/tips/can-you-turn-off-exp-share-in-pokemon-scarlet-and-violet-answered):
  siempre activo, no se puede apagar.
- [Serebii: fórmulas de experiencia](https://www.serebii.net/games/exp.shtml): fórmula escalada de Gen 5 y multiplicadores.
