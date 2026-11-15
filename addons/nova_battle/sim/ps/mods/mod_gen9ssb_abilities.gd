class_name PSModGen9ssbAbilities
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/gen9ssb/abilities.ts.

static var STRONG_WEATHERS = null
static var Abilities: Dictionary = {
	"fortifiedmetal": {"shortDesc": "This Pokemon's weight is doubled and Attack is 1.5x when statused.", "name": "Fortified Metal", "onModifyWeightPriority": 1, "onModifyWeight": JSFunction.new(PSModGen9ssbAbilities._fortifiedmetal_onModifyWeight_1, true), "onModifyAtkPriority": 5, "onModifyAtk": JSFunction.new(PSModGen9ssbAbilities._fortifiedmetal_onModifyAtk_2, true), "flags": {"breakable": 1}, "gen": 9},
	"theeminenceintheshadow": {"shortDesc": "Unaware + Supreme Overlord with half the boost.", "name": "The Eminence in the Shadow", "onAnyModifyBoost": JSFunction.new(PSModGen9ssbAbilities._theeminenceintheshadow_onAnyModifyBoost_3, true), "onStart": JSFunction.new(PSModGen9ssbAbilities._theeminenceintheshadow_onStart_4, true), "onEnd": JSFunction.new(PSModGen9ssbAbilities._theeminenceintheshadow_onEnd_5, true), "onBasePowerPriority": 21, "onBasePower": JSFunction.new(PSModGen9ssbAbilities._theeminenceintheshadow_onBasePower_6, true), "flags": {"breakable": 1}},
	"takeitslow": {"shortDesc": "Regenerator + Psychic Surge.", "name": "Take it Slow", "onSwitchOut": JSFunction.new(PSModGen9ssbAbilities._takeitslow_onSwitchOut_7, true), "onStart": JSFunction.new(PSModGen9ssbAbilities._takeitslow_onStart_8, true), "flags": {}, "gen": 9},
	"pawprints": {"shortDesc": "Oblivious + status moves ignore abilities.", "name": "Pawprints", "onUpdate": JSFunction.new(PSModGen9ssbAbilities._pawprints_onUpdate_9, true), "onImmunity": JSFunction.new(PSModGen9ssbAbilities._pawprints_onImmunity_10, true), "onTryHit": JSFunction.new(PSModGen9ssbAbilities._pawprints_onTryHit_11, true), "onTryBoost": JSFunction.new(PSModGen9ssbAbilities._pawprints_onTryBoost_12, true), "onModifyMove": JSFunction.new(PSModGen9ssbAbilities._pawprints_onModifyMove_13, true), "flags": {"breakable": 1}},
	"confirmedtown": {"shortDesc": "Technician + Protean.", "name": "Confirmed Town", "onBasePowerPriority": 30, "onBasePower": JSFunction.new(PSModGen9ssbAbilities._confirmedtown_onBasePower_14, true), "onPrepareHit": JSFunction.new(PSModGen9ssbAbilities._confirmedtown_onPrepareHit_15, true), "flags": {}},
	"orchardsgift": {"shortDesc": "Summons Grassy Terrain. 1.5x Sp. Atk and Sp. Def during Grassy Terrain.", "name": "Orchard's Gift", "onStart": JSFunction.new(PSModGen9ssbAbilities._orchardsgift_onStart_16, true), "onModifyAtkPriority": 5, "onModifySpA": JSFunction.new(PSModGen9ssbAbilities._orchardsgift_onModifySpA_17, true), "onModifySpDPriority": 6, "onModifySpD": JSFunction.new(PSModGen9ssbAbilities._orchardsgift_onModifySpD_18, true)},
	"servedcold": {"shortDesc": "This Pokemon's Defense is raised 2 stages if hit by an Ice move; Ice immunity.", "name": "Served Cold", "onTryHit": JSFunction.new(PSModGen9ssbAbilities._servedcold_onTryHit_19, true), "flags": {"breakable": 1}},
	"twinfantasy": {"shortDesc": "Slicing moves hit 2 times at 65% power.", "name": "Twin Fantasy", "onModifyMove": JSFunction.new(PSModGen9ssbAbilities._twinfantasy_onModifyMove_20, true), "onBasePower": JSFunction.new(PSModGen9ssbAbilities._twinfantasy_onBasePower_21, true), "flags": {}},
	"neverendingfhunt": {"desc": "This Pokemon's non-damaging moves have their priority increased by 1. Opposing Dark-type Pokemon are immune to these moves, and any move called by these moves, if the resulting user of the move has this Ability.", "shortDesc": "This Pokemon's Status moves have priority raised by 1, but Dark types are immune.", "name": "Neverending fHunt", "onModifyPriority": JSFunction.new(PSModGen9ssbAbilities._neverendingfhunt_onModifyPriority_22, true), "flags": {}},
	"quagofruin": {"shortDesc": "Active Pokemon without this Ability have 0.85x Defense. Ignores abilities.", "desc": "Active Pokemon without this Ability have their Defense multiplied by 0.85x. This Pokemon's moves and their effects ignore certain Abilities of other Pokemon.", "name": "Quag of Ruin", "onStart": JSFunction.new(PSModGen9ssbAbilities._quagofruin_onStart_23, true), "onAnyModifyDef": JSFunction.new(PSModGen9ssbAbilities._quagofruin_onAnyModifyDef_24, true), "onModifyMove": JSFunction.new(PSModGen9ssbAbilities._quagofruin_onModifyMove_25, true), "flags": {}, "gen": 9},
	"clodofruin": {"shortDesc": "Active Pokemon without this Ability have 0.85x Attack. Ignores stat changes.", "desc": "Active Pokemon without this Ability have their Attack multiplied by 0.85x. This Pokemon ignores other Pokemon's stat stages when taking or doing damage.", "name": "Clod of Ruin", "onStart": JSFunction.new(PSModGen9ssbAbilities._clodofruin_onStart_26, true), "onAnyModifyAtk": JSFunction.new(PSModGen9ssbAbilities._clodofruin_onAnyModifyAtk_27, true), "onAnyModifyBoost": JSFunction.new(PSModGen9ssbAbilities._clodofruin_onAnyModifyBoost_28, true), "flags": {"breakable": 1}, "gen": 9},
	"saintlybullet": {"shortDesc": "Snipe Shot always has STAB and heals the user by 1/5 (or 1/4 on a crit) of its max HP.", "name": "Saintly Bullet", "onModifyMove": JSFunction.new(PSModGen9ssbAbilities._saintlybullet_onModifyMove_29, true), "onAfterMoveSecondarySelf": JSFunction.new(PSModGen9ssbAbilities._saintlybullet_onAfterMoveSecondarySelf_30, true), "flags": {}, "gen": 9},
	"marblephantasm": {"shortDesc": "Deoxys-Defense is immune to status moves/effects. Deoxys-Attack gains Fairy type.", "desc": "If this Pokemon is a Deoxys-Defense, it is immune to status moves and cannot be afflicted with any non-volatile status condition. If this Pokemon is a Deoxys-Attack, it gains an additional Fairy typing for as long as this Ability remains active.", "name": "Marble Phantasm", "onStart": JSFunction.new(PSModGen9ssbAbilities._marblephantasm_onStart_31, true), "onTryHit": JSFunction.new(PSModGen9ssbAbilities._marblephantasm_onTryHit_32, true), "onSetStatus": JSFunction.new(PSModGen9ssbAbilities._marblephantasm_onSetStatus_33, true), "flags": {}, "gen": 9},
	"absorbphys": {"shortDesc": "This Pokemon heals 1/4 of its max HP when hit by Normal moves; Normal immunity.", "name": "Absorb Phys", "onTryHit": JSFunction.new(PSModGen9ssbAbilities._absorbphys_onTryHit_34, true), "flags": {"breakable": 1}, "gen": 9},
	"supervisedlearning": {"shortDesc": "Unaware + Clear Body.", "name": "Supervised Learning", "onAnyModifyBoost": JSFunction.new(PSModGen9ssbAbilities._supervisedlearning_onAnyModifyBoost_35, true), "onTryBoost": JSFunction.new(PSModGen9ssbAbilities._supervisedlearning_onTryBoost_36, true), "flags": {}, "gen": 9},
	"mitosis": {"shortDesc": "Regenerator + Multiscale.", "name": "Mitosis", "onSwitchOut": JSFunction.new(PSModGen9ssbAbilities._mitosis_onSwitchOut_37, true), "onSourceModifyDamage": JSFunction.new(PSModGen9ssbAbilities._mitosis_onSourceModifyDamage_38, true), "flags": {"breakable": 1}},
	"cascade": {"shortDesc": "At 25% HP, transforms into a Mismagius. Sigil's Storm becomes Ghost type and doesn't charge.", "name": "Cascade", "onUpdate": JSFunction.new(PSModGen9ssbAbilities._cascade_onUpdate_39, true), "flags": {}},
	"pesteringassault": {"shortDesc": "Uses Knock Off, Taunt, Torment, Soak, and Confuse Ray with 33% accuracy at turn end.", "name": "Pestering Assault", "onResidual": JSFunction.new(PSModGen9ssbAbilities._pesteringassault_onResidual_40, true), "flags": {}},
	"prismaticlens": {"shortDesc": "Gen 6 Pixilate + 10% buffed Tinted Lens.", "name": "Prismatic Lens", "onModifyTypePriority": -1, "onModifyType": JSFunction.new(PSModGen9ssbAbilities._prismaticlens_onModifyType_41, true), "onBasePowerPriority": 23, "onBasePower": JSFunction.new(PSModGen9ssbAbilities._prismaticlens_onBasePower_42, true), "onModifyDamage": JSFunction.new(PSModGen9ssbAbilities._prismaticlens_onModifyDamage_43, true), "flags": {}},
	"blitzofruin": {"shortDesc": "Active Pokemon without this Ability have 0.75x Speed.", "desc": "Active Pokemon without this Ability have their Speed multiplied by 0.75x.", "name": "Blitz of Ruin", "onStart": JSFunction.new(PSModGen9ssbAbilities._blitzofruin_onStart_44, true), "onAnyModifySpe": JSFunction.new(PSModGen9ssbAbilities._blitzofruin_onAnyModifySpe_45, true), "flags": {"breakable": 1}},
	"painfulexit": {"shortDesc": "When this Pokemon switches out, foes lose 25% HP.", "name": "Painful Exit", "onBeforeSwitchOutPriority": -1, "onBeforeSwitchOut": JSFunction.new(PSModGen9ssbAbilities._painfulexit_onBeforeSwitchOut_46, true), "flags": {}},
	"hacking": {"name": "Hacking", "shortDesc": "Hacks into PS and finds out if the enemy has any super effective moves.", "onStart": JSFunction.new(PSModGen9ssbAbilities._hacking_onStart_47, true), "flags": {}},
	"acetosa": {"shortDesc": "This Pokemon's moves are changed to be Grass type and have 1.2x power.", "name": "Acetosa", "onModifyTypePriority": 1, "onModifyType": JSFunction.new(PSModGen9ssbAbilities._acetosa_onModifyType_48, true), "onBasePowerPriority": 23, "onBasePower": JSFunction.new(PSModGen9ssbAbilities._acetosa_onBasePower_49, true), "flags": {}},
	"astrothunder": {"shortDesc": "Drizzle + Static.", "name": "Astrothunder", "onStart": JSFunction.new(PSModGen9ssbAbilities._astrothunder_onStart_50, true), "onDamagingHit": JSFunction.new(PSModGen9ssbAbilities._astrothunder_onDamagingHit_51, true)},
	"thatshacked": {"shortDesc": "Tries to inflict the foe with Torment at the end of each turn.", "name": "That's Hacked", "onResidual": JSFunction.new(PSModGen9ssbAbilities._thatshacked_onResidual_52, true), "flags": {}},
	"meltingpoint": {"shortDesc": "+2 Speed. Fire moves change user to Water type. Fire immunity.", "name": "Melting Point", "onTryHit": JSFunction.new(PSModGen9ssbAbilities._meltingpoint_onTryHit_53, true)},
	"masquerade": {"shortDesc": "(Mimikyu only) The first hit is blocked: instead, takes 1/8 damage and gets +1 Atk/Spe.", "desc": "If this Pokemon is a Mimikyu, the first hit it takes in battle deals 0 neutral damage. Its disguise is then broken, it changes to Busted Form, its Attack and Speed are boosted by 1 stage, and it loses 1/8 of its max HP. Confusion damage also breaks the disguise.", "name": "Masquerade", "onDamagePriority": 1, "onDamage": JSFunction.new(PSModGen9ssbAbilities._masquerade_onDamage_54, true), "onCriticalHit": JSFunction.new(PSModGen9ssbAbilities._masquerade_onCriticalHit_55, true), "onEffectiveness": JSFunction.new(PSModGen9ssbAbilities._masquerade_onEffectiveness_56, true), "onUpdate": JSFunction.new(PSModGen9ssbAbilities._masquerade_onUpdate_57, true), "flags": {"breakable": 1, "failroleplay": 1, "noreceiver": 1, "noentrain": 1, "notrace": 1, "failskillswap": 1, "cantsuppress": 1}},
	"jetstream": {"shortDesc": "Delta Stream + Stealth Rock immunity.", "name": "Jet Stream", "onStart": JSFunction.new(PSModGen9ssbAbilities._jetstream_onStart_58, true), "onAnySetWeather": JSFunction.new(PSModGen9ssbAbilities._jetstream_onAnySetWeather_59, true), "onEnd": JSFunction.new(PSModGen9ssbAbilities._jetstream_onEnd_60, true), "onDamage": JSFunction.new(PSModGen9ssbAbilities._jetstream_onDamage_61, true), "flags": {"breakable": 1}},
	"firewall": {"shortDesc": "Burns foes that attempt to use status moves on this Pokemon; Status move immunity.", "name": "Firewall", "onTryHit": JSFunction.new(PSModGen9ssbAbilities._firewall_onTryHit_62, true), "flags": {"breakable": 1}},
	"grassyemperor": {"shortDesc": "On switch-in, summons Grassy Terrain. During Grassy Terrain, Attack is 1.33x.", "name": "Grassy Emperor", "onStart": JSFunction.new(PSModGen9ssbAbilities._grassyemperor_onStart_63, true), "onModifyAtkPriority": 5, "onModifyAtk": JSFunction.new(PSModGen9ssbAbilities._grassyemperor_onModifyAtk_64, true), "flags": {}},
	"formchange": {"shortDesc": ">50% HP Necrozma, else Necrozma-Ultra. SpA boosts become Atk boosts and vice versa.", "desc": "If this Pokemon is a Necrozma, it changes to Necrozma-Ultra and switches its Attack and Special Attack stat stage changes if it has 1/2 or less of its maximum HP at the end of a turn. If Necrozma-Ultra's HP is above 1/2 of its maximum HP at the end of a turn, it changes back to Necrozma and switches its Attack and Special Attack stat stage changes.", "name": "Form Change", "onResidual": JSFunction.new(PSModGen9ssbAbilities._formchange_onResidual_65, true), "flags": {}},
	"shadowartifice": {"shortDesc": "Traps adjacent foes. If KOed with a move, that move's user loses an equal amount of HP.", "name": "Shadow Artifice", "onFoeTrapPokemon": JSFunction.new(PSModGen9ssbAbilities._shadowartifice_onFoeTrapPokemon_66, true), "onFoeMaybeTrapPokemon": JSFunction.new(PSModGen9ssbAbilities._shadowartifice_onFoeMaybeTrapPokemon_67, true), "onDamagingHitOrder": 1, "onDamagingHit": JSFunction.new(PSModGen9ssbAbilities._shadowartifice_onDamagingHit_68, true), "flags": {}},
	"virus": {"shortDesc": "Causes hacked enemies to catch a virus that deals 145 damage over 3 turns.", "name": "Virus", "onAfterMove": JSFunction.new(PSModGen9ssbAbilities._virus_onAfterMove_69, true), "condition": {"duration": 4, "onStart": JSFunction.new(PSModGen9ssbAbilities._virus_onStart_70, true), "onEnd": JSFunction.new(PSModGen9ssbAbilities._virus_onEnd_71, true), "onResidual": JSFunction.new(PSModGen9ssbAbilities._virus_onResidual_72, true)}, "flags": {"breakable": 1}},
	"stormsurge": {"shortDesc": "On switch-in, summons rain that causes wind moves to have perfect accuracy and 1.1x Base Power.", "desc": "Summons the Storm Surge weather on switch-in. While Storm Surge is active, wind moves used by any Pokemon are perfectly accurate and become 10% stronger. Water moves are 30% stronger, Fire moves are 30% weaker.", "name": "Storm Surge", "onStart": JSFunction.new(PSModGen9ssbAbilities._stormsurge_onStart_73, true)},
	"hogwash": {"shortDesc": "Reckless; on STAB moves, also add Rock Head. On non-STAB moves, recoil is recovery.", "desc": "This Pokemon's attacks that would normally have recoil or crash damage have their power multiplied by 1.2. Does not affect Struggle. STAB recoil attacks used by this Pokemon do not deal recoil damage to the user. Non-STAB recoil attacks used by this Pokemon will heal the user instead of dealing recoil damage.", "name": "Hogwash", "onBasePowerPriority": 23, "onBasePower": JSFunction.new(PSModGen9ssbAbilities._hogwash_onBasePower_74, true), "onDamage": JSFunction.new(PSModGen9ssbAbilities._hogwash_onDamage_75, true)},
	"almostfrosty": {"shortDesc": "This Pokemon's damaging moves hit twice. The second hit has its damage halved.", "name": "Almost Frosty", "onPrepareHit": JSFunction.new(PSModGen9ssbAbilities._almostfrosty_onPrepareHit_76, true), "onSourceModifySecondaries": JSFunction.new(PSModGen9ssbAbilities._almostfrosty_onSourceModifySecondaries_77, true)},
	"snowballer": {"shortDesc": "This Pokemon's Attack is raised 2 stages if hit by an Ice move; Ice immunity.", "name": "Snowballer", "onTryHitPriority": 1, "onTryHit": JSFunction.new(PSModGen9ssbAbilities._snowballer_onTryHit_78, true), "flags": {"breakable": 1}},
	"socialjumpluffwarrior": {"shortDesc": "Serene Grace + Mycelium Might.", "name": "Social Jumpluff Warrior", "onFractionalPriority": JSFunction.new(PSModGen9ssbAbilities._socialjumpluffwarrior_onFractionalPriority_79, true), "onModifyMovePriority": -2, "onModifyMove": JSFunction.new(PSModGen9ssbAbilities._socialjumpluffwarrior_onModifyMove_80, true), "flags": {}},
	"gamblingaddiction": {"shortDesc": "When under 1/4 max HP: +1 Spe, heal to full HP, and all moves become Final Gambit.", "name": "Gambling Addiction", "onResidualOrder": 29, "onResidual": JSFunction.new(PSModGen9ssbAbilities._gamblingaddiction_onResidual_81, true), "flags": {}},
	"mensiscage": {"shortDesc": "Immune to status and is considered to be asleep. 30% chance to Disable when hit.", "name": "Mensis Cage", "onDamagingHit": JSFunction.new(PSModGen9ssbAbilities._mensiscage_onDamagingHit_82, true), "onStart": JSFunction.new(PSModGen9ssbAbilities._mensiscage_onStart_83, true), "onSetStatus": JSFunction.new(PSModGen9ssbAbilities._mensiscage_onSetStatus_84, true), "flags": {}},
	"misspelled": {"shortDesc": "Swift Swim + Special Attack 1.5x, Accuracy 0.8x. Never misses, only misspells.", "name": "Misspelled", "onModifySpAPriority": 5, "onModifySpA": JSFunction.new(PSModGen9ssbAbilities._misspelled_onModifySpA_85, true), "onSourceModifyAccuracyPriority": -1, "onSourceModifyAccuracy": JSFunction.new(PSModGen9ssbAbilities._misspelled_onSourceModifyAccuracy_86, true), "onModifySpe": JSFunction.new(PSModGen9ssbAbilities._misspelled_onModifySpe_87, true), "flags": {}},
	"hydrostaticpositivity": {"shortDesc": "Sturdy + Storm Drain + Motor Drive + 1.3x accuracy of Water & Electric moves", "name": "Hydrostatic Positivity", "onTryHit": JSFunction.new(PSModGen9ssbAbilities._hydrostaticpositivity_onTryHit_88, true), "onAnyRedirectTarget": JSFunction.new(PSModGen9ssbAbilities._hydrostaticpositivity_onAnyRedirectTarget_89, true), "onDamagePriority": -30, "onDamage": JSFunction.new(PSModGen9ssbAbilities._hydrostaticpositivity_onDamage_90, true), "onSourceModifyAccuracyPriority": -1, "onSourceModifyAccuracy": JSFunction.new(PSModGen9ssbAbilities._hydrostaticpositivity_onSourceModifyAccuracy_91, true)},
	"illiterit": {"shortDesc": "Immune to moves with 12 or more alphanumeric characters.", "name": "Illiterit", "onTryHit": JSFunction.new(PSModGen9ssbAbilities._illiterit_onTryHit_92, true), "flags": {"breakable": 1}},
	"mimeknowsbest": {"shortDesc": "When this Pokemon switches in, it uses a random screen or protect move.", "desc": "When this Pokemon switches in, it will randomly use one of Light Screen, Reflect, Protect, Detect, Barrier, Spiky Shield, Baneful Bunker, Safeguard, Mist, King's Shield, Magic Coat, or Aurora Veil.", "name": "Mime knows best", "onStart": JSFunction.new(PSModGen9ssbAbilities._mimeknowsbest_onStart_93, true), "flags": {}},
	"fortifyingfrost": {"shortDesc": "If Snow is active, this Pokemon's Sp. Atk and Sp. Def are 1.5x.", "name": "Fortifying Frost", "onModifySpAPriority": 5, "onModifySpA": JSFunction.new(PSModGen9ssbAbilities._fortifyingfrost_onModifySpA_94, true), "onModifySpD": JSFunction.new(PSModGen9ssbAbilities._fortifyingfrost_onModifySpD_95, true), "flags": {}},
	"deserteddunes": {"shortDesc": "Summons Deserted Dunes until switch-out; Sandstorm + Rock weaknesses removed.", "desc": "On switch-in, the weather becomes Deserted Dunes, which removes the weaknesses of the Rock type from Rock-type Pokemon. This weather remains in effect until this Ability is no longer active for any Pokemon, or the weather is changed by the Desolate Land, Primordial Sea or Delta Stream Abilities.", "name": "Deserted Dunes", "onStart": JSFunction.new(PSModGen9ssbAbilities._deserteddunes_onStart_96, true), "onAnySetWeather": JSFunction.new(PSModGen9ssbAbilities._deserteddunes_onAnySetWeather_97, true), "onEnd": JSFunction.new(PSModGen9ssbAbilities._deserteddunes_onEnd_98, true), "flags": {}, "gen": 9},
	"anfield": {"shortDesc": "Clears terrain/hazards/pseudo weathers. Summons Anfield Atmosphere.", "name": "Anfield", "onStart": JSFunction.new(PSModGen9ssbAbilities._anfield_onStart_99, true), "flags": {}},
	"youllneverwalkalone": {"shortDesc": "Boosts Atk, Def, SpD, and Spe by 25% under Anfield Atmosphere.", "name": "You'll Never Walk Alone", "onStart": JSFunction.new(PSModGen9ssbAbilities._youllneverwalkalone_onStart_100, true), "onModifyAtkPriority": 5, "onModifyAtk": JSFunction.new(PSModGen9ssbAbilities._youllneverwalkalone_onModifyAtk_101, true), "onModifyDefPriority": 6, "onModifyDef": JSFunction.new(PSModGen9ssbAbilities._youllneverwalkalone_onModifyDef_102, true), "onModifySpDPriority": 6, "onModifySpD": JSFunction.new(PSModGen9ssbAbilities._youllneverwalkalone_onModifySpD_103, true), "onModifySpe": JSFunction.new(PSModGen9ssbAbilities._youllneverwalkalone_onModifySpe_104, true), "flags": {"failroleplay": 1, "noreceiver": 1, "noentrain": 1, "notrace": 1, "failskillswap": 1, "cantsuppress": 1}},
	"peerpressure": {"shortDesc": "All moves used while this Pokemon is on the field consume 4 PP. Sets Trump Card to 1 PP.", "name": "Peer Pressure", "onStart": JSFunction.new(PSModGen9ssbAbilities._peerpressure_onStart_105, true), "onAnyDeductPP": JSFunction.new(PSModGen9ssbAbilities._peerpressure_onAnyDeductPP_106, true), "onResidual": JSFunction.new(PSModGen9ssbAbilities._peerpressure_onResidual_107, true), "flags": {}},
	"surehitsorcery": {"shortDesc": "No Guard + Prankster + Grassy Surge.", "name": "Sure Hit Sorcery", "onAnyInvulnerabilityPriority": 1, "onAnyInvulnerability": JSFunction.new(PSModGen9ssbAbilities._surehitsorcery_onAnyInvulnerability_108, true), "onAnyAccuracy": JSFunction.new(PSModGen9ssbAbilities._surehitsorcery_onAnyAccuracy_109, true), "onModifyPriority": JSFunction.new(PSModGen9ssbAbilities._surehitsorcery_onModifyPriority_110, true), "onStart": JSFunction.new(PSModGen9ssbAbilities._surehitsorcery_onStart_111, true), "flags": {}},
	"superskilled": {"shortDesc": "Skill Link + Multiscale.", "name": "Super Skilled", "onModifyMove": JSFunction.new(PSModGen9ssbAbilities._superskilled_onModifyMove_112, true), "onSourceModifyDamage": JSFunction.new(PSModGen9ssbAbilities._superskilled_onSourceModifyDamage_113, true), "flags": {"breakable": 1}},
	"flashfreeze": {"shortDesc": "Heatproof + If attacker's used offensive stat has positive stat changes, take 0.75x damage.", "name": "Flash Freeze", "onSourceModifyAtkPriority": 6, "onSourceModifyAtk": JSFunction.new(PSModGen9ssbAbilities._flashfreeze_onSourceModifyAtk_114, true), "onSourceModifySpAPriority": 5, "onSourceModifySpA": JSFunction.new(PSModGen9ssbAbilities._flashfreeze_onSourceModifySpA_115, true), "onDamage": JSFunction.new(PSModGen9ssbAbilities._flashfreeze_onDamage_116, true), "onSourceModifyDamage": JSFunction.new(PSModGen9ssbAbilities._flashfreeze_onSourceModifyDamage_117, true), "flags": {"breakable": 1}},
	"idealizedworld": {"shortDesc": "Removes everything on switch-in.", "desc": "When this Pokemon switches in, all stat boosts, entry hazards, weathers, terrains, persistent weathers (such as Primordial Sea), and any other field effects (such as Aurora Veil) are removed from all sides of the field.", "name": "Idealized World", "onStart": JSFunction.new(PSModGen9ssbAbilities._idealizedworld_onStart_118, true), "flags": {}},
	"pyrotechnic": {"shortDesc": "Critical hits are guaranteed when the foe is burned.", "name": "Pyrotechnic", "onModifyCritRatio": JSFunction.new(PSModGen9ssbAbilities._pyrotechnic_onModifyCritRatio_119, true), "flags": {}},
	"lowtidehightide": {"shortDesc": "Switch-in sets Gravity, immune to Water, traps Water-type foes.", "name": "Low Tide, High Tide", "onStart": JSFunction.new(PSModGen9ssbAbilities._lowtidehightide_onStart_120, true), "onTryHit": JSFunction.new(PSModGen9ssbAbilities._lowtidehightide_onTryHit_121, true), "onFoeTrapPokemon": JSFunction.new(PSModGen9ssbAbilities._lowtidehightide_onFoeTrapPokemon_122, true), "onFoeMaybeTrapPokemon": JSFunction.new(PSModGen9ssbAbilities._lowtidehightide_onFoeMaybeTrapPokemon_123, true), "flags": {"breakable": 1}},
	"magicaura": {"shortDesc": "Magic Guard + Magic Bounce.", "name": "Magic Aura", "onDamage": JSFunction.new(PSModGen9ssbAbilities._magicaura_onDamage_124, true), "onTryHitPriority": 1, "onTryHit": JSFunction.new(PSModGen9ssbAbilities._magicaura_onTryHit_125, true), "onAllyTryHitSide": JSFunction.new(PSModGen9ssbAbilities._magicaura_onAllyTryHitSide_126, true), "condition": {"duration": 1}, "flags": {"breakable": 1}},
	"powerabuse": {"shortDesc": "Drought + 60% damage reduction + 20% burn after physical move.", "name": "Power Abuse", "onStart": JSFunction.new(PSModGen9ssbAbilities._powerabuse_onStart_127, true), "onSourceModifyDamage": JSFunction.new(PSModGen9ssbAbilities._powerabuse_onSourceModifyDamage_128, true), "onDamagingHit": JSFunction.new(PSModGen9ssbAbilities._powerabuse_onDamagingHit_129, true), "flags": {"breakable": 1}},
	"dynamictyping": {"shortDesc": "Moves used by all Pokemon are ??? type.", "name": "Dynamic Typing", "onStart": JSFunction.new(PSModGen9ssbAbilities._dynamictyping_onStart_130, true), "onModifyTypePriority": 2, "onAnyModifyType": JSFunction.new(PSModGen9ssbAbilities._dynamictyping_onAnyModifyType_131, true), "flags": {}},
	"endround": {"shortDesc": "Clears everything.", "desc": "When this Pokemon switches in, all weather, terrains, field conditions, entry hazards, stat stage changes, and volatile status conditions are removed from the field.", "name": "End Round", "onStart": JSFunction.new(PSModGen9ssbAbilities._endround_onStart_132, true), "flags": {"cantsuppress": 1}},
	"tatsuglare": {"shortDesc": "Fur Coat + All of the user's moves use the Special Attack stat.", "name": "TatsuGlare", "onModifyMove": JSFunction.new(PSModGen9ssbAbilities._tatsuglare_onModifyMove_133, true), "onModifyDefPriority": 6, "onModifyDef": JSFunction.new(PSModGen9ssbAbilities._tatsuglare_onModifyDef_134, true), "flags": {"breakable": 1}},
	"timedilation": {"shortDesc": "+10% BP for every 10 turns passed in battle, max 200%.", "name": "Time Dilation", "onBasePowerPriority": 21, "onBasePower": JSFunction.new(PSModGen9ssbAbilities._timedilation_onBasePower_135, true), "flags": {}},
	"therollingspheal": {"shortDesc": "1.5x dmg boost for every repeated move use. Up to 5 uses. +1 Spe when use contact.", "name": "The Rolling Spheal", "onStart": JSFunction.new(PSModGen9ssbAbilities._therollingspheal_onStart_136, true), "onSourceHit": JSFunction.new(PSModGen9ssbAbilities._therollingspheal_onSourceHit_137, true), "condition": {"onStart": JSFunction.new(PSModGen9ssbAbilities._therollingspheal_onStart_138, true), "onTryMovePriority": -2, "onTryMove": JSFunction.new(PSModGen9ssbAbilities._therollingspheal_onTryMove_139, true), "onModifyDamage": JSFunction.new(PSModGen9ssbAbilities._therollingspheal_onModifyDamage_140, true), "onAfterMove": JSFunction.new(PSModGen9ssbAbilities._therollingspheal_onAfterMove_141, true)}, "flags": {}},
	"harambehit": {"shortDesc": "Unseen Fist + Punch moves have 1.6x power.", "name": "Harambe Hit", "onModifyMove": JSFunction.new(PSModGen9ssbAbilities._harambehit_onModifyMove_142, true), "onBasePowerPriority": 23, "onBasePower": JSFunction.new(PSModGen9ssbAbilities._harambehit_onBasePower_143, true), "flags": {}},
	"eoncall": {"shortDesc": "Changes into Latios after status move, Latias after special move.", "desc": "If this Pokemon is a Latios, it changes into Latias after using a status move. If this Pokemon is a Latias, it changes into Latios after using a special attack.", "name": "Eon Call", "onAfterMove": JSFunction.new(PSModGen9ssbAbilities._eoncall_onAfterMove_144, true), "flags": {}},
	"weatherproof": {"shortDesc": "Water-/Fire-type moves against this Pokemon deal damage with a halved offensive stat.", "name": "Weatherproof", "onSourceModifyAtkPriority": 6, "onSourceModifyAtk": JSFunction.new(PSModGen9ssbAbilities._weatherproof_onSourceModifyAtk_145, true), "onSourceModifySpAPriority": 5, "onSourceModifySpA": JSFunction.new(PSModGen9ssbAbilities._weatherproof_onSourceModifySpA_146, true), "flags": {"breakable": 1}},
	"pranksterplus": {"shortDesc": "This Pokemon's Status moves have priority raised by 1. Dark types are not immune.", "name": "Prankster Plus", "onModifyPriority": JSFunction.new(PSModGen9ssbAbilities._pranksterplus_onModifyPriority_147, true), "flags": {}},
	"ventcrosser": {"shortDesc": "Uses Baton Pass after every move.", "name": "Vent Crosser", "onAfterMove": JSFunction.new(PSModGen9ssbAbilities._ventcrosser_onAfterMove_148, true), "flags": {}},
	"adorablegrace": {"shortDesc": "This Pokemon's secondary effects and certain items have their activation chance doubled.", "desc": "This Pokemon's secondary effects of attacks, as well as the effects of chance based items like Focus Band and King's Rock, have their activation chance doubled.", "name": "Adorable Grace", "onModifyMovePriority": -2, "onModifyMove": JSFunction.new(PSModGen9ssbAbilities._adorablegrace_onModifyMove_149, true)},
	"drifting": {"shortDesc": "Wandering Spirit + Stakeout.", "name": "Drifting", "onDamagingHit": JSFunction.new(PSModGen9ssbAbilities._drifting_onDamagingHit_150, true), "onModifyAtkPriority": 5, "onModifyAtk": JSFunction.new(PSModGen9ssbAbilities._drifting_onModifyAtk_151, true), "onModifySpAPriority": 5, "onModifySpA": JSFunction.new(PSModGen9ssbAbilities._drifting_onModifySpA_152, true), "flags": {}},
	"ctiershitposter": {"shortDesc": "-1 Atk/SpA, +1 Def/SpD. +1 Atk/SpA/Spe, -1 Def/SpD, Mold Breaker if 420+ dmg taken.", "desc": "When this Pokemon switches in, its Defense and Special Defense are boosted by 1 stage and its Attack and Special Attack are lowered by 1 stage. Once this Pokemon has taken total damage throughout the battle equal to or greater than 420 HP, it instead ignores the Abilities of opposing Pokemon when attacking and its existing stat stage changes are cleared. After this and whenever it gets sent out from this point onwards, this Pokemon boosts its Attack, Special Attack, and Speed by 1 stage, and lowers its Defense and Special Defense by 1 stage.", "name": "C- Tier Shitposter", "onDamage": JSFunction.new(PSModGen9ssbAbilities._ctiershitposter_onDamage_153, true), "onModifyMove": JSFunction.new(PSModGen9ssbAbilities._ctiershitposter_onModifyMove_154, true), "onStart": JSFunction.new(PSModGen9ssbAbilities._ctiershitposter_onStart_155, true)},
	"godsmercy": {"shortDesc": "Summons Grassy Terrain and cures the team's status conditions on switch-in.", "name": "God's Mercy", "onStart": JSFunction.new(PSModGen9ssbAbilities._godsmercy_onStart_156, true), "flags": {}},
	"ididitagain": {"shortDesc": "Bypasses Sleep Clause Mod.", "name": "I Did It Again", "flags": {}},
	"lasthymn": {"shortDesc": "Weakens incoming attacks by 10% for each Pokemon fainted.", "name": "Last Hymn", "onStart": JSFunction.new(PSModGen9ssbAbilities._lasthymn_onStart_157, true), "onEnd": JSFunction.new(PSModGen9ssbAbilities._lasthymn_onEnd_158, true), "onBasePowerPriority": 21, "onFoeBasePower": JSFunction.new(PSModGen9ssbAbilities._lasthymn_onFoeBasePower_159, true)},
	"pulseluck": {"shortDesc": "Mega Launcher + Super Luck.", "name": "Pulse Luck", "onBasePowerPriority": 19, "onBasePower": JSFunction.new(PSModGen9ssbAbilities._pulseluck_onBasePower_160, true), "onModifyCritRatio": JSFunction.new(PSModGen9ssbAbilities._pulseluck_onModifyCritRatio_161, true), "flags": {}},
	"hardcorehustle": {"shortDesc": "Moves have 15% more power and -5% Acc for each fainted ally, up to 5 allies.", "name": "Hardcore Hustle", "onStart": JSFunction.new(PSModGen9ssbAbilities._hardcorehustle_onStart_162, true), "onEnd": JSFunction.new(PSModGen9ssbAbilities._hardcorehustle_onEnd_163, true), "onBasePowerPriority": 21, "onBasePower": JSFunction.new(PSModGen9ssbAbilities._hardcorehustle_onBasePower_164, true), "onSourceModifyAccuracyPriority": -1, "onSourceModifyAccuracy": JSFunction.new(PSModGen9ssbAbilities._hardcorehustle_onSourceModifyAccuracy_165, true), "flags": {}},
	"fancyscarf": {"shortDesc": "Shield Dust + Magic Guard", "name": "Fancy Scarf", "onDamage": JSFunction.new(PSModGen9ssbAbilities._fancyscarf_onDamage_166, true), "onModifySecondaries": JSFunction.new(PSModGen9ssbAbilities._fancyscarf_onModifySecondaries_167, true), "flags": {}},
	"highperformancecomputing": {"shortDesc": "Becomes a random typing at the beginning of each turn.", "name": "High Performance Computing", "flags": {}, "onResidual": JSFunction.new(PSModGen9ssbAbilities._highperformancecomputing_onResidual_168, true)},
	"antipelau": {"shortDesc": "Boosts Sp. Atk by 2 and sets a 25% Wish upon switch-in.", "name": "Anti-Pelau", "onStart": JSFunction.new(PSModGen9ssbAbilities._antipelau_onStart_169, true), "flags": {}},
	"rainysaura": {"shortDesc": "On switch-in, this Pokemon summons rain. Boosts all Psychic-type damage by 33%.", "name": "Rainy's Aura", "onStart": JSFunction.new(PSModGen9ssbAbilities._rainysaura_onStart_170, true), "onAnyBasePowerPriority": 20, "onAnyBasePower": JSFunction.new(PSModGen9ssbAbilities._rainysaura_onAnyBasePower_171, true), "flags": {}},
	"ultramystik": {"shortDesc": "Stats 1.3x + Magic Guard + Leftovers until hit super effectively.", "desc": "This Pokemon can only be damaged by direct attacks. At the end of each turn, this Pokemon restores 1/16 of its maximum HP. This Pokemon's Attack, Defense, Special Attack, Special Defense, and Speed are boosted by 1.3x. This ability will be replaced with Healer if it is hit with a super effective attack.", "name": "Ultra Mystik", "onStart": JSFunction.new(PSModGen9ssbAbilities._ultramystik_onStart_172, true), "onEnd": JSFunction.new(PSModGen9ssbAbilities._ultramystik_onEnd_173, true), "onSourceModifyDamage": JSFunction.new(PSModGen9ssbAbilities._ultramystik_onSourceModifyDamage_174, true), "condition": {"noCopy": true, "onStart": JSFunction.new(PSModGen9ssbAbilities._ultramystik_onStart_175, true), "onModifyAtkPriority": 5, "onModifyAtk": JSFunction.new(PSModGen9ssbAbilities._ultramystik_onModifyAtk_176, true), "onModifyDefPriority": 6, "onModifyDef": JSFunction.new(PSModGen9ssbAbilities._ultramystik_onModifyDef_177, true), "onModifySpAPriority": 5, "onModifySpA": JSFunction.new(PSModGen9ssbAbilities._ultramystik_onModifySpA_178, true), "onModifySpDPriority": 6, "onModifySpD": JSFunction.new(PSModGen9ssbAbilities._ultramystik_onModifySpD_179, true), "onModifySpe": JSFunction.new(PSModGen9ssbAbilities._ultramystik_onModifySpe_180, true), "onEnd": JSFunction.new(PSModGen9ssbAbilities._ultramystik_onEnd_181, true)}, "onDamage": JSFunction.new(PSModGen9ssbAbilities._ultramystik_onDamage_182, true), "onResidual": JSFunction.new(PSModGen9ssbAbilities._ultramystik_onResidual_183, true)},
	"monkeseemonkedo": {"shortDesc": "Boosts Atk or SpA by 1 based on foe's defenses, then copies foe's Ability.", "name": "Monke See Monke Do", "onStart": JSFunction.new(PSModGen9ssbAbilities._monkeseemonkedo_onStart_184, true), "onUpdate": JSFunction.new(PSModGen9ssbAbilities._monkeseemonkedo_onUpdate_185, true), "flags": {"failroleplay": 1, "noreceiver": 1, "noentrain": 1, "notrace": 1}},
	"builtdifferent": {"shortDesc": "Stamina + Normal-type moves get +1 priority.", "name": "Built Different", "onDamagingHit": JSFunction.new(PSModGen9ssbAbilities._builtdifferent_onDamagingHit_186, true), "onModifyPriority": JSFunction.new(PSModGen9ssbAbilities._builtdifferent_onModifyPriority_187, true), "flags": {}},
	"hardheaded": {"shortDesc": "Reckless + Rock Head.", "name": "Hard Headed", "onBasePowerPriority": 23, "onBasePower": JSFunction.new(PSModGen9ssbAbilities._hardheaded_onBasePower_188, true), "onDamage": JSFunction.new(PSModGen9ssbAbilities._hardheaded_onDamage_189, true), "flags": {}},
	"hotpursuit": {"shortDesc": "This Pokemon's damaging moves have the Pursuit effect.", "name": "Hot Pursuit", "onBeforeTurn": JSFunction.new(PSModGen9ssbAbilities._hotpursuit_onBeforeTurn_190, true), "onBasePower": JSFunction.new(PSModGen9ssbAbilities._hotpursuit_onBasePower_191, true), "onModifyMove": JSFunction.new(PSModGen9ssbAbilities._hotpursuit_onModifyMove_192, true), "condition": {"duration": 1, "onFoeBeforeSwitchOut": JSFunction.new(PSModGen9ssbAbilities._hotpursuit_onFoeBeforeSwitchOut_193, true)}, "flags": {}},
	"youkaiofthedusk": {"shortDesc": "This Pokemon's Defense is doubled and its status moves gain +1 priority.", "name": "Youkai of the Dusk", "onModifyDefPriority": 6, "onModifyDef": JSFunction.new(PSModGen9ssbAbilities._youkaiofthedusk_onModifyDef_194, true), "onModifyPriority": JSFunction.new(PSModGen9ssbAbilities._youkaiofthedusk_onModifyPriority_195, true), "flags": {}},
	"ancestryritual": {"shortDesc": "Recoil heals. While below 50% HP, changes to Typhlosion-Hisui.", "desc": "Moves that would deal recoil or crash damage, aside from Struggle, heal this Pokemon for the corresponding amount instead. If this Pokemon is a Typhlosion, it changes to Typhlosion-Hisui if it has 1/2 or less of its maximum HP at the end of a turn. If Typhlosion-Hisui's HP is above 1/2 of its maximum HP at the end of a turn, it changes back to Typhlosion.", "name": "Ancestry Ritual", "onDamage": JSFunction.new(PSModGen9ssbAbilities._ancestryritual_onDamage_196, true), "onResidualOrder": 20, "onResidual": JSFunction.new(PSModGen9ssbAbilities._ancestryritual_onResidual_197, true), "flags": {}},
	"magicalmysterycharge": {"shortDesc": "Summons Electric Terrain upon switch-in, +1 boost to Sp. Def during Electric Terrain.", "name": "Magical Mystery Charge", "onStart": JSFunction.new(PSModGen9ssbAbilities._magicalmysterycharge_onStart_198, true), "onModifySpDPriority": 5, "onModifySpD": JSFunction.new(PSModGen9ssbAbilities._magicalmysterycharge_onModifySpD_199, true), "flags": {}},
	"perfectlyimperfect": {"desc": "If a Pokemon uses a Fire- or Ice-type attack against this Pokemon, that Pokemon's offensive stat is halved when calculating the damage to this Pokemon.", "shortDesc": "Fire-/Ice-type moves against this Pokemon deal damage with a halved offensive stat.", "name": "Perfectly Imperfect", "onSourceModifyAtkPriority": 6, "onSourceModifyAtk": JSFunction.new(PSModGen9ssbAbilities._perfectlyimperfect_onSourceModifyAtk_200, true), "onSourceModifySpAPriority": 5, "onSourceModifySpA": JSFunction.new(PSModGen9ssbAbilities._perfectlyimperfect_onSourceModifySpA_201, true), "flags": {"breakable": 1}},
	"spikesofwrath": {"shortDesc": "Cheek Pouch + sets Spikes and Toxic Spikes upon getting KOed.", "name": "Spikes of Wrath", "onDamagingHit": JSFunction.new(PSModGen9ssbAbilities._spikesofwrath_onDamagingHit_202, true), "onEatItem": JSFunction.new(PSModGen9ssbAbilities._spikesofwrath_onEatItem_203, true), "flags": {}},
	"adaptiveengineering": {"shortDesc": "Every turn, raises a random stat by 1 stage if the foe has more raised stats.", "name": "Adaptive Engineering", "onResidual": JSFunction.new(PSModGen9ssbAbilities._adaptiveengineering_onResidual_204, true), "flags": {}},
	"ridethesun": {"shortDesc": "Drought + 2x Spe in sun.", "desc": "On switch-in, this Pokemon summons Sunny Day. If Sunny Day is active, this Pokemon's Speed is 2x.", "name": "Ride the Sun!", "onStart": JSFunction.new(PSModGen9ssbAbilities._ridethesun_onStart_205, true), "onModifySpe": JSFunction.new(PSModGen9ssbAbilities._ridethesun_onModifySpe_206, true), "flags": {}},
	"icanheartheheartbeatingasone": {"shortDesc": "Pixilate + Sharpness. -1 Atk upon KOing an opposing Pokemon.", "name": "I Can Hear The Heart Beating As One", "onModifyTypePriority": -1, "onModifyType": JSFunction.new(PSModGen9ssbAbilities._icanheartheheartbeatingasone_onModifyType_207, true), "onBasePowerPriority": 23, "onBasePower": JSFunction.new(PSModGen9ssbAbilities._icanheartheheartbeatingasone_onBasePower_208, true), "onSourceAfterFaint": JSFunction.new(PSModGen9ssbAbilities._icanheartheheartbeatingasone_onSourceAfterFaint_209, true), "flags": {}},
	"ghostlyhallow": {"shortDesc": "This Pokémon can hit Normal types with Ghost-type moves.", "name": "Ghostly Hallow", "onModifyMovePriority": -5, "onModifyMove": JSFunction.new(PSModGen9ssbAbilities._ghostlyhallow_onModifyMove_210, true)},
	"overaskedclause": {"shortDesc": "Moves used by opposing Pokemon on the previous turn will always fail.", "name": "Overasked Clause", "onFoeBeforeMove": JSFunction.new(PSModGen9ssbAbilities._overaskedclause_onFoeBeforeMove_211, true)},
	"protectionofthegelatin": {"shortDesc": "Magic Guard + Stamina", "name": "Protection of the Gelatin", "onDamage": JSFunction.new(PSModGen9ssbAbilities._protectionofthegelatin_onDamage_212, true), "onDamagingHit": JSFunction.new(PSModGen9ssbAbilities._protectionofthegelatin_onDamagingHit_213, true)},
	"stinky": {"desc": "10% chance to either poison or paralyze the target on hit.", "name": "Stinky", "onModifyMovePriority": -1, "onModifyMove": JSFunction.new(PSModGen9ssbAbilities._stinky_onModifyMove_214, true), "flags": {}},
	"sandsleuth": {"desc": "Sets Gravity and identifies foes on switch-in. Priority immune from identified foes.", "name": "Sand Sleuth", "onStart": JSFunction.new(PSModGen9ssbAbilities._sandsleuth_onStart_215, true), "onFoeTryMove": JSFunction.new(PSModGen9ssbAbilities._sandsleuth_onFoeTryMove_216, true), "flags": {}},
	"eternalgenerator": {"shortDesc": "Regenerator + Magic Guard + immune to Sticky Web.", "name": "Eternal Generator", "onSwitchOut": JSFunction.new(PSModGen9ssbAbilities._eternalgenerator_onSwitchOut_217, true), "onDamage": JSFunction.new(PSModGen9ssbAbilities._eternalgenerator_onDamage_218, true), "flags": {"breakable": 1}},
	"thegraceofjesuschrist": {"shortDesc": "Changes plates at the end of every turn.", "name": "The Grace Of Jesus Christ", "onResidualOrder": 28, "onResidualSubOrder": 2, "onResidual": JSFunction.new(PSModGen9ssbAbilities._thegraceofjesuschrist_onResidual_219, true), "flags": {}},
	"eyesofeternity": {"shortDesc": "Moves used by/against this Pokemon always hit; only damaged by attacks.", "name": "Eyes of Eternity", "onAnyInvulnerabilityPriority": 1, "onAnyInvulnerability": JSFunction.new(PSModGen9ssbAbilities._eyesofeternity_onAnyInvulnerability_220, true), "onAnyAccuracy": JSFunction.new(PSModGen9ssbAbilities._eyesofeternity_onAnyAccuracy_221, true), "onDamage": JSFunction.new(PSModGen9ssbAbilities._eyesofeternity_onDamage_222, true), "flags": {}},
	"aswesee": {"shortDesc": "1x per turn: Stat gets boosted -> 75% chance to copy, 40% to raise another.", "desc": "Once per turn, when any active Pokemon has a stat boosted, this Pokemon has a 50% chance of copying it and a 15% chance to raise another random stat.", "name": "As We See", "onFoeAfterBoost": JSFunction.new(PSModGen9ssbAbilities._aswesee_onFoeAfterBoost_223, true), "onResidual": JSFunction.new(PSModGen9ssbAbilities._aswesee_onResidual_224, true), "flags": {}},
	"galeguard": {"shortDesc": "Mountaineer + Fur Coat.", "name": "Gale Guard", "onDamage": JSFunction.new(PSModGen9ssbAbilities._galeguard_onDamage_225, true), "onTryHit": JSFunction.new(PSModGen9ssbAbilities._galeguard_onTryHit_226, true), "onModifyDef": JSFunction.new(PSModGen9ssbAbilities._galeguard_onModifyDef_227, true), "flags": {"breakable": 1}},
	"soulsurfer": {"name": "Soul Surfer", "shortDesc": "Drizzle + Surge Surfer.", "onStart": JSFunction.new(PSModGen9ssbAbilities._soulsurfer_onStart_228, true), "onModifySpe": JSFunction.new(PSModGen9ssbAbilities._soulsurfer_onModifySpe_229, true), "flags": {}},
	"fullbloom": {"shortDesc": "This Pokémon's priority moves have double power.", "name": "Full Bloom", "onBasePowerPriority": 30, "onBasePower": JSFunction.new(PSModGen9ssbAbilities._fullbloom_onBasePower_230, true)},
	"concreteoverwater": {"shortDesc": "Gains +1 Defense and Sp. Def before getting hit by a super effective move.", "name": "Concrete Over Water", "onTryHit": JSFunction.new(PSModGen9ssbAbilities._concreteoverwater_onTryHit_231, true), "flags": {}},
	"seenoevilhearnoevilspeaknoevil": {"shortDesc": "Dark immune; Cornerstone: Sound immune. Wellspring: Moves never miss. Hearthflame: 1.3x BP vs male.", "desc": "This Pokemon is immune to Dark-type attacks. If this Pokemon is Ogerpon-Cornerstone, it is immune to sound moves. If this Pokemon is Ogerpon-Wellspring, its moves will never miss. If this Pokemon is Ogerpon-Hearthflame, its damage against male targets is multiplied by 1.3x.", "name": "See No Evil, Hear No Evil, Speak No Evil", "onTryHit": JSFunction.new(PSModGen9ssbAbilities._seenoevilhearnoevilspeaknoevil_onTryHit_232, true), "onSourceAccuracy": JSFunction.new(PSModGen9ssbAbilities._seenoevilhearnoevilspeaknoevil_onSourceAccuracy_233, true), "onSourceModifyDamage": JSFunction.new(PSModGen9ssbAbilities._seenoevilhearnoevilspeaknoevil_onSourceModifyDamage_234, true), "onBasePowerPriority": 24, "onBasePower": JSFunction.new(PSModGen9ssbAbilities._seenoevilhearnoevilspeaknoevil_onBasePower_235, true), "flags": {"breakable": 1}},
	"virtualidol": {"shortDesc": "Dancer + Punk Rock.", "name": "Virtual Idol", "onBasePowerPriority": 7, "onBasePower": JSFunction.new(PSModGen9ssbAbilities._virtualidol_onBasePower_236, true), "onSourceModifyDamage": JSFunction.new(PSModGen9ssbAbilities._virtualidol_onSourceModifyDamage_237, true), "flags": {"breakable": 1}},
	"wildgrowth": {"shortDesc": "Attacking moves also inflict Leech Seed on the target.", "name": "Wild Growth", "onModifyMovePriority": -1, "onAfterMove": JSFunction.new(PSModGen9ssbAbilities._wildgrowth_onAfterMove_238, true), "flags": {}},
	"primevalharvest": {"shortDesc": "Sun: Heal 1/8 max HP, random berry if no item. Else 50% random berry if no item.", "desc": "In Sun, the user restores 1/8th of its maximum HP at the end of the turn and has a 100% chance to get a random berry if it has no item. Outside of sun, there is a 50% chance to get a random berry. Berry given will be one of: Cheri, Chesto, Pecha, Lum, Aguav, Liechi, Ganlon, Petaya, Apicot, Salac, Micle, Lansat, Enigma, Custap, Kee or Maranga.", "name": "Primeval Harvest", "onResidualOrder": 28, "onResidualSubOrder": 2, "onResidual": JSFunction.new(PSModGen9ssbAbilities._primevalharvest_onResidual_239, true), "flags": {}},
	"treestance": {"shortDesc": "Rock Head + Filter.", "name": "Tree Stance", "onDamage": JSFunction.new(PSModGen9ssbAbilities._treestance_onDamage_240, true), "onSourceModifyDamage": JSFunction.new(PSModGen9ssbAbilities._treestance_onSourceModifyDamage_241, true), "flags": {"breakable": 1}},
	"panic": {"shortDesc": "Lowers the foe's Atk and Sp. Atk by 1 upon switch-in.", "name": "Panic", "onStart": JSFunction.new(PSModGen9ssbAbilities._panic_onStart_242, true), "flags": {}},
	"yellowmagic": {"shortDesc": "+25% HP, +1 SpA, +1 Spe, Charge, or paralyzes attacker when hit by an Electric move; Electric immunity.", "desc": "This Pokemon is immune to Electric type moves. When this Pokemon is hit by one, it either: restores 25% of its maximum HP, boosts its Special Attack by 1 stage, boosts its Speed by 1 stage, gains the Charge effect, or paralyzes the attacker.", "name": "Yellow Magic", "onTryHit": JSFunction.new(PSModGen9ssbAbilities._yellowmagic_onTryHit_243, true), "flags": {"breakable": 1}},
	"treasurebag": {"shortDesc": "At the end of the turn and when top kek is used, use one Treasure Bag item in the cycle.", "desc": "At the end of each turn and when top kek is used, one of the following effects will occur, starting at the top and moving to the next item for each use of Treasure Bag: Deal 50 HP of damage to the foe, heal the user for 100 HP, paralyze the foe, set Aurora Veil for 5 turns, or grant the user a permanent Reviver Seed condition that causes it to revive to 50% upon reaching 0 HP once. If the Reviver Seed effect is set, all future cycles will replace that effect with a no-effect Reviser Seed item. The state of the cycle persists if the Pokemon switches out and back in.", "name": "Treasure Bag", "onStart": JSFunction.new(PSModGen9ssbAbilities._treasurebag_onStart_244, true), "onResidual": JSFunction.new(PSModGen9ssbAbilities._treasurebag_onResidual_245, true), "condition": {"onStart": JSFunction.new(PSModGen9ssbAbilities._treasurebag_onStart_246, true), "onResidual": JSFunction.new(PSModGen9ssbAbilities._treasurebag_onResidual_247, true), "onAfterMoveSecondarySelf": JSFunction.new(PSModGen9ssbAbilities._treasurebag_onAfterMoveSecondarySelf_248, true), "onDamage": JSFunction.new(PSModGen9ssbAbilities._treasurebag_onDamage_249, true)}},
	"partyup": {"shortDesc": "On switch-in, this Pokemon's ability is replaced with a random teammate's ability.", "name": "Party Up", "onStart": JSFunction.new(PSModGen9ssbAbilities._partyup_onStart_250, true), "flags": {"notrace": 1}},
	"heightadvantage": {"shortDesc": "If this Pokemon's height is more than that of the foe, -1 to foe's Attack/Sp. Atk.", "name": "Height Advantage", "onStart": JSFunction.new(PSModGen9ssbAbilities._heightadvantage_onStart_251, true), "flags": {}},
	"troll": {"shortDesc": "Using moves that can flinch makes user move first in their priority bracket.", "name": "Troll", "onFractionalPriority": JSFunction.new(PSModGen9ssbAbilities._troll_onFractionalPriority_252, true)},
	"tempochange": {"shortDesc": "Switches Meloetta's forme between Aria and Pirouette at the end of each turn.", "name": "Tempo Change", "onResidualOrder": 29, "onResidual": JSFunction.new(PSModGen9ssbAbilities._tempochange_onResidual_253, true), "flags": {"failroleplay": 1, "noreceiver": 1, "noentrain": 1, "notrace": 1, "failskillswap": 1, "notransform": 1}},
	"ninelives": {"shortDesc": "Twice per battle, this Pokemon will survive a lethal hit with 1 HP remaining, regardless of HP.", "name": "Nine Lives", "onTryHit": JSFunction.new(PSModGen9ssbAbilities._ninelives_onTryHit_254, true), "onDamagePriority": -30, "onDamage": JSFunction.new(PSModGen9ssbAbilities._ninelives_onDamage_255, true), "flags": {"breakable": 1}},
	"baddreams": {"inherit": true, "onResidual": JSFunction.new(PSModGen9ssbAbilities._baddreams_onResidual_256, true)},
	"deltastream": {"inherit": true, "onAnySetWeather": JSFunction.new(PSModGen9ssbAbilities._deltastream_onAnySetWeather_257, true)},
	"desolateland": {"inherit": true, "onAnySetWeather": JSFunction.new(PSModGen9ssbAbilities._desolateland_onAnySetWeather_258, true)},
	"dryskin": {"inherit": true, "onWeather": JSFunction.new(PSModGen9ssbAbilities._dryskin_onWeather_259, true)},
	"forecast": {"inherit": true, "onWeatherChange": JSFunction.new(PSModGen9ssbAbilities._forecast_onWeatherChange_260, true)},
	"hydration": {"inherit": true, "onResidual": JSFunction.new(PSModGen9ssbAbilities._hydration_onResidual_261, true)},
	"neutralizinggas": {"inherit": true, "onSwitchIn": JSFunction.new(PSModGen9ssbAbilities._neutralizinggas_onSwitchIn_262, true)},
	"overcoat": {"inherit": true, "onImmunity": JSFunction.new(PSModGen9ssbAbilities._overcoat_onImmunity_263, true)},
	"primordialsea": {"inherit": true, "onAnySetWeather": JSFunction.new(PSModGen9ssbAbilities._primordialsea_onAnySetWeather_264, true)},
	"raindish": {"inherit": true, "onWeather": JSFunction.new(PSModGen9ssbAbilities._raindish_onWeather_265, true)},
	"sandforce": {"inherit": true, "onBasePower": JSFunction.new(PSModGen9ssbAbilities._sandforce_onBasePower_266, true), "onImmunity": JSFunction.new(PSModGen9ssbAbilities._sandforce_onImmunity_267, true)},
	"sandrush": {"inherit": true, "onModifySpe": JSFunction.new(PSModGen9ssbAbilities._sandrush_onModifySpe_268, true), "onImmunity": JSFunction.new(PSModGen9ssbAbilities._sandrush_onImmunity_269, true)},
	"sandveil": {"inherit": true, "onImmunity": JSFunction.new(PSModGen9ssbAbilities._sandveil_onImmunity_270, true), "onModifyAccuracy": JSFunction.new(PSModGen9ssbAbilities._sandveil_onModifyAccuracy_271, true)},
	"swiftswim": {"inherit": true, "onModifySpe": JSFunction.new(PSModGen9ssbAbilities._swiftswim_onModifySpe_272, true)},
}

