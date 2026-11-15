extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (illusion).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_before_switch_in(battle, pokemon = null):
	pokemon.illusion = JS.NULL
	var i = (pokemon.side.pokemon.size() - 1)
	while (i > JS.to_num(pokemon.position)):
		var possibleTarget = JS.getp(pokemon.side.pokemon, i)
		if not (possibleTarget.fainted):
			if ((not (pokemon.terastallized)) or (not (JS.includes(["Ogerpon", "Terapagos"], JS.getp(possibleTarget.species, "baseSpecies"))))):
				pokemon.illusion = possibleTarget
			break
		i = i - 1

func on_damaging_hit(battle, damage = null, target = null, source = null, move = null):
	if target.illusion:
		battle.singleEvent("End", battle.dex.abilities.get_("Illusion"), target.abilityState, target, source, move)

func on_end(battle, pokemon = null):
	if ((JS.getp(pokemon, "illusion")) and (not (JS.getp(pokemon, "beingCalledBack")))):
		battle.debug("illusion cleared")
		JS.setp(pokemon, "illusion", JS.NULL)
		var details = JS.call_method(pokemon, "getUpdatedDetails", [])
		battle.add("replace", pokemon, details)
		battle.add("-end", pokemon, "Illusion")
		if JS.call_method(battle.ruleTable, "has", ["illusionlevelmod"]):
			battle.hint("Illusion Level Mod is active, so this Pokémon's true level was hidden.", true)

func on_faint(battle, pokemon = null):
	pokemon.illusion = JS.NULL

