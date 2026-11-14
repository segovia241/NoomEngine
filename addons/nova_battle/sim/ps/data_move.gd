class_name PSDataMove
extends PSBasicEffect
## GENERADO por tools/battle/transpiler/ts2gd.js desde pokemon-showdown/sim/dex-moves.ts (DataMove).
## No editar a mano: cambiar el transpilador o tools/battle/transpiler/overrides/.

var type = null
var target = null
var basePower = null
var accuracy = null
var critRatio = null
var willCrit = null
var ohko = null
var baseMoveType = null
var secondary = null
var secondaries = null
var hasSheerForceBoost = null
var priority = null
var category = null
var overrideOffensivePokemon = null
var overrideOffensiveStat = null
var overrideDefensivePokemon = null
var overrideDefensiveStat = null
var ignoreNegativeOffensive = null
var ignorePositiveDefensive = null
var ignoreOffensive = null
var ignoreDefensive = null
var ignoreImmunity = null
var pp = null
var noPPBoosts = null
var status = null
var weather = null
var multihit = null
var isZ = null
var zMove = null
var isMax = null
var maxMove = null
var flags = null
var selfSwitch = null
var ignoreAbility = null
var damage = null
var spreadHit = null
var spreadModifier = null
var critModifier = null
var forceSTAB = null
var volatileStatus = null