static func _static_init() -> void:
	STRONG_WEATHERS = ["desolateland", "primordialsea", "deltastream", "deserteddunes", "millenniumcastle"]

static func _fortifiedmetal_onModifyWeight_1(battle, weighthg = null):
	return (weighthg * 2)

static func _fortifiedmetal_onModifyAtk_2(battle, atk = null, pokemon = null):
	if JS.truthy(pokemon.status):
		return battle.chainModify(1.5)

static func _theeminenceintheshadow_onAnyModifyBoost_3(battle, boosts = null, pokemon = null):
	var unawareUser = JS.getp(battle.effectState, "target")
	if JS.seq(unawareUser, pokemon):
		return null
	if ((JS.seq(unawareUser, battle.activePokemon)) and (JS.seq(pokemon, battle.activeTarget))):
		JS.setp(boosts, "def", 0)
		JS.setp(boosts, "spd", 0)
		JS.setp(boosts, "evasion", 0)
	if ((JS.seq(pokemon, battle.activePokemon)) and (JS.seq(unawareUser, battle.activeTarget))):
		JS.setp(boosts, "atk", 0)
		JS.setp(boosts, "def", 0)
		JS.setp(boosts, "spa", 0)
		JS.setp(boosts, "accuracy", 0)

static func _theeminenceintheshadow_onStart_4(battle, pokemon = null):
	if JS.truthy(pokemon.side.totalFainted):
		battle.add("-activate", pokemon, "ability: The Eminence in the Shadow")
		var fallen = JS.min_(pokemon.side.totalFainted, 5)
		battle.add("-start", pokemon, ("fallen" + JS.string(fallen)), "[silent]")
		JS.setp(battle.effectState, "fallen", fallen)

