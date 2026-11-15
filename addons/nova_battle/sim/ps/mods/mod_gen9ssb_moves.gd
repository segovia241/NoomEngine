class_name PSModGen9ssbMoves
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/gen9ssb/moves.ts.

static var Moves: Dictionary = {
	"equipaegislash": {"accuracy": 100, "basePower": 80, "category": "Physical", "shortDesc": "50% +1 Atk, 50% +1 Def, eats berry.", "desc": "This move has a 50% chance to raise the user's Attack by 1 stage and a 50% chance to raise the user's Defense by 1 stage. After using the move, the user eats its berry if holding one.", "name": "Equip Aegislash", "gen": 9, "pp": 10, "priority": 0, "flags": {"protect": 1, "mirror": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._equipaegislash_onTryMove_1, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._equipaegislash_onPrepareHit_2, true), "secondaries": [{"chance": 50, "self": {"boosts": {"atk": 1}}}, {"chance": 50, "self": {"boosts": {"def": 1}}}], "self": {"onHit": JSFunction.new(PSModGen9ssbMoves._equipaegislash_onHit_3, true)}, "target": "normal", "type": "Steel"},
	"smelt": {"accuracy": true, "basePower": 0, "category": "Status", "shortDesc": "User burns itself and gains +2 Spe/+1 Atk.", "desc": "This move burns the user, raises their Speed by 2 stages, and raises their Attack by 1 stage.", "name": "Smelt", "gen": 9, "pp": 10, "priority": 0, "flags": {}, "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._smelt_onPrepareHit_4, true), "onHit": JSFunction.new(PSModGen9ssbMoves._smelt_onHit_5, true), "target": "self", "type": "Steel"},
	"iamatomic": {"accuracy": 100, "basePower": 140, "category": "Special", "shortDesc": "Lowers user's Def, Sp. Atk and Speed by 2 stages.", "desc": "Lowers the user's Defense, Special Attack, and Speed by 2 stages.", "name": "I. AM. ATOMIC.", "gen": 9, "pp": 5, "priority": 0, "flags": {"protect": 1}, "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._iamatomic_onPrepareHit_6, true), "self": {"boosts": {"spe": -2, "def": -2, "spa": -2}}, "target": "normal", "type": "Ghost"},
	"freeswitchbutton": {"accuracy": true, "basePower": 0, "category": "Status", "shortDesc": "Haze + Parting Shot + Replacement heals 33%.", "desc": "Resets the stat stages of all active Pokemon to 0, then lowers the foe's Attack and Special Attack by 1 stage each while switching out. The Pokemon that switches in heals 33% of its maximum HP. This move bypasses all Protect-like effects.", "name": "Free Switch Button", "gen": 9, "pp": 10, "priority": 0, "flags": {}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._freeswitchbutton_onTryMove_7, true), "onHit": JSFunction.new(PSModGen9ssbMoves._freeswitchbutton_onHit_8, true), "selfSwitch": true, "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._freeswitchbutton_onPrepareHit_9, true), "slotCondition": "freeswitchbutton", "condition": {"onSwitchIn": JSFunction.new(PSModGen9ssbMoves._freeswitchbutton_onSwitchIn_10, true)}, "target": "self", "type": "Water"},
	"spicierextract": {"accuracy": true, "basePower": 0, "category": "Status", "shortDesc": "Leech Seed + Heal Block + Infestation", "desc": "Applies the effects of Leech Seed, Heal Block, and partial trapping to the target, causing the user to steal 1/8 of the target's maximum HP at the end of each turn until the target switches out, preventing the target from using any moves, items, or Abilities that heal HP for 5 turns, and preventing the target from switching out while damaging it for an additional 1/8 of its maximum HP at the end of each turn for 4-5 turns. If the target uses Baton Pass, the effects of Leech Seed, Heal Block, and partial trapping will remain in effect for the replacement.", "name": "Spicier Extract", "pp": 15, "priority": 0, "flags": {"protect": 1, "reflectable": 1, "mirror": 1, "powder": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._spicierextract_onTryMove_11, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._spicierextract_onPrepareHit_12, true), "onHit": JSFunction.new(PSModGen9ssbMoves._spicierextract_onHit_13, true), "target": "normal", "type": "Grass"},
	"scumhunt": {"accuracy": true, "basePower": 0, "category": "Status", "shortDesc": "Uses a random damaging, non-resisted move.", "desc": "A random damaging non-resisted move is selected for use, other than moves uncallable by Metronome and moves originating from Super Staff Bros Ultimate.", "name": "Scumhunt", "pp": 10, "priority": 0, "flags": {"protect": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._scumhunt_onTryMove_14, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._scumhunt_onPrepareHit_15, true), "target": "normal", "type": "???"},
	"woppleorflopple": {"accuracy": true, "basePower": 0, "category": "Status", "shortDesc": "Confuse; +2 SpA/D. Fail=Confuse self; -1 SpA/D.", "desc": "Usually moves first. This move has a 50% chance of confusing the target and raising the user's Special Attack and Special Defense by 2 stages. Otherwise, it will confuse the user and lower the user's Special Attack and Special Defense by 1 stage.", "name": "Wopple or Flopple", "gen": 9, "pp": 10, "priority": 1, "flags": {"protect": 1, "reflectable": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._woppleorflopple_onTryMove_16, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._woppleorflopple_onPrepareHit_17, true), "onHit": JSFunction.new(PSModGen9ssbMoves._woppleorflopple_onHit_18, true), "target": "normal", "type": "Normal"},
	"extracourse": {"accuracy": true, "basePower": 0, "category": "Status", "shortDesc": "Recycles berry, +1 to 3 random stats (-acc/eva).", "desc": "The user regains the item it last used, and then boosts two random stats by 1 stage each, except Accuracy and Evasion. If the user is currently holding an item or has had their item forcibly removed, the stat boosts occur without the Recycle effect.", "name": "Extra Course", "gen": 9, "pp": 5, "priority": 0, "onTryMove": JSFunction.new(PSModGen9ssbMoves._extracourse_onTryMove_19, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._extracourse_onPrepareHit_20, true), "flags": {"snatch": 1}, "onHit": JSFunction.new(PSModGen9ssbMoves._extracourse_onHit_21, true), "target": "self", "type": "Normal"},
	"herbaldagger": {"accuracy": 95, "basePower": 95, "category": "Physical", "shortDesc": "No additional effect.", "name": "Herbal Dagger", "gen": 9, "pp": 20, "priority": 0, "flags": {"protect": 1, "mirror": 1, "metronome": 1, "slicing": 1, "contact": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._herbaldagger_onTryMove_22, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._herbaldagger_onPrepareHit_23, true), "target": "normal", "type": "Grass"},
	"torisstori": {"accuracy": 100, "basePower": 0, "category": "Status", "shortDesc": "Confuses foe & deals 1/6th max HP for 4-5 turns.", "desc": "Causes the target to become confused. If this move is successful, the target takes damage equal to 1/6th of its maximum HP at the end of each turn for 4-5 turns.", "name": "Tori's Stori", "gen": 9, "pp": 5, "priority": 0, "flags": {"protect": 1, "reflectable": 1, "mirror": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._torisstori_onTryMove_24, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._torisstori_onPrepareHit_25, true), "volatileStatus": "torisstori", "condition": {"duration": 5, "durationCallback": JSFunction.new(PSModGen9ssbMoves._torisstori_durationCallback_26, true), "onStart": JSFunction.new(PSModGen9ssbMoves._torisstori_onStart_27, true), "onResidualOrder": 6, "onResidual": JSFunction.new(PSModGen9ssbMoves._torisstori_onResidual_28, true), "onEnd": JSFunction.new(PSModGen9ssbMoves._torisstori_onEnd_29, true)}, "secondary": {"chance": 100, "volatileStatus": "confusion"}, "target": "normal", "type": "Water"},
	"sireswitch": {"accuracy": true, "basePower": 0, "category": "Status", "shortDesc": "Quag: Protect; Clod: Recover. Switch sires.", "desc": "Nearly always moves first. If the user is Quagsire, the user is protected from most attacks made by other Pokemon during this turn and then transforms into Clodsire. If the user is Clodsire, the user recovers 1/2 of its maximum HP and then transforms into Quagsire. This move fails if the user is neither Quagsire nor Clodsire.", "name": "Sire Switch", "gen": 9, "pp": 20, "priority": 4, "onTry": JSFunction.new(PSModGen9ssbMoves._sireswitch_onTry_30, true), "onModifyPriority": JSFunction.new(PSModGen9ssbMoves._sireswitch_onModifyPriority_31, true), "flags": {"failcopycat": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._sireswitch_onTryMove_32, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._sireswitch_onPrepareHit_33, true), "volatileStatus": "protect", "onModifyMove": JSFunction.new(PSModGen9ssbMoves._sireswitch_onModifyMove_34, true), "onHit": JSFunction.new(PSModGen9ssbMoves._sireswitch_onHit_35, true), "target": "self", "type": "Ground"},
	"aurarain": {"accuracy": true, "basePower": 0, "category": "Status", "shortDesc": "Cures team status, all heal 75% max HP.", "desc": "Z-Move that requires Lilligantium Z. Every Pokemon in the user's party is cured of its non-volatile status condition. With the exception of the user, every Pokemon in the user's party heals for 1/2 of their maximum HP. This effect cannot revive fainted Pokemon.", "name": "Aura Rain", "pp": 1, "priority": 0, "flags": {}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._aurarain_onTryMove_36, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._aurarain_onPrepareHit_37, true), "onHit": JSFunction.new(PSModGen9ssbMoves._aurarain_onHit_38, true), "isZ": "lilligantiumz", "target": "self", "type": "Grass"},
	"breathoftiamat": {"accuracy": 95, "basePower": 20, "category": "Special", "shortDesc": "5 hits: Fire, Ice, Poison, Elec, Poison. Is STAB.", "desc": "This move hits 5 times. The first hit is Fire-type, the second is Ice-type, the third is Poison-type, the fourth is Electric-type, and the fifth is Poison-type. Each move checks accuracy individually, and if one hit misses, the attack stops. If the target is immune to one or more of the hits, the rest will still execute as normal. This move will always have Same-Type Attack Bonus.", "name": "Breath of Tiamat", "pp": 20, "priority": 0, "flags": {"protect": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._breathoftiamat_onTryMove_39, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._breathoftiamat_onPrepareHit_40, true), "onHit": JSFunction.new(PSModGen9ssbMoves._breathoftiamat_onHit_41, true), "multihit": 5, "multiaccuracy": true, "forceSTAB": true, "target": "normal", "type": "Fire"},
	"funnyvamp": {"accuracy": true, "basePower": 0, "category": "Status", "shortDesc": "Changes user's forme, effects vary with forme.", "desc": "If the user is Deoxys-Defense, it transforms into Deoxys-Attack and uses a random move from its moveset. If the user is Deoxys-Attack, it transforms into Deoxys-Defense and boosts two random stats by 1 stage each, except Accuracy and Evasion.", "name": "Funny Vamp", "gen": 9, "pp": 10, "priority": 0, "flags": {"protect": 1, "mirror": 1, "failcopycat": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._funnyvamp_onTryMove_42, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._funnyvamp_onPrepareHit_43, true), "onHit": JSFunction.new(PSModGen9ssbMoves._funnyvamp_onHit_44, true), "target": "self", "type": "Psychic"},
	"megidolaon": {"accuracy": 100, "basePower": 210, "category": "Special", "shortDesc": "Flinches if resulting in a critical hit.", "name": "Megidolaon", "gen": 9, "pp": 10, "priority": 0, "flags": {"protect": 1, "mirror": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._megidolaon_onTryMove_45, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._megidolaon_onPrepareHit_46, true), "volatileStatus": "flinch", "target": "normal", "type": "???"},
	"automatedresponse": {"accuracy": 100, "basePower": 80, "category": "Special", "shortDesc": "Change move/user's type to SE. 25% NVE instead.", "desc": "Randomly changes the move's and user's type to deal super effective damage. There is a 25% chance that this move has a false positive and changes the move's and user's type to deal not very effective damage instead.", "name": "Automated Response", "pp": 10, "priority": 0, "flags": {"protect": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._automatedresponse_onTryMove_47, true), "beforeTurnCallback": JSFunction.new(PSModGen9ssbMoves._automatedresponse_beforeTurnCallback_48, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._automatedresponse_onPrepareHit_49, true), "onModifyType": JSFunction.new(PSModGen9ssbMoves._automatedresponse_onModifyType_50, true), "self": {"boosts": {"spa": -2}}, "target": "normal", "type": "Electric"},
	"anyonecanbekilled": {"accuracy": 95, "basePower": 80, "category": "Special", "shortDesc": "+2 SpA for 2 turns.", "desc": "The user's Special Attack is boosted by 2 stages for 2 turns and is restored to its original value at the end. Does not stack with itself.", "name": "Anyone can be killed", "pp": 10, "priority": 0, "flags": {"protect": 1, "sound": 1, "bypasssub": 1, "mirror": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._anyonecanbekilled_onTryMove_51, true), "self": {"volatileStatus": "anyonecanbekilled"}, "condition": {"duration": 3, "onResidualOrder": 3, "onStart": JSFunction.new(PSModGen9ssbMoves._anyonecanbekilled_onStart_52, true), "onEnd": JSFunction.new(PSModGen9ssbMoves._anyonecanbekilled_onEnd_53, true)}, "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._anyonecanbekilled_onPrepareHit_54, true), "target": "normal", "type": "Ground"},
	"thinkinginprogress": {"accuracy": true, "basePower": 0, "category": "Status", "shortDesc": "Cure status, +1 Def/SpD, +2 SpA.", "name": "Thinking In Progress", "gen": 9, "pp": 20, "priority": 0, "flags": {"snatch": 1, "metronome": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._thinkinginprogress_onTryMove_55, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._thinkinginprogress_onPrepareHit_56, true), "onHit": JSFunction.new(PSModGen9ssbMoves._thinkinginprogress_onHit_57, true), "boosts": {"def": 1, "spa": 2, "spd": 1}, "target": "self", "type": "Psychic"},
	"seasonssmite": {"accuracy": 100, "basePower": 90, "category": "Special", "shortDesc": "+1 Defense if Protosynthesis is active.", "desc": "Raises the user's Defense by 1 stage if the user is under the effect of the Protosynthesis Ability.", "name": "Season's Smite", "gen": 9, "pp": 10, "priority": 0, "flags": {"protect": 1, "mirror": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._seasonssmite_onTryMove_58, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._seasonssmite_onPrepareHit_59, true), "secondary": {"chance": 100, "onHit": JSFunction.new(PSModGen9ssbMoves._seasonssmite_onHit_60, true)}, "target": "normal", "type": "Ghost"},
	"sigilsstorm": {"accuracy": 100, "basePower": 123, "category": "Special", "shortDesc": "If hit, Trick Room. Else, attack+random effect.", "desc": "Begins to charge an attack at the start of the turn. Nearly always moves last. If the user is directly damaged while charging, Trick Room is set instead, making the slower Pokemon move first for 5 turns. The Trick Room effect occurs before Cascade if both would activate on the same turn. If the user was not directly damaged while charging, the attack executes and one random effect will occur from the following: poison; burn; paralysis; confusion; the user recovers HP equal to 75% of damage dealt; all entry hazards are removed from the field; a random entry hazard is set, except G-Max Steelsurge; two random stats of the user are raised by 1 stage each, except Accuracy and Evasion; two random stats of the target are lowered by 1 stage each, except Accuracy and Evasion; or the target transforms into a Fennekin with Ember, Scratch, and Growl until they switch out.", "name": "Sigil's Storm", "pp": 20, "priority": -6, "onModifyPriority": JSFunction.new(PSModGen9ssbMoves._sigilsstorm_onModifyPriority_61, true), "flags": {"snatch": 1, "metronome": 1, "protect": 1, "failcopycat": 1}, "priorityChargeCallback": JSFunction.new(PSModGen9ssbMoves._sigilsstorm_priorityChargeCallback_62, true), "beforeMoveCallback": JSFunction.new(PSModGen9ssbMoves._sigilsstorm_beforeMoveCallback_63, true), "onModifyType": JSFunction.new(PSModGen9ssbMoves._sigilsstorm_onModifyType_64, true), "condition": {"duration": 1, "onStart": JSFunction.new(PSModGen9ssbMoves._sigilsstorm_onStart_65, true), "onHit": JSFunction.new(PSModGen9ssbMoves._sigilsstorm_onHit_66, true), "onTryAddVolatile": JSFunction.new(PSModGen9ssbMoves._sigilsstorm_onTryAddVolatile_67, true)}, "onTry": JSFunction.new(PSModGen9ssbMoves._sigilsstorm_onTry_68, true), "onTryMove": JSFunction.new(PSModGen9ssbMoves._sigilsstorm_onTryMove_69, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._sigilsstorm_onPrepareHit_70, true), "secondary": {"chance": 100, "onHit": JSFunction.new(PSModGen9ssbMoves._sigilsstorm_onHit_71, true)}, "target": "normal", "type": "Psychic"},
	"preptime": {"accuracy": true, "basePower": 0, "category": "Status", "shortDesc": "+2 SpA, +1 Def/SpD/Spe.", "desc": "The user's Special Attack is boosted by 2 stages, and its Defense, Special Defense, and Speed are boosted by 1 stage.", "name": "Prep Time", "pp": 5, "priority": 0, "flags": {"snatch": 1, "metronome": 1}, "boosts": {"def": 1, "spa": 2, "spd": 1, "spe": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._preptime_onTryMove_72, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._preptime_onPrepareHit_73, true), "target": "self", "type": "Psychic"},
	"yugiohreference": {"accuracy": 90, "basePower": 110, "category": "Special", "shortDesc": "50% chance to force the foe out.", "desc": "Nearly always moves last. If this attack is successful, there is a 50% chance that the target is forced to switch out and be replaced with a random unfainted ally.", "name": "yu-gi-oh reference", "pp": 5, "priority": -6, "flags": {"protect": 1, "bullet": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._yugiohreference_onTryMove_74, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._yugiohreference_onPrepareHit_75, true), "secondary": {"chance": 50, "onHit": JSFunction.new(PSModGen9ssbMoves._yugiohreference_onHit_76, true)}, "target": "normal", "type": "Ghost"},
	"buzzerstingercounter": {"accuracy": 100, "basePower": 50, "category": "Physical", "shortDesc": "+3 prio if foe uses custom move. +2 Atk on KO.", "desc": "This move will nearly always move first (+3 priority) if the target would use a custom move from Super Staff Bros Ultimate this turn. Raises the user's Attack by 2 stages if this move knocks out the target.", "name": "Buzzer Stinger Counter", "gen": 9, "pp": 10, "priority": 0, "flags": {"contact": 1, "protect": 1, "mirror": 1}, "onModifyPriority": JSFunction.new(PSModGen9ssbMoves._buzzerstingercounter_onModifyPriority_77, true), "onAfterMoveSecondarySelf": JSFunction.new(PSModGen9ssbMoves._buzzerstingercounter_onAfterMoveSecondarySelf_78, true), "target": "normal", "type": "Bug"},
	"whatkind": {"accuracy": true, "basePower": 0, "category": "Status", "shortDesc": "Eats berry, gives random new berry, heals 25%.", "desc": "The user consumes its held berry if it is holding one, heals 25% of its maximum HP, and then gains a random item from the following: Iapapa Berry, Leppa Berry, Lum Berry, Maranga Berry, Ganlon Berry, Starf Berry, Liechi Berry, or Enigma Berry.", "name": "what kind", "gen": 9, "pp": 10, "priority": 0, "flags": {}, "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._whatkind_onPrepareHit_79, true), "onHit": JSFunction.new(PSModGen9ssbMoves._whatkind_onHit_80, true), "target": "self", "type": "Water"},
	"shatterandscatter": {"accuracy": true, "basePower": 0, "category": "Status", "shortDesc": "Protect, hit=-1 Atk/SpA/or Spe, user swap.", "desc": "Nearly always moves first. This move can only be used by Mega Sableye. The user is protected from most attacks made by other Pokemon during this turn. If a targeted move is blocked during this effect, the attacker's stats are lowered depending on the move used. If the attacker used a physical attack, their Attack is lowered by 1 stage. If the attacker used a special attack, their Special Attack is lowered by 1 stage. If the attacker used a status move, their Speed is lowered by 1 stage. If this move successfully decreases a Pokemon's stat stages, this Pokemon's Mega Evolution is removed, and it immediately switches out and is replaced by a selected party member. This move fails if the user moves last, and has an increasing chance to fail when used consecutively.", "name": "Shatter and Scatter", "pp": 10, "priority": 4, "flags": {"failinstruct": 1, "failcopycat": 1}, "stallingMove": true, "volatileStatus": "shatterandscatter", "onTry": JSFunction.new(PSModGen9ssbMoves._shatterandscatter_onTry_81, true), "onTryMove": JSFunction.new(PSModGen9ssbMoves._shatterandscatter_onTryMove_82, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._shatterandscatter_onPrepareHit_83, true), "onHit": JSFunction.new(PSModGen9ssbMoves._shatterandscatter_onHit_84, true), "condition": {"duration": 1, "onStart": JSFunction.new(PSModGen9ssbMoves._shatterandscatter_onStart_85, true), "onTryHitPriority": 3, "onTryHit": JSFunction.new(PSModGen9ssbMoves._shatterandscatter_onTryHit_86, true), "onHit": JSFunction.new(PSModGen9ssbMoves._shatterandscatter_onHit_87, true)}, "target": "self", "type": "Dark"},
	"hackcheck": {"accuracy": true, "basePower": 0, "category": "Status", "shortDesc": "Cosmog: 80%: Change into Lunala, else Solgaleo.", "desc": "This move has an 80% chance of transforming the user into Lunala. It has a 20% chance of instead transforming the user into Solgaleo, boosting its Attack by 1 stage, preventing it from switching out,  and causing it to faint after three turns, akin to Perish Song. This move cannot be used successfully unless the user's current form, while considering Transform, is Cosmog.", "name": "Hack Check", "gen": 9, "pp": 5, "priority": 0, "flags": {"protect": 1, "mirror": 1, "bypasssub": 1, "failcopycat": 1}, "onTry": JSFunction.new(PSModGen9ssbMoves._hackcheck_onTry_88, true), "onTryMove": JSFunction.new(PSModGen9ssbMoves._hackcheck_onTryMove_89, true), "onHit": JSFunction.new(PSModGen9ssbMoves._hackcheck_onHit_90, true), "target": "self", "type": "Normal"},
	"veto": {"accuracy": true, "basePower": 0, "category": "Status", "shortDesc": "Protects user, Disables attackers.", "desc": "Nearly always moves first. The user is protected from most attacks made by other Pokemon during this turn. If a targeted move is blocked during this effect, the move used by the target is disabled and cannot be selected for 4 turns. This move cannot disable more than one move at a time. This move fails if the user moves last, and has an increasing chance to fail when used consecutively.", "name": "Veto", "gen": 9, "pp": 10, "priority": 3, "flags": {"noassist": 1, "failcopycat": 1}, "stallingMove": true, "volatileStatus": "veto", "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._veto_onPrepareHit_91, true), "onHit": JSFunction.new(PSModGen9ssbMoves._veto_onHit_92, true), "condition": {"duration": 1, "onStart": JSFunction.new(PSModGen9ssbMoves._veto_onStart_93, true), "onTryHitPriority": 3, "onTryHit": JSFunction.new(PSModGen9ssbMoves._veto_onTryHit_94, true), "onHit": JSFunction.new(PSModGen9ssbMoves._veto_onHit_95, true)}, "target": "self", "type": "Normal"},
	"geyserblast": {"accuracy": 95, "basePower": 100, "category": "Special", "shortDesc": "Fire + Water-type attack. Ignores weather.", "desc": "This move combines Fire in its type effectiveness against the target and does not increase or decrease damage dealt based on the current weather condition.", "name": "Geyser Blast", "gen": 9, "pp": 10, "priority": 0, "flags": {"protect": 1, "mirror": 1}, "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._geyserblast_onPrepareHit_96, true), "onEffectiveness": JSFunction.new(PSModGen9ssbMoves._geyserblast_onEffectiveness_97, true), "target": "normal", "type": "Water"},
	"bakersdouzeoff": {"accuracy": true, "basePower": 0, "category": "Status", "shortDesc": "Wake up -> Wish + Substitute -> Baton Pass.", "desc": "The user wakes up if it is asleep. Then, the user uses the moves Wish, Substitute, and Baton Pass in that order. If the user does not have enough HP to set a Substitute, the rest of the effects of the move will still occur.", "name": "Baker's Douze Off", "gen": 9, "pp": 15, "priority": 1, "flags": {}, "sleepUsable": true, "slotCondition": "Wish", "volatileStatus": "substitute", "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._bakersdouzeoff_onPrepareHit_98, true), "onTry": JSFunction.new(PSModGen9ssbMoves._bakersdouzeoff_onTry_99, true), "onHit": JSFunction.new(PSModGen9ssbMoves._bakersdouzeoff_onHit_100, true), "onAfterMoveSecondarySelf": JSFunction.new(PSModGen9ssbMoves._bakersdouzeoff_onAfterMoveSecondarySelf_101, true), "target": "self", "type": "Normal"},
	"rolesystem": {"accuracy": true, "basePower": 0, "category": "Status", "shortDesc": "Protects, changes set. Can't use twice in a row.", "desc": "Nearly always moves first. This move cannot be selected if it was the last move used by this Pokemon. The user is protected from most attacks made by other Pokemon during this turn, and all of the user's stat changes are set to 0. Then, the user gains varying stat boosts and changes its moveset based on the role it picks. Fast Attacker: +2 Attack, +4 Speed with Hyper Drill, Combat Torque, and Extreme Speed. Bulky Setup: +1 Attack, +1 Defense, +2 Special Defense with Coil, Body Slam, and Heal Order. Bulky Support: +2 Defense, +2 Special Defense with Heal Order and any two of Ceaseless Edge, Stone Axe, Mortal Spin, and G-Max Steelsurge. Wallbreaker: +6 Special Attack with Blood Moon.", "name": "Role System", "gen": 9, "pp": 40, "priority": 6, "flags": {"protect": 1, "mirror": 1, "cantusetwice": 1, "failcopycat": 1}, "onTry": JSFunction.new(PSModGen9ssbMoves._rolesystem_onTry_102, true), "onTryMove": JSFunction.new(PSModGen9ssbMoves._rolesystem_onTryMove_103, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._rolesystem_onPrepareHit_104, true), "onHit": JSFunction.new(PSModGen9ssbMoves._rolesystem_onHit_105, true), "target": "self", "type": "Normal"},
	"goodvibesonly": {"accuracy": 100, "basePower": 90, "category": "Physical", "shortDesc": "Raises the user's Speed by 1 stage.", "desc": "Has a 100% chance to raise the user's Speed by 1 stage.", "name": "Good Vibes Only", "gen": 9, "pp": 10, "priority": 0, "flags": {"protect": 1, "mirror": 1, "contact": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._goodvibesonly_onTryMove_106, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._goodvibesonly_onPrepareHit_107, true), "secondary": {"chance": 100, "self": {"boosts": {"spe": 1}}}, "target": "normal", "type": "Fairy"},
	"testinginproduction": {"accuracy": true, "basePower": 0, "category": "Status", "shortDesc": "+2, -2 to random stats, small chance of harm.", "desc": "The user boosts a random stat by 2 stages, and the user lowers a random stat by 2 stages. These can be the same stat, and cannot include Accuracy or Evasion. Independently, there is a 10% chance for the user to lose 10% of their maximum HP, and there is a 5% chance for the user to gain a random non-volatile status condition.", "name": "Testing in Production", "gen": 9, "pp": 5, "priority": 0, "flags": {}, "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._testinginproduction_onPrepareHit_108, true), "onHit": JSFunction.new(PSModGen9ssbMoves._testinginproduction_onHit_109, true), "onAfterMove": JSFunction.new(PSModGen9ssbMoves._testinginproduction_onAfterMove_110, true), "target": "self", "type": "Electric"},
	"outage": {"accuracy": 95, "basePower": 110, "category": "Special", "shortDesc": "Clear Smog + Taunt + Embargo.", "desc": "If this move is successful, the target has all stat stages reset to 0, cannot use status moves for the next 3 turns, and cannot gain any effect from held items for 5 turns. Z-Crystals and forme-changing items are unaffected.", "name": "Outage", "gen": 9, "pp": 5, "priority": 0, "flags": {"contact": 1, "protect": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._outage_onTryMove_111, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._outage_onPrepareHit_112, true), "secondaries": [{"chance": 100, "volatileStatus": "taunt"}, {"chance": 100, "volatileStatus": "embargo"}, {"chance": 100, "onHit": JSFunction.new(PSModGen9ssbMoves._outage_onHit_113, true)}], "target": "normal", "type": "Dark"},
	"detodaslasflores": {"accuracy": 90, "basePower": 90, "category": "Physical", "shortDesc": "Sets Grassy Terrain before. -50% HP on miss.", "desc": "Before attacking, this move will set Grassy Terrain for 5 turns. If the attack is not successful, the user loses half of its maximum HP, rounded down, as crash damage.", "name": "De Todas las Flores", "gen": 9, "pp": 15, "priority": 0, "flags": {"contact": 1, "protect": 1, "mirror": 1, "gravity": 1}, "hasCrashDamage": true, "onTryMove": JSFunction.new(PSModGen9ssbMoves._detodaslasflores_onTryMove_114, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._detodaslasflores_onPrepareHit_115, true), "onMoveFail": JSFunction.new(PSModGen9ssbMoves._detodaslasflores_onMoveFail_116, true), "target": "normal", "type": "Grass"},
	"antidote": {"accuracy": true, "basePower": 0, "category": "Status", "name": "Antidote", "shortDesc": "Heal 50% HP + 3 turn Magnet Rise.", "desc": "The user restores 1/2 of its maximum HP, rounded half up. If the user is not currently under the effect of Magnet Rise, it gains the effect of Magnet Rise for 3 turns, causing it to be immune to all Ground-type moves except Thousand Arrows for the duration.", "pp": 10, "priority": 0, "flags": {"snatch": 1, "heal": 1, "gravity": 1, "metronome": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._antidote_onTryMove_117, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._antidote_onPrepareHit_118, true), "onTry": JSFunction.new(PSModGen9ssbMoves._antidote_onTry_119, true), "onHit": JSFunction.new(PSModGen9ssbMoves._antidote_onHit_120, true), "target": "self", "type": "Normal"},
	"summonmonsterviiifiendishmonstrouspiplupedecolossal": {"accuracy": 90, "basePower": 60, "basePowerCallback": JSFunction.new(PSModGen9ssbMoves._summonmonsterviiifiendishmonstrouspiplupedecolossal_basePowerCallback_121, true), "category": "Physical", "shortDesc": "60 BP Bite->Toxic->2-5 multihit w/ 20 BP each.", "desc": "The user calls the following effects in order: a 100% accurate 60 Base Power Poison-type attack with a 20% chance to cause the target to flinch; 100% accurate Toxic; and 2-5 90% accurate 20 Base Power Poison-type attacks.", "name": "Summon Monster VIII: Fiendish monstrous Piplupede, Colossal", "gen": 9, "pp": 15, "priority": 1, "flags": {"protect": 1, "contact": 1, "mirror": 1}, "multihit": [3, 7], "self": {"volatileStatus": "summonmonsterviiifiendishmonstrouspiplupedecolossal"}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._summonmonsterviiifiendishmonstrouspiplupedecolossal_onTryMove_122, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._summonmonsterviiifiendishmonstrouspiplupedecolossal_onPrepareHit_123, true), "condition": {"duration": 1, "noCopy": true, "onAccuracy": JSFunction.new(PSModGen9ssbMoves._summonmonsterviiifiendishmonstrouspiplupedecolossal_onAccuracy_124, true)}, "secondaries": [{"chance": 20, "onHit": JSFunction.new(PSModGen9ssbMoves._summonmonsterviiifiendishmonstrouspiplupedecolossal_onHit_125, true)}, {"chance": 100, "onHit": JSFunction.new(PSModGen9ssbMoves._summonmonsterviiifiendishmonstrouspiplupedecolossal_onHit_126, true)}], "onAfterMove": JSFunction.new(PSModGen9ssbMoves._summonmonsterviiifiendishmonstrouspiplupedecolossal_onAfterMove_127, true), "target": "allAdjacentFoes", "type": "Poison"},
	"giveaway": {"accuracy": true, "basePower": 0, "category": "Status", "shortDesc": "User switches, passing stat changes and more.", "desc": "The user is replaced with another Pokemon in its party. The selected Pokemon has the user's stat stage changes, confusion, and certain move effects transferred to it.", "name": "Giveaway!", "gen": 9, "pp": 10, "priority": 1, "flags": {"metronome": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._giveaway_onTryMove_128, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._giveaway_onPrepareHit_129, true), "onHit": JSFunction.new(PSModGen9ssbMoves._giveaway_onHit_130, true), "target": "self", "type": "Normal"},
	"o": {"accuracy": 100, "basePower": 120, "category": "Special", "shortDesc": "Phys if Atk > SpA. Flips user.", "desc": "This move becomes a physical attack if the user's Attack is greater than its Special Attack, including stat stage changes. This move's type depends on the user's primary type. If this move is successful and the user is an Avalugg, it either gains or loses the Flipped condition, changing its moveset and base stats. When under the Flipped condition, Avalugg's Base Stats are 95/46/44/184/116/95 and its moveset changes to Earth Power, Volt Switch, and Heal Pulse. This move is super effective against Kennedy.", "name": "(╯°o°）╯︵ ┻━┻", "pp": 10, "priority": 0, "flags": {"protect": 1, "failcopycat": 1, "nosketch": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._o_onTryMove_131, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._o_onPrepareHit_132, true), "onModifyMove": JSFunction.new(PSModGen9ssbMoves._o_onModifyMove_133, true), "onModifyType": JSFunction.new(PSModGen9ssbMoves._o_onModifyType_134, true), "onEffectiveness": JSFunction.new(PSModGen9ssbMoves._o_onEffectiveness_135, true), "onHit": JSFunction.new(PSModGen9ssbMoves._o_onHit_136, true), "target": "normal", "type": "Normal"},
	"stockholmsyndrome": {"accuracy": true, "basePower": 0, "category": "Status", "shortDesc": "Curses and traps foe. User loses 1/2 HP.", "desc": "The user loses 1/2 of its maximum HP, rounded down and even if it would cause fainting, in exchange for the target losing 1/4 of its maximum HP, rounded down, at the end of each turn while it is active and becoming unable to switch out.", "name": "Stockholm Syndrome", "pp": 5, "priority": 0, "flags": {"bypasssub": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._stockholmsyndrome_onTryMove_137, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._stockholmsyndrome_onPrepareHit_138, true), "onHit": JSFunction.new(PSModGen9ssbMoves._stockholmsyndrome_onHit_139, true), "zMove": {"effect": "heal"}, "target": "normal", "type": "Ghost"},
	"windsofchange": {"accuracy": 100, "basePower": 70, "category": "Physical", "shortDesc": "User sets Tailwind and switches out.", "desc": "If this attack is successful and the user has not fainted, the user switches out even if it is trapped and is replaced immediately by a selected party member, and its party members have their Speed doubled for 4 turns.", "name": "Winds of Change", "pp": 15, "priority": 0, "flags": {"protect": 1}, "self": {"sideCondition": "tailwind"}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._windsofchange_onTryMove_140, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._windsofchange_onPrepareHit_141, true), "selfSwitch": true, "target": "normal", "type": "Flying"},
	"haxerswill": {"accuracy": 100, "basePower": 0, "category": "Status", "shortDesc": "70% +1 SpA/Spe & Focus Energy, else lose boosts.", "desc": "This move has a 70% chance to boost the user's Special Attack and Speed by 1 stage and grant the user an increased chance of dealing critical hits. If it does not do this, the user's positive stat stage changes will instead be removed.", "name": "Haxer's Will", "gen": 9, "pp": 15, "priority": 0, "flags": {}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._haxerswill_onTryMove_142, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._haxerswill_onPrepareHit_143, true), "onHit": JSFunction.new(PSModGen9ssbMoves._haxerswill_onHit_144, true), "target": "self", "type": "Normal"},
	"monkeybeatup": {"accuracy": 100, "basePower": 20, "category": "Physical", "shortDesc": "Hits 4-5 times. +1 priority under Grassy Terrain.", "desc": "Usually moves first when Grassy Terrain is in effect. This move has a 50% chance to hit 4 times and a 50% chance to hit 5 times.", "name": "Monkey Beat Up", "gen": 9, "pp": 10, "priority": 0, "multihit": [4, 5], "flags": {"protect": 1, "contact": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._monkeybeatup_onTryMove_145, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._monkeybeatup_onPrepareHit_146, true), "onModifyPriority": JSFunction.new(PSModGen9ssbMoves._monkeybeatup_onModifyPriority_147, true), "target": "normal", "type": "Grass"},
	"magicalfocus": {"accuracy": 100, "basePower": 80, "category": "Special", "name": "Magical Focus", "shortDesc": "Move type cycles. Sets Reflect. Fail if Ultra.", "desc": "This move's type cycles between Fire, Electric, and Ice depending on the current turn number, starting at Fire on turn 1, Electric on turn 2, Ice on turn 3, and repeating this pattern on future turns. For 5 turns, all Pokemon on the user's side of the field take 0.5x damage from physical attacks. This move fails if the user is Necrozma-Ultra.", "pp": 10, "priority": 0, "flags": {"protect": 1, "mirror": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._magicalfocus_onTryMove_148, true), "onModifyType": JSFunction.new(PSModGen9ssbMoves._magicalfocus_onModifyType_149, true), "onDisableMove": JSFunction.new(PSModGen9ssbMoves._magicalfocus_onDisableMove_150, true), "self": {"sideCondition": "reflect"}, "target": "normal", "type": "Normal"},
	"superegoinflation": {"accuracy": true, "basePower": 0, "category": "Status", "shortDesc": "User heals 25% HP; Target: +2 Atk/SpA + Taunt.", "desc": "The user heals 1/4 of its maximum HP. The target's Attack and Special Attack are raised by 2 stages each, and the target cannot use status moves for 3 turns.", "name": "Super Ego Inflation", "gen": 9, "pp": 5, "priority": -7, "flags": {"protect": 1, "mirror": 1, "bypasssub": 1, "reflectable": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._superegoinflation_onTryMove_151, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._superegoinflation_onPrepareHit_152, true), "onHit": JSFunction.new(PSModGen9ssbMoves._superegoinflation_onHit_153, true), "target": "normal", "type": "Normal"},
	"trivialpursuit": {"accuracy": 100, "basePower": 70, "basePowerCallback": JSFunction.new(PSModGen9ssbMoves._trivialpursuit_basePowerCallback_154, true), "category": "Physical", "shortDesc": "If foe is switching out, 2x power. Doesn't KO.", "desc": "If an opposing Pokemon switches out this turn, this move hits that Pokemon before it leaves the field, even if it was not the original target. If the user moves after an opponent using Flip Turn, Parting Shot, Teleport, U-turn, or Volt Switch, but not Baton Pass, it will hit that opponent before it leaves the field. Power doubles and no accuracy check is done if the user hits an opponent switching out, and the user's turn is over. Leaves the target with at least 1 HP.", "name": "Trivial Pursuit", "pp": 5, "priority": 0, "flags": {"contact": 1, "protect": 1, "mirror": 1}, "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._trivialpursuit_onPrepareHit_155, true), "beforeTurnCallback": JSFunction.new(PSModGen9ssbMoves._trivialpursuit_beforeTurnCallback_156, true), "onModifyMove": JSFunction.new(PSModGen9ssbMoves._trivialpursuit_onModifyMove_157, true), "condition": {"duration": 1, "onFoeBeforeSwitchOut": JSFunction.new(PSModGen9ssbMoves._trivialpursuit_onFoeBeforeSwitchOut_158, true)}, "onDamagePriority": -20, "onDamage": JSFunction.new(PSModGen9ssbMoves._trivialpursuit_onDamage_159, true), "target": "normal", "type": "Dark"},
	"emp": {"accuracy": true, "basePower": 0, "damageCallback": JSFunction.new(PSModGen9ssbMoves._emp_damageCallback_160, true), "category": "Special", "shortDesc": "Hacks target, trapping + disabling a move.", "desc": "Inflicts the target with the Hacked volatile status. When a Pokemon is inflicted with Hacked, they become trapped for 3 turns and have 1 of their moves disabled at random.", "name": "EMP", "gen": 9, "pp": 5, "priority": 0, "ignoreImmunity": true, "flags": {}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._emp_onTryMove_161, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._emp_onPrepareHit_162, true), "onTryHit": JSFunction.new(PSModGen9ssbMoves._emp_onTryHit_163, true), "onHit": JSFunction.new(PSModGen9ssbMoves._emp_onHit_164, true), "target": "normal", "type": "Ghost"},
	"snacktime": {"accuracy": true, "basePower": 0, "category": "Status", "shortDesc": "Charges.Turn 2: +2 Atk/Def, heal 33% for 3 turns.", "desc": "Boosts the user's Attack and Defense by 2 stages, and heals the user for 1/3 of its maximum HP at the end of each turn for 3 turns. This attack charges on the first turn and executes on the second. This move will fail if it is already in effect.", "name": "Snack Time", "pp": 10, "priority": 0, "flags": {}, "volatileStatus": "snack", "onTryMove": JSFunction.new(PSModGen9ssbMoves._snacktime_onTryMove_165, true), "boosts": {"atk": 2, "def": 2}, "target": "self", "type": "Normal"},
	"teaparty": {"accuracy": true, "basePower": 0, "category": "Status", "shortDesc": "Recover & Refresh. 7/8 get Boiled, 1/8 Beefed.", "desc": "The user heals 1/2 of its maximum HP and cures its non-volatile status condition. The user has a 7/8 chance of gaining the Boiled condition, removing all previously-added extra types, adding a Water typing to the user, replacing its ability with Speed Boost, and replacing Teatime or Body Press with Steam Eruption if it exists on the set; and a 1/8 chance of gaining the Beefed condition, removing all previously-added extra types, adding a Fighting typing to the user, replacing its ability with Stamina, and replacing Teatime or Steam Eruption with Body Press.", "name": "Tea Party", "pp": 5, "priority": 0, "flags": {"protect": 1, "mirror": 1, "heal": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._teaparty_onTryMove_166, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._teaparty_onPrepareHit_167, true), "onHit": JSFunction.new(PSModGen9ssbMoves._teaparty_onHit_168, true), "target": "self", "type": "Flying"},
	"sustainedwinds": {"accuracy": 90, "basePower": 20, "category": "Special", "shortDesc": "Hits 5 times.", "name": "Sustained Winds", "pp": 10, "priority": 0, "flags": {"protect": 1, "mirror": 1, "wind": 1}, "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._sustainedwinds_onPrepareHit_169, true), "multihit": 5, "target": "normal", "type": "Flying"},
	"insertboarpunhere": {"accuracy": 100, "basePower": 80, "category": "Physical", "shortDesc": "Has 33% recoil. Switch after using.", "desc": "If the target lost HP, the user takes recoil damage equal to 33% of the HP lost by the target, rounded half up, but not less than 1 HP. If this move is successful and the user has not fainted, the user switches out even if it is trapped and is replaced immediately by a selected party member. The user does not switch out if there are no unfainted party members, or if the target switched out using an Eject Button or through the effect of the Emergency Exit or Wimp Out Abilities.", "name": "Insert boar pun here", "pp": 20, "priority": 0, "flags": {"protect": 1, "contact": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._insertboarpunhere_onTryMove_170, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._insertboarpunhere_onPrepareHit_171, true), "selfSwitch": true, "recoil": [33, 100], "target": "normal", "type": "Fighting"},
	"solidarity": {"accuracy": 100, "basePower": 0, "category": "Status", "shortDesc": "Creates a Substitute and sets Leech Seed.", "desc": "The user takes 1/6 of its maximum HP, rounded down, and puts it into a substitute to take its place in battle. The Pokemon at the user's position steals 1/8 of the target's maximum HP, rounded down, at the end of each turn. If either of the affected Pokemon uses Baton Pass, its respective effect will remain for its replacement.", "name": "Solidarity", "pp": 15, "priority": 0, "flags": {"protect": 1, "reflectable": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._solidarity_onTryMove_172, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._solidarity_onPrepareHit_173, true), "onHit": JSFunction.new(PSModGen9ssbMoves._solidarity_onHit_174, true), "self": {"onHit": JSFunction.new(PSModGen9ssbMoves._solidarity_onHit_175, true)}, "target": "normal", "type": "Grass"},
	"riggeddice": {"accuracy": 100, "basePower": 0, "category": "Status", "shortDesc": "Stat changes: inverts, else Taunt. User switches.", "desc": "If the target has any stat stage changes, the target's positive stat stages become negative and vice versa. If the target does not have any stat stage changes, the target cannot use status moves for 3 turns. If this move is successful, the user switches out even if it is trapped and is replaced immediately by a selected party member. The user does not switch out if there are no unfainted party members.", "name": "Rigged Dice", "pp": 10, "priority": 0, "flags": {"protect": 1, "reflectable": 1}, "selfSwitch": true, "onTryMove": JSFunction.new(PSModGen9ssbMoves._riggeddice_onTryMove_176, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._riggeddice_onPrepareHit_177, true), "onHit": JSFunction.new(PSModGen9ssbMoves._riggeddice_onHit_178, true), "target": "normal", "type": "Bug"},
	"cringedadjoke": {"accuracy": 90, "basePower": 90, "category": "Physical", "shortDesc": "Confuses the foe. Foe self-hits: +1 Atk/Def.", "desc": "Confuses the target. When the target hits itself in confusion from this move, the user's Attack and Defense are boosted by 1 stage.", "name": "Cringe Dad Joke", "pp": 10, "priority": 0, "flags": {"protect": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._cringedadjoke_onTryMove_179, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._cringedadjoke_onPrepareHit_180, true), "self": {"volatileStatus": "cringedadjoke"}, "secondary": {"chance": 100, "volatileStatus": "confusion"}, "target": "normal", "type": "Fighting"},
	"puffyspikydestruction": {"accuracy": true, "basePower": 0, "category": "Status", "shortDesc": "Turn 1 out: DDance, TSpikes, -Psn type.", "desc": "Nearly always moves first. Removes the user's Poison typing if it has one, and boosts the user's Attack and Speed by 1 stage. Sets one layer of Toxic Spikes on the opposing side of the field, poisoning all grounded, non-Poison-type Pokemon that switch in. Fails unless it's the user's first turn on the field.", "name": "Puffy Spiky Destruction", "pp": 5, "priority": 4, "flags": {}, "onTry": JSFunction.new(PSModGen9ssbMoves._puffyspikydestruction_onTry_181, true), "onTryMove": JSFunction.new(PSModGen9ssbMoves._puffyspikydestruction_onTryMove_182, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._puffyspikydestruction_onPrepareHit_183, true), "onHit": JSFunction.new(PSModGen9ssbMoves._puffyspikydestruction_onHit_184, true), "boosts": {"spe": 1, "atk": 1}, "target": "self", "type": "Poison"},
	"flatoutfalling": {"accuracy": 100, "basePower": 80, "category": "Physical", "shortDesc": "Sets Gravity.", "desc": "Sets Gravity for 5 turns, multiplying the evasiveness of all active Pokemon by 0.6 and grounding them.", "name": "Flat out falling", "pp": 5, "priority": 0, "flags": {"protect": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._flatoutfalling_onTryMove_185, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._flatoutfalling_onPrepareHit_186, true), "self": {"onHit": JSFunction.new(PSModGen9ssbMoves._flatoutfalling_onHit_187, true)}, "target": "normal", "type": "???"},
	"wigglingstrike": {"accuracy": 95, "basePower": 40, "category": "Physical", "shortDesc": "Applies Salt Cure and sets a layer of spikes.", "desc": "Causes damage to the target equal to 1/8 of its maximum HP (1/4 if the target is Steel or Water type), rounded down, at the end of each turn during effect. This effect ends when the target is no longer active. Sets a layer of Spikes on the target's side of the field, damaging grounded foes when they switch in.", "name": "Wiggling Strike", "gen": 9, "pp": 10, "priority": 0, "flags": {"protect": 1, "mirror": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._wigglingstrike_onTryMove_188, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._wigglingstrike_onPrepareHit_189, true), "self": {"onHit": JSFunction.new(PSModGen9ssbMoves._wigglingstrike_onHit_190, true)}, "secondary": {"chance": 100, "volatileStatus": "saltcure"}, "target": "normal", "type": "Water"},
	"hastyrevolution": {"accuracy": 100, "basePower": 0, "category": "Status", "shortDesc": "Clear foe stats+copies neg stats+inverts on user.", "desc": "Resets the stat stages of the target to 0. Then, the target receives a copy of the user's negative stat stage changes, and the user's negative stat stage changes become positive.", "name": "Hasty Revolution", "pp": 10, "priority": 4, "flags": {"protect": 1, "mirror": 1, "noassist": 1, "failcopycat": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._hastyrevolution_onTryMove_191, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._hastyrevolution_onPrepareHit_192, true), "onHit": JSFunction.new(PSModGen9ssbMoves._hastyrevolution_onHit_193, true), "stallingMove": true, "self": {"volatileStatus": "protect"}, "target": "normal", "type": "Normal"},
	"augurofebrietas": {"accuracy": 100, "basePower": 70, "category": "Special", "shortDesc": "Disables the target's last move and switches.", "desc": "The target's last used move is disabled and cannot be selected for 4 turns. This move cannot disable more than one move at a time. The user then switches out even if it is trapped and is replaced immediately by a selected party member. The user does not switch out if there are no unfainted party members.", "name": "Augur of Ebrietas", "pp": 10, "priority": 0, "flags": {"protect": 1, "mirror": 1}, "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._augurofebrietas_onPrepareHit_194, true), "onAfterHit": JSFunction.new(PSModGen9ssbMoves._augurofebrietas_onAfterHit_195, true), "selfSwitch": true, "volatileStatus": "disable", "target": "normal", "type": "Ghost"},
	"scapegoat": {"accuracy": true, "basePower": 0, "category": "Status", "shortDesc": "KO a teammate; gain more Atk/SpA/Spe if healthy.", "desc": "A party member is selected and faints, raising the user's Attack, Special Attack, and Speed by 2 stages if the party member's HP is below 33%, by 3 stages if the party member's HP is between 33% and 66%, and by 4 stages if the party member's HP is above 66%. Fails if there are no non-fainted Pokemon on the user's side.", "name": "Scapegoat", "gen": 9, "pp": 5, "priority": 0, "flags": {}, "onTryHit": JSFunction.new(PSModGen9ssbMoves._scapegoat_onTryHit_196, true), "onTryMove": JSFunction.new(PSModGen9ssbMoves._scapegoat_onTryMove_197, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._scapegoat_onPrepareHit_198, true), "onHit": JSFunction.new(PSModGen9ssbMoves._scapegoat_onHit_199, true), "slotCondition": "scapegoat", "selfSwitch": true, "condition": {"duration": 1}, "target": "self", "type": "Dark"},
	"reprogram": {"accuracy": 100, "basePower": 0, "category": "Status", "shortDesc": "Rain Dance + Lock-On.", "name": "Re-Program", "pp": 10, "priority": 0, "flags": {"protect": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._reprogram_onTryMove_200, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._reprogram_onPrepareHit_201, true), "onHit": JSFunction.new(PSModGen9ssbMoves._reprogram_onHit_202, true), "target": "normal", "type": "Psychic"},
	"wonderwing": {"accuracy": 90, "basePower": 150, "category": "Physical", "shortDesc": "No dmg rest of turn. Next turn user has -1 prio.", "desc": "Usually moves last. The user becomes immune to all damage sources for the rest of the turn. The turn after this move is used, the user's moves all gain -1 priority. This move ignores all negative effects associated with contact moves.", "name": "Wonder Wing", "pp": 5, "priority": 0, "flags": {"contact": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._wonderwing_onTryMove_203, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._wonderwing_onPrepareHit_204, true), "self": {"volatileStatus": "wonderwing"}, "condition": {"noCopy": true, "duration": 2, "onStart": JSFunction.new(PSModGen9ssbMoves._wonderwing_onStart_205, true), "onRestart": JSFunction.new(PSModGen9ssbMoves._wonderwing_onRestart_206, true), "onDamage": JSFunction.new(PSModGen9ssbMoves._wonderwing_onDamage_207, true), "onModifyPriority": JSFunction.new(PSModGen9ssbMoves._wonderwing_onModifyPriority_208, true), "onEnd": JSFunction.new(PSModGen9ssbMoves._wonderwing_onEnd_209, true)}, "target": "normal", "type": "Flying"},
	"hydrostatics": {"accuracy": 100, "basePower": 90, "category": "Special", "name": "Hydrostatics", "shortDesc": "70%:+1 SpA,50%:prz,Elec/Water. Differs when Tera.", "desc": "If the user has not Terastallized, this move has a 70% chance to raise the user's Special Attack by 1 stage, has a 50% chance to paralyze the target, and combines the Water type in its type effectiveness. When the user has Terastallized, this move is a purely Water-type attack that gains Same-Type Attack Bonus with Water-types, and it has an 80% chance to raise the user's Special Attack by 1 stage, has a 60% chance to change the target's typing to Water, and is super effective against Water.", "pp": 20, "priority": 1, "flags": {"protect": 1, "mirror": 1}, "onModifyMove": JSFunction.new(PSModGen9ssbMoves._hydrostatics_onModifyMove_210, true), "onTryMove": JSFunction.new(PSModGen9ssbMoves._hydrostatics_onTryMove_211, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._hydrostatics_onPrepareHit_212, true), "onEffectiveness": JSFunction.new(PSModGen9ssbMoves._hydrostatics_onEffectiveness_213, true), "secondary": {"chance": 100, "onHit": JSFunction.new(PSModGen9ssbMoves._hydrostatics_onHit_214, true)}, "target": "normal", "type": "Electric"},
	"102040": {"accuracy": 100, "basePower": 10, "category": "Physical", "name": "10-20-40", "shortDesc": "Hits 3 times, 3rd hit crits. sets Safeguard.", "desc": "Hits three times. Power increases to 20 for the second hit and 40 for the third. The third hit is always a critical hit unless the target is under the effect of Lucky Chant or has the Battle Armor or Shell Armor Abilities. If this move deals damage, it applies the effect of Safeguard for 5 turns, protecting the user's team from confusion and non-volatile status conditions.", "pp": 5, "priority": 0, "flags": {"protect": 1, "mirror": 1}, "basePowerCallback": JSFunction.new(PSModGen9ssbMoves._102040_basePowerCallback_215, true), "onTryHit": JSFunction.new(PSModGen9ssbMoves._102040_onTryHit_216, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._102040_onPrepareHit_217, true), "self": {"sideCondition": "safeguard"}, "multihit": 3, "target": "normal", "type": "Ground"},
	"jirachibanhammer": {"accuracy": 100, "basePower": 120, "category": "Physical", "shortDesc": "Prevents the target from switching out.", "desc": "Prevents the target from switching out. The target can still switch out if it is holding Shed Shell or uses Baton Pass, Flip Turn, Parting Shot, Teleport, U-turn, or Volt Switch. If the target leaves the field using Baton Pass, the replacement will remain trapped. The effect ends if the user leaves the field.", "name": "Jirachi Ban Hammer", "pp": 5, "priority": 0, "flags": {"contact": 1, "protect": 1, "mirror": 1}, "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._jirachibanhammer_onPrepareHit_218, true), "secondary": {"chance": 100, "onHit": JSFunction.new(PSModGen9ssbMoves._jirachibanhammer_onHit_219, true)}, "target": "normal", "type": "Steel"},
	"bibbidibobbidirands": {"accuracy": true, "basePower": 0, "category": "Status", "shortDesc": "Changes target to a Randbats set.", "desc": "Z-Move requiring Irpatuzinium Z. Nearly always moves first. Permanently transforms the target into a randomized Pokemon that would be generated in one of the following formats: Gen 9 Random Battle, Gen 9 Hackmons Cup, or Gen 9 Challenge Cup. In the vast majority of circumstances, this also prevents the target from acting this turn.", "name": "Bibbidi-Bobbidi-Rands", "gen": 9, "pp": 1, "priority": 0, "flags": {"protect": 1}, "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._bibbidibobbidirands_onPrepareHit_220, true), "onHit": JSFunction.new(PSModGen9ssbMoves._bibbidibobbidirands_onHit_221, true), "isZ": "irpatuziniumz", "target": "normal", "type": "Fairy"},
	"simplegameplan": {"accuracy": 100, "basePower": 95, "category": "Physical", "name": "Simple Gameplan", "shortDesc": "No additional effect.", "pp": 10, "priority": 0, "flags": {"contact": 1, "protect": 1, "mirror": 1}, "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._simplegameplan_onPrepareHit_222, true), "target": "allAdjacent", "type": "Psychic"},
	"snowysamba": {"accuracy": true, "basePower": 0, "category": "Status", "name": "Snowy Samba", "shortDesc": "Sets Snow, +1 Sp. Atk, +2 Speed.", "desc": "Raises the user's Special Attack by 1 stage and Speed by 2 stages, and changes the weather to Snow, boosting the defense of Ice-types by 1.5x for 5 turns. Snow will not be set if the weather cannot be changed or if the weather is already Snow.", "pp": 15, "priority": 1, "flags": {"snatch": 1, "metronome": 1}, "boosts": {"spe": 2, "spa": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._snowysamba_onTryMove_223, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._snowysamba_onPrepareHit_224, true), "weather": "snowscape", "target": "self", "type": "Ice"},
	"knotweak": {"accuracy": 80, "basePower": 150, "category": "Physical", "name": "Knot Weak", "shortDesc": "Has 1/2 recoil.", "desc": "If the target lost HP, the user takes recoil damage equal to 1/2 the HP lost by the target, rounded half up, but not less than 1 HP.", "pp": 5, "flags": {"contact": 1, "protect": 1, "mirror": 1, "metronome": 1}, "recoil": [1, 2], "priority": 0, "onTryMove": JSFunction.new(PSModGen9ssbMoves._knotweak_onTryMove_225, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._knotweak_onPrepareHit_226, true), "target": "normal", "type": "Fighting"},
	"salvagedsacrifice": {"accuracy": 100, "basePower": 0, "damageCallback": JSFunction.new(PSModGen9ssbMoves._salvagedsacrifice_damageCallback_227, true), "selfdestruct": "ifHit", "category": "Physical", "name": "Salvaged Sacrifice", "shortDesc": "Heals 25% HP, then uses Final Gambit.", "desc": "The user heals 1/4 of its maximum HP, then deals damage to the target equal to the user's current HP. If this attack is successful, the user faints.", "pp": 5, "priority": 0, "flags": {"protect": 1, "metronome": 1, "noparentalbond": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._salvagedsacrifice_onTryMove_228, true), "target": "normal", "type": "Fighting"},
	"ac": {"accuracy": true, "basePower": 0, "category": "Status", "shortDesc": "Does something random.", "desc": "This move performs exactly one of the following at random, ignoring options that would do nothing: 10% chance to burn the target; 10% chance to paralyze the target; 10% chance to poison the target; 3% chance to put the target to sleep; 2% chance to freeze the target; 5% chance each to confuse, infatuate, Taunt, Encore, Torment, or Heal Block the target; 5% chance each to set Stealth Rock, Spikes, Toxic Spikes, or Sticky Web; 5% chance to remove entry hazards from the user's side of the field; 5% chance to lower the foe's highest stat by 2 stages; and a 5% chance to switch out.", "name": ", (ac)", "pp": 15, "priority": 0, "flags": {"reflectable": 1, "mustpressure": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._ac_onTryMove_229, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._ac_onPrepareHit_230, true), "secondary": {"chance": 100, "onHit": JSFunction.new(PSModGen9ssbMoves._ac_onHit_231, true)}, "target": "normal", "type": "Psychic"},
	"stonefaced": {"accuracy": true, "basePower": 0, "category": "Status", "shortDesc": "Sets Stealth Rock. Target: -1 Defense/Speed.", "desc": "Lowers the target's Defense and Speed by 1 stage, and sets Stealth Rock on the target's side of the field, damaging Pokemon as they switch in. If Stealth Rock is already on the target's side of the field, the move will not set Stealth Rock but the other effects will still occur.", "name": "Stone Faced", "pp": 15, "priority": 0, "flags": {"reflectable": 1, "mustpressure": 1}, "sideCondition": "stealthrock", "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._stonefaced_onPrepareHit_232, true), "boosts": {"def": -1, "spe": -1}, "target": "normal", "type": "Rock"},
	"hattrick": {"accuracy": 98, "basePower": 19, "category": "Physical", "shortDesc": "3 hits. Third hit crits. 3.5% chance to curse.", "desc": "Hits three times. The third hit is always a critical hit unless the target is under the effect of Lucky Chant or has the Battle Armor or Shell Armor Abilities. Each hit has a 3.5% chance to apply the Curse effect to the target, causing them to take damage equal to 25% of their maximum HP at the end of each turn until they switch out.", "name": "Hat-Trick", "gen": 9, "pp": 10, "priority": 0, "flags": {"contact": 1, "protect": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._hattrick_onTryMove_233, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._hattrick_onPrepareHit_234, true), "onTryHit": JSFunction.new(PSModGen9ssbMoves._hattrick_onTryHit_235, true), "secondary": {"chance": 3.5, "volatileStatus": "curse"}, "multihit": 3, "target": "normal", "type": "Ice"},
	"anfieldatmosphere": {"accuracy": true, "basePower": 0, "category": "Status", "name": "Anfield Atmosphere", "shortDesc": "No weather/sleep,share statuses,halve hazard dmg.", "desc": "For 6 turns, sets a field effect. Negates all weather conditions. Prevents Pokemon from falling asleep. Any status conditions and volatile status conditions applied to one Pokemon will also apply to all Pokemon on the field. Halves entry hazard damage.", "pp": 5, "priority": 0, "flags": {"mirror": 1}, "pseudoWeather": "anfieldatmosphere", "condition": {"duration": 6, "durationCallback": JSFunction.new(PSModGen9ssbMoves._anfieldatmosphere_durationCallback_236, true), "onUpdate": JSFunction.new(PSModGen9ssbMoves._anfieldatmosphere_onUpdate_237, true), "onFieldStart": JSFunction.new(PSModGen9ssbMoves._anfieldatmosphere_onFieldStart_238, true), "onFieldRestart": JSFunction.new(PSModGen9ssbMoves._anfieldatmosphere_onFieldRestart_239, true), "onAnySetWeather": JSFunction.new(PSModGen9ssbMoves._anfieldatmosphere_onAnySetWeather_240, true), "onSetStatus": JSFunction.new(PSModGen9ssbMoves._anfieldatmosphere_onSetStatus_241, true), "onTryAddVolatile": JSFunction.new(PSModGen9ssbMoves._anfieldatmosphere_onTryAddVolatile_242, true), "onDamage": JSFunction.new(PSModGen9ssbMoves._anfieldatmosphere_onDamage_243, true), "onFieldResidualOrder": 27, "onFieldResidualSubOrder": 1, "onFieldEnd": JSFunction.new(PSModGen9ssbMoves._anfieldatmosphere_onFieldEnd_244, true)}, "target": "all", "type": "Psychic"},
	"protectoroftheskies": {"accuracy": true, "basePower": 0, "category": "Status", "shortDesc": "Forces both Pokemon out. Can't be blocked.", "desc": "Both the target and the user are forced to switch out and be replaced with random unfainted allies. This effect cannot be blocked by any means other than having no valid allies that can be sent out.", "name": "Protector of the Skies", "pp": 10, "priority": -1, "flags": {}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._protectoroftheskies_onTryMove_245, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._protectoroftheskies_onPrepareHit_246, true), "onModifyPriority": JSFunction.new(PSModGen9ssbMoves._protectoroftheskies_onModifyPriority_247, true), "onHitField": JSFunction.new(PSModGen9ssbMoves._protectoroftheskies_onHitField_248, true), "target": "all", "type": "Flying"},
	"platinumrecord": {"accuracy": true, "basePower": 70, "category": "Special", "shortDesc": "Heals 50% HP, restores 1-3 PP for all other moves.", "desc": "Heals the user for 1/2 of their maximum HP, and restores 1 to 3 PP to all moves on the user's set other than Platinum Record.", "name": "Platinum Record", "pp": 10, "priority": 0, "flags": {"sound": 1, "heal": 1, "protect": 1, "mirror": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._platinumrecord_onTryMove_249, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._platinumrecord_onPrepareHit_250, true), "onHit": JSFunction.new(PSModGen9ssbMoves._platinumrecord_onHit_251, true), "target": "normal", "type": "Fairy"},
	"madmanifest": {"accuracy": true, "basePower": 0, "category": "Status", "shortDesc": "User: +1 Spe, Foe:Free Curse, 50% brn/par/psn.", "desc": "Applies the Curse effect to the target, causing them to take damage equal to 25% of their maximum HP at the end of each turn until they switch out. Has a 50% chance to cause the target to either become burned, become poisoned, or become paralyzed. Raises the user's Speed by 1 stage.", "name": "Mad Manifest", "pp": 10, "priority": 0, "flags": {}, "volatileStatus": "curse", "onHit": JSFunction.new(PSModGen9ssbMoves._madmanifest_onHit_252, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._madmanifest_onPrepareHit_253, true), "target": "normal", "type": "Fairy"},
	"thebetterwatershuriken": {"accuracy": 100, "basePower": 20, "category": "Physical", "shortDesc": "+1 Priority. Hits 2-5 times.", "desc": "Usually moves first. Hits two to five times. Has a 35% chance to hit two or three times and a 15% chance to hit four or five times. If one of the hits breaks the target's substitute, it will take damage for the remaining hits. If the user has the Skill Link Ability, this move will always hit five times.", "name": "The Better Water Shuriken", "pp": 30, "priority": 1, "flags": {"protect": 1, "mirror": 1, "metronome": 1}, "multihit": [2, 5], "onTryMove": JSFunction.new(PSModGen9ssbMoves._thebetterwatershuriken_onTryMove_254, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._thebetterwatershuriken_onPrepareHit_255, true), "target": "normal", "type": "Water"},
	"hangten": {"accuracy": 100, "basePower": 75, "category": "Special", "name": "Hang Ten", "shortDesc": "User sets Electric Terrain on hit.", "desc": "If this move is successful, the terrain becomes Electric Terrain.", "pp": 10, "priority": 0, "flags": {"protect": 1, "mirror": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._hangten_onTryMove_256, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._hangten_onPrepareHit_257, true), "secondary": {"chance": 100, "self": {"onHit": JSFunction.new(PSModGen9ssbMoves._hangten_onHit_258, true)}}, "target": "normal", "type": "Water"},
	"attackofopportunity": {"accuracy": 100, "basePower": 60, "basePowerCallback": JSFunction.new(PSModGen9ssbMoves._attackofopportunity_basePowerCallback_259, true), "category": "Physical", "shortDesc": "Pursuit, +2 Attack when KOing on switch.", "desc": "If an opposing Pokemon switches out this turn, this move hits that Pokemon before it leaves the field. Power is multiplied by 1.5x and no accuracy check is done if the user hits an opponent switching out, and the user's turn is over; if an opponent faints from this, the user's Attack is boosted by 2 stages and the replacement Pokemon does not become active until the end of the turn. If the user moves after an opponent using Flip Turn, Parting Shot, Teleport, U-turn, or Volt Switch, but not Baton Pass, it will hit that opponent before it leaves the field.", "name": "Attack of Opportunity", "pp": 20, "priority": 0, "flags": {"contact": 1, "protect": 1, "mirror": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._attackofopportunity_onTryMove_260, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._attackofopportunity_onPrepareHit_261, true), "beforeTurnCallback": JSFunction.new(PSModGen9ssbMoves._attackofopportunity_beforeTurnCallback_262, true), "onModifyMove": JSFunction.new(PSModGen9ssbMoves._attackofopportunity_onModifyMove_263, true), "condition": {"duration": 1, "onFoeBeforeSwitchOut": JSFunction.new(PSModGen9ssbMoves._attackofopportunity_onFoeBeforeSwitchOut_264, true)}, "target": "normal", "type": "Steel", "contestType": "Clever"},
	"riseabove": {"accuracy": true, "basePower": 0, "category": "Status", "shortDesc": "Magnet Rise + Aqua Ring.", "desc": "For 5 turns, the user is immune to Ground-type attacks and effects as long as it remains active, and the user will recover 1/16th of their maximum HP at the end of each turn as long as it remains active. If the user uses Baton Pass, the replacement will gain the effects.", "name": "Rise Above", "gen": 9, "pp": 5, "priority": 0, "flags": {}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._riseabove_onTryMove_265, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._riseabove_onPrepareHit_266, true), "volatileStatus": "riseabove", "onTry": JSFunction.new(PSModGen9ssbMoves._riseabove_onTry_267, true), "condition": {"duration": 5, "onStart": JSFunction.new(PSModGen9ssbMoves._riseabove_onStart_268, true), "onImmunity": JSFunction.new(PSModGen9ssbMoves._riseabove_onImmunity_269, true), "onResidualOrder": 6, "onResidual": JSFunction.new(PSModGen9ssbMoves._riseabove_onResidual_270, true), "onEnd": JSFunction.new(PSModGen9ssbMoves._riseabove_onEnd_271, true)}, "target": "self", "type": "Electric"},
	"shucklepower": {"accuracy": true, "basePower": 0, "category": "Status", "shortDesc": "Trick Room + Power Trick.", "desc": "Until the user switches out, it swaps its Attack and Defense stats, and stat stage changes remain on their respective stats. Sets Trick Room for 5 turns, making the slower Pokemon move first.", "name": "Shuckle Power", "pp": 5, "priority": -6, "flags": {}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._shucklepower_onTryMove_272, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._shucklepower_onPrepareHit_273, true), "pseudoWeather": "trickroom", "volatileStatus": "powertrick", "target": "self", "type": "Psychic"},
	"darkmooncackle": {"accuracy": 100, "basePower": 30, "basePowerCallback": JSFunction.new(PSModGen9ssbMoves._darkmooncackle_basePowerCallback_274, true), "category": "Special", "desc": "Power is equal to 30+(X*20), where X is the user's total stat stage changes that are greater than 0. Has a 100% chance to raise the user's Special Attack by 1 stage.", "shortDesc": "+20 bp per stat boost. 100% chance +1 SpA.", "name": "Darkmoon Cackle", "pp": 15, "priority": 0, "flags": {"protect": 1, "mirror": 1, "sound": 1, "bypasssub": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._darkmooncackle_onTryMove_275, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._darkmooncackle_onPrepareHit_276, true), "secondary": {"chance": 100, "self": {"boosts": {"spa": 1}}}, "target": "normal", "type": "Normal"},
	"mysticalbonfire": {"accuracy": 100, "basePower": 100, "basePowerCallback": JSFunction.new(PSModGen9ssbMoves._mysticalbonfire_basePowerCallback_277, true), "category": "Physical", "shortDesc": "50% burn. 1.5x power if target is already statused.", "desc": "This move has a 50% chance to give the target a burn. This move's power is 1.5x stronger if the target has a non-volatile status condition.", "name": "Mystical Bonfire", "pp": 15, "priority": 0, "flags": {"protect": 1, "mirror": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._mysticalbonfire_onTryMove_278, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._mysticalbonfire_onPrepareHit_279, true), "secondary": {"chance": 50, "status": "brn"}, "target": "normal", "type": "Psychic"},
	"praisethemoon": {"accuracy": 90, "basePower": 120, "category": "Special", "shortDesc": "First turn: +1 SpA. No charge in Gravity.", "desc": "This attack charges on the first turn and executes on the second. Raises the user's Special Attack by 1 stage on the first turn. If the user is holding a Power Herb or Gravity is active, the move completes in one turn.", "name": "Praise the Moon", "pp": 10, "priority": 0, "flags": {"charge": 1, "protect": 1, "mirror": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._praisethemoon_onTryMove_280, true), "hasSheerForceBoost": true, "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._praisethemoon_onPrepareHit_281, true), "target": "normal", "type": "Fairy"},
	"wrathoffrozenflames": {"accuracy": 100, "basePower": 100, "category": "Physical", "shortDesc": "80% gain Ice type, 20% gain Fire type.", "desc": "After using the move, there is an 80% chance the user gains an additional Ice typing, and a 20% chance the user gains an additional Fire typing.", "name": "Wrath of Frozen Flames", "gen": 9, "pp": 10, "priority": 0, "flags": {"protect": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._wrathoffrozenflames_onTryMove_282, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._wrathoffrozenflames_onPrepareHit_283, true), "onHit": JSFunction.new(PSModGen9ssbMoves._wrathoffrozenflames_onHit_284, true), "target": "normal", "type": "Dragon"},
	"bodycount": {"accuracy": 100, "basePower": 50, "basePowerCallback": JSFunction.new(PSModGen9ssbMoves._bodycount_basePowerCallback_285, true), "category": "Special", "shortDesc": "+50 power for each time a party member fainted.", "desc": "Power is equal to 50+(X*50), where X is the total number of times any Pokemon has fainted on the user's side, and X cannot be greater than 100.", "name": "Body Count", "pp": 10, "priority": 0, "flags": {"protect": 1, "mirror": 1}, "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._bodycount_onPrepareHit_286, true), "target": "normal", "type": "Ghost"},
	"breakingchange": {"accuracy": 100, "basePower": 100, "category": "Physical", "shortDesc": "Ignores target's Ability; disables it on hit.", "desc": "This move and its effects ignore the Abilities of other Pokemon. When this move hits the target, the target's Ability is suppressed until it switches out. Innate Abilities are unaffected.", "name": "Breaking Change", "gen": 9, "pp": 10, "priority": 0, "flags": {"protect": 1, "mirror": 1}, "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._breakingchange_onPrepareHit_287, true), "onHit": JSFunction.new(PSModGen9ssbMoves._breakingchange_onHit_288, true), "ignoreAbility": true, "target": "normal", "type": "Normal"},
	"newbracket": {"accuracy": true, "basePower": 0, "category": "Status", "shortDesc": "Forces both Pokemon out. Can't be blocked.", "desc": "Both the target and the user are forced to switch out and be replaced with random unfainted allies. This effect cannot be blocked by any means other than having no valid allies that can be sent out.", "name": "New Bracket", "pp": 10, "priority": 0, "flags": {}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._newbracket_onTryMove_289, true), "onHitField": JSFunction.new(PSModGen9ssbMoves._newbracket_onHitField_290, true), "target": "all", "type": "Electric"},
	"plagiarism": {"accuracy": 100, "basePower": 0, "category": "Status", "name": "Plagiarism", "shortDesc": "Steal+use foe sig move+imprison. Fail: +1 stats.", "desc": "User copies opponent's signature move and adds it to its own movepool, replacing this move. The user then uses the copied move immediately and gains the Imprison condition, preventing foes from using moves in the user's moveset. The PP of the copied move will be adjusted to match the PP the copied signature move is supposed to have. If the copied custom move would fail if used in this manner, Plagiarism fails and the user boosts all stats by 1 stage, except Accuracy and Evasion.", "pp": 5, "priority": 1, "flags": {"failencore": 1, "nosleeptalk": 1, "noassist": 1, "failcopycat": 1, "failinstruct": 1, "failmimic": 1, "nosketch": 1}, "onTry": JSFunction.new(PSModGen9ssbMoves._plagiarism_onTry_291, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._plagiarism_onPrepareHit_292, true), "onHit": JSFunction.new(PSModGen9ssbMoves._plagiarism_onHit_293, true), "target": "normal", "type": "Dark"},
	"timeskip": {"accuracy": true, "basePower": 0, "category": "Status", "name": "Time Skip", "shortDesc": "Clears hazards. +10 turns. +1 Spe.", "desc": "Removes all entry hazards from the user's side of the field, increases the turn counter by 10, and boosts the user's Speed by 1 stage.", "pp": 10, "priority": 0, "flags": {}, "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._timeskip_onPrepareHit_294, true), "self": {"onHit": JSFunction.new(PSModGen9ssbMoves._timeskip_onHit_295, true), "boosts": {"spe": 1}}, "target": "all", "type": "Dragon"},
	"vruuuuuum": {"accuracy": 100, "basePower": 90, "category": "Physical", "shortDesc": "Super effective on Water.", "desc": "This move's type effectiveness against Water is changed to be super effective no matter what this move's type is.", "name": "vruuuuuum", "pp": 20, "priority": 0, "flags": {"contact": 1, "protect": 1, "mirror": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._vruuuuuum_onTryMove_296, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._vruuuuuum_onPrepareHit_297, true), "onEffectiveness": JSFunction.new(PSModGen9ssbMoves._vruuuuuum_onEffectiveness_298, true), "target": "normal", "type": "Ice"},
	"bananabreakfast": {"accuracy": true, "basePower": 0, "category": "Status", "shortDesc": "2 random stats +2; Lock-On/Laser Focus/Charge.", "desc": "Boosts 2 random stats of the user by 2 stage each, except Accuracy and Evasion. These stats can be the same. Applies one of Lock-On, Laser Focus, or Charge to the user at random.", "name": "Banana Breakfast", "gen": 9, "pp": 10, "priority": 2, "flags": {"mirror": 1, "heal": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._bananabreakfast_onTryMove_299, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._bananabreakfast_onPrepareHit_300, true), "onHit": JSFunction.new(PSModGen9ssbMoves._bananabreakfast_onHit_301, true), "target": "self", "type": "Grass"},
	"eonassault": {"accuracy": 100, "basePower": 45, "category": "Special", "shortDesc": "Hits twice. 40% -1 Sp. Atk, 40% -1 Sp. Def.", "desc": "Hits 2 times. Each hit has a 40% chance to lower Special Attack by 1 stage, and a 40% chance to lower Special Defense by 1 stage.", "name": "Eon Assault", "gen": 9, "pp": 15, "priority": 0, "flags": {"protect": 1}, "multihit": 2, "onTryMove": JSFunction.new(PSModGen9ssbMoves._eonassault_onTryMove_302, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._eonassault_onPrepareHit_303, true), "secondaries": [{"chance": 40, "boosts": {"spa": -1}}, {"chance": 40, "boosts": {"spd": -1}}], "target": "normal", "type": "Psychic"},
	"qualitycontrolzoomies": {"accuracy": 100, "basePower": 50, "basePowerCallback": JSFunction.new(PSModGen9ssbMoves._qualitycontrolzoomies_basePowerCallback_304, true), "category": "Physical", "shortDesc": "Pivot; switchin: Booster Energy. If last: 80BP.", "desc": "If this move is successful and the user has not fainted, the user switches out even if it is trapped and is replaced immediately by a selected party member. The replacement party member gains a Cat Stamp of Approval with the effect of Booster Energy, boosting its highest stat by 1.3x, or 1.5x in the case of Speed. The user does not switch out if there are no unfainted party members, or if the target switched out using an Eject Button or through the effect of the Emergency Exit or Wimp Out Abilities. If there are no unfainted party members, the move's Base Power is increased to 80 and the user gains the Cat Stamp of Approval boost instead.", "name": "Quality Control Zoomies", "gen": 9, "pp": 15, "priority": 0, "flags": {"contact": 1, "protect": 1, "mirror": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._qualitycontrolzoomies_onTryMove_305, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._qualitycontrolzoomies_onPrepareHit_306, true), "self": {"slotCondition": "qualitycontrolzoomies"}, "condition": {"onSwitchIn": JSFunction.new(PSModGen9ssbMoves._qualitycontrolzoomies_onSwitchIn_307, true)}, "onHit": JSFunction.new(PSModGen9ssbMoves._qualitycontrolzoomies_onHit_308, true), "onModifyMove": JSFunction.new(PSModGen9ssbMoves._qualitycontrolzoomies_onModifyMove_309, true), "selfSwitch": true, "target": "normal", "type": "Ice"},
	"shadowdance": {"accuracy": 90, "basePower": 110, "category": "Physical", "shortDesc": "Raises the user's Attack by 1 stage.", "desc": "100% chance to raise the user's Attack by 1 stage.", "name": "Shadow Dance", "gen": 9, "pp": 10, "priority": 0, "flags": {"contact": 1, "protect": 1, "mirror": 1, "dance": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._shadowdance_onTryMove_310, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._shadowdance_onPrepareHit_311, true), "secondary": {"chance": 100, "self": {"boosts": {"atk": 1}}}, "target": "normal", "type": "Ghost"},
	"nyaa": {"accuracy": true, "basePower": 0, "category": "Status", "shortDesc": "Haze and then +1 Atk / Def.", "desc": "Resets the stat stages of all active Pokemon to 0, and then raises the user's Attack and Defense by 1 stage.", "name": "~nyaa", "gen": 9, "pp": 10, "priority": 0, "flags": {"bypasssub": 1}, "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._nyaa_onPrepareHit_312, true), "onHitField": JSFunction.new(PSModGen9ssbMoves._nyaa_onHitField_313, true), "slotCondition": "nyaa", "condition": {"onSwitchIn": JSFunction.new(PSModGen9ssbMoves._nyaa_onSwitchIn_314, true)}, "target": "all", "type": "Steel"},
	"3": {"accuracy": 100, "basePower": 70, "category": "Special", "shortDesc": "40% infatuates. 10% backfire chance.", "desc": "This move has a 40% chance to infatuate the target, regardless of gender, but this move has a 10% chance to be used by the target at the user instead.", "name": ":3", "gen": 9, "pp": 5, "priority": 0, "flags": {"protect": 1}, "onTry": JSFunction.new(PSModGen9ssbMoves._3_onTry_315, true), "onTryMove": JSFunction.new(PSModGen9ssbMoves._3_onTryMove_316, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._3_onPrepareHit_317, true), "secondary": {"volatileStatus": "attract", "chance": 40}, "target": "normal", "type": "Fairy"},
	"eerieapathy": {"accuracy": 100, "basePower": 0, "category": "Status", "name": "Eerie Apathy", "shortDesc": "Wish + Taunts the foe.", "pp": 15, "priority": 0, "flags": {"snatch": 1, "heal": 1, "protect": 1, "reflectable": 1, "mirror": 1, "bypasssub": 1}, "self": {"slotCondition": "Wish"}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._eerieapathy_onTryMove_318, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._eerieapathy_onPrepareHit_319, true), "onHit": JSFunction.new(PSModGen9ssbMoves._eerieapathy_onHit_320, true), "target": "normal", "type": "Ghost"},
	"alting": {"accuracy": true, "basePower": 0, "category": "Status", "name": "Alting", "shortDesc": "Switch+Protect, Shiny: 69BP ???-type atk instead.", "desc": "If the user is not shiny, it switches out even if it is trapped and is replaced immediately by a selected party member, and if the user moved first this turn, the selected party member will be protected from most attacks made by other Pokemon this turn. If the user is shiny, this move instead becomes a 69 Base Power ???-type special attack.", "pp": 5, "priority": 0, "flags": {"snatch": 1}, "stallingMove": true, "sideCondition": "alting", "onTryMove": JSFunction.new(PSModGen9ssbMoves._alting_onTryMove_321, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._alting_onPrepareHit_322, true), "onModifyMove": JSFunction.new(PSModGen9ssbMoves._alting_onModifyMove_323, true), "condition": {"duration": 1, "onSideStart": JSFunction.new(PSModGen9ssbMoves._alting_onSideStart_324, true), "onTryHitPriority": 3, "onTryHit": JSFunction.new(PSModGen9ssbMoves._alting_onTryHit_325, true)}, "selfSwitch": true, "target": "allySide", "type": "Ghost"},
	"calltorepentance": {"accuracy": 100, "basePower": 80, "category": "Physical", "shortDesc": "Applies Heal Block and Taunt.", "desc": "If this move deals damage, the target is prevented from using any status moves for 3 turns or restoring any HP for 5 turns, with both effects ending if the target switches out. During the effect, status moves and draining moves are unusable, and Abilities and items that grant healing will not heal the user. If an affected Pokemon uses Baton Pass, the replacement will remain unable to restore its HP or use status moves. The Regenerator Ability is unaffected, and Pokemon with Oblivious are immune to the Taunt effect.", "name": "Call to Repentance", "gen": 9, "pp": 10, "priority": 0, "flags": {"protect": 1, "mirror": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._calltorepentance_onTryMove_326, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._calltorepentance_onPrepareHit_327, true), "secondaries": [{"chance": 100, "volatileStatus": "healblock"}, {"chance": 100, "volatileStatus": "taunt"}], "target": "normal", "type": "Normal"},
	"1000gears": {"accuracy": true, "basePower": 0, "category": "Status", "name": "1000 Gears", "shortDesc": "Heals 100% HP,cures status,+1 Def/SpD/Spe,+10 levels.", "desc": "Z-Move requiring Pearyum Z. Heals the user for 100% of its maximum HP, cures its non-volatile status effects, boosts its Defense and Special Defense by 1 stage, and raises its level by 10.", "pp": 1, "priority": 0, "flags": {}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._1000gears_onTryMove_328, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._1000gears_onPrepareHit_329, true), "onHit": JSFunction.new(PSModGen9ssbMoves._1000gears_onHit_330, true), "isZ": "pearyumz", "target": "self", "type": "Steel"},
	"gen1blizzard": {"accuracy": 90, "basePower": 120, "category": "Special", "name": "Gen 1 Blizzard", "desc": "Has a 10% chance to freeze the target.", "shortDesc": "10% chance to freeze the target.", "pp": 5, "priority": 0, "flags": {"protect": 1, "mirror": 1}, "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._gen1blizzard_onPrepareHit_331, true), "secondary": {"chance": 10, "status": "frz"}, "target": "normal", "type": "Ice"},
	"asongoficeandfire": {"accuracy": 100, "basePower": 100, "category": "Special", "name": "A Song of Ice and Fire", "shortDesc": "Type depends on form. Switches form.", "desc": "If the user is Volcarona, this move is Ice-type and, after dealing damage, transforms the user into a Snow Warning Frosmoth with Blizzard, Chilly Reception, and Aurora Veil. If the user is Frosmoth, this move is Fire-type and, after dealing damage, transforms the user into a Drought Volcarona with Torch Song, Morning Sun, and Solar Beam. This move fails if the user is neither Frosmoth nor Volcarona.", "pp": 10, "priority": 0, "flags": {"protect": 1, "mirror": 1, "failcopycat": 1, "nosketch": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._asongoficeandfire_onTryMove_332, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._asongoficeandfire_onPrepareHit_333, true), "onModifyType": JSFunction.new(PSModGen9ssbMoves._asongoficeandfire_onModifyType_334, true), "onHit": JSFunction.new(PSModGen9ssbMoves._asongoficeandfire_onHit_335, true), "target": "normal", "type": "Fire"},
	"roulette": {"accuracy": true, "basePower": 0, "category": "Status", "name": "Roulette", "shortDesc": "Use 2 random moves, and get a random moveset.", "desc": "A random move is selected for use, and then the user's other three moves are replaced with random moves. Aura Wheel, Dark Void, Explosion, Final Gambit, Healing Wish, Hyperspace Fury, Lunar Dance, Memento, Misty Explosion, Revival Blessing, and Self-Destruct cannot be selected.", "pp": 5, "priority": 0, "flags": {"protect": 1, "mirror": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._roulette_onTryMove_336, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._roulette_onPrepareHit_337, true), "onHit": JSFunction.new(PSModGen9ssbMoves._roulette_onHit_338, true), "target": "self", "type": "Normal"},
	"cottoncandycrush": {"accuracy": 100, "basePower": 80, "category": "Physical", "shortDesc": "Uses Sp. Def over Attack in damage calculation.", "desc": "Damage is calculated using the user's Special Defense stat as its Attack, including stat stage changes. Other effects that modify the Attack stat are used as normal.", "name": "Cotton Candy Crush", "overrideOffensiveStat": "spd", "gen": 9, "pp": 15, "priority": 0, "flags": {"contact": 1, "protect": 1, "mirror": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._cottoncandycrush_onTryMove_339, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._cottoncandycrush_onPrepareHit_340, true), "target": "normal", "type": "Fairy"},
	"pleek": {"accuracy": true, "basePower": 0, "category": "Status", "name": "Pleek...", "shortDesc": "+8 Attack + inflict Perish Song on the user.", "desc": "Raises the user's Attack by 8 stages. Inflicts the Perish Song effect on the user, causing it to faint in three turns at the end of the turn.", "pp": 10, "priority": 0, "flags": {"sound": 1, "bypasssub": 1}, "onTry": JSFunction.new(PSModGen9ssbMoves._pleek_onTry_341, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._pleek_onPrepareHit_342, true), "onHit": JSFunction.new(PSModGen9ssbMoves._pleek_onHit_343, true), "target": "self", "type": "Fairy"},
	"luckpulse": {"accuracy": 100, "basePower": 90, "category": "Special", "name": "Luck Pulse", "shortDesc": "Random type. 40% random effect. High crit.", "desc": "This move's typing is chosen randomly between the 18 standard types, and each type has a 40% chance to apply a status effect to the target specific to that type. This move has an increased chance to result in a critical hit. The list of effects per type are as follows: Normal can apply drowsy; Fire can apply burn; Water can apply Aqua Ring; Grass can apply Leech Seed; Flying can apply confusion; Fighting can apply partial trapping; Poison can apply Toxic poison; Electric can apply paralysis; Ground can apply No Retreat, trapping the target without granting boosts; Rock can apply Salt Cure; Psychic can apply sleep; Ice can apply freeze; Bug can apply poison; Ghost can apply Disable; Steel can cause the target to flinch; Dragon can cause the target to recharge on their next turn, as if they had just used Hyper Beam; Dark can apply Taunt; and Fairy can apply infatuation.", "critRatio": 2, "pp": 10, "priority": 0, "flags": {"pulse": 1, "protect": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._luckpulse_onTryMove_344, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._luckpulse_onPrepareHit_345, true), "onModifyType": JSFunction.new(PSModGen9ssbMoves._luckpulse_onModifyType_346, true), "onTryHit": JSFunction.new(PSModGen9ssbMoves._luckpulse_onTryHit_347, true), "secondary": {"chance": 40, "onHit": JSFunction.new(PSModGen9ssbMoves._luckpulse_onHit_348, true)}, "target": "normal", "type": "???"},
	"meatgrinder": {"accuracy": 100, "basePower": 60, "category": "Physical", "name": "Meat Grinder", "shortDesc": "User:+1/8 HP/turn;Foe:-1/10 HP/turn,Nrm/Fairy 1/5.", "desc": "Causes damage to the target equal to 1/10 of its maximum HP (1/5 if the target is Normal or Fairy type), rounded down, and heals the user equal to 1/8 of its maximum HP, both at the end of each turn during effect. This effect ends when the target is no longer active.", "pp": 15, "priority": 0, "flags": {"protect": 1, "mirror": 1}, "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._meatgrinder_onPrepareHit_349, true), "condition": {"noCopy": true, "onStart": JSFunction.new(PSModGen9ssbMoves._meatgrinder_onStart_350, true), "onResidualOrder": 13, "onResidual": JSFunction.new(PSModGen9ssbMoves._meatgrinder_onResidual_351, true), "onEnd": JSFunction.new(PSModGen9ssbMoves._meatgrinder_onEnd_352, true)}, "secondary": {"chance": 100, "volatileStatus": "meatgrinder"}, "target": "normal", "type": "Steel"},
	"worriednoises": {"accuracy": 100, "basePower": 90, "category": "Special", "name": "*Worried Noises*", "shortDesc": "+2 SpA. Type varies based on user's primary type.", "desc": "Has a 100% chance to raise the user's Special Attack by 1 stage. This move's type depends on the user's primary type. If the user's primary type is typeless, this move's type is the user's secondary type if it has one, otherwise the added type from effects that add extra typings. This move is typeless if the user's type is typeless alone.", "pp": 10, "priority": 0, "flags": {"protect": 1, "mirror": 1, "sound": 1, "bypasssub": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._worriednoises_onTryMove_353, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._worriednoises_onPrepareHit_354, true), "onModifyType": JSFunction.new(PSModGen9ssbMoves._worriednoises_onModifyType_355, true), "secondary": {"chance": 100, "self": {"boosts": {"spa": 1}}}, "target": "normal", "type": "Normal"},
	"reshape": {"accuracy": 100, "basePower": 0, "category": "Status", "name": "Reshape", "shortDesc": "User: +1 SpA. Target becomes a random monotype.", "desc": "Raises the user's Special Attack by 1 stage and changes the target's typing to any one of the 18 standard types at random, replacing their old typing.", "pp": 10, "priority": 0, "flags": {}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._reshape_onTryMove_356, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._reshape_onPrepareHit_357, true), "onHit": JSFunction.new(PSModGen9ssbMoves._reshape_onHit_358, true), "target": "normal", "type": "Normal"},
	"magictrick": {"accuracy": true, "basePower": 0, "category": "Status", "name": "Magic Trick", "shortDesc": "Teleport + Clears field effects.", "desc": "Removes any terrain, weather, entry hazard, or other removable field condition, and then causes the user to switch out even if it is trapped and be replaced immediately by a selected party member. The user does not switch out if there are no unfainted party members, and the user will still attempt to switch out if there are no active field conditions.", "pp": 5, "priority": 0, "flags": {"bypasssub": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._magictrick_onTryMove_359, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._magictrick_onPrepareHit_360, true), "onHit": JSFunction.new(PSModGen9ssbMoves._magictrick_onHit_361, true), "selfSwitch": true, "target": "self", "type": "Normal"},
	"hatsunemikusluckyorb": {"accuracy": true, "basePower": 0, "category": "Status", "name": "Hatsune Miku's Lucky Orb", "shortDesc": "Gains +3 to random stat, then uses Baton Pass.", "desc": "Z-Move requiring Rainium Z. Boosts a random stat (except Accuracy and Evasion) by 3 stages, then the user is replaced with another Pokemon in its party. The selected Pokemon has the user's stat stage changes, confusion, and certain move effects transferred to it.", "pp": 1, "priority": 0, "flags": {}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._hatsunemikusluckyorb_onTryMove_362, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._hatsunemikusluckyorb_onPrepareHit_363, true), "onHit": JSFunction.new(PSModGen9ssbMoves._hatsunemikusluckyorb_onHit_364, true), "isZ": "rainiumz", "target": "self", "type": "Water"},
	"floodoflore": {"accuracy": 100, "basePower": 100, "category": "Special", "name": "Flood of Lore", "shortDesc": "Sets Psychic Terrain.", "desc": "If this move is successful, the terrain becomes Psychic Terrain.", "pp": 5, "priority": 0, "flags": {"protect": 1}, "terrain": "psychicterrain", "onTryMove": JSFunction.new(PSModGen9ssbMoves._floodoflore_onTryMove_365, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._floodoflore_onPrepareHit_366, true), "target": "normal", "type": "Psychic"},
	"monkemagic": {"accuracy": true, "basePower": 0, "category": "Status", "name": "Monke Magic", "shortDesc": "Sets Trick Room; user SpA +1.", "desc": "Nearly always goes last. Raises the user's Special Attack by 1 stage and sets Trick Room for 5 turns, making the slower Pokemon move first for the duration.", "pp": 5, "priority": -7, "flags": {}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._monkemagic_onTryMove_367, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._monkemagic_onPrepareHit_368, true), "pseudoWeather": "trickroom", "self": {"boosts": {"spa": 1}}, "target": "all", "type": "Psychic"},
	"metalblast": {"accuracy": 90, "basePower": 90, "category": "Physical", "shortDesc": "Sets G-Max Steelsurge on the foe's side.", "desc": "If this move is successful, it sets up G-Max Steelsurge on the opposing side of the field, damaging each opposing Pokemon that switches in. Foes lose 1/32, 1/16, 1/8, 1/4, or 1/2 of their maximum HP, rounded down, based on their weakness to the Steel type; 0.25x, 0.5x, neutral, 2x, or 4x, respectively. Can be removed from the opposing side if any opposing Pokemon uses Rapid Spin or Defog successfully, or is hit by Defog.", "name": "Metal Blast", "gen": 9, "pp": 10, "priority": 0, "flags": {"protect": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._metalblast_onTryMove_369, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._metalblast_onPrepareHit_370, true), "onAfterHit": JSFunction.new(PSModGen9ssbMoves._metalblast_onAfterHit_371, true), "onAfterSubDamage": JSFunction.new(PSModGen9ssbMoves._metalblast_onAfterSubDamage_372, true), "secondary": {}, "target": "normal", "type": "Steel"},
	"callofthewild": {"accuracy": true, "basePower": 0, "category": "Status", "name": "Call of the Wild", "shortDesc": "Boosts Atk, Spe, and accuracy by 1 stage.", "pp": 5, "priority": 0, "flags": {"sound": 1}, "boosts": {"atk": 1, "spe": 1, "accuracy": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._callofthewild_onTryMove_373, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._callofthewild_onPrepareHit_374, true), "target": "self", "type": "Fire"},
	"confiscate": {"accuracy": 100, "basePower": 60, "category": "Physical", "name": "Confiscate", "shortDesc": "First turn only. Steals boosts and screens.", "desc": "Nearly always moves first. The target's stat stages greater than 0 are stolen from it and applied to the user, and any present effects of Reflect, Light Screen, and Aurora Veil are moved from the target's side of the field to the user's, before dealing damage. Fails unless it is the user's first turn on the field.", "pp": 5, "priority": 2, "flags": {"contact": 1, "protect": 1, "mirror": 1, "bite": 1}, "onTry": JSFunction.new(PSModGen9ssbMoves._confiscate_onTry_375, true), "onTryMove": JSFunction.new(PSModGen9ssbMoves._confiscate_onTryMove_376, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._confiscate_onPrepareHit_377, true), "onTryHit": JSFunction.new(PSModGen9ssbMoves._confiscate_onTryHit_378, true), "stealsBoosts": true, "target": "normal", "type": "Dark"},
	"midnightbird": {"accuracy": 100, "basePower": 85, "category": "Special", "name": "Midnight Bird", "shortDesc": "100% chance to raise the user's Sp. Atk by 2.", "desc": "Has a 100% chance to raise the user's Special Attack by 2 stages.", "pp": 10, "priority": 0, "flags": {"protect": 1, "mirror": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._midnightbird_onTryMove_379, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._midnightbird_onPrepareHit_380, true), "secondary": {"chance": 100, "self": {"boosts": {"spa": 2}}}, "target": "normal", "type": "Dark"},
	"purification": {"accuracy": true, "basePower": 0, "category": "Status", "shortDesc": "Heals 50% of max HP. Cures status.", "desc": "Heals the user for 1/2 of their maximum HP and removes any non-volatile status effect from the user.", "name": "Purification", "pp": 5, "priority": 0, "flags": {"heal": 1, "bypasssub": 1, "allyanim": 1}, "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._purification_onPrepareHit_381, true), "onHit": JSFunction.new(PSModGen9ssbMoves._purification_onHit_382, true), "target": "self", "type": "Water"},
	"hexadecimalfire": {"accuracy": 100, "basePower": 75, "category": "Special", "shortDesc": "20% burn, 20% spite, 20% 1/4th recoil.", "desc": "This move independently has a 20% chance to leave the target with a burn, a 20% chance to reduce the PP of the target's last used move by 4, and a 20% chance to cause the user to take damage equal to 1/4 of the damage dealt to the target.", "name": "Hexadecimal Fire", "pp": 15, "priority": 0, "flags": {"heal": 1, "bypasssub": 1, "allyanim": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._hexadecimalfire_onTryMove_383, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._hexadecimalfire_onPrepareHit_384, true), "secondaries": [{"chance": 20, "status": "brn"}, {"chance": 20, "onHit": JSFunction.new(PSModGen9ssbMoves._hexadecimalfire_onHit_385, true)}, {"chance": 20, "onHit": JSFunction.new(PSModGen9ssbMoves._hexadecimalfire_onHit_386, true)}], "target": "normal", "type": "Ghost"},
	"treacheroustraversal": {"accuracy": 100, "basePower": 70, "category": "Physical", "shortDesc": "Clears hazards, sets spikes, switches out.", "desc": "Removes all entry hazards and active terrains from the field, then sets one layer of Spikes if the user is Sneasel or Toxic Spikes otherwise. If this move is successful and the user has not fainted, the user switches out even if it is trapped and is replaced immediately by a selected party member. The user does not switch out if there are no unfainted party members, or if the target switched out using an Eject Button or through the effect of the Emergency Exit or Wimp Out Abilities.", "name": "Treacherous Traversal", "gen": 9, "pp": 20, "priority": 0, "flags": {"contact": 1, "protect": 1, "mirror": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._treacheroustraversal_onTryMove_387, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._treacheroustraversal_onPrepareHit_388, true), "selfSwitch": true, "self": {"onHit": JSFunction.new(PSModGen9ssbMoves._treacheroustraversal_onHit_389, true)}, "secondary": {}, "target": "normal", "type": "Rock"},
	"boltbeam": {"accuracy": 100, "basePower": 0, "category": "Status", "shortDesc": "Calls 45 BP Thunderbolt + 45 BP Ice Beam.", "desc": "When used, calls a 45 Base Power Thunderbolt for use, and then calls a 45 Base Power Ice Beam for use. If one move fails, the other will still execute.", "name": "BoltBeam", "pp": 15, "priority": 0, "flags": {}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._boltbeam_onTryMove_390, true), "onTryHit": JSFunction.new(PSModGen9ssbMoves._boltbeam_onTryHit_391, true), "target": "self", "type": "Electric"},
	"grassgaming": {"accuracy": 100, "basePower": 100, "category": "Special", "shortDesc": "Remove item, Leech Seed, Psn if stat raised.", "desc": "If the user has not fainted, the target loses its held item. This move cannot cause Pokemon with the Sticky Hold Ability or Pokemon holding Z-Crystals or Mega Stones to lose their held items. This move summons Leech Seed on the foe. Has a 100% chance to poison the target if it had a stat stage raised this turn.", "name": "Grass Gaming", "pp": 15, "priority": 0, "flags": {"protect": 1, "reflectable": 1, "mirror": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._grassgaming_onTryMove_392, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._grassgaming_onPrepareHit_393, true), "onBasePower": JSFunction.new(PSModGen9ssbMoves._grassgaming_onBasePower_394, true), "onAfterHit": JSFunction.new(PSModGen9ssbMoves._grassgaming_onAfterHit_395, true), "onHit": JSFunction.new(PSModGen9ssbMoves._grassgaming_onHit_396, true), "target": "normal", "type": "Grass"},
	"like": {"accuracy": 100, "basePower": 80, "category": "Physical", "shortDesc": "The user recycles their item.", "desc": "If this attack is successful, the user regains its last used held item, unless it was forcibly removed.", "name": "Like..?", "pp": 5, "priority": 0, "flags": {"reflectable": 1, "protect": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._like_onTryMove_397, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._like_onPrepareHit_398, true), "self": {"onHit": JSFunction.new(PSModGen9ssbMoves._like_onHit_399, true)}, "target": "normal", "type": "Grass"},
	"conceptrelevant": {"accuracy": 100, "basePower": 70, "category": "Physical", "shortDesc": "Sets up 2 random hazards+psn foe. Switch.", "desc": "If this move is successful, all entry hazards are removed from the user's side of the field, the target becomes poisoned, and two random entry hazards are set on the target's side. If this move is successful and the user has not fainted, the user switches out even if it is trapped and is replaced immediately by a selected party member. The user does not switch out if there are no unfainted party members, or if the target switched out using an Eject Button or through the effect of the Emergency Exit or Wimp Out Abilities.", "name": "Concept Relevant", "gen": 9, "pp": 15, "priority": 0, "flags": {"contact": 1, "protect": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._conceptrelevant_onTryMove_400, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._conceptrelevant_onPrepareHit_401, true), "onAfterHit": JSFunction.new(PSModGen9ssbMoves._conceptrelevant_onAfterHit_402, true), "onAfterSubDamage": JSFunction.new(PSModGen9ssbMoves._conceptrelevant_onAfterSubDamage_403, true), "secondary": {"chance": 100, "status": "psn"}, "selfSwitch": true, "target": "normal", "type": "Bug"},
	"adaptivebeam": {"accuracy": 100, "basePower": 90, "category": "Special", "shortDesc": "If target has boosts, steals them, +1 prio, 0 BP.", "desc": "If the target of this move has positive stat stage changes, this move will usually move first, and on use the attack deals no damage and instead moves all positive stat stage changes from the target to the user.", "name": "Adaptive Beam", "pp": 15, "priority": 0, "flags": {"sound": 1, "protect": 1, "bypasssub": 1}, "stealsBoosts": true, "onTryMove": JSFunction.new(PSModGen9ssbMoves._adaptivebeam_onTryMove_404, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._adaptivebeam_onPrepareHit_405, true), "onModifyMove": JSFunction.new(PSModGen9ssbMoves._adaptivebeam_onModifyMove_406, true), "onModifyPriority": JSFunction.new(PSModGen9ssbMoves._adaptivebeam_onModifyPriority_407, true), "target": "normal", "type": "Steel"},
	"mindmelt": {"accuracy": 100, "basePower": 100, "category": "Special", "overrideDefensiveStat": "def", "shortDesc": "Target's the foe's Def instead of Sp. Def.", "desc": "Deals damage to the target based on its Defense instead of Special Defense.", "name": "Mind Melt", "gen": 9, "pp": 10, "priority": 0, "flags": {"protect": 1, "mirror": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._mindmelt_onTryMove_408, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._mindmelt_onPrepareHit_409, true), "target": "normal", "type": "Fire"},
	"shepherdofthemafiaroom": {"accuracy": 90, "basePower": 65, "category": "Physical", "shortDesc": "Sets Sticky Web. 1.3x power if moves first.", "desc": "If this move deals damage, it sets up a hazard on the opposing side of the field. This hazard lowers the Speed of each opposing Pokemon that switches in by 1 stage, unless it is a Flying-type Pokemon or has the Levitate Ability. This move's damage is multiplied by 1.3 if the user is the first Pokemon to move during the turn.", "name": "Shepherd of the Mafia Room", "gen": 9, "pp": 15, "priority": 0, "flags": {"contact": 1, "protect": 1, "mirror": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._shepherdofthemafiaroom_onTryMove_410, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._shepherdofthemafiaroom_onPrepareHit_411, true), "onBasePower": JSFunction.new(PSModGen9ssbMoves._shepherdofthemafiaroom_onBasePower_412, true), "onAfterHit": JSFunction.new(PSModGen9ssbMoves._shepherdofthemafiaroom_onAfterHit_413, true), "onAfterSubDamage": JSFunction.new(PSModGen9ssbMoves._shepherdofthemafiaroom_onAfterSubDamage_414, true), "secondary": {}, "target": "normal", "type": "Dark"},
	"cardiotraining": {"accuracy": true, "basePower": 0, "category": "Status", "shortDesc": "Boosts Atk, Def, and Sp. Def by 1 stage.", "desc": "Boosts the user's Attack, Defense, and Special Defense by 1 stage.", "name": "Cardio Training", "gen": 9, "pp": 5, "priority": 0, "flags": {"snatch": 1, "dance": 1, "metronome": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._cardiotraining_onTryMove_415, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._cardiotraining_onPrepareHit_416, true), "boosts": {"atk": 1, "def": 1, "spd": 1}, "target": "self", "type": "Fire"},
	"phantomweapon": {"accuracy": 100, "basePower": 65, "category": "Physical", "name": "Phantom Weapon", "shortDesc": "2x power if user is holding item; destroys item.", "desc": "If the user is holding an item, this move will deal double damage and the user's held item will be removed.", "pp": 20, "priority": 0, "onModifyPriority": JSFunction.new(PSModGen9ssbMoves._phantomweapon_onModifyPriority_417, true), "flags": {"protect": 1, "mirror": 1}, "onModifyMove": JSFunction.new(PSModGen9ssbMoves._phantomweapon_onModifyMove_418, true), "onTryMove": JSFunction.new(PSModGen9ssbMoves._phantomweapon_onTryMove_419, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._phantomweapon_onPrepareHit_420, true), "condition": {"onUpdate": JSFunction.new(PSModGen9ssbMoves._phantomweapon_onUpdate_421, true)}, "target": "normal", "type": "Ghost"},
	"randfact": {"accuracy": 100, "basePower": 120, "category": "Physical", "shortDesc": "Random type.", "desc": "This move's typing is chosen randomly between the 18 standard types.", "name": "~randfact", "gen": 9, "pp": 10, "priority": 0, "flags": {"protect": 1, "mirror": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._randfact_onTryMove_422, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._randfact_onPrepareHit_423, true), "target": "normal", "type": "Steel"},
	"vengefulmood": {"accuracy": 100, "basePower": 60, "basePowerCallback": JSFunction.new(PSModGen9ssbMoves._vengefulmood_basePowerCallback_424, true), "category": "Special", "shortDesc": "+20 power for each time user was hit. Max 4 hits.", "desc": "Power is equal to 60+(X*20), where X is the total number of times the user has been hit by a damaging attack during the battle, even if the user did not lose HP from the attack. X cannot be greater than 4 and does not reset upon switching out or fainting. Each hit of a multi-hit attack is counted, but confusion damage is not counted.", "name": "Vengeful Mood", "gen": 9, "pp": 15, "priority": 0, "flags": {"protect": 1, "mirror": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._vengefulmood_onTryMove_425, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._vengefulmood_onPrepareHit_426, true), "target": "normal", "type": "Fighting"},
	"stinkbomb": {"accuracy": 85, "basePower": 10, "category": "Special", "shortDesc": "Hits 10 times. Each hit can miss.", "desc": "Hits ten times. This move checks accuracy for each hit, and the attack ends if the target avoids a hit. If one of the hits breaks the target's substitute, it will take damage for the remaining hits. If the user has the Skill Link Ability, this move will always hit ten times. If the user is holding Loaded Dice, this move hits four to ten times at random without checking accuracy between hits.", "name": "Stink Bomb", "gen": 9, "pp": 10, "priority": 0, "flags": {"protect": 1, "mirror": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._stinkbomb_onTryMove_427, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._stinkbomb_onPrepareHit_428, true), "multihit": 10, "multiaccuracy": true, "target": "normal", "type": "Poison"},
	"asoulforasoul": {"accuracy": 100, "basePower": 0, "category": "Physical", "shortDesc": "KOes foe + user if ally was KOed prev. turn.", "desc": "If one of the user's party members fainted last turn, this move results in a guaranteed KO for both the target and the user. This move can hit Normal-type Pokemon. Fails if one of the user's party members did not faint last turn.", "name": "A Soul for a Soul", "pp": 5, "priority": 1, "flags": {"protect": 1, "contact": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._asoulforasoul_onTryMove_429, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._asoulforasoul_onPrepareHit_430, true), "onTry": JSFunction.new(PSModGen9ssbMoves._asoulforasoul_onTry_431, true), "ignoreImmunity": true, "target": "normal", "type": "Ghost"},
	"risingsword": {"accuracy": 100, "basePower": 0, "category": "Status", "shortDesc": "Boosts Attack, Speed, and Crit ratio by 1.", "desc": "Boosts the user's Attack and Speed by 1 stage and increases the user's chance of landing a critical hit.", "name": "Rising Sword", "pp": 5, "priority": 0, "onTryMove": JSFunction.new(PSModGen9ssbMoves._risingsword_onTryMove_432, true), "onHit": JSFunction.new(PSModGen9ssbMoves._risingsword_onHit_433, true), "condition": {"noCopy": true, "onStart": JSFunction.new(PSModGen9ssbMoves._risingsword_onStart_434, true), "onRestart": JSFunction.new(PSModGen9ssbMoves._risingsword_onRestart_435, true), "onModifyCritRatio": JSFunction.new(PSModGen9ssbMoves._risingsword_onModifyCritRatio_436, true)}, "flags": {}, "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._risingsword_onPrepareHit_437, true), "target": "self", "type": "Psychic"},
	"sandeat": {"accuracy": 100, "basePower": 0, "category": "Status", "shortDesc": "Protects user, changes type and gains a new move.", "desc": "Nearly always moves first. The user protects itself from most attacks made by other Pokemon this turn and gains a random type. If the user has Dynamic Punch, Pyro Ball, Triple Axel, Stone Edge, or Aqua Tail, it will also replace that move with a new move based on the type gained. It can gain Fire type and Pyro Ball, Ice type and Triple Axel, Rock type and Stone Edge, and Water type and Aqua Tail. This move fails entirely if the user moved last this turn or if the foe switches out, and this move has an increasing chance to fail when used consecutively.", "name": "SAND EAT", "pp": 10, "priority": 4, "flags": {"noassist": 1}, "stallingMove": true, "volatileStatus": "protect", "onTryMove": JSFunction.new(PSModGen9ssbMoves._sandeat_onTryMove_438, true), "onHit": JSFunction.new(PSModGen9ssbMoves._sandeat_onHit_439, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._sandeat_onPrepareHit_440, true), "target": "self", "type": "Ground"},
	"eternalwish": {"accuracy": true, "basePower": 0, "category": "Status", "shortDesc": "Wish + Aromatherapy + Defog.", "desc": "Sets a Wish on the user's side, healing the active Pokemon for 50% of the user's maximum HP at the end of the next turn. Lowers the target's evasiveness by 1 stage. If this move is successful and whether or not the target's evasiveness was affected, the effects of Reflect, Light Screen, Aurora Veil, Safeguard, Mist, Spikes, Toxic Spikes, Stealth Rock, G-Max Steelsurge, and Sticky Web end for the target's side, and for the user's side all team members' non-volatile status conditions and the effects of Spikes, Toxic Spikes, Stealth Rock, G-Max Steelsurge, and Sticky Web are removed. Ignores a target's substitute, although a substitute will still block the lowering of evasiveness. If there is a terrain active and this move is successful, the terrain will be cleared.", "name": "Eternal Wish", "pp": 10, "priority": 0, "flags": {"protect": 1, "mirror": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._eternalwish_onTryMove_441, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._eternalwish_onPrepareHit_442, true), "onHit": JSFunction.new(PSModGen9ssbMoves._eternalwish_onHit_443, true), "self": {"slotCondition": "Wish", "onHit": JSFunction.new(PSModGen9ssbMoves._eternalwish_onHit_444, true)}, "target": "normal", "type": "Ghost"},
	"theloveofchrist": {"accuracy": 100, "basePower": 0, "category": "Status", "shortDesc": "Infatuates and confuses the target.", "desc": "Causes the target to become confused and infatuated, regardless of gender. This move cannot ever have more than 1 PP.", "name": "The Love Of Christ", "gen": 9, "pp": 1, "noPPBoosts": true, "priority": 0, "flags": {"protect": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._theloveofchrist_onTryMove_445, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._theloveofchrist_onPrepareHit_446, true), "onHit": JSFunction.new(PSModGen9ssbMoves._theloveofchrist_onHit_447, true), "target": "normal", "type": "Normal"},
	"chronostasis": {"accuracy": 90, "basePower": 80, "category": "Special", "shortDesc": "If target is KOed, user boosts random stat by 2.", "desc": "If this move knocks out the target, the user boosts a random stat, except Accuracy and Evasion, by 2 stages.", "name": "Chronostasis", "gen": 9, "pp": 10, "priority": 0, "flags": {"protect": 1, "mirror": 1}, "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._chronostasis_onPrepareHit_448, true), "onAfterMoveSecondarySelf": JSFunction.new(PSModGen9ssbMoves._chronostasis_onAfterMoveSecondarySelf_449, true), "target": "normal", "type": "Psychic"},
	"symphonieduzero": {"accuracy": 100, "basePower": 80, "category": "Special", "shortDesc": "Deals an additional 12.5% HP at end of turn.", "desc": "If this move deals damage, at the end of the turn, the target will take an additional 12.5% of its maximum HP in non-attack damage if it is still on the field.", "name": "Symphonie du Zéro", "pp": 10, "priority": 0, "flags": {"protect": 1, "mirror": 1, "sound": 1, "bypasssub": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._symphonieduzero_onTryMove_450, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._symphonieduzero_onPrepareHit_451, true), "volatileStatus": "symphonieduzero", "condition": {"noCopy": true, "onStart": JSFunction.new(PSModGen9ssbMoves._symphonieduzero_onStart_452, true), "onResidualOrder": 13, "onResidual": JSFunction.new(PSModGen9ssbMoves._symphonieduzero_onResidual_453, true), "onEnd": JSFunction.new(PSModGen9ssbMoves._symphonieduzero_onEnd_454, true)}, "target": "normal", "type": "Fairy"},
	"dillydally": {"accuracy": 90, "basePower": 30, "category": "Physical", "shortDesc": "3 hits, 50% +1 stat/hit. Type=User 2nd type.", "desc": "This move hits 3 times. For each successful hit, the user boosts a random stat, except Accuracy and Evasion, by 1 stage. The typing of this move is equal to the user's secondary type; it will instead use the user's primary type if the user lacks a secondary type.", "name": "Dilly Dally", "pp": 20, "priority": 0, "multihit": 3, "flags": {"protect": 1, "contact": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._dillydally_onTryMove_455, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._dillydally_onPrepareHit_456, true), "onModifyType": JSFunction.new(PSModGen9ssbMoves._dillydally_onModifyType_457, true), "secondary": {"chance": 50, "onHit": JSFunction.new(PSModGen9ssbMoves._dillydally_onHit_458, true)}, "target": "normal", "type": "???"},
	"myboys": {"accuracy": 100, "basePower": 60, "category": "Physical", "shortDesc": "Uses two status moves, then switches out.", "desc": "The user uses two, at random, of: Feather Dance, Growl, Rain Dance, Sunny Day, Tailwind and Taunt. After these moves execute, the user switches out even if it is trapped and is replaced immediately by a selected party member. The user does not switch out if there are no unfainted party members out.", "name": "My Boys", "pp": 20, "priority": 0, "flags": {"contact": 1, "protect": 1, "mirror": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._myboys_onTryMove_459, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._myboys_onPrepareHit_460, true), "selfSwitch": true, "target": "normal", "type": "Flying"},
	"firststrike": {"accuracy": 100, "basePower": 25, "category": "Physical", "name": "First Strike", "shortDesc": "Turn 1 only. Atk: +1 NVE, +2 NE, +3 SE.", "desc": "Boosts the user's Attack by 1 stage if the attack is not very effective, 2 stages if the attack is neutral, and 3 stages if the attack is super effective. Fails unless it is the user's first turn on the field.", "pp": 15, "priority": 3, "flags": {"contact": 1, "protect": 1, "mirror": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._firststrike_onTryMove_461, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._firststrike_onPrepareHit_462, true), "onTry": JSFunction.new(PSModGen9ssbMoves._firststrike_onTry_463, true), "onAfterMoveSecondarySelf": JSFunction.new(PSModGen9ssbMoves._firststrike_onAfterMoveSecondarySelf_464, true), "target": "normal", "type": "Steel"},
	"yourcripplinginterest": {"accuracy": true, "basePower": 0, "category": "Status", "name": "Your Crippling Interest", "shortDesc": "Tox; clears terrain and hazards on both sides.", "desc": "The target becomes badly poisoned, and all entry hazards and terrain effects are removed from both sides of the field. If the target already has a non-volatile status condition, the removal effect can still occur.", "pp": 15, "priority": 0, "flags": {"protect": 1, "reflectable": 1, "mirror": 1, "bypasssub": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._yourcripplinginterest_onTryMove_465, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._yourcripplinginterest_onPrepareHit_466, true), "onHit": JSFunction.new(PSModGen9ssbMoves._yourcripplinginterest_onHit_467, true), "ignoreAbility": true, "target": "normal", "type": "Flying"},
	"buildingcharacter": {"accuracy": 100, "basePower": 50, "basePowerCallback": JSFunction.new(PSModGen9ssbMoves._buildingcharacter_basePowerCallback_468, true), "category": "Physical", "shortDesc": "Vs Tera'd target: 0 prio, 2x BP, removes Tera.", "desc": "Usually moves first. If the target has Terastallized, this move becomes +0 priority and does double damage. If this move is successful against a Terastallized target, the target's Terastallization effect is permanently removed.", "name": "building character", "gen": 9, "pp": 10, "priority": 1, "onModifyPriority": JSFunction.new(PSModGen9ssbMoves._buildingcharacter_onModifyPriority_469, true), "flags": {"protect": 1, "mirror": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._buildingcharacter_onTryMove_470, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._buildingcharacter_onPrepareHit_471, true), "onHit": JSFunction.new(PSModGen9ssbMoves._buildingcharacter_onHit_472, true), "target": "normal", "type": "Grass"},
	"virtualavatar": {"accuracy": true, "basePower": 0, "category": "Status", "shortDesc": "Changes to Idol forme and sets a substitute.", "desc": "If the user is a Zeraora, the user's ability changes to Virtual Idol and its full moveset becomes Overdrive, Sparkling Aria, Torch Song, and Teeter Dance, replacing every currently present move. The user takes 1/4 of its maximum HP, rounded down, and puts it into a substitute to take its place in battle.", "name": "Virtual Avatar", "pp": 10, "priority": 0, "flags": {"sound": 1, "failcopycat": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._virtualavatar_onTryMove_473, true), "onTry": JSFunction.new(PSModGen9ssbMoves._virtualavatar_onTry_474, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._virtualavatar_onPrepareHit_475, true), "onHit": JSFunction.new(PSModGen9ssbMoves._virtualavatar_onHit_476, true), "target": "self", "type": "Normal"},
	"gracideasblessing": {"accuracy": 100, "basePower": 0, "category": "Status", "shortDesc": "Uses Wish, switches out. Recipient gets Aqua Ring.", "desc": "Sets a Wish on the user's side, healing the active Pokemon for 50% of the user's maximum HP at the end of the next turn. If this move is successful, the user switches out even if it is trapped and is replaced immediately by a selected party member, which will gain the Aqua Ring effect. The user does not switch out if there are no unfainted party members.", "name": "Gracidea's Blessing", "pp": 10, "priority": 0, "flags": {}, "selfSwitch": true, "onTryMove": JSFunction.new(PSModGen9ssbMoves._gracideasblessing_onTryMove_477, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._gracideasblessing_onPrepareHit_478, true), "slotCondition": "gracideasblessing", "condition": {"duration": 2, "onStart": JSFunction.new(PSModGen9ssbMoves._gracideasblessing_onStart_479, true), "onSwitchIn": JSFunction.new(PSModGen9ssbMoves._gracideasblessing_onSwitchIn_480, true), "onResidualOrder": 4, "onEnd": JSFunction.new(PSModGen9ssbMoves._gracideasblessing_onEnd_481, true)}, "target": "self", "type": "Grass"},
	"fruitfullongbow": {"accuracy": 90, "basePower": 160, "category": "Special", "shortDesc": "Hit off higher atk, eats berry, Dragon/Fly eff.", "desc": "Uses the user's higher attack stat in damage calculation. Does not need to charge in sun. If this move is successful and the user is holding a berry, the user consumes its held berry and restores 25% of its maximum HP. This move combines Dragon in its type effectiveness.", "name": "Fruitful Longbow", "gen": 9, "pp": 15, "priority": 0, "flags": {"charge": 1, "protect": 1, "mirror": 1, "slicing": 1, "wind": 1}, "critRatio": 2, "onEffectiveness": JSFunction.new(PSModGen9ssbMoves._fruitfullongbow_onEffectiveness_482, true), "onModifyMove": JSFunction.new(PSModGen9ssbMoves._fruitfullongbow_onModifyMove_483, true), "onTryMove": JSFunction.new(PSModGen9ssbMoves._fruitfullongbow_onTryMove_484, true), "target": "normal", "type": "Flying"},
	"torrentialdrain": {"accuracy": 100, "basePower": 60, "category": "Special", "shortDesc": "Recovers 50% of damage dealt.", "desc": "The user recovers 1/2 the HP lost by the target, rounded half up.", "name": "Torrential Drain", "pp": 10, "priority": 0, "flags": {"protect": 1, "mirror": 1, "heal": 1, "metronome": 1}, "drain": [1, 2], "target": "allAdjacent", "type": "Water", "onTryMove": JSFunction.new(PSModGen9ssbMoves._torrentialdrain_onTryMove_485, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._torrentialdrain_onPrepareHit_486, true)},
	"perfectmimic": {"accuracy": true, "basePower": 0, "category": "Status", "shortDesc": "Endure + Me First. Copied move hits off Atk.", "desc": "Nearly always moves first. The user uses the move the target chose for use this turn against it, if possible, with its power multiplied by 1.5. The move must be a damaging move usable by Me First. The user also activates the Endure effect on itself, preventing it from falling below 1 HP through direct attacks this turn. Ignores the target's substitute for the purpose of copying the move. The move will fail entirely if the user did not move first this turn, or if the target switched out. If the target would use a move not usable by Me First, the Endure effect still occurs. This move has an increasing chance of failing when used in succession.", "name": "Perfect Mimic", "gen": 9, "pp": 10, "priority": 4, "flags": {}, "volatileStatus": "perfectmimic", "onTryMove": JSFunction.new(PSModGen9ssbMoves._perfectmimic_onTryMove_487, true), "condition": {"duration": 1, "onStart": JSFunction.new(PSModGen9ssbMoves._perfectmimic_onStart_488, true), "onDamagePriority": -10, "onDamage": JSFunction.new(PSModGen9ssbMoves._perfectmimic_onDamage_489, true), "onSourceAfterMove": JSFunction.new(PSModGen9ssbMoves._perfectmimic_onSourceAfterMove_490, true), "onBasePowerPriority": 12, "onBasePower": JSFunction.new(PSModGen9ssbMoves._perfectmimic_onBasePower_491, true)}, "target": "self", "type": "Normal"},
	"scorchingtruth": {"accuracy": 100, "basePower": 80, "category": "Special", "desc": "Damage is increased by 75% if this move is not very effective against the target.", "shortDesc": "Deals 1.75x damage with resisted hits.", "name": "Scorching Truth", "gen": 9, "pp": 15, "priority": 0, "flags": {"protect": 1, "mirror": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._scorchingtruth_onTryMove_492, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._scorchingtruth_onPrepareHit_493, true), "onBasePower": JSFunction.new(PSModGen9ssbMoves._scorchingtruth_onBasePower_494, true), "target": "normal", "type": "Fire"},
	"poisonouswind": {"accuracy": true, "basePower": 0, "category": "Status", "name": "Poisonous Wind", "shortDesc": "Badly poisons the foe and forces them out.", "desc": "Badly poisons the target. If the infliction of status is successful, the target is forced to switch out and be replaced with a random unfainted ally. Fails if the target is the last unfainted Pokemon in its party, or if the target used Ingrain previously or has the Suction Cups Ability. This move will fail entirely if the target has a non-volatile status condition.", "pp": 10, "priority": -6, "flags": {"reflectable": 1, "mirror": 1, "bypasssub": 1, "allyanim": 1, "metronome": 1, "noassist": 1, "failcopycat": 1, "wind": 1}, "forceSwitch": true, "status": "tox", "target": "normal", "type": "Poison"},
	"topkek": {"accuracy": 100, "basePower": 70, "category": "Physical", "shortDesc": "Gives foe Miracle Seed. Cycles Treasure Bag.", "desc": "If the target is holding an item that can be removed from it, it is replaced with a Miracle Seed. Cycles Treasure Bag.", "name": "top kek", "pp": 15, "priority": 0, "flags": {"contact": 1, "protect": 1, "mirror": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._topkek_onTryMove_495, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._topkek_onPrepareHit_496, true), "onAfterHit": JSFunction.new(PSModGen9ssbMoves._topkek_onAfterHit_497, true), "target": "normal", "type": "Dark"},
	"whiteout": {"accuracy": 85, "basePower": 70, "category": "Special", "shortDesc": "Sets up Snow. Target's ability becomes Normalize.", "desc": "If this move is successful, the current weather becomes snow, boosting the Defense of Ice-types by 1.5x for 5 turns, and the target's ability is replaced with Normalize.", "name": "Whiteout", "pp": 10, "priority": 0, "flags": {"protect": 1, "mirror": 1, "bullet": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._whiteout_onTryMove_498, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._whiteout_onPrepareHit_499, true), "onHit": JSFunction.new(PSModGen9ssbMoves._whiteout_onHit_500, true), "target": "normal", "type": "Ice"},
	"tagyoureit": {"accuracy": true, "basePower": 0, "category": "Status", "shortDesc": "Switch out; replacement: Focus Energy, +1 Spe.", "desc": "The user switches out even if it is trapped and is replaced immediately by a selected party member. The replacement's Speed is boosted by 1 stage, and its critical hit rate is boosted by 2 stages. The user does not switch out if there are no unfainted party members.", "name": "Tag, You're It!", "pp": 5, "priority": 0, "flags": {}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._tagyoureit_onTryMove_501, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._tagyoureit_onPrepareHit_502, true), "slotCondition": "tagyoureit", "condition": {"onSwitchIn": JSFunction.new(PSModGen9ssbMoves._tagyoureit_onSwitchIn_503, true)}, "selfSwitch": true, "target": "self", "type": "Dark"},
	"highground": {"accuracy": 100, "basePower": 90, "category": "Special", "shortDesc": "If the user is taller than the target, +1 SpA.", "desc": "If the user's height as listed on its Pokedex data is greater than the target's height, the user's Special Attack is boosted by 1 stage.", "name": "High Ground", "pp": 10, "priority": 0, "flags": {"protect": 1, "mirror": 1}, "secondary": {"chance": 100, "onHit": JSFunction.new(PSModGen9ssbMoves._highground_onHit_504, true)}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._highground_onTryMove_505, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._highground_onPrepareHit_506, true), "target": "normal", "type": "Ground"},
	"dudurafish": {"accuracy": true, "basePower": 0, "category": "Status", "shortDesc": "Heals 25% HP and sets Aqua Ring.", "desc": "The user recovers 1/4 of its maximum HP and gains the Aqua Ring effect, healing it for 1/16th of its maximum HP at the end of each turn. The healing effect will still occur if the user already has Aqua Ring active.", "name": "Dud ur a fish", "pp": 5, "priority": 0, "flags": {"heal": 1, "snatch": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._dudurafish_onTryMove_507, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._dudurafish_onPrepareHit_508, true), "onHit": JSFunction.new(PSModGen9ssbMoves._dudurafish_onHit_509, true), "target": "self", "type": "Water"},
	"shitpost": {"accuracy": 100, "basePower": 0, "category": "Status", "name": "Shitpost", "shortDesc": "Confuses and paralyzes the target.", "pp": 20, "priority": 0, "flags": {"protect": 1, "reflectable": 1}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._shitpost_onTryMove_510, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._shitpost_onPrepareHit_511, true), "onHit": JSFunction.new(PSModGen9ssbMoves._shitpost_onHit_512, true), "target": "normal", "type": "Normal"},
	"tsignore": {"accuracy": 100, "basePower": 100, "category": "Special", "shortDesc": "Bypasses everything. Uses Higher Atk.", "desc": "This move will bypass any negative effect on the field or the target that would impede its ability to deal damage, including type-based immunities. This move is physical if the user's Attack is higher than its Special Attack.", "name": "@ts-ignore", "gen": 9, "pp": 5, "priority": 0, "flags": {}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._tsignore_onTryMove_513, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._tsignore_onPrepareHit_514, true), "onModifyMove": JSFunction.new(PSModGen9ssbMoves._tsignore_onModifyMove_515, true), "onModifyType": JSFunction.new(PSModGen9ssbMoves._tsignore_onModifyType_516, true), "ignoreAbility": true, "ignoreImmunity": true, "ignoreDefensive": true, "ignoreNegativeOffensive": true, "breaksProtect": true, "ignoreAccuracy": true, "target": "normal", "type": "Normal"},
	"solarsummon": {"accuracy": 100, "basePower": 0, "category": "Status", "shortDesc": "Sunny Day, Substitute, +1 Sp. Def.", "desc": "Raises the user's Special Defense by 1 stage. Sets sun, powering up Fire-type moves and weakening Water-type moves for 5 turns. The user takes 1/4 of its maximum HP, rounded down, and puts it into a substitute to take its place in battle. If one part of this move is already in effect, the other part will still be attempted.", "name": "Solar Summon", "gen": 9, "pp": 5, "priority": 0, "flags": {}, "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._solarsummon_onPrepareHit_517, true), "onHit": JSFunction.new(PSModGen9ssbMoves._solarsummon_onHit_518, true), "self": {"boosts": {"spd": 1}}, "target": "self", "type": "Fire"},
	"darkestnight": {"accuracy": 100, "basePower": 95, "category": "Physical", "shortDesc": "Literally just Foul Play.", "desc": "Damage is calculated using the target's Attack stat, including stat stage changes. The user's Ability, item, and burn are used as normal.", "name": "Darkest Night", "pp": 15, "priority": 0, "flags": {"contact": 1, "protect": 1, "mirror": 1, "metronome": 1}, "overrideOffensivePokemon": "target", "target": "normal", "type": "Dark", "onTryMove": JSFunction.new(PSModGen9ssbMoves._darkestnight_onTryMove_519, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._darkestnight_onPrepareHit_520, true)},
	"bleakwindstorm": {"inherit": true, "onModifyMove": JSFunction.new(PSModGen9ssbMoves._bleakwindstorm_onModifyMove_521, true)},
	"dig": {"inherit": true, "condition": {"duration": 2, "onImmunity": JSFunction.new(PSModGen9ssbMoves._dig_onImmunity_522, true), "onInvulnerability": JSFunction.new(PSModGen9ssbMoves._dig_onInvulnerability_523, true), "onSourceModifyDamage": JSFunction.new(PSModGen9ssbMoves._dig_onSourceModifyDamage_524, true)}},
	"dive": {"inherit": true, "condition": {"duration": 2, "onImmunity": JSFunction.new(PSModGen9ssbMoves._dive_onImmunity_525, true), "onInvulnerability": JSFunction.new(PSModGen9ssbMoves._dive_onInvulnerability_526, true), "onSourceModifyDamage": JSFunction.new(PSModGen9ssbMoves._dive_onSourceModifyDamage_527, true)}},
	"dreameater": {"inherit": true, "onTryImmunity": JSFunction.new(PSModGen9ssbMoves._dreameater_onTryImmunity_528, true)},
	"electroshot": {"inherit": true, "onTryMove": JSFunction.new(PSModGen9ssbMoves._electroshot_onTryMove_529, true)},
	"hex": {"inherit": true, "basePowerCallback": JSFunction.new(PSModGen9ssbMoves._hex_basePowerCallback_530, true)},
	"hurricane": {"inherit": true, "onModifyMove": JSFunction.new(PSModGen9ssbMoves._hurricane_onModifyMove_531, true)},
	"infernalparade": {"inherit": true, "basePowerCallback": JSFunction.new(PSModGen9ssbMoves._infernalparade_basePowerCallback_532, true)},
	"ingrain": {"inherit": true, "condition": {"onStart": JSFunction.new(PSModGen9ssbMoves._ingrain_onStart_533, true), "onResidualOrder": 7, "onResidual": JSFunction.new(PSModGen9ssbMoves._ingrain_onResidual_534, true), "onTrapPokemon": JSFunction.new(PSModGen9ssbMoves._ingrain_onTrapPokemon_535, true), "onDragOut": JSFunction.new(PSModGen9ssbMoves._ingrain_onDragOut_536, true)}},
	"mistyterrain": {"inherit": true, "condition": {"effectType": "Terrain", "duration": 5, "durationCallback": JSFunction.new(PSModGen9ssbMoves._mistyterrain_durationCallback_537, true), "onSetStatus": JSFunction.new(PSModGen9ssbMoves._mistyterrain_onSetStatus_538, true), "onTryHitPriority": 4, "onTryHit": JSFunction.new(PSModGen9ssbMoves._mistyterrain_onTryHit_539, true), "onTryAddVolatile": JSFunction.new(PSModGen9ssbMoves._mistyterrain_onTryAddVolatile_540, true), "onBasePowerPriority": 6, "onBasePower": JSFunction.new(PSModGen9ssbMoves._mistyterrain_onBasePower_541, true), "onFieldStart": JSFunction.new(PSModGen9ssbMoves._mistyterrain_onFieldStart_542, true), "onFieldResidualOrder": 27, "onFieldResidualSubOrder": 7, "onFieldEnd": JSFunction.new(PSModGen9ssbMoves._mistyterrain_onFieldEnd_543, true)}},
	"moonlight": {"inherit": true, "onHit": JSFunction.new(PSModGen9ssbMoves._moonlight_onHit_544, true)},
	"morningsun": {"inherit": true, "onHit": JSFunction.new(PSModGen9ssbMoves._morningsun_onHit_545, true)},
	"nightmare": {"inherit": true, "condition": {"noCopy": true, "onStart": JSFunction.new(PSModGen9ssbMoves._nightmare_onStart_546, true), "onResidualOrder": 11, "onResidual": JSFunction.new(PSModGen9ssbMoves._nightmare_onResidual_547, true)}},
	"psychicterrain": {"inherit": true, "condition": {"effectType": "Terrain", "duration": 5, "durationCallback": JSFunction.new(PSModGen9ssbMoves._psychicterrain_durationCallback_548, true), "onTryHitPriority": 4, "onTryHit": JSFunction.new(PSModGen9ssbMoves._psychicterrain_onTryHit_549, true), "onBasePowerPriority": 6, "onBasePower": JSFunction.new(PSModGen9ssbMoves._psychicterrain_onBasePower_550, true), "onFieldStart": JSFunction.new(PSModGen9ssbMoves._psychicterrain_onFieldStart_551, true), "onFieldResidualOrder": 27, "onFieldResidualSubOrder": 7, "onFieldEnd": JSFunction.new(PSModGen9ssbMoves._psychicterrain_onFieldEnd_552, true)}},
	"rest": {"inherit": true, "onTry": JSFunction.new(PSModGen9ssbMoves._rest_onTry_553, true)},
	"sandsearstorm": {"inherit": true, "onModifyMove": JSFunction.new(PSModGen9ssbMoves._sandsearstorm_onModifyMove_554, true)},
	"shoreup": {"inherit": true, "onHit": JSFunction.new(PSModGen9ssbMoves._shoreup_onHit_555, true)},
	"sleeptalk": {"inherit": true, "onTry": JSFunction.new(PSModGen9ssbMoves._sleeptalk_onTry_556, true)},
	"snore": {"inherit": true, "onTry": JSFunction.new(PSModGen9ssbMoves._snore_onTry_557, true)},
	"solarbeam": {"inherit": true, "onBasePower": JSFunction.new(PSModGen9ssbMoves._solarbeam_onBasePower_558, true)},
	"solarblade": {"inherit": true, "onBasePower": JSFunction.new(PSModGen9ssbMoves._solarblade_onBasePower_559, true)},
	"stickyweb": {"inherit": true, "condition": {"onSideStart": JSFunction.new(PSModGen9ssbMoves._stickyweb_onSideStart_560, true), "onSwitchIn": JSFunction.new(PSModGen9ssbMoves._stickyweb_onSwitchIn_561, true)}},
	"synthesis": {"inherit": true, "onHit": JSFunction.new(PSModGen9ssbMoves._synthesis_onHit_562, true)},
	"thunder": {"inherit": true, "onModifyMove": JSFunction.new(PSModGen9ssbMoves._thunder_onModifyMove_563, true)},
	"wakeupslap": {"inherit": true, "basePowerCallback": JSFunction.new(PSModGen9ssbMoves._wakeupslap_basePowerCallback_564, true)},
	"weatherball": {"inherit": true, "onModifyType": JSFunction.new(PSModGen9ssbMoves._weatherball_onModifyType_565, true), "onModifyMove": JSFunction.new(PSModGen9ssbMoves._weatherball_onModifyMove_566, true)},
	"wildboltstorm": {"inherit": true, "onModifyMove": JSFunction.new(PSModGen9ssbMoves._wildboltstorm_onModifyMove_567, true)},
	"gravity": {"inherit": true, "condition": {"duration": 5, "durationCallback": JSFunction.new(PSModGen9ssbMoves._gravity_durationCallback_568, true), "onFieldStart": JSFunction.new(PSModGen9ssbMoves._gravity_onFieldStart_569, true), "onModifyAccuracy": JSFunction.new(PSModGen9ssbMoves._gravity_onModifyAccuracy_570, true), "onDisableMove": JSFunction.new(PSModGen9ssbMoves._gravity_onDisableMove_571, true), "onBeforeMovePriority": 6, "onBeforeMove": JSFunction.new(PSModGen9ssbMoves._gravity_onBeforeMove_572, true), "onModifyMove": JSFunction.new(PSModGen9ssbMoves._gravity_onModifyMove_573, true), "onFieldResidualOrder": 27, "onFieldResidualSubOrder": 2, "onFieldEnd": JSFunction.new(PSModGen9ssbMoves._gravity_onFieldEnd_574, true)}},
	"magnetrise": {"inherit": true, "condition": {"duration": 5, "durationCallback": JSFunction.new(PSModGen9ssbMoves._magnetrise_durationCallback_575, true), "onStart": JSFunction.new(PSModGen9ssbMoves._magnetrise_onStart_576, true), "onImmunity": JSFunction.new(PSModGen9ssbMoves._magnetrise_onImmunity_577, true), "onResidualOrder": 18, "onEnd": JSFunction.new(PSModGen9ssbMoves._magnetrise_onEnd_578, true)}},
	"supermetronome": {"accuracy": true, "basePower": 0, "category": "Status", "desc": "Uses 2-5 random moves. Does not include 1-Base Power Z-Moves, Super Metronome, Metronome, or 10-Base Power Max moves.", "shortDesc": "Uses 2-5 random moves.", "name": "Super Metronome", "isNonstandard": "Custom", "pp": 100, "noPPBoosts": true, "priority": 0, "flags": {}, "onTryMove": JSFunction.new(PSModGen9ssbMoves._supermetronome_onTryMove_579, true), "onPrepareHit": JSFunction.new(PSModGen9ssbMoves._supermetronome_onPrepareHit_580, true), "onHit": JSFunction.new(PSModGen9ssbMoves._supermetronome_onHit_581, true), "multihit": [2, 5], "target": "self", "type": "???"},
}

static func _equipaegislash_onTryMove_1(battle):
	battle.attrLastMove("[still]")

static func _equipaegislash_onPrepareHit_2(battle, target = null, source = null):
	battle.add("-anim", source, "Shadow Sneak", target)
	battle.add("-anim", source, "Swords Dance", source)
	battle.add("-anim", source, "Iron Defense", source)

static func _equipaegislash_onHit_3(battle, target = null, source = null):
	if not (JS.getp(source.getItem(), "isBerry")):
		return null
	source.eatItem(true)

static func _smelt_onPrepareHit_4(battle, pokemon = null):
	battle.attrLastMove("[still]")

static func _smelt_onHit_5(battle, pokemon = null):
	pokemon.trySetStatus("brn")
	battle.add("-anim", pokemon, "Shift Gear", pokemon)
	battle.boost({"spe": 2, "atk": 1})

static func _iamatomic_onPrepareHit_6(battle, target = null, source = null, move = null):
	battle.add("-anim", source, "Trick Room", target)
	battle.add("-anim", source, "Clangerous Soul", source)
	battle.add("-anim", source, "Flash", target)
	battle.add(("c:|" + PSModGen9ssbScripts.getName(((source.illusion if (source.illusion) else source)).name) + "|I"))
	battle.add(("c:|" + PSModGen9ssbScripts.getName(((source.illusion if (source.illusion) else source)).name) + "|AM"))
	battle.add(("c:|" + PSModGen9ssbScripts.getName(((source.illusion if (source.illusion) else source)).name) + "|ATOMIC."))

static func _freeswitchbutton_onTryMove_7(battle):
	battle.attrLastMove("[still]")

static func _freeswitchbutton_onHit_8(battle, target = null, source = null, move = null):
	battle.add("-clearallboost")
	var _it1 = battle.getAllActive()
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		pokemon.clearBoosts()
	var foe = JS.getp(source.foes(), 0)
	if not (foe):
		return null
	var success = battle.boost({"atk": -1, "spa": -1}, foe, source)
	if ((not (JS.truthy(success))) and (not (foe.hasAbility("mirrorarmor")))):
		JS.del(move, "selfSwitch")

static func _freeswitchbutton_onPrepareHit_9(battle, target = null, source = null):
	battle.add("-anim", source, "Haze", source)

static func _freeswitchbutton_onSwitchIn_10(battle, target = null):
	if ((not (target.fainted)) and ((JS.to_num(target.hp) < JS.to_num(target.maxhp)))):
		target.heal(JS.div(target.maxhp, 3))
		battle.add("-heal", target, target.getHealth, "[from] move: Free Switch Button")
		target.side.removeSlotCondition(target, "freeswitchbutton")

static func _spicierextract_onTryMove_11(battle):
	battle.attrLastMove("[still]")

static func _spicierextract_onPrepareHit_12(battle, target = null, source = null):
	battle.add("-anim", source, "Leafage", target)
	battle.add("-anim", source, "Stun Spore", target)

static func _spicierextract_onHit_13(battle, target = null, source = null):
	var success = false
	if JS.truthy(target.addVolatile("partiallytrapped", source)):
		success = true
	if JS.truthy(target.addVolatile("leechseed", source)):
		success = true
	if JS.truthy(target.addVolatile("healblock", source)):
		success = true
	return success

static func _scumhunt_onTryMove_14(battle):
	battle.attrLastMove("[still]")

static func _scumhunt_onPrepareHit_15(battle, target = null, source = null, move = null):
	var nresTypes = []
	var _it1 = battle.dex.types.names()
	var _i2 = 0
	while _i2 < _it1.size():
		var i = _it1[_i2]
		_i2 += 1
		if (i == "Stellar"):
			continue
		if target:
			var effect = battle.dex.getEffectiveness(i, target)
			var immune = (not battle.dex.getImmunity(i, target))
			if (((effect >= 0)) and (not (immune))):
				nresTypes.append(i)
	if not (JS.truthy(nresTypes.size())):
		return null
	var netType = battle.sample(nresTypes)
	var _f6 = func(m = null):
		var _t3 = ((((not (JS.includes([2, 4], battle.gen))) or (not (JS.includes(source.moves, JS.getp(m, "id")))))) and (((not (JS.getp(m, "isNonstandard"))) or ((JS.getp(m, "isNonstandard") == "Unobtainable")))))
		var _t4 = (JS.getp(JS.getp(m, "flags"), "metronome") if (_t3) else _t3)
		var _t5 = (JS.seq(JS.getp(m, "type"), netType) if JS.truthy(_t4) else _t4)
		return (((not (JS.getp(m, "category") == "Status")) if (_t5) else _t5))
	var moves = JS.filter(battle.dex.moves.all(), _f6)
	var randomMove = ""
	if JS.truthy(moves.size()):
		var _f7 = func(a = null, b = null):
			return (JS.getp(a, "num") - JS.getp(b, "num"))
		JS.sort(moves, _f7)
		randomMove = JS.getp(battle.sample(moves), "id")
	if not (randomMove):
		return false
	source.side.lastSelectedMove = JS.call_fn(battle.toID, battle, [randomMove])
	battle.add("-anim", source, "Spite", target)
	battle.add("-anim", source, "Grudge", target)
	battle.add("-anim", source, "Metronome", source)
	battle.actions.useMove(randomMove, source)

static func _woppleorflopple_onTryMove_16(battle):
	battle.attrLastMove("[still]")

static func _woppleorflopple_onPrepareHit_17(battle, target = null, source = null):
	battle.add("-anim", source, "Moonlight", source)

static func _woppleorflopple_onHit_18(battle, target = null, source = null, move = null):
	if battle.randomChance(1, 2):
		target.addVolatile("confusion")
		battle.boost({"spa": 2, "spd": 2}, source)
	else:
		source.addVolatile("confusion")
		battle.boost({"spa": -1, "spd": -1}, source)

static func _extracourse_onTryMove_19(battle):
	battle.attrLastMove("[still]")

static func _extracourse_onPrepareHit_20(battle, target = null, source = null):
	battle.add("-anim", source, "Recycle", target)

static func _extracourse_onHit_21(battle, pokemon = null):
	if ((not (JS.truthy(pokemon.item))) and (JS.truthy(pokemon.lastItem))):
		var item = pokemon.lastItem
		pokemon.lastItem = ""
		battle.add("-item", pokemon, battle.dex.items.get_(item), "[from] move: Extra Course")
		pokemon.setItem(item)
	var boost = {}
	var boostedStats = []
	var i = 0
	while (i < 3):
		var stats = []
		var statPlus = null
		for _k1 in JS.keys(pokemon.boosts):
			statPlus = _k1
			if (((((statPlus == "accuracy")) or ((statPlus == "evasion")))) or (JS.includes(boostedStats, statPlus))):
				continue
			if (JS.to_num(JS.getp(pokemon.boosts, statPlus)) < 6):
				stats.append(statPlus)
		var randomStat = (battle.sample(stats) if JS.truthy(stats.size()) else null)
		if randomStat:
			JS.setp(boost, randomStat, 1)
			boostedStats.append(randomStat)
		i = i + 1
	battle.boost(boost, pokemon, pokemon)

static func _herbaldagger_onTryMove_22(battle):
	battle.attrLastMove("[still]")

static func _herbaldagger_onPrepareHit_23(battle, target = null, source = null):
	battle.add("-anim", source, "Flower Trick", target)
	battle.add("-anim", source, "Flower Trick", target)

static func _torisstori_onTryMove_24(battle):
	battle.attrLastMove("[still]")

static func _torisstori_onPrepareHit_25(battle, target = null, source = null):
	battle.add("-anim", source, "Water Spout", target)
	battle.add("-anim", source, "Confuse Ray", target)

static func _torisstori_durationCallback_26(battle, target = null, source = null):
	if (null if JS.nullish(source) else source.hasItem("gripclaw")):
		return 8
	return battle.random(5, 6)

static func _torisstori_onStart_27(battle, target = null):
	battle.add("-start", target, "Tori's Stori")

static func _torisstori_onResidual_28(battle, pokemon = null):
	battle.damage(JS.div(pokemon.baseMaxhp, 6))

static func _torisstori_onEnd_29(battle, target = null):
	battle.add("-end", target, "Tori's Stori")

static func _sireswitch_onTry_30(battle, source = null):
	if JS.includes(["Quagsire", "Clodsire"], JS.getp(source.species, "name")):
		return null
	battle.hint("Only Clodsire and Quagsire can use this move.")
	battle.attrLastMove("[still]")
	battle.add("-fail", source, "move: Sire Switch")
	return JS.NULL

static func _sireswitch_onModifyPriority_31(battle, relayVar = null, source = null, target = null, move = null):
	if (JS.getp(source.species, "name") == "Clodsire"):
		return -6

static func _sireswitch_onTryMove_32(battle):
	battle.attrLastMove("[still]")

static func _sireswitch_onPrepareHit_33(battle, target = null, source = null):
	battle.add("-anim", source, "Max Guard", source)
	if (JS.getp(source.species, "name") == "Quagsire"):
		battle.add("-anim", source, "Protect", source)
		var _t1 = (not not (JS.truthy(battle.queue.willAct())))
		return (battle.runEvent("StallMove", source) if (_t1) else _t1)
	else:
		battle.add("-anim", source, "Recover", source)

static func _sireswitch_onModifyMove_34(battle, move = null, pokemon = null):
	if (JS.getp(pokemon.species, "name") == "Clodsire"):
		JS.setp(JS.getp(move, "flags"), "heal", 1)
		JS.setp(move, "heal", [1, 2])
		JS.del(move, "volatileStatus")

static func _sireswitch_onHit_35(battle, pokemon = null):
	if (JS.getp(pokemon.species, "name") == "Quagsire"):
		pokemon.addVolatile("stall")
		PSModGen9ssbScripts.changeSet(battle, pokemon, JS.getp(PSModsGen9ssbRandomTeamsMod.ssbSets, "A Quag To The Past-Clodsire"), true)
	else:
		PSModGen9ssbScripts.changeSet(battle, pokemon, JS.getp(PSModsGen9ssbRandomTeamsMod.ssbSets, "A Quag To The Past"), true)

static func _aurarain_onTryMove_36(battle):
	battle.attrLastMove("[still]")

static func _aurarain_onPrepareHit_37(battle, target = null, source = null):
	battle.add("-anim", source, "Rain Dance", source)
	battle.add("-anim", source, "Water Sport", source)
	battle.add("-anim", source, "Aromatherapy", source)

static func _aurarain_onHit_38(battle, pokemon = null):
	battle.add("-message", "An alleviating aura rains down on the field!")
	var success = false
	var allies = ([] + JS.iter(pokemon.side.pokemon) + JS.iter(((null if JS.nullish(pokemon.side.allySide) else pokemon.side.allySide.pokemon) if JS.truthy((null if JS.nullish(pokemon.side.allySide) else pokemon.side.allySide.pokemon)) else [])))
	var _it1 = allies
	var _i2 = 0
	while _i2 < _it1.size():
		var ally = _it1[_i2]
		_i2 += 1
		if JS.truthy(ally.heal(battle.modify(ally.maxhp, 0.75))):
			battle.add("-heal", ally, ally.getHealth)
			success = true
		if ally.cureStatus():
			success = true
	return success

static func _breathoftiamat_onTryMove_39(battle):
	battle.attrLastMove("[still]")

static func _breathoftiamat_onPrepareHit_40(battle, target = null, source = null, move = null):
	if target.runImmunity("Fire"):
		battle.add("-anim", source, "Flamethrower", target)

static func _breathoftiamat_onHit_41(battle, target = null, source = null, move = null):
	var moveTypes = ["Fire", "Ice", "Poison", "Electric", "Poison"]
	var _f1 = func(x = null):
		return target.runImmunity(x)
	var hitTypes = JS.filter(moveTypes, _f1)
	if (JS.to_num(JS.getp(move, "hit")) >= hitTypes.size()):
		JS.setp(move, "basePower", 0)
		JS.setp(move, "category", "Status")
	else:
		JS.setp(move, "type", JS.getp(hitTypes, JS.getp(move, "hit")))
		var moveAnims = ["Flamethrower", "Ice Beam", "Gunk Shot", "Charge Beam", "Sludge Bomb"]
		var hitAnims = []
		var _it2 = JS.iter(JS.entries_of(moveAnims))
		var _i3 = 0
		while _i3 < _it2.size():
			var _t4 = _it2[_i3]
			var i = JS.getp(_t4, 0)
			var anim = JS.getp(_t4, 1)
			_i3 += 1
			var index2 = JS.min_(i, (hitTypes.size() - 1))
			if JS.seq(JS.getp(moveTypes, i), JS.getp(hitTypes, index2)):
				hitAnims.append(anim)
		battle.add("-anim", source, JS.getp(hitAnims, JS.getp(move, "hit")), target)

static func _funnyvamp_onTryMove_42(battle):
	battle.attrLastMove("[still]")

static func _funnyvamp_onPrepareHit_43(battle, target = null, source = null):
	battle.add("-anim", source, "Moonlight", target)
	battle.add("-anim", source, "Quiver Dance", target)
	battle.add("-anim", source, "Geomancy", target)
	battle.add(("c:|" + PSModGen9ssbScripts.getName("Arcueid") + "|I've got nine lives 🐈. You knew that about cats, right, 😹? That means I haven't lost until you beat me nine times 🙀!"))

static func _funnyvamp_onHit_44(battle, target = null, source = null, move = null):
	if (JS.getp(source.species, "name") == "Deoxys-Defense"):
		PSModGen9ssbScripts.changeSet(battle, source, JS.getp(PSModsGen9ssbRandomTeamsMod.ssbSets, "Arcueid-Attack"), true)
		var randMove = (battle.random(3) - 1)
		if (randMove < 0):
			randMove = 0
		battle.actions.useMove(JS.getp(JS.getp(source.moveSlots, randMove), "id"), target)
	else:
		PSModGen9ssbScripts.changeSet(battle, source, JS.getp(PSModsGen9ssbRandomTeamsMod.ssbSets, "Arcueid"), true)
		var i = 0
		while (i < 2):
			var stats = []
			var boost = {}
			var statPlus = null
			for _k1 in JS.keys(source.boosts):
				statPlus = _k1
				if (((statPlus == "accuracy")) or ((statPlus == "evasion"))):
					continue
				if (JS.to_num(JS.getp(source.boosts, statPlus)) < 6):
					stats.append(statPlus)
			var randomStat = (battle.sample(stats) if JS.truthy(stats.size()) else null)
			if randomStat:
				JS.setp(boost, randomStat, 1)
			battle.boost(boost, source, source)
			i = i + 1
		battle.heal(JS.div(source.baseMaxhp, 2), source)

static func _megidolaon_onTryMove_45(battle):
	battle.attrLastMove("[still]")

static func _megidolaon_onPrepareHit_46(battle, target = null, source = null):
	battle.add("-anim", source, "Hyper Beam", target)
	battle.add("-anim", source, "Earthquake", target)

static func _automatedresponse_onTryMove_47(battle):
	battle.attrLastMove("[still]")

static func _automatedresponse_beforeTurnCallback_48(battle, source = null, target = null):
	var seTypes = []
	var nveTypes = []
	var netType = ""
	var _it1 = battle.dex.types.names()
	var _i2 = 0
	while _i2 < _it1.size():
		var i = _it1[_i2]
		_i2 += 1
		if target:
			var effect = battle.dex.getEffectiveness(i, target)
			var isImmune = (not battle.dex.getImmunity(i, target))
			if (((effect > 0)) and (not (isImmune))):
				seTypes.append(i)
			elif (((effect < 0)) and (not (isImmune))):
				nveTypes.append(i)
	var falsePositive = false
	if not (JS.truthy(seTypes.size())):
		seTypes.append("Electric")
	if not (JS.truthy(nveTypes.size())):
		nveTypes.append("Electric")
	if battle.randomChance(75, 100):
		netType = battle.sample(seTypes)
	else:
		falsePositive = true
		netType = battle.sample(nveTypes)
	if falsePositive:
		battle.add("-message", (((target.illusion if (target.illusion) else target)).name + " triggered a false-positive and caused Automated Response to become not-very effective!"))
	if source.setType(netType):
		battle.add("-start", source, "typechange", netType)
	JS.setp(source.m, "artemisMoveType", netType)

static func _automatedresponse_onPrepareHit_49(battle, target = null, source = null, move = null):
	battle.add("-anim", source, "Techno Blast", target)

static func _automatedresponse_onModifyType_50(battle, move = null, pokemon = null, target = null):
	if JS.truthy(JS.getp(pokemon.m, "artemisMoveType")):
		JS.setp(move, "type", JS.getp(pokemon.m, "artemisMoveType"))

static func _anyonecanbekilled_onTryMove_51(battle):
	battle.attrLastMove("[still]")

static func _anyonecanbekilled_onStart_52(battle, target = null, source = null, sourceEffect = null):
	battle.boost({"spa": 2}, source)

static func _anyonecanbekilled_onEnd_53(battle, target = null):
	battle.boost({"spa": -2}, target)

static func _anyonecanbekilled_onPrepareHit_54(battle, target = null, source = null):
	battle.add("-anim", source, "Dragon Dance", target)
	battle.add("-anim", source, "Earth Power", target)

static func _thinkinginprogress_onTryMove_55(battle):
	battle.attrLastMove("[still]")

static func _thinkinginprogress_onPrepareHit_56(battle, target = null, source = null):
	battle.add("-anim", source, "Calm Mind", source)

static func _thinkinginprogress_onHit_57(battle, target = null, source = null, move = null):
	source.cureStatus()

static func _seasonssmite_onTryMove_58(battle):
	battle.attrLastMove("[still]")

static func _seasonssmite_onPrepareHit_59(battle, target = null, source = null):
	battle.add("-anim", target, "Morning Sun", target)

static func _seasonssmite_onHit_60(battle, target = null, source = null, move = null):
	if JS.truthy(JS.getp(source.volatiles, "protosynthesis")):
		battle.boost({"def": 1}, source, source, move)

static func _sigilsstorm_onModifyPriority_61(battle, priority = null, source = null, target = null, move = null):
	if JS.seq(JS.getp(source.species, "id"), "mismagius"):
		return (priority + 6)

static func _sigilsstorm_priorityChargeCallback_62(battle, pokemon = null):
	if JS.seq(JS.getp(pokemon.species, "id"), "mismagius"):
		return null
	pokemon.addVolatile("sigilsstorm")
	battle.add("-anim", pokemon, "Calm Mind", pokemon)

static func _sigilsstorm_beforeMoveCallback_63(battle, pokemon = null):
	if JS.seq(JS.getp(pokemon.species, "id"), "mismagius"):
		return null
	if JS.truthy((null if JS.nullish(JS.getp(pokemon.volatiles, "sigilsstorm")) else JS.getp(JS.getp(pokemon.volatiles, "sigilsstorm"), "lostFocus"))):
		battle.add("cant", pokemon, "sigilsstorm", "sigilsstorm")
		battle.actions.useMove("trickroom", pokemon)
		battle.add(("c:|" + PSModGen9ssbScripts.getName("ausma") + "|dog can you not"))
		return true

static func _sigilsstorm_onModifyType_64(battle, move = null, pokemon = null, target = null):
	if JS.seq(JS.getp(pokemon.species, "id"), "mismagius"):
		JS.setp(move, "type", "Ghost")

static func _sigilsstorm_onStart_65(battle, pokemon = null):
	battle.add("-singleturn", pokemon, "move: Sigil's Storm")

static func _sigilsstorm_onHit_66(battle, pokemon = null, source = null, move = null):
	if (not (JS.getp(move, "category") == "Status")):
		JS.setp(battle.effectState, "lostFocus", true)

static func _sigilsstorm_onTryAddVolatile_67(battle, status = null, pokemon = null):
	if JS.seq(JS.getp(status, "id"), "flinch"):
		return JS.NULL

static func _sigilsstorm_onTry_68(battle, source = null):
	if ((source.illusion) or ((source.name == "ausma"))):
		return null
	battle.attrLastMove("[still]")
	battle.add("-fail", source, "move: Sigil's Storm")
	battle.hint("Only a Pokemon whose nickname is \"ausma\" can use this move.")
	return JS.NULL

static func _sigilsstorm_onTryMove_69(battle):
	battle.attrLastMove("[still]")

static func _sigilsstorm_onPrepareHit_70(battle, target = null, source = null):
	battle.add("-anim", source, "Geomancy", source)
	battle.add("-anim", source, "Blood Moon", target)

static func _sigilsstorm_onHit_71(battle, target = null, source = null, move = null):
	var sideConditions = ["spikes", "toxicspikes", "stealthrock", "stickyweb", "gmaxsteelsurge"]
	var chance = battle.random(100)
	if (chance <= 10):
		target.trySetStatus("psn", target)
	elif (chance <= 20):
		target.trySetStatus("par", target)
	elif (chance <= 30):
		target.trySetStatus("brn", target)
	elif (chance <= 50):
		var stats = []
		var boost = {}
		var statPlus = null
		var statTarget = (target if (chance <= 40) else source)
		for _k1 in JS.keys(statTarget.boosts):
			statPlus = _k1
			if (((statPlus == "accuracy")) or ((statPlus == "evasion"))):
				continue
			if (((chance <= 40)) and ((JS.to_num(JS.getp(statTarget.boosts, statPlus)) > -6))):
				stats.append(statPlus)
			elif (((chance <= 50)) and ((JS.to_num(JS.getp(statTarget.boosts, statPlus)) < 6))):
				stats.append(statPlus)
		var randomStat = (battle.sample(stats) if JS.truthy(stats.size()) else null)
		var _f2 = func(stat = null):
			return (not JS.seq(stat, randomStat))
		var remainingStats = JS.filter(stats, _f2)
		var randomStat2 = (battle.sample(remainingStats) if JS.truthy(remainingStats.size()) else null)
		if ((randomStat) and (randomStat2)):
			if (chance <= 40):
				JS.setp(boost, randomStat, -1)
				JS.setp(boost, randomStat2, -1)
			else:
				JS.setp(boost, randomStat, 1)
				JS.setp(boost, randomStat2, 1)
			battle.boost(boost, statTarget, statTarget)
	elif (chance <= 60):
		target.addVolatile("confusion", source)
	elif (chance <= 70):
		var _it3 = sideConditions
		var _i4 = 0
		while _i4 < _it3.size():
			var condition = _it3[_i4]
			_i4 += 1
			if source.side.removeSideCondition(condition):
				battle.add("-sideend", source.side, JS.getp(battle.dex.conditions.get_(condition), "name"), "[from] move: Sigil's Storm", ("[of] " + JS.string(source)))
	elif (chance <= 80):
		var _f5 = func(hazard = null):
			return (not JS.truthy(target.side.getSideCondition(hazard)))
		var availableHazards = JS.filter(sideConditions, _f5)
		if JS.truthy(availableHazards.size()):
			target.side.addSideCondition(battle.sample(availableHazards))
	elif (chance <= 90):
		JS.setp(move, "drain", [3, 4])
	else:
		PSModGen9ssbScripts.changeSet(battle, target, JS.getp(PSModsGen9ssbRandomTeamsMod.ssbSets, "ausma-Fennekin"), true)
		battle.add(("c:|" + PSModGen9ssbScripts.getName("ausma") + "|oh shit i posted to the wrong account"))

static func _preptime_onTryMove_72(battle):
	battle.attrLastMove("[still]")

static func _preptime_onPrepareHit_73(battle, target = null, source = null):
	battle.add("-anim", source, "Tidy Up", source)

static func _yugiohreference_onTryMove_74(battle):
	battle.attrLastMove("[still]")

static func _yugiohreference_onPrepareHit_75(battle, target = null, source = null):
	battle.add("-anim", source, "Never-Ending Nightmare", target)

static func _yugiohreference_onHit_76(battle, target = null, source = null, move = null):
	JS.setp(move, "forceSwitch", true)

static func _buzzerstingercounter_onModifyPriority_77(battle, priority = null, pokemon = null, target = null):
	if not (target):
		return null
	var _t1 = battle.queue.willMove(target)
	var move = (null if JS.nullish(_t1) else JS.getp(_t1, "moveid"))
	if ((JS.truthy(move)) and (JS.seq(JS.index_of(target.moves, move), (target.moves.size() - 1)))):
		battle.debug("BSC priority boost")
		return (priority + 3)

static func _buzzerstingercounter_onAfterMoveSecondarySelf_78(battle, pokemon = null, target = null, move = null):
	if ((((not (target)) or (target.fainted))) or ((JS.to_num(target.hp) <= 0))):
		battle.boost({"atk": 2}, pokemon, pokemon, move)

static func _whatkind_onPrepareHit_79(battle):
	battle.attrLastMove("[anim] Nasty Plot")

static func _whatkind_onHit_80(battle, pokemon = null, qwerty = null, move = null):
	if ((JS.truthy(pokemon.item)) and (JS.getp(pokemon.getItem(), "isBerry"))):
		pokemon.eatItem(true)
	pokemon.lastItem = ""
	var berries = ["iapapa", "leppa", "lum", "maranga", "ganlon", "starf", "liechi", "enigma"]
	var item = battle.dex.items.get_((battle.sample(berries) + "berry"))
	pokemon.setItem(item, pokemon, move)
	battle.add("-item", pokemon, item, "[from] move: what kind")
	battle.heal(JS.div(pokemon.baseMaxhp, 4), pokemon)

static func _shatterandscatter_onTry_81(battle, source = null):
	if (JS.getp(source.species, "name") == "Sableye-Mega"):
		return null
	battle.hint("Only Sableye-Mega can use this move.")
	battle.attrLastMove("[still]")
	battle.add("-fail", source, "move: Shatter and Scatter")
	return JS.NULL

static func _shatterandscatter_onTryMove_82(battle):
	battle.attrLastMove("[still]")

static func _shatterandscatter_onPrepareHit_83(battle, pokemon = null):
	battle.add("-anim", pokemon, "Protect", pokemon)
	battle.add("-anim", pokemon, "Rock Polish", pokemon)
	var _t1 = (not not (JS.truthy(battle.queue.willAct())))
	return (battle.runEvent("StallMove", pokemon) if (_t1) else _t1)

static func _shatterandscatter_onHit_84(battle, pokemon = null):
	pokemon.addVolatile("stall")

static func _shatterandscatter_onStart_85(battle, target = null):
	battle.add("-singleturn", target, "Protect")

static func _shatterandscatter_onTryHit_86(battle, target = null, source = null, move = null):
	if battle.checkMoveBypassesProtect(move, source, target):
		return null
	if JS.getp(move, "smartTarget"):
		JS.setp(move, "smartTarget", false)
	else:
		battle.add("-activate", target, "move: Protect")
	var lockedmove = source.getVolatile("lockedmove")
	if JS.truthy(lockedmove):
		if JS.seq(JS.getp(JS.getp(source.volatiles, "lockedmove"), "duration"), 2):
			JS.del(source.volatiles, "lockedmove")
	var statDebuff = "spe"
	if (JS.getp(move, "category") == "Special"):
		statDebuff = "spa"
	if (JS.getp(move, "category") == "Physical"):
		statDebuff = "atk"
	var success = battle.boost({JS.key(statDebuff): -1}, source, target, battle.dex.getActiveMove("Shatter and Scatter"))
	if JS.truthy(success):
		target.formeChange("Sableye", battle.dex.getActiveMove("Shatter and Scatter"), true)
		target.canMegaEvo = "Sableye-Mega"
		target.switchFlag = "shatterandscatter"
	return battle.NOT_FAIL

static func _shatterandscatter_onHit_87(battle, target = null, source = null, move = null):
	if JS.getp(move, "isZOrMaxPowered"):
		var statDebuff = "spe"
		if (JS.getp(move, "category") == "Special"):
			statDebuff = "spa"
		if (JS.getp(move, "category") == "Physical"):
			statDebuff = "atk"
		var success = battle.boost({JS.key(statDebuff): -2}, source, target, battle.dex.getActiveMove("Shatter and Scatter"))
		if JS.truthy(success):
			target.formeChange("Sableye", battle.dex.getActiveMove("Shatter and Scatter"), true)
			target.canMegaEvo = "Sableye-Mega"
			target.switchFlag = "shatterandscatter"

static func _hackcheck_onTry_88(battle, source = null):
	if (JS.getp(source.species, "name") == "Cosmog"):
		return null
	battle.hint("Only Cosmog can use this move.")
	battle.attrLastMove("[still]")
	battle.add("-fail", source, "move: Hack Check")
	return JS.NULL

static func _hackcheck_onTryMove_89(battle):
	battle.attrLastMove("[still]")

static func _hackcheck_onHit_90(battle, target = null, source = null, move = null):
	if battle.randomChance(1, 5):
		PSModGen9ssbScripts.changeSet(battle, source, JS.getp(PSModsGen9ssbRandomTeamsMod.ssbSets, "Billo-Solgaleo"), true)
		source.addVolatile("trapped", source, move, "trapper")
		source.addVolatile("perishsong")
		battle.add("-start", source, "perish3", "[silent]")
		battle.boost({"atk": 1}, source, source, move)
		battle.add(("c:|" + PSModGen9ssbScripts.getName("Billo") + "|This is a streamer mon, you're banned from the room."))
	else:
		PSModGen9ssbScripts.changeSet(battle, source, JS.getp(PSModsGen9ssbRandomTeamsMod.ssbSets, "Billo-Lunala"), true)
		battle.add(("c:|" + PSModGen9ssbScripts.getName("Billo") + "|Everything checks out, remember to report any suspicious mons to staff!"))

static func _veto_onPrepareHit_91(battle, pokemon = null):
	var _t1 = (not not (JS.truthy(battle.queue.willAct())))
	return (battle.runEvent("StallMove", pokemon) if (_t1) else _t1)

static func _veto_onHit_92(battle, pokemon = null):
	pokemon.addVolatile("stall")

static func _veto_onStart_93(battle, target = null):
	battle.add("-singleturn", target, "move: Protect")

static func _veto_onTryHit_94(battle, target = null, source = null, move = null):
	if battle.checkMoveBypassesProtect(move, source, target):
		return null
	if JS.getp(move, "smartTarget"):
		JS.setp(move, "smartTarget", false)
	else:
		battle.add("-activate", target, "move: Protect")
	var lockedmove = source.getVolatile("lockedmove")
	if JS.truthy(lockedmove):
		if JS.seq(JS.getp(JS.getp(source.volatiles, "lockedmove"), "duration"), 2):
			JS.del(source.volatiles, "lockedmove")
	if not (JS.truthy(JS.getp(source.volatiles, "disable"))):
		source.addVolatile("disable", JS.getp(battle.effectState, "target"))
	return battle.NOT_FAIL

static func _veto_onHit_95(battle, target = null, source = null, move = null):
	if ((JS.getp(move, "isZOrMaxPowered")) and (not (JS.truthy(JS.getp(source.volatiles, "disable"))))):
		source.addVolatile("disable", JS.getp(battle.effectState, "target"))

static func _geyserblast_onPrepareHit_96(battle):
	battle.attrLastMove("[anim] Steam Eruption")

static func _geyserblast_onEffectiveness_97(battle, typeMod = null, target = null, type = null, move = null):
	return (typeMod + battle.dex.getEffectiveness("Fire", type))

static func _bakersdouzeoff_onPrepareHit_98(battle, pokemon = null):
	battle.attrLastMove("[anim] Teleport")
	if JS.seq(pokemon.status, "slp"):
		pokemon.cureStatus()

static func _bakersdouzeoff_onTry_99(battle, source = null, target = null, move = null):
	if ((((JS.truthy(JS.getp(source.volatiles, "substitute"))) or ((JS.to_num(source.hp) <= JS.div(source.maxhp, 4))))) or (JS.seq(source.maxhp, 1))):
		JS.del(move, "volatileStatus")

static func _bakersdouzeoff_onHit_100(battle, target = null, source = null, move = null):
	if JS.getp(move, "volatileStatus"):
		battle.directDamage(JS.div(target.maxhp, 4))

static func _bakersdouzeoff_onAfterMoveSecondarySelf_101(battle, source = null):
	if JS.truthy(battle.canSwitch(source.side)):
		battle.actions.useMove("batonpass", source)
		source.skipPursuit = false

static func _rolesystem_onTry_102(battle, source = null):
	if (JS.getp(source.species, "baseSpecies") == "Dunsparce"):
		return null
	battle.attrLastMove("[still]")
	battle.add("-fail", source, "move: Role System")
	battle.hint("Only a Pokemon whose form is Dunsparce can use this move.")
	return JS.NULL

static func _rolesystem_onTryMove_103(battle):
	battle.attrLastMove("[still]")

static func _rolesystem_onPrepareHit_104(battle, target = null, source = null):
	battle.add("-anim", source, "Haze", target)

static func _rolesystem_onHit_105(battle, target = null, source = null, move = null):
	if battle.randomChance(1, 256):
		battle.add("-activate", target, "move: Celebrate")
	else:
		target.clearBoosts()
		battle.add("-clearboost", target)
		target.addVolatile("protect")
		var set_ = battle.random(4)
		var newMoves = []
		var role = ""
		var _sw1 = set_
		if JS.seq(_sw1, 0):
			JS.push(newMoves, ["hyperdrill", "combattorque", "extremespeed"])
			role = "Fast Attacker"
			battle.boost({"atk": 2, "spe": 4})
		elif JS.seq(_sw1, 1):
			JS.push(newMoves, ["coil", "bodyslam", "healorder"])
			role = "Bulky Setup"
			battle.boost({"atk": 1, "def": 1, "spd": 2})
		elif JS.seq(_sw1, 2):
			var varMoves = ["Ceaseless Edge", "Stone Axe", "Mortal Spin", "G-Max Steelsurge"]
			var move1 = battle.sample(varMoves)
			var _f2 = func(i = null):
				return (not JS.seq(i, move1))
			var move2 = battle.sample(JS.filter(varMoves, _f2))
			JS.push(newMoves, ["healorder", move1, move2])
			role = "Bulky Support"
			battle.boost({"def": 2, "spd": 2})
		elif JS.seq(_sw1, 3):
			JS.push(newMoves, ["bloodmoon", "bloodmoon", "bloodmoon"])
			role = "Wallbreaker"
			battle.boost({"spa": 6})
		battle.add("-message", ("Cake takes up the role of " + role + "!"))
		var i_2 = 0
		while (i_2 < 3):
			var replacement = battle.dex.moves.get_(JS.getp(newMoves, i_2))
			var replacementMove = {"move": JS.getp(replacement, "name"), "id": JS.getp(replacement, "id"), "pp": JS.getp(replacement, "pp"), "maxpp": JS.getp(replacement, "pp"), "target": JS.getp(replacement, "target"), "disabled": false, "used": false}
			JS.setp(source.moveSlots, i_2, replacementMove)
			JS.setp(source.baseMoveSlots, i_2, replacementMove)
			i_2 = i_2 + 1

static func _goodvibesonly_onTryMove_106(battle):
	battle.attrLastMove("[still]")

static func _goodvibesonly_onPrepareHit_107(battle, target = null, source = null):
	battle.add("-anim", source, "Aqua Step", target)

static func _testinginproduction_onPrepareHit_108(battle):
	battle.attrLastMove("[anim] Curse")

static func _testinginproduction_onHit_109(battle, pokemon = null):
	battle.add(("c:|" + PSModGen9ssbScripts.getName(((pokemon.illusion if (pokemon.illusion) else pokemon)).name) + "|Please don't break..."))
	var stats = []
	var boost = {}
	var statPlus = null
	for _k1 in JS.keys(pokemon.boosts):
		statPlus = _k1
		if (((statPlus == "accuracy")) or ((statPlus == "evasion"))):
			continue
		if (JS.to_num(JS.getp(pokemon.boosts, statPlus)) < 6):
			stats.append(statPlus)
	var randomStat = (battle.sample(stats) if JS.truthy(stats.size()) else null)
	if randomStat:
		JS.setp(boost, randomStat, 2)
	stats = []
	var statMinus = null
	for _k2 in JS.keys(pokemon.boosts):
		statMinus = _k2
		if (((statMinus == "accuracy")) or ((statMinus == "evasion"))):
			continue
		if (JS.to_num(JS.getp(pokemon.boosts, statMinus)) > -6):
			stats.append(statMinus)
	randomStat = (battle.sample(stats) if JS.truthy(stats.size()) else null)
	if randomStat:
		if JS.truthy(JS.getp(boost, randomStat)):
			JS.setp(boost, randomStat, 0)
			battle.add(("c:|" + PSModGen9ssbScripts.getName(((pokemon.illusion if (pokemon.illusion) else pokemon)).name) + "|Well. Guess that broke. Time to roll back."))
			return null
		else:
			JS.setp(boost, randomStat, -2)
	battle.boost(boost, pokemon, pokemon)

static func _testinginproduction_onAfterMove_110(battle, pokemon = null):
	if battle.randomChance(1, 10):
		battle.add(("c:|" + PSModGen9ssbScripts.getName(((pokemon.illusion if (pokemon.illusion) else pokemon)).name) + "|Ouch! That crash is really getting on my nerves..."))
		battle.damage(JS.div(pokemon.baseMaxhp, 10))
		if (JS.to_num(pokemon.hp) <= 0):
			return null
	if battle.randomChance(1, 20):
		var status = battle.sample(["frz", "brn", "psn", "par"])
		var statusText = status
		if (status == "frz"):
			statusText = "froze"
		elif (status == "brn"):
			statusText = "burned"
		elif (status == "par"):
			statusText = "paralyzed"
		elif (status == "psn"):
			statusText = "poisoned"
		battle.add(("c:|" + PSModGen9ssbScripts.getName(((pokemon.illusion if (pokemon.illusion) else pokemon)).name) + "|Darn. A bug " + statusText + " me. Guess I should have tested this first."))
		pokemon.setStatus(status)

static func _outage_onTryMove_111(battle):
	battle.attrLastMove("[still]")

static func _outage_onPrepareHit_112(battle, target = null, source = null):
	battle.add("-anim", source, "Dark Pulse", target)

static func _outage_onHit_113(battle, target = null):
	target.clearBoosts()
	battle.add("-clearboost", target)

static func _detodaslasflores_onTryMove_114(battle):
	battle.attrLastMove("[still]")

static func _detodaslasflores_onPrepareHit_115(battle, target = null, source = null):
	battle.field.setTerrain("grassyterrain")
	battle.add("-anim", source, "High Jump Kick", target)

static func _detodaslasflores_onMoveFail_116(battle, target = null, source = null, move = null):
	battle.damage(JS.div(source.baseMaxhp, 2), source, source, battle.dex.conditions.get_("High Jump Kick"))

static func _antidote_onTryMove_117(battle):
	battle.attrLastMove("[still]")

static func _antidote_onPrepareHit_118(battle, pokemon = null):
	battle.add("-anim", pokemon, "Recover", pokemon)
	battle.add("-anim", pokemon, "Magnet Rise", pokemon)

static func _antidote_onTry_119(battle, source = null, target = null, move = null):
	if ((JS.truthy(JS.getp(target.volatiles, "smackdown"))) or (JS.truthy(JS.getp(target.volatiles, "ingrain")))):
		return false
	if battle.field.getPseudoWeather("Gravity"):
		battle.add("cant", source, "move: Gravity", move)
		return JS.NULL

static func _antidote_onHit_120(battle, target = null, source = null, move = null):
	var success = (not not (JS.truthy(battle.heal(battle.modify(source.maxhp, 0.25)))))
	var _t1 = source.addVolatile("magnetrise", source, move)
	return (_t1 if JS.truthy(_t1) else success)

static func _summonmonsterviiifiendishmonstrouspiplupedecolossal_basePowerCallback_121(battle, pokemon = null, target = null, move = null):
	if JS.seq(JS.getp(move, "hit"), 1):
		return 60
	if JS.seq(JS.getp(move, "hit"), 2):
		return 0
	return 22

static func _summonmonsterviiifiendishmonstrouspiplupedecolossal_onTryMove_122(battle):
	battle.attrLastMove("[still]")

static func _summonmonsterviiifiendishmonstrouspiplupedecolossal_onPrepareHit_123(battle, target = null, source = null):
	battle.add("-anim", source, "Crunch", target)
	battle.add("-anim", source, "Fury Swipes", target)

static func _summonmonsterviiifiendishmonstrouspiplupedecolossal_onAccuracy_124(battle, accuracy = null, target = null, source = null, move = null):
	if (JS.to_num(JS.getp(move, "hit")) <= 2):
		return 100
	return 90

static func _summonmonsterviiifiendishmonstrouspiplupedecolossal_onHit_125(battle, target = null, source = null, move = null):
	if (not JS.seq(JS.getp(move, "hit"), 1)):
		return null
	target.addVolatile("flinch", source, move)

static func _summonmonsterviiifiendishmonstrouspiplupedecolossal_onHit_126(battle, target = null, source = null, move = null):
	if (not JS.seq(JS.getp(move, "hit"), 2)):
		return null
	target.trySetStatus("tox", source, move)

static func _summonmonsterviiifiendishmonstrouspiplupedecolossal_onAfterMove_127(battle, source = null, target = null, move = null):
	battle.add(("c:|" + PSModGen9ssbScripts.getName(((source.illusion if (source.illusion) else source)).name) + "|There's no way this'll faint in one punch!"))

static func _giveaway_onTryMove_128(battle):
	battle.attrLastMove("[still]")

static func _giveaway_onPrepareHit_129(battle, target = null, source = null):
	battle.add("-anim", source, "Teleport", target)
	battle.add("-anim", source, "Baton Pass", target)

static func _giveaway_onHit_130(battle, target = null):
	battle.actions.useMove("batonpass", target)

static func _o_onTryMove_131(battle):
	battle.attrLastMove("[still]")

static func _o_onPrepareHit_132(battle, target = null, source = null):
	battle.add("-anim", source, "Malicious Moonsault", target)
	battle.add("-anim", source, "Blizzard", target)

static func _o_onModifyMove_133(battle, move = null, pokemon = null):
	if (pokemon.getStat("atk", false, true) > pokemon.getStat("spa", false, true)):
		JS.setp(move, "category", "Physical")

static func _o_onModifyType_134(battle, move = null, pokemon = null):
	var type = JS.getp(pokemon.getTypes(), 0)
	if (type == "Bird"):
		type = "???"
	if (type == "Stellar"):
		type = JS.getp(pokemon.getTypes(false, true), 0)
	JS.setp(move, "type", type)

static func _o_onEffectiveness_135(battle, typeMod = null, target = null, type = null):
	if JS.seq((null if JS.nullish(target) else target.name), "Kennedy"):
		return 1

static func _o_onHit_136(battle, target = null, source = null, move = null):
	if ((source.illusion) or ((not (JS.getp(source.baseSpecies, "baseSpecies") == "Avalugg")))):
		return null
	if JS.truthy(JS.getp(source.volatiles, "flipped")):
		source.removeVolatile("flipped")
		PSModGen9ssbScripts.changeSet(battle, source, JS.getp(PSModsGen9ssbRandomTeamsMod.ssbSets, "Clem"))
	else:
		source.addVolatile("flipped", source, move)
		PSModGen9ssbScripts.changeSet(battle, source, JS.getp(PSModsGen9ssbRandomTeamsMod.ssbSets, "Clem-Flipped"))

static func _stockholmsyndrome_onTryMove_137(battle):
	battle.attrLastMove("[still]")

static func _stockholmsyndrome_onPrepareHit_138(battle, target = null, source = null):
	battle.add("-anim", source, "Curse", target)
	battle.add("-anim", source, "Block", target)

static func _stockholmsyndrome_onHit_139(battle, target = null, source = null, move = null):
	var success = false
	if not (JS.truthy(JS.getp(target.volatiles, "curse"))):
		battle.directDamage(JS.div(source.maxhp, 2), source, source)
		target.addVolatile("curse")
		success = true
	var _t1 = target.addVolatile("trapped", source, move, "trapper")
	return (_t1 if JS.truthy(_t1) else success)

static func _windsofchange_onTryMove_140(battle):
	battle.attrLastMove("[still]")

static func _windsofchange_onPrepareHit_141(battle, target = null, source = null):
	battle.add("-anim", source, "Tailwind", target)
	battle.add("-anim", source, "U-turn", target)

static func _haxerswill_onTryMove_142(battle):
	battle.attrLastMove("[still]")

static func _haxerswill_onPrepareHit_143(battle, target = null, source = null):
	battle.add("-anim", source, "Clangorous Soul", source)
	battle.add("-anim", source, "Focus Energy", source)

static func _haxerswill_onHit_144(battle, pokemon = null):
	if battle.randomChance(7, 10):
		battle.boost({"spa": 1, "spe": 1})
		pokemon.addVolatile("focusenergy")
	else:
		pokemon.clearBoosts()
		battle.add("-clearboost", pokemon)

static func _monkeybeatup_onTryMove_145(battle):
	battle.attrLastMove("[still]")

static func _monkeybeatup_onPrepareHit_146(battle, target = null, source = null):
	battle.add("-anim", source, "Beat Up", target)
	battle.add("-anim", source, "Wood Hammer", target)

static func _monkeybeatup_onModifyPriority_147(battle, priority = null, source = null, target = null, move = null):
	if ((battle.field.isTerrain("grassyterrain")) and (source.isGrounded())):
		return (priority + 1)

static func _magicalfocus_onTryMove_148(battle, target = null, source = null, move = null):
	var _sw1 = JS.getp(move, "type")
	if JS.seq(_sw1, "Fire"):
		battle.attrLastMove("[anim] Flamethrower")
	elif JS.seq(_sw1, "Electric"):
		battle.attrLastMove("[anim] Thunderbolt")
	elif JS.seq(_sw1, "Ice"):
		battle.attrLastMove("[anim] Ice Beam")
	else:
		battle.attrLastMove("[anim] Hyper Beam")

static func _magicalfocus_onModifyType_149(battle, move = null):
	if JS.seq(JS.mod(battle.turn, 3), 1):
		JS.setp(move, "type", "Fire")
	elif JS.seq(JS.mod(battle.turn, 3), 2):
		JS.setp(move, "type", "Electric")
	else:
		JS.setp(move, "type", "Ice")

static func _magicalfocus_onDisableMove_150(battle, pokemon = null):
	if JS.seq(JS.getp(pokemon.species, "id"), "necrozmaultra"):
		pokemon.disableMove("magicalfocus")

static func _superegoinflation_onTryMove_151(battle):
	battle.attrLastMove("[still]")

static func _superegoinflation_onPrepareHit_152(battle, target = null, source = null):
	battle.add("-anim", source, "Follow Me", source)
	battle.add("-anim", target, "Swords Dance", target)
	battle.add("-anim", target, "Nasty Plot", target)

static func _superegoinflation_onHit_153(battle, target = null, source = null):
	battle.heal(JS.div(source.maxhp, 4), source)
	battle.boost({"atk": 2, "spa": 2})
	target.addVolatile("taunt")

static func _trivialpursuit_basePowerCallback_154(battle, pokemon = null, target = null, move = null):
	if ((target.beingCalledBack) or (JS.truthy(target.switchFlag))):
		battle.debug("Trivial Pursuit damage boost")
		return (JS.getp(move, "basePower") * 2)
	return JS.getp(move, "basePower")

static func _trivialpursuit_onPrepareHit_155(battle):
	battle.attrLastMove("[anim] Pursuit")

static func _trivialpursuit_beforeTurnCallback_156(battle, pokemon = null):
	pokemon.addVolatile("trivialpursuit", pokemon, battle.dex.getActiveMove("trivialpursuit"))

static func _trivialpursuit_onModifyMove_157(battle, move = null, source = null, target = null):
	if (((null if JS.nullish(target) else target.beingCalledBack)) or (JS.truthy((null if JS.nullish(target) else target.switchFlag)))):
		JS.setp(move, "accuracy", true)
		JS.setp(move, "tracksTarget", true)

static func _trivialpursuit_onFoeBeforeSwitchOut_158(battle, pokemon = null):
	var source = JS.getp(battle.effectState, "source")
	battle.debug("Trivial Pursuit start")
	if ((((((not (source.isAdjacent(pokemon))) or (not (JS.truthy(source.hp))))) or (((JS.truthy(JS.getp(source.volatiles, "encore"))) and ((not JS.seq(JS.getp(JS.getp(source.volatiles, "encore"), "move"), "trivialpursuit"))))))) or (not (battle.queue.cancelMove(source)))):
		return null
	if ((((source.canMegaEvo) or (source.canUltraBurst))) or (source.canTerastallize)):
		var _it1 = JS.iter(battle.queue.entries())
		var _i2 = 0
		while _i2 < _it1.size():
			var _t3 = _it1[_i2]
			var actionIndex = JS.getp(_t3, 0)
			var action = JS.getp(_t3, 1)
			_i2 += 1
			if JS.seq(JS.getp(action, "pokemon"), source):
				if (JS.getp(action, "choice") == "megaEvo"):
					battle.actions.runMegaEvo(source)
				elif (JS.getp(action, "choice") == "terastallize"):
					battle.actions.terastallize(source)
				else:
					continue
				JS.splice(battle.queue.list, actionIndex, 1, [])
				break
	pokemon.removeVolatile("destinybond")
	battle.actions.runMove("trivialpursuit", source, source.getLocOf(pokemon), {"sourceEffect": JS.getp(battle.effectState, "sourceEffect")})

static func _trivialpursuit_onDamage_159(battle, damage = null, target = null, source = null, effect = null):
	if (damage >= JS.to_num(target.hp)):
		return (target.hp - 1)

static func _emp_damageCallback_160(battle, pokemon = null, target = null):
	return JS.call_fn(battle.clampIntRange, battle, [JS.floor_(JS.div(target.getUndynamaxedHP(), 3)), 1])

static func _emp_onTryMove_161(battle):
	battle.attrLastMove("[still]")

static func _emp_onPrepareHit_162(battle, target = null, source = null):
	battle.add("-anim", source, "Boomburst", target)

static func _emp_onTryHit_163(battle, target = null, source = null, move = null):
	if JS.truthy((null if JS.nullish(target) else JS.getp(target.volatiles, "hacked"))):
		battle.attrLastMove("[still]")
		battle.add("-fail", source)
		return battle.NOT_FAIL

static func _emp_onHit_164(battle, target = null, source = null, move = null):
	if JS.truthy(JS.getp(source.m, "stealth")):
		JS.setp(source.m, "stealth", false)
		battle.add("-end", source, "stealth")
	target.addVolatile("hacked")

static func _snacktime_onTryMove_165(battle, attacker = null, defender = null, move = null):
	if JS.truthy(JS.getp(attacker.volatiles, "snack")):
		battle.add("-fail", attacker, "move: Snack Time")
		battle.attrLastMove("[still]")
		return JS.NULL
	if attacker.removeVolatile(JS.getp(move, "id")):
		battle.attrLastMove("[still]")
		battle.add("-anim", attacker, "Shell Smash", attacker)
		return null
	battle.attrLastMove("[still]")
	battle.add("-anim", attacker, "Geomancy", attacker)
	if not (JS.truthy(battle.runEvent("ChargeMove", attacker, defender, move))):
		return null
	attacker.addVolatile("twoturnmove", defender)
	return JS.NULL

static func _teaparty_onTryMove_166(battle):
	battle.attrLastMove("[still]")

static func _teaparty_onPrepareHit_167(battle, target = null, source = null):
	battle.add("-anim", source, "Milk Drink", source)

static func _teaparty_onHit_168(battle, pokemon = null):
	battle.heal(JS.div(pokemon.baseMaxhp, 2))
	pokemon.cureStatus()
	var newMove = ""
	var backupMove = ""
	if battle.randomChance(7, 8):
		pokemon.removeVolatile("beefed")
		pokemon.addVolatile("boiled")
		pokemon.setAbility("Speed Boost")
		newMove = "steameruption"
		backupMove = "bodypress"
		if ((not (pokemon.hasType("Water"))) and (pokemon.addType("Water"))):
			battle.add("-start", pokemon, "typeadd", "Water", "[from] move: Tea Party")
		battle.add(("c:|" + PSModGen9ssbScripts.getName(((pokemon.illusion if (pokemon.illusion) else pokemon)).name) + "|Just tea, thank you"))
	else:
		pokemon.removeVolatile("boiled")
		pokemon.addVolatile("beefed")
		pokemon.setAbility("Stamina")
		newMove = "bodypress"
		backupMove = "steameruption"
		if ((not (pokemon.hasType("Fighting"))) and (pokemon.addType("Fighting"))):
			battle.add("-start", pokemon, "typeadd", "Fighting", "[from] move: Tea Party")
		battle.add(("c:|" + PSModGen9ssbScripts.getName(((pokemon.illusion if (pokemon.illusion) else pokemon)).name) + "|BOVRIL TIME"))
	var teaIndex = JS.index_of(pokemon.moves, "teatime")
	var replacement = battle.dex.moves.get_(newMove)
	if (teaIndex < 0):
		if JS.includes(pokemon.moves, backupMove):
			teaIndex = JS.index_of(pokemon.moves, backupMove)
		else:
			return null
	var newMoveSlot = {"move": JS.getp(replacement, "name"), "id": JS.getp(replacement, "id"), "pp": JS.getp(replacement, "pp"), "maxpp": JS.getp(replacement, "pp"), "target": JS.getp(replacement, "target"), "disabled": false, "used": false}
	JS.setp(pokemon.moveSlots, teaIndex, newMoveSlot)

static func _sustainedwinds_onPrepareHit_169(battle):
	battle.attrLastMove("[anim] Bleakwind Storm")

static func _insertboarpunhere_onTryMove_170(battle):
	battle.attrLastMove("[still]")

static func _insertboarpunhere_onPrepareHit_171(battle, target = null, source = null):
	battle.add("-anim", source, "Collision Course", target)
	battle.add("-anim", source, "U-turn", target)

static func _solidarity_onTryMove_172(battle):
	battle.attrLastMove("[still]")

static func _solidarity_onPrepareHit_173(battle, target = null, source = null):
	battle.add("-anim", source, "Substitute")
	battle.add("-anim", source, "Leech Seed", target)

static func _solidarity_onHit_174(battle, target = null, source = null):
	if ((target.hasType("Grass")) or (target.isProtected())):
		return JS.NULL
	target.addVolatile("leechseed", source)

static func _solidarity_onHit_175(battle, target = null, source = null):
	if JS.truthy(JS.getp(source.volatiles, "substitute")):
		return null
	if (((JS.to_num(source.hp) <= JS.div(source.maxhp, 6))) or (JS.seq(source.maxhp, 1))):
		battle.add("-fail", source, "move: Substitute", "[weak]")
	else:
		source.addVolatile("substitute")
		battle.directDamage(JS.div(source.maxhp, 6))

static func _riggeddice_onTryMove_176(battle):
	battle.attrLastMove("[still]")

static func _riggeddice_onPrepareHit_177(battle, target = null, source = null):
	battle.add("-anim", source, "Smart Strike", source)

static func _riggeddice_onHit_178(battle, target = null, source = null):
	var success = false
	var i = null
	for _k1 in JS.keys(target.boosts):
		i = _k1
		if JS.seq(JS.getp(target.boosts, i), 0):
			continue
		JS.setp(target.boosts, i, (-JS.to_num(JS.getp(target.boosts, i))))
		success = true
	if success:
		battle.add("-invertboost", target, "[from] move: Rigged Dice")
	else:
		target.addVolatile("taunt", source)

static func _cringedadjoke_onTryMove_179(battle):
	battle.attrLastMove("[still]")

static func _cringedadjoke_onPrepareHit_180(battle, target = null, source = null):
	battle.add("-anim", source, "Dizzy Punch", target)
	battle.add("-anim", source, "Bulk Up", source)

static func _puffyspikydestruction_onTry_181(battle, source = null):
	if (JS.to_num(source.activeMoveActions) > 1):
		battle.hint("Puffy Spiky Destruction only works on your first turn out.")
		return false

static func _puffyspikydestruction_onTryMove_182(battle):
	battle.attrLastMove("[still]")

static func _puffyspikydestruction_onPrepareHit_183(battle, target = null, source = null):
	battle.add("-anim", source, "Quiver Dance", source)
	battle.add("-anim", source, "Spiky Shield", source)
	battle.add("-anim", source, "Toxic Spikes", target)

static func _puffyspikydestruction_onHit_184(battle, target = null, source = null, move = null):
	var _f1 = func(type = null):
		return (not (type == "Poison"))
	source.setType(JS.filter(source.getTypes(true), _f1))
	battle.add("-start", source, "typechange", JS.join(source.getTypes(), "/"), "[from] move: Puffy Spiky Destruction")
	var foeSide = source.side.foe
	if ((not (JS.truthy(JS.getp(foeSide.sideConditions, "toxicspikes")))) or ((JS.to_num(JS.getp(JS.getp(foeSide.sideConditions, "toxicspikes"), "layers")) < 2))):
		foeSide.addSideCondition("toxicspikes", source, move)

static func _flatoutfalling_onTryMove_185(battle):
	battle.attrLastMove("[still]")

static func _flatoutfalling_onPrepareHit_186(battle, target = null, source = null):
	battle.add("-anim", source, "Head Smash", target)
	battle.add("-anim", source, "Gravity", target)

static func _flatoutfalling_onHit_187(battle, source = null):
	battle.field.addPseudoWeather("gravity", source)

static func _wigglingstrike_onTryMove_188(battle):
	battle.attrLastMove("[still]")

static func _wigglingstrike_onPrepareHit_189(battle, target = null, source = null):
	battle.add("-anim", source, "Water Pulse", target)
	battle.add("-anim", target, "Aqua Ring", target)

static func _wigglingstrike_onHit_190(battle, source = null):
	var _it1 = source.side.foeSidesWithConditions()
	var _i2 = 0
	while _i2 < _it1.size():
		var side = _it1[_i2]
		_i2 += 1
		side.addSideCondition("spikes")

static func _hastyrevolution_onTryMove_191(battle):
	battle.attrLastMove("[still]")

static func _hastyrevolution_onPrepareHit_192(battle, target = null, source = null):
	battle.add("-anim", source, "Pain Split", target)
	var _t1 = (not not (JS.truthy(battle.queue.willAct())))
	return (battle.runEvent("StallMove", source) if (_t1) else _t1)

static func _hastyrevolution_onHit_193(battle, target = null, source = null, move = null):
	source.addVolatile("stall")
	target.clearBoosts()
	battle.add("-clearboost", target)
	var i = null
	for _k1 in JS.keys(source.boosts):
		i = _k1
		if (JS.to_num(JS.getp(source.boosts, i)) < 0):
			JS.setp(target.boosts, i, JS.getp(target.boosts, i) + JS.getp(source.boosts, i))
			battle.add("-setboost", target, i, JS.getp(target.boosts, i), "[silent]")
			JS.setp(source.boosts, i, (-JS.to_num(JS.getp(source.boosts, i))))
			battle.add("-setboost", source, i, JS.getp(source.boosts, i), "[silent]")
	battle.add("-message", (target.name + " received " + source.name + "'s negative stat boosts!'"))
	battle.add("-message", (source.name + " inverted their negative stat boosts!"))

static func _augurofebrietas_onPrepareHit_194(battle):
	battle.attrLastMove("[anim] Spirit Shackle")

static func _augurofebrietas_onAfterHit_195(battle, target = null, source = null, move = null):
	battle.add(("c:|" + PSModGen9ssbScripts.getName(((source.illusion if (source.illusion) else source)).name) + "|as you once did for the vacuous Rom,"))

static func _scapegoat_onTryHit_196(battle, source = null):
	if not (JS.truthy(battle.canSwitch(source.side))):
		battle.attrLastMove("[still]")
		battle.add("-fail", source)
		return battle.NOT_FAIL

static func _scapegoat_onTryMove_197(battle):
	battle.attrLastMove("[still]")

static func _scapegoat_onPrepareHit_198(battle, target = null, source = null):
	battle.add("-anim", source, "Swords Dance", source)

static func _scapegoat_onHit_199(battle, target = null, source = null):
	battle.add(("c:|" + PSModGen9ssbScripts.getName(((source.illusion if (source.illusion) else source)).name) + "|Ok I have a stupid idea, just hear me out"))
	battle.add("message", "A sacrifice is needed.")

static func _reprogram_onTryMove_200(battle):
	battle.attrLastMove("[still]")

static func _reprogram_onPrepareHit_201(battle, target = null, source = null):
	battle.add("-anim", source, "Calm Mind", source)
	battle.add("-anim", source, "Geomancy", target)

static func _reprogram_onHit_202(battle, target = null, source = null, move = null):
	var success = false
	if battle.field.setWeather("raindance", source, move):
		battle.add("-message", "HoeenHero made the environment easier to work with!")
		success = true
	if JS.truthy(source.addVolatile("lockon", target)):
		battle.add("-message", "HoeenHero double checked their work and fixed any errors!")
		battle.add("-activate", source, "move: Lock-On", ("[of] " + JS.string(target)))
		success = true
	if success:
		battle.add("-message", "HoeenHero reprograms the battle to be more beneficial to them!")

static func _wonderwing_onTryMove_203(battle):
	battle.attrLastMove("[still]")

static func _wonderwing_onPrepareHit_204(battle, target = null, source = null):
	battle.add("-anim", source, "Electric Terrain", source)
	battle.add("-anim", source, "Giga Impact", target)

static func _wonderwing_onStart_205(battle, pokemon = null):
	battle.add("-start", pokemon, "Wonder Wing")

static func _wonderwing_onRestart_206(battle, target = null, source = null, sourceEffect = null):
	target.removeVolatile("wonderwing")

static func _wonderwing_onDamage_207(battle, damage = null, target = null, source = null, effect = null):
	if (JS.to_num(JS.getp(battle.effectState, "duration")) < 2):
		return null
	battle.add("-activate", source, "move: Wonder Wing")
	return false

static func _wonderwing_onModifyPriority_208(battle, relayVar = null, source = null, target = null, move = null):
	return -1

static func _wonderwing_onEnd_209(battle, pokemon = null):
	battle.add("-end", pokemon, "Wonder Wing", "[silent]")

static func _hydrostatics_onModifyMove_210(battle, move = null, source = null, target = null):
	if source.terastallized:
		JS.setp(move, "type", "Water")

static func _hydrostatics_onTryMove_211(battle):
	battle.attrLastMove("[still]")

static func _hydrostatics_onPrepareHit_212(battle, target = null, source = null):
	if not (source.terastallized):
		battle.add("-anim", source, "Charge Beam", source)
	else:
		battle.add("-anim", source, "Water Pulse", target)

static func _hydrostatics_onEffectiveness_213(battle, typeMod = null, target = null, type = null, move = null):
	if (JS.getp(move, "type") == "Electric"):
		return (typeMod + battle.dex.getEffectiveness("Water", type))
	elif (((type == "Water")) and ((JS.getp(move, "type") == "Water"))):
		return 1

static func _hydrostatics_onHit_214(battle, target = null, source = null, move = null):
	if not (source.terastallized):
		if battle.randomChance(70, 100):
			battle.boost({"spa": 1}, source)
		if battle.randomChance(50, 100):
			if target.isActive:
				target.trySetStatus("par", source, battle.effect)
	else:
		if battle.randomChance(80, 100):
			battle.boost({"spa": 1}, source)
		if battle.randomChance(60, 100):
			if (((not (JS.join(target.getTypes()) == "Water"))) and (target.setType("Water"))):
				battle.add("-start", target, "typechange", "Water")

static func _102040_basePowerCallback_215(battle, pokemon = null, target = null, move = null):
	return JS.getp([10, 20, 40], (JS.getp(move, "hit") - 1))

static func _102040_onTryHit_216(battle, target = null, source = null, move = null):
	if JS.seq(JS.getp(move, "hit"), 3):
		JS.setp(move, "willCrit", true)

static func _102040_onPrepareHit_217(battle):
	battle.attrLastMove("[anim] Triple Kick")

static func _jirachibanhammer_onPrepareHit_218(battle):
	battle.attrLastMove("[anim] Gigaton Hammer")

static func _jirachibanhammer_onHit_219(battle, target = null, source = null, move = null):
	if source.isActive:
		target.addVolatile("trapped", source, move, "trapper")

static func _bibbidibobbidirands_onPrepareHit_220(battle, target = null, source = null):
	battle.attrLastMove("[anim] Doom Desire")

static func _bibbidibobbidirands_onHit_221(battle, target = null, source = null):
	var formats = ["gen9randombattle", "gen9hackmonscup", "gen9challengecup1v1"]
	var randFormat = battle.sample(formats)
	var msg = null
	var _sw1 = randFormat
	if JS.seq(_sw1, "gen9randombattle"):
		msg = "Ta-dah! You are now blessed with a set from the most popular format on the sim, hope you like it! n.n"
	elif JS.seq(_sw1, "gen9hackmonscup"):
		msg = "Hackmons Cup is like Rands but scrambled eggs, cheese and pasta. I'm sure you'll love it too n.n"
	elif JS.seq(_sw1, "gen9challengecup1v1"):
		msg = "The only difference between a Challenge Cup Pokémon and my in-game one is that the former actually surpassed lvl. 60, enjoy n.n"
	var team = []
	var unModdedDex = battle.dex.mod("gen9")
	var depth = 0
	while not (JS.truthy(team.size())):
		team = PSTeamsMod.Teams.generate(randFormat, {"name": target.side.name})
		if (depth >= 50):
			break
		var _f2 = func(p = null):
			var baseSpecies = unModdedDex.species.get_(JS.getp(p, "species"))
			var curSpecies = battle.dex.species.get_(JS.getp(p, "species"))
			if (not JS.seq(JS.join(JS.values(JS.getp(baseSpecies, "baseStats"))), JS.join(JS.values(JS.getp(curSpecies, "baseStats"))))):
				return false
			if (not JS.seq(JS.join(JS.values(JS.getp(baseSpecies, "abilities"))), JS.join(JS.values(JS.getp(curSpecies, "abilities"))))):
				return false
			if (not JS.seq(JS.join(JS.getp(baseSpecies, "types")), JS.join(JS.getp(curSpecies, "types")))):
				return false
			return true
		team = JS.filter(team, _f2)
		depth = depth + 1
	battle.addMove("-anim", target, "Wish", target)
	target.clearBoosts()
	battle.add("-clearboost", target)
	PSModGen9ssbScripts.changeSet(battle, target, JS.getp(team, 0), true)
	battle.add(("c:|" + PSModGen9ssbScripts.getName(((source.illusion if (source.illusion) else source)).name) + "|" + msg))

static func _simplegameplan_onPrepareHit_222(battle, target = null, source = null):
	battle.attrLastMove("[anim] High Jump Kick")

static func _snowysamba_onTryMove_223(battle):
	battle.attrLastMove("[still]")

static func _snowysamba_onPrepareHit_224(battle, target = null, source = null):
	battle.add("-anim", source, "Agility", target)
	battle.add("-anim", source, "Snowscape", target)

static func _knotweak_onTryMove_225(battle):
	battle.attrLastMove("[still]")

static func _knotweak_onPrepareHit_226(battle, target = null, source = null):
	battle.add("-anim", source, "Focus Punch", target)

static func _salvagedsacrifice_damageCallback_227(battle, pokemon = null):
	battle.add("-anim", pokemon, "Roost", pokemon)
	battle.heal(battle.modify(pokemon.maxhp, 0.25), pokemon, pokemon, battle.dex.getActiveMove("Salvaged Sacrifice"))
	var damage = pokemon.hp
	battle.add("-anim", pokemon, "Final Gambit", battle.activeTarget)
	pokemon.faint()
	return damage

static func _salvagedsacrifice_onTryMove_228(battle):
	battle.attrLastMove("[still]")

static func _ac_onTryMove_229(battle):
	battle.attrLastMove("[still]")

static func _ac_onPrepareHit_230(battle, target = null, source = null):
	battle.add("-anim", source, "Fling", target)

static func _ac_onHit_231(battle, target = null, source = null, move = null):
	var success = false
	while not (success):
		var effect = battle.random(100)
		if (effect < 10):
			if target.trySetStatus("psn", target):
				success = true
		elif (effect < 20):
			if target.trySetStatus("par", target):
				success = true
		elif (effect < 30):
			if target.trySetStatus("par", target):
				success = true
		elif (effect < 33):
			if target.trySetStatus("slp", target):
				success = true
		elif (effect < 35):
			if target.trySetStatus("frz", target):
				success = true
		elif (effect < 40):
			if not (JS.truthy(JS.getp(target.volatiles, "confusion"))):
				target.addVolatile("confusion", source)
				success = true
		elif (effect < 45):
			if not (JS.truthy(JS.getp(target.volatiles, "attract"))):
				target.addVolatile("attract", source)
				success = true
		elif (effect < 50):
			if not (JS.truthy(JS.getp(target.volatiles, "taunt"))):
				target.addVolatile("taunt", source)
				success = true
		elif (effect < 55):
			if ((JS.truthy(target.lastMove)) and (not (JS.truthy(JS.getp(target.volatiles, "encore"))))):
				target.addVolatile("encore", source)
				success = true
		elif (effect < 60):
			if not (JS.truthy(JS.getp(target.volatiles, "torment"))):
				target.addVolatile("torment", source)
				success = true
		elif (effect < 65):
			if not (JS.truthy(JS.getp(target.volatiles, "healblock"))):
				target.addVolatile("healblock", source)
				success = true
		elif (effect < 70):
			if target.side.addSideCondition("stealthrock"):
				success = true
		elif (effect < 75):
			if target.side.addSideCondition("stickyweb"):
				success = true
		elif (effect < 80):
			if target.side.addSideCondition("spikes"):
				success = true
		elif (effect < 85):
			if target.side.addSideCondition("toxicspikes"):
				success = true
		elif (effect < 90):
			var sideConditions = ["spikes", "toxicspikes", "stealthrock", "stickyweb", "gmaxsteelsurge"]
			var _it1 = sideConditions
			var _i2 = 0
			while _i2 < _it1.size():
				var condition = _it1[_i2]
				_i2 += 1
				if source.side.removeSideCondition(condition):
					success = true
					battle.add("-sideend", source.side, JS.getp(battle.dex.conditions.get_(condition), "name"), "[from] move: , (ac)", ("[of] " + JS.string(source)))
		elif (effect < 95):
			var bestStat = target.getBestStat(true, true)
			battle.boost({JS.key(bestStat): -2}, target)
			success = true
		else:
			if JS.truthy(battle.canSwitch(source.side)):
				battle.actions.useMove("teleport", source)
				success = true

static func _stonefaced_onPrepareHit_232(battle, target = null, source = null):
	battle.attrLastMove("[anim] Scary Face")
	battle.attrLastMove("[anim] Stone Axe")

static func _hattrick_onTryMove_233(battle):
	battle.attrLastMove("[still]")

static func _hattrick_onPrepareHit_234(battle, target = null, source = null):
	battle.add("-anim", source, "Focus Energy", source)
	battle.add("-anim", source, "High Jump Kick", target)
	battle.add("-anim", target, "Boomburst", source)
	battle.add("-anim", source, "Aqua Step", target)
	battle.add("-anim", source, "Aqua Step", target)

static func _hattrick_onTryHit_235(battle, target = null, source = null, move = null):
	if JS.seq(JS.getp(move, "hit"), 3):
		JS.setp(move, "willCrit", true)

static func _anfieldatmosphere_durationCallback_236(battle, source = null, effect = null):
	if (null if JS.nullish(source) else source.hasAbility("persistent")):
		battle.add("-activate", source, "ability: Persistent", "[move] Anfield Atmosphere")
		return 8
	return 6

static func _anfieldatmosphere_onUpdate_237(battle, pokemon = null):
	if JS.truthy(JS.getp(pokemon.volatiles, "confusion")):
		pokemon.removeVolatile("confusion")

static func _anfieldatmosphere_onFieldStart_238(battle, target = null, source = null):
	if (null if JS.nullish(source) else source.hasAbility("persistent")):
		battle.add("-fieldstart", "move: Anfield Atmosphere", ("[of] " + JS.string(source)), "[persistent]")
	else:
		battle.add("-fieldstart", "move: Anfield Atmosphere", ("[of] " + JS.string(source)))
	var _it1 = battle.getAllActive()
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		if JS.truthy(JS.getp(pokemon.volatiles, "confusion")):
			pokemon.removeVolatile("confusion")

static func _anfieldatmosphere_onFieldRestart_239(battle, target = null, source = null):
	battle.field.removePseudoWeather("anfieldatmosphere")

static func _anfieldatmosphere_onAnySetWeather_240(battle, target = null, source = null, weather = null):
	return false

static func _anfieldatmosphere_onSetStatus_241(battle, status = null, target = null, source = null, effect = null):
	if JS.seq(JS.getp(effect, "id"), "anfieldatmosphere"):
		return null
	if ((JS.seq(JS.getp(status, "id"), "slp")) and (not (JS.truthy(target.isSemiInvulnerable())))):
		battle.add("-activate", target, "move: Anfield Atmosphere")
		return false
	var _it1 = battle.getAllActive()
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		if ((not (JS.truthy(pokemon.hp))) or (pokemon.fainted)):
			continue
		pokemon.trySetStatus(status, source, battle.effect)

static func _anfieldatmosphere_onTryAddVolatile_242(battle, status = null, target = null):
	if JS.truthy(target.isSemiInvulnerable()):
		return null
	if ((JS.seq(JS.getp(status, "id"), "yawn")) or (JS.seq(JS.getp(status, "id"), "confusion"))):
		battle.add("-activate", target, "move: Anfield Atmosphere")
		return JS.NULL

static func _anfieldatmosphere_onDamage_243(battle, damage = null, target = null, source = null, effect = null):
	if ((JS.truthy(effect)) and (JS.includes(["stealthrock", "spikes", "gmaxsteelsurge"], JS.getp(effect, "id")))):
		return JS.div(damage, 2)

static func _anfieldatmosphere_onFieldEnd_244(battle):
	battle.add("-fieldend", "move: Anfield Atmosphere")

static func _protectoroftheskies_onTryMove_245(battle, source = null, target = null, move = null):
	battle.attrLastMove("[still]")

static func _protectoroftheskies_onPrepareHit_246(battle, target = null, source = null, move = null):
	var _it1 = battle.getAllActive()
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		battle.add("-anim", source, "Whirlwind", pokemon)

static func _protectoroftheskies_onModifyPriority_247(battle, priority = null, source = null, target = null, move = null):
	var foe = JS.getp(source.foes(), 0)
	var _f1 = func(x = null):
		return (not JS.seq(x, 0))
	if ((foe) and (JS.some(JS.values(foe.boosts), _f1))):
		return (priority + 1)

static func _protectoroftheskies_onHitField_248(battle, target = null, source = null, move = null):
	var _it1 = battle.getAllActive()
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		if (((JS.to_num(pokemon.hp) <= 0)) or (pokemon.fainted)):
			continue
		pokemon.forceSwitchFlag = true

static func _platinumrecord_onTryMove_249(battle):
	battle.attrLastMove("[still]")

static func _platinumrecord_onPrepareHit_250(battle, target = null, source = null):
	battle.add("-anim", source, "Sing", target)
	battle.add("-anim", source, "Iron Defense", target)

static func _platinumrecord_onHit_251(battle, target = null, source = null, move = null):
	battle.heal(JS.div(source.maxhp, 2), source, source, move)
	var _it1 = source.moveSlots
	var _i2 = 0
	while _i2 < _it1.size():
		var moveSlot = _it1[_i2]
		_i2 += 1
		if JS.seq(JS.getp(moveSlot, "id"), JS.getp(move, "id")):
			continue
		if (JS.to_num(JS.getp(moveSlot, "pp")) < JS.to_num(JS.getp(moveSlot, "maxpp"))):
			JS.setp(moveSlot, "pp", JS.getp(moveSlot, "pp") + battle.sample([1, 2, 3]))

static func _madmanifest_onHit_252(battle, target = null, source = null):
	var status = battle.sample(["psn", "par", "brn"])
	target.trySetStatus(status, source)
	battle.boost({"spe": 1}, source)

static func _madmanifest_onPrepareHit_253(battle, target = null, source = null):
	battle.attrLastMove("[anim] Dark Void")

static func _thebetterwatershuriken_onTryMove_254(battle):
	battle.attrLastMove("[still]")

static func _thebetterwatershuriken_onPrepareHit_255(battle, target = null, source = null):
	battle.add("-anim", source, "Water Shuriken", target)
	battle.add("-anim", source, "Electro Shot", target)

static func _hangten_onTryMove_256(battle):
	battle.attrLastMove("[still]")

static func _hangten_onPrepareHit_257(battle, target = null, source = null):
	battle.add("-anim", source, "Stoked Sparksurfer", target)
	battle.add("-anim", source, "Surf", target)

static func _hangten_onHit_258(battle):
	battle.field.setTerrain("electricterrain")

static func _attackofopportunity_basePowerCallback_259(battle, pokemon = null, target = null, move = null):
	if ((target.beingCalledBack) or (JS.truthy(target.switchFlag))):
		battle.debug("Attack of Opportunity damage boost")
		return (JS.getp(move, "basePower") * 1.5)
	return JS.getp(move, "basePower")

static func _attackofopportunity_onTryMove_260(battle):
	battle.attrLastMove("[still]")

static func _attackofopportunity_onPrepareHit_261(battle, target = null, source = null):
	battle.add("-anim", source, "Pursuit", target)
	battle.add("-anim", source, "Behemoth Blade", target)

static func _attackofopportunity_beforeTurnCallback_262(battle, pokemon = null):
	pokemon.addVolatile("attackofopportunity", pokemon, battle.dex.getActiveMove("attackofopportunity"))

static func _attackofopportunity_onModifyMove_263(battle, move = null, source = null, target = null):
	if (((null if JS.nullish(target) else target.beingCalledBack)) or (JS.truthy((null if JS.nullish(target) else target.switchFlag)))):
		JS.setp(move, "accuracy", true)
		JS.setp(move, "tracksTarget", true)
		var _f1 = func(s = null, t = null, m = null):
			if ((((not (t)) or (t.fainted))) or ((JS.to_num(t.hp) <= 0))):
				battle.boost({"atk": 1}, s, s, m)
		JS.setp(move, "onAfterMoveSecondarySelf", _f1)

static func _attackofopportunity_onFoeBeforeSwitchOut_264(battle, pokemon = null):
	var source = JS.getp(battle.effectState, "source")
	battle.debug("Attack of Opportunity start")
	if ((((((not (source.isAdjacent(pokemon))) or (not (JS.truthy(source.hp))))) or (((JS.truthy(JS.getp(source.volatiles, "encore"))) and ((not JS.seq(JS.getp(JS.getp(source.volatiles, "encore"), "move"), "attackofopportunity"))))))) or (not (battle.queue.cancelMove(source)))):
		return null
	if ((((source.canMegaEvo) or (source.canUltraBurst))) or (source.canTerastallize)):
		var _it1 = JS.iter(battle.queue.entries())
		var _i2 = 0
		while _i2 < _it1.size():
			var _t3 = _it1[_i2]
			var actionIndex = JS.getp(_t3, 0)
			var action = JS.getp(_t3, 1)
			_i2 += 1
			if JS.seq(JS.getp(action, "pokemon"), source):
				if (JS.getp(action, "choice") == "megaEvo"):
					battle.actions.runMegaEvo(source)
				elif (JS.getp(action, "choice") == "terastallize"):
					battle.actions.terastallize(source)
				else:
					continue
				JS.splice(battle.queue.list, actionIndex, 1, [])
				break
	pokemon.removeVolatile("destinybond")
	battle.actions.runMove("attackofopportunity", source, source.getLocOf(pokemon), {"sourceEffect": JS.getp(battle.effectState, "sourceEffect")})

static func _riseabove_onTryMove_265(battle):
	battle.attrLastMove("[still]")

static func _riseabove_onPrepareHit_266(battle, pokemon = null):
	battle.add("-anim", pokemon, "Magnet Rise", pokemon)
	battle.add("-anim", pokemon, "Quiver Dance", pokemon)

static func _riseabove_onTry_267(battle, source = null, target = null, move = null):
	if ((JS.truthy(JS.getp(target.volatiles, "smackdown"))) or (JS.truthy(JS.getp(target.volatiles, "ingrain")))):
		return false
	if battle.field.getPseudoWeather("Gravity"):
		battle.add("cant", source, "move: Gravity", move)
		return JS.NULL

static func _riseabove_onStart_268(battle, target = null):
	battle.add("-start", target, "Rise Above")

static func _riseabove_onImmunity_269(battle, type = null):
	if (type == "Ground"):
		return false

static func _riseabove_onResidual_270(battle, pokemon = null):
	battle.heal(JS.div(pokemon.baseMaxhp, 16))

static func _riseabove_onEnd_271(battle, target = null):
	battle.add("-end", target, "Rise Above")

static func _shucklepower_onTryMove_272(battle):
	battle.attrLastMove("[still]")

static func _shucklepower_onPrepareHit_273(battle, target = null, source = null):
	battle.add("-anim", source, "Power Trick", source)

static func _darkmooncackle_basePowerCallback_274(battle, pokemon = null, target = null, move = null):
	var bp = (JS.getp(move, "basePower") + (20 * pokemon.positiveBoosts()))
	battle.debug(("BP: " + JS.string(bp)))
	return bp

static func _darkmooncackle_onTryMove_275(battle):
	battle.attrLastMove("[still]")

static func _darkmooncackle_onPrepareHit_276(battle, target = null, source = null):
	battle.add("-anim", source, "Bulk Up", source)
	battle.add("-anim", source, "Cosmic Power", source)
	battle.add("-anim", source, "Moonblast", target)

static func _mysticalbonfire_basePowerCallback_277(battle, pokemon = null, target = null, move = null):
	if ((JS.truthy(target.status)) or (target.hasAbility(["comatose", "mensiscage"]))):
		battle.debug("BP doubled from status condition")
		return (JS.getp(move, "basePower") * 1.5)
	return JS.getp(move, "basePower")

static func _mysticalbonfire_onTryMove_278(battle):
	battle.attrLastMove("[still]")

static func _mysticalbonfire_onPrepareHit_279(battle, target = null, source = null):
	battle.add("-anim", source, "Infernal Parade", target)
	battle.add("-anim", source, "Fury Attack", target)

static func _praisethemoon_onTryMove_280(battle, attacker = null, defender = null, move = null):
	battle.attrLastMove("[still]")
	if attacker.removeVolatile(JS.getp(move, "id")):
		return null
	battle.boost({"spa": 1}, attacker, attacker, move)
	if JS.truthy(JS.getp(battle.field.pseudoWeather, "gravity")):
		battle.attrLastMove("[still]")
		battle.addMove("-anim", attacker, JS.getp(move, "name"), defender)
		return null
	if not (JS.truthy(battle.runEvent("ChargeMove", attacker, defender, move))):
		return null
	attacker.addVolatile("twoturnmove", defender)
	return JS.NULL

static func _praisethemoon_onPrepareHit_281(battle, target = null, source = null):
	battle.attrLastMove("[still]")
	battle.add("-anim", source, "Lunar Dance", target)
	battle.add("-anim", source, "Moongeist Beam", target)

static func _wrathoffrozenflames_onTryMove_282(battle):
	battle.attrLastMove("[still]")

static func _wrathoffrozenflames_onPrepareHit_283(battle, target = null, source = null):
	battle.add("-anim", source, "Clangorous Soulblaze", target)

static func _wrathoffrozenflames_onHit_284(battle, target = null, source = null, move = null):
	if source.terastallized:
		return null
	if battle.randomChance(8, 10):
		source.addType("Ice")
		battle.add("-start", source, "typeadd", "Ice", "[from] move: Wrath of Frozen Flames")
	else:
		source.addType("Fire")
		battle.add("-start", source, "typeadd", "Fire", "[from] move: Wrath of Frozen Flames")

static func _bodycount_basePowerCallback_285(battle, pokemon = null, target = null, move = null):
	return (50 + (50 * pokemon.side.totalFainted))

static func _bodycount_onPrepareHit_286(battle):
	battle.attrLastMove("[anim] Core Enforcer")

static func _breakingchange_onPrepareHit_287(battle):
	battle.attrLastMove("[anim] Salt Cure")

static func _breakingchange_onHit_288(battle, target = null, source = null):
	if JS.truthy(JS.getp(JS.getp(target.getAbility(), "flags"), "cantsuppress")):
		return null
	if not (JS.truthy(target.addVolatile("gastroacid"))):
		return null
	battle.add(("c:|" + PSModGen9ssbScripts.getName(((source.illusion if (source.illusion) else source)).name) + "|Sorry i tried to fix smth but accidentally broke your ability :( will fix it next week"))

static func _newbracket_onTryMove_289(battle, source = null, target = null, move = null):
	battle.attrLastMove("[still]")
	if JS.seq(source.side.pokemonLeft, 1):
		battle.add("-fail", source)
		return false
	if not (source.hasAbility("endround")):
		battle.add("-fail", source)
		battle.hint("The user's ability needs to be End Round for New Bracket to work.")
		return false
	battle.attrLastMove("[anim] Trick Room")

static func _newbracket_onHitField_290(battle, target = null, source = null, move = null):
	var _it1 = battle.getAllActive()
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		if (((((JS.to_num(pokemon.hp) <= 0)) or (pokemon.fainted))) or (JS.truthy(pokemon.isSemiInvulnerable()))):
			continue
		pokemon.forceSwitchFlag = true

static func _plagiarism_onTry_291(battle, source = null):
	if JS.truthy(JS.getp(source.m, "usedPlagiarism")):
		battle.hint("Plagiarism only works once per switch-in.")
		return false

static func _plagiarism_onPrepareHit_292(battle):
	battle.attrLastMove("[anim] Mimic")
	battle.attrLastMove("[anim] Imprison")

static func _plagiarism_onHit_293(battle, target = null, source = null, m = null):
	var _t1 = JS.getp(PSModsGen9ssbRandomTeamsMod.ssbSets, ((target.illusion if (target.illusion) else target)).name)
	var sigMoveName = (null if JS.nullish(_t1) else JS.getp(_t1, "signatureMove"))
	if not (sigMoveName):
		sigMoveName = JS.getp(JS.getp(target.moveSlots, (target.moveSlots.size() - 1)), "id")
	var move = battle.dex.getActiveMove(sigMoveName)
	if ((((((((not (target)) or (JS.truthy(battle.queue.willSwitch(target))))) or (target.beingCalledBack))) or (JS.truthy(JS.getp(JS.getp(move, "flags"), "failcopycat"))))) or (JS.truthy(JS.getp(JS.getp(move, "flags"), "nosketch")))):
		battle.boost({"spa": 1, "spd": 1, "spe": 1}, source, source, m)
		return null
	var plagiarismIndex = JS.index_of(source.moves, "plagiarism")
	if (plagiarismIndex < 0):
		return false
	battle.add(("c:|" + PSModGen9ssbScripts.getName(((source.illusion if (source.illusion) else source)).name) + "|yoink"))
	var plagiarisedMove = {"move": JS.getp(move, "name"), "id": JS.getp(move, "id"), "pp": JS.getp(move, "pp"), "maxpp": JS.getp(move, "pp"), "target": JS.getp(move, "target"), "disabled": false, "used": false}
	JS.setp(source.moveSlots, plagiarismIndex, plagiarisedMove)
	battle.add("-activate", source, "move: Plagiarism", JS.getp(move, "name"))
	battle.add("-message", (source.name + " plagiarised " + target.name + "'s " + JS.getp(move, "name") + "!"))
	battle.actions.useMove(JS.getp(move, "id"), source, {"target": target})
	JS.del(target.volatiles, "imprison")
	source.addVolatile("imprison", source)
	JS.setp(source.m, "usedPlagiarism", true)

static func _timeskip_onPrepareHit_294(battle):
	battle.attrLastMove("[anim] Trick Room")

static func _timeskip_onHit_295(battle, pokemon = null):
	var sideConditions = ["spikes", "toxicspikes", "stealthrock", "stickyweb", "gmaxsteelsurge"]
	var _it1 = sideConditions
	var _i2 = 0
	while _i2 < _it1.size():
		var condition = _it1[_i2]
		_i2 += 1
		if pokemon.side.removeSideCondition(condition):
			battle.add("-sideend", pokemon.side, JS.getp(battle.dex.conditions.get_(condition), "name"), "[from] move: Time Skip", ("[of] " + JS.string(pokemon)))
	battle.turn = battle.turn + 9

static func _vruuuuuum_onTryMove_296(battle):
	battle.attrLastMove("[still]")

static func _vruuuuuum_onPrepareHit_297(battle, target = null, source = null):
	battle.add("-anim", source, "Shift Gear", source)
	battle.add("-anim", source, "Ice Spinner", target)

static func _vruuuuuum_onEffectiveness_298(battle, typeMod = null, target = null, type = null):
	if (type == "Water"):
		return 1

static func _bananabreakfast_onTryMove_299(battle):
	battle.attrLastMove("[still]")

static func _bananabreakfast_onPrepareHit_300(battle, target = null, source = null):
	battle.add("-anim", source, "Fire Fang", target)
	battle.add("-anim", source, "Belly Drum", target)

static func _bananabreakfast_onHit_301(battle, target = null, source = null):
	var stats = []
	var boost = {}
	var statPlus = null
	for _k1 in JS.keys(source.boosts):
		statPlus = _k1
		if (((statPlus == "accuracy")) or ((statPlus == "evasion"))):
			continue
		if (JS.to_num(JS.getp(source.boosts, statPlus)) < 6):
			stats.append(statPlus)
	var randomStat = (battle.sample(stats) if JS.truthy(stats.size()) else null)
	var randomStat2 = (battle.sample(stats) if JS.truthy(stats.size()) else null)
	if randomStat:
		JS.setp(boost, randomStat, 2)
	if ((randomStat2) and (JS.seq(randomStat, randomStat2))):
		JS.setp(boost, randomStat, 4)
	elif randomStat2:
		JS.setp(boost, randomStat2, 2)
	battle.boost(boost, source)
	var move = battle.sample(["lockon", "laserfocus", "charge"])
	battle.actions.useMove(move, target)
	battle.heal(JS.div(target.maxhp, 4), target, target, battle.effect)

static func _eonassault_onTryMove_302(battle):
	battle.attrLastMove("[still]")

static func _eonassault_onPrepareHit_303(battle, target = null, source = null):
	battle.add("-anim", source, "Mist Ball", target)
	battle.add("-anim", source, "Luster Purge", target)

static func _qualitycontrolzoomies_basePowerCallback_304(battle, pokemon = null, target = null, move = null):
	if JS.seq(pokemon.side.pokemonLeft, 1):
		return (JS.getp(move, "basePower") + 30)
	return JS.getp(move, "basePower")

static func _qualitycontrolzoomies_onTryMove_305(battle):
	battle.attrLastMove("[still]")

static func _qualitycontrolzoomies_onPrepareHit_306(battle, target = null, source = null):
	battle.add("-anim", source, "Ice Spinner", target)
	battle.add("-anim", source, "Chilly Reception", source)

static func _qualitycontrolzoomies_onSwitchIn_307(battle, target = null):
	if not (target.fainted):
		target.addVolatile("catstampofapproval")
		target.side.removeSlotCondition(target, "qualitycontrolzoomies")

static func _qualitycontrolzoomies_onHit_308(battle, target = null, source = null, move = null):
	var message = "Meow has no other options, so ;w;"
	if (JS.to_num(source.side.pokemonLeft) > 1):
		message = "Meow is not the right Pokemon to be an example here, swap meow out please."
	battle.add(("c:|" + PSModGen9ssbScripts.getName("Neko") + "|" + message))

static func _qualitycontrolzoomies_onModifyMove_309(battle, move = null, pokemon = null, target = null):
	if JS.seq(pokemon.side.pokemonLeft, 1):
		var _f1 = func(t = null, source = null, m = null):
			source.addVolatile("catstampofapproval")
		JS.setp(move, "self", {"onHit": _f1})
		JS.del(move, "condition")

static func _shadowdance_onTryMove_310(battle):
	battle.attrLastMove("[still]")

static func _shadowdance_onPrepareHit_311(battle, target = null, source = null):
	battle.add("-anim", source, "Poltergeist", target)
	battle.add("-anim", source, "Dragon Dance", source)

static func _nyaa_onPrepareHit_312(battle, target = null, source = null):
	battle.attrLastMove("[anim] Haze")
	battle.attrLastMove("[anim] Sweet Kiss")
	battle.attrLastMove("[anim] Baton Pass")

static func _nyaa_onHitField_313(battle, target = null, source = null, move = null):
	battle.add("-clearallboost")
	var _it1 = battle.getAllActive()
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		pokemon.clearBoosts()
	battle.boost({"atk": 1, "def": 1}, source, source, move)

static func _nyaa_onSwitchIn_314(battle, target = null):
	var source = JS.getp(battle.effectState, "source")
	if not (target.fainted):
		battle.add(("c:|" + PSModGen9ssbScripts.getName(JS.getp(((JS.getp(source, "illusion") if JS.truthy(JS.getp(source, "illusion")) else source)), "name")) + "|~nyaa " + target.name))
		battle.add(("c:|" + PSModGen9ssbScripts.getName("Jeopard-E") + "|**It is now " + target.name + "'s turn to ask a question.**"))
		target.side.removeSlotCondition(target, "nyaa")

static func _3_onTry_315(battle, pokemon = null, target = null, move = null):
	if (((not (JS.getp(move, "sourceEffect") == "3"))) and (battle.randomChance(1, 10))):
		battle.add("-message", "The move backfired!")
		var activeMove = battle.dex.getActiveMove(":3")
		JS.setp(activeMove, "hasBounced", true)
		battle.actions.useMove(activeMove, target, {"target": pokemon})
		return JS.NULL

static func _3_onTryMove_316(battle):
	battle.attrLastMove("[still]")

static func _3_onPrepareHit_317(battle, target = null, source = null):
	battle.add("-anim", source, "Attract", target)

static func _eerieapathy_onTryMove_318(battle):
	battle.attrLastMove("[still]")

static func _eerieapathy_onPrepareHit_319(battle, target = null, source = null):
	battle.add("-anim", source, "Memento", target)

static func _eerieapathy_onHit_320(battle, target = null, source = null, move = null):
	if not (JS.truthy(JS.getp(target.volatiles, "taunt"))):
		target.addVolatile("taunt", source, move)

static func _alting_onTryMove_321(battle):
	battle.attrLastMove("[still]")

static func _alting_onPrepareHit_322(battle, target = null, source = null):
	battle.add("-anim", source, "Memento", target)
	battle.add(("l|" + JS.getp(JS.split(PSModGen9ssbScripts.getName(((source.illusion if (source.illusion) else source)).name), "|"), 1)))
	battle.add("j|FakePart")

static func _alting_onModifyMove_323(battle, move = null, source = null, target = null):
	JS.setp(move, "type", "???")
	if (null if JS.nullish(source.set_) else JS.getp(source.set_, "shiny")):
		JS.setp(move, "accuracy", 100)
		JS.setp(move, "basePower", 69)
		JS.setp(move, "category", "Special")
		JS.setp(move, "flags", {"protect": 1, "bypasssub": 1})
		JS.setp(move, "target", "normal")
		JS.del(move, "selfSwitch")
		JS.del(move, "stallingMove")
		JS.del(move, "sideCondition")
		JS.del(move, "condition")

static func _alting_onSideStart_324(battle, target = null, source = null):
	battle.add("-singleturn", source, "Alting")

static func _alting_onTryHit_325(battle, target = null, source = null, move = null):
	if (JS.getp(move, "target") == "self"):
		return null
	if battle.checkMoveBypassesProtect(move, source, target, false):
		return null
	battle.add("-activate", target, "move: Alting", JS.getp(move, "name"))
	var lockedmove = source.getVolatile("lockedmove")
	if JS.truthy(lockedmove):
		if JS.seq(JS.getp(JS.getp(source.volatiles, "lockedmove"), "duration"), 2):
			JS.del(source.volatiles, "lockedmove")
	return battle.NOT_FAIL

static func _calltorepentance_onTryMove_326(battle):
	battle.attrLastMove("[still]")

static func _calltorepentance_onPrepareHit_327(battle, target = null, source = null):
	battle.add("-anim", source, "Hyper Voice", target)
	battle.add("-anim", source, "Judgment", target)

static func _1000gears_onTryMove_328(battle):
	battle.attrLastMove("[still]")

static func _1000gears_onPrepareHit_329(battle, pokemon = null):
	battle.add("-anim", pokemon, "Shift Gear", pokemon)
	battle.add("-anim", pokemon, "Belly Drum", pokemon)

static func _1000gears_onHit_330(battle, target = null, pokemon = null, move = null):
	battle.heal(pokemon.maxhp, pokemon, pokemon, move)
	pokemon.cureStatus()
	battle.boost({"def": 1, "spd": 1, "spe": 1})
	JS.setp((pokemon), "level", JS.add(JS.getp((pokemon), "level"), 10))
	pokemon.details = pokemon.getUpdatedDetails()
	battle.add("-anim", pokemon, "Geomancy", pokemon)
	battle.add("replace", pokemon, pokemon.details)
	battle.add("-message", (pokemon.name + " gained 10 levels!"))

static func _gen1blizzard_onPrepareHit_331(battle):
	battle.attrLastMove("[anim] Blizzard")

static func _asongoficeandfire_onTryMove_332(battle):
	battle.attrLastMove("[still]")

static func _asongoficeandfire_onPrepareHit_333(battle, target = null, source = null, move = null):
	if (JS.getp(source.species, "name") == "Volcarona"):
		battle.add("-anim", source, "Blizzard", target)
	else:
		battle.add("-anim", source, "Fiery Dance", target)

static func _asongoficeandfire_onModifyType_334(battle, move = null, pokemon = null):
	if (JS.getp(pokemon.species, "name") == "Volcarona"):
		JS.setp(move, "type", "Ice")
	else:
		JS.setp(move, "type", "Fire")

static func _asongoficeandfire_onHit_335(battle, target = null, source = null, move = null):
	if (JS.getp(source.species, "name") == "Volcarona"):
		PSModGen9ssbScripts.changeSet(battle, source, JS.getp(PSModsGen9ssbRandomTeamsMod.ssbSets, "Pissog-Frosmoth"), true)
	elif (JS.getp(source.species, "name") == "Frosmoth"):
		PSModGen9ssbScripts.changeSet(battle, source, JS.getp(PSModsGen9ssbRandomTeamsMod.ssbSets, "Pissog"), true)

static func _roulette_onTryMove_336(battle):
	battle.attrLastMove("[still]")

static func _roulette_onPrepareHit_337(battle, target = null, source = null):
	battle.add("-anim", source, "Nasty Plot", source)
	battle.add("-anim", source, "Metronome", target)
	battle.add("-anim", source, "Explosion", target)

static func _roulette_onHit_338(battle, target = null, source = null):
	var bannedList = ["aurawheel", "darkvoid", "explosion", "finalgambit", "healingwish", "hyperspacefury", "lunardance", "memento", "mistyexplosion", "revivalblessing", "selfdestruct"]
	var _f1 = func(move = null):
		return (((not (JS.includes(source.moves, JS.getp(move, "id")))) and (((not (JS.getp(move, "isNonstandard"))) or ((JS.getp(move, "isNonstandard") == "Unobtainable"))))))
	var moves = JS.filter(battle.dex.moves.all(), _f1)
	var _f2 = func(x = null):
		return (not JS.includes(bannedList, JS.getp(x, "id")))
	battle.actions.useMove(battle.sample(JS.filter(moves, _f2)), target)
	var _f3 = func(x_2 = null):
		return (not JS.includes(bannedList, JS.getp(x_2, "id")))
	battle.actions.useMove(battle.sample(JS.filter(moves, _f3)), target)
	var _it4 = JS.iter(range(target.moveSlots.size()))
	var _i5 = 0
	while _i5 < _it4.size():
		var i = _it4[_i5]
		_i5 += 1
		if (i > 2):
			break
		var _f6 = func(x_3 = null):
			return (not JS.includes(bannedList, JS.getp(x_3, "id")))
		var randomMove = battle.sample(JS.filter(moves, _f6))
		bannedList.append(JS.getp(randomMove, "id"))
		var replacement = {"move": JS.getp(randomMove, "name"), "id": JS.getp(randomMove, "id"), "pp": JS.getp(randomMove, "pp"), "maxpp": JS.getp(randomMove, "pp"), "target": JS.getp(randomMove, "target"), "disabled": false, "used": false}
		JS.setp(target.baseMoveSlots, i, replacement)
		JS.setp(target.moveSlots, i, JS.getp(target.baseMoveSlots, i))

static func _cottoncandycrush_onTryMove_339(battle):
	battle.attrLastMove("[still]")

static func _cottoncandycrush_onPrepareHit_340(battle, target = null, source = null):
	battle.add("-anim", source, "Fusion Bolt", target)
	battle.add("-anim", source, "Fleur Cannon", target)

static func _pleek_onTry_341(battle, source = null):
	if JS.truthy(JS.getp(source.m, "usedPleek")):
		battle.hint("Pleek... only works once per switch-in.")
		return false

static func _pleek_onPrepareHit_342(battle):
	battle.attrLastMove("[anim] Hyper Voice")
	battle.attrLastMove("[anim] Splash")

static func _pleek_onHit_343(battle, target = null, source = null, move = null):
	battle.add(("c:|" + PSModGen9ssbScripts.getName(((source.illusion if (source.illusion) else source)).name) + "|Pleek..."))
	battle.boost({"atk": 8}, source, source, move)
	source.addVolatile("perishsong")
	battle.add("-start", source, "perish3", "[silent]")
	JS.setp(source.m, "usedPleek", true)

static func _luckpulse_onTryMove_344(battle):
	battle.attrLastMove("[still]")

static func _luckpulse_onPrepareHit_345(battle, target = null, source = null, move = null):
	battle.add("-anim", source, ("Tera Blast " + JS.getp(move, "type")), target)

static func _luckpulse_onModifyType_346(battle, move = null, pokemon = null, target = null):
	var _f1 = func(i = null):
		return (not (i == "Stellar"))
	var type = battle.sample(JS.filter(battle.dex.types.names(), _f1))
	JS.setp(move, "type", type)

static func _luckpulse_onTryHit_347(battle, target = null, source = null, move = null):
	var messages = ["Kai Shinden", "Kaio Sama", "Kaiba, Seto", "Kairyu-Shin", "Kaito Shizuki", "Kanga Skhan", "KanSas", "Karakuri Shogun", "Kate Stewart", "Kendo Spirit", "Keratan sulfate", "Kernel streaming", "Key Stage", "Kids Suck", "KillSteal", "Kilometers / Second", "Kilosecond", "King of the Swamp", "King's Shield", "Kirk/Spock", "Klingon Security", "Kuroudo (Cloud) Strife", "Kyouko Sakura", "KyrgyzStan", "Kpop Star", "Kartana Swords dance"]
	battle.add(("c:|" + PSModGen9ssbScripts.getName(((source.illusion if (source.illusion) else source)).name) + "|The kS stands for " + battle.sample(messages)))

static func _luckpulse_onHit_348(battle, target = null, source = null, move = null):
	var table = {"Normal": {"volatileStatus": "yawn"}, "Fire": {"status": "brn"}, "Water": {"volatileStatus": "aquaring"}, "Grass": {"volatileStatus": "leechseed"}, "Flying": {"volatileStatus": "confusion"}, "Fighting": {"volatileStatus": "partiallytrapped"}, "Poison": {"status": "tox"}, "Electric": {"status": "par"}, "Ground": {"volatileStatus": "trapped"}, "Rock": {"volatileStatus": "saltcure"}, "Psychic": {"status": "slp"}, "Ice": {"status": "frz"}, "Bug": {"status": "psn"}, "Ghost": {"volatileStatus": "disable"}, "Steel": {"volatileStatus": "flinch"}, "Dark": {"volatileStatus": "mustrecharge"}, "Dragon": {"volatileStatus": "taunt"}, "Fairy": {"volatileStatus": "attract"}}
	var condition = JS.getp(table, JS.getp(move, "type"))
	if not (JS.truthy(condition)):
		condition = JS.getp(table, "Normal")
	if JS.getp(condition, "status"):
		target.trySetStatus(JS.getp(condition, "status"))
	elif JS.getp(condition, "volatileStatus"):
		target.addVolatile(JS.getp(condition, "volatileStatus"))

static func _meatgrinder_onPrepareHit_349(battle):
	battle.attrLastMove("[anim] Guillotine")

static func _meatgrinder_onStart_350(battle, pokemon = null):
	battle.add("-start", pokemon, "Meat Grinder")

static func _meatgrinder_onResidual_351(battle, pokemon = null, source = null):
	battle.damage(JS.div(pokemon.baseMaxhp, ((5 if pokemon.hasType(["Normal", "Fairy"]) else 10))))
	var target = battle.getAtSlot(JS.getp(JS.getp(pokemon.volatiles, "meatgrinder"), "sourceSlot"))
	if ((((not (pokemon)) or (pokemon.fainted))) or ((JS.to_num(pokemon.hp) <= 0))):
		battle.add(("c:|" + PSModGen9ssbScripts.getName(((target.illusion if (target.illusion) else target)).name) + "|Tripping off the beat kinda, dripping off the meat grinder"))
	if ((((not (target)) or (target.fainted))) or ((JS.to_num(target.hp) <= 0))):
		battle.debug("Nothing to heal")
		return null
	battle.heal(JS.div(target.baseMaxhp, 8), target, pokemon)

static func _meatgrinder_onEnd_352(battle, pokemon = null):
	battle.add("-end", pokemon, "Meat Grinder")

static func _worriednoises_onTryMove_353(battle):
	battle.attrLastMove("[still]")

static func _worriednoises_onPrepareHit_354(battle, target = null, source = null):
	battle.add("-anim", source, "Tidy Up", source)
	battle.add("-anim", source, "Bug Buzz", target)

static func _worriednoises_onModifyType_355(battle, move = null, pokemon = null):
	var type = JS.getp(pokemon.getTypes(), 0)
	if (type == "Bird"):
		type = "???"
	JS.setp(move, "type", type)

static func _reshape_onTryMove_356(battle):
	battle.attrLastMove("[still]")

static func _reshape_onPrepareHit_357(battle, target = null, source = null):
	battle.add("-anim", source, "Reflect Type", target)

static func _reshape_onHit_358(battle, target = null, source = null, move = null):
	var _f1 = func(i = null):
		return (not (i == "Stellar"))
	var type = battle.sample(JS.filter(battle.dex.types.names(), _f1))
	target.setType(type)
	battle.add("-start", target, "typechange", type, "[from] move: Reshape")
	battle.boost({"spa": 1}, source)

static func _magictrick_onTryMove_359(battle):
	battle.attrLastMove("[still]")

static func _magictrick_onPrepareHit_360(battle, target = null, source = null):
	battle.add("-anim", source, "Explosion", target)

static func _magictrick_onHit_361(battle, target = null, source = null, move = null):
	var success = false
	var displayText = ["spikes", "toxicspikes", "stealthrock", "stickyweb", "gmaxsteelsurge"]
	var _it1 = battle.sides
	var _i2 = 0
	while _i2 < _it1.size():
		var player = _it1[_i2]
		_i2 += 1
		var _it3 = JS.keys(player.sideConditions)
		var _i4 = 0
		while _i4 < _it3.size():
			var targetCondition = _it3[_i4]
			_i4 += 1
			if player.removeSideCondition(targetCondition):
				success = true
				if JS.includes(displayText, targetCondition):
					battle.add("-sideend", player, JS.getp(battle.dex.conditions.get_(targetCondition), "name"), "[from] move: Magic Trick", ("[of] " + JS.string(source)))
	if battle.field.clearTerrain():
		success = true
	if battle.field.clearWeather():
		success = true
	var _it5 = PSModGen9ssbScripts.PSEUDO_WEATHERS
	var _i6 = 0
	while _i6 < _it5.size():
		var pseudoWeather = _it5[_i6]
		_i6 += 1
		if battle.field.removePseudoWeather(pseudoWeather):
			success = true
	return ((success) or (not (not (JS.truthy(battle.canSwitch(source.side))))))

static func _hatsunemikusluckyorb_onTryMove_362(battle):
	battle.attrLastMove("[still]")

static func _hatsunemikusluckyorb_onPrepareHit_363(battle, pokemon = null):
	battle.add("-anim", pokemon, "Life Dew", pokemon)
	battle.add("-anim", pokemon, "Geomancy", pokemon)

static func _hatsunemikusluckyorb_onHit_364(battle, target = null, pokemon = null, move = null):
	var stats = []
	var stat = null
	for _k1 in JS.keys(target.boosts):
		stat = _k1
		if (((stat == "accuracy")) or ((stat == "evasion"))):
			continue
		if (JS.to_num(JS.getp(target.boosts, stat)) < 6):
			stats.append(stat)
	if JS.truthy(stats.size()):
		var randomStat = battle.sample(stats)
		battle.boost({JS.key(randomStat): 3}, pokemon, pokemon, move)
		battle.actions.useMove("Baton Pass", target)

static func _floodoflore_onTryMove_365(battle):
	battle.attrLastMove("[still]")

static func _floodoflore_onPrepareHit_366(battle, target = null, source = null):
	battle.add("-anim", source, "Photon Geyser", target)

static func _monkemagic_onTryMove_367(battle):
	battle.attrLastMove("[still]")

static func _monkemagic_onPrepareHit_368(battle, target = null, source = null):
	battle.add("-anim", source, "Trick", target)
	battle.add("-anim", source, "Trick Room", target)
	battle.add("-anim", source, "Nasty Plot", target)

static func _metalblast_onTryMove_369(battle):
	battle.attrLastMove("[still]")

static func _metalblast_onPrepareHit_370(battle, target = null, source = null):
	battle.add("-anim", source, "Steel Beam", target)
	battle.add("-anim", source, "G-max Steelsurge", target)

static func _metalblast_onAfterHit_371(battle, target = null, source = null, move = null):
	if ((not (JS.getp(move, "hasSheerForce"))) and (JS.truthy(source.hp))):
		var _it1 = source.side.foeSidesWithConditions()
		var _i2 = 0
		while _i2 < _it1.size():
			var side = _it1[_i2]
			_i2 += 1
			side.addSideCondition("gmaxsteelsurge")

static func _metalblast_onAfterSubDamage_372(battle, damage = null, target = null, source = null, move = null):
	if ((not (JS.getp(move, "hasSheerForce"))) and (JS.truthy(source.hp))):
		var _it1 = source.side.foeSidesWithConditions()
		var _i2 = 0
		while _i2 < _it1.size():
			var side = _it1[_i2]
			_i2 += 1
			side.addSideCondition("gmaxsteelsurge")

static func _callofthewild_onTryMove_373(battle):
	battle.attrLastMove("[still]")

static func _callofthewild_onPrepareHit_374(battle, target = null, source = null):
	battle.add("-anim", source, "Dragon Dance", source)
	battle.add("-anim", source, "Lock-On", source)

static func _confiscate_onTry_375(battle, source = null):
	if (JS.to_num(source.activeMoveActions) > 1):
		battle.hint("Confiscate only works on your first turn out.")
		return false

static func _confiscate_onTryMove_376(battle):
	battle.attrLastMove("[still]")

static func _confiscate_onPrepareHit_377(battle, target = null, source = null):
	battle.add("-anim", source, "Crunch", target)
	battle.add("-anim", source, "Thief", target)

static func _confiscate_onTryHit_378(battle, target = null, source = null):
	battle.add(("c:|" + PSModGen9ssbScripts.getName(((source.illusion if (source.illusion) else source)).name) + "|Contraband detected, confiscating."))
	var _it1 = ["reflect", "lightscreen", "auroraveil"]
	var _i2 = 0
	while _i2 < _it1.size():
		var condition = _it1[_i2]
		_i2 += 1
		if target.side.removeSideCondition(condition):
			source.side.addSideCondition(condition)

static func _midnightbird_onTryMove_379(battle):
	battle.attrLastMove("[still]")

static func _midnightbird_onPrepareHit_380(battle, target = null, source = null):
	battle.add("-anim", source, "Memento", target)
	battle.add("-anim", source, "Brutal Swing", target)

static func _purification_onPrepareHit_381(battle):
	battle.attrLastMove("[anim] Moonlight")

static func _purification_onHit_382(battle, pokemon = null):
	var success = (not not (JS.truthy(battle.heal(battle.modify(pokemon.maxhp, 0.5)))))
	return ((pokemon.cureStatus()) or (success))

static func _hexadecimalfire_onTryMove_383(battle):
	battle.attrLastMove("[still]")

static func _hexadecimalfire_onPrepareHit_384(battle, target = null, source = null):
	battle.add("-anim", source, "Sacred Fire", target)
	battle.add("-anim", source, "Hex", target)

static func _hexadecimalfire_onHit_385(battle, target = null):
	if not (JS.truthy(target.hp)):
		return null
	var move = target.lastMove
	if ((not (JS.truthy(move))) or (JS.getp(move, "isZ"))):
		return null
	if ((JS.getp(move, "isMax")) and (JS.truthy(JS.getp(move, "baseMove")))):
		move = battle.dex.moves.get_(JS.getp(move, "baseMove"))
	var ppDeducted = target.deductPP(JS.getp(move, "id"), 4)
	if not (JS.truthy(ppDeducted)):
		return null
	battle.add("-activate", target, "move: Hexadecimal Fire", JS.getp(move, "name"), ppDeducted)

static func _hexadecimalfire_onHit_386(battle, target = null, source = null, move = null):
	JS.setp(move, "recoil", [25, 100])

static func _treacheroustraversal_onTryMove_387(battle):
	battle.attrLastMove("[still]")

static func _treacheroustraversal_onPrepareHit_388(battle, target = null, source = null):
	battle.add("-anim", source, "Defog", source)
	battle.add("-anim", source, "Extreme Speed", target)

static func _treacheroustraversal_onHit_389(battle, source = null):
	var success = false
	var removeTarget = ["reflect", "lightscreen", "auroraveil", "safeguard", "mist", "spikes", "toxicspikes", "stealthrock", "stickyweb", "gmaxsteelsurge"]
	var removeAll = ["spikes", "toxicspikes", "stealthrock", "stickyweb", "gmaxsteelsurge"]
	var targetSide = source.side.foe
	var _it1 = removeTarget
	var _i2 = 0
	while _i2 < _it1.size():
		var targetCondition = _it1[_i2]
		_i2 += 1
		if targetSide.removeSideCondition(targetCondition):
			if not (JS.includes(removeAll, targetCondition)):
				continue
			battle.add("-sideend", targetSide, JS.getp(battle.dex.conditions.get_(targetCondition), "name"), "[from] move: Treacherous Traversal", ("[of] " + JS.string(source)))
			success = true
	var _it3 = removeAll
	var _i4 = 0
	while _i4 < _it3.size():
		var sideCondition = _it3[_i4]
		_i4 += 1
		if source.side.removeSideCondition(sideCondition):
			battle.add("-sideend", source.side, JS.getp(battle.dex.conditions.get_(sideCondition), "name"), "[from] move: Treacherous Traversal", ("[of] " + JS.string(source)))
			success = true
	success = battle.field.clearTerrain()
	var _it5 = source.side.foeSidesWithConditions()
	var _i6 = 0
	while _i6 < _it5.size():
		var side = _it5[_i6]
		_i6 += 1
		if (JS.getp(source.species, "name") == "Sneasel"):
			success = side.addSideCondition("spikes")
		else:
			success = side.addSideCondition("toxicspikes")
	return success

static func _boltbeam_onTryMove_390(battle):
	battle.attrLastMove("[still]")

static func _boltbeam_onTryHit_391(battle, target = null):
	var tbolt = battle.dex.getActiveMove("thunderbolt")
	JS.setp(tbolt, "basePower", 45)
	var icebeam = battle.dex.getActiveMove("icebeam")
	JS.setp(icebeam, "basePower", 45)
	battle.actions.useMove(tbolt, target)
	battle.actions.useMove(icebeam, target)
	return JS.NULL

static func _grassgaming_onTryMove_392(battle):
	battle.attrLastMove("[still]")

static func _grassgaming_onPrepareHit_393(battle, target = null, source = null):
	battle.add("-anim", source, "G-Max Vine Lash", target)

static func _grassgaming_onBasePower_394(battle, basePower = null, source = null, target = null, move = null):
	var item = target.getItem()
	if not (JS.truthy(battle.singleEvent("TakeItem", item, target.itemState, target, target, move, item))):
		return null
	if JS.truthy(JS.getp(item, "id")):
		return battle.chainModify(1.5)

static func _grassgaming_onAfterHit_395(battle, target = null, source = null):
	if JS.truthy(source.hp):
		var item = target.takeItem()
		if item:
			battle.add("-enditem", target, JS.getp(item, "name"), "[from] move: Grass Gaming", ("[of] " + JS.string(source)))

static func _grassgaming_onHit_396(battle, target = null, source = null, move = null):
	if (null if JS.nullish(target) else target.statsRaisedThisTurn):
		target.trySetStatus("psn", source, move)
	if not (target.hasType("Grass")):
		target.addVolatile("leechseed", source)

static func _like_onTryMove_397(battle):
	battle.attrLastMove("[still]")

static func _like_onPrepareHit_398(battle, target = null, source = null):
	battle.add("-anim", source, "Recycle", target)
	battle.add("-anim", source, "Seed Bomb", target)

static func _like_onHit_399(battle, pokemon = null):
	if ((not (JS.truthy(pokemon.item))) and (JS.truthy(pokemon.lastItem))):
		var item = pokemon.lastItem
		pokemon.lastItem = ""
		battle.add("-item", pokemon, battle.dex.items.get_(item), "[from] move: Recycle")
		pokemon.setItem(item)

static func _conceptrelevant_onTryMove_400(battle):
	battle.attrLastMove("[still]")

static func _conceptrelevant_onPrepareHit_401(battle, target = null, source = null):
	battle.add("-anim", source, "Mortal Spin", target)
	battle.add("-anim", source, "Spikes", target)
	battle.add("-anim", source, "U-turn", target)

static func _conceptrelevant_onAfterHit_402(battle, target = null, pokemon = null):
	if ((JS.truthy(pokemon.hp)) and (pokemon.removeVolatile("leechseed"))):
		battle.add("-end", pokemon, "Leech Seed", "[from] move: Concept Relevant", ("[of] " + JS.string(pokemon)))
	var sideConditions = ["spikes", "toxicspikes", "stealthrock", "stickyweb", "gmaxsteelsurge"]
	var _it1 = sideConditions
	var _i2 = 0
	while _i2 < _it1.size():
		var condition = _it1[_i2]
		_i2 += 1
		if ((JS.truthy(pokemon.hp)) and (pokemon.side.removeSideCondition(condition))):
			battle.add("-sideend", pokemon.side, JS.getp(battle.dex.conditions.get_(condition), "name"), "[from] move: Concept Relevant", ("[of] " + JS.string(pokemon)))
	if ((JS.truthy(pokemon.hp)) and (JS.truthy(JS.getp(pokemon.volatiles, "partiallytrapped")))):
		pokemon.removeVolatile("partiallytrapped")
	var i = 0
	while (i < 2):
		var _f3 = func(condition_2 = null):
			if (condition_2 == "spikes"):
				return ((not (JS.truthy(JS.getp(target.side.sideConditions, condition_2)))) or ((JS.to_num(JS.getp(JS.getp(target.side.sideConditions, condition_2), "layers")) < 3)))
			if (condition_2 == "toxicspikes"):
				return ((not (JS.truthy(JS.getp(target.side.sideConditions, condition_2)))) or ((JS.to_num(JS.getp(JS.getp(target.side.sideConditions, condition_2), "layers")) < 2)))
			return (not JS.truthy(JS.getp(target.side.sideConditions, condition_2)))
		var usableSideConditions = JS.filter(sideConditions, _f3)
		if JS.truthy(usableSideConditions.size()):
			target.side.addSideCondition(battle.sample(usableSideConditions))
		i = i + 1

static func _conceptrelevant_onAfterSubDamage_403(battle, damage = null, target = null, pokemon = null):
	if ((JS.truthy(pokemon.hp)) and (pokemon.removeVolatile("leechseed"))):
		battle.add("-end", pokemon, "Leech Seed", "[from] move: Concept Relevant", ("[of] " + JS.string(pokemon)))
	var sideConditions = ["spikes", "toxicspikes", "stealthrock", "stickyweb", "gmaxsteelsurge"]
	var _it1 = sideConditions
	var _i2 = 0
	while _i2 < _it1.size():
		var condition = _it1[_i2]
		_i2 += 1
		if ((JS.truthy(pokemon.hp)) and (pokemon.side.removeSideCondition(condition))):
			battle.add("-sideend", pokemon.side, JS.getp(battle.dex.conditions.get_(condition), "name"), "[from] move: Concept Relevant", ("[of] " + JS.string(pokemon)))
	if ((JS.truthy(pokemon.hp)) and (JS.truthy(JS.getp(pokemon.volatiles, "partiallytrapped")))):
		pokemon.removeVolatile("partiallytrapped")
	var i = 0
	while (i < 2):
		var _f3 = func(condition_2 = null):
			if (condition_2 == "spikes"):
				return ((not (JS.truthy(JS.getp(target.side.sideConditions, condition_2)))) or ((JS.to_num(JS.getp(JS.getp(target.side.sideConditions, condition_2), "layers")) < 3)))
			if (condition_2 == "toxicspikes"):
				return ((not (JS.truthy(JS.getp(target.side.sideConditions, condition_2)))) or ((JS.to_num(JS.getp(JS.getp(target.side.sideConditions, condition_2), "layers")) < 2)))
			return (not JS.truthy(JS.getp(target.side.sideConditions, condition_2)))
		var usableSideConditions = JS.filter(sideConditions, _f3)
		if JS.truthy(usableSideConditions.size()):
			target.side.addSideCondition(battle.sample(usableSideConditions))
		i = i + 1

static func _adaptivebeam_onTryMove_404(battle):
	battle.attrLastMove("[still]")

static func _adaptivebeam_onPrepareHit_405(battle, target = null, source = null):
	battle.add("-anim", source, "Flash Cannon", target)
	if JS.truthy(target.positiveBoosts()):
		battle.add("-anim", source, "Extreme Evoboost", source)

static func _adaptivebeam_onModifyMove_406(battle, move = null, pokemon = null, target = null):
	if JS.truthy((null if JS.nullish(target) else target.positiveBoosts())):
		JS.setp(move, "basePower", 0)
		JS.setp(move, "category", "Status")

static func _adaptivebeam_onModifyPriority_407(battle, priority = null, source = null, target = null, move = null):
	if JS.truthy((null if JS.nullish(target) else target.positiveBoosts())):
		return (priority + 1)
	return priority

static func _mindmelt_onTryMove_408(battle):
	battle.attrLastMove("[still]")

static func _mindmelt_onPrepareHit_409(battle, target = null, source = null):
	battle.add("-anim", source, "Burn Up", target)

static func _shepherdofthemafiaroom_onTryMove_410(battle):
	battle.attrLastMove("[still]")

static func _shepherdofthemafiaroom_onPrepareHit_411(battle, target = null, source = null, move = null):
	battle.add("-anim", source, "Explosion", source)
	battle.add("-anim", source, "Explosion", source)
	battle.add("-anim", source, "Explosion", source)
	battle.add("-anim", source, "Explosion", source)
	battle.add("-anim", source, "Explosion", source)
	battle.add("-anim", source, "Explosion", source)

static func _shepherdofthemafiaroom_onBasePower_412(battle, relayVar = null, source = null, target = null, move = null):
	if (source.getStat("spe", false, true) > target.getStat("spe", false, true)):
		return battle.chainModify([5325, 4096])

static func _shepherdofthemafiaroom_onAfterHit_413(battle, target = null, source = null, move = null):
	if ((not (JS.getp(move, "hasSheerForce"))) and (JS.truthy(source.hp))):
		var _it1 = source.side.foeSidesWithConditions()
		var _i2 = 0
		while _i2 < _it1.size():
			var side = _it1[_i2]
			_i2 += 1
			side.addSideCondition("stickyweb")

static func _shepherdofthemafiaroom_onAfterSubDamage_414(battle, damage = null, target = null, source = null, move = null):
	if ((not (JS.getp(move, "hasSheerForce"))) and (JS.truthy(source.hp))):
		var _it1 = source.side.foeSidesWithConditions()
		var _i2 = 0
		while _i2 < _it1.size():
			var side = _it1[_i2]
			_i2 += 1
			side.addSideCondition("stickyweb")

static func _cardiotraining_onTryMove_415(battle):
	battle.attrLastMove("[still]")

static func _cardiotraining_onPrepareHit_416(battle, target = null, source = null, move = null):
	battle.add("-anim", source, "Geomancy", source)

static func _phantomweapon_onModifyPriority_417(battle, priority = null, pokemon = null):
	if not (JS.truthy(pokemon.item)):
		return (priority + 1)

static func _phantomweapon_onModifyMove_418(battle, move = null, pokemon = null, target = null):
	if not (JS.truthy(pokemon.item)):
		JS.setp(JS.getp(move, "flags"), "contact", 1)
		JS.setp(JS.getp(move, "flags"), "mirror", 1)

static func _phantomweapon_onTryMove_419(battle):
	battle.attrLastMove("[still]")

static func _phantomweapon_onPrepareHit_420(battle, target = null, source = null, move = null):
	battle.add("-anim", source, "Shadow Force", target)
	if ((not (JS.truthy(source.item))) or (source.ignoringItem())):
		return null
	var item = source.getItem()
	if not (JS.truthy(battle.singleEvent("TakeItem", item, source.itemState, source, source, move, item))):
		return null
	JS.setp(move, "basePower", JS.getp(move, "basePower") * 2)
	source.addVolatile("phantomweapon")

static func _phantomweapon_onUpdate_421(battle, pokemon = null):
	var item = pokemon.getItem()
	pokemon.setItem("")
	pokemon.lastItem = JS.getp(item, "id")
	pokemon.usedItemThisTurn = true
	battle.add("-enditem", pokemon, JS.getp(item, "name"), "[from] move: Phantom Weapon")
	battle.runEvent("AfterUseItem", pokemon, JS.NULL, JS.NULL, item)
	pokemon.removeVolatile("phantomweapon")

static func _randfact_onTryMove_422(battle):
	battle.attrLastMove("[still]")

static func _randfact_onPrepareHit_423(battle, target = null, source = null, move = null):
	var _f1 = func(i = null):
		return (not (i == "Stellar"))
	JS.setp(move, "type", battle.sample(JS.filter(battle.dex.types.names(), _f1)))
	battle.add("-anim", source, "Nasty Plot", source)
	battle.add("-anim", source, "Head Smash", target)

static func _vengefulmood_basePowerCallback_424(battle, pokemon = null):
	return JS.min_(140, (60 + (20 * pokemon.timesAttacked)))

static func _vengefulmood_onTryMove_425(battle):
	battle.attrLastMove("[still]")

static func _vengefulmood_onPrepareHit_426(battle, target = null, source = null):
	battle.add("-anim", source, "Aura Sphere", source)

static func _stinkbomb_onTryMove_427(battle):
	battle.attrLastMove("[still]")

static func _stinkbomb_onPrepareHit_428(battle, target = null, source = null):
	battle.add("-anim", source, "Population Bomb", target)
	battle.add("-anim", source, "Venoshock", target)

static func _asoulforasoul_onTryMove_429(battle):
	battle.attrLastMove("[still]")

static func _asoulforasoul_onPrepareHit_430(battle, target = null, source = null):
	battle.add("-anim", source, "Explosion", target)
	battle.add("-anim", source, "Final Gambit", target)

static func _asoulforasoul_onTry_431(battle, source = null, target = null):
	if not (source.side.faintedLastTurn):
		return false
	source.faint(source)
	if not JS.nullish(target):
		target.faint(source)

static func _risingsword_onTryMove_432(battle):
	battle.attrLastMove("[still]")

static func _risingsword_onHit_433(battle, pokemon = null):
	var success = (not not (JS.truthy(battle.boost({"atk": 1, "spe": 1}))))
	var _t1 = pokemon.addVolatile("risingsword")
	return (_t1 if JS.truthy(_t1) else success)

static func _risingsword_onStart_434(battle, target = null, source = null, effect = null):
	JS.setp(battle.effectState, "layers", 1)
	if not (JS.includes(["costar", "imposter", "psychup", "transform"], (null if JS.nullish(effect) else JS.getp(effect, "id")))):
		battle.add("-start", target, "move: Rising Sword")

static func _risingsword_onRestart_435(battle, target = null, source = null, effect = null):
	if (JS.to_num(JS.getp(battle.effectState, "layers")) >= 3):
		return false
	JS.setp(battle.effectState, "layers", JS.to_num(JS.getp(battle.effectState, "layers")) + 1)
	if not (JS.includes(["costar", "imposter", "psychup", "transform"], (null if JS.nullish(effect) else JS.getp(effect, "id")))):
		battle.add("-start", target, "move: Rising Sword")

static func _risingsword_onModifyCritRatio_436(battle, critRatio = null):
	return JS.add(critRatio, JS.getp(battle.effectState, "layers"))

static func _risingsword_onPrepareHit_437(battle, target = null, source = null):
	battle.add("-anim", source, "Focus Energy", target)
	battle.add("-anim", source, "Agility", target)

static func _sandeat_onTryMove_438(battle):
	battle.attrLastMove("[still]")

static func _sandeat_onHit_439(battle, pokemon = null):
	pokemon.addVolatile("stall")
	var types = ["Fire", "Water", "Ice", "Rock"]
	var moves = ["pyroball", "aquatail", "tripleaxel", "stoneedge"]
	var _f1 = func(i = null):
		return (not pokemon.hasType(i))
	var newType = battle.sample(JS.filter(types, _f1))
	var newMove = JS.getp(moves, JS.index_of(types, newType))
	var replacementIndex = JS.max_(JS.index_of(pokemon.moves, "dynamicpunch"), JS.index_of(pokemon.moves, "pyroball"), JS.index_of(pokemon.moves, "aquatail"), JS.index_of(pokemon.moves, "tripleaxel"), JS.index_of(pokemon.moves, "stoneedge"))
	if (replacementIndex < 0):
		return null
	var replacement = battle.dex.moves.get_(newMove)
	var replacementMove = {"move": JS.getp(replacement, "name"), "id": JS.getp(replacement, "id"), "pp": JS.getp(replacement, "pp"), "maxpp": JS.getp(replacement, "pp"), "target": JS.getp(replacement, "target"), "disabled": false, "used": false}
	JS.setp(pokemon.moveSlots, replacementIndex, replacementMove)
	JS.setp(pokemon.baseMoveSlots, replacementIndex, replacementMove)
	pokemon.addType(newType)
	battle.add("-start", pokemon, "typeadd", newType, "[from] move: SAND EAT")
	battle.add(("c:|" + PSModGen9ssbScripts.getName(((pokemon.illusion if (pokemon.illusion) else pokemon)).name) + "|omg look HE EAT"))

static func _sandeat_onPrepareHit_440(battle, pokemon = null, source = null):
	battle.add("-anim", source, "Dig", pokemon)
	battle.add("-anim", source, "Odor Sleuth", pokemon)
	battle.add("-anim", source, "Stuff Cheeks", pokemon)
	battle.add(("c:|" + PSModGen9ssbScripts.getName(((pokemon.illusion if (pokemon.illusion) else pokemon)).name) + "|he do be searching for rocks tho"))
	var _t1 = (not not (JS.truthy(battle.queue.willAct())))
	return (battle.runEvent("StallMove", pokemon) if (_t1) else _t1)

static func _eternalwish_onTryMove_441(battle):
	battle.attrLastMove("[still]")

static func _eternalwish_onPrepareHit_442(battle, source = null, target = null):
	battle.add("-anim", target, "Wish", target)
	battle.add("-anim", target, "Aromatherapy", target)
	battle.add("-anim", target, "Defog", target)

static func _eternalwish_onHit_443(battle, target = null, source = null, move = null):
	var success = false
	if ((not (JS.truthy(JS.getp(target.volatiles, "substitute")))) or (JS.getp(move, "infiltrates"))):
		success = (not not (JS.truthy(battle.boost({"evasion": -1}))))
	var removeTarget = ["reflect", "lightscreen", "auroraveil", "safeguard", "mist", "spikes", "toxicspikes", "stealthrock", "stickyweb", "gmaxsteelsurge"]
	var removeAll = ["spikes", "toxicspikes", "stealthrock", "stickyweb", "gmaxsteelsurge"]
	var _it1 = removeTarget
	var _i2 = 0
	while _i2 < _it1.size():
		var targetCondition = _it1[_i2]
		_i2 += 1
		if target.side.removeSideCondition(targetCondition):
			if not (JS.includes(removeAll, targetCondition)):
				continue
			battle.add("-sideend", target.side, JS.getp(battle.dex.conditions.get_(targetCondition), "name"), "[from] move: Eternal Wish", ("[of] " + JS.string(source)))
			success = true
	var _it3 = removeAll
	var _i4 = 0
	while _i4 < _it3.size():
		var sideCondition = _it3[_i4]
		_i4 += 1
		if source.side.removeSideCondition(sideCondition):
			battle.add("-sideend", source.side, JS.getp(battle.dex.conditions.get_(sideCondition), "name"), "[from] move: Eternal Wish", ("[of] " + JS.string(source)))
			success = true
	battle.field.clearTerrain()
	return success

static func _eternalwish_onHit_444(battle, target = null, source = null, move = null):
	battle.add("-activate", source, "move: Eternal Wish")
	var success = false
	var allies = ([] + JS.iter(source.side.pokemon) + JS.iter(((null if JS.nullish(source.side.allySide) else source.side.allySide.pokemon) if JS.truthy((null if JS.nullish(source.side.allySide) else source.side.allySide.pokemon)) else [])))
	var _it1 = allies
	var _i2 = 0
	while _i2 < _it1.size():
		var ally = _it1[_i2]
		_i2 += 1
		if (((not JS.seq(ally, source))) and (((ally.hasAbility("sapsipper")) or (((JS.truthy(JS.getp(ally.volatiles, "substitute"))) and (not (JS.getp(move, "infiltrates")))))))):
			continue
		if ally.cureStatus():
			success = true
	return success

static func _theloveofchrist_onTryMove_445(battle):
	battle.attrLastMove("[still]")

static func _theloveofchrist_onPrepareHit_446(battle, target = null, source = null):
	battle.add("-anim", source, "Morning Sun", source)
	battle.add("-anim", source, "Lovely Kiss", target)

static func _theloveofchrist_onHit_447(battle, target = null, source = null):
	target.addVolatile("attract", source)
	target.addVolatile("confusion", source)

static func _chronostasis_onPrepareHit_448(battle):
	battle.attrLastMove("[anim] Future Sight")

static func _chronostasis_onAfterMoveSecondarySelf_449(battle, pokemon = null, target = null, move = null):
	if ((((not (target)) or (target.fainted))) or ((JS.to_num(target.hp) <= 0))):
		var stats = []
		var stat = null
		for _k1 in JS.keys(target.boosts):
			stat = _k1
			if (((stat == "accuracy")) or ((stat == "evasion"))):
				continue
			if (JS.to_num(JS.getp(target.boosts, stat)) < 6):
				stats.append(stat)
		if JS.truthy(stats.size()):
			var randomStat = battle.sample(stats)
			battle.boost({JS.key(randomStat): 2}, pokemon, pokemon, move)

static func _symphonieduzero_onTryMove_450(battle):
	battle.attrLastMove("[still]")

static func _symphonieduzero_onPrepareHit_451(battle, target = null, source = null):
	battle.add("-anim", source, "Alluring Voice", target)

static func _symphonieduzero_onStart_452(battle, pokemon = null):
	battle.add("-start", pokemon, "Symphonie du Zéro")

static func _symphonieduzero_onResidual_453(battle, pokemon = null):
	battle.damage(JS.div(pokemon.baseMaxhp, 8))

static func _symphonieduzero_onEnd_454(battle, pokemon = null):
	battle.add("-end", pokemon, "Symphonie du Zéro")

static func _dillydally_onTryMove_455(battle):
	battle.attrLastMove("[still]")

static func _dillydally_onPrepareHit_456(battle, target = null, source = null):
	battle.add("-anim", source, "Volt Tackle", source)
	battle.add("-anim", source, "Extreme Speed", target)

static func _dillydally_onModifyType_457(battle, move = null, pokemon = null):
	var type = JS.getp(pokemon.getTypes(), (pokemon.getTypes().size() - 1))
	if (((type == "Bird")) or ((type == null))):
		type = "???"
	if (type == "Stellar"):
		type = JS.getp(pokemon.getTypes(), (pokemon.getTypes(false, true).size() - 1))
	JS.setp(move, "type", type)

static func _dillydally_onHit_458(battle, target = null, source = null, move = null):
	var stats = []
	var boost = {}
	var statPlus = null
	for _k1 in JS.keys(source.boosts):
		statPlus = _k1
		if (((statPlus == "accuracy")) or ((statPlus == "evasion"))):
			continue
		if (JS.to_num(JS.getp(source.boosts, statPlus)) < 6):
			stats.append(statPlus)
	var randomStat = (battle.sample(stats) if JS.truthy(stats.size()) else null)
	if randomStat:
		JS.setp(boost, randomStat, 1)
	battle.boost(boost, source, source)

static func _myboys_onTryMove_459(battle):
	battle.attrLastMove("[still]")

static func _myboys_onPrepareHit_460(battle, target = null, source = null):
	var varMoves = ["Feather Dance", "Growl", "Rain Dance", "Sunny Day", "Tailwind", "Taunt", "Will-O-Wisp"]
	var move1 = battle.sample(varMoves)
	var _f1 = func(i = null):
		return (not JS.seq(i, move1))
	var move2 = battle.sample(JS.filter(varMoves, _f1))
	battle.add("-message", ("Fletchling used " + move1 + "!"))
	battle.actions.useMove(move1, source)
	battle.add("-message", ("Taillow used " + move2 + "!"))
	battle.actions.useMove(move2, source)
	battle.add("-message", "Talonflame attacked!")
	battle.add("-anim", source, "U-Turn", target)

static func _firststrike_onTryMove_461(battle):
	battle.attrLastMove("[still]")

static func _firststrike_onPrepareHit_462(battle, target = null, source = null):
	battle.add("-anim", source, "Fake Out", target)

static func _firststrike_onTry_463(battle, source = null):
	if (JS.to_num(source.activeMoveActions) > 1):
		battle.hint("First Strike only works on your first turn out.")
		return false

static func _firststrike_onAfterMoveSecondarySelf_464(battle, pokemon = null, target = null, move = null):
	var boost = 2
	var typeMod = JS.getp(target.getMoveHitData(move), "typeMod")
	if (typeMod > 0):
		boost = 3
	elif (typeMod < 0):
		boost = 1
	battle.boost({"atk": boost}, pokemon, pokemon, move)

static func _yourcripplinginterest_onTryMove_465(battle):
	battle.attrLastMove("[still]")

static func _yourcripplinginterest_onPrepareHit_466(battle, target = null, source = null):
	battle.add("-anim", source, "Esper Wing", target)
	battle.add("-anim", source, "Defog", source)

static func _yourcripplinginterest_onHit_467(battle, target = null, source = null, move = null):
	var success = false
	if ((not (JS.truthy(JS.getp(target.volatiles, "substitute")))) or (JS.getp(move, "infiltrates"))):
		success = (not not (target.trySetStatus("tox", source)))
	var removeTarget = ["reflect", "lightscreen", "auroraveil", "safeguard", "mist", "spikes", "toxicspikes", "stealthrock", "stickyweb", "gmaxsteelsurge"]
	var removeAll = ["spikes", "toxicspikes", "stealthrock", "stickyweb", "gmaxsteelsurge"]
	var _it1 = removeTarget
	var _i2 = 0
	while _i2 < _it1.size():
		var targetCondition = _it1[_i2]
		_i2 += 1
		if target.side.removeSideCondition(targetCondition):
			if not (JS.includes(removeAll, targetCondition)):
				continue
			battle.add("-sideend", target.side, JS.getp(battle.dex.conditions.get_(targetCondition), "name"), "[from] move: Your Crippling Interest", ("[of] " + JS.string(source)))
			success = true
	var _it3 = removeAll
	var _i4 = 0
	while _i4 < _it3.size():
		var sideCondition = _it3[_i4]
		_i4 += 1
		if source.side.removeSideCondition(sideCondition):
			battle.add("-sideend", source.side, JS.getp(battle.dex.conditions.get_(sideCondition), "name"), "[from] move: Your Crippling Interest", ("[of] " + JS.string(source)))
			success = true
	battle.field.clearTerrain()
	return success

static func _buildingcharacter_basePowerCallback_468(battle, pokemon = null, target = null, move = null):
	if (null if JS.nullish(target) else target.terastallized):
		battle.debug("BP doubled from tera")
		return (JS.getp(move, "basePower") * 2)
	return JS.getp(move, "basePower")

static func _buildingcharacter_onModifyPriority_469(battle, priority = null, pokemon = null, target = null, move = null):
	if (null if JS.nullish(target) else target.terastallized):
		return 0

static func _buildingcharacter_onTryMove_470(battle):
	battle.attrLastMove("[still]")

static func _buildingcharacter_onPrepareHit_471(battle, target = null, source = null):
	if (null if JS.nullish(target) else target.terastallized):
		battle.add("-anim", source, "Block", target)
	battle.add("-anim", source, "Wicked Blow", target)

static func _buildingcharacter_onHit_472(battle, pokemon = null, source = null):
	if (null if JS.nullish(pokemon) else pokemon.terastallized):
		battle.add(("c:|" + PSModGen9ssbScripts.getName(((source.illusion if (source.illusion) else source)).name) + "|lol never do that ever again thanks"))
		battle.add("custom", "-endterastallize", pokemon)
		JS.del(pokemon, "terastallized")
		var details = pokemon.getUpdatedDetails()
		battle.add("detailschange", pokemon, details)

static func _virtualavatar_onTryMove_473(battle):
	battle.attrLastMove("[still]")

static func _virtualavatar_onTry_474(battle, source = null):
	if (JS.getp(source.species, "name") == "Zeraora"):
		return null
	battle.hint("Only Zeraora can use this move.")
	battle.attrLastMove("[still]")
	battle.add("-fail", source, "move: Virtual Avatar")
	return JS.NULL

static func _virtualavatar_onPrepareHit_475(battle, target = null, source = null):
	battle.add("-anim", source, "Morning Sun", source)
	battle.add("-anim", source, "Seed Flare", target)

static func _virtualavatar_onHit_476(battle, target = null, source = null):
	PSModGen9ssbScripts.changeSet(battle, target, JS.getp(PSModsGen9ssbRandomTeamsMod.ssbSets, "Vistar-Idol"), true)
	battle.add(("c:|" + PSModGen9ssbScripts.getName(((source.illusion if (source.illusion) else source)).name) + "|Finally, I'm making my debut"))
	if JS.truthy(JS.getp(source.volatiles, "substitute")):
		return null
	if (((JS.to_num(source.hp) <= JS.div(source.maxhp, 4))) or (JS.seq(source.maxhp, 1))):
		battle.add("-fail", source, "move: Substitute", "[weak]")
	else:
		source.addVolatile("substitute")
		battle.directDamage(JS.div(source.maxhp, 4))

static func _gracideasblessing_onTryMove_477(battle):
	battle.attrLastMove("[still]")

static func _gracideasblessing_onPrepareHit_478(battle, target = null, source = null):
	battle.add("-anim", source, "Morning Sun", source)
	battle.add("-anim", source, "Seed Flare", target)

static func _gracideasblessing_onStart_479(battle, pokemon = null, source = null):
	JS.setp(battle.effectState, "hp", JS.div(source.maxhp, 2))

static func _gracideasblessing_onSwitchIn_480(battle, target = null):
	if not (target.fainted):
		target.addVolatile("aquaring", target)

static func _gracideasblessing_onEnd_481(battle, target = null):
	if ((target) and (not (target.fainted))):
		battle.heal(JS.getp(battle.effectState, "hp"), target, target)

static func _fruitfullongbow_onEffectiveness_482(battle, typeMod = null, target = null, type = null, move = null):
	return (typeMod + battle.dex.getEffectiveness("Dragon", type))

static func _fruitfullongbow_onModifyMove_483(battle, move = null, pokemon = null, target = null):
	if (pokemon.getStat("atk") > pokemon.getStat("spa")):
		JS.setp(move, "overrideOffensiveStat", "atk")

static func _fruitfullongbow_onTryMove_484(battle, attacker = null, defender = null, move = null):
	if attacker.removeVolatile(JS.getp(move, "id")):
		battle.attrLastMove("[still]")
		battle.add("-anim", attacker, "Signal Beam", defender)
		battle.add("-anim", attacker, "Twister", defender)
		battle.add("-anim", attacker, "Psycho Cut", defender)
		return null
	battle.add("-anim", attacker, "Tailwind", attacker)
	battle.add("-message", (attacker.name + " whipped up an intense whirlwind and began to glow a vivine green!"))
	if JS.getp(attacker.getItem(), "isBerry"):
		attacker.eatItem(true)
		battle.heal(JS.div(attacker.maxhp, 4), attacker)
	if JS.includes(["sunnyday", "desolateland"], attacker.effectiveWeather()):
		battle.attrLastMove("[still]")
		battle.add("-anim", attacker, "Signal Beam", defender)
		battle.add("-anim", attacker, "Twister", defender)
		battle.add("-anim", attacker, "Psycho Cut", defender)
		return null
	if not (JS.truthy(battle.runEvent("ChargeMove", attacker, defender, move))):
		return null
	attacker.addVolatile("twoturnmove", defender)
	return JS.NULL

static func _torrentialdrain_onTryMove_485(battle):
	battle.attrLastMove("[still]")

static func _torrentialdrain_onPrepareHit_486(battle, target = null, source = null):
	battle.add("-anim", source, "Aqua Ring", source)
	battle.add("-anim", source, "Origin Pulse", target)
	battle.add("-anim", source, "Parabolic Charge", target)

static func _perfectmimic_onTryMove_487(battle):
	battle.attrLastMove("[anim] Endure")

static func _perfectmimic_onStart_488(battle, target = null):
	battle.add("-singleturn", target, "move: Endure")

static func _perfectmimic_onDamage_489(battle, damage = null, target = null, source = null, effect = null):
	if ((null if JS.nullish(effect) else JS.getp(effect, "effectType")) == "Move"):
		JS.setp(battle.effectState, "move", JS.getp(effect, "id"))
		if (damage >= JS.to_num(target.hp)):
			battle.add("-activate", target, "move: Endure")
			return (target.hp - 1)

static func _perfectmimic_onSourceAfterMove_490(battle, target = null, source = null):
	if ((JS.seq(target, JS.getp(battle.effectState, "target"))) or ((not JS.seq(source, JS.getp(battle.effectState, "target"))))):
		return null
	if ((not (JS.truthy(target.hp))) or (not (JS.truthy(JS.getp(battle.effectState, "move"))))):
		return null
	var move = battle.dex.getActiveMove(JS.getp(battle.effectState, "move"))
	if ((((JS.getp(move, "isZ")) or (JS.getp(move, "isMax")))) or ((JS.getp(move, "category") == "Status"))):
		return null
	battle.add("-message", (source.name + " tried to copy the move!"))
	battle.add("-anim", source, "Me First", target)
	JS.setp(move, "overrideOffensiveStat", "atk")
	battle.actions.useMove(move, source, {"target": target})
	JS.del(battle.effectState, "move")

static func _perfectmimic_onBasePower_491(battle):
	return battle.chainModify(1.5)

static func _scorchingtruth_onTryMove_492(battle):
	battle.attrLastMove("[still]")

static func _scorchingtruth_onPrepareHit_493(battle, target = null, source = null):
	battle.add("-anim", source, "Focus Energy", source)
	battle.add("-anim", source, "Fusion Flare", target)

static func _scorchingtruth_onBasePower_494(battle, basePower = null, source = null, target = null, move = null):
	if (target.runEffectiveness(move) < 0):
		battle.debug("Scorching truth resisted buff")
		return battle.chainModify(1.75)

static func _topkek_onTryMove_495(battle):
	battle.attrLastMove("[still]")

static func _topkek_onPrepareHit_496(battle, target = null, source = null):
	battle.add("-anim", source, "Thief", target)
	battle.add("-anim", source, "Trick", target)
	battle.add("-anim", source, "Nasty Plot", source)

static func _topkek_onAfterHit_497(battle, target = null, source = null, move = null):
	if JS.truthy(source.hp):
		if not (target.hasItem("Miracle Seed")):
			var item = target.takeItem()
			if item:
				battle.add("-enditem", target, JS.getp(item, "name"), "[from] move: top kek", ("[of] " + JS.string(source)))
				target.setItem("Miracle Seed", source, move)

static func _whiteout_onTryMove_498(battle):
	battle.attrLastMove("[still]")

static func _whiteout_onPrepareHit_499(battle, target = null, source = null):
	battle.add("-anim", source, "Weather Ball", target)
	battle.add("-anim", source, "Snowscape", source)

static func _whiteout_onHit_500(battle, target = null, source = null):
	battle.field.setWeather("snowscape")
	if JS.truthy(target.setAbility("normalize")):
		battle.add("-ability", target, "Normalize", "[from] move: Whiteout")
	battle.add(("c:|" + PSModGen9ssbScripts.getName(((source.illusion if (source.illusion) else source)).name) + "|A blank canvas."))

static func _tagyoureit_onTryMove_501(battle):
	battle.attrLastMove("[still]")

static func _tagyoureit_onPrepareHit_502(battle, target = null, source = null):
	battle.add("-anim", source, "Baton Pass", target)

static func _tagyoureit_onSwitchIn_503(battle, target = null):
	if ((target) and (not (target.fainted))):
		battle.add("-anim", target, "Baton Pass", target)
		target.addVolatile("focusenergy")
		battle.boost({"spe": 1}, target, JS.getp(battle.effectState, "source"), battle.dex.getActiveMove("tagyoureit"))
		target.side.removeSlotCondition(target, "tagyoureit")

static func _highground_onHit_504(battle, target = null, source = null, move = null):
	if (JS.to_num(JS.getp(battle.dex.species.get_(source.species), "heightm")) > JS.to_num(JS.getp(battle.dex.species.get_(target.species), "heightm"))):
		battle.boost({"spa": 1}, source)

static func _highground_onTryMove_505(battle):
	battle.attrLastMove("[still]")

static func _highground_onPrepareHit_506(battle, target = null, source = null):
	battle.add("-anim", source, "Dragon Ascent", target)
	battle.add("-anim", source, "Scorching Sands", target)

static func _dudurafish_onTryMove_507(battle):
	battle.attrLastMove("[still]")

static func _dudurafish_onPrepareHit_508(battle, target = null, source = null):
	battle.add("-anim", target, "Recover", source)
	battle.add("-anim", target, "Aqua Ring", source)

static func _dudurafish_onHit_509(battle, pokemon = null):
	var didSomething = null
	if pokemon.hasType("Water"):
		didSomething = (not not (JS.truthy(battle.heal(battle.modify(pokemon.baseMaxhp, 1, 2)))))
		didSomething = ((pokemon.cureStatus()) or (didSomething))
	else:
		didSomething = (not not (JS.truthy(battle.heal(battle.modify(pokemon.baseMaxhp, 1, 4)))))
	var _t1 = pokemon.addVolatile("aquaring")
	didSomething = (_t1 if JS.truthy(_t1) else didSomething)
	return didSomething

static func _shitpost_onTryMove_510(battle, pokemon = null, target = null, move = null):
	battle.attrLastMove("[still]")
	if battle.randomChance(1, 256):
		battle.add("-fail", pokemon)
		battle.add("-message", "(In Gen 1, moves with 100% accuracy have a 1/256 chance to miss.)")
		return false

static func _shitpost_onPrepareHit_511(battle, target = null, source = null):
	battle.add("-anim", source, "Hex", target)

static func _shitpost_onHit_512(battle, target = null, source = null, move = null):
	if not (JS.truthy(JS.getp(target.volatiles, "confusion"))):
		target.addVolatile("confusion", source, move)
	target.trySetStatus("par", source, move)

static func _tsignore_onTryMove_513(battle):
	battle.attrLastMove("[still]")

static func _tsignore_onPrepareHit_514(battle, target = null, source = null):
	battle.add("-anim", source, "Conversion", source)
	battle.add("-anim", source, "Techno Blast", target)

static func _tsignore_onModifyMove_515(battle, move = null, pokemon = null, target = null):
	if (pokemon.getStat("atk", false, true) > pokemon.getStat("spa", false, true)):
		JS.setp(move, "category", "Physical")

static func _tsignore_onModifyType_516(battle, move = null, pokemon = null):
	if (((JS.getp(pokemon.species, "baseSpecies") == "Meloetta")) and (pokemon.terastallized)):
		JS.setp(move, "type", "Stellar")

static func _solarsummon_onPrepareHit_517(battle):
	battle.attrLastMove("[anim] Sunny Day")

static func _solarsummon_onHit_518(battle, pokemon = null):
	var success = false
	if battle.field.setWeather("sunnyday"):
		success = true
	if not (JS.truthy(JS.getp(pokemon.volatiles, "substitute"))):
		if (((JS.to_num(pokemon.hp) <= JS.div(pokemon.maxhp, 4))) or (JS.seq(pokemon.maxhp, 1))):
			battle.add("-fail", pokemon, "move: Substitute", "[weak]")
		else:
			pokemon.addVolatile("substitute")
			battle.directDamage(JS.div(pokemon.maxhp, 4))
			success = true
	return success

static func _darkestnight_onTryMove_519(battle):
	battle.attrLastMove("[still]")

static func _darkestnight_onPrepareHit_520(battle, target = null, source = null):
	battle.add("-anim", source, "Foul Play", target)

static func _bleakwindstorm_onModifyMove_521(battle, move = null, pokemon = null, target = null):
	if ((target) and (JS.includes(["raindance", "primordialsea", "stormsurge"], target.effectiveWeather()))):
		JS.setp(move, "accuracy", true)

static func _dig_onImmunity_522(battle, type = null, pokemon = null):
	if (((((type == "sandstorm")) or ((type == "deserteddunes")))) or ((type == "hail"))):
		return false

static func _dig_onInvulnerability_523(battle, target = null, source = null, move = null):
	if JS.includes(["earthquake", "magnitude"], JS.getp(move, "id")):
		return null
	return false

static func _dig_onSourceModifyDamage_524(battle, damage = null, source = null, target = null, move = null):
	if ((JS.seq(JS.getp(move, "id"), "earthquake")) or (JS.seq(JS.getp(move, "id"), "magnitude"))):
		return battle.chainModify(2)

static func _dive_onImmunity_525(battle, type = null, pokemon = null):
	if (((((type == "sandstorm")) or ((type == "deserteddunes")))) or ((type == "hail"))):
		return false

static func _dive_onInvulnerability_526(battle, target = null, source = null, move = null):
	if JS.includes(["surf", "whirlpool"], JS.getp(move, "id")):
		return null
	return false

static func _dive_onSourceModifyDamage_527(battle, damage = null, source = null, target = null, move = null):
	if ((JS.seq(JS.getp(move, "id"), "surf")) or (JS.seq(JS.getp(move, "id"), "whirlpool"))):
		return battle.chainModify(2)

static func _dreameater_onTryImmunity_528(battle, target = null):
	return ((JS.seq(target.status, "slp")) or (target.hasAbility(["comatose", "mensiscage"])))

static func _electroshot_onTryMove_529(battle, attacker = null, defender = null, move = null):
	if attacker.removeVolatile(JS.getp(move, "id")):
		return null
	battle.add("-prepare", attacker, JS.getp(move, "name"))
	battle.boost({"spa": 1}, attacker, attacker, move)
	if JS.includes(["raindance", "primordialsea", "stormsurge"], attacker.effectiveWeather()):
		battle.attrLastMove("[still]")
		battle.addMove("-anim", attacker, JS.getp(move, "name"), defender)
		return null
	if not (JS.truthy(battle.runEvent("ChargeMove", attacker, defender, move))):
		return null
	attacker.addVolatile("twoturnmove", defender)
	return JS.NULL

static func _hex_basePowerCallback_530(battle, pokemon = null, target = null, move = null):
	if ((JS.truthy(target.status)) or (target.hasAbility(["comatose", "mensiscage"]))):
		battle.debug("BP doubled from status condition")
		return (JS.getp(move, "basePower") * 2)
	return JS.getp(move, "basePower")

static func _hurricane_onModifyMove_531(battle, move = null, pokemon = null, target = null):
	var _sw1 = (null if JS.nullish(target) else target.effectiveWeather())
	if JS.seq(_sw1, "raindance") or JS.seq(_sw1, "primordialsea") or JS.seq(_sw1, "stormsurge"):
		JS.setp(move, "accuracy", true)
	elif JS.seq(_sw1, "sunnyday") or JS.seq(_sw1, "desolateland"):
		JS.setp(move, "accuracy", 50)

static func _infernalparade_basePowerCallback_532(battle, pokemon = null, target = null, move = null):
	if ((JS.truthy(target.status)) or (target.hasAbility(["comatose", "mensiscage"]))):
		return (JS.getp(move, "basePower") * 2)
	return JS.getp(move, "basePower")

static func _ingrain_onStart_533(battle, pokemon = null):
	battle.add("-start", pokemon, "move: Ingrain")

static func _ingrain_onResidual_534(battle, pokemon = null):
	battle.heal(JS.div(pokemon.baseMaxhp, 16))

static func _ingrain_onTrapPokemon_535(battle, pokemon = null):
	pokemon.tryTrap()

static func _ingrain_onDragOut_536(battle, pokemon = null, source = null, move = null):
	var _t2 = (source)
	if _t2:
		var _t1 = battle.queue.willMove(source)
		_t2 = JS.seq((null if JS.nullish(_t1) else JS.getp(_t1, "moveid")), "protectoroftheskies")
	if _t2:
		return null
	battle.add("-activate", pokemon, "move: Ingrain")
	return JS.NULL

static func _mistyterrain_durationCallback_537(battle, source = null, effect = null):
	if (null if JS.nullish(source) else source.hasItem("terrainextender")):
		return 8
	return 5

static func _mistyterrain_onSetStatus_538(battle, status = null, target = null, source = null, effect = null):
	if ((not (target.isGrounded())) or (JS.truthy(target.isSemiInvulnerable()))):
		return null
	if ((JS.truthy(effect)) and (((JS.getp((effect), "status")) or (JS.seq(JS.getp(effect, "id"), "yawn"))))):
		battle.add("-activate", target, "move: Misty Terrain")
	return false

static func _mistyterrain_onTryHit_539(battle, target = null, source = null, effect = null):
	if ((null if JS.nullish(effect) else JS.getp(effect, "name")) == "Puffy Spiky Destruction"):
		battle.add("-activate", target, "move: Misty Terrain")
		return JS.NULL

static func _mistyterrain_onTryAddVolatile_540(battle, status = null, target = null, source = null, effect = null):
	if ((not (target.isGrounded())) or (JS.truthy(target.isSemiInvulnerable()))):
		return null
	if JS.seq(JS.getp(status, "id"), "confusion"):
		if (((JS.getp(effect, "effectType") == "Move")) and (not (JS.truthy(JS.getp(effect, "secondaries"))))):
			battle.add("-activate", target, "move: Misty Terrain")
		return JS.NULL

static func _mistyterrain_onBasePower_541(battle, basePower = null, attacker = null, defender = null, move = null):
	if (((((JS.getp(move, "type") == "Dragon")) and (defender.isGrounded()))) and (not (JS.truthy(defender.isSemiInvulnerable())))):
		battle.debug("misty terrain weaken")
		return battle.chainModify(0.5)

static func _mistyterrain_onFieldStart_542(battle, field = null, source = null, effect = null):
	if ((null if JS.nullish(effect) else JS.getp(effect, "effectType")) == "Ability"):
		battle.add("-fieldstart", "move: Misty Terrain", ("[from] ability: " + JS.getp(effect, "name")), ("[of] " + JS.string(source)))
	else:
		battle.add("-fieldstart", "move: Misty Terrain")

static func _mistyterrain_onFieldEnd_543(battle):
	battle.add("-fieldend", "Misty Terrain")

static func _moonlight_onHit_544(battle, pokemon = null):
	var factor = 0.5
	var _sw1 = pokemon.effectiveWeather()
	if JS.seq(_sw1, "sunnyday") or JS.seq(_sw1, "desolateland"):
		factor = 0.667
	elif JS.seq(_sw1, "raindance") or JS.seq(_sw1, "primordialsea") or JS.seq(_sw1, "stormsurge") or JS.seq(_sw1, "sandstorm") or JS.seq(_sw1, "deserteddunes") or JS.seq(_sw1, "hail") or JS.seq(_sw1, "snowscape"):
		factor = 0.25
	var success = (not not (JS.truthy(battle.heal(battle.modify(pokemon.maxhp, factor)))))
	if not (success):
		battle.add("-fail", pokemon, "heal")
		return battle.NOT_FAIL
	return success

static func _morningsun_onHit_545(battle, pokemon = null):
	var factor = 0.5
	var _sw1 = pokemon.effectiveWeather()
	if JS.seq(_sw1, "sunnyday") or JS.seq(_sw1, "desolateland"):
		factor = 0.667
	elif JS.seq(_sw1, "raindance") or JS.seq(_sw1, "primordialsea") or JS.seq(_sw1, "stormsurge") or JS.seq(_sw1, "sandstorm") or JS.seq(_sw1, "deserteddunes") or JS.seq(_sw1, "hail") or JS.seq(_sw1, "snowscape"):
		factor = 0.25
	var success = (not not (JS.truthy(battle.heal(battle.modify(pokemon.maxhp, factor)))))
	if not (success):
		battle.add("-fail", pokemon, "heal")
		return battle.NOT_FAIL
	return success

static func _nightmare_onStart_546(battle, pokemon = null):
	if (((not JS.seq(pokemon.status, "slp"))) and (not (pokemon.hasAbility(["comatose", "mensiscage"])))):
		return false
	battle.add("-start", pokemon, "Nightmare")

static func _nightmare_onResidual_547(battle, pokemon = null):
	battle.damage(JS.div(pokemon.baseMaxhp, 4))

static func _psychicterrain_durationCallback_548(battle, source = null, effect = null):
	if (null if JS.nullish(source) else source.hasItem("terrainextender")):
		return 8
	return 5

static func _psychicterrain_onTryHit_549(battle, target = null, source = null, effect = null):
	if ((((JS.truthy(effect)) and ((((JS.to_num(JS.getp(effect, "priority")) <= 0.1)) or ((JS.getp(effect, "target") == "self")))))) and ((not (JS.getp(effect, "name") == "Puffy Spiky Destruction")))):
		return null
	if ((JS.truthy(target.isSemiInvulnerable())) or (target.isAlly(source))):
		return null
	if not (target.isGrounded()):
		var baseMove = battle.dex.moves.get_(JS.getp(effect, "id"))
		if (JS.to_num(JS.getp(baseMove, "priority")) > 0):
			battle.hint("Psychic Terrain doesn't affect airborne Pokémon.")
		return null
	battle.add("-activate", target, "move: Psychic Terrain")
	return JS.NULL

static func _psychicterrain_onBasePower_550(battle, basePower = null, attacker = null, defender = null, move = null):
	if (((((JS.getp(move, "type") == "Psychic")) and (attacker.isGrounded()))) and (not (JS.truthy(attacker.isSemiInvulnerable())))):
		battle.debug("psychic terrain boost")
		return battle.chainModify([5325, 4096])

static func _psychicterrain_onFieldStart_551(battle, field = null, source = null, effect = null):
	if ((null if JS.nullish(effect) else JS.getp(effect, "effectType")) == "Ability"):
		battle.add("-fieldstart", "move: Psychic Terrain", ("[from] ability: " + JS.getp(effect, "name")), ("[of] " + JS.string(source)))
	else:
		battle.add("-fieldstart", "move: Psychic Terrain")

static func _psychicterrain_onFieldEnd_552(battle):
	battle.add("-fieldend", "move: Psychic Terrain")

static func _rest_onTry_553(battle, source = null):
	if ((JS.seq(source.status, "slp")) or (source.hasAbility(["comatose", "mensiscage"]))):
		return false
	if JS.seq(source.hp, source.maxhp):
		battle.add("-fail", source, "heal")
		return JS.NULL
	if source.hasAbility(["insomnia", "vitalspirit"]):
		battle.add("-fail", source, ("[from] ability: " + JS.getp(source.getAbility(), "name")), ("[of] " + JS.string(source)))
		return JS.NULL

static func _sandsearstorm_onModifyMove_554(battle, move = null, pokemon = null, target = null):
	if ((target) and (JS.includes(["raindance", "primordialsea", "stormsurge"], target.effectiveWeather()))):
		JS.setp(move, "accuracy", true)

static func _shoreup_onHit_555(battle, pokemon = null):
	var factor = 0.5
	if battle.field.isWeather(["sandstorm", "deserteddunes"]):
		factor = 0.667
	var success = (not not (JS.truthy(battle.heal(battle.modify(pokemon.maxhp, factor)))))
	if not (success):
		battle.add("-fail", pokemon, "heal")
		return battle.NOT_FAIL
	return success

static func _sleeptalk_onTry_556(battle, source = null):
	return ((JS.seq(source.status, "slp")) or (source.hasAbility(["comatose", "mensiscage"])))

static func _snore_onTry_557(battle, source = null):
	return ((JS.seq(source.status, "slp")) or (source.hasAbility(["comatose", "mensiscage"])))

static func _solarbeam_onBasePower_558(battle, basePower = null, pokemon = null, target = null):
	var weakWeathers = ["raindance", "primordialsea", "stormsurge", "sandstorm", "deserteddunes", "hail", "snowscape"]
	if JS.includes(weakWeathers, pokemon.effectiveWeather()):
		battle.debug("weakened by weather")
		return battle.chainModify(0.5)

static func _solarblade_onBasePower_559(battle, basePower = null, pokemon = null, target = null):
	var weakWeathers = ["raindance", "primordialsea", "stormsurge", "sandstorm", "deserteddunes", "hail", "snowscape"]
	if JS.includes(weakWeathers, pokemon.effectiveWeather()):
		battle.debug("weakened by weather")
		return battle.chainModify(0.5)

static func _stickyweb_onSideStart_560(battle, side = null):
	battle.add("-sidestart", side, "move: Sticky Web")

static func _stickyweb_onSwitchIn_561(battle, pokemon = null):
	if ((((not (pokemon.isGrounded())) or (pokemon.hasItem("heavydutyboots")))) or (pokemon.hasAbility("eternalgenerator"))):
		return null
	battle.add("-activate", pokemon, "move: Sticky Web")
	battle.boost({"spe": -1}, pokemon, JS.getp(pokemon.side.foe.active, 0), battle.dex.getActiveMove("stickyweb"))

static func _synthesis_onHit_562(battle, pokemon = null):
	var factor = 0.5
	var _sw1 = pokemon.effectiveWeather()
	if JS.seq(_sw1, "sunnyday") or JS.seq(_sw1, "desolateland"):
		factor = 0.667
	elif JS.seq(_sw1, "raindance") or JS.seq(_sw1, "primordialsea") or JS.seq(_sw1, "stormsurge") or JS.seq(_sw1, "sandstorm") or JS.seq(_sw1, "deserteddunes") or JS.seq(_sw1, "hail") or JS.seq(_sw1, "snowscape"):
		factor = 0.25
	var success = (not not (JS.truthy(battle.heal(battle.modify(pokemon.maxhp, factor)))))
	if not (success):
		battle.add("-fail", pokemon, "heal")
		return battle.NOT_FAIL
	return success

static func _thunder_onModifyMove_563(battle, move = null, pokemon = null, target = null):
	var _sw1 = (null if JS.nullish(target) else target.effectiveWeather())
	if JS.seq(_sw1, "raindance") or JS.seq(_sw1, "primordialsea") or JS.seq(_sw1, "stormsurge"):
		JS.setp(move, "accuracy", true)
	elif JS.seq(_sw1, "sunnyday") or JS.seq(_sw1, "desolateland"):
		JS.setp(move, "accuracy", 50)

static func _wakeupslap_basePowerCallback_564(battle, pokemon = null, target = null, move = null):
	if ((JS.seq(target.status, "slp")) or (target.hasAbility(["comatose", "mensiscage"]))):
		battle.debug("BP doubled on sleeping target")
		return (JS.getp(move, "basePower") * 2)
	return JS.getp(move, "basePower")

static func _weatherball_onModifyType_565(battle, move = null, pokemon = null):
	var _sw1 = pokemon.effectiveWeather()
	if JS.seq(_sw1, "sunnyday") or JS.seq(_sw1, "desolateland"):
		JS.setp(move, "type", "Fire")
	elif JS.seq(_sw1, "raindance") or JS.seq(_sw1, "primordialsea") or JS.seq(_sw1, "stormsurge"):
		JS.setp(move, "type", "Water")
	elif JS.seq(_sw1, "sandstorm") or JS.seq(_sw1, "deserteddunes"):
		JS.setp(move, "type", "Rock")
	elif JS.seq(_sw1, "hail") or JS.seq(_sw1, "snowscape"):
		JS.setp(move, "type", "Ice")

static func _weatherball_onModifyMove_566(battle, move = null, pokemon = null):
	var _sw1 = pokemon.effectiveWeather()
	if JS.seq(_sw1, "sunnyday") or JS.seq(_sw1, "desolateland") or JS.seq(_sw1, "raindance") or JS.seq(_sw1, "primordialsea") or JS.seq(_sw1, "stormsurge") or JS.seq(_sw1, "sandstorm") or JS.seq(_sw1, "deserteddunes") or JS.seq(_sw1, "hail") or JS.seq(_sw1, "snowscape"):
		JS.setp(move, "basePower", JS.getp(move, "basePower") * 2)
	battle.debug(("BP: " + JS.string(JS.getp(move, "basePower"))))

static func _wildboltstorm_onModifyMove_567(battle, move = null, pokemon = null, target = null):
	if ((target) and (JS.includes(["raindance", "primordialsea", "stormsurge"], target.effectiveWeather()))):
		JS.setp(move, "accuracy", true)

static func _gravity_durationCallback_568(battle, source = null, effect = null):
	if (null if JS.nullish(source) else source.hasAbility("persistent")):
		battle.add("-activate", source, "ability: Persistent", "[move] Gravity")
		return 7
	return 5

static func _gravity_onFieldStart_569(battle, target = null, source = null):
	if (null if JS.nullish(source) else source.hasAbility("persistent")):
		battle.add("-fieldstart", "move: Gravity", "[persistent]")
	else:
		battle.add("-fieldstart", "move: Gravity")
	var _it1 = battle.getAllActive()
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		var applies = false
		if ((pokemon.removeVolatile("bounce")) or (pokemon.removeVolatile("fly"))):
			applies = true
			battle.queue.cancelMove(pokemon)
			pokemon.removeVolatile("twoturnmove")
		if JS.truthy(JS.getp(pokemon.volatiles, "skydrop")):
			applies = true
			battle.queue.cancelMove(pokemon)
			if JS.truthy(JS.getp(JS.getp(pokemon.volatiles, "skydrop"), "source")):
				battle.add("-end", JS.getp(JS.getp(pokemon.volatiles, "twoturnmove"), "source"), "Sky Drop", "[interrupt]")
			pokemon.removeVolatile("skydrop")
			pokemon.removeVolatile("twoturnmove")
		if JS.truthy(JS.getp(pokemon.volatiles, "magnetrise")):
			applies = true
			JS.del(pokemon.volatiles, "magnetrise")
		if JS.truthy(JS.getp(pokemon.volatiles, "riseabove")):
			applies = true
			JS.del(pokemon.volatiles, "riseabove")
		if JS.truthy(JS.getp(pokemon.volatiles, "telekinesis")):
			applies = true
			JS.del(pokemon.volatiles, "telekinesis")
		if applies:
			battle.add("-activate", pokemon, "move: Gravity")

static func _gravity_onModifyAccuracy_570(battle, accuracy = null):
	if (not (JS.type_of(accuracy) == "number")):
		return null
	return battle.chainModify([6840, 4096])

static func _gravity_onDisableMove_571(battle, pokemon = null):
	var _it1 = pokemon.moveSlots
	var _i2 = 0
	while _i2 < _it1.size():
		var moveSlot = _it1[_i2]
		_i2 += 1
		if JS.truthy(JS.getp(JS.getp(battle.dex.moves.get_(JS.getp(moveSlot, "id")), "flags"), "gravity")):
			pokemon.disableMove(JS.getp(moveSlot, "id"))

static func _gravity_onBeforeMove_572(battle, pokemon = null, target = null, move = null):
	if ((JS.truthy(JS.getp(JS.getp(move, "flags"), "gravity"))) and (not (JS.getp(move, "isZ")))):
		battle.add("cant", pokemon, "move: Gravity", move)
		return false

static func _gravity_onModifyMove_573(battle, move = null, pokemon = null, target = null):
	if ((JS.truthy(JS.getp(JS.getp(move, "flags"), "gravity"))) and (not (JS.getp(move, "isZ")))):
		battle.add("cant", pokemon, "move: Gravity", move)
		return false

static func _gravity_onFieldEnd_574(battle):
	battle.add("-fieldend", "move: Gravity")

static func _magnetrise_durationCallback_575(battle, target = null, source = null, effect = null):
	if JS.seq((null if JS.nullish(effect) else JS.getp(effect, "name")), "Antidote"):
		return 3
	return 5

static func _magnetrise_onStart_576(battle, target = null):
	battle.add("-start", target, "Magnet Rise")

static func _magnetrise_onImmunity_577(battle, type = null):
	if (type == "Ground"):
		return false

static func _magnetrise_onEnd_578(battle, target = null):
	battle.add("-end", target, "Magnet Rise")

static func _supermetronome_onTryMove_579(battle, pokemon = null):
	battle.attrLastMove("[still]")

static func _supermetronome_onPrepareHit_580(battle, target = null, source = null):
	battle.add("-anim", source, "Metronome", source)

static func _supermetronome_onHit_581(battle, target = null, source = null, effect = null):
	var moves = []
	var _it1 = battle.dex.moves.all()
	var _i2 = 0
	while _i2 < _it1.size():
		var move = _it1[_i2]
		_i2 += 1
		if ((JS.getp(move, "placeholderFor")) or (JS.call_method(JS.getp(move, "id"), "includes", ["metronome"]))):
			continue
		if ((JS.getp(move, "isZ")) and (JS.seq(JS.getp(move, "basePower"), 1))):
			continue
		if (JS.to_num(JS.getp(move, "gen")) > JS.to_num(battle.gen)):
			continue
		if JS.getp(move, "isMax"):
			continue
		moves.append(JS.getp(move, "name"))
	var randomMove = null
	if JS.truthy(moves.size()):
		randomMove = battle.sample(moves)
	else:
		return false
	battle.actions.useMove(randomMove, target)

