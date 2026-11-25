extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (doomdesire).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try(battle, source = null, target = null):
	if not (JS.truthy(target.side.addSlotCondition(target, "futuremove"))):
		return false
	JS.assign(JS.getp(JS.getp(target.side.slotConditions, target.position), "futuremove"), {"move": "doomdesire", "source": source, "moveData": {"id": "doomdesire", "name": "Doom Desire", "accuracy": 100, "basePower": 140, "category": "Special", "priority": 0, "flags": {"metronome": 1, "futuremove": 1}, "effectType": "Move", "type": "Steel"}})
	battle.add("-start", source, "Doom Desire")
	return battle.NOT_FAIL

