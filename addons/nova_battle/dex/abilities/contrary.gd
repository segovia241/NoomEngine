extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (contrary).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_change_boost(battle, boost = null, target = null, source = null, effect = null):
	if JS.seq((null if JS.nullish(effect) else JS.getp(effect, "id")), "zpower"):
		return null
	var i = null
	for _k1 in JS.keys(boost):
		i = _k1
		JS.setp(boost, i, JS.to_num(JS.getp(boost, i)) * -1)

