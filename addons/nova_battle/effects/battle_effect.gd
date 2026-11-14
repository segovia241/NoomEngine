class_name BattleEffect
extends Resource
## Componente de efecto reutilizable (sin código propio en el movimiento/habilidad/objeto).
##
## Se añade al array `effects` de cualquier BattleEventEffect (movimiento, habilidad,
## objeto, condición o especie). El motor lo trata igual que a los manejadores del
## propio resource: busca métodos con el nombre del evento de Showdown en snake_case.
##
##   Showdown            GDScript
##   onBasePower      -> func on_base_power(battle, base_power, source, target, move)
##   onModifyAtk      -> func on_modify_atk(battle, atk, attacker, defender, move)
##   onResidual       -> func on_residual(battle, pokemon, source, effect)
##   basePowerCallback-> func base_power_callback(battle, source, target, move)
##
## Reglas (las mismas que Showdown):
## - El primer argumento siempre es `battle` (el `this` de Showdown). Durante el evento
##   `battle.effect` es el efecto dueño (la habilidad, el objeto...) y
##   `battle.effect_state` su estado.
## - Devolver `null` equivale a no devolver nada (no modifica el valor del evento).
##   El `return null` de Showdown (bloquear sin mensaje) es `return BattleEvents.NULL`.
## - La lista completa de eventos está en BattleEvents.METHODS.
##
## API del motor: es el simulador de Showdown transpilado (addons/nova_battle/sim/ps), con
## los MISMOS nombres que en Showdown (camelCase). Los más usados:
##   battle: chainModify(mult), modify(valor, mult), add(...), debug(texto), damage(cant,
##           objetivo, origen, efecto), heal(cant, ...), boost(boosts, objetivo, origen, efecto),
##           checkMoveMakesContact(move, origen, objetivo), randomChance(n, d),
##           field.setWeather(id), field.setTerrain(id), effect, effectState, event
##   pokemon: hp, maxhp, baseMaxhp, status, item, volatiles, boosts, hasType(t),
##            adjacentFoes(), hasAbility(id), getStat(stat), addVolatile(id)
##   move (ActiveMove, objeto dinámico): JS.getp(move, "type"), "category", "basePower", "flags"
## Los ports completos de Showdown en addons/nova_battle/dex/ son el mejor ejemplo.
##
## Para crear un componente nuevo: un script `extends BattleEffect` con `class_name`,
## variables `@export` como parámetros y los métodos de evento que necesite.
## Ejemplos en addons/nova_battle/effects/common/.

## Prioridad/orden propios del componente, con las claves de Showdown
## ("onBasePowerPriority", "onResidualOrder", "onResidualSubOrder"...).
## Si falta una clave se usa la del resource dueño.
@export var event_priorities: Dictionary[StringName, int] = {}


## Texto corto para el editor/depuración.
func describe() -> String:
	var s: Script = get_script()
	return s.get_global_name() if s != null and not s.get_global_name().is_empty() else "BattleEffect"
