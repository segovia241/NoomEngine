extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (smackdown).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func condition__on_start(battle, pokemon = null):
	var applies = false
	if ((pokemon.hasType("Flying")) or (pokemon.hasAbility(["levitate", "eelevate"]))):
		applies = true
	if ((((pokemon.hasItem("ironball")) or (JS.truthy(JS.getp(pokemon.volatiles, "ingrain"))))) or (battle.field.getPseudoWeather("gravity"))):
		applies = false
	if ((pokemon.removeVolatile("fly")) or (pokemon.removeVolatile("bounce"))):
		applies = true
		battle.queue.cancelMove(pokemon)
		pokemon.removeVolatile("twoturnmove")
	if JS.truthy(JS.getp(pokemon.volatiles, "magnetrise")):
		applies = true
		JS.del(pokemon.volatiles, "magnetrise")
	if JS.truthy(JS.getp(pokemon.volatiles, "telekinesis")):
		applies = true
		JS.del(pokemon.volatiles, "telekinesis")
	if not (applies):
		return false
	battle.add("-start", pokemon, "Smack Down")

func condition__on_restart(battle, pokemon = null):
	if ((pokemon.removeVolatile("fly")) or (pokemon.removeVolatile("bounce"))):
		battle.queue.cancelMove(pokemon)
		pokemon.removeVolatile("twoturnmove")
		battle.add("-start", pokemon, "Smack Down")

