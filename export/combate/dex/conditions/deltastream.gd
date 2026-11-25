extends BattleCondition
## GENERADO por ts2gd.js desde pokemon-showdown/data/conditions.ts (deltastream).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_effectiveness(battle, typeMod = null, target = null, type = null, move = null):
	if ((((((((null if JS.nullish(move) else JS.getp(move, "effectType")) == "Move")) and ((not (JS.getp(move, "category") == "Status"))))) and ((type == "Flying")))) and ((typeMod > 0))):
		battle.add("-fieldactivate", "Delta Stream")
		return 0

func on_field_start(battle, field = null, source = null, effect = null):
	battle.add("-weather", "DeltaStream", ("[from] ability: " + JS.getp(effect, "name")), ("[of] " + JS.string(source)))

func on_field_residual(battle):
	battle.add("-weather", "DeltaStream", "[upkeep]")
	battle.eachEvent("Weather")

func on_field_end(battle):
	battle.add("-weather", "none")

