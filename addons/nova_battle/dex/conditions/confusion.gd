extends BattleCondition
## GENERADO por ts2gd.js desde pokemon-showdown/data/conditions.ts (confusion).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_start(battle, target = null, source = null, sourceEffect = null):
	if JS.seq((null if JS.nullish(sourceEffect) else JS.getp(sourceEffect, "id")), "lockedmove"):
		battle.add("-start", target, "confusion", "[fatigue]")
	elif ((null if JS.nullish(sourceEffect) else JS.getp(sourceEffect, "effectType")) == "Ability"):
		battle.add("-start", target, "confusion", ("[from] ability: " + JS.getp(sourceEffect, "name")), ("[of] " + JS.string(source)))
	else:
		battle.add("-start", target, "confusion")
	var min_ = (3 if JS.seq((null if JS.nullish(sourceEffect) else JS.getp(sourceEffect, "id")), "axekick") else 2)
	JS.setp(battle.effectState, "time", battle.random(min_, 6))

func on_end(battle, target = null):
	battle.add("-end", target, "confusion")

func on_before_move(battle, pokemon = null):
	JS.setp(JS.getp(pokemon.volatiles, "confusion"), "time", JS.to_num(JS.getp(JS.getp(pokemon.volatiles, "confusion"), "time")) - 1)
	if not (JS.truthy(JS.getp(JS.getp(pokemon.volatiles, "confusion"), "time"))):
		pokemon.removeVolatile("confusion")
		return null
	battle.add("-activate", pokemon, "confusion")
	if not (battle.randomChance(33, 100)):
		return null
	battle.activeTarget = pokemon
	var damage = battle.actions.getConfusionDamage(pokemon, 40)
	if (not (JS.type_of(damage) == "number")):
		JS.throw_error(JS.error("Confusion damage not dealt", "Error"))
		return null
	var activeMove = {"id": JS.call_fn(battle.toID, battle, ["confused"]), "effectType": "Move", "type": "???"}
	battle.damage(damage, pokemon, pokemon, activeMove)
	return false