static func _theeminenceintheshadow_onEnd_5(battle, pokemon = null):
	battle.add("-end", pokemon, ("fallen" + JS.string(JS.getp(battle.effectState, "fallen"))), "[silent]")

static func _theeminenceintheshadow_onBasePower_6(battle, basePower = null, attacker = null, defender = null, move = null):
	if JS.truthy(JS.getp(battle.effectState, "fallen")):
		var powMod = [20, 21, 22, 23, 24, 25]
		battle.debug(("Supreme Overlord boost: " + JS.string(JS.getp(powMod, JS.getp(battle.effectState, "fallen"))) + "/25"))
		return battle.chainModify([JS.getp(powMod, JS.getp(battle.effectState, "fallen")), 20])

static func _takeitslow_onSwitchOut_7(battle, pokemon = null):
	pokemon.heal(JS.div(pokemon.baseMaxhp, 3))

static func _takeitslow_onStart_8(battle, source = null):
	battle.field.setTerrain("psychicterrain")

static func _pawprints_onUpdate_9(battle, pokemon = null):
	if JS.truthy(JS.getp(pokemon.volatiles, "attract")):
		battle.add("-activate", pokemon, "ability: Paw Prints")
		pokemon.removeVolatile("attract")
		battle.add("-end", pokemon, "move: Attract", "[from] ability: Paw Prints")
	if JS.truthy(JS.getp(pokemon.volatiles, "taunt")):
		battle.add("-activate", pokemon, "ability: Paw Prints")
		pokemon.removeVolatile("taunt")

static func _pawprints_onImmunity_10(battle, type = null, pokemon = null):
	if (type == "attract"):
		return false

static func _pawprints_onTryHit_11(battle, pokemon = null, target = null, move = null):
	if ((((JS.seq(JS.getp(move, "id"), "attract")) or (JS.seq(JS.getp(move, "id"), "captivate")))) or (JS.seq(JS.getp(move, "id"), "taunt"))):
		battle.add("-immune", pokemon, "[from] ability: Paw Prints")
		return JS.NULL

static func _pawprints_onTryBoost_12(battle, boost = null, target = null, source = null, effect = null):
	if (((JS.getp(effect, "name") == "Intimidate")) and (JS.truthy(JS.getp(boost, "atk")))):
		JS.del(boost, "atk")
		battle.add("-fail", target, "unboost", "atk", "[from] ability: Paw Prints", ("[of] " + JS.string(target)))

static func _pawprints_onModifyMove_13(battle, move = null):
	if (JS.getp(move, "category") == "Status"):
		JS.setp(move, "ignoreAbility", true)

static func _confirmedtown_onBasePower_14(battle, basePower = null, attacker = null, defender = null, move = null):
	var basePowerAfterMultiplier = battle.modify(basePower, JS.getp(battle.event, "modifier"))
	battle.debug(("Base Power: " + JS.string(basePowerAfterMultiplier)))
	if (basePowerAfterMultiplier <= 60):
		battle.debug("Confirmed Town boost")
		return battle.chainModify(1.5)

