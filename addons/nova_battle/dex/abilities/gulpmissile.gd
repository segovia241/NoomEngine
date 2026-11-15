extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (gulpmissile).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_damaging_hit(battle, damage = null, target = null, source = null, move = null):
	if ((((not (JS.truthy(source.hp))) or (not (source.isActive)))) or (JS.truthy(target.isSemiInvulnerable()))):
		return null
	if JS.includes(["cramorantgulping", "cramorantgorging"], JS.getp(target.species, "id")):
		battle.damage(JS.div(source.baseMaxhp, 4), source, target)
		if JS.seq(JS.getp(target.species, "id"), "cramorantgulping"):
			battle.boost({"def": -1}, source, target, JS.NULL, true)
		else:
			source.trySetStatus("par", target, move)
		target.formeChange("cramorant", move)

func on_source_try_primary_hit(battle, target = null, source = null, effect = null):
	if ((((JS.seq((null if JS.nullish(effect) else JS.getp(effect, "id")), "surf")) and (source.hasAbility("gulpmissile")))) and ((JS.getp(source.species, "name") == "Cramorant"))):
		var forme = ("cramorantgorging" if (JS.to_num(source.hp) <= JS.div(source.maxhp, 2)) else "cramorantgulping")
		source.formeChange(forme, effect)

