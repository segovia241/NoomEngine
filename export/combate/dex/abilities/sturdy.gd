extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (sturdy).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try_hit(battle, pokemon = null, target = null, move = null):
	if JS.getp(move, "ohko"):
		battle.add("-immune", pokemon, "[from] ability: Sturdy")
		return JS.NULL

func on_damage(battle, damage = null, target = null, source = null, effect = null):
	if ((((JS.seq(target.hp, target.maxhp)) and ((damage >= JS.to_num(target.hp))))) and (((null if JS.nullish(effect) else JS.getp(effect, "effectType")) == "Move"))):
		battle.add("-ability", target, "Sturdy")
		return (target.hp - 1)