static func _confirmedtown_onPrepareHit_15(battle, source = null, target = null, move = null):
	if ((((JS.getp(move, "hasBounced")) or (JS.truthy(JS.getp(JS.getp(move, "flags"), "futuremove"))))) or ((JS.getp(move, "sourceEffect") == "snatch"))):
		return null
	var type = JS.getp(move, "type")
	if ((((type) and ((not (type == "???"))))) and ((not JS.seq(JS.join(source.getTypes()), type)))):
		if not (source.setType(type)):
			return null
		battle.add("-start", source, "typechange", type, "[from] ability: Confirmed Town")

static func _orchardsgift_onStart_16(battle, pokemon = null):
	if battle.field.setTerrain("grassyterrain"):
		battle.add("-activate", pokemon, "Orchard's Gift", "[source]")
	elif battle.field.isTerrain("grassyterrain"):
		battle.add("-activate", pokemon, "ability: Orchard's Gift")

static func _orchardsgift_onModifySpA_17(battle, spa = null, pokemon = null):
	if battle.field.isTerrain("grassyterrain"):
		battle.debug("Orchard's Gift boost")
		return battle.chainModify(1.5)

static func _orchardsgift_onModifySpD_18(battle, spd = null, pokemon = null):
	if battle.field.isTerrain("grassyterrain"):
		battle.debug("Orchard's Gift boost")
		return battle.chainModify(1.5)

static func _servedcold_onTryHit_19(battle, target = null, source = null, move = null):
	if (((not JS.seq(target, source))) and ((JS.getp(move, "type") == "Ice"))):
		if not (JS.truthy(battle.boost({"def": 2}))):
			battle.add("-immune", target, "[from] ability: Served Cold")
		return JS.NULL

static func _twinfantasy_onModifyMove_20(battle, move = null, pokemon = null, target = null):
	if ((JS.truthy(JS.getp(JS.getp(move, "flags"), "slicing"))) and (not (JS.truthy(JS.getp(move, "multihit"))))):
		JS.setp(move, "multihit", 2)

static func _twinfantasy_onBasePower_21(battle, relayVar = null, source = null, target = null, move = null):
	if ((JS.truthy(JS.getp(JS.getp(move, "flags"), "slicing"))) and (JS.seq(JS.getp(move, "multihit"), 2))):
		return battle.chainModify(0.65)

static func _neverendingfhunt_onModifyPriority_22(battle, priority = null, pokemon = null, target = null, move = null):
	if ((null if JS.nullish(move) else JS.getp(move, "category")) == "Status"):
		JS.setp(move, "pranksterBoosted", true)
		return (priority + 1)

static func _quagofruin_onStart_23(battle, pokemon = null):
	if battle.suppressingAbility(pokemon):
		return null
	battle.add("-ability", pokemon, "Quag of Ruin")

static func _quagofruin_onAnyModifyDef_24(battle, def = null, target = null, source = null, move = null):
	if not (JS.truthy(move)):
		return null
	var abilityHolder = JS.getp(battle.effectState, "target")
	if target.hasAbility("Quag of Ruin"):
		return null
	if not ((null if JS.nullish(JS.getp(move, "ruinedDef")) else JS.getp(move, "ruinedDef").hasAbility("Quag of Ruin"))):
		JS.setp(move, "ruinedDef", abilityHolder)
	if (not JS.seq(JS.getp(move, "ruinedDef"), abilityHolder)):
		return null
	battle.debug("Quag of Ruin Def drop")
	return battle.chainModify(0.85)

static func _quagofruin_onModifyMove_25(battle, move = null):
	JS.setp(move, "ignoreAbility", true)

static func _clodofruin_onStart_26(battle, pokemon = null):
	battle.add("-ability", pokemon, "Clod of Ruin")

static func _clodofruin_onAnyModifyAtk_27(battle, atk = null, target = null, source = null, move = null):
	if not (JS.truthy(move)):
		return null
	var abilityHolder = JS.getp(battle.effectState, "target")
	if target.hasAbility("Clod of Ruin"):
		return null
	if not ((null if JS.nullish(JS.getp(move, "ruinedAtk")) else JS.getp(move, "ruinedAtk").hasAbility("Clod of Ruin"))):
		JS.setp(move, "ruinedAtk", abilityHolder)
	if (not JS.seq(JS.getp(move, "ruinedAtk"), abilityHolder)):
		return null
	battle.debug("Clod of Ruin Atk drop")
	return battle.chainModify(0.85)

static func _clodofruin_onAnyModifyBoost_28(battle, boosts = null, pokemon = null):
	var unawareUser = JS.getp(battle.effectState, "target")
	if JS.seq(unawareUser, pokemon):
		return null
	if ((JS.seq(unawareUser, battle.activePokemon)) and (JS.seq(pokemon, battle.activeTarget))):
		JS.setp(boosts, "def", 0)
		JS.setp(boosts, "spd", 0)
		JS.setp(boosts, "evasion", 0)
	if ((JS.seq(pokemon, battle.activePokemon)) and (JS.seq(unawareUser, battle.activeTarget))):
		JS.setp(boosts, "atk", 0)
		JS.setp(boosts, "def", 0)
		JS.setp(boosts, "spa", 0)
		JS.setp(boosts, "accuracy", 0)

static func _saintlybullet_onModifyMove_29(battle, move = null):
	if JS.seq(JS.getp(move, "id"), "snipeshot"):
		JS.setp(move, "forceSTAB", true)

static func _saintlybullet_onAfterMoveSecondarySelf_30(battle, source = null, target = null, move = null):
	if JS.seq(JS.getp(move, "id"), "snipeshot"):
		var ratio = (4 if JS.getp(target.getMoveHitData(move), "crit") else 5)
		battle.heal(JS.div(source.maxhp, ratio), source, source)

static func _marblephantasm_onStart_31(battle, source = null):
	if (((JS.getp(source.species, "name") == "Deoxys-Attack")) and (source.setType(["Psychic", "Fairy"]))):
		battle.add("-start", source, "typechange", JS.join(source.getTypes(true), "/"), "[from] ability: Marble Phantasm")
	elif (((JS.getp(source.species, "name") == "Deoxys-Defense")) and (source.setType("Psychic"))):
		battle.add("-start", source, "typechange", "Psychic", "[from] ability: Marble Phantasm")

static func _marblephantasm_onTryHit_32(battle, target = null, source = null, move = null):
	if (((((JS.getp(move, "category") == "Status")) and ((not JS.seq(target, source))))) and ((JS.getp(target.species, "name") == "Deoxys-Defense"))):
		battle.add("-immune", target, "[from] ability: Marble Phantasm")
		return JS.NULL

static func _marblephantasm_onSetStatus_33(battle, status = null, target = null, source = null, effect = null):
	if (JS.getp(target.species, "name") == "Deoxys-Defense"):
		battle.add("-immune", target, "[from] ability: Marble Phantasm")
		return false

static func _absorbphys_onTryHit_34(battle, target = null, source = null, move = null):
	if (((not JS.seq(target, source))) and ((JS.getp(move, "type") == "Normal"))):
		if not (JS.truthy(battle.heal(JS.div(target.baseMaxhp, 4)))):
			battle.add("-immune", target, "[from] ability: Absorb Phys")
		return JS.NULL

static func _supervisedlearning_onAnyModifyBoost_35(battle, boosts = null, pokemon = null):
	var unawareUser = JS.getp(battle.effectState, "target")
	if JS.seq(unawareUser, pokemon):
		return null
	if ((JS.seq(unawareUser, battle.activePokemon)) and (JS.seq(pokemon, battle.activeTarget))):
		JS.setp(boosts, "def", 0)
		JS.setp(boosts, "spd", 0)
		JS.setp(boosts, "evasion", 0)
	if ((JS.seq(pokemon, battle.activePokemon)) and (JS.seq(unawareUser, battle.activeTarget))):
		JS.setp(boosts, "atk", 0)
		JS.setp(boosts, "def", 0)
		JS.setp(boosts, "spa", 0)
		JS.setp(boosts, "accuracy", 0)

static func _supervisedlearning_onTryBoost_36(battle, boost = null, target = null, source = null, effect = null):
	if ((source) and (JS.seq(target, source))):
		return null
	var showMsg = false
	var i = null
	for _k1 in JS.keys(boost):
		i = _k1
		if (JS.to_num(JS.getp(boost, i)) < 0):
			JS.del(boost, i)
			showMsg = true
	if ((((showMsg) and (not (JS.truthy(JS.getp((effect), "secondaries")))))) and ((not JS.seq(JS.getp(effect, "id"), "octolock")))):
		battle.add("-fail", target, "unboost", "[from] ability: Supervised Learning", ("[of] " + JS.string(target)))

static func _mitosis_onSwitchOut_37(battle, pokemon = null):
	pokemon.heal(JS.div(pokemon.baseMaxhp, 3))

static func _mitosis_onSourceModifyDamage_38(battle, damage = null, source = null, target = null, move = null):
	if (JS.to_num(target.hp) >= JS.to_num(target.maxhp)):
		battle.debug("Multiscale weaken")
		return battle.chainModify(0.5)

static func _cascade_onUpdate_39(battle, pokemon = null):
	if (((((not (JS.getp(pokemon.baseSpecies, "baseSpecies") == "Hatterene"))) or (pokemon.transformed))) or (not (JS.truthy(pokemon.hp)))):
		return null
	if ((JS.seq(JS.getp(pokemon.species, "id"), "mismagius")) or ((JS.to_num(pokemon.hp) > JS.div(pokemon.maxhp, 4)))):
		return null
	battle.add(("c:|" + PSModGen9ssbScripts.getName("ausma") + "|that's it, yall mfs are about to face the wrath of Big Stall™"))
	battle.add(("c:|" + PSModGen9ssbScripts.getName("ausma") + "|or i guess moreso Big Pult. pick your poison"))
	battle.add("-activate", pokemon, "ability: Cascade")
	PSModGen9ssbScripts.changeSet(battle, pokemon, JS.getp(PSModsGen9ssbRandomTeamsMod.ssbSets, "ausma-Mismagius"), true)
	pokemon.cureStatus()
	battle.heal(JS.div(pokemon.maxhp, 3))
	if JS.truthy(JS.getp(battle.field.pseudoWeather, "trickroom")):
		battle.field.removePseudoWeather("trickroom")
		battle.boost({"spe": 2}, pokemon, pokemon, battle.effect)

static func _pesteringassault_onResidual_40(battle, pokemon = null, s = null, effect = null):
	var moves = ["knockoff", "taunt", "torment", "soak", "confuseray"]
	var _it1 = moves
	var _i2 = 0
	while _i2 < _it1.size():
		var moveid = _it1[_i2]
		_i2 += 1
		var move = battle.dex.getActiveMove(moveid)
		JS.setp(move, "accuracy", 33)
		var target = JS.getp(pokemon.foes(), 0)
		if ((target) and (not (target.fainted))):
			battle.actions.useMove(move, pokemon, {"target": target, "sourceEffect": effect})

static func _prismaticlens_onModifyType_41(battle, move = null, pokemon = null):
	var noModifyType = ["judgment", "multiattack", "naturalgift", "revelationdance", "technoblast", "terrainpulse", "weatherball"]
	if (((((((JS.getp(move, "type") == "Normal")) and (not (JS.includes(noModifyType, JS.getp(move, "id")))))) and (not (((JS.getp(move, "isZ")) and ((not (JS.getp(move, "category") == "Status")))))))) and (not ((((JS.getp(move, "name") == "Tera Blast")) and (pokemon.terastallized))))):
		JS.setp(move, "type", "Fairy")
		JS.setp(move, "typeChangerBoosted", battle.effect)

static func _prismaticlens_onBasePower_42(battle, basePower = null, pokemon = null, target = null, move = null):
	if JS.seq(JS.getp(move, "typeChangerBoosted"), battle.effect):
		return battle.chainModify([5325, 4096])

static func _prismaticlens_onModifyDamage_43(battle, damage = null, source = null, target = null, move = null):
	if (JS.to_num(JS.getp(target.getMoveHitData(move), "typeMod")) < 0):
		battle.debug("Tinted Lens boost")
		return battle.chainModify(2.2)

static func _blitzofruin_onStart_44(battle, pokemon = null):
	battle.add("-ability", pokemon, "Blitz of Ruin")
	battle.add("-message", (pokemon.name + "'s Blitz of Ruin lowered the Speed of all surrounding Pokémon!"))

static func _blitzofruin_onAnyModifySpe_45(battle, spe = null, pokemon = null):
	if not (pokemon.hasAbility("Blitz of Ruin")):
		return battle.chainModify(0.75)

static func _painfulexit_onBeforeSwitchOut_46(battle, pokemon = null):
	battle.add(("c:|" + PSModGen9ssbScripts.getName("Breadey") + "|Just kidding!! Take this KNUCKLE SANDWICH"))
	var _it1 = pokemon.foes()
	var _i2 = 0
	while _i2 < _it1.size():
		var foe = _it1[_i2]
		_i2 += 1
		if ((((not (foe)) or (foe.fainted))) or (not (JS.truthy(foe.hp)))):
			continue
		battle.add("-anim", pokemon, "Tackle", foe)
		battle.damage(JS.div(foe.hp, 4), foe, pokemon)

static func _hacking_onStart_47(battle, pokemon = null):
	var name_ = ((pokemon.illusion if (pokemon.illusion) else pokemon)).name
	battle.add(("c:|" + PSModGen9ssbScripts.getName(name_) + "|One moment, please. One does not simply go into battle blind."))
	var side = ("p2" if (pokemon.side.id == "p1") else "p1")
	battle.add("message", (("ssh sim@pokemonshowdown.com && nc -U logs/repl/sim <<< " + ("\"Users.get('" + JS.string(JS.call_fn(battle.toID, battle, [name_])) + "').popup(battle.sides.get('" + side + "').pokemon.map(m => Teams.exportSet(m)))\""))))
	var warnMoves = []
	var warnBp = 1
	var _it1 = pokemon.foes()
	var _i2 = 0
	while _i2 < _it1.size():
		var target = _it1[_i2]
		_i2 += 1
		var _it3 = target.moveSlots
		var _i4 = 0
		while _i4 < _it3.size():
			var moveSlot = _it3[_i4]
			_i4 += 1
			var move = battle.dex.moves.get_(JS.getp(moveSlot, "move"))
			var bp = JS.getp(move, "basePower")
			if JS.getp(move, "ohko"):
				bp = 150
			if ((((JS.seq(JS.getp(move, "id"), "counter")) or (JS.seq(JS.getp(move, "id"), "metalburst")))) or (JS.seq(JS.getp(move, "id"), "mirrorcoat"))):
				bp = 120
			if JS.seq(bp, 1):
				bp = 80
			if ((not (JS.truthy(bp))) and ((not (JS.getp(move, "category") == "Status")))):
				bp = 80
			if (bp > warnBp):
				warnMoves = [[move, target]]
				warnBp = bp
			elif JS.seq(bp, warnBp):
				warnMoves.append([move, target])
	if not (JS.truthy(warnMoves.size())):
		battle.add(("c:|" + PSModGen9ssbScripts.getName(name_) + "|Fascinating. None of your sets have any moves of interest."))
		return null
	var _t5 = battle.sample(warnMoves)
	var warnMoveName = JS.getp(_t5, 0)
	var warnTarget = JS.getp(_t5, 1)
	battle.add("message", ((name_ + " hacked into PS and looked at " + ("her" if (name_ == "Cassiopeia") else "their") + " opponent's sets. ") + (JS.getp(warnTarget, "name") + "'s move " + JS.string(warnMoveName) + " drew " + ("her" if (name_ == "Cassiopeia") else "their") + " eye.")))
	battle.add(("c:|" + PSModGen9ssbScripts.getName(name_) + "|Interesting. With that in mind, bring it!"))

static func _acetosa_onModifyType_48(battle, move = null, pokemon = null):
	var noModifyType = ["hiddenpower", "judgment", "multiattack", "naturalgift", "revelationdance", "struggle", "technoblast", "terrainpulse", "weatherball"]
	if ((((not (((JS.getp(move, "isZ")) and ((not (JS.getp(move, "category") == "Status")))))) and (not (JS.includes(noModifyType, JS.getp(move, "id")))))) and (not ((((JS.getp(move, "name") == "Tera Blast")) and (pokemon.terastallized))))):
		JS.setp(move, "type", "Grass")
		JS.setp(move, "typeChangerBoosted", battle.effect)

static func _acetosa_onBasePower_49(battle, basePower = null, pokemon = null, target = null, move = null):
	if JS.seq(JS.getp(move, "typeChangerBoosted"), battle.effect):
		return battle.chainModify([4915, 4096])

static func _astrothunder_onStart_50(battle, source = null):
	if ((JS.seq(JS.getp(source.species, "id"), "kyogre")) and (JS.seq(source.item, "blueorb"))):
		return null
	battle.field.setWeather("raindance")

static func _astrothunder_onDamagingHit_51(battle, damage = null, target = null, source = null, move = null):
	if battle.checkMoveMakesContact(move, source, target):
		if battle.randomChance(3, 10):
			source.trySetStatus("par", target)

static func _thatshacked_onResidual_52(battle, target = null, source = null, effect = null):
	var _t1 = target.foes()
	if not (JS.truthy((null if JS.nullish(_t1) else _t1.size()))):
		return null
	var abilMessages = ["All hacks and hacking methods are banned!", "Can't be having that.", "Naaah, miss me with that shit.", "Bit bullshit that, mate.", "Wait, thats illegal!", "Nope.", "I can't believe you've done this.", "No thank you.", "Seems a bit suss.", "Thats probably hacked, shouldnt use it here.", "Hacks will get you banned.", "You silly sausage", "Can you not?", "Yeah, thats a no from me.", "Lets not", "No fun allowed"]
	battle.add(("c:|" + PSModGen9ssbScripts.getName(((target.illusion if (target.illusion) else target)).name) + "|" + battle.sample(abilMessages)))
	var _it2 = target.foes()
	var _i3 = 0
	while _i3 < _it2.size():
		var foe = _it2[_i3]
		_i3 += 1
		if ((((foe) and (not (foe.fainted)))) and (not (JS.truthy(JS.getp(foe.volatiles, "torment"))))):
			foe.addVolatile("torment")

static func _meltingpoint_onTryHit_53(battle, target = null, source = null, move = null):
	if (((not JS.seq(target, source))) and ((JS.getp(move, "type") == "Fire"))):
		battle.boost({"spe": 2}, target, source, battle.dex.abilities.get_("meltingpoint"))
		if target.setType("Water"):
			battle.add("-start", target, "typechange", "Water", "[from] ability: Melting Point")
		else:
			battle.add("-immune", target, "[from] ability: Melting Point")
		return JS.NULL

static func _masquerade_onDamage_54(battle, damage = null, target = null, source = null, effect = null):
	if ((((((null if JS.nullish(effect) else JS.getp(effect, "effectType")) == "Move")) and (JS.includes(["mimikyu", "mimikyutotem"], JS.getp(target.species, "id"))))) and (not (target.transformed))):
		battle.add("-activate", target, "ability: Masquerade")
		JS.setp(battle.effectState, "busted", true)
		return 0

static func _masquerade_onCriticalHit_55(battle, target = null, source = null, move = null):
	if not (target):
		return null
	if ((not (JS.includes(["mimikyu", "mimikyutotem"], JS.getp(target.species, "id")))) or (target.transformed)):
		return null
	var hitSub = ((((JS.truthy(JS.getp(target.volatiles, "substitute"))) and (not (JS.truthy(JS.getp(JS.getp(move, "flags"), "bypasssub")))))) and (not (((JS.getp(move, "infiltrates")) and ((JS.to_num(battle.gen) >= 6))))))
	if hitSub:
		return null
	if not (target.runImmunity(move)):
		return null
	return false

static func _masquerade_onEffectiveness_56(battle, typeMod = null, target = null, type = null, move = null):
	if ((not (target)) or ((JS.getp(move, "category") == "Status"))):
		return null
	if ((not (JS.includes(["mimikyu", "mimikyutotem"], JS.getp(target.species, "id")))) or (target.transformed)):
		return null
	var hitSub = ((((JS.truthy(JS.getp(target.volatiles, "substitute"))) and (not (JS.truthy(JS.getp(JS.getp(move, "flags"), "bypasssub")))))) and (not (((JS.getp(move, "infiltrates")) and ((JS.to_num(battle.gen) >= 6))))))
	if hitSub:
		return null
	if not (target.runImmunity(move)):
		return null
	return 0

static func _masquerade_onUpdate_57(battle, pokemon = null):
	if ((JS.includes(["mimikyu", "mimikyutotem"], JS.getp(pokemon.species, "id"))) and (JS.truthy(JS.getp(battle.effectState, "busted")))):
		var speciesid = ("Mimikyu-Busted-Totem" if JS.seq(JS.getp(pokemon.species, "id"), "mimikyutotem") else "Mimikyu-Busted")
		pokemon.formeChange(speciesid, battle.effect, true)
		battle.damage(JS.div(pokemon.baseMaxhp, 8), pokemon, pokemon, battle.dex.species.get_(speciesid))
		battle.boost({"atk": 1, "spe": 1})
		battle.add(("c:|" + PSModGen9ssbScripts.getName("clerica") + "|oop"))

static func _jetstream_onStart_58(battle, source = null):
	battle.field.setWeather("deltastream")
	battle.add("message", "Strong air currents keep Flying-types ahead of the chase!")

static func _jetstream_onAnySetWeather_59(battle, target = null, source = null, weather = null):
	if ((battle.field.isWeather("deltastream")) and (not (JS.includes(PSModGen9ssbAbilities.STRONG_WEATHERS, JS.getp(weather, "id"))))):
		return false

static func _jetstream_onEnd_60(battle, pokemon = null):
	if (not JS.seq(JS.getp(battle.field.weatherState, "source"), pokemon)):
		return null
	var _it1 = battle.getAllActive()
	var _i2 = 0
	while _i2 < _it1.size():
		var target = _it1[_i2]
		_i2 += 1
		if JS.seq(target, pokemon):
			continue
		if target.hasAbility(["deltastream", "jetstream"]):
			JS.setp(battle.field.weatherState, "source", target)
			return null
	battle.field.clearWeather()

