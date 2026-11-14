class_name PSItem
extends PSBasicEffect
## GENERADO por tools/battle/transpiler/ts2gd.js desde pokemon-showdown/sim/dex-items.ts (Item).
## No editar a mano: cambiar el transpilador o tools/battle/transpiler/overrides/.

var fling = null
var onDrive = null
var onMemory = null
var megaStone = null
var zMove = null
var zMoveType = null
var zMoveFrom = null
var itemUser = null
var isBerry = null
var ignoreKlutz = null
var onPlate = null
var isGem = null
var isPokeball = null
var isPrimalOrb = null
var condition = null
var forcedForme = null
var isChoice = null
var naturalGift = null
var spritenum = null
var boosts = null
var onEat = null
var onUse = null
var onStart = null
var onEnd = null

func _init(data = null) -> void:
	if PSObject._skip_init:
		return
	super(data)
	self.fullname = ("item: " + self.name)
	self.effectType = "Item"
	self.fling = (JS.getp(data, "fling") if JS.truthy(JS.getp(data, "fling")) else null)
	self.onDrive = (JS.getp(data, "onDrive") if JS.truthy(JS.getp(data, "onDrive")) else null)
	self.onMemory = (JS.getp(data, "onMemory") if JS.truthy(JS.getp(data, "onMemory")) else null)
	self.megaStone = (JS.getp(data, "megaStone") if JS.truthy(JS.getp(data, "megaStone")) else null)
	self.zMove = (JS.getp(data, "zMove") if JS.truthy(JS.getp(data, "zMove")) else null)
	self.zMoveType = (JS.getp(data, "zMoveType") if JS.truthy(JS.getp(data, "zMoveType")) else null)
	self.zMoveFrom = (JS.getp(data, "zMoveFrom") if JS.truthy(JS.getp(data, "zMoveFrom")) else null)
	self.itemUser = (JS.getp(data, "itemUser") if JS.truthy(JS.getp(data, "itemUser")) else null)
	self.isBerry = (not not (JS.truthy(JS.getp(data, "isBerry"))))
	self.ignoreKlutz = (not not (JS.truthy(JS.getp(data, "ignoreKlutz"))))
	self.onPlate = (JS.getp(data, "onPlate") if JS.truthy(JS.getp(data, "onPlate")) else null)
	self.isGem = (not not (JS.truthy(JS.getp(data, "isGem"))))
	self.isPokeball = (not not (JS.truthy(JS.getp(data, "isPokeball"))))
	self.isPrimalOrb = (not not (JS.truthy(JS.getp(data, "isPrimalOrb"))))
	if not (JS.truthy(self.gen)):
		if (self.num >= 1124):
			self.gen = 9
		elif (self.num >= 927):
			self.gen = 8
		elif (self.num >= 689):
			self.gen = 7
		elif (self.num >= 577):
			self.gen = 6
		elif (self.num >= 537):
			self.gen = 5
		elif (self.num >= 377):
			self.gen = 4
		else:
			self.gen = 3
	if self.isBerry:
		self.fling = {"basePower": 10}
	if ((self.onPlate) and (JS.call_method(self.id, "endsWith", ["plate"]))):
		self.fling = {"basePower": 90}
	if self.onDrive:
		self.fling = {"basePower": 70}
	if JS.truthy(self.megaStone):
		self.fling = {"basePower": 80}
	if self.onMemory:
		self.fling = {"basePower": 50}
	PSDexDataMod.assignMissingFields(self, data)

