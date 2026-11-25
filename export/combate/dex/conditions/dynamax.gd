extends BattleCondition
## GENERADO por ts2gd.js desde pokemon-showdown/data/conditions.ts (dynamax).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_start(battle, pokemon = null):
	JS.setp(battle.effectState, "turns", 3)
	pokemon.removeVolatile("minimize")
	pokemon.removeVolatile("substitute")
	if JS.truthy(JS.getp(pokemon.volatiles, "torment")):
		JS.del(pokemon.volatiles, "torment")
		battle.add("-end", pokemon, "Torment", "[silent]")
	if ((JS.includes(["cramorantgulping", "cramorantgorging"], JS.getp(pokemon.species, "id"))) and (not (pokemon.transformed))):
		pokemon.formeChange("cramorant")
	battle.add("-start", pokemon, "Dynamax", ("Gmax" if pokemon.gigantamax else ""))
	if (JS.getp(pokemon.baseSpecies, "name") == "Shedinja"):
		return null
	var ratio = (1.5 + ((pokemon.dynamaxLevel * 0.05)))
	pokemon.maxhp = JS.floor_((pokemon.maxhp * ratio))
	pokemon.hp = JS.floor_((pokemon.hp * ratio))
	battle.add("-heal", pokemon, pokemon.getHealth, "[silent]")

func on_try_add_volatile(battle, status = null, pokemon = null):
	if JS.seq(JS.getp(status, "id"), "flinch"):
		return JS.NULL

func on_before_switch_out(battle, pokemon = null):
	pokemon.removeVolatile("dynamax")

func on_source_modify_damage(battle, damage = null, source = null, target = null, move = null):
	if ((((JS.seq(JS.getp(move, "id"), "behemothbash")) or (JS.seq(JS.getp(move, "id"), "behemothblade")))) or (JS.seq(JS.getp(move, "id"), "dynamaxcannon"))):
		return battle.chainModify(2)

func on_drag_out(battle, pokemon = null):
	battle.add("-block", pokemon, "Dynamax")
	return JS.NULL

func on_residual(battle):
	JS.setp(battle.effectState, "turns", JS.to_num(JS.getp(battle.effectState, "turns")) - 1)

func on_end(battle, pokemon = null):
	battle.add("-end", pokemon, "Dynamax")
	if (JS.getp(pokemon.baseSpecies, "name") == "Shedinja"):
		return null
	pokemon.hp = pokemon.getUndynamaxedHP()
	pokemon.maxhp = pokemon.baseMaxhp
	battle.add("-heal", pokemon, pokemon.getHealth, "[silent]")

