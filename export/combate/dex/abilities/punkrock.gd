extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (punkrock).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_base_power(battle, basePower = null, attacker = null, defender = null, move = null):
	if JS.truthy(JS.getp(JS.getp(move, "flags"), "sound")):
		battle.debug("Punk Rock boost")
		return battle.chainModify([5325, 4096])

func on_source_modify_damage(battle, damage = null, source = null, target = null, move = null):
	if JS.truthy(JS.getp(JS.getp(move, "flags"), "sound")):
		battle.debug("Punk Rock weaken")
		return battle.chainModify(0.5)

