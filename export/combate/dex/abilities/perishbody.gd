extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (perishbody).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_damaging_hit(battle, damage = null, target = null, source = null, move = null):
	if ((not (battle.checkMoveMakesContact(move, source, target))) or (JS.truthy(JS.getp(source.volatiles, "perishsong")))):
		return null
	battle.add("-ability", target, "Perish Body")
	source.addVolatile("perishsong")
	target.addVolatile("perishsong")

