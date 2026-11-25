extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (parentalbond).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_prepare_hit(battle, source = null, target = null, move = null):
	if (((((((((((((((JS.getp(move, "category") == "Status")) or (JS.truthy(JS.getp(move, "multihit"))))) or (JS.truthy(JS.getp(JS.getp(move, "flags"), "noparentalbond"))))) or (JS.truthy(JS.getp(JS.getp(move, "flags"), "charge"))))) or (JS.truthy(JS.getp(JS.getp(move, "flags"), "futuremove"))))) or (JS.getp(move, "spreadHit")))) or (JS.getp(move, "isZ")))) or (JS.getp(move, "isMax"))):
		return null
	JS.setp(move, "multihit", 2)
	JS.setp(move, "multihitType", "parentalbond")

func on_source_modify_secondaries(battle, secondaries = null, target = null, source = null, move = null):
	if ((((JS.seq(JS.getp(move, "multihitType"), "parentalbond")) and (JS.seq(JS.getp(move, "id"), "secretpower")))) and ((JS.to_num(JS.getp(move, "hit")) < 2))):
		var _f1 = func(effect = null):
			return JS.seq(JS.getp(effect, "volatileStatus"), "flinch")
		return JS.filter(secondaries, _f1)

