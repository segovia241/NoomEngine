class_name PSModChatbatsMoves
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/chatbats/moves.ts.

static var Moves: Dictionary = {
	"ancientpower": {"inherit": true, "category": "Physical", "secondary": null, "onAfterMoveSecondarySelf": JSFunction.new(PSModChatbatsMoves._ancientpower_onAfterMoveSecondarySelf_1, true), "desc": "If this move causes the opponent to faint, raises the user's Attack, Defense, Special Attack, Special Defense, and Speed by 1 stage.", "shortDesc": "Raise all stats by 1 if this move KOs the target."},
	"sandsearstorm": {"inherit": true, "onModifyMove": JSFunction.new(PSModChatbatsMoves._sandsearstorm_onModifyMove_2, true)},
	"mountainmaw": {"num": -101, "accuracy": 100, "basePower": 85, "category": "Physical", "name": "Mountain Maw", "pp": 10, "priority": 0, "flags": {"contact": 1, "protect": 1, "mirror": 1, "metronome": 1, "bite": 1}, "onTryMove": JSFunction.new(PSModChatbatsMoves._mountainmaw_onTryMove_3, true), "onTryHit": JSFunction.new(PSModChatbatsMoves._mountainmaw_onTryHit_4, true), "onPrepareHit": JSFunction.new(PSModChatbatsMoves._mountainmaw_onPrepareHit_5, true), "target": "normal", "type": "Rock", "contestType": "Clever", "shortDesc": "Breaks Screens.", "desc": "Breaks Screens."},
	"scavenge": {"num": -102, "accuracy": 100, "basePower": 100, "category": "Physical", "name": "Scavenge", "pp": 10, "priority": 0, "flags": {"contact": 1, "protect": 1, "mirror": 1, "metronome": 1}, "target": "normal", "type": "Poison", "contestType": "Tough", "onTryMove": JSFunction.new(PSModChatbatsMoves._scavenge_onTryMove_6, true), "onPrepareHit": JSFunction.new(PSModChatbatsMoves._scavenge_onPrepareHit_7, true), "onAfterMove": JSFunction.new(PSModChatbatsMoves._scavenge_onAfterMove_8, true), "shortDesc": "User regains their last used item, similar to Recycle.", "desc": "If the user has consumed their item, it will be restored."},
	"aquaring": {"inherit": true, "condition": {"onStart": JSFunction.new(PSModChatbatsMoves._aquaring_onStart_9, true), "onResidualOrder": 6, "onResidual": JSFunction.new(PSModChatbatsMoves._aquaring_onResidual_10, true), "onSourceModifyAtkPriority": 5, "onSourceModifyAtk": JSFunction.new(PSModChatbatsMoves._aquaring_onSourceModifyAtk_11, true), "onSourceModifySpAPriority": 5, "onSourceModifySpA": JSFunction.new(PSModChatbatsMoves._aquaring_onSourceModifySpA_12, true), "onModifyAtk": JSFunction.new(PSModChatbatsMoves._aquaring_onModifyAtk_13, true), "onModifySpA": JSFunction.new(PSModChatbatsMoves._aquaring_onModifySpA_14, true)}, "shortDesc": "2x Water power, 0.5x Fire damage, heal 1/16 HP per turn.", "desc": "User recovers 1/16 max HP per turn. While this is active, this Pokemon's Water power is 2x and Fire power against it is halved."},
	"ragingbull": {"num": 9999, "accuracy": 100, "basePower": 90, "category": "Physical", "priority": 0, "pp": 10, "name": "Raging Bull", "type": "Normal", "effectType": "Move", "flags": {"contact": 1, "protect": 1, "mirror": 1, "metronome": 1}, "shortDesc": "Type swaps to most effective (Water, Fighting, Fire, or Normal).", "desc": "Changes the move's and user's forme to the most effective against the target (Water, Fighting, Fire, or Normal).", "beforeMoveCallback": JSFunction.new(PSModChatbatsMoves._ragingbull_beforeMoveCallback_15, true), "onPrepareHit": JSFunction.new(PSModChatbatsMoves._ragingbull_onPrepareHit_16, true), "onModifyType": JSFunction.new(PSModChatbatsMoves._ragingbull_onModifyType_17, true), "target": "normal"},
	"iciclestorm": {"num": -1044, "accuracy": 95, "basePower": 90, "category": "Physical", "name": "Icicle Storm", "pp": 15, "priority": 0, "flags": {"protect": 1, "mirror": 1, "metronome": 1}, "onTryMove": JSFunction.new(PSModChatbatsMoves._iciclestorm_onTryMove_18, true), "onPrepareHit": JSFunction.new(PSModChatbatsMoves._iciclestorm_onPrepareHit_19, true), "self": {"onHit": JSFunction.new(PSModChatbatsMoves._iciclestorm_onHit_20, true)}, "target": "normal", "type": "Ice", "contestType": "Clever", "desc": "Sets Snow on-hit.", "shortDesc": "Sets Snow."},
	"springtidestorm": {"inherit": true, "onModifyMove": JSFunction.new(PSModChatbatsMoves._springtidestorm_onModifyMove_21, true)},
	"spitup": {"inherit": true, "type": "Poison"},
	"geyser": {"num": -104, "accuracy": 100, "basePower": 100, "category": "Physical", "name": "Geyser", "pp": 10, "priority": 0, "flags": {"protect": 1, "contact": 1, "mirror": 1, "metronome": 1}, "onTryMove": JSFunction.new(PSModChatbatsMoves._geyser_onTryMove_22, true), "onModifyMove": JSFunction.new(PSModChatbatsMoves._geyser_onModifyMove_23, true), "onPrepareHit": JSFunction.new(PSModChatbatsMoves._geyser_onPrepareHit_24, true), "onHit": JSFunction.new(PSModChatbatsMoves._geyser_onHit_25, true), "onAfterSubDamage": JSFunction.new(PSModChatbatsMoves._geyser_onAfterSubDamage_26, true), "target": "normal", "type": "Water", "desc": "This move is Special + no contact if it would be stronger.", "shortDesc": "This move is Special + no contact if it would be stronger."},
	"tidalsurge": {"num": -105, "accuracy": 100, "basePower": 0, "category": "Status", "name": "Tidal Surge", "pp": 10, "priority": 0, "flags": {"protect": 1, "reflectable": 1, "mirror": 1, "metronome": 1}, "onTryMove": JSFunction.new(PSModChatbatsMoves._tidalsurge_onTryMove_27, true), "onPrepareHit": JSFunction.new(PSModChatbatsMoves._tidalsurge_onPrepareHit_28, true), "onHit": JSFunction.new(PSModChatbatsMoves._tidalsurge_onHit_29, true), "weather": "raindance", "target": "normal", "type": "Water", "zMove": {"boost": {"spe": 1}}, "contestType": "Beautiful", "desc": "Encore + Rain Dance", "shortDesc": "Encore + Rain Dance"},
	"bonsaibounce": {"num": -106, "accuracy": 100, "basePower": 70, "category": "Physical", "name": "Bonsai Bounce", "pp": 10, "priority": 0, "flags": {"protect": 1, "contact": 1, "mirror": 1, "metronome": 1}, "onModifyPriority": JSFunction.new(PSModChatbatsMoves._bonsaibounce_onModifyPriority_30, true), "onBasePower": JSFunction.new(PSModChatbatsMoves._bonsaibounce_onBasePower_31, true), "onTryMove": JSFunction.new(PSModChatbatsMoves._bonsaibounce_onTryMove_32, true), "onPrepareHit": JSFunction.new(PSModChatbatsMoves._bonsaibounce_onPrepareHit_33, true), "target": "normal", "type": "Rock", "contestType": "Beautiful", "shortDesc": "+1 Priority and 2x power if target uses Water move.", "desc": "If the target is using a Water type move, this move will always move first and gains double power."},
	"ironstrike": {"num": -107, "accuracy": 100, "basePower": 50, "category": "Physical", "name": "Iron Strike", "pp": 15, "priority": 0, "flags": {"protect": 1, "contact": 1, "mirror": 1, "metronome": 1}, "onTryMove": JSFunction.new(PSModChatbatsMoves._ironstrike_onTryMove_34, true), "onPrepareHit": JSFunction.new(PSModChatbatsMoves._ironstrike_onPrepareHit_35, true), "target": "normal", "type": "Steel", "contestType": "Beautiful", "shortDesc": "Inflicts damage from hazards on target's side.", "desc": "Target takes damage from all entry hazards on their side of the field, unless they are immune."},
	"thunderkick": {"num": -1192, "name": "Thunder Kick", "type": "Electric", "basePower": 50, "accuracy": 100, "category": "Physical", "priority": 0, "pp": 5, "target": "normal", "contestType": "Beautiful", "onTryMove": JSFunction.new(PSModChatbatsMoves._thunderkick_onTryMove_36, true), "onPrepareHit": JSFunction.new(PSModChatbatsMoves._thunderkick_onPrepareHit_37, true), "flags": {"contact": 1, "protect": 1}},
	"thunderouskick": {"inherit": true, "secondary": null, "onHit": JSFunction.new(PSModChatbatsMoves._thunderouskick_onHit_38, true), "desc": "50% chance to reduce Defense by 1, 50% chance to inflict an additional 50 BP Electric type damage.", "shortDesc": "50% -1 Defense, 50% extra 50 BP Electric damage."},
	"stealthrock": {"num": 446, "accuracy": true, "basePower": 0, "category": "Status", "name": "Stealth Rock", "pp": 20, "priority": 0, "flags": {"reflectable": 1, "metronome": 1, "mustpressure": 1}, "sideCondition": "stealthrock", "condition": {"onSideStart": JSFunction.new(PSModChatbatsMoves._stealthrock_onSideStart_39, true), "onSwitchIn": JSFunction.new(PSModChatbatsMoves._stealthrock_onSwitchIn_40, true), "onHit": JSFunction.new(PSModChatbatsMoves._stealthrock_onHit_41, true)}, "target": "foeSide", "type": "Rock", "zMove": {"boost": {"def": 1}}, "contestType": "Cool"},
	"spikes": {"num": 191, "accuracy": true, "basePower": 0, "category": "Status", "name": "Spikes", "pp": 20, "priority": 0, "flags": {"reflectable": 1, "nonsky": 1, "metronome": 1, "mustpressure": 1}, "sideCondition": "spikes", "condition": {"onSideStart": JSFunction.new(PSModChatbatsMoves._spikes_onSideStart_42, true), "onSideRestart": JSFunction.new(PSModChatbatsMoves._spikes_onSideRestart_43, true), "onSwitchIn": JSFunction.new(PSModChatbatsMoves._spikes_onSwitchIn_44, true), "onHit": JSFunction.new(PSModChatbatsMoves._spikes_onHit_45, true)}, "target": "foeSide", "type": "Ground", "zMove": {"boost": {"def": 1}}, "contestType": "Clever"},
	"orderup": {"num": 856, "accuracy": 100, "basePower": 80, "category": "Physical", "name": "Order Up", "pp": 10, "priority": 0, "flags": {"protect": 1}, "condition": {"duration": 2, "onSwitchInPriority": -1, "onSwitchIn": JSFunction.new(PSModChatbatsMoves._orderup_onSwitchIn_46, true), "onFaint": JSFunction.new(PSModChatbatsMoves._orderup_onFaint_47, true)}, "onHit": JSFunction.new(PSModChatbatsMoves._orderup_onHit_48, true), "hasSheerForceBoost": true, "target": "normal", "type": "Dragon", "desc": "Dondozo eats a mon on the user's team, KOing it. Dondozo then gains a stat boost depending on the eaten mon's highest stat: +3 Attack for Atk/SpA, +2 Def/+2 SpD for Def/SpD, and +3 Speed for Speed.", "shortDesc": "Dondozo KOs an ally mon. Gain stat boost in ally's highest stat."},
	"toxicspikes": {"inherit": true, "condition": {"onSideStart": JSFunction.new(PSModChatbatsMoves._toxicspikes_onSideStart_49, true), "onSideRestart": JSFunction.new(PSModChatbatsMoves._toxicspikes_onSideRestart_50, true), "onSwitchIn": JSFunction.new(PSModChatbatsMoves._toxicspikes_onSwitchIn_51, true)}},
	"stickyweb": {"inherit": true, "condition": {"onSideStart": JSFunction.new(PSModChatbatsMoves._stickyweb_onSideStart_52, true), "onSwitchIn": JSFunction.new(PSModChatbatsMoves._stickyweb_onSwitchIn_53, true)}},
	"shatteredseal": {"num": -1002, "accuracy": true, "basePower": 90, "category": "Physical", "name": "Shattered Seal", "pp": 15, "pseudoWeather": "gravity", "priority": 0, "onTryMove": JSFunction.new(PSModChatbatsMoves._shatteredseal_onTryMove_54, true), "onPrepareHit": JSFunction.new(PSModChatbatsMoves._shatteredseal_onPrepareHit_55, true), "flags": {"contact": 1, "protect": 1, "mirror": 1, "metronome": 1}, "target": "normal", "type": "Ghost", "contestType": "Clever", "desc": "Sets gravity.", "shortDesc": "Sets gravity."},
	"alloutassault": {"num": -1003, "accuracy": 100, "basePower": 120, "category": "Physical", "name": "All-Out Assault", "pp": 5, "priority": 0, "onTryMove": JSFunction.new(PSModChatbatsMoves._alloutassault_onTryMove_56, true), "onPrepareHit": JSFunction.new(PSModChatbatsMoves._alloutassault_onPrepareHit_57, true), "onAfterMoveSecondarySelf": JSFunction.new(PSModChatbatsMoves._alloutassault_onAfterMoveSecondarySelf_58, true), "flags": {"contact": 1, "protect": 1, "mirror": 1, "metronome": 1}, "target": "normal", "type": "Fighting", "contestType": "Clever", "desc": "If this move KOs the target, raise the user's attack by 1. Otherwise, lower attack by 1.", "shortDesc": "On KO: +1 Atk. Otherwise -1 Atk."},
	"wickedblow": {"inherit": true, "beforeMoveCallback": JSFunction.new(PSModChatbatsMoves._wickedblow_beforeMoveCallback_59, true), "onTry": JSFunction.new(PSModChatbatsMoves._wickedblow_onTry_60, true), "desc": "This move will transform into Rapid Strike Urshifu/Surging Strikes if it would be less effective against the target.", "shortDesc": "Becomes Surging Strikes if it would be less effective."},
	"surgingstrikes": {"inherit": true, "beforeMoveCallback": JSFunction.new(PSModChatbatsMoves._surgingstrikes_beforeMoveCallback_61, true), "onTry": JSFunction.new(PSModChatbatsMoves._surgingstrikes_onTry_62, true), "desc": "This move will transform into Single Strike Urshifu/Wicked Blow if it would be less effective against the target. Does not work with Araquanid.", "shortDesc": "Becomes Wicked Blow if it would be less effective."},
	"twister": {"num": 239, "accuracy": 100, "basePower": 80, "category": "Special", "name": "Twister", "pp": 20, "priority": 0, "onHit": JSFunction.new(PSModChatbatsMoves._twister_onHit_63, true), "flags": {"protect": 1, "mirror": 1, "metronome": 1, "wind": 1}, "target": "allAdjacentFoes", "type": "Dragon", "contestType": "Cool", "desc": "Removes hazards, side conditions, and terrain. Lowers Evasion by 1.", "shortDesc": "-1 evasion; ends user and target hazards/terrain."},
	"magnetbomb": {"num": 443, "accuracy": true, "basePower": 90, "category": "Special", "name": "Magnet Bomb", "pp": 20, "priority": 0, "onHit": JSFunction.new(PSModChatbatsMoves._magnetbomb_onHit_64, true), "flags": {"protect": 1, "mirror": 1, "metronome": 1, "bullet": 1}, "target": "normal", "type": "Steel", "contestType": "Cool", "desc": "Changes the target's type to Steel.", "shortDesc": "Changes the target's type to Steel."},
	"triplekick": {"inherit": true, "basePower": 20, "basePowerCallback": JSFunction.new(PSModChatbatsMoves._triplekick_basePowerCallback_65, true)},
	"freezingglare": {"inherit": true, "secondary": {"chance": 30, "onHit": JSFunction.new(PSModChatbatsMoves._freezingglare_onHit_66, true)}, "desc": "30% chance to inflict Frostbite.", "shortDesc": "30% chance to inflict Frostbite."},
	"zippyzap": {"inherit": true, "category": "Special", "onTryMove": JSFunction.new(PSModChatbatsMoves._zippyzap_onTryMove_67, true), "onPrepareHit": JSFunction.new(PSModChatbatsMoves._zippyzap_onPrepareHit_68, true), "secondary": null, "desc": "Nearly always goes first.", "shortDesc": "Nearly always goes first."},
	"burnout": {"num": -1004, "accuracy": 100, "basePower": 70, "category": "Special", "name": "Burn Out", "pp": 20, "priority": 0, "onTryMove": JSFunction.new(PSModChatbatsMoves._burnout_onTryMove_69, true), "onPrepareHit": JSFunction.new(PSModChatbatsMoves._burnout_onPrepareHit_70, true), "onHit": JSFunction.new(PSModChatbatsMoves._burnout_onHit_71, true), "flags": {"contact": 1, "protect": 1, "mirror": 1, "metronome": 1}, "selfSwitch": true, "target": "normal", "type": "Fire", "contestType": "Cute", "desc": "User switches out after damaging the target.", "shortDesc": "User switches out after damaging the target."},
	"voltswitch": {"inherit": true, "onHit": JSFunction.new(PSModChatbatsMoves._voltswitch_onHit_72, true)},
	"flipturn": {"inherit": true, "onHit": JSFunction.new(PSModChatbatsMoves._flipturn_onHit_73, true)},
	"sizzlyslide": {"inherit": true, "basePower": 80, "onTryMove": JSFunction.new(PSModChatbatsMoves._sizzlyslide_onTryMove_74, true), "onPrepareHit": JSFunction.new(PSModChatbatsMoves._sizzlyslide_onPrepareHit_75, true)},
	"freezyfrost": {"inherit": true, "onTryMove": JSFunction.new(PSModChatbatsMoves._freezyfrost_onTryMove_76, true), "onPrepareHit": JSFunction.new(PSModChatbatsMoves._freezyfrost_onPrepareHit_77, true)},
	"bouncybubble": {"inherit": true, "onTryMove": JSFunction.new(PSModChatbatsMoves._bouncybubble_onTryMove_78, true), "onPrepareHit": JSFunction.new(PSModChatbatsMoves._bouncybubble_onPrepareHit_79, true)},
	"purify": {"inherit": true, "pp": 10, "flags": {"reflectable": 1, "heal": 1, "metronome": 1}, "onHit": JSFunction.new(PSModChatbatsMoves._purify_onHit_80, true), "target": "self", "desc": "Heals for 25% HP, or 50% if foe is statused.", "shortDesc": "Heals for 25% HP, or 50% if foe is statused."},
	"saltcurse": {"num": -1006, "accuracy": 100, "basePower": 70, "basePowerCallback": JSFunction.new(PSModChatbatsMoves._saltcurse_basePowerCallback_81, true), "onEffectiveness": JSFunction.new(PSModChatbatsMoves._saltcurse_onEffectiveness_82, true), "onTryMove": JSFunction.new(PSModChatbatsMoves._saltcurse_onTryMove_83, true), "onPrepareHit": JSFunction.new(PSModChatbatsMoves._saltcurse_onPrepareHit_84, true), "category": "Physical", "name": "Salt Curse", "pp": 10, "priority": 0, "flags": {"contact": 1, "protect": 1, "mirror": 1, "metronome": 1}, "target": "normal", "type": "Rock", "contestType": "Tough", "desc": "Double power if target is Paralyzed. Super-effective against Water and Steel.", "shortDesc": "2x BP if target is Paralyzed, Water type, or Steel type."},
	"flyby": {"num": -1006, "accuracy": 100, "basePower": 70, "category": "Special", "name": "Fly-by", "pp": 20, "priority": 0, "onTryMove": JSFunction.new(PSModChatbatsMoves._flyby_onTryMove_85, true), "onPrepareHit": JSFunction.new(PSModChatbatsMoves._flyby_onPrepareHit_86, true), "flags": {"protect": 1, "mirror": 1, "metronome": 1}, "selfSwitch": true, "secondary": {"chance": 50, "boosts": {"atk": -1}}, "target": "normal", "type": "Flying", "contestType": "Cute", "desc": "User switches out. Target: -1 Attack.", "shortDesc": "User switches out. Target: -1 Attack."},
	"silktrap": {"inherit": true, "condition": {"duration": 1, "onStart": JSFunction.new(PSModChatbatsMoves._silktrap_onStart_87, true), "onTryHitPriority": 3, "onTryHit": JSFunction.new(PSModChatbatsMoves._silktrap_onTryHit_88, true), "onHit": JSFunction.new(PSModChatbatsMoves._silktrap_onHit_89, true)}, "desc": "Protect. If contact: set Sticky Web.", "shortDesc": "Protect. If contact: set Sticky Web."},
	"heatsink": {"num": -1007, "accuracy": 100, "basePower": 80, "onTryMove": JSFunction.new(PSModChatbatsMoves._heatsink_onTryMove_90, true), "onPrepareHit": JSFunction.new(PSModChatbatsMoves._heatsink_onPrepareHit_91, true), "onModifyMove": JSFunction.new(PSModChatbatsMoves._heatsink_onModifyMove_92, true), "category": "Special", "name": "Heat Sink", "pp": 20, "priority": 0, "flags": {"protect": 1, "mirror": 1, "metronome": 1}, "drain": [1, 2], "target": "normal", "type": "Fire", "zMove": {"basePower": 160}, "contestType": "Clever", "desc": "50% drain. 75% drain instead if target is Burned.", "shortDesc": "50% drain. 75% drain if target is Burned."},
	"terastarstorm": {"inherit": true, "onModifyType": JSFunction.new(PSModChatbatsMoves._terastarstorm_onModifyType_93, true), "desc": "Type varies based on the user's primary type.", "shortDesc": "Type varies based on the user's primary type."},
	"grabapple": {"num": -1008, "accuracy": 100, "basePower": 100, "category": "Physical", "name": "Grab Apple", "pp": 10, "priority": 0, "flags": {"contact": 1, "protect": 1, "mirror": 1, "metronome": 1}, "target": "normal", "type": "Grass", "contestType": "Tough", "onTryMove": JSFunction.new(PSModChatbatsMoves._grabapple_onTryMove_94, true), "onPrepareHit": JSFunction.new(PSModChatbatsMoves._grabapple_onPrepareHit_95, true), "onAfterMove": JSFunction.new(PSModChatbatsMoves._grabapple_onAfterMove_96, true), "shortDesc": "User regains their last used item, similar to Recycle.", "desc": "If the user has consumed their item, it will be restored."},
	"sashimishuffle": {"num": -1009, "accuracy": true, "basePower": 0, "category": "Status", "name": "Sashimi Shuffle", "pp": 5, "priority": 0, "flags": {"metronome": 1}, "onTryMove": JSFunction.new(PSModChatbatsMoves._sashimishuffle_onTryMove_97, true), "onPrepareHit": JSFunction.new(PSModChatbatsMoves._sashimishuffle_onPrepareHit_98, true), "onHit": JSFunction.new(PSModChatbatsMoves._sashimishuffle_onHit_99, true), "self": {"onHit": JSFunction.new(PSModChatbatsMoves._sashimishuffle_onHit_100, true)}, "selfSwitch": true, "slotCondition": "sashimishuffle", "condition": {"onSwitchIn": JSFunction.new(PSModChatbatsMoves._sashimishuffle_onSwitchIn_101, true), "onSwap": JSFunction.new(PSModChatbatsMoves._sashimishuffle_onSwap_102, true)}, "target": "self", "type": "Normal", "zMove": {"effect": "clearnegativeboost"}, "contestType": "Cute", "shortDesc": "User switches. Next Pokemon heals 1/3 HP.", "desc": "User switches. Next Pokemon heals 1/3 HP."},
	"technoblast": {"inherit": true, "basePowerCallback": JSFunction.new(PSModChatbatsMoves._technoblast_basePowerCallback_103, true)},
	"crowverload": {"num": -1010, "accuracy": 100, "basePower": 12, "category": "Physical", "name": "Crowverload", "pp": 10, "priority": -4, "onTryMove": JSFunction.new(PSModChatbatsMoves._crowverload_onTryMove_104, true), "onPrepareHit": JSFunction.new(PSModChatbatsMoves._crowverload_onPrepareHit_105, true), "onTryHit": JSFunction.new(PSModChatbatsMoves._crowverload_onTryHit_106, true), "onAfterMove": JSFunction.new(PSModChatbatsMoves._crowverload_onAfterMove_107, true), "flags": {"protect": 1, "mirror": 1, "metronome": 1}, "multihit": [10, 10], "target": "normal", "type": "Dark", "zMove": {"basePower": 140}, "maxMove": {"basePower": 130}, "contestType": "Tough", "shortDesc": "Hits 10 times. User creates a Substitute.", "desc": "Hits 10 times. User creates a Substitute."},
	"naturesfury": {"num": -1011, "accuracy": true, "basePower": 0, "category": "Status", "name": "Nature's Fury", "pp": 20, "priority": 0, "flags": {"failencore": 1, "nosleeptalk": 1, "noassist": 1, "failcopycat": 1, "failmimic": 1, "failinstruct": 1}, "onModifyPriority": JSFunction.new(PSModChatbatsMoves._naturesfury_onModifyPriority_108, true), "onTryMove": JSFunction.new(PSModChatbatsMoves._naturesfury_onTryMove_109, true), "onTryHit": JSFunction.new(PSModChatbatsMoves._naturesfury_onTryHit_110, true), "callsMove": true, "target": "normal", "type": "Normal", "contestType": "Beautiful", "shortDesc": "Move used depends on Terrain.", "desc": "Move used depends on Terrain."},
	"mistymarch": {"num": -1012, "accuracy": 100, "basePower": 55, "category": "Physical", "name": "Misty March", "pp": 20, "priority": 0, "flags": {"contact": 1, "protect": 1, "mirror": 1, "metronome": 1}, "onTryMove": JSFunction.new(PSModChatbatsMoves._mistymarch_onTryMove_111, true), "onPrepareHit": JSFunction.new(PSModChatbatsMoves._mistymarch_onPrepareHit_112, true), "onModifyPriority": JSFunction.new(PSModChatbatsMoves._mistymarch_onModifyPriority_113, true), "target": "normal", "type": "Fairy", "contestType": "Cool", "shortDesc": "User on Misty Terrain: +1 priority.", "desc": "User on Misty Terrain: +1 priority."},
	"lightningleap": {"num": -1013, "accuracy": 100, "basePower": 55, "category": "Physical", "name": "Lightning Leap", "pp": 20, "priority": 0, "flags": {"contact": 1, "protect": 1, "mirror": 1, "metronome": 1}, "onTryMove": JSFunction.new(PSModChatbatsMoves._lightningleap_onTryMove_114, true), "onPrepareHit": JSFunction.new(PSModChatbatsMoves._lightningleap_onPrepareHit_115, true), "onModifyPriority": JSFunction.new(PSModChatbatsMoves._lightningleap_onModifyPriority_116, true), "target": "normal", "type": "Electric", "contestType": "Cool", "shortDesc": "User on Electric Terrain: +1 priority.", "desc": "User on Electric Terrain: +1 priority."},
	"wackywhack": {"num": -1014, "accuracy": 100, "basePower": 80, "category": "Physical", "name": "Wacky Whack", "pp": 20, "priority": 0, "flags": {"contact": 1, "protect": 1, "mirror": 1, "metronome": 1}, "onTryMove": JSFunction.new(PSModChatbatsMoves._wackywhack_onTryMove_117, true), "onPrepareHit": JSFunction.new(PSModChatbatsMoves._wackywhack_onPrepareHit_118, true), "onAfterMoveSecondarySelf": JSFunction.new(PSModChatbatsMoves._wackywhack_onAfterMoveSecondarySelf_119, true), "target": "normal", "type": "Psychic", "contestType": "Cool", "shortDesc": "User in Psychic Terrain: +1 Speed.", "desc": "User in Psychic Terrain: +1 Speed."},
	"bonemerang": {"inherit": true, "onAfterMove": JSFunction.new(PSModChatbatsMoves._bonemerang_onAfterMove_120, true), "shortDesc": "Returns last used item. Default Thick Club.", "desc": "Returns last used item. Defaults to Thick Club if none."},
	"electricterrain": {"inherit": true, "condition": {"effectType": "Terrain", "duration": 5, "durationCallback": JSFunction.new(PSModChatbatsMoves._electricterrain_durationCallback_121, true), "onSetStatus": JSFunction.new(PSModChatbatsMoves._electricterrain_onSetStatus_122, true), "onTryAddVolatile": JSFunction.new(PSModChatbatsMoves._electricterrain_onTryAddVolatile_123, true), "onBasePowerPriority": 6, "onBasePower": JSFunction.new(PSModChatbatsMoves._electricterrain_onBasePower_124, true), "onFieldStart": JSFunction.new(PSModChatbatsMoves._electricterrain_onFieldStart_125, true), "onDisableMove": JSFunction.new(PSModChatbatsMoves._electricterrain_onDisableMove_126, true), "onBeforeMovePriority": 6, "onBeforeMove": JSFunction.new(PSModChatbatsMoves._electricterrain_onBeforeMove_127, true), "onModifyMove": JSFunction.new(PSModChatbatsMoves._electricterrain_onModifyMove_128, true), "onFieldResidualOrder": 27, "onFieldResidualSubOrder": 7, "onFieldEnd": JSFunction.new(PSModChatbatsMoves._electricterrain_onFieldEnd_129, true)}, "shortDesc": "5 turns. Grounded: +Electric power, can't sleep, can't heal.", "desc": "5 turns. Grounded: +Electric power, can't sleep, can't use healing moves."},
	"mistyterrain": {"inherit": true, "condition": {"effectType": "Terrain", "duration": 5, "durationCallback": JSFunction.new(PSModChatbatsMoves._mistyterrain_durationCallback_130, true), "onSetStatus": JSFunction.new(PSModChatbatsMoves._mistyterrain_onSetStatus_131, true), "onTryAddVolatile": JSFunction.new(PSModChatbatsMoves._mistyterrain_onTryAddVolatile_132, true), "onBasePowerPriority": 6, "onBasePower": JSFunction.new(PSModChatbatsMoves._mistyterrain_onBasePower_133, true), "onFieldStart": JSFunction.new(PSModChatbatsMoves._mistyterrain_onFieldStart_134, true), "onFieldResidualOrder": 27, "onFieldResidualSubOrder": 7, "onFieldEnd": JSFunction.new(PSModChatbatsMoves._mistyterrain_onFieldEnd_135, true)}, "shortDesc": "5 turns. Can't status,-Dragon power vs grounded, +Fairy power.", "desc": "5 turns. Can't status,-Dragon power vs grounded, +Fairy power."},
	"lootbox": {"num": -1015, "accuracy": 100, "basePower": 0, "category": "Physical", "name": "Loot Box", "pp": 15, "priority": 0, "flags": {"protect": 1, "mirror": 1, "metronome": 1}, "onModifyMove": JSFunction.new(PSModChatbatsMoves._lootbox_onModifyMove_136, true), "onTryMove": JSFunction.new(PSModChatbatsMoves._lootbox_onTryMove_137, true), "onPrepareHit": JSFunction.new(PSModChatbatsMoves._lootbox_onPrepareHit_138, true), "target": "normal", "type": "Normal", "contestType": "Cute", "shortDesc": "Present but better."},
	"sinisterarrows": {"num": -1016, "accuracy": 100, "basePower": 50, "category": "Physical", "name": "Sinister Arrows", "pp": 10, "priority": 0, "flags": {"allyanim": 1, "metronome": 1, "futuremove": 1}, "ignoreImmunity": true, "onTry": JSFunction.new(PSModChatbatsMoves._sinisterarrows_onTry_139, true), "onTryMove": JSFunction.new(PSModChatbatsMoves._sinisterarrows_onTryMove_140, true), "condition": {"onStart": JSFunction.new(PSModChatbatsMoves._sinisterarrows_onStart_141, true), "onResidualOrder": 5, "onResidualSubOrder": 2, "onResidual": JSFunction.new(PSModChatbatsMoves._sinisterarrows_onResidual_142, true)}, "target": "normal", "type": "Ghost", "contestType": "Clever", "shortDesc": "Hits for 4 turns, even if user switches out."},
	"mortalspin": {"inherit": true, "category": "Special"},
	"lastbreakfast": {"num": -1020, "accuracy": 100, "basePower": 80, "category": "Physical", "name": "Last Breakfast", "pp": 15, "priority": 0, "flags": {"protect": 1, "mirror": 1, "metronome": 1, "contact": 1, "bite": 1}, "onHit": JSFunction.new(PSModChatbatsMoves._lastbreakfast_onHit_143, true), "onTryMove": JSFunction.new(PSModChatbatsMoves._lastbreakfast_onTryMove_144, true), "onPrepareHit": JSFunction.new(PSModChatbatsMoves._lastbreakfast_onPrepareHit_145, true), "target": "normal", "type": "Ghost", "contestType": "Cute", "shortDesc": "Eats X random berries, where X is fainted teammates."},
	"superfang": {"inherit": true, "flags": {"contact": 1, "protect": 1, "mirror": 1, "metronome": 1, "bite": 1}},
}

