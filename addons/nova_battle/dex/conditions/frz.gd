extends BattleCondition
## GENERADO por ts2gd.js desde pokemon-showdown/data/conditions.ts (frz).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_start(battle, target = null, source = null, sourceEffect = null):
	if ((null if JS.nullish(sourceEffect) else JS.getp(sourceEffect, "effectType")) == "Ability"):
		battle.add("-status", target, "frz", ("[from] ability: " + JS.getp(sourceEffect, "name")), ("[of] " + JS.string(source)))
	else:
		battle.add("-status", target, "frz")
	if (((JS.getp(target.species, "name") == "Shaymin-Sky")) and ((JS.getp(target.baseSpecies, "baseSpecies") == "Shaymin"))):
		target.formeChange("Shaymin", battle.effect, true)

func on_before_move(battle, pokemon = null, target = null, move = null):
	if ((JS.truthy(JS.getp(JS.getp(move, "flags"), "defrost"))) and (not (((JS.seq(JS.getp(move, "id"), "burnup")) and (not (pokemon.hasType("Fire"))))))):
		return null
	if battle.randomChance(1, 5):
		pokemon.cureStatus()
		return null
	battle.add("cant", pokemon, "frz")
	return false

func on_modify_move(battle, move = null, pokemon = null):
	if JS.truthy(JS.getp(JS.getp(move, "flags"), "defrost")):
		battle.add("-curestatus", pokemon, "frz", ("[from] move: " + JS.string(move)))
		pokemon.clearStatus()

func on_after_move_secondary(battle, target = null, source = null, move = null):
	if JS.getp(move, "thawsTarget"):
		target.cureStatus()

func on_damaging_hit(battle, damage = null, target = null, source = null, move = null):
	if (((((JS.getp(move, "type") == "Fire")) and ((not (JS.getp(move, "category") == "Status"))))) and ((not JS.seq(JS.getp(move, "id"), "polarflare")))):
		target.cureStatus()

