class_name PSModGen3colosseumScripts
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/gen3colosseum/scripts.ts.

static var Scripts: Dictionary = {
	"inherit": "gen3",
	"gen": 3,
	"checkWin": JSFunction.new(PSModGen3colosseumScripts._Scripts_checkWin_1, true),
}

static func _Scripts_checkWin_1(this_, faintData = null):
	var _f1 = func(side = null):
		return (not JS.truthy(side.pokemonLeft))
	if JS.every(this_.sides, _f1):
		var isSelfKo = false
		if JS.truthy((null if JS.nullish(faintData) else JS.getp(faintData, "effect"))):
			isSelfKo = ((isSelfKo) or ((not (JS.getp(this_.dex.moves.getByID((null if JS.nullish(faintData) else (null if JS.nullish(JS.getp(faintData, "effect")) else JS.getp(JS.getp(faintData, "effect"), "id")))), "selfdestruct") == null))))
			isSelfKo = ((isSelfKo) or ((not (JS.getp(this_.dex.moves.getByID((null if JS.nullish(faintData) else (null if JS.nullish(JS.getp(faintData, "effect")) else JS.getp(JS.getp(faintData, "effect"), "id")))), "recoil") == null))))
		if isSelfKo:
			this_.win((JS.getp(faintData, "target").side if JS.truthy(faintData) else JS.NULL))
			return true
		else:
			this_.win(null)
			return true
	var _it2 = this_.sides
	var _i3 = 0
	while _i3 < _it2.size():
		var side_2 = _it2[_i3]
		_i3 += 1
		if not (JS.truthy(side_2.foePokemonLeft())):
			this_.win(side_2)
			return true