static func _jetstream_onDamage_61(battle, damage = null, target = null, source = null, effect = null):
	if ((null if JS.nullish(effect) else JS.getp(effect, "name")) == "Stealth Rock"):
		return false

static func _firewall_onTryHit_62(battle, target = null, source = null, move = null):
	if (((JS.getp(move, "category") == "Status")) and ((not JS.seq(target, source)))):
		if not (source.trySetStatus("brn", target)):
			battle.add("-immune", target, "[from] ability: Firewall")
		return JS.NULL

static func _grassyemperor_onStart_63(battle, pokemon = null):
	if battle.field.setTerrain("grassyterrain"):
		battle.add("-activate", pokemon, "Grassy Emperor", "[source]")
	elif battle.field.isTerrain("grassyterrain"):
		battle.add("-activate", pokemon, "ability: Grassy Emperor")

static func _grassyemperor_onModifyAtk_64(battle, atk = null, pokemon = null):
	if battle.field.isTerrain("grassyterrain"):
		battle.debug("Grassy Emperor boost")
		return battle.chainModify([5461, 4096])

static func _formchange_onResidual_65(battle, pokemon = null):
	if (((((not (JS.getp(pokemon.baseSpecies, "baseSpecies") == "Necrozma"))) or (pokemon.transformed))) or (not (JS.truthy(pokemon.hp)))):
		return null
	var newSet = "Dawn of Artemis"
	if (JS.to_num(pokemon.hp) > JS.div(pokemon.maxhp, 2)):
		if JS.seq(JS.getp(pokemon.species, "id"), "necrozma"):
			return null
		battle.add(("c:|" + PSModGen9ssbScripts.getName("Dawn of Artemis") + "|Good, I'm healthy again, time to swap back."))
	else:
		if JS.seq(JS.getp(pokemon.species, "id"), "necrozmaultra"):
			return null
		battle.add(("c:|" + PSModGen9ssbScripts.getName("Dawn of Artemis") + "|Time for me to transform and you to witness the power of Ares now!"))
		newSet = newSet + "-Ultra"
	battle.add("-activate", pokemon, "ability: Form Change")
	PSModGen9ssbScripts.changeSet(battle, pokemon, JS.getp(PSModsGen9ssbRandomTeamsMod.ssbSets, newSet))
	var _t1 = [JS.getp(pokemon.boosts, "spa"), JS.getp(pokemon.boosts, "atk")]
	JS.setp(pokemon.boosts, "atk", JS.getp(_t1, 0))
	JS.setp(pokemon.boosts, "spa", JS.getp(_t1, 1))
	battle.add("-setboost", pokemon, "spa", JS.getp(pokemon.boosts, "spa"), "[silent]")
	battle.add("-setboost", pokemon, "atk", JS.getp(pokemon.boosts, "atk"), "[silent]")
	battle.add("-message", (pokemon.name + " swapped its Attack and Special Attack boosts!"))

static func _shadowartifice_onFoeTrapPokemon_66(battle, pokemon = null):
	if ((not (pokemon.hasAbility(["shadowtag", "shadowartifice"]))) and (pokemon.isAdjacent(JS.getp(battle.effectState, "target")))):
		pokemon.tryTrap(true)

static func _shadowartifice_onFoeMaybeTrapPokemon_67(battle, pokemon = null, source = null):
	if not (source):
		source = JS.getp(battle.effectState, "target")
	if ((not (source)) or (not (pokemon.isAdjacent(source)))):
		return null
	if not (pokemon.hasAbility(["shadowtag", "shadowartifice"])):
		pokemon.maybeTrapped = true

static func _shadowartifice_onDamagingHit_68(battle, damage = null, target = null, source = null, move = null):
	if not (JS.truthy(target.hp)):
		battle.damage(target.getUndynamaxedHP(damage), source, target)

static func _virus_onAfterMove_69(battle, source = null, target = null, move = null):
	if JS.seq(JS.getp(move, "id"), "emp"):
		if not JS.nullish(target):
			target.addVolatile("virus")

static func _virus_onStart_70(battle, target = null, source = null, sourceEffect = null):
	battle.add("-start", target, "virus")

static func _virus_onEnd_71(battle, target = null):
	battle.add("-end", target, "virus")

static func _virus_onResidual_72(battle, target = null, source = null, effect = null):
	var damage = null
	if JS.seq(JS.getp(battle.effectState, "duration"), 1):
		damage = 70
	elif JS.seq(JS.getp(battle.effectState, "duration"), 2):
		damage = 34
	else:
		damage = 35
	battle.damage(damage, target)

static func _stormsurge_onStart_73(battle, source = null):
	battle.field.setWeather("stormsurge")

static func _hogwash_onBasePower_74(battle, basePower = null, attacker = null, defender = null, move = null):
	if ((JS.truthy(JS.getp(move, "recoil"))) or (JS.getp(move, "hasCrashDamage"))):
		battle.debug("Hogwash boost")
		return battle.chainModify([4915, 4096])

static func _hogwash_onDamage_75(battle, damage = null, target = null, source = null, effect = null):
	if JS.seq(JS.getp(effect, "id"), "recoil"):
		var trueSource = source
		if (not JS.seq(source, target)):
			trueSource = target
		if not (JS.truthy(battle.activeMove)):
			JS.throw_error(JS.error("Battle.activeMove is null", "Error"))
			return null
		if (not JS.seq(JS.getp(battle.activeMove, "id"), "struggle")):
			if not (trueSource.hasType(JS.getp(battle.activeMove, "type"))):
				battle.heal(damage)
			return JS.NULL

static func _almostfrosty_onPrepareHit_76(battle, source = null, target = null, move = null):
	if (((((((((((((((JS.getp(move, "category") == "Status")) or (JS.truthy(JS.getp(move, "multihit"))))) or (JS.truthy(JS.getp(JS.getp(move, "flags"), "noparentalbond"))))) or (JS.truthy(JS.getp(JS.getp(move, "flags"), "charge"))))) or (JS.truthy(JS.getp(JS.getp(move, "flags"), "futuremove"))))) or (JS.getp(move, "spreadHit")))) or (JS.getp(move, "isZ")))) or (JS.getp(move, "isMax"))):
		return null
	JS.setp(move, "multihit", 2)
	JS.setp(move, "multihitType", "parentalbond")

static func _almostfrosty_onSourceModifySecondaries_77(battle, secondaries = null, target = null, source = null, move = null):
	if ((((JS.seq(JS.getp(move, "multihitType"), "parentalbond")) and (JS.seq(JS.getp(move, "id"), "secretpower")))) and ((JS.to_num(JS.getp(move, "hit")) < 2))):
		var _f1 = func(effect = null):
			return JS.seq(JS.getp(effect, "volatileStatus"), "flinch")
		return JS.filter(secondaries, _f1)

static func _snowballer_onTryHit_78(battle, target = null, source = null, move = null):
	if (((not JS.seq(target, source))) and ((JS.getp(move, "type") == "Ice"))):
		if not (JS.truthy(battle.boost({"atk": 2}))):
			battle.add("-immune", target, "[from] ability: Snowballer")
		return JS.NULL

static func _socialjumpluffwarrior_onFractionalPriority_79(battle, priority = null, pokemon = null, target = null, move = null):
	if (JS.getp(move, "category") == "Status"):
		return -0.1

static func _socialjumpluffwarrior_onModifyMove_80(battle, move = null):
	if (JS.getp(move, "category") == "Status"):
		JS.setp(move, "ignoreAbility", true)
	if JS.truthy(JS.getp(move, "secondaries")):
		battle.debug("doubling secondary chance")
		var _it1 = JS.getp(move, "secondaries")
		var _i2 = 0
		while _i2 < _it1.size():
			var secondary = _it1[_i2]
			_i2 += 1
			if JS.truthy(JS.getp(secondary, "chance")):
				JS.setp(secondary, "chance", JS.getp(secondary, "chance") * 2)
	if JS.truthy((null if JS.nullish(JS.getp(move, "self")) else JS.getp(JS.getp(move, "self"), "chance"))):
		JS.setp(JS.getp(move, "self"), "chance", JS.getp(JS.getp(move, "self"), "chance") * 2)

static func _gamblingaddiction_onResidual_81(battle, pokemon = null):
	if ((((not (JS.truthy(JS.getp(battle.effectState, "gamblingAddiction")))) and (JS.truthy(pokemon.hp)))) and ((JS.to_num(pokemon.hp) < JS.div(pokemon.maxhp, 4)))):
		battle.boost({"spe": 1})
		battle.heal(pokemon.maxhp)
		var move = battle.dex.moves.get_("finalgambit")
		var pp = battle.calculatePP(move)
		var finalGambit = {"move": JS.getp(move, "name"), "id": JS.getp(move, "id"), "pp": pp, "maxpp": pp, "target": JS.getp(move, "target"), "disabled": false, "used": false}
		JS.fill(pokemon.moveSlots, finalGambit)
		JS.fill(pokemon.baseMoveSlots, finalGambit)
		JS.setp(battle.effectState, "gamblingAddiction", true)

static func _mensiscage_onDamagingHit_82(battle, damage = null, target = null, source = null, move = null):
	if JS.truthy(JS.getp(source.volatiles, "disable")):
		return null
	if ((((not (JS.getp(move, "isMax"))) and (not (JS.truthy(JS.getp(JS.getp(move, "flags"), "futuremove")))))) and ((not JS.seq(JS.getp(move, "id"), "struggle")))):
		if battle.randomChance(3, 10):
			source.addVolatile("disable", JS.getp(battle.effectState, "target"))

static func _mensiscage_onStart_83(battle, pokemon = null):
	battle.add("-ability", pokemon, "Mensis Cage")

static func _mensiscage_onSetStatus_84(battle, status = null, target = null, source = null, effect = null):
	if (null if JS.nullish((effect)) else JS.getp((effect), "status")):
		battle.add("-immune", target, "[from] ability: Mensis Cage")
	return false

static func _misspelled_onModifySpA_85(battle, spa = null):
	return battle.modify(spa, 1.5)

static func _misspelled_onSourceModifyAccuracy_86(battle, accuracy = null, target = null, source = null, move = null):
	if (((JS.getp(move, "category") == "Special")) and ((JS.type_of(accuracy) == "number"))):
		return battle.chainModify([3277, 4096])

static func _misspelled_onModifySpe_87(battle, spe = null, pokemon = null):
	if JS.includes(["raindance", "primordialsea"], pokemon.effectiveWeather()):
		return battle.chainModify(2)

static func _hydrostaticpositivity_onTryHit_88(battle, target = null, source = null, move = null):
	if (((not JS.seq(target, source))) and ((JS.getp(move, "type") == "Water"))):
		if not (JS.truthy(battle.boost({"spa": 1}))):
			battle.add("-immune", target, "[from] ability: Hydrostatic Positivity")
		return JS.NULL
	if (((not JS.seq(target, source))) and ((JS.getp(move, "type") == "Electric"))):
		if not (JS.truthy(battle.boost({"spe": 1}))):
			battle.add("-immune", target, "[from] ability: Hydrostatic Positivity")
		return JS.NULL
	if JS.getp(move, "ohko"):
		battle.add("-immune", target, "[from] ability: Hydrostatic Positivity")
		return JS.NULL

static func _hydrostaticpositivity_onAnyRedirectTarget_89(battle, target = null, source = null, source2 = null, move = null):
	if (((not (JS.getp(move, "type") == "Water"))) or (JS.includes(["firepledge", "grasspledge", "waterpledge"], JS.getp(move, "id")))):
		return null
	var redirectTarget = ("normal" if JS.includes(["randomNormal", "adjacentFoe"], JS.getp(move, "target")) else JS.getp(move, "target"))
	if battle.validTarget(JS.getp(battle.effectState, "target"), source, redirectTarget):
		if JS.getp(move, "smartTarget"):
			JS.setp(move, "smartTarget", false)
		if (not JS.seq(JS.getp(battle.effectState, "target"), target)):
			battle.add("-activate", JS.getp(battle.effectState, "target"), "ability: Hydrostatic Positivity")
		return JS.getp(battle.effectState, "target")

static func _hydrostaticpositivity_onDamage_90(battle, damage = null, target = null, source = null, effect = null):
	if ((((JS.seq(target.hp, target.maxhp)) and ((damage >= JS.to_num(target.hp))))) and (((null if JS.nullish(effect) else JS.getp(effect, "effectType")) == "Move"))):
		battle.add("-ability", target, "Hydrostatic Positivity")
		return (target.hp - 1)

static func _hydrostaticpositivity_onSourceModifyAccuracy_91(battle, accuracy = null, target = null, source = null, move = null):
	if (not (JS.type_of(accuracy) == "number")):
		return null
	if JS.includes(["Electric", "Water"], JS.getp(move, "type")):
		battle.debug("Hydrostatic Positivity - enhancing accuracy")
		return battle.chainModify([5325, 4096])

static func _illiterit_onTryHit_92(battle, target = null, source = null, move = null):
	if (((not JS.seq(target, source))) and ((JS.getp(JS.getp(move, "id"), "length") >= 12))):
		battle.add("-immune", target, "[from] ability: Illiterit")
		battle.add(("c:|" + PSModGen9ssbScripts.getName("in the hills") + "|Gee " + source.name + ", maybe I should get a dictionary so I can understand what move you just used."))
		return JS.NULL

static func _mimeknowsbest_onStart_93(battle, target = null):
	var randomMove = ["Light Screen", "Reflect", "Protect", "Detect", "Barrier", "Spiky Shield", "Baneful Bunker", "Safeguard", "Mist", "King's Shield", "Magic Coat", "Aurora Veil"]
	var move = battle.dex.getActiveMove(battle.sample(randomMove))
	if (JS.getp(move, "name") == "Aurora Veil"):
		JS.del(move, "onTry")
	battle.actions.useMove(move, target)

static func _fortifyingfrost_onModifySpA_94(battle, spa = null, pokemon = null):
	if JS.includes(["hail", "snowscape"], pokemon.effectiveWeather()):
		return battle.chainModify(1.5)

static func _fortifyingfrost_onModifySpD_95(battle, spd = null, pokemon = null):
	if JS.includes(["hail", "snowscape"], pokemon.effectiveWeather()):
		return battle.chainModify(1.5)

static func _deserteddunes_onStart_96(battle, source = null):
	battle.field.setWeather("deserteddunes")

static func _deserteddunes_onAnySetWeather_97(battle, target = null, source = null, weather = null):
	if ((JS.seq(JS.getp(battle.field.getWeather(), "id"), "deserteddunes")) and (not (JS.includes(PSModGen9ssbAbilities.STRONG_WEATHERS, JS.getp(weather, "id"))))):
		return false

static func _deserteddunes_onEnd_98(battle, pokemon = null):
	if (not JS.seq(JS.getp(battle.field.weatherState, "source"), pokemon)):
		return null
	var _it1 = battle.getAllActive()
	var _i2 = 0
	while _i2 < _it1.size():
		var target = _it1[_i2]
		_i2 += 1
		if JS.seq(target, pokemon):
			continue
		if target.hasAbility("deserteddunes"):
			JS.setp(battle.field.weatherState, "source", target)
			return null
	battle.field.clearWeather()

static func _anfield_onStart_99(battle, target = null):
	var success = false
	if JS.truthy(battle.field.terrain):
		success = battle.field.clearTerrain()
	var _it1 = battle.sides
	var _i2 = 0
	while _i2 < _it1.size():
		var side = _it1[_i2]
		_i2 += 1
		var remove = ["reflect", "lightscreen", "auroraveil", "safeguard", "mist", "spikes", "toxicspikes", "stealthrock", "stickyweb", "gmaxsteelsurge"]
		var _it3 = remove
		var _i4 = 0
		while _i4 < _it3.size():
			var sideCondition = _it3[_i4]
			_i4 += 1
			if side.removeSideCondition(sideCondition):
				battle.add("-sideend", side, JS.getp(battle.dex.conditions.get_(sideCondition), "name"), "[from] ability: Anfield", ("[of] " + JS.string(target)))
	var _it5 = PSModGen9ssbScripts.PSEUDO_WEATHERS
	var _i6 = 0
	while _i6 < _it5.size():
		var pseudoWeather = _it5[_i6]
		_i6 += 1
		if battle.field.removePseudoWeather(pseudoWeather):
			success = true
	if success:
		battle.add("-activate", target, "ability: Anfield")
	battle.field.addPseudoWeather("anfieldatmosphere", target, target.getAbility())

static func _youllneverwalkalone_onStart_100(battle, pokemon = null):
	if battle.field.getPseudoWeather("anfieldatmosphere"):
		battle.add("-ability", pokemon, "You'll Never Walk Alone")

static func _youllneverwalkalone_onModifyAtk_101(battle, atk = null, source = null, target = null, move = null):
	if battle.field.getPseudoWeather("anfieldatmosphere"):
		battle.debug("You'll Never Walk Alone atk boost")
		return battle.chainModify([5120, 4096])

static func _youllneverwalkalone_onModifyDef_102(battle, def = null, target = null, source = null, move = null):
	if battle.field.getPseudoWeather("anfieldatmosphere"):
		battle.debug("You'll Never Walk Alone def boost")
		return battle.chainModify([5120, 4096])

static func _youllneverwalkalone_onModifySpD_103(battle, spd = null, target = null, source = null, move = null):
	if battle.field.getPseudoWeather("anfieldatmosphere"):
		battle.debug("You'll Never Walk Alone spd boost")
		return battle.chainModify([5120, 4096])

static func _youllneverwalkalone_onModifySpe_104(battle, spe = null, pokemon = null):
	if battle.field.getPseudoWeather("anfieldatmosphere"):
		battle.debug("You'll Never Walk Alone spe boost")
		return battle.chainModify([5120, 4096])

static func _peerpressure_onStart_105(battle, pokemon = null):
	battle.add("-ability", pokemon, "Peer Pressure")
	var _f1 = func(moveSlot = null):
		return JS.seq(JS.getp(moveSlot, "id"), "trumpcard")
	var trumpCard = JS.find(pokemon.moveSlots, _f1)
	if JS.truthy(trumpCard):
		JS.setp(trumpCard, "pp", 1)

static func _peerpressure_onAnyDeductPP_106(battle, target = null, source = null):
	return 3

static func _peerpressure_onResidual_107(battle, source = null, target = null, effect = null):
	var _f1 = func(moveSlot = null):
		return JS.seq(JS.getp(moveSlot, "id"), "trumpcard")
	var trumpCard = JS.find(source.moveSlots, _f1)
	if JS.truthy(trumpCard):
		JS.setp(trumpCard, "pp", 1)

static func _surehitsorcery_onAnyInvulnerability_108(battle, target = null, source = null, move = null):
	if ((JS.truthy(move)) and (((JS.seq(source, JS.getp(battle.effectState, "target"))) or (JS.seq(target, JS.getp(battle.effectState, "target")))))):
		return 0

static func _surehitsorcery_onAnyAccuracy_109(battle, accuracy = null, target = null, source = null, move = null):
	if ((JS.truthy(move)) and (((JS.seq(source, JS.getp(battle.effectState, "target"))) or (JS.seq(target, JS.getp(battle.effectState, "target")))))):
		return true
	return accuracy

static func _surehitsorcery_onModifyPriority_110(battle, priority = null, pokemon = null, target = null, move = null):
	if ((null if JS.nullish(move) else JS.getp(move, "category")) == "Status"):
		JS.setp(move, "pranksterBoosted", true)
		return (priority + 1)

static func _surehitsorcery_onStart_111(battle, source = null):
	battle.field.setTerrain("grassyterrain")

static func _superskilled_onModifyMove_112(battle, move = null):
	if ((((JS.truthy(JS.getp(move, "multihit"))) and ((JS.getp(move, "multihit") is Array)))) and (JS.truthy(JS.getp(move, "multihit").size()))):
		JS.setp(move, "multihit", JS.getp(JS.getp(move, "multihit"), 1))
	if JS.getp(move, "multiaccuracy"):
		JS.del(move, "multiaccuracy")

static func _superskilled_onSourceModifyDamage_113(battle, damage = null, source = null, target = null, move = null):
	if (JS.to_num(target.hp) >= JS.to_num(target.maxhp)):
		battle.debug("Multiscale weaken")
		return battle.chainModify(0.5)

static func _flashfreeze_onSourceModifyAtk_114(battle, atk = null, attacker = null, defender = null, move = null):
	if (JS.getp(move, "type") == "Fire"):
		battle.debug("Heatproof Atk weaken")
		return battle.chainModify(0.5)

static func _flashfreeze_onSourceModifySpA_115(battle, atk = null, attacker = null, defender = null, move = null):
	if (JS.getp(move, "type") == "Fire"):
		battle.debug("Heatproof SpA weaken")
		return battle.chainModify(0.5)

static func _flashfreeze_onDamage_116(battle, damage = null, target = null, source = null, effect = null):
	if JS.seq((null if JS.nullish(effect) else JS.getp(effect, "id")), "brn"):
		return JS.div(damage, 2)

static func _flashfreeze_onSourceModifyDamage_117(battle, damage = null, source = null, target = null, move = null):
	if (((((JS.getp(move, "category") == "Special")) and ((JS.to_num(JS.getp(source.boosts, "spa")) > 0)))) or ((((JS.getp(move, "category") == "Physical")) and ((JS.to_num(JS.getp(source.boosts, "atk")) > 0))))):
		return battle.chainModify(0.75)