static func _ancientpower_onAfterMoveSecondarySelf_1(battle, pokemon = null, target = null, move = null):
	if ((((not (target)) or (target.fainted))) or ((JS.to_num(target.hp) <= 0))):
		battle.boost({"atk": 1, "def": 1, "spa": 1, "spd": 1, "spe": 1}, pokemon, pokemon, move)

static func _sandsearstorm_onModifyMove_2(battle, move = null, pokemon = null, target = null):
	if ((target) and (JS.includes(["raindance", "sandstorm"], target.effectiveWeather()))):
		JS.setp(move, "accuracy", true)

static func _mountainmaw_onTryMove_3(battle):
	battle.attrLastMove("[still]")

static func _mountainmaw_onTryHit_4(battle, pokemon = null):
	pokemon.side.removeSideCondition("reflect")
	pokemon.side.removeSideCondition("lightscreen")
	pokemon.side.removeSideCondition("auroraveil")

static func _mountainmaw_onPrepareHit_5(battle, target = null, source = null):
	battle.add("-anim", source, "Crunch", target)
	battle.add("-anim", source, "Rock Slide", target)

static func _scavenge_onTryMove_6(battle):
	battle.attrLastMove("[still]")

static func _scavenge_onPrepareHit_7(battle, target = null, source = null):
	battle.add("-anim", source, "Thief", target)

