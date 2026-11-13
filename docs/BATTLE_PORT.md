# Port del simulador de Pokémon Showdown a GDScript nativo

Objetivo: replicar la lógica de combate de `pokemon-showdown/sim` en Godot, sin
Node, usando `Callable` para los callbacks de movimientos, habilidades, objetos
y condiciones. Código en `addons/nova_battle/`.

## Magnitud (referencia: pokemon-showdown @ 965a535)

| Origen | Líneas | Naturaleza |
|---|---|---|
| `sim/battle.ts` | 3428 | Núcleo: cola, eventos (`runEvent`, `singleEvent`), turnos |
| `sim/pokemon.ts` | 2319 | Estado del Pokémon, stats, boosts, volátiles |
| `sim/battle-actions.ts` | 2024 | Cálculo de daño, uso de movimientos, cambios |
| `sim/side.ts`, `field.ts`, `battle-queue.ts` | ~2100 | Elecciones, clima/terreno, orden de acciones |
| `data/moves.ts` | 21305 | Datos + callbacks por movimiento |
| `data/abilities.ts`, `items.ts`, `conditions.ts` | ~15000 | Datos + callbacks |
| `data/pokedex.ts`, `typechart.ts`, `natures.ts` | ~21700 | Datos estáticos |

Un port "completo" son ~100k líneas, se hace por fases y cada fase se verifica.

## Decisiones de diseño

- **Determinismo primero.** `BattlePRNG` replica bit a bit el PRNG de Showdown
  (sodium/ChaCha20 y Gen5). Mismo seed + mismos inputs => mismo combate.
- **Datos estáticos** (pokedex, tipos, naturalezas, campos no-callback de
  moves/abilities/items) se exportan a JSON con un script de conversión, no se
  reescriben a mano.
- **Callbacks** (`onBasePower`, `onHit`, ...) se escriben en GDScript como
  `Callable` registrados por id (`BattleMoves`, `BattleAbilities`, ...), con la
  misma firma de eventos que Showdown (`battle, target, source, effect`).
- **Protocolo de salida** igual al de Showdown (`|move|...`, `|-damage|...`)
  para poder comparar logs y reutilizar visores existentes.
- **Generación**: se empieza por Gen 9 (la base de `sim/`); los mods de
  `data/mods/genN` se añaden después como overrides.

## Fases

1. **Fundaciones** (hecho): `BattlePRNG` + `BattleUtils` (`trunc`, `modify`, `chain`).
2. **Datos** (hecho): `tools/battle/export_data.js` exporta Gen 9 a
   `addons/nova_battle/data/gen9/*.json`; `BattleDex` + clases `BattleType`,
   `BattleNature`, `BattleStats`, `BattleSpecies`, `BattleMove`, `BattleAbility`,
   `BattleItem`, `BattleCondition`.
3. **Modelo**: `BattlePokemon` (stats, boosts, estados, volátiles), `BattleSide`,
   `BattleField`.
4. **Motor de eventos**: `Battle.single_event/run_event/each_event`, prioridad y
   orden por velocidad, `BattleQueue`.
5. **Acciones y daño**: `BattleActions` (`use_move`, `get_damage`,
   `try_move_hit`, switches), fórmula de daño completa y modificadores.
6. **Condiciones y efectos**: estados (`brn`, `par`...), clima, terreno, hazards.
7. **Contenido por lotes**: movimientos / habilidades / objetos con callbacks,
   priorizados por uso (OU primero).
8. **Verificación diferencial**: mismos seeds y equipos en Showdown (Node) y en
   Godot, comparar los logs línea a línea. Es la prueba definitiva.
9. **Integración con Nova**: UI de combate y entidades del proyecto.

## Estructura del addon y distribución a proyectos nuevos

```
addons/nova_battle/
  sim/   battle_prng.gd  battle_utils.gd          (motor; irá creciendo)
  data/  battle_dex.gd  battle_type.gd  battle_nature.gd  battle_stats.gd
         battle_species.gd  battle_move.gd  battle_ability.gd  battle_item.gd
         battle_condition.gd
         gen9/  types natures species moves abilities items conditions callbacks (.json)
```

`scripts/executable/prepare_zip.gd` empaqueta `NovaTest` y `nova_battle`
(extensiones `gd` y `json`) en `_templates/nova_core.zip`, y
`NovaProjectManager.create_project` lo descomprime en `addons/` de cada proyecto
nuevo. **Tras cambiar el addon hay que regenerar el zip:**

```
godot --headless --editor --path . --script res://tools/battle/build_template.gd
```

Los proyectos ya creados no reciben el addon automáticamente (hay que copiarlo
o regenerarlos).

## Regenerar datos y fixtures (requiere Node)

```
node tools/battle/export_data.js        # datos Gen 9 -> addons/nova_battle/data/gen9
node tools/battle/gen_fixtures.js       # valores de referencia de Showdown real
```

Showdown debe estar compilado (`npm install && node build` en su carpeta).
Nota: `gen9customgame` usa `Math.trunc`; los formatos reales (`gen9ou`) usan
`>>> 0`. El port y los fixtures siguen el comportamiento de los formatos reales.

## Requisitos que faltan en esta máquina

- Node ya está instalado (v26). Showdown compilado en `../pokemon-showdown/dist`.

## Pruebas

```
tests/run_all.sh        # prng, núcleo vs Showdown, importador, proyecto nuevo
```

`test_battle_core` compara contra Showdown real: 5 510 combinaciones de tipos,
400 sets de stats (naturaleza y boosts), 500 casos de `modify`/`chain` y 5
semillas del PRNG.
