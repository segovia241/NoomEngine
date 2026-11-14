class_name PSBattleMod
extends RefCounted
## GENERADO por ts2gd.js: código de nivel superior de pokemon-showdown/sim/battle.ts.

static var __version = null
static var splitRegex = null

static func _static_init() -> void:
	splitRegex = JS.regex("^\\|split\\|p([1234])\\n(.*)\\n(.*)|.+", "gm")

static func extractChannelMessages(message = null, channelIds = null):
	var channelIdSet = JSSet.new(channelIds)
	var channelMessages = {JS.key(-1): [], "0": [], "1": [], "2": [], "3": [], "4": []}
	var _it1 = JS.iter(JS.call_method(message, "matchAll", [PSBattleMod.splitRegex]))
	var _i2 = 0
	while _i2 < _it1.size():
		var _t3 = _it1[_i2]
		var lineMatch = JS.getp(_t3, 0)
		var playerMatch = JS.getp(_t3, 1)
		var secretMessage = JS.getp(_t3, 2)
		var sharedMessage = JS.getp(_t3, 3)
		_i2 += 1
		var player = (JS.parse_int(playerMatch) if playerMatch else 0)
		var _it4 = JS.iter(channelIdSet)
		var _i5 = 0
		while _i5 < _it4.size():
			var channelId = _it4[_i5]
			_i5 += 1
			var line = lineMatch
			if JS.truthy(player):
				line = (secretMessage if ((JS.seq(channelId, -1)) or (JS.seq(player, channelId))) else sharedMessage)
				if not (line):
					continue
			JS.call_method(JS.getp(channelMessages, channelId), "push", [line])
	return channelMessages