static func _idealizedworld_onStart_118(battle, pokemon = null):
	var target = pokemon.side.foe
	battle.add("-ability", pokemon, "Idealized World")
	var displayText = ["spikes", "toxicspikes", "stealthrock", "stickyweb", "gmaxsteelsurge"]
	var _it1 = JS.keys(target.sideConditions)
	var _i2 = 0
	while _i2 < _it1.size():
		var targetCondition = _it1[_i2]
		_i2 += 1
		if ((target.removeSideCondition(targetCondition)) and (JS.includes(displayText, targetCondition))):
			battle.add("-sideend", target, JS.getp(battle.dex.conditions.get_(targetCondition), "name"), "[from] ability: Idealized World", ("[of] " + JS.string(pokemon)))
	var _it3 = JS.keys(pokemon.side.sideConditions)
	var _i4 = 0
	while _i4 < _it3.size():
		var sideCondition = _it3[_i4]
		_i4 += 1
		if ((pokemon.side.removeSideCondition(sideCondition)) and (JS.includes(displayText, sideCondition))):
			battle.add("-sideend", pokemon.side, JS.getp(battle.dex.conditions.get_(sideCondition), "name"), "[from] ability: Idealized World", ("[of] " + JS.string(pokemon)))
	battle.field.clearTerrain()
	battle.field.clearWeather()
	var _it5 = PSModGen9ssbScripts.PSEUDO_WEATHERS
	var _i6 = 0
	while _i6 < _it5.size():
		var pseudoWeather = _it5[_i6]
		_i6 += 1
		battle.field.removePseudoWeather(pseudoWeather)
	battle.add("-clearallboost")
	var _it7 = battle.getAllActive()
	var _i8 = 0
	while _i8 < _it7.size():
		var poke = _it7[_i8]
		_i8 += 1
		poke.clearBoosts()

static func _pyrotechnic_onModifyCritRatio_119(battle, critRatio = null, source = null, target = null):
	if JS.seq((null if JS.nullish(target) else target.status), "brn"):
		return 5

static func _lowtidehightide_onStart_120(battle, source = null):
	battle.field.addPseudoWeather("gravity", source)

static func _lowtidehightide_onTryHit_121(battle, target = null, source = null, move = null):
	if (((not JS.seq(target, source))) and ((JS.getp(move, "type") == "Water"))):
		battle.add("-immune", target, "[from] ability: Low Tide, High Tide")
		return JS.NULL

static func _lowtidehightide_onFoeTrapPokemon_122(battle, pokemon = null):
	if ((pokemon.hasType("Water")) and (pokemon.isAdjacent(JS.getp(battle.effectState, "target")))):
		pokemon.tryTrap(true)

static func _lowtidehightide_onFoeMaybeTrapPokemon_123(battle, pokemon = null, source = null):
	if not (source):
		source = JS.getp(battle.effectState, "target")
	if ((not (source)) or (not (pokemon.isAdjacent(source)))):
		return null
	if ((not (pokemon.knownType)) or (pokemon.hasType("Water"))):
		pokemon.maybeTrapped = true

static func _magicaura_onDamage_124(battle, damage = null, target = null, source = null, effect = null):
	if (not (JS.getp(effect, "effectType") == "Move")):
		if (JS.getp(effect, "effectType") == "Ability"):
			battle.add("-activate", source, ("ability: " + JS.getp(effect, "name")))
		return false

static func _magicaura_onTryHit_125(battle, target = null, source = null, move = null):
	if ((((JS.seq(target, source)) or (JS.getp(move, "hasBounced")))) or (not (JS.truthy(JS.getp(JS.getp(move, "flags"), "reflectable"))))):
		return null
	var newMove = battle.dex.getActiveMove(JS.getp(move, "id"))
	JS.setp(newMove, "hasBounced", true)
	JS.setp(newMove, "pranksterBoosted", false)
	battle.actions.useMove(newMove, target, {"target": source})
	return JS.NULL

static func _magicaura_onAllyTryHitSide_126(battle, target = null, source = null, move = null):
	if ((((target.isAlly(source)) or (JS.getp(move, "hasBounced")))) or (not (JS.truthy(JS.getp(JS.getp(move, "flags"), "reflectable"))))):
		return null
	var newMove = battle.dex.getActiveMove(JS.getp(move, "id"))
	JS.setp(newMove, "hasBounced", true)
	JS.setp(newMove, "pranksterBoosted", false)
	battle.actions.useMove(newMove, JS.getp(battle.effectState, "target"), {"target": source})
	return JS.NULL

static func _powerabuse_onStart_127(battle):
	battle.field.setWeather("sunnyday")

static func _powerabuse_onSourceModifyDamage_128(battle):
	return battle.chainModify(0.4)

static func _powerabuse_onDamagingHit_129(battle, damage = null, target = null, source = null, move = null):
	if (((JS.getp(move, "category") == "Physical")) and (battle.randomChance(1, 5))):
		source.trySetStatus("brn", target)

static func _dynamictyping_onStart_130(battle, pokemon = null):
	battle.add("-ability", pokemon, "Dynamic Typing")

static func _dynamictyping_onAnyModifyType_131(battle, move = null, pokemon = null, target = null):
	JS.setp(move, "type", "???")

static func _endround_onStart_132(battle, pokemon = null):
	if battle.suppressingAbility(pokemon):
		return null
	battle.add("-ability", pokemon, "End Round")
	battle.add("-message", "A new round is starting! Resetting the field...")
	battle.field.clearWeather()
	battle.field.clearTerrain()
	var _it1 = PSModGen9ssbScripts.PSEUDO_WEATHERS
	var _i2 = 0
	while _i2 < _it1.size():
		var pseudoWeather = _it1[_i2]
		_i2 += 1
		battle.field.removePseudoWeather(pseudoWeather)
	var _it3 = battle.sides
	var _i4 = 0
	while _i4 < _it3.size():
		var side = _it3[_i4]
		_i4 += 1
		var remove = ["reflect", "lightscreen", "auroraveil", "safeguard", "mist", "spikes", "toxicspikes", "stealthrock", "stickyweb", "gmaxsteelsurge", "bioticorbfoe", "bioticorbself", "tailwind", "luckychant", "alting"]
		var _it5 = remove
		var _i6 = 0
		while _i6 < _it5.size():
			var sideCondition = _it5[_i6]
			_i6 += 1
			if side.removeSideCondition(sideCondition):
				battle.add("-sideend", side, JS.getp(battle.dex.conditions.get_(sideCondition), "name"), "[from] ability: End Round", ("[of] " + JS.string(pokemon)))
	var _it7 = battle.getAllActive()
	var _i8 = 0
	while _i8 < _it7.size():
		var mon = _it7[_i8]
		_i8 += 1
		var volatilesToClear = ["substitute", "aquaring", "snack", "attract", "confusion", "bide", "partiallytrapped", "perfectmimic", "mustrecharge", "defensecurl", "disable", "focusenergy", "dragoncheer", "embargo", "endure", "gastroacid", "foresight", "glaiverush", "grudge", "healblock", "imprison", "curse", "leechseed", "magnetrise", "minimize", "miracleeye", "nightmare", "noretreat", "octolock", "lockedmove", "powder", "powershift", "powertrick", "rage", "ragepowder", "roost", "saltcure", "smackdown", "snatch", "sparklingaria", "spotlight", "stockpile", "syrupbomb", "tarshot", "taunt", "telekinesis", "torment", "uproar", "yawn", "flashfire", "protosynthesis", "quarkdrive", "slowstart", "truant", "unburden", "metronome", "beakblast", "charge", "echoedvoice", "encore", "focuspunch", "furycutter", "gmaxcannonade", "gmaxchistrike", "gmaxvinelash", "gmaxvolcalith", "gmaxwildfire", "iceball", "rollout", "laserfocus", "lockon", "perishsong", "shelltrap", "throatchop", "trapped", "ultramystik", "choicelock", "stall", "catstampofapproval", "beefed", "boiled", "flipped", "therollingspheal", "treasurebag", "torisstori", "anyonecanbekilled", "sigilsstorm", "wonderwing", "riseabove", "superrollout", "meatgrinder", "risingsword"]
		var _it9 = volatilesToClear
		var _i10 = 0
		while _i10 < _it9.size():
			var volatile = _it9[_i10]
			_i10 += 1
			if JS.truthy(JS.getp(mon.volatiles, volatile)):
				if (volatile == "perishsong"):
					JS.del(mon.volatiles, volatile)
				else:
					mon.removeVolatile(volatile)
				if (volatile == "flipped"):
					PSModGen9ssbScripts.changeSet(battle, mon, JS.getp(PSModsGen9ssbRandomTeamsMod.ssbSets, "Clem"))
					battle.add(("c:|" + PSModGen9ssbScripts.getName("Clem") + "|┬──┬◡ﾉ(° -°ﾉ)"))
				battle.add("-activate", pokemon, "ability: End Round")
		mon.clearBoosts()
		battle.add("-clearboost", mon, "[from] ability: End Round", ("[of] " + JS.string(pokemon)))

static func _tatsuglare_onModifyMove_133(battle, move = null, pokemon = null, target = null):
	if (not (JS.getp(move, "category") == "Status")):
		JS.setp(move, "overrideOffensiveStat", "spa")

static func _tatsuglare_onModifyDef_134(battle, def = null):
	return battle.chainModify(2)

static func _timedilation_onBasePower_135(battle, basePower = null, attacker = null, defender = null, move = null):
	var turnMultiplier = JS.floor_(JS.div(battle.turn, 10))
	var bpMod = (1 + ((0.1 * turnMultiplier)))
	if (bpMod > 2):
		bpMod = 2
	return battle.chainModify(bpMod)

static func _therollingspheal_onStart_136(battle, pokemon = null):
	pokemon.addVolatile("therollingspheal")

static func _therollingspheal_onSourceHit_137(battle, target = null, source = null, move = null):
	if ((JS.truthy(JS.getp(JS.getp(move, "flags"), "contact"))) and ((JS.getp(move, "category") == "Physical"))):
		battle.add("-activate", source, "ability: The Rolling Spheal")
		battle.boost({"spe": 1}, source, source, move)

static func _therollingspheal_onStart_138(battle, pokemon = null):
	JS.setp(battle.effectState, "lastMove", "")
	JS.setp(battle.effectState, "numConsecutive", 0)

static func _therollingspheal_onTryMove_139(battle, pokemon = null, target = null, move = null):
	if not (pokemon.hasAbility("therollingspheal")):
		pokemon.removeVolatile("therollingspheal")
		return null
	if ((JS.seq(JS.getp(battle.effectState, "lastMove"), JS.getp(move, "id"))) and (pokemon.moveLastTurnResult)):
		JS.setp(battle.effectState, "numConsecutive", JS.to_num(JS.getp(battle.effectState, "numConsecutive")) + 1)
	elif JS.truthy(JS.getp(pokemon.volatiles, "twoturnmove")):
		if (not JS.seq(JS.getp(battle.effectState, "lastMove"), JS.getp(move, "id"))):
			JS.setp(battle.effectState, "numConsecutive", 1)
		else:
			JS.setp(battle.effectState, "numConsecutive", JS.to_num(JS.getp(battle.effectState, "numConsecutive")) + 1)
	else:
		JS.setp(battle.effectState, "numConsecutive", 0)
	JS.setp(battle.effectState, "lastMove", JS.getp(move, "id"))

static func _therollingspheal_onModifyDamage_140(battle, damage = null, source = null, target = null, move = null):
	if (JS.to_num(JS.getp(battle.effectState, "numConsecutive")) > 0):
		battle.debug("Current Metronome boost: 6144/4096")
		return battle.chainModify([6144, 4096])

static func _therollingspheal_onAfterMove_141(battle, source = null, target = null, move = null):
	if (JS.to_num(JS.getp(battle.effectState, "numConsecutive")) > 5):
		JS.setp(battle.effectState, "numConsecutive", 0)

static func _harambehit_onModifyMove_142(battle, move = null):
	if JS.truthy(JS.getp(JS.getp(move, "flags"), "contact")):
		JS.del(JS.getp(move, "flags"), "protect")

static func _harambehit_onBasePower_143(battle, basePower = null, attacker = null, defender = null, move = null):
	if JS.truthy(JS.getp(JS.getp(move, "flags"), "punch")):
		battle.debug("Harambe Hit boost")
		return battle.chainModify([6554, 4096])

static func _eoncall_onAfterMove_144(battle, source = null, target = null, move = null):
	if (((JS.getp(move, "category") == "Status")) and ((JS.getp(source.species, "baseSpecies") == "Latias"))):
		PSModGen9ssbScripts.changeSet(battle, source, JS.getp(PSModsGen9ssbRandomTeamsMod.ssbSets, "MyPearl"), true)
	elif (((JS.getp(move, "category") == "Special")) and ((JS.getp(source.species, "baseSpecies") == "Latios"))):
		PSModGen9ssbScripts.changeSet(battle, source, JS.getp(PSModsGen9ssbRandomTeamsMod.ssbSets, "MyPearl-Latias"), true)

static func _weatherproof_onSourceModifyAtk_145(battle, atk = null, attacker = null, defender = null, move = null):
	if (((JS.getp(move, "type") == "Water")) or ((JS.getp(move, "type") == "Fire"))):
		battle.debug("Weatherproof weaken")
		return battle.chainModify(0.5)

static func _weatherproof_onSourceModifySpA_146(battle, atk = null, attacker = null, defender = null, move = null):
	if (((JS.getp(move, "type") == "Water")) or ((JS.getp(move, "type") == "Fire"))):
		battle.debug("Weatherproof weaken")
		return battle.chainModify(0.5)

static func _pranksterplus_onModifyPriority_147(battle, priority = null, pokemon = null, target = null, move = null):
	if ((null if JS.nullish(move) else JS.getp(move, "category")) == "Status"):
		return (priority + 1)

static func _ventcrosser_onAfterMove_148(battle, source = null, target = null, move = null):
	battle.actions.useMove("Baton Pass", source)

static func _adorablegrace_onModifyMove_149(battle, move = null):
	if JS.truthy(JS.getp(move, "secondaries")):
		battle.debug("doubling secondary chance")
		var _it1 = JS.getp(move, "secondaries")
		var _i2 = 0
		while _i2 < _it1.size():
			var secondary = _it1[_i2]
			_i2 += 1
			if JS.truthy(JS.getp(secondary, "chance")):
				JS.setp(secondary, "chance", JS.getp(secondary, "chance") * 2)
	if JS.truthy((null if JS.nullish(JS.getp(move, "self")) else JS.getp(JS.getp(move, "self"), "chance"))):
		JS.setp(JS.getp(move, "self"), "chance", JS.getp(JS.getp(move, "self"), "chance") * 2)

static func _drifting_onDamagingHit_150(battle, damage = null, target = null, source = null, move = null):
	if ((JS.truthy(JS.getp(JS.getp(source.getAbility(), "flags"), "failskillswap"))) or (JS.truthy(JS.getp(target.volatiles, "dynamax")))):
		return null
	if battle.checkMoveMakesContact(move, source, target):
		var targetCanBeSet = battle.runEvent("SetAbility", target, source, battle.effect, source.ability)
		if not (JS.truthy(targetCanBeSet)):
			return targetCanBeSet
		var sourceAbility = source.setAbility("drifting", target)
		if not (JS.truthy(sourceAbility)):
			return null
		if target.isAlly(source):
			battle.add("-activate", target, "Skill Swap", "", "", ("[of] " + JS.string(source)))
		else:
			battle.add("-activate", target, "ability: Drifting", JS.getp(battle.dex.abilities.get_(sourceAbility), "name"), "Drifting", ("[of] " + JS.string(source)))
		target.setAbility(sourceAbility)

static func _drifting_onModifyAtk_151(battle, atk = null, attacker = null, defender = null):
	if ((defender) and (not (JS.truthy(defender.activeTurns)))):
		battle.debug("Stakeout boost")
		return battle.chainModify(2)

static func _drifting_onModifySpA_152(battle, atk = null, attacker = null, defender = null):
	if ((defender) and (not (JS.truthy(defender.activeTurns)))):
		battle.debug("Stakeout boost")
		return battle.chainModify(2)

static func _ctiershitposter_onDamage_153(battle, damage = null, target = null, source = null, effect = null):
	if JS.nullish(JS.getp(target.m, "damageTaken")):
		JS.setp(target.m, "damageTaken", 0)
	JS.setp(target.m, "damageTaken", JS.add(JS.getp(target.m, "damageTaken"), damage))
	if ((JS.truthy(target.set_)) and (not (JS.getp(target.set_, "shiny")))):
		if (JS.to_num(JS.getp(target.m, "damageTaken")) >= 420):
			JS.setp(target.set_, "shiny", true)
			if not (JS.truthy(target.hp)):
				return battle.add(("c:|" + PSModGen9ssbScripts.getName("PartMan") + "|MWAHAHA NOW YOU - oh I'm dead"))
			battle.add(("c:|" + PSModGen9ssbScripts.getName("PartMan") + "|That's it. Get ready to be rapid-fire hugged."))
			target.clearBoosts()
			battle.add("-clearboost", target)
			battle.boost({"atk": 1, "def": -1, "spa": 1, "spd": -1, "spe": 1})
			var details = target.getUpdatedDetails()
			target.details = details
			battle.add("replace", target, details)

static func _ctiershitposter_onModifyMove_154(battle, move = null, pokemon = null):
	if JS.getp(pokemon.set_, "shiny"):
		JS.setp(move, "ignoreAbility", true)

static func _ctiershitposter_onStart_155(battle, pokemon = null):
	if not (JS.getp(pokemon.set_, "shiny")):
		battle.boost({"atk": -1, "def": 1, "spa": -1, "spd": 1})
	else:
		battle.boost({"atk": 1, "def": -1, "spa": 1, "spd": -1, "spe": 1})

static func _godsmercy_onStart_156(battle, source = null):
	battle.field.setTerrain("grassyterrain")
	var allies = ([] + JS.iter(source.side.pokemon) + JS.iter(((null if JS.nullish(source.side.allySide) else source.side.allySide.pokemon) if JS.truthy((null if JS.nullish(source.side.allySide) else source.side.allySide.pokemon)) else [])))
	var _it1 = allies
	var _i2 = 0
	while _i2 < _it1.size():
		var ally = _it1[_i2]
		_i2 += 1
		if (((not JS.seq(ally, source))) and (ally.hasAbility("sapsipper"))):
			continue
		ally.cureStatus()

static func _lasthymn_onStart_157(battle, pokemon = null):
	if JS.truthy(pokemon.side.totalFainted):
		battle.add("-activate", pokemon, "ability: Last Hymn")
		var fallen = JS.min_(pokemon.side.totalFainted, 5)
		battle.add("-start", pokemon, ("fallen" + JS.string(fallen)), "[silent]")
		JS.setp(battle.effectState, "fallen", fallen)

static func _lasthymn_onEnd_158(battle, pokemon = null):
	battle.add("-end", pokemon, ("fallen" + JS.string(JS.getp(battle.effectState, "fallen"))), "[silent]")

static func _lasthymn_onFoeBasePower_159(battle, basePower = null, attacker = null, defender = null, move = null):
	if JS.truthy(JS.getp(battle.effectState, "fallen")):
		return battle.chainModify([10, (JS.add(10, JS.getp(battle.effectState, "fallen")))])

static func _pulseluck_onBasePower_160(battle, basePower = null, attacker = null, defender = null, move = null):
	if JS.truthy(JS.getp(JS.getp(move, "flags"), "pulse")):
		return battle.chainModify(1.5)

static func _pulseluck_onModifyCritRatio_161(battle, critRatio = null):
	return (critRatio + 1)

static func _hardcorehustle_onStart_162(battle, pokemon = null):
	if JS.truthy(pokemon.side.totalFainted):
		battle.add("-activate", pokemon, "ability: Hardcore Hustle")
		var fallen = JS.min_(pokemon.side.totalFainted, 5)
		battle.add("-start", pokemon, ("fallen" + JS.string(fallen)), "[silent]")
		JS.setp(battle.effectState, "fallen", fallen)

static func _hardcorehustle_onEnd_163(battle, pokemon = null):
	battle.add("-end", pokemon, ("fallen" + JS.string(JS.getp(battle.effectState, "fallen"))), "[silent]")

static func _hardcorehustle_onBasePower_164(battle, basePower = null, attacker = null, defender = null, move = null):
	if JS.truthy(JS.getp(battle.effectState, "fallen")):
		var powMod = [1, 1.15, 1.3, 1.45, 1.6, 1.75]
		battle.debug(("Hardcore Hustle boost: " + JS.string(JS.getp(powMod, JS.getp(battle.effectState, "fallen")))))
		return battle.chainModify(JS.getp(powMod, JS.getp(battle.effectState, "fallen")))

static func _hardcorehustle_onSourceModifyAccuracy_165(battle, accuracy = null, target = null, source = null, move = null):
	if JS.truthy(JS.getp(battle.effectState, "fallen")):
		var accMod = [1, 0.95, 0.9, 0.85, 0.8, 0.75]
		battle.debug(("Hardcore Hustle debuff: " + JS.string(JS.getp(accMod, JS.getp(battle.effectState, "fallen")))))
		return battle.chainModify(JS.getp(accMod, JS.getp(battle.effectState, "fallen")))

static func _fancyscarf_onDamage_166(battle, damage = null, target = null, source = null, effect = null):
	if (not (JS.getp(effect, "effectType") == "Move")):
		if (JS.getp(effect, "effectType") == "Ability"):
			battle.add("-activate", source, ("ability: " + JS.getp(effect, "name")))
		return false

static func _fancyscarf_onModifySecondaries_167(battle, secondaries = null):
	battle.debug("Fancy Scarf prevent secondary")
	var _f1 = func(effect = null):
		return (not not (JS.truthy(JS.getp(effect, "self"))))
	return JS.filter(secondaries, _f1)

static func _highperformancecomputing_onResidual_168(battle, source = null):
	var _f1 = func(i = null):
		return (((not (i == "Stellar"))) and ((not JS.seq(i, JS.getp(source.getTypes(), 0)))))
	var type = battle.sample(JS.filter(battle.dex.types.names(), _f1))
	if source.setType(type):
		battle.add("-start", source, "typechange", type, "[from] ability: High Performance Computing")

static func _antipelau_onStart_169(battle, target = null):
	battle.boost({"spa": 2}, target)
	battle.actions.useMove(battle.dex.getActiveMove("wish"), target, {"target": target, "sourceEffect": battle.dex.abilities.get_("antipelau")})

