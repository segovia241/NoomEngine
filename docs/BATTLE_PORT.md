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

1. **Fundaciones** (hecho): `BattlePRNG` + pruebas con vectores independientes.
2. **Datos**: exportador a JSON (requiere Node, ver abajo) + `BattleDex` con
   `get_species/get_move/get_ability/get_item/get_type_effectiveness`.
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

## Requisitos que faltan en esta máquina

- `node` (>= 18) y `npm`: para exportar datos (fase 2) y para el test
  diferencial (fase 8). Instalar con `sudo pacman -S nodejs npm`.

## Pruebas

```
godot --headless --path . res://tests/test_battle_prng.tscn
```
