extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (noguard).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_any_invulnerability(battle, target = null, source = null, move = null):
	if ((JS.truthy(move)) and (((JS.seq(source, JS.getp(battle.effectState, "target"))) or (JS.seq(target, JS.getp(battle.effectState, "target")))))):
		return 0

func on_any_accuracy(battle, accuracy = null, target = null, source = null, move = null):
	if ((JS.truthy(move)) and (((JS.seq(source, JS.getp(battle.effectState, "target"))) or (JS.seq(target, JS.getp(battle.effectState, "target")))))):
		return true
	return accuracy

