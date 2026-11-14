extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (healblock).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func condition__duration_callback(battle, target = null, source = null, effect = null):
	if JS.seq((null if JS.nullish(effect) else JS.getp(effect, "name")), "Psychic Noise"):
		return 2
	if (null if JS.nullish(source) else source.hasAbility("persistent")):
		battle.add("-activate", source, "ability: Persistent", "[move] Heal Block")
		return 7
	return 5

func condition__on_start(battle, pokemon = null, source = null):
	battle.add("-start", pokemon, "move: Heal Block")
	source.moveThisTurnResult = true

func condition__on_disable_move(battle, pokemon = null):
	var _it1 = pokemon.moveSlots
	var _i2 = 0
	while _i2 < _it1.size():
		var moveSlot = _it1[_i2]
		_i2 += 1
		if JS.truthy(JS.getp(JS.getp(battle.dex.moves.get_(JS.getp(moveSlot, "id")), "flags"), "heal")):
			pokemon.disableMove(JS.getp(moveSlot, "id"))

func condition__on_before_move(battle, pokemon = null, target = null, move = null):
	if ((((JS.truthy(JS.getp(JS.getp(move, "flags"), "heal"))) and (not (JS.getp(move, "isZ"))))) and (not (JS.getp(move, "isMax")))):
		battle.add("cant", pokemon, "move: Heal Block", move)
		return false

func condition__on_modify_move(battle, move = null, pokemon = null):
	if ((((JS.truthy(JS.getp(JS.getp(move, "flags"), "heal"))) and (not (JS.getp(move, "isZ"))))) and (not (JS.getp(move, "isMax")))):
		battle.add("cant", pokemon, "move: Heal Block", move)
		return false

func condition__on_end(battle, pokemon = null):
	battle.add("-end", pokemon, "move: Heal Block")

func condition__on_try_heal(battle, damage = null, target = null, source = null, effect = null):
	if ((JS.truthy(effect)) and (((JS.seq(JS.getp(effect, "id"), "zpower")) or (JS.getp((effect), "isZ"))))):
		return damage
	if ((((((source) and ((not JS.seq(target, source))))) and ((not JS.seq(target.hp, target.maxhp))))) and ((JS.getp(effect, "name") == "Pollen Puff"))):
		battle.attrLastMove("[still]")
		battle.add("cant", source, "move: Heal Block", effect)
		return JS.NULL
	return false

func condition__on_restart(battle, target = null, source = null, effect = null):
	if ((null if JS.nullish(effect) else JS.getp(effect, "name")) == "Psychic Noise"):
		return null
	battle.add("-fail", target, "move: Heal Block")
	if not (source.moveThisTurnResult):
		source.moveThisTurnResult = false

