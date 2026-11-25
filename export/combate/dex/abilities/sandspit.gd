extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (sandspit).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_damaging_hit(battle, damage = null, target = null, source = null, move = null):
	battle.field.setWeather("sandstorm")