static func _scavenge_onAfterMove_8(battle, source = null):
	if JS.truthy(source.lastItem):
		var item = source.lastItem
		source.lastItem = ""
		source.setItem(item)
		battle.add("-item", source, battle.dex.items.get_(item), "[from] move: Scavenge")
	else:
		return JS.NULL

static func _aquaring_onStart_9(battle, pokemon = null):
	battle.add("-start", pokemon, "Aqua Ring")

static func _aquaring_onResidual_10(battle, pokemon = null):
	battle.heal(JS.div(pokemon.baseMaxhp, 16))

static func _aquaring_onSourceModifyAtk_11(battle, atk = null, attacker = null, defender = null, move = null):
	if (JS.getp(move, "type") == "Fire"):
		return battle.chainModify(0.5)

static func _aquaring_onSourceModifySpA_12(battle, atk = null, attacker = null, defender = null, move = null):
	if (JS.getp(move, "type") == "Fire"):
		return battle.chainModify(0.5)

static func _aquaring_onModifyAtk_13(battle, atk = null, attacker = null, defender = null, move = null):
	if (JS.getp(move, "type") == "Water"):
		return battle.chainModify(2)

static func _aquaring_onModifySpA_14(battle, atk = null, attacker = null, defender = null, move = null):
	if (JS.getp(move, "type") == "Water"):
		return battle.chainModify(2)

