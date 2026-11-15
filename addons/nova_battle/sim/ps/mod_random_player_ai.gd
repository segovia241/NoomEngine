class_name PSRandomPlayerAiMod
extends RefCounted
## GENERADO por ts2gd.js: código de nivel superior de pokemon-showdown/sim/tools/random-player-ai.ts.

static func range_(start = null, end = null, step = null):
	if step == null:
		step = 1
	if (end == null):
		end = start
		start = 0
	var result = []
	while (start <= end):
		result.append(start)
		start = start + step
	return result

