# Ventana de habilidad del combate

Cuando se activa una habilidad (Sequía, Intimidación, Piel Tosca...), el combate enseña la ventana de
Pokémon Black 2 / White 2: una franja que entra deslizándose desde su lado con el nombre de la
habilidad y del Pokémon, y destella en blanco. Es un port de `BtlvScuAbilityWin` (pokebw2
`src/ov167/btlv_scu.c`), con sus gráficos y sonidos.

## Cómo se ve

1. **Entrada:** la franja entra deslizándose en 8 fotogramas, 18 px cada uno, con `SEQ_SE_SHOOTER`.
   La del jugador sale a la izquierda, a media altura, y entra por la izquierda. La del rival sale
   a la derecha, bajo su cuadro de PS, y entra por la derecha.
2. **Texto:** se escribe de izquierda a derecha, una columna de 8 px por fotograma.
3. **Destello:** la franja destella en blanco y vuelve a su color (`PaletteFade` de 16 a 0) con
   `SEQ_SE_DECIDE6`.
4. **Salida:** se queda `hold_time` segundos y se va. Si el mismo Pokémon activa otra habilidad
   mientras está, solo cambia el texto.

**El texto** sigue al mensaje 0x67 de B2W2, `{0}'s\n{1}` («Groudon's / Drought»). En español es
«Sequía / de Groudon» (clave `BATTLE_ABILITY_POPUP` de `translations/nova.csv`):
- la primera línea va arriba, sobre el campo; la segunda, dentro de la franja, pegada a la derecha;
- las dos líneas quedan escalonadas: la primera pasa al menos 12 px de donde empieza la segunda.

**Orden:** la cola del combate espera a que la ventana entre y destelle antes del efecto. La de
Sequía sale antes del sol, y la de Intimidación antes de «¡El Ataque de X bajó!».

## Cuándo sale

Con las líneas del simulador (Showdown) que nombran una habilidad:

| Línea | Ventana |
|---|---|
| `\|-ability\|p2a: Gyarados\|Intimidate\|boost` | Intimidación de Gyarados |
| `\|-weather\|SunnyDay\|[from] ability: Drought\|[of] p1a: Groudon` | Sequía de Groudon (el de `[of]`) |
| `\|-heal\|p1a: X\|…\|[from] ability: Water Absorb` | Absorbe Agua de X (sin `[of]`, el de la línea) |
| `\|-activate\|p2a: X\|ability: Sturdy` | Robustez de X |
| `\|-ability\|p1a: G\|Intimidate\|[from] ability: Trace\|[of] …` | Calco de G y después Intimidación de G |

Las líneas con `[silent]` no la sacan, y la misma habilidad del mismo Pokémon no se repite en
varias líneas del mismo efecto.

## Archivos

| Archivo | Qué es |
|---|---|
| `scenes/battle/battle_ability_popup.tscn` | La ventana (`BattleAbilityPopup`), a escala de la DS (144×32) |
| `scenes/battle/battle_scene.tscn` | Una por lado en `Hud`: `%PlayerAbility` y `%FoeAbility` (×2) |
| `graphics/ui/battle/ability/bar_player.png`, `bar_foe.png` | Las franjas (archivo btlv 0x1E3, paleta 0x1E4) |
| `audio/sfx/battle/ability_slide.ogg`, `ability_flash.ogg` | `SEQ_SE_SHOOTER` y `SEQ_SE_DECIDE6` |
| `data/text/abilities_es.json` | Nombres en español (`ItemEffects.ability_name()`), de `PBS/abilities.txt` |

`python3 tools/battle/build_ability_popup.py [ruta de pokebw2]` genera los gráficos y sonidos.
Los efectos de sonido se tocan desde sus secuencias con `tools/rpg/nds_sequence.py`, que comparte
con el menú de inicio.

## Personalizar

**En la escena de la ventana** (`BattleAbilityPopup`):
- `side`: jugador o rival.
- `text_format`: con `{pokemon}` y `{ability}`; `\n` separa las líneas.
- `bar_player` / `bar_foe`.
- Tiempos: `slide_time`, `slide_distance`, `reveal_time`, `flash`, `flash_time`, `hold_time`
  (0 = hasta `hide_popup()`) y `hide_time`.
- Colocación del texto: `line2_right`, `single_width` y `min_overlap`.
- Sonidos: `sound_slide` y `sound_flash`.
- Nodos editables: `%Bar`, `%Text` (recorta el texto mientras se escribe), `%Line1` y `%Line2`. El
  destello es el parámetro `flash` del shader de la escena.

**En la escena de combate:**
- Las ventanas se mueven o se cambian por otra escena en `Hud`.
- `show_ability_popups` las apaga.
- `ability_names` (id o nombre de Showdown → texto) cambia nombres.
- La señal `ability_shown(side, slot, pokemon, ability)` avisa de cada una.

**Desde código:**

```gdscript
await %PlayerAbility.show_ability("Groudon", "Sequía")
%PlayerAbility.hide_popup()
```

## Prueba

`tests/test_ability_popup.tscn` juega un combate de Groudon (Sequía) contra un Gyarados salvaje
(Intimidación) en un proyecto nuevo y comprueba:
- las dos ventanas, su texto, la entrada y el destello;
- que salen antes de sus efectos y que se van solas;
- la colocación del texto y el inglés;
- las líneas del simulador que las sacan.