static func _ragingbull_beforeMoveCallback_15(battle, source = null, target = null, move = null):
	if target:
		var typeEffectiveness = {"Normal": battle.dex.getEffectiveness("Normal", target), "Water": battle.dex.getEffectiveness("Water", target), "Fighting": battle.dex.getEffectiveness("Fighting", target), "Fire": battle.dex.getEffectiveness("Fire", target)}
		var bestType = "Normal"
		var type = null
		var maxEffectiveness = (-INF)
		for _k1 in JS.keys(typeEffectiveness):
			type = _k1
			if (JS.to_num(JS.getp(typeEffectiveness, type)) > maxEffectiveness):
				maxEffectiveness = JS.getp(typeEffectiveness, type)
				bestType = type
		var forme = ""
		var _sw2 = bestType
		if JS.seq(_sw2, "Water"):
			forme = "-Paldea-Aqua"
		elif JS.seq(_sw2, "Fighting"):
			forme = "-Paldea-Combat"
		elif JS.seq(_sw2, "Fire"):
			forme = "-Paldea-Blaze"
		source.formeChange(("Tauros" + forme))
		battle.add("-ability", source, "Adaptability")
		JS.setp(source.m, "ragingBullMoveType", bestType)

static func _ragingbull_onPrepareHit_16(battle, target = null, source = null, move = null):
	battle.add("-anim", source, "Techno Blast", target)

static func _ragingbull_onModifyType_17(battle, move = null, pokemon = null, target = null):
	if JS.truthy(JS.getp(pokemon.m, "ragingBullMoveType")):
		JS.setp(move, "type", JS.getp(pokemon.m, "ragingBullMoveType"))

static func _iciclestorm_onTryMove_18(battle):
	battle.attrLastMove("[still]")

static func _iciclestorm_onPrepareHit_19(battle, target = null, source = null):
	battle.add("-anim", source, "Ice Shard", target)
	battle.add("-anim", source, "Ice Shard", target)
	battle.add("-anim", source, "Ice Shard", target)

static func _iciclestorm_onHit_20(battle, source = null):
	battle.field.setWeather("snowscape")

static func _springtidestorm_onModifyMove_21(battle, move = null, pokemon = null, target = null):
	if ((target) and (JS.includes(["sandstorm", "raindance"], target.effectiveWeather()))):
		JS.setp(move, "accuracy", true)

static func _geyser_onTryMove_22(battle):
	battle.attrLastMove("[still]")

static func _geyser_onModifyMove_23(battle, move = null, pokemon = null, target = null):
	if not (target):
		return null
	var atk = pokemon.getStat("atk", false, true)
	var spa = pokemon.getStat("spa", false, true)
	var def = target.getStat("def", false, true)
	var spd = target.getStat("spd", false, true)
	var physical = JS.floor_(JS.div(JS.floor_(JS.div(JS.floor_(((JS.floor_((JS.div((2 * pokemon.level), 5) + 2)) * 90) * atk)), def)), 50))
	var special = JS.floor_(JS.div(JS.floor_(JS.div(JS.floor_(((JS.floor_((JS.div((2 * pokemon.level), 5) + 2)) * 90) * spa)), spd)), 50))
	if (((physical < special)) or (((JS.seq(physical, special)) and (battle.randomChance(1, 2))))):
		JS.setp(move, "category", "Special")
		JS.setp(JS.getp(move, "flags"), "contact", null)

static func _geyser_onPrepareHit_24(battle, target = null, source = null):
	battle.add("-anim", source, "Water Spout", target)

static func _geyser_onHit_25(battle, target = null, source = null, move = null):
	if not (source.isAlly(target)):
		battle.hint((JS.getp(move, "category") + " Geyser"))

static func _geyser_onAfterSubDamage_26(battle, damage = null, target = null, source = null, move = null):
	if not (source.isAlly(target)):
		battle.hint((JS.getp(move, "category") + " Geyser"))

static func _tidalsurge_onTryMove_27(battle):
	battle.attrLastMove("[still]")

static func _tidalsurge_onPrepareHit_28(battle, target = null, source = null, move = null):
	battle.add("-anim", source, "Surf", target)

static func _tidalsurge_onHit_29(battle, target = null, source = null, move = null):
	battle.add("-anim", source, "Encore", target)
	target.addVolatile("encore")

static func _bonsaibounce_onModifyPriority_30(battle, priority = null, source = null):
	var foe = JS.getp(source.foes(), 0)
	if ((not (foe)) or (foe.fainted)):
		return priority
	var action = battle.queue.willMove(foe)
	if (not JS.seq((null if JS.nullish(action) else JS.getp(action, "choice")), "move")):
		return priority
	var move = JS.getp(action, "move")
	if ((null if JS.nullish(move) else JS.getp(move, "type")) == "Water"):
		return (priority + 1)
	else:
		return priority

