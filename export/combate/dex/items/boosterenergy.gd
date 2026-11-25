extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (boosterenergy).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_start(battle, pokemon = null):
	JS.setp(battle.effectState, "started", true)
	JS.call_fn((JS.getp((battle.effect), "onUpdate")), battle, [pokemon])

func on_update(battle, pokemon = null):
	if ((not (JS.truthy(JS.getp(battle.effectState, "started")))) or (pokemon.transformed)):
		return null
	if ((((pokemon.hasAbility("protosynthesis")) and (not (battle.field.isWeather("sunnyday"))))) and (pokemon.useItem())):
		pokemon.addVolatile("protosynthesis")
	if ((((pokemon.hasAbility("quarkdrive")) and (not (battle.field.isTerrain("electricterrain"))))) and (pokemon.useItem())):
		pokemon.addVolatile("quarkdrive")

func on_take_item(battle, item = null, source = null):
	if JS.includes(JS.getp(source.baseSpecies, "tags"), "Paradox"):
		return false
	return true