static func _rainysaura_onStart_170(battle, source = null):
	if battle.suppressingAbility(source):
		return null
	if ((JS.seq(JS.getp(source.species, "id"), "kyogre")) and (JS.seq(source.item, "blueorb"))):
		return null
	battle.field.setWeather("raindance")

static func _rainysaura_onAnyBasePower_171(battle, basePower = null, source = null, target = null, move = null):
	if ((((JS.seq(target, source)) or ((JS.getp(move, "category") == "Status")))) or ((not (JS.getp(move, "type") == "Psychic")))):
		return null
	if not ((null if JS.nullish(JS.getp(move, "auraBooster")) else JS.getp(move, "auraBooster").hasAbility("Rainy's Aura"))):
		JS.setp(move, "auraBooster", JS.getp(battle.effectState, "target"))
	if (not JS.seq(JS.getp(move, "auraBooster"), JS.getp(battle.effectState, "target"))):
		return null
	return battle.chainModify([(3072 if JS.getp(move, "hasAuraBreak") else 5448), 4096])

static func _ultramystik_onStart_172(battle, target = null):
	if not (JS.truthy(JS.getp(battle.effectState, "superHit"))):
		target.addVolatile("ultramystik")

static func _ultramystik_onEnd_173(battle, pokemon = null):
	JS.del(JS.getp(pokemon, "volatiles"), "ultramystik")
	battle.add("-end", pokemon, "Ultra Mystik", "[silent]")

static func _ultramystik_onSourceModifyDamage_174(battle, damage = null, source = null, target = null, move = null):
	if (JS.to_num(JS.getp(target.getMoveHitData(move), "typeMod")) > 0):
		JS.setp(battle.effectState, "superHit", true)
		target.removeVolatile("ultramystik")
		target.setAbility("Healer", JS.NULL, JS.NULL, true)
		target.baseAbility = target.ability

static func _ultramystik_onStart_175(battle, pokemon = null, source = null, effect = null):
	battle.add("-activate", pokemon, "ability: Ultra Mystik")
	battle.add("-start", pokemon, "ultramystik")

static func _ultramystik_onModifyAtk_176(battle, atk = null, pokemon = null):
	if pokemon.ignoringAbility():
		return null
	return battle.chainModify(1.3)

static func _ultramystik_onModifyDef_177(battle, def = null, pokemon = null):
	if pokemon.ignoringAbility():
		return null
	return battle.chainModify(1.3)

static func _ultramystik_onModifySpA_178(battle, spa = null, pokemon = null):
	if pokemon.ignoringAbility():
		return null
	return battle.chainModify(1.3)

static func _ultramystik_onModifySpD_179(battle, spd = null, pokemon = null):
	if pokemon.ignoringAbility():
		return null
	return battle.chainModify(1.3)

static func _ultramystik_onModifySpe_180(battle, spe = null, pokemon = null):
	if pokemon.ignoringAbility():
		return null
	return battle.chainModify(1.3)

static func _ultramystik_onEnd_181(battle, pokemon = null):
	battle.add("-end", pokemon, "Ultra Mystik")

static func _ultramystik_onDamage_182(battle, damage = null, target = null, source = null, effect = null):
	if (not (JS.getp(effect, "effectType") == "Move")):
		if (JS.getp(effect, "effectType") == "Ability"):
			battle.add("-activate", source, ("ability: " + JS.getp(effect, "name")))
		return false

static func _ultramystik_onResidual_183(battle, pokemon = null):
	battle.heal(JS.div(pokemon.baseMaxhp, 16), pokemon, pokemon, pokemon.getAbility())

static func _monkeseemonkedo_onStart_184(battle, pokemon = null):
	var totaldef = 0
	var totalspd = 0
	var _it1 = pokemon.foes()
	var _i2 = 0
	while _i2 < _it1.size():
		var target = _it1[_i2]
		_i2 += 1
		totaldef = totaldef + target.getStat("def", false, true)
		totalspd = totalspd + target.getStat("spd", false, true)
	if ((JS.truthy(totaldef)) and ((totaldef >= totalspd))):
		battle.boost({"spa": 1})
	elif JS.truthy(totalspd):
		battle.boost({"atk": 1})
	var _f3 = func(foeActive = null):
		return JS.seq(foeActive.ability, "noability")
	if JS.some(pokemon.adjacentFoes(), _f3):
		JS.setp(battle.effectState, "gaveUp", true)
	if pokemon.hasItem("Ability Shield"):
		battle.add("-block", pokemon, "item: Ability Shield")
		JS.setp(battle.effectState, "gaveUp", true)

static func _monkeseemonkedo_onUpdate_185(battle, pokemon = null):
	if ((not (pokemon.isStarted)) or (JS.truthy(JS.getp(battle.effectState, "gaveUp")))):
		return null
	var _f1 = func(target = null):
		return ((not (JS.truthy(JS.getp(JS.getp(target.getAbility(), "flags"), "notrace")))) and ((not JS.seq(target.ability, "noability"))))
	var possibleTargets = JS.filter(pokemon.adjacentFoes(), _f1)
	if not (JS.truthy(possibleTargets.size())):
		return null
	var target_2 = battle.sample(possibleTargets)
	var ability = target_2.getAbility()
	if JS.truthy(pokemon.setAbility(ability)):
		battle.add("-ability", pokemon, ability, "[from] ability: Monke See Monke Do", ("[of] " + JS.string(target_2)))

static func _builtdifferent_onDamagingHit_186(battle, damage = null, target = null, source = null, effect = null):
	battle.boost({"def": 1})

static func _builtdifferent_onModifyPriority_187(battle, priority = null, pokemon = null, target = null, move = null):
	if ((null if JS.nullish(move) else JS.getp(move, "type")) == "Normal"):
		return (priority + 1)

static func _hardheaded_onBasePower_188(battle, basePower = null, attacker = null, defender = null, move = null):
	if ((JS.truthy(JS.getp(move, "recoil"))) or (JS.getp(move, "hasCrashDamage"))):
		battle.debug("Reckless boost")
		return battle.chainModify([4915, 4096])

static func _hardheaded_onDamage_189(battle, damage = null, target = null, source = null, effect = null):
	if JS.seq(JS.getp(effect, "id"), "recoil"):
		if not (JS.truthy(battle.activeMove)):
			JS.throw_error(JS.error("Battle.activeMove is null", "Error"))
			return null
		if (not JS.seq(JS.getp(battle.activeMove, "id"), "struggle")):
			return JS.NULL

static func _hotpursuit_onBeforeTurn_190(battle, pokemon = null):
	var action = battle.queue.willMove(pokemon)
	if not (JS.truthy(action)):
		return null
	var move = battle.dex.getActiveMove(JS.getp(action, "move"))
	if (JS.getp(move, "category") == "Status"):
		return null
	pokemon.addVolatile("hotpursuit", pokemon, move)

static func _hotpursuit_onBasePower_191(battle, relayVar = null, source = null, target = null, move = null):
	if ((target.beingCalledBack) or (JS.truthy(target.switchFlag))):
		battle.debug("Pursuit damage boost")
		return (JS.getp(move, "basePower") * 2)
	return JS.getp(move, "basePower")

static func _hotpursuit_onModifyMove_192(battle, move = null, source = null, target = null):
	if (((null if JS.nullish(target) else target.beingCalledBack)) or (JS.truthy((null if JS.nullish(target) else target.switchFlag)))):
		JS.setp(move, "accuracy", true)
		JS.setp(move, "tracksTarget", true)

static func _hotpursuit_onFoeBeforeSwitchOut_193(battle, pokemon = null):
	var source = JS.getp(battle.effectState, "source")
	var move = JS.getp(battle.effectState, "sourceEffect")
	battle.debug("Pursuit start")
	if ((((((not (source.isAdjacent(pokemon))) or (not (JS.truthy(source.hp))))) or (((JS.truthy(JS.getp(source.volatiles, "encore"))) and ((not JS.seq(JS.getp(JS.getp(source.volatiles, "encore"), "move"), JS.getp(move, "id")))))))) or (not (battle.queue.cancelMove(source)))):
		return null
	battle.add("-activate", source, "ability: Hot Pursuit")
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
	battle.actions.runMove(JS.getp(move, "id"), source, source.getLocOf(pokemon), {"sourceEffect": move})

static func _youkaiofthedusk_onModifyDef_194(battle, def = null):
	return battle.chainModify(2)

static func _youkaiofthedusk_onModifyPriority_195(battle, priority = null, pokemon = null, target = null, move = null):
	if ((null if JS.nullish(move) else JS.getp(move, "category")) == "Status"):
		JS.setp(move, "pranksterBoosted", true)
		return (priority + 1)

static func _ancestryritual_onDamage_196(battle, damage = null, target = null, source = null, effect = null):
	if JS.seq(JS.getp(effect, "id"), "recoil"):
		if not (JS.truthy(battle.activeMove)):
			JS.throw_error(JS.error("Battle.activeMove is null", "Error"))
			return null
		if (not JS.seq(JS.getp(battle.activeMove, "id"), "struggle")):
			battle.heal(damage)
			return JS.NULL

static func _ancestryritual_onResidual_197(battle, pokemon = null):
	if (((not (JS.getp(pokemon.baseSpecies, "baseSpecies") == "Typhlosion"))) or (pokemon.transformed)):
		return null
	if (((JS.to_num(pokemon.hp) <= JS.div(pokemon.maxhp, 2))) and ((not JS.seq(JS.getp(pokemon.species, "id"), "typhlosionhisui")))):
		pokemon.formeChange("Typhlosion-Hisui")
	elif (((JS.to_num(pokemon.hp) > JS.div(pokemon.maxhp, 2))) and (JS.seq(JS.getp(pokemon.species, "id"), "typhlosionhisui"))):
		pokemon.formeChange("Typhlosion")

static func _magicalmysterycharge_onStart_198(battle, source = null):
	battle.field.setTerrain("electricterrain")

static func _magicalmysterycharge_onModifySpD_199(battle, spd = null, pokemon = null):
	if battle.field.isTerrain("electricterrain"):
		return battle.chainModify(1.5)

static func _perfectlyimperfect_onSourceModifyAtk_200(battle, atk = null, attacker = null, defender = null, move = null):
	if (((JS.getp(move, "type") == "Ice")) or ((JS.getp(move, "type") == "Fire"))):
		battle.debug("Perfectly Imperfect weaken")
		return battle.chainModify(0.5)

static func _perfectlyimperfect_onSourceModifySpA_201(battle, atk = null, attacker = null, defender = null, move = null):
	if (((JS.getp(move, "type") == "Ice")) or ((JS.getp(move, "type") == "Fire"))):
		battle.debug("Perfectly Imperfect weaken")
		return battle.chainModify(0.5)

static func _spikesofwrath_onDamagingHit_202(battle, damage = null, target = null, source = null, effect = null):
	if not (JS.truthy(target.hp)):
		var side = (source.side.foe if source.isAlly(target) else source.side)
		var spikes = JS.getp(side.sideConditions, "spikes")
		var toxicSpikes = JS.getp(side.sideConditions, "toxicspikes")
		if ((not (JS.truthy(spikes))) or ((JS.to_num(JS.getp(spikes, "layers")) < 3))):
			battle.add("-activate", target, "ability: Spikes of Wrath")
			side.addSideCondition("spikes", target)
		if ((not (JS.truthy(toxicSpikes))) or ((JS.to_num(JS.getp(toxicSpikes, "layers")) < 2))):
			battle.add("-activate", target, "ability: Spikes of Wrath")
			side.addSideCondition("toxicspikes", target)

static func _spikesofwrath_onEatItem_203(battle, item = null, pokemon = null):
	battle.heal(JS.div(pokemon.baseMaxhp, 3))

static func _adaptiveengineering_onResidual_204(battle, source = null):
	var _t2 = null
	if not JS.nullish(source):
		var _t1 = source.foes()
		_t2 = (null if JS.nullish(_t1) else JS.getp(_t1, 0))
	if (_t2 == null):
		return null
	if (source.positiveBoosts() < JS.getp(source.foes(), 0).positiveBoosts()):
		var stats = []
		var stat = null
		for _k3 in JS.keys(source.boosts):
			stat = _k3
			if (((stat == "accuracy")) or ((stat == "evasion"))):
				continue
			if (JS.to_num(JS.getp(source.boosts, stat)) < 6):
				stats.append(stat)
		if JS.truthy(stats.size()):
			var randomStat = battle.sample(stats)
			battle.boost({JS.key(randomStat): 1}, source, source)

static func _ridethesun_onStart_205(battle, source = null):
	if ((JS.seq(JS.getp(source.species, "id"), "groudon")) and (JS.seq(source.item, "redorb"))):
		return null
	battle.field.setWeather("sunnyday")

static func _ridethesun_onModifySpe_206(battle, spe = null, pokemon = null):
	if JS.includes(["sunnyday", "desolateland"], pokemon.effectiveWeather()):
		return battle.chainModify(2)

static func _icanheartheheartbeatingasone_onModifyType_207(battle, move = null, pokemon = null):
	var noModifyType = ["judgment", "multiattack", "naturalgift", "revelationdance", "technoblast", "terrainpulse", "weatherball"]
	if (((((((JS.getp(move, "type") == "Normal")) and (not (JS.includes(noModifyType, JS.getp(move, "id")))))) and (not (((JS.getp(move, "isZ")) and ((not (JS.getp(move, "category") == "Status")))))))) and (not ((((JS.getp(move, "name") == "Tera Blast")) and (pokemon.terastallized))))):
		JS.setp(move, "type", "Fairy")
		JS.setp(move, "typeChangerBoosted", battle.effect)

static func _icanheartheheartbeatingasone_onBasePower_208(battle, basePower = null, pokemon = null, target = null, move = null):
	if JS.seq(JS.getp(move, "typeChangerBoosted"), battle.effect):
		return battle.chainModify([4915, 4096])
	if JS.truthy(JS.getp(JS.getp(move, "flags"), "slicing")):
		battle.debug("Sharpness boost")
		return battle.chainModify(1.5)

static func _icanheartheheartbeatingasone_onSourceAfterFaint_209(battle, length = null, target = null, source = null, effect = null):
	if ((null if JS.nullish(effect) else JS.getp(effect, "effectType")) == "Move"):
		battle.boost({"atk": (-length)}, source)

static func _ghostlyhallow_onModifyMove_210(battle, move = null):
	if not (JS.truthy(JS.getp(move, "ignoreImmunity"))):
		JS.setp(move, "ignoreImmunity", {})
	if (not JS.seq(JS.getp(move, "ignoreImmunity"), true)):
		JS.setp(JS.getp(move, "ignoreImmunity"), "Ghost", true)

static func _overaskedclause_onFoeBeforeMove_211(battle, target = null, source = null, move = null):
	if ((JS.truthy(target.lastMove)) and ((not JS.seq(JS.getp(target.lastMove, "id"), "struggle")))):
		if JS.seq(JS.getp(move, "id"), JS.getp(target.lastMove, "id")):
			battle.attrLastMove("[still]")
			battle.add("cant", target, "ability: Overasked Clause", move, ("[of] " + JS.string(source)))
			return false

static func _protectionofthegelatin_onDamage_212(battle, damage = null, target = null, source = null, effect = null):
	if (not (JS.getp(effect, "effectType") == "Move")):
		if (JS.getp(effect, "effectType") == "Ability"):
			battle.add("-activate", source, ("ability: " + JS.getp(effect, "name")))
		return false

static func _protectionofthegelatin_onDamagingHit_213(battle, damage = null, target = null, source = null, effect = null):
	battle.boost({"def": 1})

static func _stinky_onModifyMove_214(battle, move = null):
	if (not (JS.getp(move, "category") == "Status")):
		battle.debug("Adding Stinky psn/par")
		if not (JS.truthy(JS.getp(move, "secondaries"))):
			JS.setp(move, "secondaries", [])
		var _f1 = func(target = null, source = null):
			var result = battle.random(2)
			if JS.seq(result, 0):
				target.trySetStatus("par", source)
			else:
				target.trySetStatus("psn", source)
		JS.getp(move, "secondaries").append({"chance": 10, "onHit": _f1})

static func _sandsleuth_onStart_215(battle, target = null):
	battle.field.addPseudoWeather("gravity", target)
	var _it1 = target.adjacentFoes()
	var _i2 = 0
	while _i2 < _it1.size():
		var opponent = _it1[_i2]
		_i2 += 1
		if not (JS.truthy(JS.getp(opponent.volatiles, "foresight"))):
			opponent.addVolatile("foresight")

static func _sandsleuth_onFoeTryMove_216(battle, target = null, source = null, move = null):
	if JS.truthy(JS.getp(target.volatiles, "foresight")):
		var targetAllExceptions = ["perishsong", "flowershield", "rototiller"]
		if (((JS.getp(move, "target") == "foeSide")) or ((((JS.getp(move, "target") == "all")) and (not (JS.includes(targetAllExceptions, JS.getp(move, "id"))))))):
			return null
		var dazzlingHolder = JS.getp(battle.effectState, "target")
		if ((((source.isAlly(dazzlingHolder)) or ((JS.getp(move, "target") == "all")))) and ((JS.to_num(JS.getp(move, "priority")) > 0.1))):
			battle.attrLastMove("[still]")
			battle.add("cant", target, "ability: Sand Sleuth", move, ("[of] " + JS.string(source)))
			return false

static func _eternalgenerator_onSwitchOut_217(battle, pokemon = null):
	pokemon.heal(JS.div(pokemon.baseMaxhp, 3))

static func _eternalgenerator_onDamage_218(battle, damage = null, target = null, source = null, effect = null):
	if (not (JS.getp(effect, "effectType") == "Move")):
		if (JS.getp(effect, "effectType") == "Ability"):
			battle.add("-activate", source, ("ability: " + JS.getp(effect, "name")))
		return false

static func _thegraceofjesuschrist_onResidual_219(battle, pokemon = null):
	var _f1 = func(item = null):
		return ((not JS.getp(item, "zMove")) if (JS.getp(item, "onPlate")) else JS.getp(item, "onPlate"))
	var plates = JS.filter(battle.dex.items.all(), _f1)
	var _f2 = func(plate = null):
		return (not JS.seq(JS.call_fn(battle.toID, battle, [plate]), JS.call_fn(battle.toID, battle, [pokemon.item])))
	var item_2 = battle.sample(JS.filter(plates, _f2))
	pokemon.item = ""
	battle.add("-item", pokemon, item_2, "[from] ability: The Grace Of Jesus Christ")
	pokemon.setItem(item_2)
	pokemon.formeChange(("Arceus-" + JS.getp(item_2, "onPlate")), battle.dex.abilities.get_("thegraceofjesuschrist"), true)

static func _eyesofeternity_onAnyInvulnerability_220(battle, target = null, source = null, move = null):
	if ((JS.truthy(move)) and (((JS.seq(source, JS.getp(battle.effectState, "target"))) or (JS.seq(target, JS.getp(battle.effectState, "target")))))):
		return 0

static func _eyesofeternity_onAnyAccuracy_221(battle, accuracy = null, target = null, source = null, move = null):
	if ((JS.truthy(move)) and (((JS.seq(source, JS.getp(battle.effectState, "target"))) or (JS.seq(target, JS.getp(battle.effectState, "target")))))):
		return true
	return accuracy

static func _eyesofeternity_onDamage_222(battle, damage = null, target = null, source = null, effect = null):
	if (not (JS.getp(effect, "effectType") == "Move")):
		if (JS.getp(effect, "effectType") == "Ability"):
			battle.add("-activate", source, ("ability: " + JS.getp(effect, "name")))
		return false

static func _aswesee_onFoeAfterBoost_223(battle, boost = null, target = null, source = null, effect = null):
	if battle.randomChance(3, 4):
		if ((JS.truthy(effect)) and (JS.includes(["As We See", "Mirror Herb", "Opportunist"], JS.getp(effect, "name")))):
			return null
		var pokemon = JS.getp(battle.effectState, "target")
		var positiveBoosts = {}
		var i = null
		for _k1 in JS.keys(boost):
			i = _k1
			if (JS.to_num(JS.getp(boost, i)) > 0):
				JS.setp(positiveBoosts, i, JS.getp(boost, i))
		if (JS.keys(positiveBoosts).size() < 1):
			return null
		battle.boost(positiveBoosts, pokemon)
		JS.setp(battle.effectState, "triggered", true)

static func _aswesee_onResidual_224(battle, target = null, source = null, effect = null):
	if ((battle.randomChance(4, 10)) and (JS.truthy(JS.getp(battle.effectState, "triggered")))):
		var stats = []
		var boost = {}
		var statPlus = null
		for _k1 in JS.keys(target.boosts):
			statPlus = _k1
			if (((statPlus == "accuracy")) or ((statPlus == "evasion"))):
				continue
			if (JS.to_num(JS.getp(target.boosts, statPlus)) < 6):
				stats.append(statPlus)
		var randomStat = (battle.sample(stats) if JS.truthy(stats.size()) else null)
		if randomStat:
			JS.setp(boost, randomStat, 1)
		battle.boost(boost, target, target)
	JS.setp(battle.effectState, "triggered", false)

static func _galeguard_onDamage_225(battle, damage = null, target = null, source = null, effect = null):
	if ((null if JS.nullish(effect) else JS.getp(effect, "name")) == "Stealth Rock"):
		return false

static func _galeguard_onTryHit_226(battle, target = null, source = null, move = null):
	if (((JS.getp(move, "type") == "Rock")) and (not (JS.truthy(target.activeTurns)))):
		battle.add("-immune", target, "[from] ability: Mountaineer")
		return JS.NULL

static func _galeguard_onModifyDef_227(battle, def = null):
	return battle.chainModify(2)

static func _soulsurfer_onStart_228(battle, source = null):
	battle.field.setWeather("raindance")

static func _soulsurfer_onModifySpe_229(battle, spe = null):
	if battle.field.isTerrain("electricterrain"):
		return battle.chainModify(2)

static func _fullbloom_onBasePower_230(battle, basePower = null, pokemon = null, target = null, move = null):
	if (JS.to_num(JS.getp(move, "priority")) > 0):
		return battle.chainModify(2)

