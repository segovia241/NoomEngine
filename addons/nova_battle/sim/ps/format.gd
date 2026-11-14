class_name PSFormat
extends PSBasicEffect
## GENERADO por tools/battle/transpiler/ts2gd.js desde pokemon-showdown/sim/dex-formats.ts (Format).
## No editar a mano: cambiar el transpilador o tools/battle/transpiler/overrides/.

var mod = null
var desc = null
var team = null
var debug = null
var rated = null
var gameType = null
var playerCount = null
var ruleset = null
var baseRuleset = null
var banlist = null
var restricted = null
var unbanlist = null
var customRules = null
var ruleTable = null
var onBegin = null
var noLog = null
var hasValue = null
var onValidateRule = null
var mutuallyExclusiveWith = null
var battle = null
var pokemon = null
var queue = null
var field = null
var actions = null
var side = null
var challengeShow = null
var searchShow = null
var bestOfDefault = null
var teraPreviewDefault = null
var itemClauseDefault = null
var threads = null
var tournamentShow = null
var checkCanLearn = null
var getEvoFamily = null
var getSharedPower = null
var getSharedItems = null
var onChangeSet = null
var onModifySpeciesPriority = null
var onModifySpecies = null
var onBattleStart = null
var onTeamPreview = null
var onChooseTeam = null
var onValidateSet = null
var onValidateTeam = null
var validateSet = null
var validateTeam = null
var section = null
var column = null

func _init(data = null) -> void:
	if PSObject._skip_init:
		return
	super(data)
	var _t1 = PSUtils.getString(JS.getp(data, "mod"))
	self.mod = (_t1 if (_t1) else "gen9")
	var _t2 = PSUtils.getString(JS.getp(data, "effectType"))
	self.effectType = (_t2 if (_t2) else "Condition")
	self.debug = (not not (JS.truthy(JS.getp(data, "debug"))))
	self.rated = ((JS.getp(data, "rated") if (JS.type_of(JS.getp(data, "rated")) == "string") else (not JS.seq(JS.getp(data, "rated"), false))))
	self.gameType = (JS.getp(data, "gameType") if JS.truthy(JS.getp(data, "gameType")) else "singles")
	self.ruleset = (JS.getp(data, "ruleset") if JS.truthy(JS.getp(data, "ruleset")) else [])
	self.baseRuleset = (JS.getp(data, "baseRuleset") if JS.truthy(JS.getp(data, "baseRuleset")) else [])
	self.banlist = (JS.getp(data, "banlist") if JS.truthy(JS.getp(data, "banlist")) else [])
	self.restricted = (JS.getp(data, "restricted") if JS.truthy(JS.getp(data, "restricted")) else [])
	self.unbanlist = (JS.getp(data, "unbanlist") if JS.truthy(JS.getp(data, "unbanlist")) else [])
	self.customRules = (JS.getp(data, "customRules") if JS.truthy(JS.getp(data, "customRules")) else JS.NULL)
	self.ruleTable = JS.NULL
	self.onBegin = (JS.getp(data, "onBegin") if JS.truthy(JS.getp(data, "onBegin")) else null)
	self.noLog = (not not (JS.truthy(JS.getp(data, "noLog"))))
	self.playerCount = ((4 if (((self.gameType == "multi")) or ((self.gameType == "freeforall"))) else 2))
	PSDexDataMod.assignMissingFields(self, data)

