extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (futuresight).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try(battle, source = null, target = null):
	if not (JS.truthy(target.side.addSlotCondition(target, "futuremove"))):
		return false
	JS.assign(JS.getp(JS.getp(target.side.slotConditions, target.position), "futuremove"), {"move": "futuresight", "source": source, "moveData": {"id": "futuresight", "name": "Future Sight", "accuracy": 100, "basePower": 120, "category": "Special", "priority": 0, "flags": {"allyanim": 1, "metronome": 1, "futuremove": 1}, "ignoreImmunity": false, "effectType": "Move", "type": "Psychic"}})
	battle.add("-start", source, "move: Future Sight")
	return battle.NOT_FAIL

