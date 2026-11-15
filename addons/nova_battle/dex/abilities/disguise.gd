extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (disguise).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_damage(battle, damage = null, target = null, source = null, effect = null):
	if ((((null if JS.nullish(effect) else JS.getp(effect, "effectType")) == "Move")) and (JS.includes(["mimikyu", "mimikyutotem"], JS.getp(target.species, "id")))):
		battle.add("-activate", target, "ability: Disguise")
		JS.setp(battle.effectState, "busted", true)
		return 0

func on_critical_hit(battle, target = null, source = null, move = null):
	if not (target):
		return null
	if not (JS.includes(["mimikyu", "mimikyutotem"], JS.getp(target.species, "id"))):
		return null
	var hitSub = ((((JS.truthy(JS.getp(target.volatiles, "substitute"))) and (not (JS.truthy(JS.getp(JS.getp(move, "flags"), "bypasssub")))))) and (not (((JS.getp(move, "infiltrates")) and ((JS.to_num(battle.gen) >= 6))))))
	if hitSub:
		return null
	if not (target.runImmunity(move)):
		return null
	return false

func on_effectiveness(battle, typeMod = null, target = null, type = null, move = null):
	if ((not (target)) or ((JS.getp(move, "category") == "Status"))):
		return null
	if not (JS.includes(["mimikyu", "mimikyutotem"], JS.getp(target.species, "id"))):
		return null
	var hitSub = ((((JS.truthy(JS.getp(target.volatiles, "substitute"))) and (not (JS.truthy(JS.getp(JS.getp(move, "flags"), "bypasssub")))))) and (not (((JS.getp(move, "infiltrates")) and ((JS.to_num(battle.gen) >= 6))))))
	if hitSub:
		return null
	if not (target.runImmunity(move)):
		return null
	return 0

func on_update(battle, pokemon = null):
	if ((JS.includes(["mimikyu", "mimikyutotem"], JS.getp(pokemon.species, "id"))) and (JS.truthy(JS.getp(battle.effectState, "busted")))):
		var speciesid = ("Mimikyu-Busted-Totem" if JS.seq(JS.getp(pokemon.species, "id"), "mimikyutotem") else "Mimikyu-Busted")
		pokemon.formeChange(speciesid, battle.effect, true)
		battle.damage(JS.div(pokemon.baseMaxhp, 8), pokemon, pokemon, battle.dex.species.get_(speciesid))