static func _bonsaibounce_onBasePower_31(battle, basePower = null, source = null, target = null):
	var foe = JS.getp(source.foes(), 0)
	if ((not (foe)) or (foe.fainted)):
		return basePower
	var action = battle.queue.willMove(foe)
	if (not JS.seq((null if JS.nullish(action) else JS.getp(action, "choice")), "move")):
		return basePower
	var move = JS.getp(action, "move")
	if ((null if JS.nullish(move) else JS.getp(move, "type")) == "Water"):
		battle.add("-message", "Sudowoodo draws power from the water!")
		return (basePower + 70)
	else:
		return basePower

static func _bonsaibounce_onTryMove_32(battle):
	battle.attrLastMove("[still]")

static func _bonsaibounce_onPrepareHit_33(battle, target = null, source = null, move = null):
	battle.add("-anim", source, "Ivy Cudgel Rock", target)
	battle.add("-anim", source, "Splash")

static func _ironstrike_onTryMove_34(battle):
	battle.attrLastMove("[still]")

static func _ironstrike_onPrepareHit_35(battle, target = null, source = null, move = null):
	battle.add("-anim", source, "Metal Claw", target)

static func _thunderkick_onTryMove_36(battle):
	battle.attrLastMove("[still]")

static func _thunderkick_onPrepareHit_37(battle, t = null, s = null, m = null):
	battle.add("-anim", s, "High Jump Kick", t)
	battle.add("-anim", s, "Thunder", t)

static func _thunderouskick_onHit_38(battle, target = null, source = null, move = null):
	var randomNum = battle.random(2)
	if JS.seq(randomNum, 0):
		if (not JS.seq(JS.getp(target.boosts, "def"), -6)):
			battle.boost({"def": -1}, target, source, move)
	else:
		battle.add("-message", (source.name + " follows up with a Thunder Kick!"))
		battle.actions.useMove("thunderkick", source, {"target": target})

static func _stealthrock_onSideStart_39(battle, side = null):
	battle.add("-sidestart", side, "move: Stealth Rock")

static func _stealthrock_onSwitchIn_40(battle, pokemon = null):
	if ((((pokemon.hasItem("heavydutyboots")) and (not (JS.truthy(pokemon.side.getSideCondition("kingofthehill")))))) or (JS.truthy(pokemon.side.getSideCondition("orderup")))):
		return null
	var typeMod = JS.call_fn(battle.clampIntRange, battle, [pokemon.runEffectiveness(battle.dex.getActiveMove("stealthrock")), -6, 6])
	battle.damage(JS.div((pokemon.maxhp * (JS.num(pow(2, typeMod)))), 8))

static func _stealthrock_onHit_41(battle, pokemon = null, source = null, move = null):
	if JS.seq(JS.getp(move, "id"), "ironstrike"):
		if pokemon.hasItem("heavydutyboots"):
			return null
		var typeMod = JS.call_fn(battle.clampIntRange, battle, [pokemon.runEffectiveness(battle.dex.getActiveMove("stealthrock")), -6, 6])
		battle.damage(JS.div((pokemon.maxhp * (JS.num(pow(2, typeMod)))), 8))

static func _spikes_onSideStart_42(battle, side = null):
	battle.add("-sidestart", side, "Spikes")
	JS.setp(battle.effectState, "layers", 1)

static func _spikes_onSideRestart_43(battle, side = null):
	if (JS.to_num(JS.getp(battle.effectState, "layers")) >= 3):
		return false
	battle.add("-sidestart", side, "Spikes")
	JS.setp(battle.effectState, "layers", JS.to_num(JS.getp(battle.effectState, "layers")) + 1)

static func _spikes_onSwitchIn_44(battle, pokemon = null):
	if ((((((not (pokemon.isGrounded())) or (pokemon.hasItem("heavydutyboots")))) and (not (JS.truthy(pokemon.side.getSideCondition("kingofthehill")))))) or (JS.truthy(pokemon.side.getSideCondition("orderup")))):
		return null
	var damageAmounts = [0, 3, 4, 6]
	battle.damage(JS.div((JS.to_num(JS.getp(damageAmounts, JS.getp(battle.effectState, "layers"))) * pokemon.maxhp), 24))

static func _spikes_onHit_45(battle, pokemon = null, source = null, move = null):
	if JS.seq(JS.getp(move, "id"), "ironstrike"):
		if ((not (pokemon.isGrounded())) or (pokemon.hasItem("heavydutyboots"))):
			return null
		var damageAmounts = [0, 3, 4, 6]
		battle.damage(JS.div((JS.to_num(JS.getp(damageAmounts, JS.getp(battle.effectState, "layers"))) * pokemon.maxhp), 24))

static func _orderup_onSwitchIn_46(battle, pokemon = null):
	if (JS.getp(pokemon.baseSpecies, "baseSpecies") == "Dondozo"):
		if JS.truthy(JS.getp((pokemon), "storedVolatiles")):
			for _k1 in JS.keys(JS.getp((pokemon), "storedVolatiles")):
				var volatile = _k1
				pokemon.addVolatile(volatile)
		if JS.truthy(JS.getp((pokemon), "storedBoosts")):
			for _k2 in JS.keys(JS.getp((pokemon), "storedBoosts")):
				var stat = _k2
				var change = JS.getp(JS.getp((pokemon), "storedBoosts"), stat)
				if (not JS.seq(change, 0)):
					battle.boost({JS.key(stat): change}, pokemon)
		battle.add("-message", "Dondozo enjoyed its meal!")
		if ((JS.seq(JS.getp(battle.effectState, "eatenBoost"), "atk")) or (JS.seq(JS.getp(battle.effectState, "eatenBoost"), "spa"))):
			battle.boost({"atk": 3}, pokemon)
		elif ((JS.seq(JS.getp(battle.effectState, "eatenBoost"), "def")) or (JS.seq(JS.getp(battle.effectState, "eatenBoost"), "spd"))):
			battle.boost({"def": 2, "spd": 2}, pokemon)
		else:
			battle.boost({"spe": 3}, pokemon)
		pokemon.addVolatile("ordered")
		pokemon.side.removeSideCondition("orderup")
	else:
		var meal = pokemon
		pokemon.faint()
		var stats = ["atk", "def", "spa", "spd", "spe"]
		var highestStat = JS.getp(stats, 0)
		var maxStatValue = JS.getp(meal.storedStats, highestStat)
		var _it3 = stats
		var _i4 = 0
		while _i4 < _it3.size():
			var stat_2 = _it3[_i4]
			_i4 += 1
			if (JS.to_num(JS.getp(meal.storedStats, stat_2)) > maxStatValue):
				highestStat = stat_2
				maxStatValue = JS.getp(meal.storedStats, stat_2)
		JS.setp(battle.effectState, "eatenBoost", highestStat)

static func _orderup_onFaint_47(battle, pokemon = null):
	var side = pokemon.side
	var _f1 = func(p = null):
		return (((JS.getp(p.species, "name") == "Dondozo")) and (not (p.fainted)))
	var dondozo = JS.find(side.pokemon, _f1)
	if not (dondozo):
		return null
	battle.queue.insertChoice({"choice": "switch", "pokemon": pokemon, "target": dondozo})
	battle.checkFainted()

static func _orderup_onHit_48(battle, target = null, source = null, move = null):
	if JS.truthy(JS.getp(source.volatiles, "ordered")):
		return null
	if JS.seq(JS.getp(source.species, "id"), "mew"):
		return null
	source.side.addSideCondition("orderup")
	JS.setp((source), "storedBoosts", JS.merge([source.boosts]))
	JS.setp((source), "storedVolatiles", {})
	for _k1 in JS.keys(source.volatiles):
		var volatile = _k1
		JS.setp(JS.getp((source), "storedVolatiles"), volatile, JS.getp(source.volatiles, volatile))
	if JS.truthy(source.side.getSideCondition("orderup")):
		battle.add("-ability", source, "Order Up")
		battle.add("-message", "Select the Pokemon you would like to eat. Its highest base stat affects the boost you gain from this move.")
	source.switchFlag = true

static func _toxicspikes_onSideStart_49(battle, side = null):
	battle.add("-sidestart", side, "move: Toxic Spikes")
	JS.setp(battle.effectState, "layers", 1)

static func _toxicspikes_onSideRestart_50(battle, side = null):
	if (JS.to_num(JS.getp(battle.effectState, "layers")) >= 2):
		return false
	battle.add("-sidestart", side, "move: Toxic Spikes")
	JS.setp(battle.effectState, "layers", JS.to_num(JS.getp(battle.effectState, "layers")) + 1)

static func _toxicspikes_onSwitchIn_51(battle, pokemon = null):
	if ((not (pokemon.isGrounded())) and (not (JS.truthy(pokemon.side.getSideCondition("kingofthehill"))))):
		return null
	if pokemon.hasType("Poison"):
		battle.add("-sideend", pokemon.side, "move: Toxic Spikes", ("[of] " + JS.string(pokemon)))
		pokemon.side.removeSideCondition("toxicspikes")
	elif ((((pokemon.hasType("Steel")) or (((pokemon.hasItem("heavydutyboots")) and (not (JS.truthy(pokemon.side.getSideCondition("kingofthehill")))))))) or (JS.truthy(pokemon.side.getSideCondition("orderup")))):
		pass
	elif (JS.to_num(JS.getp(battle.effectState, "layers")) >= 2):
		pokemon.trySetStatus("tox", JS.getp(pokemon.side.foe.active, 0))
	else:
		pokemon.trySetStatus("psn", JS.getp(pokemon.side.foe.active, 0))

static func _stickyweb_onSideStart_52(battle, side = null):
	battle.add("-sidestart", side, "move: Sticky Web")

static func _stickyweb_onSwitchIn_53(battle, pokemon = null):
	if ((((not (pokemon.isGrounded())) or (pokemon.hasItem("heavydutyboots")))) and (not (JS.truthy(pokemon.side.getSideCondition("kingofthehill"))))):
		return null
	battle.add("-activate", pokemon, "move: Sticky Web")
	battle.boost({"spe": -1}, pokemon, JS.getp(pokemon.side.foe.active, 0), battle.dex.getActiveMove("stickyweb"))

static func _shatteredseal_onTryMove_54(battle):
	battle.attrLastMove("[still]")

static func _shatteredseal_onPrepareHit_55(battle, target = null, source = null):
	battle.add("-anim", source, "Spite", target)
	battle.add("-anim", source, "Spirit Shackle", target)

static func _alloutassault_onTryMove_56(battle):
	battle.attrLastMove("[still]")

