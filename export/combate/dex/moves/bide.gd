extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (bide).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func before_move_callback(battle, pokemon = null):
	if JS.truthy(JS.getp(pokemon.volatiles, "bide")):
		return true

func condition__on_start(battle, pokemon = null):
	JS.setp(battle.effectState, "totalDamage", 0)
	battle.add("-start", pokemon, "move: Bide")

func condition__on_damage(battle, damage = null, target = null, source = null, move = null):
	if (((not ((null if JS.nullish(move) else JS.getp(move, "effectType")) == "Move"))) or (not (source))):
		return null
	JS.setp(battle.effectState, "totalDamage", JS.add(JS.getp(battle.effectState, "totalDamage"), damage))
	JS.setp(battle.effectState, "lastDamageSource", source)

func condition__on_before_move(battle, pokemon = null, target = null, move = null):
	if JS.seq(JS.getp(battle.effectState, "duration"), 1):
		battle.add("-end", pokemon, "move: Bide")
		target = JS.getp(battle.effectState, "lastDamageSource")
		if ((not (target)) or (not (JS.truthy(JS.getp(battle.effectState, "totalDamage"))))):
			battle.attrLastMove("[still]")
			battle.add("-fail", pokemon)
			return false
		if not (target.isActive):
			var possibleTarget = battle.getRandomTarget(pokemon, battle.dex.moves.get_("pound"))
			if not (possibleTarget):
				battle.add("-miss", pokemon)
				return false
			target = possibleTarget
		var moveData = {"id": "bide", "name": "Bide", "accuracy": true, "damage": (JS.to_num(JS.getp(battle.effectState, "totalDamage")) * 2), "category": "Physical", "priority": 1, "flags": {"contact": 1, "protect": 1}, "effectType": "Move", "type": "Normal"}
		battle.actions.tryMoveHit(target, pokemon, moveData)
		pokemon.removeVolatile("bide")
		return false
	battle.add("-activate", pokemon, "move: Bide")

func condition__on_move_aborted(battle, pokemon = null):
	pokemon.removeVolatile("bide")

func condition__on_end(battle, pokemon = null):
	battle.add("-end", pokemon, "move: Bide", "[silent]")

