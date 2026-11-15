class_name PSModGen1stadiumRulesets
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/gen1stadium/rulesets.ts.

static var Rulesets: Dictionary = {
	"standardag": {"inherit": true, "ruleset": ["Obtainable", "Exact HP Mod", "Cancel Mod", "Stadium Sleep Clause", "Freeze Clause Mod", "Team Preview"]},
	"standard": {"effectType": "ValidatorRule", "name": "Standard", "ruleset": ["Standard AG", "Species Clause", "Nickname Clause", "OHKO Clause", "Evasion Moves Clause"]},
	"stadiumpokecuprentals": {"inherit": true, "onChangeSet": JSFunction.new(PSModGen1stadiumRulesets._stadiumpokecuprentals_onChangeSet_1, true)},
}

static func _stadiumpokecuprentals_onChangeSet_1(battle, set_ = null, format = null, setHas = null, teamHas = null):
	JS.setp(set_, "level", 50)
	var _sw1 = JS.getp(battle.dex.species.get_(JS.getp(set_, "species")), "name")
	if JS.seq(_sw1, "Bulbasaur"):
		JS.setp(set_, "evs", {"hp": 161, "atk": 160, "def": 160, "spa": 160, "spd": 160, "spe": 160})
		JS.setp(set_, "ivs", {"hp": 14, "atk": 12, "def": 14, "spa": 14, "spd": 14, "spe": 14})
		JS.setp(set_, "moves", ["Leech Seed", "Toxic", "Body Slam", "Razor Leaf"])
	elif JS.seq(_sw1, "Ivysaur"):
		JS.setp(set_, "evs", {"hp": 129, "atk": 128, "def": 128, "spa": 128, "spd": 128, "spe": 128})
		JS.setp(set_, "ivs", {"hp": 10, "atk": 8, "def": 10, "spa": 10, "spd": 10, "spe": 8})
		JS.setp(set_, "moves", ["Razor Leaf", "Sleep Powder", "Growth", "Double-Edge"])
	elif JS.seq(_sw1, "Venusaur"):
		JS.setp(set_, "evs", {"hp": 113, "atk": 112, "def": 112, "spa": 112, "spd": 112, "spe": 112})
		JS.setp(set_, "ivs", {"hp": 4, "atk": 4, "def": 4, "spa": 4, "spd": 4, "spe": 6})
		JS.setp(set_, "moves", ["Psychic", "Seismic Toss", "Reflect", "Thunder Wave"])
	elif JS.seq(_sw1, "Charmander"):
		JS.setp(set_, "evs", {"hp": 161, "atk": 160, "def": 160, "spa": 160, "spd": 160, "spe": 160})
		JS.setp(set_, "ivs", {"hp": 14, "atk": 12, "def": 14, "spa": 14, "spd": 14, "spe": 14})
		JS.setp(set_, "moves", ["Flamethrower", "Slash", "Dig", "Fire Spin"])
	elif JS.seq(_sw1, "Charmeleon"):
		JS.setp(set_, "evs", {"hp": 129, "atk": 128, "def": 128, "spa": 128, "spd": 128, "spe": 128})
		JS.setp(set_, "ivs", {"hp": 10, "atk": 8, "def": 10, "spa": 10, "spd": 10, "spe": 8})
		JS.setp(set_, "moves", ["Flamethrower", "Counter", "Seismic Toss", "Strength"])
	elif JS.seq(_sw1, "Charizard"):
		JS.setp(set_, "evs", {"hp": 113, "atk": 112, "def": 112, "spa": 112, "spd": 112, "spe": 112})
		JS.setp(set_, "ivs", {"hp": 4, "atk": 4, "def": 4, "spa": 4, "spd": 4, "spe": 6})
		JS.setp(set_, "moves", ["Fly", "Swords Dance", "Fire Spin", "Fire Blast"])
	elif JS.seq(_sw1, "Squirtle"):
		JS.setp(set_, "evs", {"hp": 161, "atk": 160, "def": 160, "spa": 160, "spd": 160, "spe": 160})
		JS.setp(set_, "ivs", {"hp": 14, "atk": 12, "def": 14, "spa": 14, "spd": 14, "spe": 14})
		JS.setp(set_, "moves", ["Surf", "Blizzard", "Body Slam", "Dig"])
	elif JS.seq(_sw1, "Wartortle"):
		JS.setp(set_, "evs", {"hp": 129, "atk": 128, "def": 128, "spa": 128, "spd": 128, "spe": 128})
		JS.setp(set_, "ivs", {"hp": 10, "atk": 8, "def": 10, "spa": 10, "spd": 10, "spe": 8})
		JS.setp(set_, "moves", ["Surf", "Strength", "Rest", "Ice Beam"])
	elif JS.seq(_sw1, "Blastoise"):
		JS.setp(set_, "evs", {"hp": 113, "atk": 112, "def": 112, "spa": 112, "spd": 112, "spe": 112})
		JS.setp(set_, "ivs", {"hp": 4, "atk": 4, "def": 4, "spa": 4, "spd": 4, "spe": 6})
		JS.setp(set_, "moves", ["Hydro Pump", "Skull Bash", "Withdraw", "Seismic Toss"])
	elif JS.seq(_sw1, "Caterpie"):
		JS.setp(set_, "evs", {"hp": 161, "atk": 160, "def": 160, "spa": 160, "spd": 160, "spe": 160})
		JS.setp(set_, "ivs", {"hp": 14, "atk": 12, "def": 14, "spa": 14, "spd": 14, "spe": 14})
		JS.setp(set_, "moves", ["String Shot", "Tackle"])
	elif JS.seq(_sw1, "Metapod"):
		JS.setp(set_, "evs", {"hp": 161, "atk": 160, "def": 160, "spa": 160, "spd": 160, "spe": 160})
		JS.setp(set_, "ivs", {"hp": 14, "atk": 12, "def": 14, "spa": 14, "spd": 14, "spe": 14})
		JS.setp(set_, "moves", ["String Shot", "Tackle"])
	elif JS.seq(_sw1, "Butterfree"):
		JS.setp(set_, "evs", {"hp": 129, "atk": 128, "def": 128, "spa": 128, "spd": 128, "spe": 128})
		JS.setp(set_, "ivs", {"hp": 10, "atk": 8, "def": 10, "spa": 10, "spd": 10, "spe": 8})
		JS.setp(set_, "moves", ["Psychic", "Supersonic", "Mega Drain", "Stun Spore"])
	elif JS.seq(_sw1, "Weedle"):
		JS.setp(set_, "evs", {"hp": 161, "atk": 160, "def": 160, "spa": 160, "spd": 160, "spe": 160})
		JS.setp(set_, "ivs", {"hp": 14, "atk": 12, "def": 14, "spa": 14, "spd": 14, "spe": 14})
		JS.setp(set_, "moves", ["String Shot", "Poison Sting"])
	elif JS.seq(_sw1, "Kakuna"):
		JS.setp(set_, "evs", {"hp": 161, "atk": 160, "def": 160, "spa": 160, "spd": 160, "spe": 160})
		JS.setp(set_, "ivs", {"hp": 14, "atk": 12, "def": 14, "spa": 14, "spd": 14, "spe": 14})
		JS.setp(set_, "moves", ["String Shot", "Poison Sting"])
	elif JS.seq(_sw1, "Beedrill"):
		JS.setp(set_, "evs", {"hp": 129, "atk": 128, "def": 128, "spa": 128, "spd": 128, "spe": 128})
		JS.setp(set_, "ivs", {"hp": 10, "atk": 8, "def": 10, "spa": 10, "spd": 10, "spe": 8})
		JS.setp(set_, "moves", ["Twineedle", "Hyper Beam", "Toxic", "Focus Energy"])
	elif JS.seq(_sw1, "Pidgey"):
		JS.setp(set_, "evs", {"hp": 161, "atk": 160, "def": 160, "spa": 160, "spd": 160, "spe": 160})
		JS.setp(set_, "ivs", {"hp": 14, "atk": 12, "def": 14, "spa": 14, "spd": 14, "spe": 14})
		JS.setp(set_, "moves", ["Fly", "Toxic", "Double-Edge", "Double Team"])
	elif JS.seq(_sw1, "Pidgeotto"):
		JS.setp(set_, "evs", {"hp": 145, "atk": 144, "def": 144, "spa": 144, "spd": 144, "spe": 144})
		JS.setp(set_, "ivs", {"hp": 12, "atk": 12, "def": 10, "spa": 12, "spd": 12, "spe": 10})
		JS.setp(set_, "moves", ["Fly", "Quick Attack", "Sand Attack", "Take Down"])
	elif JS.seq(_sw1, "Pidgeot"):
		JS.setp(set_, "evs", {"hp": 129, "atk": 128, "def": 128, "spa": 128, "spd": 128, "spe": 128})
		JS.setp(set_, "ivs", {"hp": 10, "atk": 8, "def": 10, "spa": 10, "spd": 10, "spe": 8})
		JS.setp(set_, "moves", ["Mirror Move", "Fly", "Quick Attack", "Sand Attack"])
	elif JS.seq(_sw1, "Rattata"):
		JS.setp(set_, "evs", {"hp": 161, "atk": 160, "def": 160, "spa": 160, "spd": 160, "spe": 160})
		JS.setp(set_, "ivs", {"hp": 14, "atk": 12, "def": 14, "spa": 14, "spd": 14, "spe": 14})
		JS.setp(set_, "moves", ["Super Fang", "Blizzard", "Quick Attack", "Hyper Fang"])
	elif JS.seq(_sw1, "Raticate"):
		JS.setp(set_, "evs", {"hp": 129, "atk": 128, "def": 128, "spa": 128, "spd": 128, "spe": 128})
		JS.setp(set_, "ivs", {"hp": 10, "atk": 8, "def": 10, "spa": 10, "spd": 10, "spe": 8})
		JS.setp(set_, "moves", ["Hyper Fang", "Hyper Beam", "Focus Energy", "Thunder"])
	elif JS.seq(_sw1, "Spearow"):
		JS.setp(set_, "evs", {"hp": 161, "atk": 160, "def": 160, "spa": 160, "spd": 160, "spe": 160})
		JS.setp(set_, "ivs", {"hp": 14, "atk": 12, "def": 14, "spa": 14, "spd": 14, "spe": 14})
		JS.setp(set_, "moves", ["Drill Peck", "Mirror Move", "Double Team", "Double-Edge"])
	elif JS.seq(_sw1, "Fearow"):
		JS.setp(set_, "evs", {"hp": 121, "atk": 120, "def": 120, "spa": 120, "spd": 120, "spe": 120})
		JS.setp(set_, "ivs", {"hp": 6, "atk": 8, "def": 8, "spa": 6, "spd": 6, "spe": 6})
		JS.setp(set_, "moves", ["Drill Peck", "Mirror Move", "Fury Attack", "Swift"])
	elif JS.seq(_sw1, "Ekans"):
		JS.setp(set_, "evs", {"hp": 161, "atk": 160, "def": 160, "spa": 160, "spd": 160, "spe": 160})
		JS.setp(set_, "ivs", {"hp": 14, "atk": 12, "def": 14, "spa": 14, "spd": 14, "spe": 14})
		JS.setp(set_, "moves", ["Earthquake", "Acid", "Screech", "Body Slam"])
	elif JS.seq(_sw1, "Arbok"):
		JS.setp(set_, "evs", {"hp": 121, "atk": 120, "def": 120, "spa": 120, "spd": 120, "spe": 120})
		JS.setp(set_, "ivs", {"hp": 6, "atk": 8, "def": 8, "spa": 6, "spd": 6, "spe": 6})
		JS.setp(set_, "moves", ["Glare", "Wrap", "Dig", "Strength"])
	elif JS.seq(_sw1, "Pikachu"):
		JS.setp(set_, "evs", {"hp": 161, "atk": 160, "def": 160, "spa": 160, "spd": 160, "spe": 160})
		JS.setp(set_, "ivs", {"hp": 14, "atk": 12, "def": 14, "spa": 14, "spd": 14, "spe": 14})
		JS.setp(set_, "moves", ["Thunderbolt", "Slam", "Thunder Wave", "Seismic Toss"])
	elif JS.seq(_sw1, "Raichu"):
		JS.setp(set_, "evs", {"hp": 121, "atk": 120, "def": 120, "spa": 120, "spd": 120, "spe": 120})
		JS.setp(set_, "ivs", {"hp": 6, "atk": 8, "def": 8, "spa": 6, "spd": 6, "spe": 6})
		JS.setp(set_, "moves", ["Thunder", "Thunder Wave", "Flash", "Mega Kick"])
	elif JS.seq(_sw1, "Sandshrew"):
		JS.setp(set_, "evs", {"hp": 145, "atk": 144, "def": 144, "spa": 144, "spd": 144, "spe": 144})
		JS.setp(set_, "ivs", {"hp": 12, "atk": 12, "def": 10, "spa": 12, "spd": 12, "spe": 10})
		JS.setp(set_, "moves", ["Earthquake", "Slash", "Seismic Toss", "Sand Attack"])
	elif JS.seq(_sw1, "Sandslash"):
		JS.setp(set_, "evs", {"hp": 113, "atk": 112, "def": 112, "spa": 112, "spd": 112, "spe": 112})
		JS.setp(set_, "ivs", {"hp": 4, "atk": 4, "def": 4, "spa": 4, "spd": 4, "spe": 6})
		JS.setp(set_, "moves", ["Dig", "Swift", "Seismic Toss", "Sand Attack"])
	elif JS.seq(_sw1, "Nidoran-F"):
		JS.setp(set_, "evs", {"hp": 161, "atk": 160, "def": 160, "spa": 160, "spd": 160, "spe": 160})
		JS.setp(set_, "ivs", {"hp": 14, "atk": 12, "def": 14, "spa": 14, "spd": 14, "spe": 14})
		JS.setp(set_, "moves", ["Toxic", "Thunderbolt", "Body Slam", "Blizzard"])
	elif JS.seq(_sw1, "Nidorina"):
		JS.setp(set_, "evs", {"hp": 129, "atk": 128, "def": 128, "spa": 128, "spd": 128, "spe": 128})
		JS.setp(set_, "ivs", {"hp": 10, "atk": 8, "def": 10, "spa": 10, "spd": 10, "spe": 8})
		JS.setp(set_, "moves", ["Toxic", "Thunder", "Double-Edge", "Ice Beam"])
	elif JS.seq(_sw1, "Nidoqueen"):
		JS.setp(set_, "evs", {"hp": 113, "atk": 112, "def": 112, "spa": 112, "spd": 112, "spe": 112})
		JS.setp(set_, "ivs", {"hp": 4, "atk": 4, "def": 4, "spa": 4, "spd": 4, "spe": 6})
		JS.setp(set_, "moves", ["Toxic", "Double Kick", "Bite", "Earthquake"])
	elif JS.seq(_sw1, "Nidoran-M"):
		JS.setp(set_, "evs", {"hp": 177, "atk": 176, "def": 176, "spa": 176, "spd": 176, "spe": 176})
		JS.setp(set_, "ivs", {"hp": 14, "atk": 12, "def": 14, "spa": 14, "spd": 14, "spe": 14})
		JS.setp(set_, "moves", ["Blizzard", "Body Slam", "Thunderbolt", "Focus Energy"])
	elif JS.seq(_sw1, "Nidorino"):
		JS.setp(set_, "evs", {"hp": 129, "atk": 128, "def": 128, "spa": 128, "spd": 128, "spe": 128})
		JS.setp(set_, "ivs", {"hp": 10, "atk": 8, "def": 10, "spa": 10, "spd": 10, "spe": 8})
		JS.setp(set_, "moves", ["Double-Edge", "Horn Drill", "Focus Energy", "Thunder"])
	elif JS.seq(_sw1, "Nidoking"):
		JS.setp(set_, "evs", {"hp": 113, "atk": 112, "def": 112, "spa": 112, "spd": 112, "spe": 112})
		JS.setp(set_, "ivs", {"hp": 4, "atk": 4, "def": 4, "spa": 4, "spd": 4, "spe": 6})
		JS.setp(set_, "moves", ["Earthquake", "Horn Drill", "Rage", "Substitute"])
	elif JS.seq(_sw1, "Clefairy"):
		JS.setp(set_, "evs", {"hp": 161, "atk": 160, "def": 160, "spa": 160, "spd": 160, "spe": 160})
		JS.setp(set_, "ivs", {"hp": 14, "atk": 12, "def": 14, "spa": 14, "spd": 14, "spe": 14})
		JS.setp(set_, "moves", ["Thunderbolt", "Psychic", "Body Slam", "Blizzard"])
	elif JS.seq(_sw1, "Clefable"):
		JS.setp(set_, "evs", {"hp": 121, "atk": 120, "def": 120, "spa": 120, "spd": 120, "spe": 120})
		JS.setp(set_, "ivs", {"hp": 6, "atk": 8, "def": 8, "spa": 6, "spd": 6, "spe": 6})
		JS.setp(set_, "moves", ["Sing", "Tri Attack", "Minimize", "Ice Beam"])
	elif JS.seq(_sw1, "Vulpix"):
		JS.setp(set_, "evs", {"hp": 161, "atk": 160, "def": 160, "spa": 160, "spd": 160, "spe": 160})
		JS.setp(set_, "ivs", {"hp": 14, "atk": 12, "def": 14, "spa": 14, "spd": 14, "spe": 14})
		JS.setp(set_, "moves", ["Flamethrower", "Dig", "Confuse Ray", "Double-Edge"])
	elif JS.seq(_sw1, "Ninetales"):
		JS.setp(set_, "evs", {"hp": 113, "atk": 112, "def": 112, "spa": 112, "spd": 112, "spe": 112})
		JS.setp(set_, "ivs", {"hp": 4, "atk": 4, "def": 4, "spa": 4, "spd": 4, "spe": 6})
		JS.setp(set_, "moves", ["Fire Blast", "Skull Bash", "Confuse Ray", "Tail Whip"])
	elif JS.seq(_sw1, "Jigglypuff"):
		JS.setp(set_, "evs", {"hp": 161, "atk": 160, "def": 160, "spa": 160, "spd": 160, "spe": 160})
		JS.setp(set_, "ivs", {"hp": 14, "atk": 12, "def": 14, "spa": 14, "spd": 14, "spe": 14})
		JS.setp(set_, "moves", ["Sing", "Body Slam", "Seismic Toss", "Psychic"])
	elif JS.seq(_sw1, "Wigglytuff"):
		JS.setp(set_, "evs", {"hp": 129, "atk": 128, "def": 128, "spa": 128, "spd": 128, "spe": 128})
		JS.setp(set_, "ivs", {"hp": 10, "atk": 8, "def": 10, "spa": 10, "spd": 10, "spe": 8})
		JS.setp(set_, "moves", ["Sing", "Double-Edge", "Submission", "Thunderbolt"])
	elif JS.seq(_sw1, "Zubat"):
		JS.setp(set_, "evs", {"hp": 161, "atk": 160, "def": 160, "spa": 160, "spd": 160, "spe": 160})
		JS.setp(set_, "ivs", {"hp": 14, "atk": 12, "def": 14, "spa": 14, "spd": 14, "spe": 14})
		JS.setp(set_, "moves", ["Confuse Ray", "Mega Drain", "Toxic", "Double-Edge"])
	elif JS.seq(_sw1, "Golbat"):
		JS.setp(set_, "evs", {"hp": 121, "atk": 120, "def": 120, "spa": 120, "spd": 120, "spe": 120})
		JS.setp(set_, "ivs", {"hp": 6, "atk": 8, "def": 8, "spa": 6, "spd": 6, "spe": 6})
		JS.setp(set_, "moves", ["Confuse Ray", "Mega Drain", "Bite", "Haze"])
	elif JS.seq(_sw1, "Oddish"):
		JS.setp(set_, "evs", {"hp": 161, "atk": 160, "def": 160, "spa": 160, "spd": 160, "spe": 160})
		JS.setp(set_, "ivs", {"hp": 14, "atk": 12, "def": 14, "spa": 14, "spd": 14, "spe": 14})
		JS.setp(set_, "moves", ["Petal Dance", "Toxic", "Mega Drain", "Double-Edge"])
	elif JS.seq(_sw1, "Gloom"):
		JS.setp(set_, "evs", {"hp": 129, "atk": 128, "def": 128, "spa": 128, "spd": 128, "spe": 128})
		JS.setp(set_, "ivs", {"hp": 10, "atk": 8, "def": 10, "spa": 10, "spd": 10, "spe": 8})
		JS.setp(set_, "moves", ["Petal Dance", "Take Down", "Mega Drain", "Stun Spore"])
	elif JS.seq(_sw1, "Vileplume"):
		JS.setp(set_, "evs", {"hp": 121, "atk": 120, "def": 120, "spa": 120, "spd": 120, "spe": 120})
		JS.setp(set_, "ivs", {"hp": 6, "atk": 8, "def": 8, "spa": 6, "spd": 6, "spe": 6})
		JS.setp(set_, "moves", ["Petal Dance", "Sleep Powder", "Acid", "Cut"])
	elif JS.seq(_sw1, "Paras"):
		JS.setp(set_, "evs", {"hp": 161, "atk": 160, "def": 160, "spa": 160, "spd": 160, "spe": 160})
		JS.setp(set_, "ivs", {"hp": 14, "atk": 12, "def": 14, "spa": 14, "spd": 14, "spe": 14})
		JS.setp(set_, "moves", ["Spore", "Slash", "Dig", "Mega Drain"])
	elif JS.seq(_sw1, "Parasect"):
		JS.setp(set_, "evs", {"hp": 129, "atk": 128, "def": 128, "spa": 128, "spd": 128, "spe": 128})
		JS.setp(set_, "ivs", {"hp": 10, "atk": 8, "def": 10, "spa": 10, "spd": 10, "spe": 8})
		JS.setp(set_, "moves", ["Spore", "Take Down", "Dig", "Solar Beam"])
	elif JS.seq(_sw1, "Venonat"):
		JS.setp(set_, "evs", {"hp": 161, "atk": 160, "def": 160, "spa": 160, "spd": 160, "spe": 160})
		JS.setp(set_, "ivs", {"hp": 14, "atk": 12, "def": 14, "spa": 14, "spd": 14, "spe": 14})
		JS.setp(set_, "moves", ["Psychic", "Mega Drain", "Double-Edge", "Stun Spore"])
	elif JS.seq(_sw1, "Venomoth"):
		JS.setp(set_, "evs", {"hp": 121, "atk": 120, "def": 120, "spa": 120, "spd": 120, "spe": 120})
		JS.setp(set_, "ivs", {"hp": 6, "atk": 8, "def": 8, "spa": 6, "spd": 6, "spe": 6})
		JS.setp(set_, "moves", ["Psychic", "Supersonic", "Solar Beam", "Swift"])
	elif JS.seq(_sw1, "Diglett"):
		JS.setp(set_, "evs", {"hp": 161, "atk": 160, "def": 160, "spa": 160, "spd": 160, "spe": 160})
		JS.setp(set_, "ivs", {"hp": 14, "atk": 12, "def": 14, "spa": 14, "spd": 14, "spe": 14})
		JS.setp(set_, "moves", ["Earthquake", "Slash", "Sand Attack", "Rock Slide"])
	elif JS.seq(_sw1, "Dugtrio"):
		JS.setp(set_, "evs", {"hp": 121, "atk": 120, "def": 120, "spa": 120, "spd": 120, "spe": 120})
		JS.setp(set_, "ivs", {"hp": 6, "atk": 8, "def": 8, "spa": 6, "spd": 6, "spe": 6})
		JS.setp(set_, "moves", ["Dig", "Sand Attack", "Toxic", "Hyper Beam"])
	elif JS.seq(_sw1, "Meowth"):
		JS.setp(set_, "evs", {"hp": 161, "atk": 160, "def": 160, "spa": 160, "spd": 160, "spe": 160})
		JS.setp(set_, "ivs", {"hp": 14, "atk": 12, "def": 14, "spa": 14, "spd": 14, "spe": 14})
		JS.setp(set_, "moves", ["Slash", "Thunderbolt", "Swift", "Double Team"])
	elif JS.seq(_sw1, "Persian"):
		JS.setp(set_, "evs", {"hp": 121, "atk": 120, "def": 120, "spa": 120, "spd": 120, "spe": 120})
		JS.setp(set_, "ivs", {"hp": 6, "atk": 8, "def": 8, "spa": 6, "spd": 6, "spe": 6})
		JS.setp(set_, "moves", ["Slash", "Bubble Beam", "Mimic", "Growl"])
	elif JS.seq(_sw1, "Psyduck"):
		JS.setp(set_, "evs", {"hp": 161, "atk": 160, "def": 160, "spa": 160, "spd": 160, "spe": 160})
		JS.setp(set_, "ivs", {"hp": 14, "atk": 12, "def": 14, "spa": 14, "spd": 14, "spe": 14})
		JS.setp(set_, "moves", ["Surf", "Confusion", "Dig", "Blizzard"])
	elif JS.seq(_sw1, "Golduck"):
		JS.setp(set_, "evs", {"hp": 113, "atk": 112, "def": 112, "spa": 112, "spd": 112, "spe": 112})
		JS.setp(set_, "ivs", {"hp": 4, "atk": 4, "def": 4, "spa": 4, "spd": 4, "spe": 6})
		JS.setp(set_, "moves", ["Ice Beam", "Surf", "Toxic", "Disable"])
	elif JS.seq(_sw1, "Mankey"):
		JS.setp(set_, "evs", {"hp": 161, "atk": 160, "def": 160, "spa": 160, "spd": 160, "spe": 160})
		JS.setp(set_, "ivs", {"hp": 14, "atk": 12, "def": 14, "spa": 14, "spd": 14, "spe": 14})
		JS.setp(set_, "moves", ["Submission", "Rock Slide", "Seismic Toss", "Screech"])
	elif JS.seq(_sw1, "Primeape"):
		JS.setp(set_, "evs", {"hp": 121, "atk": 120, "def": 120, "spa": 120, "spd": 120, "spe": 120})
		JS.setp(set_, "ivs", {"hp": 6, "atk": 8, "def": 8, "spa": 6, "spd": 6, "spe": 6})
		JS.setp(set_, "moves", ["Fury Swipes", "Rock Slide", "Low Kick", "Screech"])
	elif JS.seq(_sw1, "Growlithe"):
		JS.setp(set_, "evs", {"hp": 145, "atk": 144, "def": 144, "spa": 144, "spd": 144, "spe": 144})
		JS.setp(set_, "ivs", {"hp": 12, "atk": 12, "def": 10, "spa": 12, "spd": 12, "spe": 10})
		JS.setp(set_, "moves", ["Flamethrower", "Body Slam", "Reflect", "Dig"])
	elif JS.seq(_sw1, "Arcanine"):
		JS.setp(set_, "evs", {"hp": 105, "atk": 104, "def": 104, "spa": 104, "spd": 104, "spe": 104})
		JS.setp(set_, "ivs", {"hp": 0, "atk": 0, "def": 0, "spa": 0, "spd": 0, "spe": 0})
		JS.setp(set_, "moves", ["Fire Blast", "Take Down", "Dragon Rage", "Substitute"])
	elif JS.seq(_sw1, "Poliwag"):
		JS.setp(set_, "evs", {"hp": 161, "atk": 160, "def": 160, "spa": 160, "spd": 160, "spe": 160})
		JS.setp(set_, "ivs", {"hp": 14, "atk": 12, "def": 14, "spa": 14, "spd": 14, "spe": 14})
		JS.setp(set_, "moves", ["Body Slam", "Blizzard", "Surf", "Amnesia"])
	elif JS.seq(_sw1, "Poliwhirl"):
		JS.setp(set_, "evs", {"hp": 129, "atk": 128, "def": 128, "spa": 128, "spd": 128, "spe": 128})
		JS.setp(set_, "ivs", {"hp": 10, "atk": 8, "def": 10, "spa": 10, "spd": 10, "spe": 8})
		JS.setp(set_, "moves", ["Hypnosis", "Surf", "Ice Beam", "Earthquake"])
	elif JS.seq(_sw1, "Poliwrath"):
		JS.setp(set_, "evs", {"hp": 113, "atk": 112, "def": 112, "spa": 112, "spd": 112, "spe": 112})
		JS.setp(set_, "ivs", {"hp": 4, "atk": 4, "def": 4, "spa": 4, "spd": 4, "spe": 6})
		JS.setp(set_, "moves", ["Hypnosis", "Submission", "Counter", "Hydro Pump"])
	elif JS.seq(_sw1, "Abra"):
		JS.setp(set_, "evs", {"hp": 161, "atk": 160, "def": 160, "spa": 160, "spd": 160, "spe": 160})
		JS.setp(set_, "ivs", {"hp": 14, "atk": 12, "def": 14, "spa": 14, "spd": 14, "spe": 14})
		JS.setp(set_, "moves", ["Psychic", "Seismic Toss", "Reflect", "Thunder Wave"])
	elif JS.seq(_sw1, "Kadabra"):
		JS.setp(set_, "evs", {"hp": 129, "atk": 128, "def": 128, "spa": 128, "spd": 128, "spe": 128})
		JS.setp(set_, "ivs", {"hp": 10, "atk": 8, "def": 10, "spa": 10, "spd": 10, "spe": 8})
		JS.setp(set_, "moves", ["Psychic", "Counter", "Recover", "Dig"])
	elif JS.seq(_sw1, "Alakazam"):
		JS.setp(set_, "evs", {"hp": 113, "atk": 112, "def": 112, "spa": 112, "spd": 112, "spe": 112})
		JS.setp(set_, "ivs", {"hp": 4, "atk": 4, "def": 4, "spa": 4, "spd": 4, "spe": 6})
		JS.setp(set_, "moves", ["Psybeam", "Metronome", "Disable", "Tri Attack"])
	elif JS.seq(_sw1, "Machop"):
		JS.setp(set_, "evs", {"hp": 145, "atk": 144, "def": 144, "spa": 144, "spd": 144, "spe": 144})
		JS.setp(set_, "ivs", {"hp": 12, "atk": 12, "def": 10, "spa": 12, "spd": 12, "spe": 10})
		JS.setp(set_, "moves", ["Submission", "Rock Slide", "Earthquake", "Focus Energy"])
	elif JS.seq(_sw1, "Machoke"):
		JS.setp(set_, "evs", {"hp": 129, "atk": 128, "def": 128, "spa": 128, "spd": 128, "spe": 128})
		JS.setp(set_, "ivs", {"hp": 10, "atk": 8, "def": 10, "spa": 10, "spd": 10, "spe": 8})
		JS.setp(set_, "moves", ["Submission", "Strength", "Rock Slide", "Focus Energy"])
	elif JS.seq(_sw1, "Machamp"):
		JS.setp(set_, "evs", {"hp": 113, "atk": 112, "def": 112, "spa": 112, "spd": 112, "spe": 112})
		JS.setp(set_, "ivs", {"hp": 4, "atk": 4, "def": 4, "spa": 4, "spd": 4, "spe": 6})
		JS.setp(set_, "moves", ["Low Kick", "Strength", "Counter", "Focus Energy"])
	elif JS.seq(_sw1, "Bellsprout"):
		JS.setp(set_, "evs", {"hp": 145, "atk": 144, "def": 144, "spa": 144, "spd": 144, "spe": 144})
		JS.setp(set_, "ivs", {"hp": 12, "atk": 12, "def": 10, "spa": 12, "spd": 12, "spe": 10})
		JS.setp(set_, "moves", ["Razor Leaf", "Growth", "Mega Drain", "Stun Spore"])
	elif JS.seq(_sw1, "Weepinbell"):
		JS.setp(set_, "evs", {"hp": 129, "atk": 128, "def": 128, "spa": 128, "spd": 128, "spe": 128})
		JS.setp(set_, "ivs", {"hp": 10, "atk": 8, "def": 10, "spa": 10, "spd": 10, "spe": 8})
		JS.setp(set_, "moves", ["Razor Leaf", "Acid", "Wrap", "Toxic"])
	elif JS.seq(_sw1, "Victreebel"):
		JS.setp(set_, "evs", {"hp": 113, "atk": 112, "def": 112, "spa": 112, "spd": 112, "spe": 112})
		JS.setp(set_, "ivs", {"hp": 4, "atk": 4, "def": 4, "spa": 4, "spd": 4, "spe": 6})
		JS.setp(set_, "moves", ["Solar Beam", "Acid", "Reflect", "Slam"])
	elif JS.seq(_sw1, "Tentacool"):
		JS.setp(set_, "evs", {"hp": 145, "atk": 144, "def": 144, "spa": 144, "spd": 144, "spe": 144})
		JS.setp(set_, "ivs", {"hp": 12, "atk": 12, "def": 10, "spa": 12, "spd": 12, "spe": 10})
		JS.setp(set_, "moves", ["Surf", "Supersonic", "Mega Drain", "Blizzard"])
	elif JS.seq(_sw1, "Tentacruel"):
		JS.setp(set_, "evs", {"hp": 113, "atk": 112, "def": 112, "spa": 112, "spd": 112, "spe": 112})
		JS.setp(set_, "ivs", {"hp": 4, "atk": 4, "def": 4, "spa": 4, "spd": 4, "spe": 6})
		JS.setp(set_, "moves", ["Acid", "Supersonic", "Hydro Pump", "Cut"])
	elif JS.seq(_sw1, "Geodude"):
		JS.setp(set_, "evs", {"hp": 145, "atk": 144, "def": 144, "spa": 144, "spd": 144, "spe": 144})
		JS.setp(set_, "ivs", {"hp": 12, "atk": 12, "def": 10, "spa": 12, "spd": 12, "spe": 10})
		JS.setp(set_, "moves", ["Earthquake", "Seismic Toss", "Rock Slide", "Explosion"])
	elif JS.seq(_sw1, "Graveler"):
		JS.setp(set_, "evs", {"hp": 129, "atk": 128, "def": 128, "spa": 128, "spd": 128, "spe": 128})
		JS.setp(set_, "ivs", {"hp": 10, "atk": 8, "def": 10, "spa": 10, "spd": 10, "spe": 8})
		JS.setp(set_, "moves", ["Earthquake", "Seismic Toss", "Strength", "Self-Destruct"])
	elif JS.seq(_sw1, "Golem"):
		JS.setp(set_, "evs", {"hp": 113, "atk": 112, "def": 112, "spa": 112, "spd": 112, "spe": 112})
		JS.setp(set_, "ivs", {"hp": 4, "atk": 4, "def": 4, "spa": 4, "spd": 4, "spe": 6})
		JS.setp(set_, "moves", ["Dig", "Seismic Toss", "Fire Blast", "Metronome"])
	elif JS.seq(_sw1, "Ponyta"):
		JS.setp(set_, "evs", {"hp": 129, "atk": 128, "def": 128, "spa": 128, "spd": 128, "spe": 128})
		JS.setp(set_, "ivs", {"hp": 10, "atk": 8, "def": 10, "spa": 10, "spd": 10, "spe": 8})
		JS.setp(set_, "moves", ["Fire Blast", "Agility", "Horn Drill", "Body Slam"])
	elif JS.seq(_sw1, "Rapidash"):
		JS.setp(set_, "evs", {"hp": 113, "atk": 112, "def": 112, "spa": 112, "spd": 112, "spe": 112})
		JS.setp(set_, "ivs", {"hp": 4, "atk": 4, "def": 4, "spa": 4, "spd": 4, "spe": 6})
		JS.setp(set_, "moves", ["Fire Blast", "Stomp", "Toxic", "Fire Spin"])
	elif JS.seq(_sw1, "Slowpoke"):
		JS.setp(set_, "evs", {"hp": 145, "atk": 144, "def": 144, "spa": 144, "spd": 144, "spe": 144})
		JS.setp(set_, "ivs", {"hp": 12, "atk": 12, "def": 10, "spa": 12, "spd": 12, "spe": 10})
		JS.setp(set_, "moves", ["Surf", "Psychic", "Thunder Wave", "Amnesia"])
	elif JS.seq(_sw1, "Slowbro"):
		JS.setp(set_, "evs", {"hp": 121, "atk": 120, "def": 120, "spa": 120, "spd": 120, "spe": 120})
		JS.setp(set_, "ivs", {"hp": 6, "atk": 8, "def": 8, "spa": 6, "spd": 6, "spe": 6})
		JS.setp(set_, "moves", ["Surf", "Psychic", "Disable", "Withdraw"])
	elif JS.seq(_sw1, "Magnemite"):
		JS.setp(set_, "evs", {"hp": 145, "atk": 144, "def": 144, "spa": 144, "spd": 144, "spe": 144})
		JS.setp(set_, "ivs", {"hp": 12, "atk": 12, "def": 10, "spa": 12, "spd": 12, "spe": 10})
		JS.setp(set_, "moves", ["Thunderbolt", "Thunder Wave", "Supersonic", "Double-Edge"])
	elif JS.seq(_sw1, "Magneton"):
		JS.setp(set_, "evs", {"hp": 121, "atk": 120, "def": 120, "spa": 120, "spd": 120, "spe": 120})
		JS.setp(set_, "ivs", {"hp": 6, "atk": 8, "def": 8, "spa": 6, "spd": 6, "spe": 6})
		JS.setp(set_, "moves", ["Thunderbolt", "Screech", "Supersonic", "Swift"])
	elif JS.seq(_sw1, "Farfetch’d"):
		JS.setp(set_, "evs", {"hp": 145, "atk": 144, "def": 144, "spa": 144, "spd": 144, "spe": 144})
		JS.setp(set_, "ivs", {"hp": 12, "atk": 12, "def": 10, "spa": 12, "spd": 12, "spe": 10})
		JS.setp(set_, "moves", ["Slash", "Sand Attack", "Toxic", "Fly"])
	elif JS.seq(_sw1, "Doduo"):
		JS.setp(set_, "evs", {"hp": 145, "atk": 144, "def": 144, "spa": 144, "spd": 144, "spe": 144})
		JS.setp(set_, "ivs", {"hp": 12, "atk": 12, "def": 10, "spa": 12, "spd": 12, "spe": 10})
		JS.setp(set_, "moves", ["Drill Peck", "Tri Attack", "Double Team", "Reflect"])
	elif JS.seq(_sw1, "Dodrio"):
		JS.setp(set_, "evs", {"hp": 121, "atk": 120, "def": 120, "spa": 120, "spd": 120, "spe": 120})
		JS.setp(set_, "ivs", {"hp": 6, "atk": 8, "def": 8, "spa": 6, "spd": 6, "spe": 6})
		JS.setp(set_, "moves", ["Fly", "Tri Attack", "Agility", "Reflect"])
	elif JS.seq(_sw1, "Seel"):
		JS.setp(set_, "evs", {"hp": 145, "atk": 144, "def": 144, "spa": 144, "spd": 144, "spe": 144})
		JS.setp(set_, "ivs", {"hp": 12, "atk": 12, "def": 10, "spa": 12, "spd": 12, "spe": 10})
		JS.setp(set_, "moves", ["Ice Beam", "Body Slam", "Horn Drill", "Surf"])
	elif JS.seq(_sw1, "Dewgong"):
		JS.setp(set_, "evs", {"hp": 113, "atk": 112, "def": 112, "spa": 112, "spd": 112, "spe": 112})
		JS.setp(set_, "ivs", {"hp": 4, "atk": 4, "def": 4, "spa": 4, "spd": 4, "spe": 6})
		JS.setp(set_, "moves", ["Aurora Beam", "Headbutt", "Rest", "Surf"])
	elif JS.seq(_sw1, "Grimer"):
		JS.setp(set_, "evs", {"hp": 145, "atk": 144, "def": 144, "spa": 144, "spd": 144, "spe": 144})
		JS.setp(set_, "ivs", {"hp": 12, "atk": 12, "def": 10, "spa": 12, "spd": 12, "spe": 10})
		JS.setp(set_, "moves", ["Sludge", "Body Slam", "Explosion", "Screech"])
	elif JS.seq(_sw1, "Muk"):
		JS.setp(set_, "evs", {"hp": 121, "atk": 120, "def": 120, "spa": 120, "spd": 120, "spe": 120})
		JS.setp(set_, "ivs", {"hp": 6, "atk": 8, "def": 8, "spa": 6, "spd": 6, "spe": 6})
		JS.setp(set_, "moves", ["Sludge", "Thunderbolt", "Hyper Beam", "Self-Destruct"])
	elif JS.seq(_sw1, "Shellder"):
		JS.setp(set_, "evs", {"hp": 145, "atk": 144, "def": 144, "spa": 144, "spd": 144, "spe": 144})
		JS.setp(set_, "ivs", {"hp": 12, "atk": 12, "def": 10, "spa": 12, "spd": 12, "spe": 10})
		JS.setp(set_, "moves", ["Surf", "Explosion", "Blizzard", "Tri Attack"])
	elif JS.seq(_sw1, "Cloyster"):
		JS.setp(set_, "evs", {"hp": 105, "atk": 104, "def": 104, "spa": 104, "spd": 104, "spe": 104})
		JS.setp(set_, "ivs", {"hp": 0, "atk": 0, "def": 0, "spa": 0, "spd": 0, "spe": 0})
		JS.setp(set_, "moves", ["Clamp", "Spike Cannon", "Ice Beam", "Supersonic"])
	elif JS.seq(_sw1, "Gastly"):
		JS.setp(set_, "evs", {"hp": 145, "atk": 144, "def": 144, "spa": 144, "spd": 144, "spe": 144})
		JS.setp(set_, "ivs", {"hp": 12, "atk": 12, "def": 10, "spa": 12, "spd": 12, "spe": 10})
		JS.setp(set_, "moves", ["Hypnosis", "Dream Eater", "Psychic", "Confuse Ray"])
	elif JS.seq(_sw1, "Haunter"):
		JS.setp(set_, "evs", {"hp": 129, "atk": 128, "def": 128, "spa": 128, "spd": 128, "spe": 128})
		JS.setp(set_, "ivs", {"hp": 10, "atk": 8, "def": 10, "spa": 10, "spd": 10, "spe": 8})
		JS.setp(set_, "moves", ["Mega Drain", "Psychic", "Explosion", "Confuse Ray"])
	elif JS.seq(_sw1, "Gengar"):
		JS.setp(set_, "evs", {"hp": 113, "atk": 112, "def": 112, "spa": 112, "spd": 112, "spe": 112})
		JS.setp(set_, "ivs", {"hp": 4, "atk": 4, "def": 4, "spa": 4, "spd": 4, "spe": 6})
		JS.setp(set_, "moves", ["Thunderbolt", "Night Shade", "Hypnosis", "Confuse Ray"])
	elif JS.seq(_sw1, "Onix"):
		JS.setp(set_, "evs", {"hp": 129, "atk": 128, "def": 128, "spa": 128, "spd": 128, "spe": 128})
		JS.setp(set_, "ivs", {"hp": 10, "atk": 8, "def": 10, "spa": 10, "spd": 10, "spe": 8})
		JS.setp(set_, "moves", ["Earthquake", "Rock Slide", "Strength", "Explosion"])
	elif JS.seq(_sw1, "Drowzee"):
		JS.setp(set_, "evs", {"hp": 145, "atk": 144, "def": 144, "spa": 144, "spd": 144, "spe": 144})
		JS.setp(set_, "ivs", {"hp": 12, "atk": 12, "def": 10, "spa": 12, "spd": 12, "spe": 10})
		JS.setp(set_, "moves", ["Hypnois", "Dream Eater", "Psychic", "Tri Attack"])
	elif JS.seq(_sw1, "Hypno"):
		JS.setp(set_, "evs", {"hp": 113, "atk": 112, "def": 112, "spa": 112, "spd": 112, "spe": 112})
		JS.setp(set_, "ivs", {"hp": 4, "atk": 4, "def": 4, "spa": 4, "spd": 4, "spe": 6})
		JS.setp(set_, "moves", ["Hypnosis", "Headbutt", "Dream Eater", "Meditate"])
	elif JS.seq(_sw1, "Krabby"):
		JS.setp(set_, "evs", {"hp": 145, "atk": 144, "def": 144, "spa": 144, "spd": 144, "spe": 144})
		JS.setp(set_, "ivs", {"hp": 12, "atk": 12, "def": 10, "spa": 12, "spd": 12, "spe": 10})
		JS.setp(set_, "moves", ["Crabhammer", "Guillotine", "Double-Edge", "Blizzard"])
	elif JS.seq(_sw1, "Kingler"):
		JS.setp(set_, "evs", {"hp": 113, "atk": 112, "def": 112, "spa": 112, "spd": 112, "spe": 112})
		JS.setp(set_, "ivs", {"hp": 4, "atk": 4, "def": 4, "spa": 4, "spd": 4, "spe": 6})
		JS.setp(set_, "moves", ["Crabhammer", "Guillotine", "Stomp", "Substitute"])
	elif JS.seq(_sw1, "Voltorb"):
		JS.setp(set_, "evs", {"hp": 145, "atk": 144, "def": 144, "spa": 144, "spd": 144, "spe": 144})
		JS.setp(set_, "ivs", {"hp": 12, "atk": 12, "def": 10, "spa": 12, "spd": 12, "spe": 10})
		JS.setp(set_, "moves", ["Thunderbolt", "Thunder Wave", "Swift", "Explosion"])
	elif JS.seq(_sw1, "Electrode"):
		JS.setp(set_, "evs", {"hp": 121, "atk": 120, "def": 120, "spa": 120, "spd": 120, "spe": 120})
		JS.setp(set_, "ivs", {"hp": 6, "atk": 8, "def": 8, "spa": 6, "spd": 6, "spe": 6})
		JS.setp(set_, "moves", ["Thunder", "Thunder Wave", "Swift", "Self-Destruct"])
	elif JS.seq(_sw1, "Exeggcute"):
		JS.setp(set_, "evs", {"hp": 145, "atk": 144, "def": 144, "spa": 144, "spd": 144, "spe": 144})
		JS.setp(set_, "ivs", {"hp": 12, "atk": 12, "def": 10, "spa": 12, "spd": 12, "spe": 10})
		JS.setp(set_, "moves", ["Psychic", "Explosion", "Leech Seed", "Toxic"])
	elif JS.seq(_sw1, "Exeggutor"):
		JS.setp(set_, "evs", {"hp": 105, "atk": 104, "def": 104, "spa": 104, "spd": 104, "spe": 104})
		JS.setp(set_, "ivs", {"hp": 0, "atk": 0, "def": 0, "spa": 0, "spd": 0, "spe": 0})
		JS.setp(set_, "moves", ["Mega Drain", "Stun Spore", "Leech Seed", "Egg Bomb"])
	elif JS.seq(_sw1, "Cubone"):
		JS.setp(set_, "evs", {"hp": 145, "atk": 144, "def": 144, "spa": 144, "spd": 144, "spe": 144})
		JS.setp(set_, "ivs", {"hp": 12, "atk": 12, "def": 10, "spa": 12, "spd": 12, "spe": 10})
		JS.setp(set_, "moves", ["Earthquake", "Submission", "Blizzard", "Strength"])
	elif JS.seq(_sw1, "Marowak"):
		JS.setp(set_, "evs", {"hp": 129, "atk": 128, "def": 128, "spa": 128, "spd": 128, "spe": 128})
		JS.setp(set_, "ivs", {"hp": 10, "atk": 8, "def": 10, "spa": 10, "spd": 10, "spe": 8})
		JS.setp(set_, "moves", ["Bonemerang", "Thrash", "Fire Blast", "Focus Energy"])
	elif JS.seq(_sw1, "Hitmonlee"):
		JS.setp(set_, "evs", {"hp": 129, "atk": 128, "def": 128, "spa": 128, "spd": 128, "spe": 128})
		JS.setp(set_, "ivs", {"hp": 10, "atk": 8, "def": 10, "spa": 10, "spd": 10, "spe": 8})
		JS.setp(set_, "moves", ["High Jump Kick", "Mega Kick", "Metronome", "Seismic Toss"])
	elif JS.seq(_sw1, "Hitmonchan"):
		JS.setp(set_, "evs", {"hp": 129, "atk": 128, "def": 128, "spa": 128, "spd": 128, "spe": 128})
		JS.setp(set_, "ivs", {"hp": 10, "atk": 8, "def": 10, "spa": 10, "spd": 10, "spe": 8})
		JS.setp(set_, "moves", ["Submission", "Thunder Punch", "Ice Punch", "Strength"])
	elif JS.seq(_sw1, "Lickitung"):
		JS.setp(set_, "evs", {"hp": 129, "atk": 128, "def": 128, "spa": 128, "spd": 128, "spe": 128})
		JS.setp(set_, "ivs", {"hp": 10, "atk": 8, "def": 10, "spa": 10, "spd": 10, "spe": 8})
		JS.setp(set_, "moves", ["Strength", "Blizzard", "Thunder", "Fire Blast"])
	elif JS.seq(_sw1, "Koffing"):
		JS.setp(set_, "evs", {"hp": 145, "atk": 144, "def": 144, "spa": 144, "spd": 144, "spe": 144})
		JS.setp(set_, "ivs", {"hp": 12, "atk": 12, "def": 10, "spa": 12, "spd": 12, "spe": 10})
		JS.setp(set_, "moves", ["Sludge", "Toxic", "Thunderbolt", "Explosion"])
	elif JS.seq(_sw1, "Weezing"):
		JS.setp(set_, "evs", {"hp": 113, "atk": 112, "def": 112, "spa": 112, "spd": 112, "spe": 112})
		JS.setp(set_, "ivs", {"hp": 4, "atk": 4, "def": 4, "spa": 4, "spd": 4, "spe": 6})
		JS.setp(set_, "moves", ["Sludge", "Hyper Beam", "Fire Blast", "Self-Destruct"])
	elif JS.seq(_sw1, "Rhyhorn"):
		JS.setp(set_, "evs", {"hp": 129, "atk": 128, "def": 128, "spa": 128, "spd": 128, "spe": 128})
		JS.setp(set_, "ivs", {"hp": 10, "atk": 8, "def": 10, "spa": 10, "spd": 10, "spe": 8})
		JS.setp(set_, "moves", ["Earthquake", "Body Slam", "Rock Slide", "Fire Blast"])
	elif JS.seq(_sw1, "Rhydon"):
		JS.setp(set_, "evs", {"hp": 113, "atk": 112, "def": 112, "spa": 112, "spd": 112, "spe": 112})
		JS.setp(set_, "ivs", {"hp": 4, "atk": 4, "def": 4, "spa": 4, "spd": 4, "spe": 6})
		JS.setp(set_, "moves", ["Dig", "Strength", "Thunder", "Surf"])
	elif JS.seq(_sw1, "Chansey"):
		JS.setp(set_, "evs", {"hp": 113, "atk": 112, "def": 112, "spa": 112, "spd": 112, "spe": 112})
		JS.setp(set_, "ivs", {"hp": 4, "atk": 4, "def": 4, "spa": 4, "spd": 4, "spe": 6})
		JS.setp(set_, "moves", ["Thunder", "Fire Blast", "Minimize", "Rest"])
	elif JS.seq(_sw1, "Tangela"):
		JS.setp(set_, "evs", {"hp": 121, "atk": 120, "def": 120, "spa": 120, "spd": 120, "spe": 120})
		JS.setp(set_, "ivs", {"hp": 6, "atk": 8, "def": 8, "spa": 6, "spd": 6, "spe": 6})
		JS.setp(set_, "moves", ["Mega Drain", "Growth", "Toxic", "Double-Edge"])
	elif JS.seq(_sw1, "Kangaskhan"):
		JS.setp(set_, "evs", {"hp": 113, "atk": 112, "def": 112, "spa": 112, "spd": 112, "spe": 112})
		JS.setp(set_, "ivs", {"hp": 4, "atk": 4, "def": 4, "spa": 4, "spd": 4, "spe": 6})
		JS.setp(set_, "moves", ["Dizzy Punch", "Rock Slide", "Surf", "Thunderbolt"])
	elif JS.seq(_sw1, "Horsea"):
		JS.setp(set_, "evs", {"hp": 145, "atk": 144, "def": 144, "spa": 144, "spd": 144, "spe": 144})
		JS.setp(set_, "ivs", {"hp": 12, "atk": 12, "def": 10, "spa": 12, "spd": 12, "spe": 10})
		JS.setp(set_, "moves", ["Hydro Pump", "Toxic", "Smokescreen", "Ice Beam"])
	elif JS.seq(_sw1, "Seadra"):
		JS.setp(set_, "evs", {"hp": 121, "atk": 120, "def": 120, "spa": 120, "spd": 120, "spe": 120})
		JS.setp(set_, "ivs", {"hp": 6, "atk": 8, "def": 8, "spa": 6, "spd": 6, "spe": 6})
		JS.setp(set_, "moves", ["Surf", "Toxic", "Smokescreen", "Swift"])
	elif JS.seq(_sw1, "Goldeen"):
		JS.setp(set_, "evs", {"hp": 145, "atk": 144, "def": 144, "spa": 144, "spd": 144, "spe": 144})
		JS.setp(set_, "ivs", {"hp": 12, "atk": 12, "def": 10, "spa": 12, "spd": 12, "spe": 10})
		JS.setp(set_, "moves", ["Surf", "Supersonic", "Horn Drill", "Blizzard"])
	elif JS.seq(_sw1, "Seaking"):
		JS.setp(set_, "evs", {"hp": 121, "atk": 120, "def": 120, "spa": 120, "spd": 120, "spe": 120})
		JS.setp(set_, "ivs", {"hp": 6, "atk": 8, "def": 8, "spa": 6, "spd": 6, "spe": 6})
		JS.setp(set_, "moves", ["Waterfall", "Supersonic", "Horn Attack", "Ice Beam"])
	elif JS.seq(_sw1, "Staryu"):
		JS.setp(set_, "evs", {"hp": 145, "atk": 144, "def": 144, "spa": 144, "spd": 144, "spe": 144})
		JS.setp(set_, "ivs", {"hp": 12, "atk": 12, "def": 10, "spa": 12, "spd": 12, "spe": 10})
		JS.setp(set_, "moves", ["Hydro Pump", "Recover", "Thunderbolt", "Psychic"])
	elif JS.seq(_sw1, "Starmie"):
		JS.setp(set_, "evs", {"hp": 113, "atk": 112, "def": 112, "spa": 112, "spd": 112, "spe": 112})
		JS.setp(set_, "ivs", {"hp": 4, "atk": 4, "def": 4, "spa": 4, "spd": 4, "spe": 6})
		JS.setp(set_, "moves", ["Surf", "Thunder", "Swift", "Harden"])
	elif JS.seq(_sw1, "Mr. Mime"):
		JS.setp(set_, "evs", {"hp": 129, "atk": 128, "def": 128, "spa": 128, "spd": 128, "spe": 128})
		JS.setp(set_, "ivs", {"hp": 10, "atk": 8, "def": 10, "spa": 10, "spd": 10, "spe": 8})
		JS.setp(set_, "moves", ["Barrier", "Psychic", "Metronome", "Seismic Toss"])
	elif JS.seq(_sw1, "Scyther"):
		JS.setp(set_, "evs", {"hp": 113, "atk": 112, "def": 112, "spa": 112, "spd": 112, "spe": 112})
		JS.setp(set_, "ivs", {"hp": 4, "atk": 4, "def": 4, "spa": 4, "spd": 4, "spe": 6})
		JS.setp(set_, "moves", ["Slash", "Wing Attack", "Leer", "Double Team"])
	elif JS.seq(_sw1, "Jynx"):
		JS.setp(set_, "evs", {"hp": 129, "atk": 128, "def": 128, "spa": 128, "spd": 128, "spe": 128})
		JS.setp(set_, "ivs", {"hp": 10, "atk": 8, "def": 10, "spa": 10, "spd": 10, "spe": 8})
		JS.setp(set_, "moves", ["Ice Punch", "Mega Punch", "Psychic", "Lovely Kiss"])
	elif JS.seq(_sw1, "Electabuzz"):
		JS.setp(set_, "evs", {"hp": 121, "atk": 120, "def": 120, "spa": 120, "spd": 120, "spe": 120})
		JS.setp(set_, "ivs", {"hp": 6, "atk": 8, "def": 8, "spa": 6, "spd": 6, "spe": 6})
		JS.setp(set_, "moves", ["Thunder Punch", "Mega Punch", "Psychic", "Thunder Wave"])
	elif JS.seq(_sw1, "Magmar"):
		JS.setp(set_, "evs", {"hp": 121, "atk": 120, "def": 120, "spa": 120, "spd": 120, "spe": 120})
		JS.setp(set_, "ivs", {"hp": 6, "atk": 8, "def": 8, "spa": 6, "spd": 6, "spe": 6})
		JS.setp(set_, "moves", ["Fire Punch", "Mega Punch", "Psychic", "Smokescreen"])
	elif JS.seq(_sw1, "Pinsir"):
		JS.setp(set_, "evs", {"hp": 113, "atk": 112, "def": 112, "spa": 112, "spd": 112, "spe": 112})
		JS.setp(set_, "ivs", {"hp": 4, "atk": 4, "def": 4, "spa": 4, "spd": 4, "spe": 6})
		JS.setp(set_, "moves", ["Strength", "Harden", "Seismic Toss", "Guillotine"])
	elif JS.seq(_sw1, "Tauros"):
		JS.setp(set_, "evs", {"hp": 113, "atk": 112, "def": 112, "spa": 112, "spd": 112, "spe": 112})
		JS.setp(set_, "ivs", {"hp": 4, "atk": 4, "def": 4, "spa": 4, "spd": 4, "spe": 6})
		JS.setp(set_, "moves", ["Double-Edge", "Fire Blast", "Tail Whip", "Bide"])
	elif JS.seq(_sw1, "Magikarp"):
		JS.setp(set_, "evs", {"hp": 161, "atk": 160, "def": 160, "spa": 160, "spd": 160, "spe": 160})
		JS.setp(set_, "ivs", {"hp": 14, "atk": 12, "def": 14, "spa": 14, "spd": 14, "spe": 14})
		JS.setp(set_, "moves", ["Splash", "Tackle"])
	elif JS.seq(_sw1, "Gyarados"):
		JS.setp(set_, "evs", {"hp": 105, "atk": 104, "def": 104, "spa": 104, "spd": 104, "spe": 104})
		JS.setp(set_, "ivs", {"hp": 0, "atk": 0, "def": 0, "spa": 0, "spd": 0, "spe": 0})
		JS.setp(set_, "moves", ["Surf", "Dragon Rage", "Bite", "Fire Blast"])
	elif JS.seq(_sw1, "Lapras"):
		JS.setp(set_, "evs", {"hp": 113, "atk": 112, "def": 112, "spa": 112, "spd": 112, "spe": 112})
		JS.setp(set_, "ivs", {"hp": 4, "atk": 4, "def": 4, "spa": 4, "spd": 4, "spe": 6})
		JS.setp(set_, "moves", ["Ice Beam", "Solar Beam", "Body Slam", "Sing"])
	elif JS.seq(_sw1, "Ditto"):
		JS.setp(set_, "evs", {"hp": 161, "atk": 160, "def": 160, "spa": 160, "spd": 160, "spe": 160})
		JS.setp(set_, "ivs", {"hp": 14, "atk": 12, "def": 14, "spa": 14, "spd": 14, "spe": 14})
		JS.setp(set_, "moves", ["Transform"])
	elif JS.seq(_sw1, "Eevee"):
		JS.setp(set_, "evs", {"hp": 145, "atk": 144, "def": 144, "spa": 144, "spd": 144, "spe": 144})
		JS.setp(set_, "ivs", {"hp": 12, "atk": 12, "def": 10, "spa": 12, "spd": 12, "spe": 10})
		JS.setp(set_, "moves", ["Body Slam", "Swift", "Sand Attack", "Toxic"])
	elif JS.seq(_sw1, "Vaporeon"):
		JS.setp(set_, "evs", {"hp": 113, "atk": 112, "def": 112, "spa": 112, "spd": 112, "spe": 112})
		JS.setp(set_, "ivs", {"hp": 4, "atk": 4, "def": 4, "spa": 4, "spd": 4, "spe": 6})
		JS.setp(set_, "moves", ["Surf", "Quick Attack", "Sand Attack", "Acid Armor"])
	elif JS.seq(_sw1, "Jolteon"):
		JS.setp(set_, "evs", {"hp": 113, "atk": 112, "def": 112, "spa": 112, "spd": 112, "spe": 112})
		JS.setp(set_, "ivs", {"hp": 4, "atk": 4, "def": 4, "spa": 4, "spd": 4, "spe": 6})
		JS.setp(set_, "moves", ["Thunderbolt", "Pin Missile", "Toxic", "Sand Attack"])
	elif JS.seq(_sw1, "Flareon"):
		JS.setp(set_, "evs", {"hp": 113, "atk": 112, "def": 112, "spa": 112, "spd": 112, "spe": 112})
		JS.setp(set_, "ivs", {"hp": 4, "atk": 4, "def": 4, "spa": 4, "spd": 4, "spe": 6})
		JS.setp(set_, "moves", ["Fire Blast", "Take Down", "Smog", "Sand Attack"])
	elif JS.seq(_sw1, "Omanyte"):
		JS.setp(set_, "evs", {"hp": 145, "atk": 144, "def": 144, "spa": 144, "spd": 144, "spe": 144})
		JS.setp(set_, "ivs", {"hp": 12, "atk": 12, "def": 10, "spa": 12, "spd": 12, "spe": 10})
		JS.setp(set_, "moves", ["Surf", "Ice Beam", "Double Edge", "Double Team"])
	elif JS.seq(_sw1, "Omastar"):
		JS.setp(set_, "evs", {"hp": 113, "atk": 112, "def": 112, "spa": 112, "spd": 112, "spe": 112})
		JS.setp(set_, "ivs", {"hp": 4, "atk": 4, "def": 4, "spa": 4, "spd": 4, "spe": 6})
		JS.setp(set_, "moves", ["Hydro Pump", "Submission", "Spike Cannon", "Withdraw"])
	elif JS.seq(_sw1, "Kabuto"):
		JS.setp(set_, "evs", {"hp": 145, "atk": 144, "def": 144, "spa": 144, "spd": 144, "spe": 144})
		JS.setp(set_, "ivs", {"hp": 12, "atk": 12, "def": 10, "spa": 12, "spd": 12, "spe": 10})
		JS.setp(set_, "moves", ["Hydro Pump", "Blizzard", "Slash", "Double Team"])
	elif JS.seq(_sw1, "Kabutops"):
		JS.setp(set_, "evs", {"hp": 113, "atk": 112, "def": 112, "spa": 112, "spd": 112, "spe": 112})
		JS.setp(set_, "ivs", {"hp": 4, "atk": 4, "def": 4, "spa": 4, "spd": 4, "spe": 6})
		JS.setp(set_, "moves", ["Surf", "Swords Dance", "Mega Kick", "Submission"])
	elif JS.seq(_sw1, "Aerodactyl"):
		JS.setp(set_, "evs", {"hp": 113, "atk": 112, "def": 112, "spa": 112, "spd": 112, "spe": 112})
		JS.setp(set_, "ivs", {"hp": 4, "atk": 4, "def": 4, "spa": 4, "spd": 4, "spe": 6})
		JS.setp(set_, "moves", ["Fly", "Hyper Beam", "Supersonic", "Dragon Rage"])
	elif JS.seq(_sw1, "Snorlax"):
		JS.setp(set_, "evs", {"hp": 113, "atk": 112, "def": 112, "spa": 112, "spd": 112, "spe": 112})
		JS.setp(set_, "ivs", {"hp": 4, "atk": 4, "def": 4, "spa": 4, "spd": 4, "spe": 6})
		JS.setp(set_, "moves", ["Mega Kick", "Rock Slide", "Metronome", "Rest"])
	elif JS.seq(_sw1, "Articuno"):
		JS.setp(set_, "evs", {"hp": 97, "atk": 96, "def": 96, "spa": 96, "spd": 96, "spe": 96})
		JS.setp(set_, "ivs", {"hp": 0, "atk": 0, "def": 0, "spa": 0, "spd": 0, "spe": 0})
		JS.setp(set_, "moves", ["Ice Beam", "Sky Attack", "Razor Wind", "Substitute"])
	elif JS.seq(_sw1, "Zapdos"):
		JS.setp(set_, "evs", {"hp": 97, "atk": 96, "def": 96, "spa": 96, "spd": 96, "spe": 96})
		JS.setp(set_, "ivs", {"hp": 0, "atk": 0, "def": 0, "spa": 0, "spd": 0, "spe": 0})
		JS.setp(set_, "moves", ["Thunderbolt", "Sky Attack", "Thunder Wave", "Flash"])
	elif JS.seq(_sw1, "Moltres"):
		JS.setp(set_, "evs", {"hp": 97, "atk": 96, "def": 96, "spa": 96, "spd": 96, "spe": 96})
		JS.setp(set_, "ivs", {"hp": 0, "atk": 0, "def": 0, "spa": 0, "spd": 0, "spe": 0})
		JS.setp(set_, "moves", ["Fire Blast", "Fly", "Swift", "Substitute"])
	elif JS.seq(_sw1, "Dratini"):
		JS.setp(set_, "evs", {"hp": 161, "atk": 160, "def": 160, "spa": 160, "spd": 160, "spe": 160})
		JS.setp(set_, "ivs", {"hp": 14, "atk": 12, "def": 14, "spa": 14, "spd": 14, "spe": 14})
		JS.setp(set_, "moves", ["Hyper Beam", "Body Slam", "Thunderbolt", "Thunder Wave"])
	elif JS.seq(_sw1, "Dragonair"):
		JS.setp(set_, "evs", {"hp": 129, "atk": 128, "def": 128, "spa": 128, "spd": 128, "spe": 128})
		JS.setp(set_, "ivs", {"hp": 10, "atk": 8, "def": 10, "spa": 10, "spd": 10, "spe": 8})
		JS.setp(set_, "moves", ["Hyper Beam", "Swift", "Ice Beam", "Thunder Wave"])
	elif JS.seq(_sw1, "Dragonite"):
		JS.setp(set_, "evs", {"hp": 97, "atk": 96, "def": 96, "spa": 96, "spd": 96, "spe": 96})
		JS.setp(set_, "ivs", {"hp": 0, "atk": 0, "def": 0, "spa": 0, "spd": 0, "spe": 0})
		JS.setp(set_, "moves", ["Slam", "Dragon Rage", "Thunder", "Agility"])