static func _alloutassault_onPrepareHit_57(battle, target = null, source = null):
	battle.add("-anim", source, "All-Out Pummeling", target)

static func _alloutassault_onAfterMoveSecondarySelf_58(battle, pokemon = null, target = null, move = null):
	if ((((not (target)) or (target.fainted))) or ((JS.to_num(target.hp) <= 0))):
		battle.boost({"atk": 1}, pokemon, pokemon, move)
	else:
		battle.boost({"atk": -1}, pokemon, pokemon, move)

static func _wickedblow_beforeMoveCallback_59(battle, source = null, target = null, move = null):
	if target:
		JS.setp(battle.effectState, "surgingStrikesAlreadyUsed", 0)
		battle.add("-anim", source, "Techno Blast", target)
		var typeEffectiveness = {"Water": battle.dex.getEffectiveness("Water", target), "Dark": battle.dex.getEffectiveness("Dark", target)}
		var type = null
		var bestType = "Water"
		var maxEffectiveness = (-INF)
		for _k1 in JS.keys(typeEffectiveness):
			type = _k1
			if (JS.to_num(JS.getp(typeEffectiveness, type)) > maxEffectiveness):
				maxEffectiveness = JS.getp(typeEffectiveness, type)
				bestType = type
		if (bestType == "Dark"):
			battle.add("-message", "Urshifu takes pity on its foe and transforms into a weaker type!")
			source.formeChange("Urshifu-Rapid-Strike", JS.NULL, true)
			source.setAbility("Sniper")
			battle.add("-ability", source, "Sniper")
			var oldMove = "wickedblow"
			var newMove = "surgingstrikes"
			var oldMoveId = JS.call_fn(battle.toID, battle, [oldMove])
			var newMoveData = battle.dex.moves.get_(newMove)
			var _f2 = func(x = null):
				return JS.seq(JS.getp(x, "id"), oldMoveId)
			var oldMoveIdx = JS.find_index(source.moveSlots, _f2)
			if (oldMoveIdx >= 0):
				JS.setp(source.baseMoveSlots, oldMoveIdx, {"move": JS.getp(newMoveData, "name"), "id": JS.getp(newMoveData, "id"), "pp": JS.getp(newMoveData, "pp"), "maxpp": JS.getp(newMoveData, "pp"), "target": JS.getp(newMoveData, "target"), "disabled": false, "used": false})
				JS.setp(source.moveSlots, oldMoveIdx, JS.getp(source.baseMoveSlots, oldMoveIdx))
			battle.actions.useMove("surgingstrikes", source, {"target": target})
			JS.setp(battle.effectState, "surgingStrikesAlreadyUsed", 1)

static func _wickedblow_onTry_60(battle, source = null, target = null, move = null):
	if JS.seq(JS.getp(battle.effectState, "surgingStrikesAlreadyUsed"), 1):
		return JS.NULL

static func _surgingstrikes_beforeMoveCallback_61(battle, source = null, target = null, move = null):
	if JS.seq(JS.getp(source.species, "id"), "araquanid"):
		return null
	if target:
		JS.setp(battle.effectState, "wickedBlowAlreadyUsed", 0)
		battle.add("-anim", source, "Techno Blast", target)
		var typeEffectiveness = {"Dark": battle.dex.getEffectiveness("Dark", target), "Water": battle.dex.getEffectiveness("Water", target)}
		var type = null
		var bestType = "Dark"
		var maxEffectiveness = (-INF)
		for _k1 in JS.keys(typeEffectiveness):
			type = _k1
			if (JS.to_num(JS.getp(typeEffectiveness, type)) > maxEffectiveness):
				maxEffectiveness = JS.getp(typeEffectiveness, type)
				bestType = type
		if (bestType == "Water"):
			battle.add("-message", "Urshifu takes pity on its foe and transforms into a weaker type!")
			source.formeChange("Urshifu", JS.NULL, true)
			source.setAbility("Sniper")
			battle.add("-ability", source, "Sniper")
			var newMove = "wickedblow"
			var oldMoveId = "surgingstrikes"
			var newMoveData = battle.dex.moves.get_(newMove)
			var _f2 = func(x = null):
				return JS.seq(JS.getp(x, "id"), oldMoveId)
			var oldMoveIdx = JS.find_index(source.moveSlots, _f2)
			if (oldMoveIdx >= 0):
				JS.setp(source.baseMoveSlots, oldMoveIdx, {"move": JS.getp(newMoveData, "name"), "id": JS.getp(newMoveData, "id"), "pp": JS.getp(newMoveData, "pp"), "maxpp": JS.getp(newMoveData, "pp"), "target": JS.getp(newMoveData, "target"), "disabled": false, "used": false})
				JS.setp(source.moveSlots, oldMoveIdx, JS.getp(source.baseMoveSlots, oldMoveIdx))
			battle.actions.useMove("wickedblow", source, {"target": target})
			JS.setp(battle.effectState, "wickedBlowAlreadyUsed", 1)

static func _surgingstrikes_onTry_62(battle, source = null, target = null, move = null):
	if JS.seq(JS.getp(battle.effectState, "wickedBlowAlreadyUsed"), 1):
		return JS.NULL

static func _twister_onHit_63(battle, target = null, source = null, move = null):
	var success = (not not (JS.truthy(battle.boost({"evasion": -1}))))
	var removeAll = ["spikes", "toxicspikes", "stealthrock", "stickyweb", "gmaxsteelsurge"]
	var removeTarget = ([] + ["reflect"] + ["lightscreen"] + ["auroraveil"] + ["safeguard"] + ["mist"] + JS.iter(removeAll))
	var _it1 = removeTarget
	var _i2 = 0
	while _i2 < _it1.size():
		var targetCondition = _it1[_i2]
		_i2 += 1
		if target.side.removeSideCondition(targetCondition):
			if not (JS.includes(removeAll, targetCondition)):
				continue
			battle.add("-sideend", target.side, JS.getp(battle.dex.conditions.get_(targetCondition), "name"), "[from] move: Defog", ("[of] " + JS.string(source)))
			success = true
	var _it3 = removeAll
	var _i4 = 0
	while _i4 < _it3.size():
		var sideCondition = _it3[_i4]
		_i4 += 1
		if source.side.removeSideCondition(sideCondition):
			battle.add("-sideend", source.side, JS.getp(battle.dex.conditions.get_(sideCondition), "name"), "[from] move: Defog", ("[of] " + JS.string(source)))
			success = true
	battle.field.clearTerrain()
	return success

static func _magnetbomb_onHit_64(battle, target = null, source = null, move = null):
	target.setType("Steel")
	battle.add("-start", target, "typechange", "Steel")

static func _triplekick_basePowerCallback_65(battle, pokemon = null, target = null, move = null):
	return (20 * JS.getp(move, "hit"))

static func _freezingglare_onHit_66(battle, target = null, source = null, move = null):
	if not (target.hasType("Ice")):
		target.trySetStatus("frostbite", source, move)

static func _zippyzap_onTryMove_67(battle):
	battle.attrLastMove("[still]")

static func _zippyzap_onPrepareHit_68(battle, target = null, source = null):
	battle.add("-anim", source, "Extreme Speed", target)
	battle.add("-anim", source, "Thunder", target)

static func _burnout_onTryMove_69(battle):
	battle.attrLastMove("[still]")

static func _burnout_onPrepareHit_70(battle, target = null, source = null):
	battle.add("-anim", source, "Fire Spin", target)

static func _burnout_onHit_71(battle, target = null, source = null, move = null):
	if ((JS.seq(JS.getp(source.species, "id"), "jolteon")) or (JS.seq(JS.getp(source.species, "id"), "vaporeon"))):
		battle.add("-message", "Eevee uses its Fire Stone!")
		var currentHP = JS.div(source.hp, source.maxhp)
		source.formeChange("Flareon", JS.NULL, true)
		source.sethp((source.maxhp * currentHP))
		battle.add("-sethp", source, source.getHealth, "[from] move: Flip Turn", "[silent]")
		var newMoves = ["flipturn", "voltswitch", "sizzlyslide", "facade"]
		var _f1 = func(move_2 = null):
			var moveData = battle.dex.moves.get_(move_2)
			return {"move": JS.getp(moveData, "name"), "id": JS.getp(moveData, "id"), "pp": JS.getp(moveData, "pp"), "maxpp": JS.getp(moveData, "pp"), "target": JS.getp(moveData, "target"), "disabled": false, "used": false}
		source.moveSlots = JS.map(newMoves, _f1)
		JS.setp((source), "baseMoveSlots", JS.arr_slice(source.moveSlots))

static func _voltswitch_onHit_72(battle, target = null, source = null, move = null):
	if ((JS.seq(JS.getp(source.species, "id"), "flareon")) or (JS.seq(JS.getp(source.species, "id"), "vaporeon"))):
		battle.add("-message", "Eevee uses its Thunder Stone!")
		var currentHP = JS.div(source.hp, source.maxhp)
		source.formeChange("Jolteon", JS.NULL, true)
		source.sethp((source.maxhp * currentHP))
		battle.add("-sethp", source, source.getHealth, "[from] move: Flip Turn", "[silent]")
		var newMoves = ["flipturn", "burnout", "zippyzap", "freezyfrost"]
		var _f1 = func(move_2 = null):
			var moveData = battle.dex.moves.get_(move_2)
			return {"move": JS.getp(moveData, "name"), "id": JS.getp(moveData, "id"), "pp": JS.getp(moveData, "pp"), "maxpp": JS.getp(moveData, "pp"), "target": JS.getp(moveData, "target"), "disabled": false, "used": false}
		source.moveSlots = JS.map(newMoves, _f1)
		JS.setp((source), "baseMoveSlots", JS.arr_slice(source.moveSlots))

static func _flipturn_onHit_73(battle, target = null, source = null, move = null):
	if ((JS.seq(JS.getp(source.species, "id"), "jolteon")) or (JS.seq(JS.getp(source.species, "id"), "flareon"))):
		battle.add("-message", "Eevee uses its Water Stone!")
		var currentHP = JS.div(source.hp, source.maxhp)
		source.formeChange("Vaporeon", JS.NULL, true)
		source.sethp((source.maxhp * currentHP))
		battle.add("-sethp", source, source.getHealth, "[from] move: Flip Turn", "[silent]")
		var newMoves = ["voltswitch", "burnout", "recover", "scald"]
		var _f1 = func(move_2 = null):
			var moveData = battle.dex.moves.get_(move_2)
			return {"move": JS.getp(moveData, "name"), "id": JS.getp(moveData, "id"), "pp": JS.getp(moveData, "pp"), "maxpp": JS.getp(moveData, "pp"), "target": JS.getp(moveData, "target"), "disabled": false, "used": false}
		source.moveSlots = JS.map(newMoves, _f1)
		JS.setp((source), "baseMoveSlots", JS.arr_slice(source.moveSlots))

