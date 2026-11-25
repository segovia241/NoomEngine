extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (longreach).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_move(battle, move = null):
	JS.del(JS.getp(move, "flags"), "contact")

