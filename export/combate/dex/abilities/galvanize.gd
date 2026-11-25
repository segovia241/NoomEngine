extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (galvanize).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_type(battle, move = null, pokemon = null):
	var noModifyType = ["judgment", "multiattack", "naturalgift", "revelationdance", "technoblast", "terrainpulse", "weatherball"]
	if (((((((JS.getp(move, "type") == "Normal")) and (((not (JS.includes(noModifyType, JS.getp(move, "id")))) or ((null if JS.nullish(battle.activeMove) else JS.getp(battle.activeMove, "isMax"))))))) and (not (((JS.getp(move, "isZ")) and ((not (JS.getp(move, "category") == "Status")))))))) and (not ((((JS.getp(move, "name") == "Tera Blast")) and (pokemon.terastallized))))):
		JS.setp(move, "type", "Electric")
		JS.setp(move, "typeChangerBoosted", battle.effect)

func on_base_power(battle, basePower = null, pokemon = null, target = null, move = null):
	if JS.seq(JS.getp(move, "typeChangerBoosted"), battle.effect):
		return battle.chainModify([4915, 4096])

