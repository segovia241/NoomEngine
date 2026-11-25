extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (battlebond).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_source_after_faint(battle, length = null, target = null, source = null, effect = null):
	if source.bondTriggered:
		return null
	if (not ((null if JS.nullish(effect) else JS.getp(effect, "effectType")) == "Move")):
		return null
	if ((((((JS.seq(JS.getp(source.species, "id"), "greninjabond")) and (JS.truthy(source.hp)))) and (not (source.transformed)))) and (JS.truthy(source.side.foePokemonLeft()))):
		battle.boost({"atk": 1, "spa": 1, "spe": 1}, source, source, battle.effect)
		battle.add("-activate", source, "ability: Battle Bond")
		source.bondTriggered = true

func on_modify_move(battle, move = null, attacker = null):
	if ((((JS.seq(JS.getp(move, "id"), "watershuriken")) and ((JS.getp(attacker.species, "name") == "Greninja-Ash")))) and (not (attacker.transformed))):
		JS.setp(move, "multihit", 3)

