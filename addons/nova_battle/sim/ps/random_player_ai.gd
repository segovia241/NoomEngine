class_name PSRandomPlayerAI
extends PSBattlePlayer
## GENERADO por tools/battle/transpiler/ts2gd.js desde pokemon-showdown/sim/tools/random-player-ai.ts (RandomPlayerAI).
## No editar a mano: cambiar el transpilador o tools/battle/transpiler/overrides/.

var move = null
var mega = null
var prng = null
const _CTOR_FIELDS_PSRandomPlayerAI = {"mega": true, "move": true, "prng": true}

func _init(playerStream = null, options = null, debug = null) -> void:
	if PSObject._skip_init:
		return
	super(playerStream, debug)
	if options == null:
		options = {}
	if debug == null:
		debug = false
	self.move = (JS.getp(options, "move") if JS.truthy(JS.getp(options, "move")) else 1)
	self.mega = (JS.getp(options, "mega") if JS.truthy(JS.getp(options, "mega")) else 0)
	self.prng = PSPRNG.get_(JS.getp(options, "seed"))

func receiveError(error = null):
	if JS.getp(error, "message").begins_with("[Unavailable choice]"):
		return null
	JS.throw_error(error)
	return null

func receiveRequest(request = null):
	if JS.getp(request, "wait"):
		pass
	elif JS.truthy(JS.getp(request, "forceSwitch")):
		var pokemon = JS.getp(JS.getp(request, "side"), "pokemon")
		var chosen = []
		var _f8 = func(mustSwitch = null, i = null):
			if not (mustSwitch):
				return "pass"
			var _f6 = func(j = null):
				var _t1 = JS.getp(pokemon, (j - 1))
				var _t3 = _t1
				if JS.truthy(_t3):
					var _t2 = (j > JS.getp(request, "forceSwitch").size())
					_t3 = ((_t2 if (_t2) else JS.getp(JS.getp(pokemon, i), "reviving")))
				var _t4 = _t3
				var _t5 = ((not JS.includes(chosen, j)) if (_t4) else _t4)
				return ((JS.seq((not JS.getp(JS.getp(pokemon, (j - 1)), "condition").ends_with(" fnt")), (not JS.getp(JS.getp(pokemon, i), "reviving"))) if (_t5) else _t5))
			var canSwitch = JS.filter(PSRandomPlayerAiMod.range_(1, 6), _f6)
			if not (JS.truthy(canSwitch.size())):
				return "pass"
			var _f7 = func(slot = null):
				return ({"slot": slot, "pokemon": JS.getp(pokemon, (slot - 1))})
			var target = self.chooseSwitch(null, JS.map(canSwitch, _f7))
			chosen.append(target)
			return ("switch " + JS.string(target))
		var choices = JS.map(JS.getp(request, "forceSwitch"), _f8)
		JS.call_method(self, "choose", [JS.join(choices, ", ")])
	elif JS.getp(request, "teamPreview"):
		JS.call_method(self, "choose", [self.chooseTeamPreview(JS.getp(JS.getp(request, "side"), "pokemon"))])
	elif JS.truthy(JS.getp(request, "active")):
		var _t9 = [true, true, true, true, true]
		var canMegaEvo = JS.getp(_t9, 0)
		canMegaEvo = [canMegaEvo]
		var canUltraBurst = JS.getp(_t9, 1)
		canUltraBurst = [canUltraBurst]
		var canZMove = JS.getp(_t9, 2)
		canZMove = [canZMove]
		var canDynamax = JS.getp(_t9, 3)
		canDynamax = [canDynamax]
		var canTerastallize = JS.getp(_t9, 4)
		canTerastallize = [canTerastallize]
		var pokemon_2 = JS.getp(JS.getp(request, "side"), "pokemon")
		var chosen_2 = []
		var _f20 = func(active = null, i_2 = null):
			if ((JS.getp(JS.getp(pokemon_2, i_2), "condition").ends_with(" fnt")) or (JS.getp(JS.getp(pokemon_2, i_2), "commanding"))):
				return "pass"
			canMegaEvo[0] = (JS.getp(active, "canMegaEvo") if (canMegaEvo[0]) else canMegaEvo[0])
			canUltraBurst[0] = (JS.getp(active, "canUltraBurst") if (canUltraBurst[0]) else canUltraBurst[0])
			canZMove[0] = ((canZMove[0]) and (not (not (JS.truthy(JS.getp(active, "canZMove"))))))
			canDynamax[0] = ((canDynamax[0]) and (not (not (JS.truthy(JS.getp(active, "canDynamax"))))))
			canTerastallize[0] = ((canTerastallize[0]) and (not (not (JS.truthy(JS.getp(active, "canTerastallize"))))))
			var change = ((((((canMegaEvo[0]) or (canUltraBurst[0]))) or (canDynamax[0]))) and ((JS.call_method(self.prng, "random", []) < JS.to_num(self.mega))))
			var _t10 = (not JS.truthy(JS.getp(active, "canDynamax")))
			var _t11 = ((JS.getp(active, "maxMoves") if (_t10) else _t10))
			var useMaxMoves = (_t11 if JS.truthy(_t11) else (((change) and (canDynamax[0]))))
			var possibleMoves = (JS.getp(JS.getp(active, "maxMoves"), "maxMoves") if JS.truthy(useMaxMoves) else JS.getp(active, "moves"))
			var _f12 = func(j_2 = null):
				return ((not JS.truthy(JS.getp(JS.getp(possibleMoves, (j_2 - 1)), "disabled"))))
			var _f13 = func(j_3 = null):
				return ({"slot": j_3, "move": JS.getp(JS.getp(possibleMoves, (j_3 - 1)), "move"), "target": JS.getp(JS.getp(possibleMoves, (j_3 - 1)), "target"), "zMove": false})
			var canMove = JS.map(JS.filter(PSRandomPlayerAiMod.range_(1, JS.getp(possibleMoves, "length")), _f12), _f13)
			if canZMove[0]:
				var _f14 = func(j_4 = null):
					return JS.getp(JS.getp(active, "canZMove"), (j_4 - 1))
				var _f15 = func(j_5 = null):
					return ({"slot": j_5, "move": JS.getp(JS.getp(JS.getp(active, "canZMove"), (j_5 - 1)), "move"), "target": JS.getp(JS.getp(JS.getp(active, "canZMove"), (j_5 - 1)), "target"), "zMove": true})
				JS.push(canMove, JS.iter(JS.map(JS.filter(PSRandomPlayerAiMod.range_(1, JS.getp(JS.getp(active, "canZMove"), "length")), _f14), _f15)))
			var hasAlly = (((pokemon_2.size() > 1)) and (not (JS.getp(JS.getp(pokemon_2, JS.bit_xor(i_2, 1)), "condition").ends_with(" fnt"))))
			var _f16 = func(m = null):
				return (((not JS.seq(JS.getp(m, "target"), "adjacentAlly"))) or (hasAlly))
			var filtered = JS.filter(canMove, _f16)
			canMove = (filtered if JS.truthy(filtered.size()) else canMove)
			var _f17 = func(m_2 = null):
				var move = ("move " + JS.string(JS.getp(m_2, "slot")))
				if (JS.getp(request, "active").size() > 1):
					if JS.includes(["normal", "any", "adjacentFoe"], JS.getp(m_2, "target")):
						move = move + (" " + JS.string((1 + JS.call_method(self.prng, "random", [2]))))
					if JS.seq(JS.getp(m_2, "target"), "adjacentAlly"):
						move = move + (" -" + JS.string(((JS.bit_xor(i_2, 1)) + 1)))
					if JS.seq(JS.getp(m_2, "target"), "adjacentAllyOrSelf"):
						if hasAlly:
							move = move + (" -" + JS.string((1 + JS.call_method(self.prng, "random", [2]))))
						else:
							move = move + (" -" + JS.string((i_2 + 1)))
				if JS.getp(m_2, "zMove"):
					move = move + " zmove"
				return {"choice": move, "move": m_2}
			var moves = JS.map(canMove, _f17)
			var _f18 = func(j_6 = null):
				return (((((((JS.truthy(JS.getp(pokemon_2, (j_6 - 1)))) and (not (JS.getp(JS.getp(pokemon_2, (j_6 - 1)), "active"))))) and (not (JS.includes(chosen_2, j_6))))) and (not (JS.getp(JS.getp(pokemon_2, (j_6 - 1)), "condition").ends_with(" fnt")))))
			var canSwitch_2 = JS.filter(PSRandomPlayerAiMod.range_(1, 6), _f18)
			var switches = ([] if JS.truthy(JS.getp(active, "trapped")) else canSwitch_2)
			if ((JS.truthy(switches.size())) and (((not (JS.truthy(moves.size()))) or ((JS.call_method(self.prng, "random", []) > JS.to_num(self.move)))))):
				var _f19 = func(slot_2 = null):
					return ({"slot": slot_2, "pokemon": JS.getp(pokemon_2, (slot_2 - 1))})
				var target_2 = self.chooseSwitch(active, JS.map(canSwitch_2, _f19))
				chosen_2.append(target_2)
				return ("switch " + JS.string(target_2))
			elif JS.truthy(moves.size()):
				var move_2 = self.chooseMove(active, moves)
				if move_2.ends_with(" zmove"):
					canZMove[0] = false
					return move_2
				elif change:
					if canTerastallize[0]:
						canTerastallize[0] = false
						return (move_2 + " terastallize")
					elif canDynamax[0]:
						canDynamax[0] = false
						return (move_2 + " dynamax")
					elif canMegaEvo[0]:
						canMegaEvo[0] = false
						return (move_2 + " mega")
					else:
						canUltraBurst[0] = false
						return (move_2 + " ultra")
				else:
					return move_2
			else:
				JS.throw_error(JS.error((((JS.getp(JS.getp(self, "constructor"), "name") + " unable to make choice " + JS.string(i_2) + ". request='" + JS.type_of(request) + "',") + (" chosen='" + JS.join(chosen_2, ",") + "', (mega=" + JS.string(canMegaEvo[0]) + ", ultra=" + JS.string(canUltraBurst[0]) + ", zmove=" + JS.string(canZMove[0]) + ",")) + (" dynamax='" + JS.string(canDynamax[0]) + "', terastallize=" + JS.string(canTerastallize[0]) + ")")), "Error"))
				return null
		var choices_2 = JS.map(JS.getp(request, "active"), _f20)
		JS.call_method(self, "choose", [JS.join(choices_2, ", ")])

func chooseTeamPreview(team = null):
	return "default"

func chooseMove(active = null, moves = null):
	return JS.getp(JS.call_method(self.prng, "sample", [moves]), "choice")

func chooseSwitch(active = null, switches = null):
	return JS.getp(JS.call_method(self.prng, "sample", [switches]), "slot")

