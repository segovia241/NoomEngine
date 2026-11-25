extends SceneTree

const TEAM_A := """Charizard @ Charizardite X
Ability: Blaze
- Flare Blitz
- Dragon Claw
- Earthquake
- Roost

Pikachu @ Pikanium Z
Ability: Static
- Volt Tackle
- Iron Tail
- Quick Attack
- Thunderbolt

Garchomp
Ability: Rough Skin
Tera Type: Steel
- Earthquake
- Dragon Claw
- Swords Dance
- Iron Head

Groudon @ Red Orb
Ability: Drought
- Precipice Blades
- Fire Punch
- Stone Edge
- Swords Dance"""

const TEAM_B := """Rayquaza
Ability: Air Lock
- Dragon Ascent
- Extreme Speed
- Earthquake
- Dragon Dance

Necrozma-Dusk-Mane @ Ultranecrozium Z
Ability: Prism Armor
- Photon Geyser
- Sunsteel Strike
- Earthquake
- Swords Dance

Gengar
Ability: Cursed Body
Gigantamax: Yes
- Shadow Ball
- Sludge Bomb
- Thunderbolt
- Focus Blast

Kyogre @ Blue Orb
Ability: Drizzle
- Origin Pulse
- Ice Beam
- Thunder
- Calm Mind"""


func _init() -> void:
	_play(BattleEngine.SINGLES, "1,2,3,4")
	_play(BattleEngine.DOUBLES, "5,6,7,8")
	quit(0)


func _play(battle_format: String, seed_text: String) -> void:
	print("=== %s (seed %s) ===" % [battle_format, seed_text])
	var engine := BattleEngine.new()
	engine.update.connect(func(events: Array[BattleEvent]) -> void:
		for event in events:
			if event.type != "" and event.type != "t:":
				print(event.line))
	engine.ended.connect(func(winner: String) -> void: print("=== winner: %s ===" % (winner if not winner.is_empty() else "tie")))
	engine.set_ai("p1", RandomBattleAI.new("11,12,13,14", 0.5))
	engine.set_ai("p2", RandomBattleAI.new("21,22,23,24", 0.5))
	engine.start(battle_format, {"p1": TEAM_A, "p2": TEAM_B}, seed_text, {"names": {"p1": "Alice", "p2": "Bob"}})
	if not engine.is_ended:
		push_error("The battle did not finish")
		quit(1)
