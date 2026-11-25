class_name PSDexFormatsMod
extends RefCounted
## GENERADO por ts2gd.js: código de nivel superior de pokemon-showdown/sim/dex-formats.ts.

static var DEFAULT_MOD = null
static var EXISTENCE_TAGS = null

static func _static_init() -> void:
	DEFAULT_MOD = "gen9"
	EXISTENCE_TAGS = ["past", "future", "lgpe", "legends", "unobtainable", "cap", "custom", "nonexistent"]

static func mergeFormatLists(main = null, custom = null):
	var result = []
	var build = []
	var current = {"section": "", "formats": []}
	var _it1 = main
	var _i2 = 0
	while _i2 < _it1.size():
		var element = _it1[_i2]
		_i2 += 1
		if JS.getp(element, "section"):
			current = {"section": JS.getp(element, "section"), "column": JS.getp(element, "column"), "formats": []}
			build.append(current)
		elif JS.getp((element), "name"):
			JS.getp(current, "formats").append((element))
	if (not (custom == null)):
		var _it3 = custom
		var _i4 = 0
		while _i4 < _it3.size():
			var element_2 = _it3[_i4]
			_i4 += 1
			if JS.getp(element_2, "section"):
				var _f5 = func(e = null):
					return JS.seq(JS.getp(e, "section"), JS.getp(element_2, "section"))
				current = JS.find(build, _f5)
				if (current == null):
					current = {"section": JS.getp(element_2, "section"), "column": JS.getp(element_2, "column"), "formats": []}
					build.append(current)
			elif JS.getp((element_2), "name"):
				JS.getp(current, "formats").append(element_2)
	var _it6 = build
	var _i7 = 0
	while _i7 < _it6.size():
		var element_3 = _it6[_i7]
		_i7 += 1
		JS.push(result, [{"section": JS.getp(element_3, "section"), "column": JS.getp(element_3, "column")}] + JS.iter(JS.getp(element_3, "formats")))
	return result