static func _sizzlyslide_onTryMove_74(battle):
	battle.attrLastMove("[still]")

static func _sizzlyslide_onPrepareHit_75(battle, target = null, source = null):
	battle.add("-anim", source, "Flame Charge", target)

static func _freezyfrost_onTryMove_76(battle):
	battle.attrLastMove("[still]")

static func _freezyfrost_onPrepareHit_77(battle, target = null, source = null):
	battle.add("-anim", source, "Blizzard", target)

static func _bouncybubble_onTryMove_78(battle):
	battle.attrLastMove("[still]")

static func _bouncybubble_onPrepareHit_79(battle, target = null, source = null):
	battle.add("-anim", source, "Bubble Beam", target)

static func _purify_onHit_80(battle, target = null, source = null):
	var foe = JS.getp(source.side.foe.active, 0)
	if ((((foe) and (not (foe.fainted)))) and (JS.truthy(foe.status))):
		battle.heal(JS.ceil_((source.maxhp * 0.5)), source)
	else:
		battle.heal(JS.ceil_((source.maxhp * 0.25)), source)

static func _saltcurse_basePowerCallback_81(battle, pokemon = null, target = null, move = null):
	if JS.seq(target.status, "par"):
		battle.debug("BP doubled on paralyzed target")
		return (JS.getp(move, "basePower") * 2)
	return JS.getp(move, "basePower")

static func _saltcurse_onEffectiveness_82(battle, typeMod = null, target = null, type = null):
	if (type == "Water"):
		return 1
	if (type == "Steel"):
		return 1

static func _saltcurse_onTryMove_83(battle):
	battle.attrLastMove("[still]")

static func _saltcurse_onPrepareHit_84(battle, target = null, source = null):
	battle.add("-anim", source, "Glare", target)
	battle.add("-anim", source, "Ivy Cudgel Rock", target)

static func _flyby_onTryMove_85(battle):
	battle.attrLastMove("[still]")

static func _flyby_onPrepareHit_86(battle, target = null, source = null):
	battle.add("-anim", source, "Dual Wingbeat", target)

static func _silktrap_onStart_87(battle, target = null):
	battle.add("-singleturn", target, "Protect")

static func _silktrap_onTryHit_88(battle, target = null, source = null, move = null):
	if battle.checkMoveBypassesProtect(move, source, target, false):
		return null
	if JS.getp(move, "smartTarget"):
		JS.setp(move, "smartTarget", false)
	else:
		battle.add("-activate", target, "move: Protect")
	var lockedmove = source.getVolatile("lockedmove")
	if JS.truthy(lockedmove):
		if JS.seq(JS.getp(JS.getp(source.volatiles, "lockedmove"), "duration"), 2):
			JS.del(source.volatiles, "lockedmove")
	if battle.checkMoveMakesContact(move, source, target):
		source.side.addSideCondition("stickyweb")
	return battle.NOT_FAIL

static func _silktrap_onHit_89(battle, target = null, source = null, move = null):
	if ((JS.getp(move, "isZOrMaxPowered")) and (battle.checkMoveMakesContact(move, source, target))):
		source.side.addSideCondition("stickyweb")

static func _heatsink_onTryMove_90(battle):
	battle.attrLastMove("[still]")

static func _heatsink_onPrepareHit_91(battle, target = null, source = null):
	battle.add("-anim", source, "Fire Spin", target)
	battle.add("-anim", source, "Bitter Blade", target)

static func _heatsink_onModifyMove_92(battle, move = null, source = null, target = null):
	if JS.seq((null if JS.nullish(target) else target.status), "brn"):
		JS.setp(move, "drain", [3, 4])

static func _terastarstorm_onModifyType_93(battle, move = null, pokemon = null):
	var types = pokemon.getTypes()
	var type = JS.getp(types, 0)
	if (type == "Bird"):
		type = "???"
	if (((type == "???")) and (JS.getp(types, 1))):
		type = JS.getp(types, 1)
	JS.setp(move, "type", type)
	if (JS.getp(pokemon.species, "name") == "Terapagos-Stellar"):
		JS.setp(move, "type", "Stellar")
		if (pokemon.getStat("atk", false, true) > pokemon.getStat("spa", false, true)):
			JS.setp(move, "category", "Physical")

static func _grabapple_onTryMove_94(battle):
	battle.attrLastMove("[still]")

static func _grabapple_onPrepareHit_95(battle, target = null, source = null):
	battle.add("-anim", source, "Grav Apple", target)
	battle.add("-anim", source, "Thief", target)

static func _grabapple_onAfterMove_96(battle, source = null):
	if JS.truthy(source.lastItem):
		var item = source.lastItem
		source.lastItem = ""
		source.setItem(item)
		battle.add("-item", source, battle.dex.items.get_(item), "[from] move: Grab Apple")
	else:
		return JS.NULL

static func _sashimishuffle_onTryMove_97(battle):
	battle.attrLastMove("[still]")

static func _sashimishuffle_onPrepareHit_98(battle, target = null, source = null):
	battle.add("-anim", source, "Order Up", target)
	battle.add("-anim", source, "Order Up", target)

static func _sashimishuffle_onHit_99(battle, target = null):
	if ((not (JS.truthy(battle.canSwitch(target.side)))) or (JS.truthy(JS.getp(target.volatiles, "commanded")))):
		battle.attrLastMove("[still]")
		battle.add("-fail", target)
		return battle.NOT_FAIL

static func _sashimishuffle_onHit_100(battle, source = null):
	source.skipPursuit = true

static func _sashimishuffle_onSwitchIn_101(battle, target = null):
	battle.singleEvent("Swap", battle.effect, battle.effectState, target)

static func _sashimishuffle_onSwap_102(battle, target = null):
	if not (target.fainted):
		target.heal(JS.div(target.maxhp, 3))
		battle.add("-heal", target, target.getHealth, "[from] move: Sashimi Shuffle")
		target.side.removeSlotCondition(target, "sashimishuffle")

static func _technoblast_basePowerCallback_103(battle, pokemon = null, target = null, move = null):
	if battle.field.isWeather("snowscape"):
		return (JS.getp(move, "basePower") * 1.3)
	else:
		return JS.getp(move, "basePower")

static func _crowverload_onTryMove_104(battle):
	battle.attrLastMove("[still]")

static func _crowverload_onPrepareHit_105(battle, target = null, source = null):
	battle.add("-anim", source, "Glare", target)
	battle.add("-anim", source, "X-Scissor", target)

static func _crowverload_onTryHit_106(battle, source = null, target = null, move = null):
	if JS.truthy(JS.getp(source.volatiles, "substitute")):
		battle.add("-fail", source, "move: Crowverload")
		return battle.NOT_FAIL

static func _crowverload_onAfterMove_107(battle, source = null, target = null, move = null):
	battle.actions.useMove("substitute", source, {})

static func _naturesfury_onModifyPriority_108(battle, priority = null, source = null, target = null, move = null):
	if battle.field.isTerrain("electricterrain"):
		return (priority + 1)
	elif battle.field.isTerrain("grassyterrain"):
		return (priority + 1)
	elif battle.field.isTerrain("mistyterrain"):
		return (priority + 1)
	elif battle.field.isTerrain("psychicterrain"):
		return priority
	else:
		return (priority + 2)

static func _naturesfury_onTryMove_109(battle):
	battle.attrLastMove("[still]")

static func _naturesfury_onTryHit_110(battle, target = null, pokemon = null):
	var move = "extremespeed"
	if battle.field.isTerrain("electricterrain"):
		move = "lightningleap"
	elif battle.field.isTerrain("grassyterrain"):
		move = "grassyglide"
	elif battle.field.isTerrain("mistyterrain"):
		move = "mistymarch"
	elif battle.field.isTerrain("psychicterrain"):
		move = "wackywhack"
	battle.actions.useMove(move, pokemon, {"target": target})
	return JS.NULL

static func _mistymarch_onTryMove_111(battle):
	battle.attrLastMove("[still]")

static func _mistymarch_onPrepareHit_112(battle, target = null, source = null):
	battle.add("-anim", source, "Play Rough", target)

static func _mistymarch_onModifyPriority_113(battle, priority = null, source = null, target = null, move = null):
	if ((battle.field.isTerrain("mistyterrain")) and (source.isGrounded())):
		return (priority + 1)

static func _lightningleap_onTryMove_114(battle):
	battle.attrLastMove("[still]")

static func _lightningleap_onPrepareHit_115(battle, target = null, source = null):
	battle.add("-anim", source, "Volt Tackle", target)

static func _lightningleap_onModifyPriority_116(battle, priority = null, source = null, target = null, move = null):
	if ((battle.field.isTerrain("electricterrain")) and (source.isGrounded())):
		return (priority + 1)

static func _wackywhack_onTryMove_117(battle):
	battle.attrLastMove("[still]")

static func _wackywhack_onPrepareHit_118(battle, target = null, source = null):
	battle.add("-anim", source, "Zed Headbutt", target)
	battle.add("-anim", source, "Thief", target)

static func _wackywhack_onAfterMoveSecondarySelf_119(battle, source = null, target = null, move = null):
	if ((battle.field.isTerrain("psychicterrain")) and (source.isGrounded())):
		battle.boost({"spe": 1}, source, source)

static func _bonemerang_onAfterMove_120(battle, source = null):
	var item = (source.lastItem if JS.truthy(source.lastItem) else "thickclub")
	source.lastItem = ""
	source.setItem(item)
	battle.add("-item", source, battle.dex.items.get_(item), "[from] move: Bonemerang")

static func _electricterrain_durationCallback_121(battle, source = null, effect = null):
	if (null if JS.nullish(source) else source.hasItem("terrainextender")):
		return 8
	return 5

