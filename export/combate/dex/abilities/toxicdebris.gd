extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (toxicdebris).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_damaging_hit(battle, damage = null, target = null, source = null, move = null):
	var side = (source.side.foe if source.isAlly(target) else source.side)
	var toxicSpikes = JS.getp(side.sideConditions, "toxicspikes")
	if (((JS.getp(move, "category") == "Physical")) and (((not (JS.truthy(toxicSpikes))) or ((JS.to_num(JS.getp(toxicSpikes, "layers")) < 2))))):
		battle.add("-activate", target, "ability: Toxic Debris")
		side.addSideCondition("toxicspikes", target)

