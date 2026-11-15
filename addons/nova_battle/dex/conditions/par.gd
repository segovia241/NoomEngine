extends BattleCondition
## GENERADO por ts2gd.js desde pokemon-showdown/data/conditions.ts (par).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_start(battle, target = null, source = null, sourceEffect = null):
	if ((null if JS.nullish(sourceEffect) else JS.getp(sourceEffect, "effectType")) == "Ability"):
		battle.add("-status", target, "par", ("[from] ability: " + JS.getp(sourceEffect, "name")), ("[of] " + JS.string(source)))
	else:
		battle.add("-status", target, "par")

func on_modify_spe(battle, spe = null, pokemon = null):
	spe = battle.finalModify(spe)
	if not (pokemon.hasAbility("quickfeet")):
		spe = JS.floor_(JS.div((spe * 50), 100))
	return spe

func on_before_move(battle, pokemon = null):
	if battle.randomChance(1, 4):
		battle.add("cant", pokemon, "par")
		return false