static func _concreteoverwater_onTryHit_231(battle, target = null, source = null, move = null):
	if ((JS.seq(target, source)) or ((JS.getp(move, "category") == "Status"))):
		return null
	if (target.runEffectiveness(move) > 0):
		battle.boost({"def": 1, "spd": 1}, target)

static func _seenoevilhearnoevilspeaknoevil_onTryHit_232(battle, target = null, source = null, move = null):
	if (((((not JS.seq(target, source))) and (JS.truthy(JS.getp(JS.getp(move, "flags"), "sound"))))) and (JS.call_method(JS.getp(target.species, "id"), "startsWith", ["ogerponcornerstone"]))):
		if not (JS.truthy(battle.heal(JS.div(target.baseMaxhp, 4)))):
			battle.add("-immune", target, "[from] ability: See No Evil, Hear No Evil, Speak No Evil")
		return JS.NULL
	if (((not JS.seq(target, source))) and ((JS.getp(move, "type") == "Dark"))):
		battle.add("-immune", target, "[from] ability: See No Evil, Hear No Evil, Speak No Evil")
		return JS.NULL

static func _seenoevilhearnoevilspeaknoevil_onSourceAccuracy_233(battle, accuracy = null, target = null, source = null, move = null):
	if not (JS.call_method(JS.getp(source.species, "id"), "startsWith", ["ogerponwellspring"])):
		return null
	if (not (JS.type_of(accuracy) == "number")):
		return null
	return true

static func _seenoevilhearnoevilspeaknoevil_onSourceModifyDamage_234(battle, damage = null, source = null, target = null, move = null):
	if not (JS.call_method(JS.getp(source.species, "id"), "startsWith", ["ogerponwellspring"])):
		return null
	if (((JS.type_of(JS.getp(move, "accuracy")) == "number")) and ((JS.to_num(JS.getp(move, "accuracy")) < 100))):
		battle.debug("neutralize")
		return battle.chainModify(0.75)

static func _seenoevilhearnoevilspeaknoevil_onBasePower_235(battle, basePower = null, attacker = null, defender = null, move = null):
	if not (JS.call_method(JS.getp(attacker.species, "id"), "startsWith", ["ogerponhearthflame"])):
		return null
	if (defender.gender == "M"):
		battle.debug("attack boost")
		return battle.chainModify(1.3)

static func _virtualidol_onBasePower_236(battle, basePower = null, attacker = null, defender = null, move = null):
	if JS.truthy(JS.getp(JS.getp(move, "flags"), "sound")):
		battle.debug("Punk Rock boost")
		return battle.chainModify([5325, 4096])

static func _virtualidol_onSourceModifyDamage_237(battle, damage = null, source = null, target = null, move = null):
	if JS.truthy(JS.getp(JS.getp(move, "flags"), "sound")):
		battle.debug("Punk Rock weaken")
		return battle.chainModify(0.5)

static func _wildgrowth_onAfterMove_238(battle, source = null, target = null, move = null):
	if ((((((target.hasType("Grass")) or (target.hasAbility("Sap Sipper")))) or (not (JS.truthy(JS.getp(move, "hit")))))) or (JS.seq(target, source))):
		return JS.NULL
	target.addVolatile("leechseed", source)

static func _primevalharvest_onResidual_239(battle, pokemon = null):
	var isSunny = battle.field.isWeather(["sunnyday", "desolateland"])
	if isSunny:
		battle.heal(JS.div(pokemon.baseMaxhp, 8), pokemon, pokemon, pokemon.getAbility())
	if ((isSunny) or (battle.randomChance(1, 2))):
		if ((JS.truthy(pokemon.hp)) and (not (JS.truthy(pokemon.item)))):
			var berry = (battle.sample(["cheri", "chesto", "pecha", "lum", "aguav", "liechi", "ganlon", "petaya", "apicot", "salac", "micle", "lansat", "enigma", "custap", "kee", "maranga"]) + "berry")
			pokemon.setItem(berry)
			pokemon.lastItem = ""
			battle.add("-item", pokemon, pokemon.getItem(), "[from] ability: Primeval Harvest")

static func _treestance_onDamage_240(battle, damage = null, target = null, source = null, effect = null):
	if JS.seq(JS.getp(effect, "id"), "recoil"):
		if not (JS.truthy(battle.activeMove)):
			JS.throw_error(JS.error("Battle.activeMove is null", "Error"))
			return null
		if (not JS.seq(JS.getp(battle.activeMove, "id"), "struggle")):
			return JS.NULL

static func _treestance_onSourceModifyDamage_241(battle, damage = null, source = null, target = null, move = null):
	if (JS.to_num(JS.getp(target.getMoveHitData(move), "typeMod")) > 0):
		battle.debug("Tree Stance neutralize")
		return battle.chainModify(0.75)

static func _panic_onStart_242(battle, pokemon = null):
	var activated = false
	var _it1 = pokemon.adjacentFoes()
	var _i2 = 0
	while _i2 < _it1.size():
		var target = _it1[_i2]
		_i2 += 1
		if not (activated):
			battle.add("-ability", pokemon, "Panic", "boost")
			activated = true
		if JS.truthy(JS.getp(target.volatiles, "substitute")):
			battle.add("-immune", target)
		else:
			battle.boost({"atk": -1, "spa": -1}, target, pokemon, JS.NULL, true)

static func _yellowmagic_onTryHit_243(battle, target = null, source = null, move = null):
	if (((not JS.seq(target, source))) and ((JS.getp(move, "type") == "Electric"))):
		var didSomething = false
		var _sw1 = battle.random(5)
		if JS.seq(_sw1, 0):
			didSomething = (not not (JS.truthy(battle.heal(JS.div(target.baseMaxhp, 4)))))
		elif JS.seq(_sw1, 1):
			didSomething = (not not (JS.truthy(battle.boost({"spa": 1}, target, target))))
		elif JS.seq(_sw1, 2):
			didSomething = (not not (JS.truthy(battle.boost({"spe": 1}, target, target))))
		elif JS.seq(_sw1, 3):
			if not (JS.truthy(JS.getp(target.volatiles, "charge"))):
				battle.add("-ability", target, "Yellow Magic")
				target.addVolatile("charge", target)
				didSomething = true
		elif JS.seq(_sw1, 4):
			didSomething = source.trySetStatus("par", target)
		if not (didSomething):
			battle.add("-immune", target, "[from] ability: Yellow Magic")
		return JS.NULL

static func _treasurebag_onStart_244(battle, target = null):
	battle.add("-ability", target, "Treasure Bag")
	target.addVolatile("treasurebag")

static func _treasurebag_onResidual_245(battle, target = null, source = null, effect = null):
	if not (JS.truthy(JS.getp(target.volatiles, "treasurebag"))):
		target.addVolatile("treasurebag")

static func _treasurebag_onStart_246(battle, pokemon = null, source = null, sourceEffect = null):
	if not (JS.truthy(JS.getp(pokemon.m, "bag"))):
		JS.setp(pokemon.m, "bag", ["Blast Seed", "Oran Berry", "Petrify Orb", "Luminous Orb", "Reviver Seed"])

static func _treasurebag_onResidual_247(battle, pokemon = null, source = null, effect = null):
	if not (JS.truthy(JS.getp(pokemon.m, "bag"))):
		JS.setp(pokemon.m, "bag", ["Blast Seed", "Oran Berry", "Petrify Orb", "Luminous Orb", "Reviver Seed"])
	var currentItem = JS.call_method(JS.getp(pokemon.m, "bag"), "shift", [])
	var foe = JS.getp(pokemon.foes(), 0)
	var _sw1 = currentItem
	if JS.seq(_sw1, "Blast Seed"):
		battle.add("-activate", pokemon, "ability: Treasure Bag")
		battle.add("-message", (pokemon.name + " dug through its Treasure Bag and found a " + JS.string(currentItem) + "!"))
		if foe:
			battle.damage(50, foe, pokemon, battle.effect)
		else:
			battle.add("-message", "But there was no target!")
	elif JS.seq(_sw1, "Oran Berry"):
		battle.add("-activate", pokemon, "ability: Treasure Bag")
		battle.add("-message", (pokemon.name + " dug through its Treasure Bag and found an " + JS.string(currentItem) + "!"))
		battle.heal(100, pokemon, pokemon, battle.dex.items.get_("Oran Berry"))
	elif JS.seq(_sw1, "Petrify Orb"):
		battle.add("-activate", pokemon, "ability: Treasure Bag")
		battle.add("-message", (pokemon.name + " dug through its Treasure Bag and found a " + JS.string(currentItem) + "!"))
		if (null if JS.nullish(foe) else foe.trySetStatus("par", pokemon, battle.effect)):
			battle.add("-message", (pokemon.name + " petrified " + foe.name))
		elif not (foe):
			battle.add("-message", "But there was no target!")
		else:
			battle.add("-message", "But it failed!")
	elif JS.seq(_sw1, "Luminous Orb"):
		battle.add("-activate", pokemon, "ability: Treasure Bag")
		battle.add("-message", (pokemon.name + " dug through its Treasure Bag and found a " + JS.string(currentItem) + "!"))
		if not (pokemon.side.addSideCondition("auroraveil", pokemon, battle.effect)):
			battle.add("-message", "But it failed!")
	elif JS.seq(_sw1, "Reviver Seed"):
		battle.add("-activate", pokemon, "ability: Treasure Bag")
		battle.add("-message", (pokemon.name + " dug through its Treasure Bag and found a Reviver Seed!"))
		JS.setp(pokemon.m, "seedActive", true)
	JS.setp(pokemon.m, "bag", ([] + JS.iter(JS.getp(pokemon.m, "bag")) + [currentItem]))

static func _treasurebag_onAfterMoveSecondarySelf_248(battle, source = null, target = null, move = null):
	if (not JS.seq(JS.getp(move, "id"), "topkek")):
		return null
	if not (JS.truthy(JS.getp(source.m, "bag"))):
		JS.setp(source.m, "bag", ["Blast Seed", "Oran Berry", "Petrify Orb", "Luminous Orb", "Reviver Seed"])
	var currentItem = JS.call_method(JS.getp(source.m, "bag"), "shift", [])
	battle.add("-message", (source.name + " cycled its treasure bag!"))
	JS.setp(source.m, "bag", ([] + JS.iter(JS.getp(source.m, "bag")) + [currentItem]))

static func _treasurebag_onDamage_249(battle, damage = null, pokemon = null, source = null, effect = null):
	if (((damage >= JS.to_num(pokemon.hp))) and (JS.truthy(JS.getp(pokemon.m, "seedActive")))):
		if not (JS.truthy(JS.getp(pokemon.m, "reviverSeedTriggered"))):
			pokemon.hp = 1
			battle.add("-damage", pokemon, pokemon.getHealth, "[silent]")
			battle.add("-activate", pokemon, "ability: Treasure Bag")
			battle.add("-message", (pokemon.name + " dug through its Treasure Bag and found a Reviver Seed!"))
			JS.setp(pokemon.m, "reviverSeedTriggered", true)
			pokemon.hp = JS.floor_(JS.div(pokemon.maxhp, 2))
			battle.add("-heal", pokemon, pokemon.getHealth, "[silent]")
			battle.add("-message", (pokemon.name + " was revived!"))
			return 0
		else:
			battle.add("-activate", pokemon, "ability: Treasure Bag")
			battle.add("-message", (pokemon.name + " was revived!"))
			battle.add("-message", "...thought it was the right one...")
			battle.add("-message", "...looking closer, this is...")
			battle.add("-message", "Not a Reviver Seed, but a Reviser Seed!")
			battle.add(("c:|" + PSModGen9ssbScripts.getName("yeet dab xd") + "|An \"s\"?"))
			battle.add("-message", "that wasn't a \"v\", but an \"s\"!")
			battle.add("-message", "yeet dab xd burst into spontaneous laughter and fainted!")
			return damage

static func _partyup_onStart_250(battle, target = null):
	var _f1 = func(x = null):
		return x.getAbility()
	var _f2 = func(x_2 = null):
		return (not JS.truthy(JS.getp(JS.getp(x_2, "flags"), "notrace")))
	var abilities = JS.filter(JS.map(target.side.pokemon, _f1), _f2)
	if not (JS.truthy(abilities.size())):
		return null
	battle.add("-ability", target, "Party Up")
	target.setAbility(battle.sample(abilities), target)
	battle.add("-ability", target, JS.getp(target.getAbility(), "name"))

static func _heightadvantage_onStart_251(battle, pokemon = null):
	var activated = false
	var _it1 = pokemon.adjacentFoes()
	var _i2 = 0
	while _i2 < _it1.size():
		var target = _it1[_i2]
		_i2 += 1
		if not (activated):
			battle.add("-ability", pokemon, "Height Advantage", "boost")
			activated = true
		if JS.truthy(JS.getp(target.volatiles, "substitute")):
			battle.add("-immune", target)
		else:
			if (JS.to_num(JS.getp(battle.dex.species.get_(pokemon.species), "heightm")) > JS.to_num(JS.getp(battle.dex.species.get_(target.species), "heightm"))):
				battle.boost({"atk": -1, "spa": -1}, target, pokemon, JS.NULL, true)

static func _troll_onFractionalPriority_252(battle, priority = null, pokemon = null, target = null, move = null):
	var _f1 = func(m = null):
		return JS.seq(JS.getp(m, "volatileStatus"), "flinch")
	if (null if JS.nullish(move) else (null if JS.nullish(JS.getp(move, "secondaries")) else JS.call_method(JS.getp(move, "secondaries"), "some", [_f1]))):
		battle.add("-activate", pokemon, "ability: Troll")
		return 0.1

static func _tempochange_onResidual_253(battle, pokemon = null):
	if (not (JS.getp(pokemon.species, "baseSpecies") == "Meloetta")):
		return null
	if (JS.getp(pokemon.species, "name") == "Meloetta"):
		PSModGen9ssbScripts.changeSet(battle, pokemon, JS.getp(PSModsGen9ssbRandomTeamsMod.ssbSets, "Zarel-Pirouette"), true)
	else:
		PSModGen9ssbScripts.changeSet(battle, pokemon, JS.getp(PSModsGen9ssbRandomTeamsMod.ssbSets, "Zarel"), true)

static func _ninelives_onTryHit_254(battle, pokemon = null, target = null, move = null):
	if JS.getp(move, "ohko"):
		battle.add("-immune", pokemon, "[from] ability: Nine Lives")
		return JS.NULL

static func _ninelives_onDamage_255(battle, damage = null, target = null, source = null, effect = null):
	if (((((damage >= JS.to_num(target.hp))) and (((null if JS.nullish(effect) else JS.getp(effect, "effectType")) == "Move")))) and (not (JS.truthy(JS.getp(battle.effectState, "busted"))))):
		battle.add("-ability", target, "Nine Lives")
		if JS.seq(JS.getp(battle.effectState, "busted"), 0):
			JS.setp(battle.effectState, "busted", 1)
		else:
			JS.setp(battle.effectState, "busted", 0)
		return (target.hp - 1)

static func _baddreams_onResidual_256(battle, pokemon = null):
	if not (JS.truthy(pokemon.hp)):
		return null
	var _it1 = pokemon.foes()
	var _i2 = 0
	while _i2 < _it1.size():
		var target = _it1[_i2]
		_i2 += 1
		if ((JS.seq(target.status, "slp")) or (target.hasAbility(["comatose", "mensiscage"]))):
			battle.damage(JS.div(target.baseMaxhp, 8), target, pokemon)

static func _deltastream_onAnySetWeather_257(battle, target = null, source = null, weather = null):
	if ((JS.seq(JS.getp(battle.field.getWeather(), "id"), "deltastream")) and (not (JS.includes(PSModGen9ssbAbilities.STRONG_WEATHERS, JS.getp(weather, "id"))))):
		return false

static func _desolateland_onAnySetWeather_258(battle, target = null, source = null, weather = null):
	if ((JS.seq(JS.getp(battle.field.getWeather(), "id"), "desolateland")) and (not (JS.includes(PSModGen9ssbAbilities.STRONG_WEATHERS, JS.getp(weather, "id"))))):
		return false

static func _dryskin_onWeather_259(battle, target = null, source = null, effect = null):
	if target.hasItem("utilityumbrella"):
		return null
	if ((((JS.seq(JS.getp(effect, "id"), "raindance")) or (JS.seq(JS.getp(effect, "id"), "primordialsea")))) or (JS.seq(JS.getp(effect, "id"), "stormsurge"))):
		battle.heal(JS.div(target.baseMaxhp, 8))
	elif ((JS.seq(JS.getp(effect, "id"), "sunnyday")) or (JS.seq(JS.getp(effect, "id"), "desolateland"))):
		battle.damage(JS.div(target.baseMaxhp, 8), target, target)

static func _forecast_onWeatherChange_260(battle, pokemon = null):
	if (((not (JS.getp(pokemon.baseSpecies, "baseSpecies") == "Castform"))) or (pokemon.transformed)):
		return null
	var forme = JS.NULL
	var _sw1 = pokemon.effectiveWeather()
	if JS.seq(_sw1, "sunnyday") or JS.seq(_sw1, "desolateland"):
		if (not JS.seq(JS.getp(pokemon.species, "id"), "castformsunny")):
			forme = "Castform-Sunny"
	elif JS.seq(_sw1, "raindance") or JS.seq(_sw1, "primordialsea") or JS.seq(_sw1, "stormsurge"):
		if (not JS.seq(JS.getp(pokemon.species, "id"), "castformrainy")):
			forme = "Castform-Rainy"
	elif JS.seq(_sw1, "hail") or JS.seq(_sw1, "snowscape"):
		if (not JS.seq(JS.getp(pokemon.species, "id"), "castformsnowy")):
			forme = "Castform-Snowy"
	else:
		if (not JS.seq(JS.getp(pokemon.species, "id"), "castform")):
			forme = "Castform"
	if ((pokemon.isActive) and (forme)):
		pokemon.formeChange(forme, battle.effect, false, "0", "[msg]")

static func _hydration_onResidual_261(battle, pokemon = null):
	if ((JS.truthy(pokemon.status)) and (JS.includes(["raindance", "primordialsea", "stormsurge"], pokemon.effectiveWeather()))):
		battle.debug("hydration")
		battle.add("-activate", pokemon, "ability: Hydration")
		pokemon.cureStatus()

static func _neutralizinggas_onSwitchIn_262(battle, pokemon = null):
	battle.add("-ability", pokemon, "Neutralizing Gas")
	JS.setp(pokemon.abilityState, "ending", false)
	var _it1 = battle.getAllActive()
	var _i2 = 0
	while _i2 < _it1.size():
		var target = _it1[_i2]
		_i2 += 1
		if target.hasItem("Ability Shield"):
			battle.add("-block", target, "item: Ability Shield")
			continue
		if JS.truthy(JS.getp(target.volatiles, "commanding")):
			continue
		if target.illusion:
			battle.singleEvent("End", battle.dex.abilities.get_("Illusion"), target.abilityState, target, pokemon, "neutralizinggas")
		if JS.truthy(JS.getp(target.volatiles, "slowstart")):
			JS.del(target.volatiles, "slowstart")
			battle.add("-end", target, "Slow Start", "[silent]")
		if JS.includes(PSModGen9ssbAbilities.STRONG_WEATHERS, JS.getp(target.getAbility(), "id")):
			battle.singleEvent("End", battle.dex.abilities.get_(JS.getp(target.getAbility(), "id")), target.abilityState, target, pokemon, "neutralizinggas")

static func _overcoat_onImmunity_263(battle, type = null, pokemon = null):
	if (((((((type == "sandstorm")) or ((type == "deserteddunes")))) or ((type == "hail")))) or ((type == "powder"))):
		return false

static func _primordialsea_onAnySetWeather_264(battle, target = null, source = null, weather = null):
	if ((JS.seq(JS.getp(battle.field.getWeather(), "id"), "primordialsea")) and (not (JS.includes(PSModGen9ssbAbilities.STRONG_WEATHERS, JS.getp(weather, "id"))))):
		return false

static func _raindish_onWeather_265(battle, target = null, source = null, effect = null):
	if target.hasItem("utilityumbrella"):
		return null
	if ((((JS.seq(JS.getp(effect, "id"), "raindance")) or (JS.seq(JS.getp(effect, "id"), "primordialsea")))) or (JS.seq(JS.getp(effect, "id"), "stormsurge"))):
		battle.heal(JS.div(target.baseMaxhp, 16))

static func _sandforce_onBasePower_266(battle, basePower = null, attacker = null, defender = null, move = null):
	if battle.field.isWeather(["sandstorm", "deserteddunes"]):
		if (((((JS.getp(move, "type") == "Rock")) or ((JS.getp(move, "type") == "Ground")))) or ((JS.getp(move, "type") == "Steel"))):
			battle.debug("Sand Force boost")
			return battle.chainModify([5325, 4096])

static func _sandforce_onImmunity_267(battle, type = null, pokemon = null):
	if (((type == "sandstorm")) or ((type == "deserteddunes"))):
		return false

static func _sandrush_onModifySpe_268(battle, spe = null, pokemon = null):
	if battle.field.isWeather(["sandstorm", "deserteddunes"]):
		return battle.chainModify(2)

static func _sandrush_onImmunity_269(battle, type = null, pokemon = null):
	if (((type == "sandstorm")) or ((type == "deserteddunes"))):
		return false

static func _sandveil_onImmunity_270(battle, type = null, pokemon = null):
	if (((type == "sandstorm")) or ((type == "deserteddunes"))):
		return false

static func _sandveil_onModifyAccuracy_271(battle, accuracy = null):
	if (not (JS.type_of(accuracy) == "number")):
		return null
	if battle.field.isWeather(["sandstorm", "deserteddunes"]):
		battle.debug("Sand Veil - decreasing accuracy")
		return battle.chainModify([3277, 4096])

static func _swiftswim_onModifySpe_272(battle, spe = null, pokemon = null):
	if JS.includes(["raindance", "primordialsea", "stormsurge"], pokemon.effectiveWeather()):
		return battle.chainModify(2)