static func _electricterrain_onSetStatus_122(battle, status = null, target = null, source = null, effect = null):
	if ((((JS.seq(JS.getp(status, "id"), "slp")) and (target.isGrounded()))) and (not (JS.truthy(target.isSemiInvulnerable())))):
		if ((JS.seq(JS.getp(effect, "id"), "yawn")) or ((((JS.getp(effect, "effectType") == "Move")) and (not (JS.truthy(JS.getp(effect, "secondaries"))))))):
			battle.add("-activate", target, "move: Electric Terrain")
		return false

static func _electricterrain_onTryAddVolatile_123(battle, status = null, target = null):
	if ((not (target.isGrounded())) or (JS.truthy(target.isSemiInvulnerable()))):
		return null
	if JS.seq(JS.getp(status, "id"), "yawn"):
		battle.add("-activate", target, "move: Electric Terrain")
		return JS.NULL

static func _electricterrain_onBasePower_124(battle, basePower = null, attacker = null, defender = null, move = null):
	if (((((JS.getp(move, "type") == "Electric")) and (attacker.isGrounded()))) and (not (JS.truthy(attacker.isSemiInvulnerable())))):
		battle.debug("electric terrain boost")
		return battle.chainModify([5325, 4096])

static func _electricterrain_onFieldStart_125(battle, field = null, source = null, effect = null):
	if ((null if JS.nullish(effect) else JS.getp(effect, "effectType")) == "Ability"):
		battle.add("-fieldstart", "move: Electric Terrain", ("[from] ability: " + JS.getp(effect, "name")), ("[of] " + JS.string(source)))
	else:
		battle.add("-fieldstart", "move: Electric Terrain")

static func _electricterrain_onDisableMove_126(battle, pokemon = null):
	var _it1 = pokemon.moveSlots
	var _i2 = 0
	while _i2 < _it1.size():
		var moveSlot = _it1[_i2]
		_i2 += 1
		if JS.truthy(JS.getp(JS.getp(battle.dex.moves.get_(JS.getp(moveSlot, "id")), "flags"), "heal")):
			pokemon.disableMove(JS.getp(moveSlot, "id"))

static func _electricterrain_onBeforeMove_127(battle, pokemon = null, target = null, move = null):
	if ((((JS.truthy(JS.getp(JS.getp(move, "flags"), "heal"))) and (not (JS.getp(move, "isZ"))))) and (not (JS.getp(move, "isMax")))):
		battle.add("cant", pokemon, "move: Electric Terrain", move)
		return false

static func _electricterrain_onModifyMove_128(battle, move = null, pokemon = null, target = null):
	if ((((JS.truthy(JS.getp(JS.getp(move, "flags"), "heal"))) and (not (JS.getp(move, "isZ"))))) and (not (JS.getp(move, "isMax")))):
		battle.add("cant", pokemon, "move: Electric Terrain", move)
		return false

static func _electricterrain_onFieldEnd_129(battle):
	battle.add("-fieldend", "move: Electric Terrain")

static func _mistyterrain_durationCallback_130(battle, source = null, effect = null):
	if (null if JS.nullish(source) else source.hasItem("terrainextender")):
		return 8
	return 5

static func _mistyterrain_onSetStatus_131(battle, status = null, target = null, source = null, effect = null):
	if ((not (target.isGrounded())) or (JS.truthy(target.isSemiInvulnerable()))):
		return null
	if ((JS.truthy(effect)) and (((JS.getp((effect), "status")) or (JS.seq(JS.getp(effect, "id"), "yawn"))))):
		battle.add("-activate", target, "move: Misty Terrain")
	return false

static func _mistyterrain_onTryAddVolatile_132(battle, status = null, target = null, source = null, effect = null):
	if ((not (target.isGrounded())) or (JS.truthy(target.isSemiInvulnerable()))):
		return null
	if JS.seq(JS.getp(status, "id"), "confusion"):
		if (((JS.getp(effect, "effectType") == "Move")) and (not (JS.truthy(JS.getp(effect, "secondaries"))))):
			battle.add("-activate", target, "move: Misty Terrain")
		return JS.NULL

static func _mistyterrain_onBasePower_133(battle, basePower = null, attacker = null, defender = null, move = null):
	if (((((JS.getp(move, "type") == "Dragon")) and (defender.isGrounded()))) and (not (JS.truthy(defender.isSemiInvulnerable())))):
		battle.debug("misty terrain weaken")
		return battle.chainModify(0.5)
	if (((((JS.getp(move, "type") == "Fairy")) and (attacker.isGrounded()))) and (not (JS.truthy(attacker.isSemiInvulnerable())))):
		battle.debug("misty terrain boost")
		return battle.chainModify([5325, 4096])

static func _mistyterrain_onFieldStart_134(battle, field = null, source = null, effect = null):
	if ((null if JS.nullish(effect) else JS.getp(effect, "effectType")) == "Ability"):
		battle.add("-fieldstart", "move: Misty Terrain", ("[from] ability: " + JS.getp(effect, "name")), ("[of] " + JS.string(source)))
	else:
		battle.add("-fieldstart", "move: Misty Terrain")

static func _mistyterrain_onFieldEnd_135(battle):
	battle.add("-fieldend", "Misty Terrain")

static func _lootbox_onModifyMove_136(battle, move = null, pokemon = null, target = null):
	var rand = battle.random(8)
	if (rand < 2):
		JS.setp(move, "basePower", 0)
	elif (rand < 4):
		JS.setp(move, "basePower", 60)
	elif (rand < 6):
		JS.setp(move, "basePower", 120)
	else:
		JS.setp(move, "basePower", 150)

static func _lootbox_onTryMove_137(battle):
	battle.attrLastMove("[still]")

static func _lootbox_onPrepareHit_138(battle, target = null, source = null):
	battle.add("-anim", source, "Explosion", target)
	battle.add("-anim", source, "Mind Blown", target)

static func _sinisterarrows_onTry_139(battle, source = null, target = null):
	if not (JS.truthy(target.side.addSlotCondition(target, "sinisterarrows"))):
		return false
	JS.assign(JS.getp(JS.getp(target.side.slotConditions, target.position), "sinisterarrows"), {"move": "sinisterarrows", "source": source, "moveData": {"id": "sinisterarrows", "name": "Sinister Arrows", "accuracy": 100, "basePower": 50, "category": "Physical", "priority": 0, "flags": {"allyanim": 1, "metronome": 1, "futuremove": 1}, "ignoreImmunity": false, "effectType": "Move", "type": "Ghost"}})
	battle.add("-start", source, "move: Sinister Arrows")
	return battle.NOT_FAIL

static func _sinisterarrows_onTryMove_140(battle, target = null, source = null, move = null):
	battle.add("-anim", source, "Curse", target)
	battle.add("-anim", source, "Spite", target)

static func _sinisterarrows_onStart_141(battle, target = null):
	JS.setp(battle.effectState, "targetSlot", target.getSlot())
	JS.setp(battle.effectState, "endingTurn", (((battle.turn - 1)) + 3))

static func _sinisterarrows_onResidual_142(battle, target = null):
	var data = battle.effectState
	var move = battle.dex.moves.get_(JS.getp(data, "move"))
	if ((target.fainted) or (JS.seq(target, JS.getp(data, "source")))):
		battle.hint((JS.getp(move, "name") + " did not hit because the target is " + (("fainted" if target.fainted else "the user")) + "."))
		return null
	if not (JS.truthy(battle.getOverflowedTurnCount())):
		return null
	target.removeVolatile("Protect")
	target.removeVolatile("Endure")
	if ((JS.truthy(JS.call_method(JS.getp(data, "source"), "hasAbility", ["infiltrator"]))) and ((JS.to_num(battle.gen) >= 6))):
		JS.setp(JS.getp(data, "moveData"), "infiltrates", true)
	if ((JS.truthy(JS.call_method(JS.getp(data, "source"), "hasAbility", ["normalize"]))) and ((JS.to_num(battle.gen) >= 6))):
		JS.setp(JS.getp(data, "moveData"), "type", "Normal")
	var hitMove = battle.dex.Move.new(JS.getp(data, "moveData"))
	battle.actions.trySpreadMoveHit([target], JS.getp(data, "source"), hitMove, true)
	battle.hint((JS.getp(move, "name") + " hits."))
	if ((((JS.truthy(JS.getp(JS.getp(data, "source"), "isActive"))) and (JS.truthy(JS.call_method(JS.getp(data, "source"), "hasItem", ["lifeorb"]))))) and ((JS.to_num(battle.gen) >= 5))):
		battle.singleEvent("AfterMoveSecondarySelf", JS.call_method(JS.getp(data, "source"), "getItem", []), JS.getp(JS.getp(data, "source"), "itemState"), JS.getp(data, "source"), target, JS.call_method(JS.getp(data, "source"), "getItem", []))
	battle.activeMove = JS.NULL
	battle.checkWin()
	if (battle.getOverflowedTurnCount() >= JS.to_num(JS.getp(battle.effectState, "endingTurn"))):
		target.side.removeSlotCondition(battle.getAtSlot(JS.getp(battle.effectState, "targetSlot")), "sinisterarrows")

static func _lastbreakfast_onHit_143(battle, target = null, source = null, move = null):
	var numberBerries = (0 + (1 * JS.to_num(source.side.totalFainted)))
	var i = 0
	while (i < numberBerries):
		var possibleBerries = ["aguavberry", "apicotberry", "enigmaberry", "figyberry", "ganlonberry", "iapapaberry", "keeberry", "lansatberry", "leppaberry", "liechiberry", "lumberry", "magoberry", "marangaberry", "micleberry", "oranberry", "petayaberry", "salacberry", "sitrusberry", "starfberry", "wikiberry", "aspearberry", "cheriberry", "chestoberry", "lumberry", "pechaberry", "rawstberry", "persimberry"]
		var chosenBerry = battle.sample(possibleBerries)
		var berry = battle.dex.items.get_(chosenBerry)
		if ((JS.truthy(source.hp)) and (JS.getp(berry, "isBerry"))):
			if JS.truthy(battle.singleEvent("Eat", berry, JS.NULL, source, source, move)):
				battle.runEvent("EatItem", source, source, move, berry)
			if JS.truthy(JS.getp(berry, "onEat")):
				source.ateBerry = true
		i = i + 1

static func _lastbreakfast_onTryMove_144(battle):
	battle.attrLastMove("[still]")

static func _lastbreakfast_onPrepareHit_145(battle, target = null, source = null):
	battle.add("-anim", source, "Curse", target)
	battle.add("-anim", source, "Bug Bite", target)

