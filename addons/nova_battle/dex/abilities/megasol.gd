extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (megasol).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_weather_modify_damage(battle, damage = null, attacker = null, defender = null, move = null):
	JS.call_fn(JS.getp((battle.dex.conditions.getByID("sunnyday")), "onWeatherModifyDamage"), battle, [damage, attacker, defender, move])
	return damage

