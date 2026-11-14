extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (damp).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_any_try_move(battle, target = null, source = null, effect = null):
	if JS.includes(["explosion", "mindblown", "mistyexplosion", "selfdestruct"], JS.getp(effect, "id")):
		battle.attrLastMove("[still]")
		battle.add("cant", JS.getp(battle.effectState, "target"), "ability: Damp", effect, ("[of] " + JS.string(target)))
		return false

func on_any_damage(battle, damage = null, target = null, source = null, effect = null):
	if ((null if JS.nullish(effect) else JS.getp(effect, "name")) == "Aftermath"):
		return false

