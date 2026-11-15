extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (defeatist).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_atk(battle, atk = null, pokemon = null):
	if (JS.to_num(pokemon.hp) <= JS.div(pokemon.maxhp, 2)):
		return battle.chainModify(0.5)

func on_modify_sp_a(battle, atk = null, pokemon = null):
	if (JS.to_num(pokemon.hp) <= JS.div(pokemon.maxhp, 2)):
		return battle.chainModify(0.5)