func _init(data = null) -> void:
	if PSObject._skip_init:
		return
	super(data)
	if JS.truthy(JS.getp(data, "placeholderFor")):
		self.id = PSDexDataMod.toID(JS.getp(data, "placeholderFor"))
	self.fullname = ("move: " + self.name)
	self.effectType = "Move"
	self.type = PSUtils.getString(JS.getp(data, "type"))
	self.target = JS.getp(data, "target")
	self.basePower = JS.to_num(JS.getp(data, "basePower"))
	self.accuracy = JS.getp(data, "accuracy")
	var _t1 = JS.to_num(JS.getp(data, "critRatio"))
	self.critRatio = (_t1 if JS.truthy(_t1) else 1)
	var _t2 = PSUtils.getString(JS.getp(data, "baseMoveType"))
	self.baseMoveType = (_t2 if (_t2) else self.type)
	self.secondary = (JS.getp(data, "secondary") if JS.truthy(JS.getp(data, "secondary")) else null)
	var _t3 = (JS.getp(data, "secondaries") if JS.truthy(JS.getp(data, "secondaries")) else (([self.secondary] if JS.truthy(self.secondary) else self.secondary)))
	self.secondaries = (_t3 if JS.truthy(_t3) else null)
	self.hasSheerForceBoost = (JS.getp(data, "hasSheerForceBoost") if JS.truthy(JS.getp(data, "hasSheerForceBoost")) else false)
	var _t4 = JS.to_num(JS.getp(data, "priority"))
	self.priority = (_t4 if JS.truthy(_t4) else 0)
	self.category = JS.getp(data, "category")
	self.overrideOffensiveStat = (JS.getp(data, "overrideOffensiveStat") if JS.truthy(JS.getp(data, "overrideOffensiveStat")) else null)
	self.overrideOffensivePokemon = (JS.getp(data, "overrideOffensivePokemon") if JS.truthy(JS.getp(data, "overrideOffensivePokemon")) else null)
	self.overrideDefensiveStat = (JS.getp(data, "overrideDefensiveStat") if JS.truthy(JS.getp(data, "overrideDefensiveStat")) else null)
	self.overrideDefensivePokemon = (JS.getp(data, "overrideDefensivePokemon") if JS.truthy(JS.getp(data, "overrideDefensivePokemon")) else null)
	self.ignoreNegativeOffensive = (not not (JS.truthy(JS.getp(data, "ignoreNegativeOffensive"))))
	self.ignorePositiveDefensive = (not not (JS.truthy(JS.getp(data, "ignorePositiveDefensive"))))
	self.ignoreOffensive = (not not (JS.truthy(JS.getp(data, "ignoreOffensive"))))
	self.ignoreDefensive = (not not (JS.truthy(JS.getp(data, "ignoreDefensive"))))
	self.ignoreImmunity = ((JS.getp(data, "ignoreImmunity") if (not (JS.getp(data, "ignoreImmunity") == null)) else (self.category == "Status")))
	self.pp = JS.to_num(JS.getp(data, "pp"))
	self.noPPBoosts = (not not (JS.truthy((JS.getp(data, "isZ") if JS.nullish(JS.getp(data, "noPPBoosts")) else JS.getp(data, "noPPBoosts")))))
	self.status = (JS.getp(data, "status") if JS.truthy(JS.getp(data, "status")) else null)
	self.weather = (JS.getp(data, "weather") if JS.truthy(JS.getp(data, "weather")) else null)
	self.isZ = (JS.getp(data, "isZ") if JS.truthy(JS.getp(data, "isZ")) else false)
	self.isMax = (JS.getp(data, "isMax") if JS.truthy(JS.getp(data, "isMax")) else false)
	self.flags = (JS.getp(data, "flags") if JS.truthy(JS.getp(data, "flags")) else {})
	var _t5 = (((JS.getp(data, "selfSwitch")) if (JS.type_of(JS.getp(data, "selfSwitch")) == "string") else JS.getp(data, "selfSwitch")))
	self.selfSwitch = (_t5 if JS.truthy(_t5) else null)
	self.ignoreAbility = (JS.getp(data, "ignoreAbility") if JS.truthy(JS.getp(data, "ignoreAbility")) else false)
	self.damage = JS.getp(data, "damage")
	self.spreadHit = (JS.getp(data, "spreadHit") if JS.truthy(JS.getp(data, "spreadHit")) else false)
	self.forceSTAB = (not not (JS.truthy(JS.getp(data, "forceSTAB"))))
	self.volatileStatus = ((JS.getp(data, "volatileStatus")) if (JS.type_of(JS.getp(data, "volatileStatus")) == "string") else null)
	if (((((not (self.category == "Status"))) and (not (JS.truthy(JS.getp(data, "maxMove")))))) and ((not JS.seq(self.id, "struggle")))):
		self.maxMove = {"basePower": 1}
		if ((self.isMax) or (self.isZ)):
			pass
		elif not (JS.truthy(self.basePower)):
			JS.setp(self.maxMove, "basePower", 100)
		elif JS.includes(["Fighting", "Poison"], self.type):
			if (self.basePower >= 150):
				JS.setp(self.maxMove, "basePower", 100)
			elif (self.basePower >= 110):
				JS.setp(self.maxMove, "basePower", 95)
			elif (self.basePower >= 75):
				JS.setp(self.maxMove, "basePower", 90)
			elif (self.basePower >= 65):
				JS.setp(self.maxMove, "basePower", 85)
			elif (self.basePower >= 55):
				JS.setp(self.maxMove, "basePower", 80)
			elif (self.basePower >= 45):
				JS.setp(self.maxMove, "basePower", 75)
			else:
				JS.setp(self.maxMove, "basePower", 70)
		else:
			if (self.basePower >= 150):
				JS.setp(self.maxMove, "basePower", 150)
			elif (self.basePower >= 110):
				JS.setp(self.maxMove, "basePower", 140)
			elif (self.basePower >= 75):
				JS.setp(self.maxMove, "basePower", 130)
			elif (self.basePower >= 65):
				JS.setp(self.maxMove, "basePower", 120)
			elif (self.basePower >= 55):
				JS.setp(self.maxMove, "basePower", 110)
			elif (self.basePower >= 45):
				JS.setp(self.maxMove, "basePower", 100)
			else:
				JS.setp(self.maxMove, "basePower", 90)
	if (((((((((not (self.category == "Status"))) and (not (JS.truthy(JS.getp(data, "zMove")))))) and (not (self.isZ)))) and (not (self.isMax)))) and ((not JS.seq(self.id, "struggle")))):
		var basePower = self.basePower
		self.zMove = {}
		if (JS.getp(data, "multihit") is Array):
			basePower = basePower * 3
		if not (JS.truthy(basePower)):
			JS.setp(self.zMove, "basePower", 100)
		elif (basePower >= 140):
			JS.setp(self.zMove, "basePower", 200)
		elif (basePower >= 130):
			JS.setp(self.zMove, "basePower", 195)
		elif (basePower >= 120):
			JS.setp(self.zMove, "basePower", 190)
		elif (basePower >= 110):
			JS.setp(self.zMove, "basePower", 185)
		elif (basePower >= 100):
			JS.setp(self.zMove, "basePower", 180)
		elif (basePower >= 90):
			JS.setp(self.zMove, "basePower", 175)
		elif (basePower >= 80):
			JS.setp(self.zMove, "basePower", 160)
		elif (basePower >= 70):
			JS.setp(self.zMove, "basePower", 140)
		elif (basePower >= 60):
			JS.setp(self.zMove, "basePower", 120)
		else:
			JS.setp(self.zMove, "basePower", 100)
	if not (JS.truthy(self.gen)):
		if (((self.num >= 827)) and (not (self.isMax))):
			self.gen = 9
		elif (self.num >= 743):
			self.gen = 8
		elif (self.num >= 622):
			self.gen = 7
		elif (self.num >= 560):
			self.gen = 6
		elif (self.num >= 468):
			self.gen = 5
		elif (self.num >= 355):
			self.gen = 4
		elif (self.num >= 252):
			self.gen = 3
		elif (self.num >= 166):
			self.gen = 2
		elif (self.num >= 1):
			self.gen = 1
	PSDexDataMod.assignMissingFields(self, data)

