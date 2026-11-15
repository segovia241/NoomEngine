class_name PSFormatsList
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/config/formats.ts.

static var Formats: Array = [
	{"section": "S/V Singles"},
	{"name": "[Gen 9] Random Battle", "desc": "Randomized teams of Pok&eacute;mon with sets that are generated to be competitively viable.", "mod": "gen9", "team": "random", "bestOfDefault": true, "ruleset": ["PotD", "Obtainable", "Species Clause", "HP Percentage Mod", "Cancel Mod", "Sleep Clause Mod", "Illusion Level Mod"]},
	{"name": "[Gen 9] Unrated Random Battle", "mod": "gen9", "team": "random", "challengeShow": false, "rated": false, "ruleset": ["Obtainable", "Species Clause", "HP Percentage Mod", "Cancel Mod", "Sleep Clause Mod", "Illusion Level Mod"]},
	{"name": "[Gen 9] Free-For-All Random Battle", "mod": "gen9", "team": "randomFFA", "gameType": "freeforall", "tournamentShow": false, "rated": false, "ruleset": ["Obtainable", "Species Clause", "HP Percentage Mod", "Cancel Mod", "Sleep Clause Mod", "Illusion Level Mod"]},
	{"name": "[Gen 9] Random Battle (Blitz)", "mod": "gen9", "team": "random", "bestOfDefault": true, "ruleset": ["[Gen 9] Random Battle", "Blitz"]},
	{"name": "[Gen 9] Multi Random Battle", "mod": "gen9", "team": "random", "gameType": "multi", "searchShow": false, "tournamentShow": false, "rated": false, "ruleset": ["Max Team Size = 3", "Obtainable", "Species Clause", "HP Percentage Mod", "Cancel Mod", "Sleep Clause Mod", "Illusion Level Mod"]},
	{"name": "[Gen 9] OU", "mod": "gen9", "ruleset": ["Standard", "Evasion Abilities Clause", "Sleep Moves Clause", "!Sleep Clause Mod"], "banlist": ["Uber", "AG", "Arena Trap", "Moody", "Shadow Tag", "King's Rock", "Razor Fang", "Baton Pass", "Last Respects", "Shed Tail", "Tera Blast"]},
	{"name": "[Gen 9] Ubers", "mod": "gen9", "ruleset": ["Standard"], "banlist": ["AG", "Moody", "King's Rock", "Razor Fang", "Baton Pass", "Last Respects"]},
	{"name": "[Gen 9] UU", "mod": "gen9", "ruleset": ["[Gen 9] OU"], "banlist": ["OU", "UUBL"]},
	{"name": "[Gen 9] RU", "mod": "gen9", "ruleset": ["[Gen 9] UU"], "banlist": ["UU", "RUBL", "Light Clay"]},
	{"name": "[Gen 9] NU", "mod": "gen9", "ruleset": ["[Gen 9] RU"], "banlist": ["RU", "NUBL", "Drought", "Grassy Surge", "Quick Claw"]},
	{"name": "[Gen 9] PU", "mod": "gen9", "ruleset": ["[Gen 9] NU"], "banlist": ["NU", "PUBL", "Damp Rock"]},
	{"name": "[Gen 9] LC", "mod": "gen9", "ruleset": ["Little Cup", "Standard"], "banlist": ["Basculin-White-Striped", "Cutiefly", "Diglett-Base", "Dunsparce", "Duraludon", "Flittle", "Gastly", "Girafarig", "Gligar", "Magby", "Meditite", "Misdreavus", "Murkrow", "Porygon", "Qwilfish-Hisui", "Rufflet", "Scraggy", "Scyther", "Shellder", "Sneasel", "Sneasel-Hisui", "Snivy", "Stantler", "Torchic", "Voltorb-Hisui", "Vullaby", "Vulpix", "Vulpix-Alola", "Yanma", "Moody", "Heat Rock", "Baton Pass", "Sticky Web"]},
	{"name": "[Gen 9] Monotype", "mod": "gen9", "ruleset": ["Standard", "Evasion Abilities Clause", "Same Type Clause", "Terastal Clause"], "banlist": ["Annihilape", "Arceus", "Baxcalibur", "Calyrex-Ice", "Calyrex-Shadow", "Chi-Yu", "Chien-Pao", "Blaziken", "Deoxys-Normal", "Deoxys-Attack", "Dialga", "Dialga-Origin", "Espathra", "Eternatus", "Giratina", "Giratina-Origin", "Gliscor", "Gouging Fire", "Groudon", "Ho-Oh", "Iron Bundle", "Kingambit", "Koraidon", "Kyogre", "Kyurem-Black", "Kyurem-White", "Lugia", "Lunala", "Magearna", "Mewtwo", "Miraidon", "Necrozma-Dawn-Wings", "Necrozma-Dusk-Mane", "Palafin", "Palkia", "Palkia-Origin", "Rayquaza", "Reshiram", "Shaymin-Sky", "Solgaleo", "Ursaluna-Bloodmoon", "Urshifu-Single-Strike", "Zacian", "Zacian-Crowned", "Zamazenta", "Zamazenta-Crowned", "Zekrom", "Moody", "Shadow Tag", "Booster Energy", "Damp Rock", "Focus Band", "King's Rock", "Quick Claw", "Razor Fang", "Smooth Rock", "Baton Pass", "Last Respects", "Shed Tail"]},
	{"name": "[Gen 9] CAP", "desc": "The Create-A-Pok&eacute;mon project is a community dedicated to exploring and understanding the competitive Pok&eacute;mon metagame by designing, creating, and playtesting new Pok&eacute;mon concepts.", "mod": "gen9", "ruleset": ["[Gen 9] OU", "+CAP"], "banlist": ["Crucibellite", "Rage Fist"]},
	{"name": "[Gen 9] BSS Reg I", "mod": "gen9", "searchShow": false, "bestOfDefault": true, "ruleset": ["Flat Rules", "!! Adjust Level = 50", "Min Source Gen = 9", "VGC Timer", "Limit Two Restricted"], "restricted": ["Restricted Legendary"]},
	{"name": "[Gen 9] Custom Game", "mod": "gen9", "searchShow": false, "debug": true, "battle": {"trunc": JS.trunc_}, "ruleset": ["Team Preview", "Cancel Mod", "Max Team Size = 24", "Max Move Count = 24", "Max Level = 9999", "Default Level = 100"]},
	{"section": "S/V Doubles"},
	{"name": "[Gen 9] Random Doubles Battle", "mod": "gen9", "gameType": "doubles", "team": "random", "bestOfDefault": true, "ruleset": ["PotD", "Obtainable", "Species Clause", "HP Percentage Mod", "Cancel Mod", "Illusion Level Mod", "Sleep Clause Mod"]},
	{"name": "[Gen 9] Doubles OU", "mod": "gen9", "gameType": "doubles", "ruleset": ["Standard Doubles", "Evasion Abilities Clause"], "banlist": ["DUber", "Shadow Tag", "Commander"]},
	{"name": "[Gen 9] Doubles Ubers", "mod": "gen9", "gameType": "doubles", "ruleset": ["Standard Doubles", "!Gravity Sleep Clause"]},
	{"name": "[Gen 9] Doubles UU", "mod": "gen9", "gameType": "doubles", "ruleset": ["[Gen 9] Doubles OU"], "banlist": ["DOU", "DBL"]},
	{"name": "[Gen 9] Doubles LC", "mod": "gen9", "gameType": "doubles", "searchShow": false, "ruleset": ["Standard Doubles", "Little Cup", "Sleep Clause Mod"], "banlist": ["Basculin-White-Striped", "Dunsparce", "Duraludon", "Girafarig", "Gligar", "Misdreavus", "Murkrow", "Qwilfish-Hisui", "Scyther", "Sneasel", "Sneasel-Hisui", "Stantler", "Vulpix", "Vulpix-Alola", "Yanma"]},
	{"name": "[Gen 9] VGC 2023 Reg C", "mod": "gen9predlc", "gameType": "doubles", "searchShow": false, "bestOfDefault": true, "ruleset": ["Flat Rules", "!! Adjust Level = 50", "Min Source Gen = 9", "VGC Timer", "Open Team Sheets", "Paldea Pokedex"]},
	{"name": "[Gen 9] VGC 2023 Reg D", "mod": "gen9predlc", "gameType": "doubles", "searchShow": false, "bestOfDefault": true, "ruleset": ["Flat Rules", "!! Adjust Level = 50", "Min Source Gen = 9", "VGC Timer", "Open Team Sheets"], "banlist": ["Walking Wake", "Iron Leaves"]},
	{"name": "[Gen 9] VGC 2024 Reg G", "mod": "gen9", "gameType": "doubles", "searchShow": false, "bestOfDefault": true, "ruleset": ["Flat Rules", "!! Adjust Level = 50", "Min Source Gen = 9", "VGC Timer", "Open Team Sheets", "Limit One Restricted"], "restricted": ["Restricted Legendary"]},
	{"name": "[Gen 9] VGC 2025 Reg I", "mod": "gen9", "gameType": "doubles", "searchShow": false, "bestOfDefault": true, "ruleset": ["Flat Rules", "!! Adjust Level = 50", "Min Source Gen = 9", "VGC Timer", "Open Team Sheets", "Limit Two Restricted"], "restricted": ["Restricted Legendary"]},
	{"name": "[Gen 9] Doubles Custom Game", "mod": "gen9", "gameType": "doubles", "searchShow": false, "battle": {"trunc": JS.trunc_}, "debug": true, "ruleset": ["Team Preview", "Cancel Mod", "Max Team Size = 24", "Max Move Count = 24", "Max Level = 9999", "Default Level = 100"]},
	{"section": "Champions"},
	{"name": "[Gen 9 Champions] Random Battle", "desc": "Randomized teams of Pok&eacute;mon with sets that are generated to be competitively viable.", "mod": "champions", "team": "random", "bestOfDefault": true, "ruleset": ["Obtainable", "Species Clause", "Cancel Mod", "Sleep Clause Mod", "Illusion Level Mod", "Level Clause Mod"]},
	{"name": "[Gen 9 Champions] OU", "mod": "champions", "ruleset": ["Standard"], "banlist": ["AG", "Uber", "Moody", "Damp Rock", "King's Rock", "Light Clay", "Quick Claw", "Baton Pass", "Last Respects", "Shed Tail"]},
	{"name": "[Gen 9 Champions] UU", "mod": "champions", "ruleset": ["[Gen 9 Champions] OU"], "banlist": ["OU", "UUBL", "Drought"]},
	{"name": "[Gen 9 Champions] Doubles", "mod": "champions", "gameType": "doubles", "searchShow": false, "ruleset": ["Standard Doubles"], "banlist": ["DUber"]},
	{"name": "[Gen 9 Champions] BSS Reg M-C", "mod": "champions", "bestOfDefault": true, "ruleset": ["Flat Rules", "VGC Timer"]},
	{"name": "[Gen 9 Champions] BSS Reg M-B", "mod": "championsregmb", "searchShow": false, "bestOfDefault": true, "ruleset": ["Flat Rules", "VGC Timer"]},
	{"name": "[Gen 9 Champions] Random Doubles Battle", "mod": "champions", "gameType": "doubles", "team": "random", "bestOfDefault": true, "ruleset": ["Obtainable", "Species Clause", "Cancel Mod", "Sleep Clause Mod", "Illusion Level Mod", "Level Clause Mod"]},
	{"name": "[Gen 9 Champions] VGC 2026 Reg M-C", "mod": "champions", "gameType": "doubles", "bestOfDefault": true, "ruleset": ["Flat Rules", "VGC Timer", "Open Team Sheets"]},
	{"name": "[Gen 9 Champions] VGC 2026 Reg M-C (Bo3)", "mod": "champions", "gameType": "doubles", "ruleset": ["Flat Rules", "VGC Timer", "Force Open Team Sheets", "Best of = 3"]},
	{"name": "[Gen 9 Champions] VGC 2026 Reg M-B", "mod": "championsregmb", "gameType": "doubles", "searchShow": false, "bestOfDefault": true, "ruleset": ["Flat Rules", "VGC Timer", "Open Team Sheets"]},
	{"name": "[Gen 9 Champions] VGC 2026 Reg M-B (Bo3)", "mod": "championsregmb", "gameType": "doubles", "searchShow": false, "ruleset": ["Flat Rules", "VGC Timer", "Force Open Team Sheets", "Best of = 3"]},
	{"name": "[Gen 9 Champions] Custom Game", "mod": "champions", "searchShow": false, "debug": true, "battle": {"trunc": JS.trunc_}, "ruleset": ["Team Preview", "Cancel Mod", "Max Team Size = 24", "Max Move Count = 24", "Max Level = 9999", "Default Level = 50"]},
	{"name": "[Gen 9 Champions] Doubles Custom Game", "mod": "champions", "gameType": "doubles", "searchShow": false, "debug": true, "battle": {"trunc": JS.trunc_}, "ruleset": ["Team Preview", "Cancel Mod", "Max Team Size = 24", "Max Move Count = 24", "Max Level = 9999", "Default Level = 50"]},
	{"name": "[Gen 9 Champions] Mega Evolution Battle", "desc": "A VGC-based format where only Pokemon that are able to Mega Evolve are legal.", "mod": "champions", "gameType": "doubles", "ruleset": ["Flat Rules", "VGC Timer"], "banlist": ["All Pokemon"], "unbanlist": ["Abomasnow", "Absol", "Aerodactyl", "Aggron", "Alakazam", "Altaria", "Ampharos", "Audino", "Banette", "Barbaracle", "Baxcalibur", "Beedrill", "Blastoise", "Blaziken", "Camerupt", "Chandelure", "Charizard", "Chesnaught", "Chimecho", "Clefable", "Crabominable", "Delphox", "Dragalge", "Dragonite", "Drampa", "Eelektross", "Emboar", "Excadrill", "Falinks", "Feraligatr", "Floette-Eternal", "Froslass", "Gallade", "Garchomp", "Gardevoir", "Gengar", "Glalie", "Glimmora", "Golisopod", "Golurk", "Greninja", "Gyarados", "Hawlucha", "Heracross", "Houndoom", "Kangaskhan", "Lopunny", "Lucario", "Malamar", "Manectric", "Mawile", "Medicham", "Meganium", "Meowstic", "Metagross", "Pidgeot", "Pinsir", "Pyroar", "Raichu", "Sableye", "Salamence", "Sceptile", "Scizor", "Scolipede", "Scovillain", "Scrafty", "Sharpedo", "Skarmory", "Slowbro", "Staraptor", "Starmie", "Steelix", "Swampert", "Tyranitar", "Venusaur", "Victreebel"]},
	{"section": "Unofficial Metagames"},
	{"name": "[Gen 9] 1v1", "desc": "Bring three Pok&eacute;mon to Team Preview and choose one to battle.", "mod": "gen9", "ruleset": ["Picked Team Size = 1", "Max Team Size = 3", "Standard", "Terastal Clause", "Sleep Moves Clause", "Accuracy Moves Clause", "!Sleep Clause Mod"], "banlist": ["Arceus", "Archaludon", "Calyrex-Ice", "Calyrex-Shadow", "Chi-Yu", "Cinderace", "Deoxys", "Deoxys-Attack", "Deoxys-Defense", "Deoxys-Speed", "Dialga", "Dialga-Origin", "Dragonite", "Eternatus", "Flutter Mane", "Gholdengo", "Giratina", "Giratina-Origin", "Gouging Fire", "Groudon", "Ho-Oh", "Jirachi", "Koraidon", "Kyogre", "Kyurem-Black", "Kyurem-White", "Lugia", "Lunala", "Magearna", "Meloetta", "Mew", "Mewtwo", "Mimikyu", "Miraidon", "Necrozma", "Necrozma-Dawn-Wings", "Necrozma-Dusk-Mane", "Ogerpon-Cornerstone", "Ogerpon-Hearthflame", "Palkia", "Palkia-Origin", "Rayquaza", "Regidrago", "Reshiram", "Scream Tail", "Shaymin-Sky", "Solgaleo", "Terapagos", "Zacian", "Zacian-Crowned", "Zamazenta", "Zamazenta-Crowned", "Zekrom", "Moody", "Custap Berry", "Focus Band", "Focus Sash", "King's Rock", "Razor Fang", "Quick Claw", "Perish Song"]},
	{"name": "[Gen 9] 2v2 Doubles", "desc": "Double battle where you bring four Pok&eacute;mon to Team Preview and choose only two.", "mod": "gen9", "gameType": "doubles", "ruleset": ["Picked Team Size = 2", "Max Team Size = 4", "Standard Doubles", "Accuracy Moves Clause", "Terastal Clause", "Sleep Clause Mod", "Evasion Items Clause"], "banlist": ["Arceus", "Calyrex-Ice", "Calyrex-Shadow", "Chi-Yu", "Deoxys-Attack", "Dialga", "Dialga-Origin", "Eternatus", "Giratina", "Giratina-Origin", "Groudon", "Ho-Oh", "Koraidon", "Kyogre", "Kyurem-White", "Lugia", "Lunala", "Magearna", "Mewtwo", "Miraidon", "Necrozma-Dawn-Wings", "Necrozma-Dusk-Mane", "Palkia", "Palkia-Origin", "Rayquaza", "Reshiram", "Solgaleo", "Urshifu", "Urshifu-Rapid-Strike", "Zacian", "Zacian-Crowned", "Zamazenta", "Zamazenta-Crowned", "Zekrom", "Commander", "Moody", "Focus Sash", "King's Rock", "Razor Fang", "Ally Switch", "Final Gambit", "Perish Song", "Swagger"]},
	{"name": "[Gen 9 Champions] 4v4 Doubles UU", "desc": "VGC rules, but only Pok&eacute;mon that get less than 4.52% usage on the [Gen 9 Champions] VGC 2026 Reg M-B ladder are legal, as well as a few other guidelines.", "mod": "championsregmb", "gameType": "doubles", "searchShow": false, "bestOfDefault": true, "ruleset": ["[Gen 9 Champions] VGC 2026 Reg M-B", "Evasion Clause", "OHKO Clause", "Gravity Sleep Clause"], "banlist": ["Aegislash", "Aerodactyl", "Archaludon", "Basculegion-M", "Charizard-Mega-Y", "Delphox-Mega", "Excadrill", "Farigiraf", "Floette-Mega", "Froslass-Mega", "Garchomp", "Gardevoir-Mega", "Gengar-Mega", "Incineroar", "Kingambit", "Kommo-o", "Maushold", "Meganium-Mega", "Milotic", "Ninetales-Alola", "Pelipper", "Rotom-Wash", "Scizor-Mega", "Scovillain-Mega", "Sinistcha", "Sneasler", "Talonflame", "Tyranitar-Mega", "Venusaur", "Whimsicott", "Focus Band", "King's Rock", "Quick Claw"]},
	{"name": "[Gen 9] Anything Goes", "mod": "gen9", "ruleset": ["Standard AG"]},
	{"name": "[Gen 9] ZU", "mod": "gen9", "ruleset": ["[Gen 9] PU"], "banlist": ["PU", "ZUBL", "Heat Rock"]},
	{"name": "[Gen 9] Free-For-All", "mod": "gen9", "gameType": "freeforall", "rated": false, "tournamentShow": false, "ruleset": ["Standard", "Sleep Moves Clause", "!Sleep Clause Mod", "!Evasion Items Clause", "!Species Clause"], "banlist": ["Annihilape", "Arceus", "Calyrex-Ice", "Calyrex-Shadow", "Chi-Yu", "Chien-Pao", "Darkrai", "Deoxys-Normal", "Deoxys-Attack", "Dialga", "Dialga-Origin", "Dondozo", "Eternatus", "Flutter Mane", "Giratina", "Giratina-Origin", "Groudon", "Ho-Oh", "Hoopa-Unbound", "Iron Bundle", "Koraidon", "Kyogre", "Kyurem-White", "Landorus-Incarnate", "Lugia", "Lunala", "Magearna", "Mewtwo", "Miraidon", "Necrozma-Dawn-Wings", "Necrozma-Dusk-Mane", "Ogerpon-Hearthflame", "Palkia", "Palkia-Origin", "Rayquaza", "Reshiram", "Shaymin-Sky", "Solgaleo", "Spectrier", "Terapagos", "Ursaluna", "Ursaluna-Bloodmoon", "Urshifu", "Urshifu-Rapid-Strike", "Zacian", "Zacian-Crowned", "Zekrom", "Moody", "Shadow Tag", "Toxic Chain", "Toxic Debris", "Aromatic Mist", "Baton Pass", "Coaching", "Court Change", "Decorate", "Dragon Cheer", "Final Gambit", "Flatter", "Fling", "Floral Healing", "Follow Me", "Heal Pulse", "Heart Swap", "Last Respects", "Malignant Chain", "Poison Fang", "Rage Powder", "Skill Swap", "Spicy Extract", "Swagger", "Toxic", "Toxic Spikes"]},
	{"name": "[Gen 9] LC UU", "mod": "gen9", "searchShow": false, "ruleset": ["[Gen 9] LC"], "banlist": ["Chinchou", "Elekid", "Foongus", "Glimmet", "Gothita", "Growlithe-Hisui", "Impidimp", "Mareanie", "Mienfoo", "Mudbray", "Sandshrew-Alola", "Tinkatink", "Toedscool", "Deerling", "Minccino", "Wingull", "Light Clay"]},
	{"name": "[Gen 9] Monocolor", "desc": "All Pok&eacute;mon on a team must share a color.", "mod": "gen9", "searchShow": false, "ruleset": ["[Gen 9] OU", "Same Color Clause"], "banlist": ["Ogerpon-Wellspring", "Regieleki"], "unbanlist": ["Archaludon", "Volcarona", "Tera Blast"]},
	{"name": "[Gen 9] NFE", "desc": "Only Pok&eacute;mon that can evolve are allowed.", "mod": "gen9", "searchShow": false, "ruleset": ["Standard OMs", "Not Fully Evolved", "Sleep Moves Clause", "Terastal Clause"], "banlist": ["Basculin-White-Striped", "Bisharp", "Chansey", "Combusken", "Dipplin", "Duraludon", "Dusclops", "Electabuzz", "Gligar", "Gurdurr", "Haunter", "Magmar", "Magneton", "Misdreavus", "Porygon2", "Primeape", "Qwilfish-Hisui", "Rhydon", "Scraggy", "Scyther", "Sneasel", "Sneasel-Hisui", "Ursaring", "Vigoroth", "Vulpix-Base", "Arena Trap", "Magnet Pull", "Moody", "Shadow Tag", "Toxic Debris", "Baton Pass", "Toxic Spikes"]},
	{"name": "[Gen 9] Ubers UU", "mod": "gen9", "searchShow": false, "ruleset": ["[Gen 9] Ubers"], "banlist": ["Arceus-Normal", "Arceus-Fairy", "Arceus-Ground", "Arceus-Water", "Blissey", "Calyrex-Ice", "Deoxys-Attack", "Deoxys-Speed", "Eternatus", "Flutter Mane", "Giratina-Origin", "Glimmora", "Gliscor", "Groudon", "Hatterene", "Ho-Oh", "Kingambit", "Koraidon", "Kyogre", "Kyurem-Black", "Landorus-Therian", "Lunala", "Necrozma-Dusk-Mane", "Ribombee", "Terapagos", "Ting-Lu", "Zacian-Crowned", "Arceus-Dragon", "Arceus-Electric", "Arceus-Fire", "Arceus-Flying", "Arceus-Ghost", "Arceus-Steel", "Giratina", "Necrozma-Dawn-Wings", "Rayquaza", "Shaymin-Sky", "Spectrier", "Zacian", "Zekrom"]},
	{"section": "Draft", "column": 1},
	{"name": "[Gen 9] Draft", "mod": "gen9", "searchShow": false, "teraPreviewDefault": true, "ruleset": ["Standard Draft", "Min Source Gen = 9"]},
	{"name": "[Gen 9] 6v6 Doubles Draft", "mod": "gen9", "gameType": "doubles", "searchShow": false, "teraPreviewDefault": true, "ruleset": ["Standard Draft", "!Sleep Clause Mod", "!Evasion Clause", "Min Source Gen = 9"]},
	{"name": "[Gen 9] 4v4 Doubles Draft", "mod": "gen9", "gameType": "doubles", "searchShow": false, "bestOfDefault": true, "teraPreviewDefault": true, "ruleset": ["Standard Draft", "Item Clause = 1", "VGC Timer", "!Sleep Clause Mod", "!OHKO Clause", "!Evasion Clause", "Adjust Level = 50", "Picked Team Size = 4", "Min Source Gen = 9"]},
	{"name": "[Gen 9] NatDex Draft", "mod": "gen9", "searchShow": false, "teraPreviewDefault": true, "ruleset": ["Standard Draft", "+Unobtainable", "+Past", "Min Source Gen = 1"]},
	{"name": "[Gen 9] NatDex 6v6 Doubles Draft", "mod": "gen9", "gameType": "doubles", "searchShow": false, "teraPreviewDefault": true, "ruleset": ["[Gen 9] 6v6 Doubles Draft", "+Unobtainable", "+Past", "!! Min Source Gen = 3"]},
	{"name": "[Gen 9] NatDex LC Draft", "mod": "gen9", "searchShow": false, "teraPreviewDefault": true, "ruleset": ["[Gen 9] NatDex Draft", "Item Clause = 2", "Little Cup"], "banlist": ["Dragon Rage", "Sonic Boom"]},
	{"name": "[Gen 9 Champions] Draft", "mod": "champions", "searchShow": false, "itemClauseDefault": true, "ruleset": ["Standard Draft"]},
	{"name": "[Gen 9 Champions] 4v4 Doubles Draft", "mod": "champions", "gameType": "doubles", "searchShow": false, "bestOfDefault": true, "ruleset": ["Flat Rules", "VGC Timer"]},
	{"name": "[Gen 9 Champions] NatDex Draft", "mod": "champions", "searchShow": false, "itemClauseDefault": true, "ruleset": ["Standard Draft", "NatDex Mod"], "checkCanLearn": JSFunction.new(PSFormatsList._f_checkCanLearn_1, true), "onValidateSet": JSFunction.new(PSFormatsList._f_onValidateSet_2, true)},
	{"name": "[Gen 8] Draft", "mod": "gen8", "searchShow": false, "ruleset": ["Standard Draft", "Dynamax Clause"]},
	{"name": "[Gen 8] NatDex Draft", "mod": "gen8", "searchShow": false, "ruleset": ["Standard Draft", "NatDex Mod", "Dynamax Clause"]},
	{"name": "[Gen 8] NatDex 4v4 Doubles Draft", "mod": "gen8", "gameType": "doubles", "searchShow": false, "ruleset": ["Standard Draft", "Item Clause = 1", "NatDex Mod", "!Sleep Clause Mod", "!OHKO Clause", "!Evasion Moves Clause", "Adjust Level = 50", "Picked Team Size = 4"]},
	{"name": "[Gen 7] Draft", "mod": "gen7", "searchShow": false, "ruleset": ["Standard Draft", "+LGPE"]},
	{"name": "[Gen 6] Draft", "mod": "gen6", "searchShow": false, "ruleset": ["Standard Draft"], "banlist": ["Moody", "Soul Dew", "Swagger"]},
	{"name": "[Gen 5] Draft", "mod": "gen5", "searchShow": false, "ruleset": ["Standard Draft", "-Unreleased", "DryPass Clause", "Gems Clause", "Sleep Moves Clause"], "banlist": ["Moody", "King's Rock", "Quick Claw", "Soul Dew", "Assist", "Swagger", "Drizzle ++ Swift Swim", "Drought ++ Chlorophyll", "Sand Stream ++ Sand Rush", "Landorus + Sheer Force", "Excadrill + Sand Rush"]},
	{"name": "[Gen 4] Draft", "mod": "gen4", "searchShow": false, "ruleset": ["Standard Draft", "DryPass Clause", "!Team Preview", "!Evasion Abilities Clause", "Accuracy Moves Clause"], "banlist": ["King's Rock", "Quick Claw", "Assist", "Swagger", "Sand Stream ++ Sand Veil", "Snow Warning ++ Snow Cloak", "No Guard + Dynamic Punch", "Baton Pass + Magnet Rise"]},
	{"name": "[Gen 3] Draft", "mod": "gen3", "searchShow": false, "ruleset": ["Standard Draft"], "banlist": ["Assist"]},
	{"section": "Ladder Spotlight", "column": 2},
	{"name": "[Gen 9] 9 for 9 Random Battle", "desc": "[Gen 9] Random Battle with 9 Pok&eacute;mon, one from each generation.", "mod": "gen9", "team": "random", "bestOfDefault": true, "ruleset": ["[Gen 9] Random Battle", "Max Team Size = 9"], "onBegin": JSFunction.new(PSFormatsList._f_onBegin_3, true)},
	{"name": "[Gen 9] Alphabet Cup", "desc": "Allows Pok&eacute;mon to use any move that shares the same first letter as their name or a previous evolution's name.", "mod": "gen9", "ruleset": ["Standard OMs", "Alphabet Cup Move Legality", "Sleep Moves Clause", "Terastal Clause"], "banlist": ["Annihilape", "Arceus", "Baxcalibur", "Blaziken", "Calyrex-Ice", "Calyrex-Shadow", "Chi-Yu", "Chien-Pao", "Deoxys-Attack", "Deoxys-Normal", "Dialga", "Dialga-Origin", "Dragapult", "Dragonite", "Espathra", "Eternatus", "Flutter Mane", "Giratina", "Giratina-Origin", "Gouging Fire", "Groudon", "Ho-Oh", "Iron Bundle", "Kingambit", "Koraidon", "Kyogre", "Kyurem-Black", "Kyurem-White", "Landorus-Incarnate", "Lugia", "Lunala", "Magearna", "Mamoswine", "Meowscarada", "Mewtwo", "Miraidon", "Necrozma-Dawn-Wings", "Necrozma-Dusk-Mane", "Palafin", "Palkia", "Palkia-Origin", "Rayquaza", "Reshiram", "Sceptile", "Shaymin-Sky", "Sneasler", "Solgaleo", "Spectrier", "Ursaluna", "Urshifu-Single-Strike", "Weavile", "Zacian", "Zacian-Crowned", "Zamazenta-Crowned", "Zekrom", "Arena Trap", "Moody", "Shadow Tag", "Damp Rock", "Heat Rock", "King's Rock", "Light Clay", "Razor Fang", "Baton Pass", "Last Respects", "Shed Tail"], "restricted": ["Belly Drum", "Burning Bulwark", "Ceaseless Edge", "Clangorous Soul", "Dire Claw", "Extreme Speed", "Fillet Away", "Glacial Lance", "Glare", "Lumina Crash", "Rage Fist", "Revival Blessing", "Sacred Fire", "Salt Cure", "Shell Smash", "Shift Gear", "Surging Strikes", "Tail Glow", "Triple Arrows"]},
	{"name": "[Gen 9] Cross Evolution", "desc": "Give a Pok&eacute;mon a Pok&eacute;mon name of the next evolution stage as a nickname to inherit stat changes, typing, abilities, and moves from the next stage Pok&eacute;mon.", "mod": "gen9", "ruleset": ["Standard OMs", "Sleep Moves Clause", "Terastal Clause"], "banlist": ["Basculin-White-Striped", "Duraludon", "Kyogre", "Miraidon", "Scyther", "Sneasel", "Sneasel-Hisui", "Ursaring", "Arena Trap", "Huge Power", "Pure Power", "Shadow Tag", "Moody", "King's Rock", "Razor Fang", "Baton Pass", "Shed Tail"], "restricted": ["Espathra", "Frosmoth", "Gallade", "Lilligant-Hisui", "Lunala", "Solgaleo"], "onValidateTeam": JSFunction.new(PSFormatsList._f_onValidateTeam_4, true), "checkCanLearn": JSFunction.new(PSFormatsList._f_checkCanLearn_5, true), "validateSet": JSFunction.new(PSFormatsList._f_validateSet_6, true), "onModifySpecies": JSFunction.new(PSFormatsList._f_onModifySpecies_7, true), "onBegin": JSFunction.new(PSFormatsList._f_onBegin_8, true)},
	{"name": "[Gen 9] Convergence Megamons", "desc": "All Mega Evolutions can be used without holding mega stones and can hold other items instead. All Pok&eacute;mon that have identical types can also share moves and abilities.", "mod": "gen9", "ruleset": ["Standard OMs", "!Obtainable Formes", "!Obtainable Abilities", "Convergence Legality", "Sleep Moves Clause"], "banlist": ["Arceus-Dark", "Calyrex-Shadow", "Cramorant-Gorging", "Ditto", "Manaphy", "Ogerpon-Cornerstone-Tera", "Ogerpon-Hearthflame-Tera", "Ogerpon-Teal-Tera", "Ogerpon-Wellspring-Tera", "Smeargle", "Ursaring", "Zacian-Crowned", "Arena Trap", "Comatose", "Moody", "Pure Power", "Shadow Tag", "Baton Pass", "Belly Drum", "Last Respects", "Population Bomb", "Rising Voltage", "Shell Smash", "King’s Rock", "Razor Fang"], "unbanlist": ["Abomasnow-Mega", "Absol-Mega", "Absol-Mega-Z", "Aerodactyl-Mega", "Aggron-Mega", "Alakazam-Mega", "Ampharos-Mega", "Audino-Mega", "Banette-Mega", "Barbaracle-Mega", "Baxcalibur-Mega", "Beedrill-Mega", "Blastoise-Mega", "Blaziken-Mega", "Camerupt-Mega", "Chandelure-Mega", "Charizard-Mega-X", "Charizard-Mega-Y", "Chesnaught-Mega", "Chimecho-Mega", "Clefable-Mega", "Crabominable-Mega", "Darkrai-Mega", "Delphox-Mega", "Diancie-Mega", "Dragalge-Mega", "Dragonite-Mega", "Drampa-Mega", "Eelektross-Mega", "Emboar-Mega", "Excadrill-Mega", "Falinks-Mega", "Feraligatr-Mega", "Floette-Mega", "Froslass-Mega", "Gallade-Mega", "Garchomp-Mega", "Garchomp-Mega-Z", "Gardevoir-Mega", "Gengar-Mega", "Glalie-Mega", "Glimmora-Mega", "Golisopod-Mega", "Golurk-Mega", "Greninja-Mega", "Gyarados-Mega", "Hawlucha-Mega", "Heatran-Mega", "Heracross-Mega", "Houndoom-Mega", "Kangaskhan-Mega", "Latias-Mega", "Latios-Mega", "Lopunny-Mega", "Lucario-Mega", "Lucario-Mega-Z", "Magearna-Mega", "Magearna-Original-Mega", "Malamar-Mega", "Manectric-Mega", "Mawile-Mega", "Medicham-Mega", "Meganium-Mega", "Meowstic-F-Mega", "Meowstic-M-Mega", "Metagross-Mega", "Pidgeot-Mega", "Pinsir-Mega", "Pyroar-Mega", "Raichu-Mega-X", "Raichu-Mega-Y", "Sableye-Mega", "Salamence-Mega", "Sceptile-Mega", "Scizor-Mega", "Scolipede-Mega", "Scovillain-Mega", "Scrafty-Mega", "Sharpedo-Mega", "Slowbro-Mega", "Skarmory-Mega", "Staraptor-Mega", "Starmie-Mega", "Steelix-Mega", "Swampert-Mega", "Tatsugiri-Curly-Mega", "Tatsugiri-Droopy-Mega", "Tatsugiri-Stretchy-Mega", "Tyranitar-Mega", "Venusaur-Mega", "Victreebel-Mega", "Zeraora-Mega"]},
	{"name": "[Gen 9] Statmons", "desc": "All Pok&eacute;mon on a team must have the same base stat be higher than 100.", "mod": "gen9", "ruleset": ["Standard", "Evasion Abilities Clause", "Sleep Moves Clause", "!Sleep Clause Mod"], "banlist": ["AG", "Uber", "Arena Trap", "Moody", "Shadow Tag", "King's Rock", "Razor Fang", "Baton Pass", "Last Respects", "Tera Blast", "Shed Tail"], "unbanlist": ["Archaludon"], "onValidateTeam": JSFunction.new(PSFormatsList._f_onValidateTeam_9, true)},
	{"name": "[Gen 9] National Dex Monotype Ubers", "mod": "gen9", "ruleset": ["Standard NatDex", "Same Type Clause", "Terastal Clause", "!Evasion Clause", "Evasion Moves Clause", "Evasion Abilities Clause", "Mega Rayquaza Clause", "Dynamax Clause"], "banlist": ["Calyrex-Shadow", "Gengar-Mega", "Groudon-Primal", "Koraidon", "Miraidon", "Marshadow", "Necrozma-Ultra", "Rayquaza-Mega", "Xerneas", "Zacian-Crowned", "Zygarde-Complete", "Moody", "Power Construct", "Focus Band", "King's Rock", "Quick Claw", "Ultranecrozium Z", "Assist", "Baton Pass"]},
	{"name": "[Gen 9] Resetmons Random Battle", "desc": "A metagame where there are only thirty moves, consisting entirely of Fakemon!", "threads": ["&bullet; <a href=\"https://www.smogon.com/forums/threads/3778771/\">Smogon Thread</a>", "&bullet; <a href=\"https://docs.google.com/spreadsheets/d/10QQL1a65rxz5JyQLEfSc5wzRaU7qCgB10s1iFKZDJp8/edit?gid=117595844#gid=117595844\">Info Sheet</a>", "&bullet; <a href=\"https://github.com/Pet-Mods/pmotm-sprites\">Want to see the sprites?</a>"], "mod": "gen9resetmons", "team": "randomReset", "ruleset": ["[Gen 9] Random Battle", "Data Preview", "Terastal Clause"], "onBegin": JSFunction.new(PSFormatsList._f_onBegin_10, true)},
	{"name": "[Gen 5] BW1 OU", "desc": "A time capsule metagame that reflects the state of [Gen 5] OU before the release of Pok&eacute;mon Black 2 and White 2.", "mod": "gen5bw1", "ruleset": ["Standard", "Sleep Clause Mod", "Baton Pass Stat Clause"], "banlist": ["Uber", "Drizzle ++ Swift Swim", "King's Rock", "Razor Fang", "Soul Dew", "Swagger"]},
	{"name": "[Gen 4] UU", "mod": "gen4", "ruleset": ["[Gen 4] OU", "!Baton Pass Stat Trap Clause", "!Freeze Clause Mod"], "banlist": ["OU", "UUBL", "Baton Pass"], "unbanlist": ["Arena Trap", "Snow Cloak", "Quick Claw", "Swagger"]},
	{"name": "[Gen 8 BDSP] Battle Festival Doubles", "mod": "gen8bdsp", "gameType": "doubles", "ruleset": ["Flat Rules", "Min Source Gen = 8"]},
	{"section": "Other Metagames", "column": 2},
	{"name": "[Gen 9] Almost Any Ability", "desc": "Pok&eacute;mon have access to almost any ability.", "mod": "gen9", "ruleset": ["Standard OMs", "!Obtainable Abilities", "Ability Clause = 1", "Sleep Moves Clause", "Terastal Clause"], "banlist": ["Annihilape", "Arceus", "Baxcalibur", "Calyrex-Ice", "Calyrex-Shadow", "Ceruledge", "Darkrai", "Deoxys-Normal", "Deoxys-Attack", "Dialga", "Dialga-Origin", "Dragapult", "Dragonite", "Enamorus-Incarnate", "Eternatus", "Flutter Mane", "Giratina", "Giratina-Origin", "Gouging Fire", "Groudon", "Ho-Oh", "Hoopa-Unbound", "Iron Bundle", "Iron Valiant", "Keldeo", "Koraidon", "Kyogre", "Kyurem", "Kyurem-Black", "Kyurem-White", "Lugia", "Lunala", "Magearna", "Mewtwo", "Miraidon", "Necrozma-Dawn-Wings", "Necrozma-Dusk-Mane", "Noivern", "Palkia", "Palkia-Origin", "Raging Bolt", "Rayquaza", "Regigigas", "Reshiram", "Shaymin-Sky", "Slaking", "Sneasler", "Solgaleo", "Spectrier", "Urshifu", "Urshifu-Rapid-Strike", "Volcarona", "Walking Wake", "Weavile", "Zacian", "Zacian-Crowned", "Zekrom", "Arena Trap", "Comatose", "Contrary", "Fur Coat", "Good as Gold", "Gorilla Tactics", "Huge Power", "Ice Scales", "Illusion", "Imposter", "Innards Out", "Magic Bounce", "Magnet Pull", "Moody", "Neutralizing Gas", "Orichalcum Pulse", "Parental Bond", "Poison Heal", "Pure Power", "Shadow Tag", "Simple", "Speed Boost", "Stakeout", "Toxic Debris", "Triage", "Unburden", "Water Bubble", "Wonder Guard", "King's Rock", "Razor Fang", "Baton Pass", "Last Respects", "Shed Tail"]},
	{"name": "[Gen 9] Balanced Hackmons", "desc": "Anything directly hackable onto a set (EVs, IVs, forme, ability, item, and move) and is usable in local battles is allowed.", "mod": "gen9", "ruleset": ["OHKO Clause", "Evasion Clause", "Species Clause", "Team Preview", "HP Percentage Mod", "Cancel Mod", "Sleep Moves Clause", "Endless Battle Clause", "Hackmons Forme Legality", "Species Reveal Clause", "Terastal Clause"], "banlist": ["Calyrex-Shadow", "Deoxys-Attack", "Gengar-Mega", "Mewtwo-Mega-X", "Mewtwo-Mega-Y", "Rayquaza-Mega", "Regigigas", "Shedinja", "Slaking", "Arena Trap", "Contrary", "Gorilla Tactics", "Hadron Engine", "Huge Power", "Illusion", "Innards Out", "Libero", "Liquid Ooze", "Magnet Pull", "Moody", "Neutralizing Gas", "Orichalcum Pulse", "Parental Bond", "Poison Heal", "Protean", "Pure Power", "Shadow Tag", "Stakeout", "Water Bubble", "Wonder Guard", "King's Rock", "Razor Fang", "Baton Pass", "Belly Drum", "Ceaseless Edge", "Clangorous Soul", "Dire Claw", "Electro Shot", "Fillet Away", "Imprison", "Last Respects", "Lumina Crash", "No Retreat", "Photon Geyser", "Power Trip", "Quiver Dance", "Rage Fist", "Revival Blessing", "Shed Tail", "Sleep Talk", "Substitute", "Shell Smash", "Tail Glow", "V-create"]},
	{"name": "[Gen 9] Godly Gift", "desc": "Each Pok&eacute;mon receives one base stat from a God (Restricted Pok&eacute;mon) depending on its position in the team. If there is no restricted Pok&eacute;mon, it uses the Pok&eacute;mon in the first slot.", "mod": "gen9", "ruleset": ["Standard OMs", "Evasion Abilities Clause", "Evasion Items Clause", "Sleep Moves Clause", "Godly Gift Mod"], "banlist": ["Blissey", "Calyrex-Shadow", "Chansey", "Deoxys-Attack", "Koraidon", "Kyurem-Black", "Miraidon", "Arena Trap", "Gale Wings", "Huge Power", "Moody", "Pure Power", "Shadow Tag", "Swift Swim", "Focus Band", "King's Rock", "Quick Claw", "Razor Fang", "Baton Pass", "Last Respects", "Shed Tail"], "restricted": ["Alomomola", "Annihilape", "Araquanid", "Arceus", "Baxcalibur", "Calyrex-Ice", "Chien-Pao", "Chi-Yu", "Crawdaunt", "Deoxys-Normal", "Deoxys-Speed", "Dialga", "Dialga-Origin", "Dragapult", "Espathra", "Eternatus", "Flutter Mane", "Giratina", "Giratina-Origin", "Gliscor", "Gouging Fire", "Groudon", "Hawlucha", "Ho-Oh", "Iron Bundle", "Iron Hands", "Kingambit", "Kyogre", "Kyurem", "Kyurem-White", "Lugia", "Lunala", "Magearna", "Mewtwo", "Necrozma-Dawn-Wings", "Necrozma-Dusk-Mane", "Ogerpon-Hearthflame", "Palafin", "Palkia", "Palkia-Origin", "Raging Bolt", "Rayquaza", "Regieleki", "Reshiram", "Serperior", "Shaymin-Sky", "Smeargle", "Solgaleo", "Spectrier", "Terapagos", "Toxapex", "Ursaluna", "Ursaluna-Bloodmoon", "Volcarona", "Zacian", "Zacian-Crowned", "Zamazenta-Crowned", "Zekrom"]},
	{"name": "[Gen 9] Mix and Mega", "desc": "Mega evolve any Pok&eacute;mon with any mega stone, or transform them with Genesect Drives, Primal orbs, Origin orbs, Rusted items, Ogerpon Masks, Arceus Plates, and Silvally Memories with no limit. Mega and Primal boosts based on form changes from gen 7.", "mod": "mixandmega", "ruleset": ["Standard OMs", "Evasion Items Clause", "Evasion Abilities Clause", "Sleep Moves Clause", "Terastal Clause"], "banlist": ["Calyrex-Shadow", "Koraidon", "Kyogre", "Miraidon", "Moody", "Shadow Tag", "Beedrillite", "Blazikenite", "Gengarite", "Kangaskhanite", "Lucarionite Z", "Malamarite", "Mawilite", "Medichamite", "Pidgeotite", "Raichunite Y", "Red Orb", "Scovillainite", "Starminite", "Baton Pass", "Last Respects", "Shed Tail"], "restricted": ["Arceus", "Calyrex-Ice", "Ceruledge", "Deoxys-Normal", "Deoxys-Attack", "Dialga", "Eternatus", "Flutter Mane", "Gholdengo", "Giratina", "Gouging Fire", "Groudon", "Ho-Oh", "Iron Bundle", "Kyurem-Black", "Kyurem-White", "Lugia", "Lunala", "Manaphy", "Mewtwo", "Necrozma-Dawn-Wings", "Necrozma-Dusk-Mane", "Palkia", "Rayquaza", "Regigigas", "Reshiram", "Slaking", "Sneasler", "Solgaleo", "Ursaluna-Bloodmoon", "Urshifu-Single-Strike", "Walking Wake", "Zacian", "Zekrom"], "onValidateTeam": JSFunction.new(PSFormatsList._f_onValidateTeam_11, true), "onBegin": JSFunction.new(PSFormatsList._f_onBegin_12, true), "onSwitchIn": JSFunction.new(PSFormatsList._f_onSwitchIn_13, true), "onSwitchOut": JSFunction.new(PSFormatsList._f_onSwitchOut_14, true)},
	{"name": "[Gen 9] Pokebilities AAA", "desc": "Pok&eacute;mon have all of their released abilities simultaneously, as well as one ability they cannot normally use.", "mod": "pokebilities", "ruleset": ["Standard OMs", "!Obtainable Abilities", "Ability Clause = 2", "AAA Restricted Abilities", "Evasion Abilities Clause", "Evasion Items Clause", "Sleep Moves Clause", "Terastal Clause"], "banlist": ["Annihilape", "Arcanine-Hisui", "Arceus", "Archaludon", "Azumarill", "Basculegion", "Basculin", "Baxcalibur", "Blaziken", "Braviary-Hisui", "Calyrex-Ice", "Calyrex-Shadow", "Ceruledge", "Cetitan", "Chi-Yu", "Chien-Pao", "Cinccino", "Clefable", "Cloyster", "Conkeldurr", "Darkrai", "Deoxys-Attack", "Deoxys-Normal", "Dialga", "Dialga-Origin", "Dragapult", "Dragonite", "Drednaw", "Enamorus-Incarnate", "Espathra", "Eternatus", "Excadrill", "Floatzel", "Flutter Mane", "Gholdengo", "Giratina", "Giratina-Origin", "Gouging Fire", "Groudon", "Hawlucha", "Ho-Oh", "Hoopa-Unbound", "Houndstone", "Iron Bundle", "Iron Valiant", "Kingambit", "Kingdra", "Kleavor", "Koraidon", "Kyogre", "Kyurem", "Kyurem-Black", "Kyurem-White", "Landorus-Incarnate", "Lugia", "Lunala", "Magearna", "Mewtwo", "Miraidon", "Necrozma-Dawn-Wings", "Necrozma-Dusk-Mane", "Noivern", "Ogerpon-Hearthflame", "Palkia", "Palkia-Origin", "Poliwrath", "Porygon-Z", "Raging Bolt", "Rayquaza", "Reshiram", "Reuniclus", "Roaring Moon", "Shaymin-Sky", "Sneasler", "Solgaleo", "Spectrier", "Ursaluna", "Ursaluna-Bloodmoon", "Urshifu-Single-Strike", "Urshifu-Rapid-Strike", "Venusaur", "Victreebel", "Volcarona", "Walking Wake", "Weavile", "Yanmega", "Zacian", "Zacian-Crowned", "Zapdos-Galar", "Zekrom", "Arena Trap", "Magnet Pull", "Moody", "Neutralizing Gas", "Shadow Tag", "Regenerator > 2", "King's Rock", "Quick Claw", "Razor Fang", "Baton Pass", "Shed Tail", "Stored Power"], "restricted": ["Comatose", "Contrary", "Emergency Exit", "Fur Coat", "Good as Gold", "Gorilla Tactics", "Hadron Engine", "Huge Power", "Ice Scales", "Illusion", "Imposter", "Innards Out", "Magic Bounce", "Orichalcum Pulse", "Parental Bond", "Poison Heal", "Pure Power", "Quick Draw", "Simple", "Speed Boost", "Stakeout", "Stench", "Tinted Lens", "Toxic Debris", "Triage", "Unburden", "Water Bubble", "Wimp Out", "Wonder Guard"], "onValidateSet": JSFunction.new(PSFormatsList._f_onValidateSet_15, true), "onBegin": JSFunction.new(PSFormatsList._f_onBegin_16, true), "onBeforeSwitchIn": JSFunction.new(PSFormatsList._f_onBeforeSwitchIn_17, true), "onSwitchOut": JSFunction.new(PSFormatsList._f_onSwitchOut_18, true), "onFaint": JSFunction.new(PSFormatsList._f_onFaint_19, true), "onAfterMega": JSFunction.new(PSFormatsList._f_onAfterMega_20, true)},
	{"name": "[Gen 9] Shared Power", "desc": "Once a Pok&eacute;mon switches in, its ability is shared with the rest of the team.", "mod": "sharedpower", "ruleset": ["Standard OMs", "Evasion Abilities Clause", "Evasion Items Clause", "Sleep Moves Clause"], "banlist": ["Arceus", "Calyrex-Ice", "Calyrex-Shadow", "Chi-Yu", "Chien-Pao", "Conkeldurr", "Deoxys-Attack", "Eternatus", "Greninja", "Kingambit", "Kyogre", "Kyurem-Black", "Kyurem-White", "Koraidon", "Lunala", "Magearna", "Mewtwo", "Miraidon", "Necrozma-Dawn-Wings", "Necrozma-Dusk-Mane", "Ogerpon-Hearthflame", "Palafin", "Rayquaza", "Regieleki", "Reshiram", "Rillaboom", "Scizor", "Shaymin-Sky", "Spectrier", "Sneasler", "Zacian", "Zacian-Crowned", "Zamazenta", "Zamazenta-Crowned", "Zekrom", "Arena Trap", "Moody", "Neutralizing Gas", "Shadow Tag", "Speed Boost", "Stench", "Sturdy", "Swift Swim", "King's Rock", "Leppa Berry", "Razor Fang", "Starf Berry", "Baton Pass", "Extreme Speed", "Last Respects"], "unbanlist": ["Arceus-Bug", "Arceus-Dragon", "Arceus-Fire", "Arceus-Ice"], "restricted": ["Armor Tail", "Chlorophyll", "Comatose", "Contrary", "Dazzling", "Fur Coat", "Gale Wings", "Good as Gold", "Huge Power", "Ice Scales", "Illusion", "Imposter", "Magic Bounce", "Magic Guard", "Magnet Pull", "Mold Breaker", "Multiscale", "Poison Heal", "Prankster", "Protosynthesis", "Psychic Surge", "Pure Power", "Quark Drive", "Queenly Majesty", "Quick Draw", "Quick Feet", "Regenerator", "Sand Rush", "Simple", "Slush Rush", "Stakeout", "Stamina", "Surge Surfer", "Technician", "Tinted Lens", "Triage", "Unaware", "Unburden", "Water Bubble"], "onValidateRule": JSFunction.new(PSFormatsList._f_onValidateRule_21, true), "getSharedPower": JSFunction.new(PSFormatsList._f_getSharedPower_22, true), "onBeforeSwitchIn": JSFunction.new(PSFormatsList._f_onBeforeSwitchIn_23, true)},
	{"name": "[Gen 9] STABmons", "desc": "Pok&eacute;mon can use any move of their typing, in addition to the moves they can normally learn.", "mod": "gen9", "ruleset": ["Standard OMs", "STABmons Move Legality", "Sleep Moves Clause", "Terastal Clause"], "banlist": ["Arceus", "Azumarill", "Baxcalibur", "Basculegion-M", "Calyrex-Ice", "Calyrex-Shadow", "Chi-Yu", "Chien-Pao", "Deoxys-Attack", "Deoxys-Normal", "Dialga", "Dialga-Origin", "Dragapult", "Dragonite", "Enamorus-Incarnate", "Eternatus", "Flutter Mane", "Garchomp", "Giratina", "Giratina-Origin", "Gouging Fire", "Groudon", "Gyarados", "Ho-Oh", "Iron Bundle", "Komala", "Koraidon", "Kyogre", "Kyurem-Base", "Kyurem-Black", "Kyurem-White", "Landorus-Incarnate", "Lugia", "Lunala", "Magearna", "Meloetta", "Mewtwo", "Miraidon", "Necrozma-Dawn-Wings", "Necrozma-Dusk-Mane", "Ogerpon-Hearthflame", "Ogerpon-Wellspring", "Palkia", "Palkia-Origin", "Porygon-Z", "Raging Bolt", "Rayquaza", "Reshiram", "Roaring Moon", "Shaymin-Sky", "Solgaleo", "Spectrier", "Terapagos", "Thundurus-Therian", "Ursaluna", "Ursaluna-Bloodmoon", "Urshifu", "Urshifu-Rapid-Strike", "Walking Wake", "Zacian", "Zacian-Crowned", "Zamazenta-Crowned", "Zekrom", "Zoroark-Hisui", "Arena Trap", "Moody", "Shadow Tag", "Damp Rock", "King's Rock", "Razor Fang", "Baton Pass", "Last Respects", "Shed Tail"], "restricted": ["Astral Barrage", "Belly Drum", "Ceaseless Edge", "Clangorous Soul", "Combat Torque", "Dire Claw", "Dragon Energy", "Electro Shot", "Esper Wing", "Extreme Speed", "Fillet Away", "Final Gambit", "Flower Trick", "Gigaton Hammer", "No Retreat", "Rage Fist", "Revival Blessing", "Shell Smash", "Shift Gear", "Surging Strikes", "Torch Song", "Triple Arrows", "V-create", "Victory Dance", "Water Shuriken", "Wicked Blow", "Wicked Torque"]},
	{"name": "[Gen 6] Pure Hackmons", "desc": "Anything that can be hacked in-game and is usable in local battles is allowed.", "mod": "gen6", "ruleset": ["-Nonexistent", "Team Preview", "HP Percentage Mod", "Cancel Mod", "Endless Battle Clause", "EV limit = 510"]},
	{"section": "Challengeable OMs", "column": 2},
	{"name": "[Gen 9] 1-2 Switch", "desc": "Doubles-based metagame where each Pok&eacute;mon takes turns being \"active\" every few turns.", "mod": "gen9", "gameType": "doubles", "searchShow": false, "ruleset": ["Standard OMs", "Gravity Sleep Clause"], "banlist": ["Annihilape", "Arceus", "Basculegion-M", "Calyrex-Ice", "Calyrex-Shadow", "Darkrai", "Deoxys-Attack", "Deoxys-Normal", "Dialga", "Dialga-Origin", "Eternatus", "Flutter Mane", "Giratina", "Giratina-Origin", "Groudon", "Ho-Oh", "Lugia", "Lunala", "Koraidon", "Kyogre", "Kyurem-Black", "Kyurem-White", "Magearna", "Mewtwo", "Miraidon", "Necrozma-Dawn-Wings", "Necrozma-Dusk-Mane", "Palkia", "Palkia-Origin", "Rayquaza", "Reshiram", "Tatsugiri", "Terapagos", "Urshifu", "Urshifu-Rapid-Strike", "Zacian", "Zacian-Crowned", "Zamazenta", "Zamazenta-Crowned", "Moody", "Shadow Tag"], "battle": {"endTurn": JSFunction.new(PSFormatsList._f_endTurn_24, true), "getAllActive": JSFunction.new(PSFormatsList._f_getAllActive_25, true)}, "side": {"allies": JSFunction.new(PSFormatsList._f_allies_26, true)}},
	{"name": "[Gen 9] 350 Cup", "desc": "Pokemon with a BST of 350 or lower have their stats doubled.", "mod": "gen9", "searchShow": false, "ruleset": ["Standard OMs", "Sleep Moves Clause", "350 Cup Mod", "Evasion Clause"], "banlist": ["Calyrex-Shadow", "Clefairy", "Flittle", "Gastly", "Miraidon", "Pikachu", "Rufflet", "Smeargle", "Arena Trap", "Moody", "Shadow Tag", "Eviolite", "Baton Pass"]},
	{"name": "[Gen 9] Bad 'n Boosted", "desc": "All base stats of 70 and lower are doubled.", "searchShow": false, "ruleset": ["Standard OMs", "Bad 'n Boosted Mod", "Sleep Moves Clause"], "banlist": ["AG", "Araquanid", "Cyclizar", "Espathra", "Espeon", "Pawmot", "Polteageist", "Huge Power", "Moody", "Pure Power", "Shadow Tag", "Eviolite", "King's Rock", "Razor Fang", "Baton Pass", "Last Respects"]},
	{"name": "[Gen 9] Battlefields", "desc": "Any field condition with a set duration becomes permanent once triggered unless directly replaced, removed, or reversed. Namely, this impacts screens, weathers, terrains, room effects, gravity, and side conditions like Tailwind and Safeguard.", "mod": "gen9", "searchShow": false, "ruleset": ["Standard OMs", "Sleep Moves Clause", "Evasion Abilities Clause"], "banlist": ["Annihilape", "Arceus", "Calyrex-Ice", "Calyrex-Shadow", "Chi-Yu", "Chien-Pao", "Deoxys-Attack", "Deoxys-Normal", "Dialga", "Dialga-Origin", "Espathra", "Eternatus", "Flutter Mane", "Gholdengo", "Giratina", "Giratina-Origin", "Groudon", "Ho-Oh", "Koraidon", "Kyogre", "Kyurem-Black", "Kyurem-White", "Landorus-Incarnate", "Lugia", "Lunala", "Magearna", "Mewtwo", "Miraidon", "Necrozma-Dawn-Wings", "Necrozma-Dusk-Mane", "Ogerpon-Hearthflame", "Palafin", "Palkia", "Palkia-Origin", "Rayquaza", "Reshiram", "Shaymin-Sky", "Sneasler", "Spectrier", "Terapagos", "Urshifu", "Urshifu-Rapid-Strike", "Zacian", "Zacian-Crowned", "Zamazenta-Crowned", "Zekrom", "Arena Trap", "Moody", "Shadow Tag", "King's Rock", "Razor Fang", "Aurora Veil", "Baton Pass", "Fairy Lock", "Last Respects", "Light Screen", "Quick Guard", "Reflect", "Shed Tail", "Tailwind", "Trick Room"], "onWeatherChange": JSFunction.new(PSFormatsList._f_onWeatherChange_27, true), "onTerrainChange": JSFunction.new(PSFormatsList._f_onTerrainChange_28, true), "onPseudoWeatherChange": JSFunction.new(PSFormatsList._f_onPseudoWeatherChange_29, true), "onSideConditionStart": JSFunction.new(PSFormatsList._f_onSideConditionStart_30, true)},
	{"name": "[Gen 9] Bio Mech Mons", "desc": "Items, abilities, and moves a Pok&eacute;mon has access to can be put in any item/move/ability slot.", "mod": "biomechmons", "searchShow": false, "ruleset": ["Standard OMs", "Sleep Moves Clause"], "banlist": ["Annihilape", "Arceus", "Archaludon", "Baxcalibur", "Calyrex-Ice", "Calyrex-Shadow", "Chien-Pao", "Chi-Yu", "Deoxys-Normal", "Deoxys-Attack", "Dialga", "Dialga-Origin", "Espathra", "Eternatus", "Flutter Mane", "Giratina", "Giratina-Origin", "Gouging Fire", "Groudon", "Ho-Oh", "Iron Bundle", "Koraidon", "Kyogre", "Kyurem-Black", "Kyurem-White", "Landorus-Incarnate", "Lugia", "Lunala", "Magearna", "Mewtwo", "Miraidon", "Necrozma-Dawn-Wings", "Necrozma-Dusk-Mane", "Ogerpon-Hearthflame", "Palafin", "Palkia", "Palkia-Origin", "Rayquaza", "Regieleki", "Regigigas", "Reshiram", "Roaring Moon", "Slaking", "Shaymin-Sky", "Sneasler", "Solgaleo", "Spectrier", "Terapagos", "Ursaluna-Bloodmoon", "Urshifu", "Urshifu-Rapid-Strike", "Volcarona", "Zacian", "Zacian-Crowned", "Zamazenta-Crowned", "Zekrom", "Arena Trap", "Moody", "Sand Veil", "Shadow Tag", "Snow Cloak", "Bright Powder", "Choice Band", "Choice Specs", "King's Rock", "Razor Fang", "Baton Pass", "Last Respects", "Shed Tail"], "validateSet": JSFunction.new(PSFormatsList._f_validateSet_31, true), "onBeforeSwitchIn": JSFunction.new(PSFormatsList._f_onBeforeSwitchIn_32, true), "onBegin": JSFunction.new(PSFormatsList._f_onBegin_33, true)},
	{"name": "[Gen 9] Camomons", "desc": "Pok&eacute;mon have their types set to match their first two moves.", "mod": "gen9", "searchShow": false, "ruleset": ["Standard OMs", "Sleep Clause Mod", "Evasion Items Clause", "Evasion Abilities Clause", "Terastal Clause", "Camomons Mod"], "banlist": ["Arceus", "Baxcalibur", "Calyrex-Ice", "Calyrex-Shadow", "Chi-Yu", "Chien-Pao", "Darkrai", "Deoxys-Normal", "Deoxys-Attack", "Dialga", "Dialga-Origin", "Dragonite", "Drednaw", "Enamorus-Incarnate", "Espathra", "Eternatus", "Flutter Mane", "Giratina", "Giratina-Origin", "Gouging Fire", "Groudon", "Ho-Oh", "Iron Bundle", "Kommo-o", "Koraidon", "Kyogre", "Kyurem", "Kyurem-Black", "Kyurem-White", "Landorus-Incarnate", "Lugia", "Lunala", "Magearna", "Manaphy", "Mewtwo", "Miraidon", "Necrozma-Dawn-Wings", "Necrozma-Dusk-Mane", "Palafin", "Palkia", "Palkia-Origin", "Rayquaza", "Reshiram", "Roaring Moon", "Shaymin-Sky", "Sneasler", "Solgaleo", "Spectrier", "Tornadus-Therian", "Ursaluna-Bloodmoon", "Volcarona", "Zacian", "Zacian-Crowned", "Zamazenta-Crowned", "Zekrom", "Arena Trap", "Moody", "Shadow Tag", "Booster Energy", "King's Rock", "Light Clay", "Razor Fang", "Baton Pass", "Last Respects", "Shed Tail"]},
	{"name": "[Gen 9] Category Swap", "desc": "All Special moves become Physical, and all Physical moves become Special.", "mod": "gen9", "searchShow": false, "ruleset": ["Standard OMs", "Sleep Clause Mod", "Category Swap Mod"], "banlist": ["Arceus", "Calyrex-Ice", "Calyrex-Shadow", "Chi-Yu", "Darkrai", "Deoxys-Normal", "Deoxys-Attack", "Deoxys-Speed", "Dialga", "Dialga-Origin", "Dragapult", "Eternatus", "Giratina", "Giratina-Origin", "Groudon", "Ho-Oh", "Iron Valiant", "Koraidon", "Kyogre", "Kyurem", "Kyurem-Black", "Kyurem-White", "Landorus-Incarnate", "Lugia", "Lunala", "Magearna", "Mewtwo", "Miraidon", "Necrozma-Dawn-Wings", "Necrozma-Dusk-Mane", "Palkia", "Palkia-Origin", "Rayquaza", "Regieleki", "Reshiram", "Roaring Moon", "Solgaleo", "Spectrier", "Terapagos", "Volcarona", "Zacian", "Zacian-Crowned", "Zamazenta-Crowned", "Zekrom", "Arena Trap", "Moody", "Shadow Tag", "Damp Rock", "King's Rock", "Razor Fang", "Baton Pass", "Draco Meteor", "Last Respects", "Overheat", "Shed Tail"]},
	{"name": "[Gen 9] Convergence", "desc": "Allows all Pok&eacute;mon that have identical types to share moves and abilities.", "mod": "gen9", "searchShow": false, "ruleset": ["Standard OMs", "Ability Clause = 1", "Sleep Moves Clause", "Convergence Legality", "Terastal Clause", "!Obtainable Abilities"], "banlist": ["Arceus", "Baxcalibur", "Calyrex-Ice", "Calyrex-Shadow", "Chi-Yu", "Chien-Pao", "Comfey", "Darkrai", "Deoxys-Normal", "Deoxys-Attack", "Deoxys-Speed", "Dialga", "Dialga-Origin", "Dondozo", "Eternatus", "Flutter Mane", "Giratina", "Giratina-Origin", "Groudon", "Haxorus", "Ho-oh", "Inteleon", "Iron Bundle", "Iron Hands", "Koraidon", "Kyogre", "Kyurem-Black", "Kyurem-White", "Landorus-Incarnate", "Lilligant-Hisui", "Lugia", "Lunala", "Magearna", "Manaphy", "Mewtwo", "Miraidon", "Necrozma-Dawn-Wings", "Necrozma-Dusk-Mane", "Ogerpon-Hearthflame", "Palafin", "Palkia", "Palkia-Origin", "Porygon-Z", "Primarina", "Rayquaza", "Regieleki", "Regigigas", "Reshiram", "Roaring Moon", "Shaymin-Sky", "Solgaleo", "Slaking", "Smeargle", "Sneasler", "Spectrier", "Umbreon", "Urshifu-Single-Strike", "Urshifu-Rapid-Strike", "Walking Wake", "Zacian", "Zacian-Crowned", "Zamazenta", "Zamazenta-Crowned", "Zekrom", "Arena Trap", "Comatose", "Contrary", "Drizzle", "Drought", "Imposter", "Moody", "Pure Power", "Shadow Tag", "Speed Boost", "Unburden", "King's Rock", "Light Clay", "Razor Fang", "Baton Pass", "Belly Drum", "Boomburst", "Extreme Speed", "Final Gambit", "Last Respects", "Population Bomb", "Quiver Dance", "Rage Fist", "Shed Tail", "Shell Smash", "Transform"]},
	{"name": "[Gen 9] Fervent Impersonation", "desc": "Nickname a Pok&eacute;mon after another Pok&eacute;mon that it shares a moveset with, and it will transform into the Pok&eacute;mon it's nicknamed after once it drops to or below 50% health.", "mod": "gen9", "searchShow": false, "ruleset": ["Standard OMs", "Sleep Moves Clause", "Fervent Impersonation Mod", "!Nickname Clause"], "banlist": ["Arena Trap", "Moody", "Shadow Tag", "King's Rock", "Razor Fang", "Baton Pass", "Dire Claw", "Shed Tail", "Last Respects"], "restricted": ["Arceus", "Calyrex-Ice", "Calyrex-Shadow", "Chi-Yu", "Chien-Pao", "Deoxys-Normal", "Deoxys-Attack", "Dialga", "Dialga-Origin", "Espathra", "Eternatus", "Flutter Mane", "Giratina", "Giratina-Origin", "Groudon", "Ho-Oh", "Koraidon", "Kyogre", "Kyurem-Black", "Kyurem-White", "Lugia", "Lunala", "Magearna", "Mewtwo", "Miraidon", "Necrozma-Dawn-Wings", "Necrozma-Dusk-Mane", "Palafin", "Palkia", "Palkia-Origin", "Rayquaza", "Regieleki", "Reshiram", "Shaymin-Sky", "Solgaleo", "Terapagos", "Urshifu-Single-Strike", "Zacian", "Zacian-Crowned", "Zamazenta-Crowned", "Zekrom"]},
	{"name": "[Gen 9] Flipped", "desc": "All Pok&eacute;mon have their base stats flipped. For example, Sylveon's HP and Speed stats, Attack and Special Defense stats, and Defense and Special Attack stats swap.", "mod": "gen9", "searchShow": false, "ruleset": ["Standard OMs", "Sleep Moves Clause", "Evasion Abilities Clause", "Evasion Items Clause", "Flipped Mod"], "banlist": ["Annihilape", "Araquanid", "Arceus", "Azumarill", "Blissey", "Calyrex-Ice", "Calyrex-Shadow", "Cloyster", "Cyclizar", "Deoxys-Attack", "Deoxys-Normal", "Deoxys-Speed", "Dialga", "Dialga-Origin", "Espathra", "Eternatus", "Giratina", "Giratina-Origin", "Groudon", "Ho-Oh", "Hoopa-Unbound", "Koraidon", "Kyogre", "Kyurem-Black", "Kyurem-White", "Lugia", "Lunala", "Magearna", "Mewtwo", "Miraidon", "Mienshao", "Necrozma-Dawn-Wings", "Necrozma-Dusk-Mane", "Palkia", "Palkia-Origin", "Rayquaza", "Regieleki", "Reshiram", "Shaymin-Sky", "Snorlax", "Solgaleo", "Sylveon", "Terapagos", "Torkoal", "Tornadus-Therian", "Zacian", "Zacian-Crowned", "Zamazenta-Crowned", "Zekrom", "Arena Trap", "Moody", "Shadow Tag", "Damp Rock", "King's Rock", "Light Clay", "Razor Fang", "Baton Pass", "Last Respects", "Shed Tail"]},
	{"name": "[Gen 9] Force of the Fallen", "desc": "Fainted Pok&eacute;mon give the move in their last moveslot to the rest of their teammates.", "searchShow": false, "ruleset": ["Standard OMs", "Force of the Fallen Mod", "Sleep Moves Clause", "Terastal Clause"], "banlist": ["Arceus", "Archaludon", "Baxcalibur", "Calyrex-Ice", "Calyrex-Shadow", "Chi-Yu", "Chien-Pao", "Deoxys-Attack", "Deoxys-Normal", "Deoxys-Speed", "Dialga", "Dialga-Origin", "Espathra", "Eternatus", "Falinks", "Flutter Mane", "Giratina", "Giratina-Origin", "Gouging-Fire", "Groudon", "Ho-Oh", "Iron Bundle", "Komala", "Kommo-o", "Koraidon", "Kyogre", "Kyurem-Black", "Kyurem-White", "Landorus-Incarnate", "Lilligant-Hisui", "Lugia", "Lunala", "Magearna", "Mewtwo", "Miraidon", "Necrozma-Dawn-Wings", "Necrozma-Dusk-Mane", "Palafin", "Palkia", "Palkia-Origin", "Rayquaza", "Regieleki", "Reshiram", "Roaring-Moon", "Shaymin-Sky", "Smeargle", "Sneasler", "Solgaleo", "Spectrier", "Zacian", "Zacian-Crowned", "Zamazenta-Crowned", "Zekrom", "Arena Trap", "Contrary", "Moody", "Shadow Tag", "Booster Energy", "Damp Rock", "Heat Rock", "King's Rock", "Light Clay", "Razor Fang", "Baton Pass", "Last Respects", "Rage Fist", "Shed Tail"], "restricted": ["Belly Drum", "Destiny Bond", "Extreme Speed", "Population Bomb", "Quiver Dance", "Revival Blessing", "Shell Smash", "Tail Glow"]},
	{"name": "[Gen 9] Foresighters", "desc": "Moves in the first moveslot will be delayed by two turns.", "mod": "gen9", "searchShow": false, "ruleset": ["Standard OMs", "Sleep Moves Clause", "Terastal Clause"], "banlist": ["Annihilape", "Arceus", "Baxcalibur", "Calyrex-Ice", "Calyrex-Shadow", "Chien-Pao", "Chi-Yu", "Deoxys-Normal", "Deoxys-Attack", "Dialga", "Dialga-Origin", "Espathra", "Eternatus", "Flutter Mane", "Giratina", "Giratina-Origin", "Groudon", "Ho-Oh", "Iron Bundle", "Koraidon", "Kyogre", "Kyurem-Black", "Kyurem-White", "Landorus-Incarnate", "Lugia", "Lunala", "Magearna", "Mewtwo", "Miraidon", "Necrozma-Dawn-Wings", "Necrozma-Dusk-Mane", "Palafin", "Palkia", "Palkia-Origin", "Rayquaza", "Reshiram", "Shaymin-Sky", "Solgaleo", "Spectrier", "Ursaluna-Bloodmoon", "Urshifu", "Urshifu-Rapid-Strike", "Zacian", "Zacian-Crowned", "Zamazenta-Crowned", "Zekrom", "Arena Trap", "Moody", "Shadow Tag", "Sand Veil", "Snow Cloak", "King's Rock", "Razor Fang", "Baton Pass", "Dire Claw", "Last Respects", "Shed Tail"], "restricted": ["Belly Drum", "Clangorous Soul", "Dragon Dance", "Endeavor", "Quiver Dance", "Shell Smash", "Shift Gear", "Tail Glow", "Tidy Up", "Victory Dance"], "onValidateSet": JSFunction.new(PSFormatsList._f_onValidateSet_34, true), "onModifyMove": JSFunction.new(PSFormatsList._f_onModifyMove_35, true)},
	{"name": "[Gen 9] Formemons", "desc": "Alternate formes of existing Pokemon can be used directly without required items/moves.", "mod": "gen9", "searchShow": false, "ruleset": ["Standard AG", "!Obtainable Formes", "+Past", "+LGPE", "Evasion Clause", "Forme Clause", "OHKO Clause", "Overflow Stat Mod", "Sleep Moves Clause", "Species Reveal Clause", "Hackmons Forme Legality", "Mega Rayquaza Clause"], "banlist": ["Calyrex-Shadow", "Gengar-Mega", "Miraidon", "Moody", "King's Rock", "Razor Fang", "Baton Pass"], "onValidateSet": JSFunction.new(PSFormatsList._f_onValidateSet_36, true)},
	{"name": "[Gen 9] Fortemons", "desc": "Put an attacking move in the item slot to have all of a Pok&eacute;mon's attacks inherit its properties.", "mod": "gen9", "searchShow": false, "ruleset": ["Standard OMs", "Sleep Moves Clause", "Terastal Clause"], "banlist": ["Annihilape", "Arceus", "Archaludon", "Azumarill", "Calyrex-Ice", "Calyrex-Shadow", "Chi-Yu", "Chien-Pao", "Cloyster", "Cobalion", "Comfey", "Deoxys-Normal", "Deoxys-Attack", "Dialga-Base", "Dialga-Origin", "Espathra", "Eternatus", "Flutter Mane", "Giratina-Altered", "Groudon", "Ho-Oh", "Iron Bundle", "Iron Treads", "Koraidon", "Kyogre", "Kyurem-Black", "Kyurem-White", "Landorus-Incarnate", "Lugia", "Lunala", "Magearna", "Meowscarada", "Mewtwo", "Miraidon", "Necrozma-Dawn-Wings", "Necrozma-Dusk-Mane", "Palafin", "Palkia", "Palkia-Origin", "Quaquaval", "Raging Bolt", "Rayquaza", "Reshiram", "Riolu", "Samurott-Hisui", "Shaymin-Sky", "Skeledirge", "Smeargle", "Solgaleo", "Spectrier", "Sneasler", "Ursaluna-Bloodmoon", "Urshifu", "Urshifu-Rapid-Strike", "Zacian", "Zacian-Crowned", "Zamazenta", "Zamazenta-Crowned", "Zekrom", "Arena Trap", "Moody", "Serene Grace", "Shadow Tag", "Damp Rock", "Heat Rock", "Light Clay", "Baton Pass", "Beat Up", "Fake Out", "Last Respects", "move:Metronome", "Shed Tail"], "restricted": ["Doom Desire", "Dynamic Punch", "Electro Ball", "Explosion", "Gyro Ball", "Final Gambit", "Flail", "Flip Turn", "Fury Cutter", "Future Sight", "Grass Knot", "Grassy Glide", "Hard Press", "Heavy Slam", "Heat Crash", "Inferno", "Low Kick", "Misty Explosion", "Nuzzle", "Power Trip", "Rapid Spin", "Reversal", "Self-Destruct", "Spit Up", "Stored Power", "Tera Blast", "U-turn", "Volt Switch", "Weather Ball", "Zap Cannon"], "onValidateTeam": JSFunction.new(PSFormatsList._f_onValidateTeam_37, true), "validateSet": JSFunction.new(PSFormatsList._f_validateSet_38, true), "onBegin": JSFunction.new(PSFormatsList._f_onBegin_39, true), "onModifyMovePriority": 1, "onModifyMove": JSFunction.new(PSFormatsList._f_onModifyMove_40, true), "onModifyPriority": JSFunction.new(PSFormatsList._f_onModifyPriority_41, true), "onModifyTypePriority": 1, "onModifyType": JSFunction.new(PSFormatsList._f_onModifyType_42, true), "onHitPriority": 1, "onHit": JSFunction.new(PSFormatsList._f_onHit_43, true), "onAfterSubDamage": JSFunction.new(PSFormatsList._f_onAfterSubDamage_44, true), "onModifySecondaries": JSFunction.new(PSFormatsList._f_onModifySecondaries_45, true), "onAfterMoveSecondaryPriority": 1, "onAfterMoveSecondarySelf": JSFunction.new(PSFormatsList._f_onAfterMoveSecondarySelf_46, true), "onBasePowerPriority": 1, "onBasePower": JSFunction.new(PSFormatsList._f_onBasePower_47, true), "pokemon": {"getItem": JSFunction.new(PSFormatsList._f_getItem_48, true)}},
	{"name": "[Gen 9] Frantic Fusions", "desc": "Pok&eacute;mon nicknamed after another Pok&eacute;mon get their stats buffed by 1/4 of that Pok&eacute;mon's stats, barring HP, and access to one of their abilities.", "mod": "gen9", "searchShow": false, "ruleset": ["Standard OMs", "!Nickname Clause", "!Obtainable Abilities", "Ability Clause = 2", "Sleep Moves Clause", "Frantic Fusions Mod", "Terastal Clause"], "banlist": ["Annihilape", "Arceus", "Baxcalibur", "Calyrex-Ice", "Calyrex-Shadow", "Chi-Yu", "Chien-Pao", "Comfey", "Cresselia", "Darkrai", "Deoxys-Normal", "Deoxys-Attack", "Deoxys-Speed", "Dialga", "Dialga-Origin", "Ditto", "Dragapult", "Enamorus-Incarnate", "Eternatus", "Flutter Mane", "Giratina", "Giratina-Origin", "Gouging Fire", "Groudon", "Ho-Oh", "Hoopa-Unbound", "Iron Boulder", "Iron Bundle", "Iron Moth", "Iron Valiant", "Keldeo", "Koraidon", "Komala", "Kyogre", "Kyurem", "Kyurem-Black", "Kyurem-White", "Landorus-Incarnate", "Lugia", "Lunala", "Magearna", "Mewtwo", "Miraidon", "Necrozma-Dawn-Wings", "Necrozma-Dusk-Mane", "Numel", "Ogerpon-Hearthflame", "Ogerpon-Wellspring", "Palafin", "Palkia", "Palkia-Origin", "Persian-Alola", "Rayquaza", "Regieleki", "Regigigas", "Reshiram", "Shaymin-Sky", "Slaking", "Sneasler", "Solgaleo", "Spectrier", "Toxapex", "Urshifu", "Urshifu-Rapid-Strike", "Volcarona", "Walking Wake", "Weavile", "Zacian", "Zacian-Crowned", "Zamazenta", "Zamazenta-Crowned", "Zekrom", "Arena Trap", "Contrary", "Huge Power", "Ice Scales", "Illusion", "Magnet Pull", "Moody", "Neutralizing Gas", "Poison Heal", "Pure Power", "Shadow Tag", "Stakeout", "Stench", "Speed Boost", "Unburden", "Water Bubble", "Damp Rock", "Heat Rock", "King's Rock", "Quick Claw", "Razor Fang", "Baton Pass", "Last Respects", "Revival Blessing", "Shed Tail"]},
	{"name": "[Gen 9] Full Potential", "desc": "Pok&eacute;mon's moves hit off of their highest stat, except HP.", "mod": "fullpotential", "searchShow": false, "ruleset": ["Standard OMs", "Evasion Abilities Clause", "Evasion Items Clause", "Sleep Moves Clause", "Terastal Clause"], "banlist": ["Arceus", "Calyrex-Ice", "Calyrex-Shadow", "Chien-Pao", "Deoxys", "Deoxys-Attack", "Deoxys-Defense", "Deoxys-Speed", "Dialga", "Dialga-Origin", "Diancie", "Dragapult", "Electrode-Hisui", "Eternatus", "Flutter Mane", "Giratina", "Giratina-Origin", "Goodra-Hisui", "Groudon", "Ho-Oh", "Jolteon", "Koraidon", "Kyogre", "Kyurem-Black", "Kyurem-White", "Lugia", "Lunala", "Mewtwo", "Miraidon", "Necrozma-Dusk-Mane", "Necrozma-Dawn-Wings", "Palkia", "Palkia-Origin", "Rayquaza", "Regieleki", "Scream Tail", "Shaymin-Sky", "Spectrier", "Solgaleo", "Talonflame", "Terapagos", "Toxapex", "Tyranitar", "Zacian", "Zacian-Crowned", "Zamazenta", "Zamazenta-Crowned", "Zekrom", "Arena Trap", "Chlorophyll", "Drought", "Moody", "Sand Rush", "Shadow Tag", "Slush Rush", "Speed Boost", "Surge Surfer", "Swift Swim", "Unburden", "Booster Energy", "Choice Scarf", "Heat Rock", "King's Rock", "Light Clay", "Razor Fang", "Agility", "Baton Pass", "Last Respects", "Shed Tail", "Tailwind"]},
	{"name": "[Gen 9] Inheritance", "desc": "Pok&eacute;mon may use the ability and moves of another, as long as they forfeit their own learnset.", "mod": "gen9", "searchShow": false, "ruleset": ["Standard OMs", "Ability Clause = 1", "Sleep Moves Clause", "Terastal Clause"], "banlist": ["Arceus", "Calyrex-Ice", "Calyrex-Shadow", "Chien-Pao", "Cresselia", "Deoxys-Normal", "Deoxys-Attack", "Dialga", "Dialga-Origin", "Dondozo", "Dragapult", "Eternatus", "Flutter Mane", "Giratina", "Giratina-Origin", "Groudon", "Hoopa-Unbound", "Ho-Oh", "Iron Bundle", "Iron Valiant", "Koraidon", "Kyogre", "Kyurem", "Kyurem-Black", "Kyurem-White", "Lugia", "Lunala", "Magearna", "Mewtwo", "Miraidon", "Necrozma-Dawn-Wings", "Necrozma-Dusk-Mane", "Palkia", "Palkia-Origin", "Pecharunt", "Rayquaza", "Regieleki", "Regigigas", "Reshiram", "Roaring Moon", "Sableye", "Scream Tail", "Shaymin-Sky", "Slaking", "Smeargle", "Solgaleo", "Spectrier", "Urshifu-Single-Strike", "Ursaluna-Base", "Weavile", "Zacian", "Zacian-Crowned", "Zamazenta", "Zamazenta-Crowned", "Zekrom", "Arena Trap", "Drizzle", "Drought", "Good as Gold", "Huge Power", "Imposter", "Magic Bounce", "Magnet Pull", "Moody", "Neutralizing Gas", "Poison Heal", "Pure Power", "Shadow Tag", "Sheer Force", "Speed Boost", "Stakeout", "Water Bubble", "King's Rock", "Razor Fang", "Baton Pass", "Ceaseless Edge", "Fillet Away", "Last Respects", "Quiver Dance", "Rage Fist", "Shed Tail", "Shell Smash"], "getEvoFamily": JSFunction.new(PSFormatsList._f_getEvoFamily_49, true), "validateSet": JSFunction.new(PSFormatsList._f_validateSet_50, true), "onValidateTeam": JSFunction.new(PSFormatsList._f_onValidateTeam_51, true), "onBegin": JSFunction.new(PSFormatsList._f_onBegin_52, true), "onSwitchIn": JSFunction.new(PSFormatsList._f_onSwitchIn_53, true)},
	{"name": "[Gen 9] Inverse", "desc": "The type chart is inverted; weaknesses become resistances, while resistances and immunities become weaknesses.", "mod": "gen9", "searchShow": false, "ruleset": ["Standard OMs", "Sleep Moves Clause", "Inverse Mod", "Terastal Clause"], "banlist": ["Arceus", "Baxcalibur", "Calyrex-Ice", "Calyrex-Shadow", "Chien-Pao", "Deoxys-Attack", "Deoxys-Normal", "Deoxys-Speed", "Espathra", "Eternatus", "Flutter Mane", "Giratina-Origin", "Groudon", "Ho-Oh", "Indeedee", "Indeedee-F", "Koraidon", "Kyogre", "Kyurem", "Kyurem-Black", "Kyurem-White", "Lunala", "Maushold", "Mewtwo", "Miraidon", "Necrozma-Dawn-Wings", "Palafin", "Palkia", "Palkia-Origin", "Porygon-Z", "Rayquaza", "Regidrago", "Regieleki", "Reshiram", "Rillaboom", "Shaymin-Sky", "Spectrier", "Ursaluna", "Ursaluna-Bloodmoon", "Zacian", "Zacian-Crowned", "Zamazenta-Hero", "Zekrom", "Arena Trap", "Moody", "Shadow Tag", "King's Rock", "Light Clay", "Baton Pass", "Last Respects", "Shed Tail"]},
	{"name": "[Gen 9] Linked", "desc": "The first two moves in a Pok&eacute;mon's moveset are used simultaneously.", "mod": "linked", "searchShow": false, "ruleset": ["Standard OMs", "Sleep Moves Clause", "Evasion Clause", "Terastal Clause"], "banlist": ["Annihilape", "Arceus", "Archaludon", "Baxcalibur", "Calyrex-Ice", "Calyrex-Shadow", "Chi-Yu", "Chien-Pao", "Deoxys-Attack", "Deoxys-Normal", "Dialga", "Dialga-Origin", "Eternatus", "Flutter Mane", "Gouging Fire", "Groudon", "Ho-Oh", "Iron Bundle", "Jirachi", "Koraidon", "Kyogre", "Kyurem-Black", "Kyurem-White", "Landorus-Incarnate", "Lunala", "Magearna", "Meloetta", "Mewtwo", "Miraidon", "Necrozma-Dawn-Wings", "Necrozma-Dusk-Mane", "Ogerpon-Hearthflame", "Palafin", "Palkia", "Palkia-Origin", "Rayquaza", "Reshiram", "Roaring Moon", "Shaymin-Sky", "Sneasler", "Spectrier", "Ursaluna-Bloodmoon", "Urshifu-Single-Strike", "Urshifu-Rapid-Strike", "Volcarona", "Zacian", "Zacian-Crowned", "Zamazenta-Crowned", "Zekrom", "Arena Trap", "Chlorophyll", "Drought", "Electric Surge", "Moody", "Sand Rush", "Serene Grace", "Shadow Tag", "Slush Rush", "Speed Boost", "Swift Swim", "Unburden", "Booster Energy", "King's Rock", "Quick Claw", "Razor Fang", "Baton Pass", "Last Respects", "Shed Tail"], "restricted": ["Assurance", "Baneful Bunker", "Bounce", "Burning Bulwark", "Copycat", "Detect", "Dig", "Dive", "Encore", "Endeavor", "Fake Out", "Fly", "Imprison", "Nasty Plot", "Phantom Force", "Protect", "Ruination", "Shadow Force", "Shell Smash", "Silk Trap", "Spiky Shield", "Sunny Day", "Super Fang", "Swords Dance", "Taunt", "Trick Room"], "onValidateSet": JSFunction.new(PSFormatsList._f_onValidateSet_54, true)},
	{"name": "[Gen 9] Nature Swap", "desc": "Pok&eacute;mon have their stats swapped around based on their nature. A Pok&eacute;mon with a Modest nature will have its Atk and Sp. Atk stats swap.", "mod": "gen9", "searchShow": false, "ruleset": ["Standard OMs", "Sleep Moves Clause"], "banlist": ["Annihilape", "Arceus", "Azumarill", "Blissey", "Calyrex-Ice", "Calyrex-Shadow", "Chansey", "Chi-Yu", "Chien-Pao", "Cloyster", "Deoxys", "Deoxys-Attack", "Deoxys-Defense", "Deoxys-Speed", "Dialga", "Dialga-Origin", "Espathra", "Eternatus", "Flutter Mane", "Giratina", "Giratina-Origin", "Gouging Fire", "Groudon", "Ho-Oh", "Hoopa-Unbound", "Iron Bundle", "Koraidon", "Kyogre", "Kyurem", "Kyurem-Black", "Kyurem-White", "Landorus-Incarnate", "Lugia", "Lunala", "Magearna", "Mewtwo", "Miraidon", "Necrozma-Dawn-Wings", "Necrozma-Dusk-Mane", "Palafin", "Palkia", "Palkia-Origin", "Rayquaza", "Regieleki", "Reshiram", "Shaymin-Sky", "Sneasler", "Solgaleo", "Terapagos", "Ursaluna", "Ursaluna-Bloodmoon", "Urshifu-Single-Strike", "Urshifu-Rapid-Strike", "Zacian", "Zacian-Crowned", "Zamazenta-Crowned", "Zekrom", "Arena Trap", "Moody", "Shadow Tag", "Baton Pass", "Last Respects", "Shed Tail"], "onSwitchIn": JSFunction.new(PSFormatsList._f_onSwitchIn_55, true), "battle": {"statModify": JSFunction.new(PSFormatsList._f_statModify_56, true)}},
	{"name": "[Gen 9] No Holds Barred!", "desc": "Pok&eacute;mon combine their Attack and Special Attack stats, as well as their Defense and Special Defense stats.", "mod": "gen9", "searchShow": false, "ruleset": ["Standard OMs", "Evasion Abilities Clause", "Evasion Items Clause", "Sleep Moves Clause"], "banlist": ["Annihilape", "Arceus", "Archaludon", "Blissey", "Calyrex-Ice", "Calyrex-Shadow", "Chansey", "Deoxys-Attack", "Deoxys-Normal", "Dialga", "Dialga-Origin", "Dondozo", "Espathra", "Eternatus", "Giratina", "Giratina-Origin", "Groudon", "Ho-Oh", "Koraidon", "Kyogre", "Kyurem-Black", "Kyurem-White", "Landorus-Incarnate", "Lugia", "Lunala", "Magearna", "Mewtwo", "Miraidon", "Necrozma-Dawn-Wings", "Necrozma-Dusk-Mane", "Ogerpon-Hearthflame", "Palafin", "Palkia", "Palkia-Origin", "Rayquaza", "Reshiram", "Shaymin-Sky", "Solgaleo", "Terapagos", "Volcarona", "Zacian", "Zacian-Crowned", "Zamazenta-Crowned", "Zekrom", "Arena Trap", "Moody", "Shadow Tag", "King's Rock", "Razor Fang", "Baton Pass", "Last Respects", "Shed Tail"], "actions": {"getDamage": JSFunction.new(PSFormatsList._f_getDamage_57, true)}},
	{"name": "[Gen 9] Partners in Crime", "desc": "Doubles-based metagame where both active ally Pok&eacute;mon share abilities and moves.", "mod": "partnersincrime", "gameType": "doubles", "searchShow": false, "ruleset": ["Standard Doubles", "Evasion Abilities Clause"], "banlist": ["Annihilape", "Arceus", "Calyrex-Ice", "Calyrex-Shadow", "Chi-Yu", "Cresselia", "Darkrai", "Deoxys-Attack", "Dialga", "Dialga-Origin", "Eternatus", "Flutter Mane", "Giratina", "Giratina-Origin", "Groudon", "Ho-Oh", "Koraidon", "Kyogre", "Kyurem-Black", "Kyurem-White", "Lugia", "Lunala", "Magearna", "Mewtwo", "Miraidon", "Necrozma-Dawn-Wings", "Necrozma-Dusk-Mane", "Oricorio", "Oricorio-Pa'u", "Oricorio-Pom-Pom", "Oricorio-Sensu", "Palkia", "Palkia-Origin", "Rayquaza", "Reshiram", "Smeargle", "Solgaleo", "Terapagos", "Urshifu", "Urshifu-Rapid-Strike", "Zacian", "Zacian-Crowned", "Zamazenta", "Zamazenta-Crowned", "Zekrom", "Contrary", "Huge Power", "Moody", "Pure Power", "Serene Grace", "Shadow Tag", "Stench", "Bright Powder", "King's Rock", "Razor Fang", "Ally Switch", "Dragon Cheer", "Last Respects", "Revival Blessing", "Swagger"], "onBegin": JSFunction.new(PSFormatsList._f_onBegin_58, true), "onBeforeSwitchIn": JSFunction.new(PSFormatsList._f_onBeforeSwitchIn_59, true), "onSwitchOut": JSFunction.new(PSFormatsList._f_onSwitchOut_60, true), "onFaint": JSFunction.new(PSFormatsList._f_onFaint_61, true)},
	{"name": "[Gen 9] Passive Aggressive", "desc": "All forms of passive damage deal type-based damage based on the primary type of the Pok&eacute;mon that inflicted the passive damage against the target Pok&eacute;mon.", "mod": "passiveaggressive", "searchShow": false, "ruleset": ["Standard OMs", "Sleep Moves Clause", "Evasion Items Clause", "Terastal Clause"], "banlist": ["Annihilape", "Arceus", "Baxcalibur", "Calyrex-Ice", "Calyrex-Shadow", "Chi-Yu", "Chien-Pao", "Deoxys-Attack", "Deoxys-Normal", "Dialga", "Dialga-Origin", "Eternatus", "Flutter Mane", "Gholdengo", "Giratina", "Giratina-Origin", "Gouging Fire", "Groudon", "Ho-Oh", "Iron Bundle", "Koraidon", "Kyogre", "Kyurem", "Kyurem-Black", "Kyurem-White", "Landorus-Incarnate", "Lugia", "Lunala", "Magearna", "Mewtwo", "Miraidon", "Necrozma-Dawn-Wings", "Necrozma-Dusk-Mane", "Ogerpon-Hearthflame", "Palafin", "Palkia", "Palkia-Origin", "Raging Bolt", "Rayquaza", "Reshiram", "Shaymin-Sky", "Sneasler", "Solgaleo", "Spectrier", "Ursaluna-Bloodmoon", "Zacian", "Zacian-Crowned", "Zamazenta-Crowned", "Zekrom", "Arena Trap", "Moody", "Shadow Tag", "Speed Boost", "Heat Rock", "King's Rock", "Razor Fang", "Quick Claw", "Baton Pass", "Last Respects", "Shed Tail"]},
	{"name": "[Gen 9] Pokebilities", "desc": "Pok&eacute;mon have all of their released abilities simultaneously.", "mod": "pokebilities", "searchShow": false, "ruleset": ["Standard OMs", "Sleep Moves Clause"], "banlist": ["Arceus", "Annihilape", "Archaludon", "Basculegion", "Basculegion-F", "Baxcalibur", "Braviary-Hisui", "Calyrex-Ice", "Calyrex-Shadow", "Chi-Yu", "Chien-Pao", "Conkeldurr", "Deoxys-Normal", "Deoxys-Attack", "Dialga", "Dialga-Origin", "Espathra", "Eternatus", "Excadrill", "Flutter Mane", "Giratina", "Giratina-Origin", "Gouging Fire", "Groudon", "Ho-Oh", "Iron Bundle", "Kingambit", "Koraidon", "Kyogre", "Kyurem-Black", "Kyurem-White", "Landorus-Incarnate", "Lugia", "Lunala", "Magearna", "Miraidon", "Mewtwo", "Necrozma-Dusk-Mane", "Necrozma-Dawn-Wings", "Ogerpon-Hearthflame", "Palafin", "Palkia", "Palkia-Origin", "Porygon-Z", "Rayquaza", "Regieleki", "Reshiram", "Roaring Moon", "Shaymin-Sky", "Sneasler", "Solgaleo", "Spectrier", "Terapagos", "Ursaluna-Bloodmoon", "Urshifu-Single-Strike", "Urshifu-Rapid-Strike", "Volcarona", "Zacian", "Zacian-Crowned", "Zamazenta-Crowned", "Zekrom", "Arena Trap", "Moody", "Shadow Tag", "Bright Powder", "Damp Rock", "Icy Rock", "King's Rock", "Razor Fang", "Smooth Rock", "Baton Pass", "Shed Tail", "Last Respects"], "onValidateSet": JSFunction.new(PSFormatsList._f_onValidateSet_62, true), "onBegin": JSFunction.new(PSFormatsList._f_onBegin_63, true), "onBeforeSwitchIn": JSFunction.new(PSFormatsList._f_onBeforeSwitchIn_64, true), "onSwitchOut": JSFunction.new(PSFormatsList._f_onSwitchOut_65, true), "onFaint": JSFunction.new(PSFormatsList._f_onFaint_66, true), "onAfterMega": JSFunction.new(PSFormatsList._f_onAfterMega_67, true)},
	{"name": "[Gen 9] Pokemoves", "desc": "Put a Pok&eacute;mon's name in a moveslot to turn them into a move. The move has 8 PP, 100% accuracy, and a category and Base Power matching their highest attacking stat. Use /pokemove for more info.", "mod": "pokemoves", "searchShow": false, "ruleset": ["Standard OMs", "Sleep Moves Clause", "Terastal Clause", "Evasion Abilities Clause", "Evasion Items Clause", "Allowed Pokemoves = 1", "Unique Pokemoves = 1"], "banlist": ["Arceus", "Annihilape", "Calyrex-Ice", "Calyrex-Shadow", "Chi-Yu", "Chien-Pao", "Darkrai", "Deoxys-Normal", "Deoxys-Attack", "Dialga", "Dialga-Origin", "Dragapult", "Espathra", "Eternatus", "Flutter Mane", "Giratina", "Giratina-Origin", "Groudon", "Hoopa-Unbound", "Ho-Oh", "Iron Bundle", "Koraidon", "Kyogre", "Kyurem-Black", "Kyurem-White", "Lugia", "Lunala", "Magearna", "Mewtwo", "Miraidon", "Necrozma-Dawn-Wings", "Necrozma-Dusk-Mane", "Palafin", "Palkia", "Palkia-Origin", "Rayquaza", "Reshiram", "Regieleki", "Shaymin-Sky", "Solgaleo", "Spectrier", "Urshifu", "Urshifu-Rapid-Strike", "Zacian", "Zacian-Crowned", "Zamazenta-Crowned", "Zekrom", "Arena Trap", "Moody", "Shadow Tag", "Damp Rock", "King's Rock", "Razor Fang", "Baton Pass", "Last Respects", "Shed Tail"], "restricted": ["Araquanid", "Baxcalibur", "Beartic", "Cacnea", "Cacturne", "Chandelure", "Conkeldurr", "Crabominable", "Cubchoo", "Dewpider", "Diglett", "Diglett-Alola", "Dragonite", "Dugtrio", "Dugtrio-Alola", "Enamorus", "Enamorus-Therian", "Excadrill", "Froslass", "Gabite", "Garchomp", "Gholdengo", "Gible", "Glaceon", "Glastrier", "Great Tusk", "Grimer-Base", "Hatterene", "Haxorus", "Hoopa-Confined", "Iron Hands", "Iron Moth", "Iron Thorns", "Kingambit", "Landorus-Therian", "Medicham", "Meditite", "Metagross", "Muk-Base", "Ninetales-Alola", "Polteageist", "Porygon-Z", "Raging Bolt", "Rampardos", "Regigigas", "Rhyperior", "Roaring Moon", "Salamence", "Sandshrew", "Sandshrew-Alola", "Sandslash", "Sandslash-Alola", "Skuntank", "Slaking", "Slither Wing", "Stunky", "Thundurus-Therian", "Tyranitar", "Ursaluna", "Ursaluna-Bloodmoon", "Vikavolt", "Volcarona", "Vulpix-Alola", "Yanma", "Yanmega"], "validateSet": JSFunction.new(PSFormatsList._f_validateSet_68, true), "onBegin": JSFunction.new(PSFormatsList._f_onBegin_69, true), "onSwitchIn": JSFunction.new(PSFormatsList._f_onSwitchIn_70, true), "onModifyMovePriority": 999, "onModifyMove": JSFunction.new(PSFormatsList._f_onModifyMove_71, true)},
	{"name": "[Gen 9] Pure Hackmons", "desc": "Anything directly hackable onto a set (EVs, IVs, forme, ability, item, and move) and is usable in local battles is allowed.", "mod": "gen9", "searchShow": false, "ruleset": ["Team Preview", "HP Percentage Mod", "Cancel Mod", "Hackmons Forme Legality", "Species Reveal Clause", "Endless Battle Clause"]},
	{"name": "[Gen 9] Relay Race", "desc": "The effects of the move Baton Pass are triggered upon manually withdrawing a Pok&eacute;mon from battle.", "mod": "gen9", "searchShow": false, "ruleset": ["Standard OMs", "Sleep Moves Clause", "Terastal Clause"], "banlist": ["Annihilape", "Arceus", "Archaludon", "Baxcalibur", "Calyrex-Ice", "Calyrex-Shadow", "Chien-Pao", "Chi-Yu", "Deoxys-Attack", "Deoxys-Normal", "Dialga", "Dialga-Origin", "Enamorus-Incarnate", "Eternatus", "Flutter Mane", "Giratina", "Giratina-Origin", "Gouging Fire", "Groudon", "Ho-Oh", "Iron Bundle", "Koraidon", "Kyogre", "Kyurem-Black", "Kyurem-White", "Landorus-Incarnate", "Lugia", "Lunala", "Magearna", "Mewtwo", "Miraidon", "Necrozma-Dawn-Wings", "Necrozma-Dusk-Mane", "Ogerpon-Hearthflame", "Ogerpon-Wellspring", "Palafin", "Palkia", "Palkia-Origin", "Rayquaza", "Reshiram", "Shaymin-Sky", "Sneasler", "Solgaleo", "Skeledirge", "Spectrier", "Ursaluna-Bloodmoon", "Urshifu", "Urshifu-Rapid-Strike", "Zacian", "Zacian-Crowned", "Zamazenta-Crowned", "Zekrom", "Arena Trap", "Moody", "Sand Veil", "Shadow Tag", "Snow Cloak", "Speed Boost", "Bright Powder", "King's Rock", "Razor Fang", "Clangorous Soul", "Last Respects", "Mud-Slap", "Muddy Water", "Night Daze", "No Retreat", "Perish Song", "Sand Attack", "Shell Smash", "Smokescreen", "Quiver Dance", "Victory Dance"], "actions": {"switchIn": JSFunction.new(PSFormatsList._f_switchIn_72, true)}},
	{"name": "[Gen 9] Revelationmons", "desc": "The moves in the first slot(s) of a Pok&eacute;mon's set have their types changed to match the Pok&eacute;mon's type(s).", "mod": "gen9", "searchShow": false, "ruleset": ["Standard OMs", "Sleep Clause Mod", "Revelationmons Mod", "Terastal Clause"], "banlist": ["Arcanine-Hisui", "Arceus", "Archaludon", "Barraskewda", "Basculegion-M", "Baxcalibur", "Calyrex-Ice", "Calyrex-Shadow", "Chi-Yu", "Chien-Pao", "Darkrai", "Deoxys-Normal", "Deoxys-Attack", "Dialga", "Dialga-Origin", "Dragapult", "Dragonite", "Enamorus-Incarnate", "Espathra", "Eternatus", "Flutter Mane", "Giratina", "Giratina-Origin", "Gliscor", "Gouging Fire", "Groudon", "Ho-Oh", "Iron Bundle", "Kommo-o", "Koraidon", "Kyogre", "Kyurem", "Kyurem-Black", "Kyurem-White", "Landorus-Incarnate", "Lugia", "Lunala", "Magearna", "Mewtwo", "Miraidon", "Necrozma-Dawn-Wings", "Necrozma-Dusk-Mane", "Noivern", "Ogerpon-Hearthflame", "Palafin", "Palkia", "Palkia-Origin", "Polteageist", "Rayquaza", "Reshiram", "Roaring Moon", "Shaymin-Sky", "Solgaleo", "Spectrier", "Ursaluna-Bloodmoon", "Urshifu", "Urshifu-Single-Strike", "Zacian", "Zacian-Crowned", "Zekrom", "Arena Trap", "Moody", "Shadow Tag", "King's Rock", "Razor Fang", "Baton Pass", "Last Respects", "Shed Tail"], "restricted": ["U-turn", "Volt Switch"]},
	{"name": "[Gen 9] Sharing is Caring", "desc": "All Pok&eacute;mon on a team share their items.", "mod": "sharingiscaring", "searchShow": false, "ruleset": ["Standard OMs", "Evasion Items Clause", "Sleep Moves Clause", "Terastal Clause"], "banlist": ["Arceus", "Calyrex-Ice", "Calyrex-Shadow", "Chi-Yu", "Chien-Pao", "Darkrai", "Deoxys-Normal", "Deoxys-Attack", "Dialga", "Dialga-Origin", "Espathra", "Eternatus", "Flutter Mane", "Giratina", "Giratina-Origin", "Groudon", "Ho-Oh", "Iron Bundle", "Koraidon", "Kyogre", "Kyurem-Black", "Kyurem-White", "Landorus-Incarnate", "Lugia", "Lunala", "Magearna", "Mewtwo", "Miraidon", "Necrozma-Dawn-Wings", "Necrozma-Dusk-Mane", "Palafin", "Palkia", "Palkia-Origin", "Rayquaza", "Regieleki", "Reshiram", "Shaymin-Sky", "Solgaleo", "Spectrier", "Terapagos", "Urshifu-Single-Strike", "Zacian", "Zacian-Crowned", "Zamazenta", "Zamazenta-Crowned", "Zekrom", "Arena Trap", "Moody", "Scope Lens", "Shadow Tag", "Choice Band", "Choice Scarf", "Choice Specs", "Focus Band", "Focus Sash", "King's Rock", "Quick Claw", "Razor Fang", "Baton Pass", "Last Respects", "Revival Blessing", "Shed Tail"], "onValidateRule": JSFunction.new(PSFormatsList._f_onValidateRule_73, true), "getSharedItems": JSFunction.new(PSFormatsList._f_getSharedItems_74, true), "onBeforeSwitchIn": JSFunction.new(PSFormatsList._f_onBeforeSwitchIn_75, true)},
	{"name": "[Gen 9] Sketchmons", "desc": "Pok&eacute;mon can learn one of any move they don't normally learn.", "mod": "gen9", "searchShow": false, "ruleset": ["Standard OMs", "Evasion Abilities Clause", "Evasion Items Clause", "Terastal Clause", "Sleep Moves Clause", "Sketchmons Move Legality"], "banlist": ["Annihilape", "Arceus", "Basculegion-M", "Baxcalibur", "Calyrex-Ice", "Calyrex-Shadow", "Chien-Pao", "Chi-Yu", "Deoxys-Attack", "Deoxys-Normal", "Dialga", "Dialga-Origin", "Dragapult", "Dragonite", "Enamorus-Incarnate", "Espathra", "Eternatus", "Flutter Mane", "Giratina", "Giratina-Origin", "Gouging Fire", "Groudon", "Ho-Oh", "Iron Bundle", "Komala", "Koraidon", "Kyogre", "Kyurem", "Kyurem-Black", "Kyurem-White", "Landorus-Incarnate", "Lugia", "Lunala", "Magearna", "Mewtwo", "Miraidon", "Necrozma-Dawn-Wings", "Necrozma-Dusk-Mane", "Ogerpon-Hearthflame", "Ogerpon-Wellspring", "Palafin", "Palkia", "Palkia-Origin", "Raging Bolt", "Rayquaza", "Regieleki", "Reshiram", "Roaring Moon", "Serperior", "Shaymin-Sky", "Sneasler", "Solgaleo", "Spectrier", "Ursaluna-Bloodmoon", "Urshifu-Single-Strike", "Urshifu-Rapid-Strike", "Volcarona", "Zacian", "Zacian-Crowned", "Zamazenta-Crowned", "Zekrom", "Arena Trap", "Magnet Pull", "Moody", "Shadow Tag", "Damp Rock", "King's Rock", "Light Clay", "Razor Fang", "Baton Pass", "Last Respects", "Shed Tail"], "restricted": ["Belly Drum", "Boomburst", "Burning Bulwark", "Ceaseless Edge", "Clangorous Soul", "Dire Claw", "Dragon Energy", "Extreme Speed", "Eruption", "Final Gambit", "Gigaton Hammer", "Fillet Away", "Lumina Crash", "No Retreat", "Quiver Dance", "Rage Fist", "Revival Blessing", "Shell Smash", "Shift Gear", "Tail Glow", "Transform", "Triple Arrows", "V-create", "Victory Dance", "Water Spout", "Wicked Blow"]},
	{"name": "[Gen 9] Tera Donation", "desc": "The first Pok&eacute;mon sent out immediately terastallizes. The other Pok&eacute;mon in the party inherit that Tera Type as an additional type.", "mod": "gen9", "searchShow": false, "ruleset": ["Standard OMs", "Sleep Moves Clause", "Tera Type Preview"], "banlist": ["Annihilape", "Arceus", "Calyrex-Ice", "Calyrex-Shadow", "Chi-Yu", "Chien-Pao", "Darkrai", "Deoxys-Normal", "Deoxys-Attack", "Deoxys-Speed", "Dialga", "Dialga-Origin", "Espathra", "Eternatus", "Giratina", "Giratina-Origin", "Groudon", "Flutter Mane", "Ho-Oh", "Hoopa-Unbound", "Iron Bundle", "Koraidon", "Kyogre", "Kyurem", "Kyurem-Black", "Kyurem-White", "Landorus-Incarnate", "Lugia", "Lunala", "Magearna", "Mewtwo", "Miraidon", "Necrozma-Dawn-Wings", "Necrozma-Dusk-Mane", "Palafin", "Palkia", "Palkia-Origin", "Rayquaza", "Regieleki", "Reshiram", "Shaymin-Sky", "Solgaleo", "Spectrier", "Terapagos", "Urshifu", "Urshifu-Rapid-Strike", "Volcarona", "Zacian", "Zacian-Crowned", "Zamazenta-Crowned", "Zekrom", "Arena Trap", "Moody", "Shadow Tag", "Booster Energy", "Heat Rock", "King's Rock", "Razor Fang", "Baton Pass", "Last Respects", "Shed Tail"], "onValidateRule": JSFunction.new(PSFormatsList._f_onValidateRule_76, true), "onSwitchIn": JSFunction.new(PSFormatsList._f_onSwitchIn_77, true), "onModifyMove": JSFunction.new(PSFormatsList._f_onModifyMove_78, true), "onModifyType": JSFunction.new(PSFormatsList._f_onModifyType_79, true), "onPrepareHit": JSFunction.new(PSFormatsList._f_onPrepareHit_80, true), "actions": {"modifyDamage": JSFunction.new(PSFormatsList._f_modifyDamage_81, true)}, "pokemon": {"getTypes": JSFunction.new(PSFormatsList._f_getTypes_82, true), "runEffectiveness": JSFunction.new(PSFormatsList._f_runEffectiveness_83, true)}},
	{"name": "[Gen 9] Tera Override", "desc": "Any moves/items/abilities with mechanics relating to a specific type get that type replaced with the user's Tera type.", "mod": "teraoverride", "searchShow": false, "ruleset": ["Standard OMs", "Evasion Abilities Clause", "Evasion Items Clause", "Tera Type Preview"], "banlist": ["Annihilape", "Arceus", "Archaludon", "Baxcalibur", "Calyrex-Ice", "Calyrex-Shadow", "Chi-Yu", "Chien-Pao", "Deoxys-Attack", "Deoxys-Normal", "Dialga", "Dialga-Origin", "Espathra", "Eternatus", "Flutter Mane", "Giratina", "Giratina-Origin", "Groudon", "Hawlucha", "Ho-Oh", "Iron Bundle", "Koraidon", "Kyogre", "Kyurem-Black", "Kyurem-White", "Landorus-Incarnate", "Lugia", "Lunala", "Magearna", "Mewtwo", "Miraidon", "Necrozma-Dawn-Wings", "Necrozma-Dusk-Mane", "Ninetales-Alola", "Ogerpon-Hearthflame", "Palafin", "Palkia", "Palkia-Origin", "Rayquaza", "Regieleki", "Reshiram", "Roaring Moon", "Shaymin-Sky", "Sneasler", "Solgaleo", "Spectrier", "Terapagos", "Ursaluna-Bloodmoon", "Urshifu", "Urshifu-Rapid-Strike", "Volcarona", "Zacian", "Zacian-Crowned", "Zamazenta-Crowned", "Zekrom", "Arena Trap", "Magnet Pull", "Moody", "Shadow Tag", "Focus Band", "King's Rock", "Razor Fang", "Quick Claw", "Baton Pass", "Last Respects", "Shed Tail", "Weather Ball"], "onSwitchIn": JSFunction.new(PSFormatsList._f_onSwitchIn_84, true)},
	{"name": "[Gen 9] The Card Game", "desc": "The type chart is simplified based off of the Pok&eacute;mon Trading Card Game.", "mod": "thecardgame", "searchShow": false, "ruleset": ["Standard OMs", "Sleep Moves Clause", "Evasion Abilities Clause", "Evasion Items Clause", "Terastal Clause"], "banlist": ["Annihilape", "Arceus", "Baxcalibur", "Calyrex-Ice", "Calyrex-Shadow", "Chi-Yu", "Chien-Pao", "Deoxys-Normal", "Deoxys-Attack", "Dialga", "Dialga-Origin", "Dragapult", "Dragonite", "Dudunsparce", "Eternatus", "Garchomp", "Giratina", "Giratina-Origin", "Gouging Fire", "Groudon", "Haxorus", "Ho-Oh", "Hydreigon", "Iron Valiant", "Kommo-o", "Koraidon", "Kyogre", "Kyurem", "Kyurem-Black", "Kyurem-White", "Landorus-Incarnate", "Latias", "Latios", "Lugia", "Lunala", "Mewtwo", "Miraidon", "Necrozma-Dawn-Wings", "Necrozma-Dusk-Mane", "Noivern", "Ogerpon-Hearthflame", "Palafin", "Palkia", "Palkia-Origin", "Raging Bolt", "Rayquaza", "Regidrago", "Regieleki", "Reshiram", "Roaring Moon", "Salamence", "Shaymin-Sky", "Solgaleo", "Ursaluna", "Ursaluna-Bloodmoon", "Urshifu-Single-Strike", "Walking Wake", "Zacian", "Zacian-Crowned", "Zekrom", "Arena Trap", "Moody", "Shadow Tag", "Baton Pass", "Last Respects", "Shed Tail"], "onBegin": JSFunction.new(PSFormatsList._f_onBegin_85, true), "onSwitchIn": JSFunction.new(PSFormatsList._f_onSwitchIn_86, true), "onAfterMega": JSFunction.new(PSFormatsList._f_onAfterMega_87, true)},
	{"name": "[Gen 9] The Loser's Game", "desc": "The first player to lose all of their Pok&eacute;mon wins.", "mod": "gen9", "searchShow": false, "ruleset": ["Standard OMs", "Sleep Clause Mod", "!OHKO Clause", "Picked Team Size = 6", "Adjust Level = 100"], "banlist": ["Infiltrator", "Choice Scarf", "Explosion", "Final Gambit", "Healing Wish", "Lunar Dance", "Magic Room", "Memento", "Misty Explosion", "Self-Destruct"], "onValidateTeam": JSFunction.new(PSFormatsList._f_onValidateTeam_88, true), "battle": {"tiebreak": JSFunction.new(PSFormatsList._f_tiebreak_89, true), "checkWin": JSFunction.new(PSFormatsList._f_checkWin_90, true)}},
	{"name": "[Gen 9] Tier Shift", "desc": "Pok&eacute;mon below OU get their stats, excluding HP, boosted. UU/RUBL get +15, RU/NUBL get +20, NU/PUBL get +25, and PU or lower get +30.", "mod": "gen9", "searchShow": false, "ruleset": ["Standard OMs", "Sleep Moves Clause", "Terastal Clause", "Evasion Clause", "Tier Shift Mod"], "banlist": ["Arceus", "Calyrex-Shadow", "Koraidon", "Kyogre", "Medicham", "Miraidon", "Necrozma-Dusk-Mane", "Zacian-Crowned", "Drizzle", "Moody", "Arena Trap", "Shadow Tag", "Baton Pass", "Last Respects", "Shed Tail", "Heat Rock", "King's Rock", "Light Clay", "Razor Fang"], "unbanlist": ["Arceus-Bug", "Arceus-Grass", "Arceus-Ice"]},
	{"name": "[Gen 9] Trademarked", "desc": "Sacrifice your Pok&eacute;mon's ability for a status move that activates on switch-in.", "mod": "trademarked", "searchShow": false, "ruleset": ["Standard OMs", "Sleep Moves Clause"], "banlist": ["Annihilape", "Arceus", "Calyrex-Ice", "Calyrex-Shadow", "Decidueye-Base", "Deoxys-Attack", "Deoxys-Base", "Dialga", "Dialga-Origin", "Eternatus", "Flutter Mane", "Giratina", "Giratina-Origin", "Groudon", "Ho-Oh", "Hoopa-Unbound", "Keldeo", "Koraidon", "Kyogre", "Kyurem-Black", "Kyurem-White", "Lugia", "Lunala", "Magearna", "Mew", "Mewtwo", "Miraidon", "Necrozma-Dawn-Wings", "Necrozma-Dusk-Mane", "Ogerpon-Hearthflame", "Palkia", "Palkia-Origin", "Raging Bolt", "Rayquaza", "Reshiram", "Shaymin-Sky", "Slaking", "Smeargle", "Sneasler", "Solgaleo", "Spectrier", "Urshifu-Base", "Urshifu-Rapid-Strike", "Volcarona", "Weavile", "Zacian-Hero", "Zamazenta", "Zekrom", "Arena Trap", "Moody", "Shadow Tag", "Light Clay", "Baton Pass", "Last Respects", "Revival Blessing", "Shed Tail"], "restricted": ["Agility", "Baneful Bunker", "Belly Drum", "Block", "Burning Bulwark", "Chilly Reception", "Confuse Ray", "Copycat", "Dragon Dance", "Detect", "Destiny Bond", "Endure", "Encore", "Fairy Lock", "Flatter", "Focus Energy", "Glare", "Heal Bell", "Instruct", "Mean Look", "move:Metronome", "Nasty Plot", "Parting Shot", "Poison Gas", "Poison Powder", "Protect", "Roar", "Silk Trap", "Spikes", "Spiky Shield", "Sleep Talk", "Shell Smash", "Stun Spore", "Substitute", "Supersonic", "Swagger", "Sweet Kiss", "Switcheroo", "Swords Dance", "Tail Glow", "Tailwind", "Taunt", "Teeter Dance", "Teleport", "Thunder Wave", "Toxic", "Toxic Thread", "Trick", "Trick Room", "Will-O-Wisp", "Wish", "Whirlwind"], "onValidateTeam": JSFunction.new(PSFormatsList._f_onValidateTeam_91, true), "validateSet": JSFunction.new(PSFormatsList._f_validateSet_92, true)},
	{"name": "[Gen 9] Triples", "mod": "gen9", "gameType": "triples", "searchShow": false, "ruleset": ["Standard Doubles", "Evasion Abilities Clause"], "banlist": ["Annihilape", "Arceus", "Calyrex-Ice", "Calyrex-Shadow", "Darkrai", "Dialga", "Dialga-Origin", "Eternatus", "Flutter Mane", "Giratina", "Giratina-Origin", "Groudon", "Ho-Oh", "Indeedee-M", "Indeedee-F", "Koraidon", "Kyogre", "Kyurem-Black", "Kyurem-White", "Lugia", "Lunala", "Magearna", "Mewtwo", "Miraidon", "Necrozma-Dawn-Wings", "Necrozma-Dusk-Mane", "Palkia", "Palkia-Origin", "Rayquaza", "Reshiram", "Solgaleo", "Terapagos", "Urshifu", "Urshifu-Rapid-Strike", "Zacian", "Zacian-Crowned", "Zamazenta", "Zamazenta-Crowned", "Zekrom", "Moody", "Shadow Tag", "Bright Powder", "King's Rock", "Razor Fang"]},
	{"name": "[Gen 9] Type Split", "desc": "The Physical/Special split is reverted; All non-Status moves are Physical or Special depending on their type, no exceptions.", "mod": "gen9", "searchShow": false, "ruleset": ["Standard OMs", "Sleep Moves Clause", "Evasion Abilities Clause"], "banlist": ["Annihilape", "Arceus", "Archaludon", "Calyrex-Shadow", "Chi-Yu", "Darkrai", "Deoxys-Normal", "Deoxys-Attack", "Dialga", "Dialga-Origin", "Espathra", "Eternatus", "Flutter Mane", "Giratina", "Giratina-Origin", "Groudon", "Ho-Oh", "Iron Bundle", "Koraidon", "Kyogre", "Kyurem-White", "Landorus-Incarnate", "Lugia", "Lunala", "Magearna", "Mewtwo", "Miraidon", "Necrozma-Dawn-Wings", "Necrozma-Dusk-Mane", "Palkia", "Palkia-Origin", "Rayquaza", "Regieleki", "Reshiram", "Shaymin-Sky", "Sneasler", "Solgaleo", "Terapagos", "Volcarona", "Zacian-Crowned", "Zamazenta-Crowned", "Arena Trap", "Moody", "Shadow Tag", "Bright Powder", "Damp Rock", "King's Rock", "Razor Fang", "Baton Pass", "Last Respects", "Shed Tail"], "onModifyMovePriority": -1000, "onModifyMove": JSFunction.new(PSFormatsList._f_onModifyMove_93, true)},
	{"name": "[Gen 9] VoltTurn Mayhem", "desc": "Every move that targets a foe causes the user to switch out after use.", "mod": "gen9", "searchShow": false, "ruleset": ["Standard OMs", "Sleep Moves Clause", "VoltTurn Mayhem Mod"], "banlist": ["Arceus", "Chi-Yu", "Chien-Pao", "Calyrex-Ice", "Calyrex-Shadow", "Darkrai", "Deoxys-Attack", "Deoxys-Normal", "Deoxys-Speed", "Dialga", "Dialga-Origin", "Dragonite", "Eternatus", "Flutter Mane", "Giratina", "Giratina-Origin", "Gouging Fire", "Groudon", "Ho-Oh", "Iron Bundle", "Koraidon", "Kyogre", "Kyurem-Black", "Kyurem-White", "Lunala", "Magearna", "Mewtwo", "Miraidon", "Necrozma-Dawn-Wings", "Necrozma-Dusk-Mane", "Palafin", "Palkia", "Palkia-Origin", "Raging Bolt", "Rayquaza", "Regieleki", "Reshiram", "Shaymin-Sky", "Solgaleo", "Terapagos", "Urshifu-Single-Strike", "Zacian", "Zacian-Crowned", "Zekrom", "King's Rock", "Razor Fang", "Fake Out", "Last Respects", "Revival Blessing"]},
	{"name": "[Gen 7] Pure Hackmons", "desc": "Anything that can be hacked in-game and is usable in local battles is allowed.", "mod": "gen7", "searchShow": false, "ruleset": ["-Nonexistent", "Team Preview", "HP Percentage Mod", "Cancel Mod", "Endless Battle Clause"]},
	{"section": "Temporary Tour Metas"},
	{"name": "[Gen 9] AAA Doubles", "desc": "Almost Any Ability, but in a Doubles format.", "mod": "gen9", "searchShow": false, "gameType": "doubles", "ruleset": ["Standard OMs", "Sleep Moves Clause", "!Obtainable Abilities", "Ability Clause = 2"], "banlist": ["Annihilape", "Arceus", "Basculegion-M", "Calyrex-Ice", "Calyrex-Shadow", "Dragonite", "Deoxys-Attack", "Dialga", "Dialga-Origin", "Eternatus", "Flutter Mane", "Gholdengo", "Giratina", "Giratina-Origin", "Groudon", "Ho-Oh", "Kyurem-Black", "Kyurem-White", "Koraidon", "Kyogre", "Lugia", "Lunala", "Mewtwo", "Miraidon", "Necrozma-Dawn-Wings", "Necrozma-Dusk-Mane", "Palkia", "Palkia-Origin", "Rayquaza", "Raging Bolt", "Regigigas", "Reshiram", "Solgaleo", "Slaking", "Terapagos", "Zacian", "Zacian-Crowned", "Zamazenta", "Zamazenta-Crowned", "Zekrom", "Anger Point", "Arena Trap", "Comatose", "Commander", "Contrary", "Costar", "Dancer", "Fur Coat", "Gorilla Tactics", "Huge Power", "Ice Scales", "Illusion", "Imposter", "Innards Out", "Orichalcum Pulse", "Moody", "Neutralizing Gas", "Parental Bond", "Prankster", "Pure Power", "Serene Grace", "Shadow Tag", "Simple", "Soul-Heart", "Speed Boost", "Stamina", "Steam Engine", "Water Bubble", "Wonder Guard", "King's Rock", "Razor Fang", "Beat Up"]},
	{"name": "[Gen 9] AAA Draft", "desc": "Almost Any Ability, but Draft League format.", "mod": "gen9", "searchShow": false, "ruleset": ["[Gen 9] Almost Any Ability", "Evasion Abilities Clause", "Evasion Items Clause"], "banlist": ["Deoxys-Speed", "Roaring Moon", "Zamazenta-Hero", "Quick Claw", "Revival Blessing"], "unbanlist": ["Volcarona"]},
	{"name": "[Gen 9] AAA Ubers", "desc": "Almost Any Ability, but higher power level.", "mod": "gen9", "searchShow": false, "ruleset": ["Standard OMs", "Sleep Moves Clause", "!Obtainable Abilities", "Terastal Clause"], "banlist": ["Calyrex-Shadow", "Miraidon", "Slaking", "Arena Trap", "Comatose", "Contrary", "Good as Gold", "Gorilla Tactics", "Huge Power", "Illusion", "Imposter", "Innards Out", "Magnet Pull", "Moody", "Neutralizing Gas", "Parental Bond", "Pure Power", "Shadow Tag", "Simple", "Stakeout", "Speed Boost", "Toxic Debris", "Water Bubble", "Wonder Guard", "Baton Pass"]},
	{"name": "[Gen 9] AAA UU", "desc": "Almost Any Ability, with Pok&eacute;mon above B- in the Viability Rankings banned.", "mod": "gen9", "searchShow": false, "ruleset": ["[Gen 9] Almost Any Ability"], "banlist": ["Archaludon", "Brambleghast", "Chien-Pao", "Cinderace", "Cobalion", "Corviknight", "Deoxys-Speed", "Garchomp", "Gholdengo", "Gliscor", "Great Tusk", "Hydreigon", "Iron Boulder", "Iron Crown", "Iron Hands", "Iron Moth", "Iron Treads", "Kingambit", "Landorus", "Landorus-Therian", "Latios", "Mamoswine", "Manaphy", "Meowscarada", "Moltres-Base", "Ogerpon-Cornerstone", "Ogerpon-Hearthflame", "Ogerpon-Wellspring", "Pecharunt", "Polteageist", "Primarina", "Roaring Moon", "Scream Tail", "Sinistcha", "Skarmory", "Slither Wing", "Swampert", "Ting-Lu", "Ursaluna-Bloodmoon", "Zamazenta", "Zamazenta-Crowned", "Zapdos", "Zapdos-Galar", "Zarude", "Light Clay"]},
	{"name": "[Gen 8] Almost Any Ability", "desc": "Gen 8 Almost Any Ability.", "mod": "gen8", "searchShow": false, "ruleset": ["Standard OMs", "Sleep Moves Clause", "!Obtainable Abilities", "Ability Clause = 2"], "banlist": ["Archeops", "Blacephalon", "Buzzwole", "Calyrex-Ice", "Calyrex-Shadow", "Dialga", "Dracovish", "Dragapult", "Dragonite", "Eternatus", "Genesect", "Gengar", "Giratina", "Giratina-Origin", "Groudon", "Ho-Oh", "Kartana", "Keldeo", "Kyogre", "Kyurem", "Kyurem-Black", "Kyurem-White", "Lugia", "Lunala", "Magearna", "Marshadow", "Melmetal", "Mewtwo", "Naganadel", "Necrozma-Dawn-Wings", "Necrozma-Dusk-Mane", "Noivern", "Palkia", "Pheromosa", "Rayquaza", "Regigigas", "Reshiram", "Shedinja", "Solgaleo", "Spectrier", "Urshifu", "Urshifu-Rapid-Strike", "Victini", "Weavile", "Xerneas", "Yveltal", "Zacian", "Zacian-Crowned", "Zamazenta-Hero", "Zekrom", "Zeraora", "Zygarde-50%", "Arena Trap", "Comatose", "Contrary", "Fluffy", "Fur Coat", "Gorilla Tactics", "Huge Power", "Ice Scales", "Illusion", "Imposter", "Innards Out", "Intrepid Sword", "Libero", "Magic Bounce", "Magnet Pull", "Moody", "Neutralizing Gas", "Parental Bond", "Poison Heal", "Protean", "Pure Power", "Shadow Tag", "Simple", "Speed Boost", "Stakeout", "Unburden", "Water Bubble", "Wonder Guard", "King's Rock", "Baton Pass", "Electrify"]},
	{"name": "[Gen 8] Balanced Hackmons", "desc": "Anything directly hackable onto a set (EVs, IVs, forme, ability, item, and move) and is usable in local battles is allowed.", "mod": "gen8", "searchShow": false, "ruleset": ["-Nonexistent", "OHKO Clause", "Evasion Moves Clause", "Forme Clause", "Team Preview", "HP Percentage Mod", "Cancel Mod", "Dynamax Clause", "Sleep Moves Clause", "Endless Battle Clause"], "banlist": ["Calyrex-Shadow", "Cramorant-Gorging", "Darmanitan-Galar-Zen", "Eternatus-Eternamax", "Shedinja", "Zacian-Crowned", "Arena Trap", "Contrary", "Gorilla Tactics", "Huge Power", "Illusion", "Innards Out", "Intrepid Sword", "Libero", "Magnet Pull", "Moody", "Neutralizing Gas", "Parental Bond", "Protean", "Pure Power", "Shadow Tag", "Stakeout", "Water Bubble", "Wonder Guard", "Rusted Sword", "Baton Pass", "Belly Drum", "Bolt Beak", "Court Change", "Double Iron Bash", "Octolock", "Shell Smash", "Transform", "Comatose + Sleep Talk"], "unbanlist": ["Acupressure"]},
	{"name": "[Gen 7] Balanced Hackmons", "desc": "Anything directly hackable onto a set (EVs, IVs, forme, ability, item, and move) and is usable in local battles is allowed.", "mod": "gen7", "searchShow": false, "ruleset": ["-Nonexistent", "Ability Clause = 2", "CFZ Clause", "OHKO Clause", "Evasion Moves Clause", "Forme Clause", "Team Preview", "HP Percentage Mod", "Cancel Mod", "Sleep Moves Clause", "Endless Battle Clause"], "banlist": ["Groudon-Primal", "Rayquaza-Mega", "Arena Trap", "Contrary", "Huge Power", "Illusion", "Innards Out", "Magnet Pull", "Moody", "Parental Bond", "Protean", "Psychic Surge", "Pure Power", "Shadow Tag", "Stakeout", "Water Bubble", "Wonder Guard", "Gengarite", "Baton Pass", "Belly Drum", "Chatter", "Electrify", "Shell Smash", "Comatose + Sleep Talk"], "unbanlist": ["Acupressure"]},
	{"name": "[Gen 9] Chimera 1v1 Random Battle (Bo5)", "desc": "Randomized teams of 24 Pok&eacute;mon with sets that are generated to be competitively viable. Merges a chosen team of 6 into a single Pokémon depending on the order chosen at team preview: It gains the typing of the first, item of the second, ability of the third, stats of the fourth, the first two moves of the fifth, and the last two moves of the sixth.", "mod": "gen9", "searchShow": false, "bestOfDefault": true, "team": "random", "ruleset": ["Obtainable", "Chimera 1v1 Rule", "Species Clause", "HP Percentage Mod", "Cancel Mod", "Sleep Clause Mod", "Max Team Size = 24", "Adjust Level = 100", "Best of = 5"]},
	{"name": "[Gen 9] Mix and Mega LC", "desc": "Little Cup-based. Mega evolve any Pok&eacute;mon with any mega stone, or transform them with Genesect Drives, Primal orbs, Origin orbs, Rusted items, Ogerpon Masks, Arceus Plates, and Silvally Memories with no limit. Mega and Primal boosts based on form changes from gen 7.", "mod": "mixandmega", "searchShow": false, "ruleset": ["Standard OMs", "Little Cup", "Sleep Clause Mod", "Terastal Clause"], "banlist": ["Basculin-White-Striped", "Diglett-Base", "Dunsparce", "Duraludon", "Meditite", "Rufflet", "Scyther", "Sneasel", "Sneasel-Hisui", "Stantler", "Moody", "Baton Pass", "Sticky Web", "Absolite Z", "Beedrillite", "Blazikenite", "Gengarite", "Glimmoranite", "Kangaskhanite", "Lucarionite", "Lucarionite Z", "Mawilite", "Medichamite", "Pidgeotite", "Raichunite Y", "Scovillainite", "Staraptite", "Starminite", "Victreebelite", "Zygardite"], "restricted": ["Aipom", "Buizel", "Cutiefly", "Dratini", "Elekid", "Gastly", "Girafarig", "Gligar", "Mienfoo", "Misdreavus", "Murkrow", "Pawniard", "Qwilfish-Hisui", "Voltorb-Hisui", "Wattrel", "Yanma"], "onValidateTeam": JSFunction.new(PSFormatsList._f_onValidateTeam_94, true), "onBegin": JSFunction.new(PSFormatsList._f_onBegin_95, true), "onSwitchIn": JSFunction.new(PSFormatsList._f_onSwitchIn_96, true), "onSwitchOut": JSFunction.new(PSFormatsList._f_onSwitchOut_97, true)},
	{"name": "[Gen 9] Mix and Mega Doubles", "desc": "Doubles-based. Mega evolve any Pok&eacute;mon with any mega stone, or transform them with Genesect Drives, Primal orbs, Origin orbs, Rusted items, Ogerpon Masks, Arceus Plates, and Silvally Memories with no limit. Mega and Primal boosts based on form changes from gen 7.", "mod": "mixandmega", "searchShow": false, "gameType": "doubles", "ruleset": ["Standard OMs", "Sleep Moves Clause", "Terastal Clause"], "banlist": ["Calyrex-Shadow", "Miraidon", "Moody", "Shadow Tag", "Banettite", "Beedrillite", "Blazikenite", "Blue Orb", "Gengarite", "Kangaskhanite", "Lucarionite Z", "Magearnite", "Malamarite", "Mawilite", "Medichamite", "Pidgeotite", "Raichunite Y", "Red Orb", "Scovillainite", "Staraptite", "Starminite", "Zygardite"], "restricted": ["Arceus", "Calyrex-Ice", "Deoxys-Normal", "Deoxys-Attack", "Dialga", "Dondozo", "Eternatus", "Flutter Mane", "Giratina", "Groudon", "Ho-Oh", "Koraidon", "Kyogre", "Kyurem-Black", "Kyurem-White", "Lugia", "Lunala", "Magearna", "Mewtwo", "Necrozma-Dawn-Wings", "Necrozma-Dusk-Mane", "Palkia", "Rayquaza", "Regigigas", "Reshiram", "Slaking", "Solgaleo", "Ursaluna-Bloodmoon", "Urshifu-Rapid-Strike", "Zacian-Base", "Zamazenta-Base", "Zekrom"], "onValidateTeam": JSFunction.new(PSFormatsList._f_onValidateTeam_98, true), "onBegin": JSFunction.new(PSFormatsList._f_onBegin_99, true), "onSwitchIn": JSFunction.new(PSFormatsList._f_onSwitchIn_100, true), "onSwitchOut": JSFunction.new(PSFormatsList._f_onSwitchOut_101, true)},
	{"name": "[Gen 9] National Dex Mix and Mega", "desc": "Mega evolve any Pok&eacute;mon with any mega stone, or transform them with Genesect Drives, Primal orbs, Origin orbs, Rusted items, Ogerpon Masks, Arceus Plates, and Silvally Memories with no limit. Mega and Primal boosts based on form changes from gen 7.", "mod": "mixandmega", "searchShow": false, "ruleset": ["Standard OMs", "NatDex Mod", "Mega Rayquaza Clause", "Evasion Items Clause", "Evasion Abilities Clause", "Sleep Moves Clause", "Terastal Clause"], "banlist": ["Calyrex-Shadow", "Koraidon", "Miraidon", "Moody", "Shadow Tag", "Beedrillite", "Blazikenite", "Gengarite", "Kangaskhanite", "Lucarionite Z", "Malamarite", "Mawilite", "Medichamite", "Pidgeotite", "Raichunite Y", "Scovillainite", "Starminite", "Zygardite", "Assist", "Baton Pass", "Shed Tail"], "restricted": ["Arceus", "Calyrex-Ice", "Deoxys-Attack", "Deoxys-Normal", "Dialga", "Eternatus", "Flutter Mane", "Giratina", "Groudon", "Ho-Oh", "Kyogre", "Kyurem-Black", "Kyurem-White", "Lugia", "Lunala", "Iron Bundle", "Marshadow", "Melmetal", "Mewtwo", "Naganadel", "Necrozma-Dawn-Wings", "Necrozma-Dusk-Mane", "Palkia", "Pheromosa", "Rayquaza", "Regigigas", "Reshiram", "Shedinja", "Slaking", "Sneasler", "Solgaleo", "Urshifu-Single-Strike", "Victini", "Xerneas", "Yveltal", "Zacian", "Zekrom"], "onValidateTeam": JSFunction.new(PSFormatsList._f_onValidateTeam_102, true), "onBegin": JSFunction.new(PSFormatsList._f_onBegin_103, true), "onSwitchIn": JSFunction.new(PSFormatsList._f_onSwitchIn_104, true), "onSwitchOut": JSFunction.new(PSFormatsList._f_onSwitchOut_105, true)},
	{"name": "[Gen 9] National Dex Ubers (!Unobtainable Formes)", "mod": "gen9", "searchShow": false, "ruleset": ["Standard NatDex", "!Obtainable Formes", "!Evasion Clause", "Evasion Moves Clause", "Evasion Items Clause", "Terastal Clause"], "banlist": ["Gengar-Mega", "Miraidon", "Assist", "Baton Pass"]},
	{"name": "[Gen 9] NatDex Camove Chaos", "desc": "National Dex-based format where Pokemon can use almost any move in the game, and their first two move types determine their type.", "mod": "gen9", "searchShow": false, "ruleset": ["Standard OMs", "Camomons Mod", "NatDex Mod", "!Obtainable Moves", "!Team Preview", "Team Type Preview", "CFZ Clause", "Sleep Moves Clause", "Terastal Clause"], "banlist": ["Aerodactyl-Mega", "Alakazam", "Arceus", "Beedrill-Mega", "Blaziken-Mega", "Calyrex-Ice", "Calyrex-Shadow", "Charizard-Mega-Y", "Chi-Yu", "Chien-Pao", "Comfey", "Darmanitan", "Darmanitan-Galar", "Deoxys-Attack", "Deoxys-Normal", "Dhelmise", "Dialga", "Dialga-Origin", "Dondozo", "Enamorus-Incarnate", "Eternatus", "Flutter Mane", "Genesect", "Gengar-Mega", "Giratina", "Giratina-Origin", "Groudon", "Ho-Oh", "Hoopa-Unbound", "Kangaskhan-Mega", "Kartana", "Komala", "Koraidon", "Kyogre", "Kyurem", "Kyurem-Black", "Kyurem-White", "Landorus-Incarnate", "Lucario-Mega", "Lugia", "Lunala", "Marshadow", "Mawile-Mega", "Medicham-Mega", "Melmetal", "Metagross-Mega", "Mewtwo", "Miraidon", "Necrozma-Dawn-Wings", "Necrozma-Dusk-Mane", "Necrozma-Ultra", "Palafin", "Palkia", "Palkia-Origin", "Pheromosa", "Porygon-Z", "Rayquaza", "Regieleki", "Reshiram", "Roserade", "Salamence-Mega", "Sceptile-Mega", "Serperior", "Shedinja", "Sneasler", "Solgaleo", "Spectrier", "Tapu Koko", "Ting-Lu", "Ursaluna", "Ursaluna-Bloodmoon", "Xerneas", "Xurkitree", "Yveltal", "Zacian", "Zacian-Crowned", "Zamazenta", "Zamazenta-Crowned", "Zekrom", "Zoroark", "Arena Trap", "Magnet Pull", "Moody", "Power Construct", "Regenerator > 2", "Shadow Tag", "Damp Rock", "Heat Rock", "King's Rock", "Quick Claw", "Razor Fang", "Smooth Rock", "Assist", "Astral Barrage", "Baneful Bunker", "Baton Pass", "Belly Drum", "Bolt Beak", "Boomburst", "Burning Bulwark", "Ceaseless Edge", "Chatter", "Clangorous Soul", "Dire Claw", "Double Iron Bash", "Dragon Energy", "Eruption", "Extreme Speed", "Electrify", "Electro Shot", "Fillet Away", "Final Gambit", "Fishious Rend", "Geomancy", "Heal Order", "Jet Punch", "Last Respects", "Lumina Crash", "No Retreat", "Octolock", "Population Bomb", "Power Trip", "Quiver Dance", "Rage Fist", "Revival Blessing", "Rising Voltage", "Salt Cure", "Shed Tail", "Shell Smash", "Shift Gear", "Stored Power", "Substitute", "Surging Strikes", "Tail Glow", "Take Heart", "Thousand Arrows", "Transform", "Triple Arrows", "V-create", "Victory Dance", "Water Spout", "Wicked Blow"], "unbanlist": ["Blazing Torque", "Combat Torque", "Light of Ruin", "Magical Torque", "Noxious Torque", "Power Shift", "Wicked Torque"]},
	{"section": "National Dex"},
	{"name": "[Gen 9] National Dex", "mod": "gen9", "ruleset": ["Standard NatDex", "Terastal Clause"], "banlist": ["ND Uber", "ND AG", "Arena Trap", "Moody", "Power Construct", "Shadow Tag", "King's Rock", "Quick Claw", "Razor Fang", "Assist", "Baton Pass", "Last Respects", "Shed Tail"]},
	{"name": "[Gen 8] National Dex", "mod": "gen8", "ruleset": ["Standard NatDex", "Dynamax Clause"], "banlist": ["ND Uber", "ND AG", "Arena Trap", "Moody", "Power Construct", "Shadow Tag", "King's Rock", "Razor Fang", "Quick Claw", "Baton Pass"]},
	{"section": "National Dex Other Tiers"},
	{"name": "[Gen 9] National Dex Ubers", "mod": "gen9", "ruleset": ["Standard NatDex", "!Evasion Clause", "Evasion Moves Clause", "Evasion Items Clause", "Mega Rayquaza Clause"], "banlist": ["ND AG", "Shedinja", "Assist", "Baton Pass"]},
	{"name": "[Gen 9] National Dex UU", "mod": "gen9", "ruleset": ["[Gen 9] National Dex"], "banlist": ["ND OU", "ND UUBL", "Drizzle", "Drought", "Light Clay"]},
	{"name": "[Gen 9] National Dex RU", "mod": "gen9", "searchShow": false, "ruleset": ["[Gen 9] National Dex UU"], "banlist": ["ND UU", "ND RUBL", "Slowbronite"]},
	{"name": "[Gen 9] National Dex LC", "mod": "gen9", "searchShow": false, "ruleset": ["Standard NatDex", "Little Cup"], "banlist": ["Aipom", "Basculin-White-Striped", "Clamperl", "Corsola-Galar", "Cutiefly", "Drifloon", "Dunsparce", "Duraludon", "Flittle", "Girafarig", "Gligar", "Meditite", "Misdreavus", "Murkrow", "Porygon", "Qwilfish-Hisui", "Rufflet", "Scraggy", "Scyther", "Sneasel", "Sneasel-Hisui", "Stantler", "Swirlix", "Tangela", "Voltorb-Hisui", "Woobat", "Yanma", "Zigzagoon-Base", "Chlorophyll", "Moody", "Eevium Z", "King's Rock", "Quick Claw", "Razor Fang", "Assist", "Aurora Veil", "Baton Pass", "Dragon Rage", "Sonic Boom", "Sticky Web"]},
	{"name": "[Gen 9] National Dex Doubles Ubers", "mod": "gen9", "gameType": "doubles", "searchShow": false, "ruleset": ["Standard Doubles", "NatDex Mod", "!Gravity Sleep Clause"], "banlist": ["Shedinja", "Assist"]},
	{"name": "[Gen 9] National Dex Monotype", "mod": "gen9", "ruleset": ["Standard NatDex", "Same Type Clause", "Terastal Clause"], "banlist": ["Annihilape", "Arceus", "Baxcalibur", "Blastoise-Mega", "Blaziken", "Blaziken-Mega", "Calyrex-Ice", "Calyrex-Shadow", "Chi-Yu", "Chien-Pao", "Darkrai", "Deoxys-Normal", "Deoxys-Attack", "Dialga", "Dracovish", "Dragapult", "Espathra", "Eternatus", "Flutter Mane", "Genesect", "Gengar-Mega", "Giratina", "Giratina-Origin", "Gouging Fire", "Groudon", "Ho-Oh", "Hoopa-Unbound", "Iron Bundle", "Kangaskhan-Mega", "Kartana", "Kingambit", "Koraidon", "Kyogre", "Kyurem-Black", "Kyurem-White", "Lucario-Mega", "Lugia", "Lunala", "Magearna", "Marshadow", "Mawile-Mega", "Medicham-Mega", "Metagross-Mega", "Mewtwo", "Miraidon", "Naganadel", "Necrozma-Dawn-Wings", "Necrozma-Dusk-Mane", "Ogerpon-Hearthflame", "Palafin", "Palkia", "Pheromosa", "Rayquaza", "Reshiram", "Salamence-Mega", "Shaymin-Sky", "Solgaleo", "Spectrier", "Ursaluna-Bloodmoon", "Urshifu-Single-Strike", "Xerneas", "Yveltal", "Zacian", "Zacian-Crowned", "Zamazenta", "Zamazenta-Crowned", "Zekrom", "Zygarde-50%", "Zygarde-Complete", "Moody", "Shadow Tag", "Power Construct", "Booster Energy", "Damp Rock", "Focus Band", "Icy Rock", "King's Rock", "Leppa Berry", "Quick Claw", "Razor Fang", "Smooth Rock", "Terrain Extender", "Baton Pass", "Last Respects", "Shed Tail"]},
	{"name": "[Gen 9] National Dex Doubles", "mod": "gen9", "gameType": "doubles", "ruleset": ["Standard Doubles", "NatDex Mod", "Evasion Abilities Clause"], "banlist": ["Annihilape", "Arceus", "Calyrex-Ice", "Calyrex-Shadow", "Deoxys-Attack", "Dialga", "Dialga-Origin", "Espathra", "Eternatus", "Genesect", "Gengar-Mega", "Giratina", "Giratina-Origin", "Groudon", "Ho-Oh", "Koraidon", "Kyogre", "Kyurem-White", "Lugia", "Lunala", "Magearna", "Marshadow", "Melmetal", "Metagross-Mega", "Mewtwo", "Miraidon", "Necrozma-Dawn-Wings", "Necrozma-Dusk-Mane", "Necrozma-Ultra", "Palkia", "Palkia-Origin", "Rayquaza", "Reshiram", "Shedinja", "Solgaleo", "Stakataka", "Terapagos", "Urshifu", "Urshifu-Rapid-Strike", "Xerneas", "Yveltal", "Zacian", "Zacian-Crowned", "Zamazenta", "Zamazenta-Crowned", "Zekrom", "Zygarde-50%", "Zygarde-Complete", "Commander", "Power Construct", "Shadow Tag", "Eevium Z", "Assist", "Coaching", "Dark Void", "Swagger"]},
	{"name": "[Gen 9] National Dex 1v1", "mod": "gen9", "searchShow": false, "ruleset": ["Standard AG", "NatDex Mod", "Nickname Clause", "Evasion Moves Clause", "OHKO Clause", "Species Clause", "Sleep Moves Clause", "Terastal Clause", "Accuracy Moves Clause", "Picked Team Size = 1", "Max Team Size = 3"], "banlist": ["Arceus", "Archaludon", "Blastoise-Mega", "Calyrex-Ice", "Calyrex-Shadow", "Chi-Yu", "Deoxys-Normal", "Deoxys-Attack", "Deoxys-Defense", "Dialga", "Dialga-Origin", "Dragonite", "Eternatus", "Flutter Mane", "Giratina", "Giratina-Origin", "Gouging Fire", "Groudon", "Ho-Oh", "Jirachi", "Kangaskhan-Mega", "Koraidon", "Kyogre", "Kyurem-Black", "Kyurem-White", "Lugia", "Lunala", "Marshadow", "Melmetal", "Metagross-Mega", "Mew", "Mewtwo", "Mimikyu", "Miraidon", "Necrozma-Dawn-Wings", "Necrozma-Dusk-Mane", "Ogerpon-Cornerstone", "Palkia", "Palkia-Origin", "Rayquaza", "Reshiram", "Salamence-Mega", "Shaymin-Sky", "Snorlax", "Solgaleo", "Terapagos", "Xerneas", "Yveltal", "Zacian", "Zacian-Crowned", "Zamazenta", "Zamazenta-Crowned", "Zekrom", "Moody", "Custap Berry", "Focus Band", "Focus Sash", "Fightinium Z + Detect", "Perish Song"]},
	{"name": "[Gen 9] National Dex 35 Pokes", "desc": "Only 35 Pok&eacute;mon are legal.", "mod": "gen9", "searchShow": false, "ruleset": ["Standard NatDex", "!Species Clause", "Forme Clause", "Sleep Moves Clause", "Terastal Clause", "DryPass Clause", "Mega Rayquaza Clause"], "banlist": ["ND Uber", "ND AG", "ND OU", "ND UUBL", "ND UU", "ND RUBL", "ND RU", "ND NFE", "ND LC", "Battle Bond", "Moody", "Power Construct", "Shadow Tag", "Tangled Feet", "Berserk Gene", "Booster Energy", "King's Rock", "Quick Claw", "Razor Fang", "Hidden Power", "Last Respects", "Shed Tail", "Baton Pass + Contrary", "Baton Pass + Rapid Spin", "Baton Pass + Well-Baked Body"], "unbanlist": ["Abomasnow-Base", "Altaria-Base", "Ampharos-Base", "Appletun", "Arboliva", "Avalugg-Base", "Brambleghast", "Dewgong", "Dusknoir", "Eelektross-Base", "Florges", "Gastrodon", "Golem-Base", "Granbull", "Grumpig", "Hariyama", "Hitmontop", "Honchkrow", "Klefki", "Luvdisc", "Lycanroc-Base", "Maushold", "Mimikyu-Base", "Morpeko-Base", "Oinkologne-M", "Primeape", "Raticate-Base", "Spidops", "Spiritomb", "Sudowoodo", "Swalot", "Tatsugiri-Curly", "Tatsugiri-Droopy", "Tatsugiri-Stretchy", "Thwackey", "Trapinch", "Wyrdeer", "Ultranecrozium Z", "Solganium Z", "Lunalium Z", "Mewnium Z", "Marshadium Z", "Yawn"], "onValidateSet": JSFunction.new(PSFormatsList._f_onValidateSet_106, true)},
	{"name": "[Gen 9] National Dex AG", "mod": "gen9", "searchShow": false, "ruleset": ["Standard AG", "NatDex Mod"]},
	{"name": "[Gen 9] National Dex AAA", "desc": "Pok&eacute;mon have access to almost any ability.", "mod": "gen9", "searchShow": false, "ruleset": ["Standard NatDex", "!Obtainable Abilities", "Ability Clause = 2", "!Sleep Clause Mod", "Sleep Moves Clause", "Terastal Clause", "Z-Move Clause"], "banlist": ["Annihilape", "Arceus", "Archeops", "Baxcalibur", "Bisharp", "Blacephalon", "Blastoise-Mega", "Blaziken-Mega", "Calyrex-Ice", "Calyrex-Shadow", "Ceruledge", "Darkrai", "Deoxys-Attack", "Deoxys-Normal", "Dialga", "Dialga-Origin", "Dracovish", "Dragapult", "Enamorus-Incarnate", "Eternatus", "Flutter Mane", "Genesect", "Gengar-Mega", "Giratina", "Giratina-Origin", "Gouging Fire", "Groudon", "Ho-Oh", "Hoopa-Unbound", "Iron Bundle", "Iron Valiant", "Kangaskhan-Mega", "Kartana", "Keldeo", "Kingambit", "Koraidon", "Kyogre", "Kyurem", "Kyurem-Black", "Kyurem-White", "Lucario-Mega", "Lugia", "Lunala", "Magearna", "Marshadow", "Melmetal", "Mewtwo", "Miraidon", "Naganadel", "Necrozma-Dawn-Wings", "Necrozma-Dusk-Mane", "Noivern", "Palkia", "Palkia-Origin", "Pheromosa", "Rayquaza", "Regigigas", "Reshiram", "Salamence-Mega", "Shaymin-Sky", "Shedinja", "Slaking", "Sneasler", "Solgaleo", "Spectrier", "Urshifu", "Urshifu-Rapid-Strike", "Weavile", "Xerneas", "Xurkitree", "Yveltal", "Zacian", "Zacian-Crowned", "Zekrom", "Zygarde-50%", "Arena Trap", "Comatose", "Contrary", "Fur Coat", "Good as Gold", "Gorilla Tactics", "Hadron Engine", "Huge Power", "Ice Scales", "Illusion", "Imposter", "Innards Out", "Intrepid Sword", "Magic Bounce", "Magnet Pull", "Moody", "Neutralizing Gas", "Orichalcum Pulse", "Parental Bond", "Poison Heal", "Pure Power", "Shadow Tag", "Simple", "Speed Boost", "Stakeout", "Triage", "Unburden", "Water Bubble", "Wonder Guard", "King's Rock", "Light Clay", "Assist", "Baton Pass", "Electrify", "Last Respects", "Shed Tail"]},
	{"name": "[Gen 9] National Dex BH", "desc": "Balanced Hackmons with National Dex elements mixed in.", "mod": "gen9", "searchShow": false, "ruleset": ["Standard AG", "-Nonexistent", "NatDex Mod", "!Obtainable", "Forme Clause", "Sleep Moves Clause", "Ability Clause = 2", "OHKO Clause", "Evasion Moves Clause", "Dynamax Clause", "CFZ Clause", "Terastal Clause"], "banlist": ["Cramorant-Gorging", "Calyrex-Shadow", "Darmanitan-Galar-Zen", "Eternatus-Eternamax", "Greninja-Ash", "Groudon-Primal", "Rayquaza-Mega", "Shedinja", "Terapagos-Stellar", "Arena Trap", "Contrary", "Gorilla Tactics", "Hadron Engine", "Huge Power", "Illusion", "Innards Out", "Magnet Pull", "Moody", "Neutralizing Gas", "Orichalcum Pulse", "Parental Bond", "Pure Power", "Shadow Tag", "Stakeout", "Water Bubble", "Wonder Guard", "Berserk Gene", "Gengarite", "Baton Pass", "Belly Drum", "Bolt Beak", "Ceaseless Edge", "Chatter", "Double Iron Bash", "Electrify", "Imprison", "Last Respects", "Octolock", "Rage Fist", "Revival Blessing", "Shed Tail", "Shell Smash", "Sleep Talk"], "restricted": ["Arceus"], "onValidateTeam": JSFunction.new(PSFormatsList._f_onValidateTeam_107, true)},
	{"name": "[Gen 9] National Dex Godly Gift", "desc": "Each Pok&eacute;mon receives one base stat from a God (Restricted Pok&eacute;mon) depending on its position in the team. If there is no restricted Pok&eacute;mon, it uses the Pok&eacute;mon in the first slot.", "mod": "gen9", "searchShow": false, "ruleset": ["Standard NatDex", "Terastal Clause", "!Sleep Clause Mod", "Sleep Moves Clause", "Godly Gift Mod", "Mega Rayquaza Clause"], "banlist": ["Blissey", "Calyrex-Shadow", "Chansey", "Deoxys-Attack", "Groudon-Primal", "Koraidon", "Miraidon", "Shuckle", "Xerneas", "Arena Trap", "Huge Power", "Moody", "Pure Power", "Shadow Tag", "Swift Swim", "King's Rock", "Quick Claw", "Assist", "Baton Pass", "Last Respects", "Shed Tail"], "restricted": ["Arceus", "Blastoise-Mega", "Blaziken-Mega", "Calyrex-Ice", "Chi-Yu", "Chien-Pao", "Darmanitan-Galar", "Deoxys-Normal", "Deoxys-Defense", "Deoxys-Speed", "Dialga", "Dialga-Origin", "Dracovish", "Dragapult", "Espathra", "Eternatus", "Flutter Mane", "Genesect", "Gengar Mega", "Giratina", "Giratina-Origin", "Groudon", "Hawlucha", "Ho-Oh", "Iron Bundle", "Kangaskhan-Mega", "Kingambit", "Kyogre", "Kyogre-Primal", "Kyurem-Black", "Kyurem-White", "Lucario-Mega", "Lugia", "Lunala", "Magearna", "Marowak-Alola", "Marshadow", "Mawile-Mega", "Medicham-Mega", "Melmetal", "Metagross-Mega", "Mewtwo", "Mewtwo-Mega-X", "Mewtwo-Mega-Y", "Naganadel", "Necrozma-Dawn-Wings", "Necrozma-Dusk-Mane", "Palkia", "Palkia-Origin", "Pheromosa", "Pikachu", "Rayquaza", "Reshiram", "Sableye-Mega", "Salamence-Mega", "Serperior", "Shaymin-Sky", "Smeargle", "Solgaleo", "Spectrier", "Swellow", "Toxapex", "Ursaluna", "Ursaluna-Bloodmoon", "Yveltal", "Zacian", "Zacian-Crowned", "Zamazenta-Crowned", "Zekrom", "Power Construct"]},
	{"name": "[Gen 9] National Dex Monoletter", "desc": "All Pok&eacute;mon on a team must have names starting with the same letter.", "mod": "gen9", "searchShow": false, "ruleset": ["[Gen 9] National Dex", "Same Letter Clause"], "banlist": ["Light Clay"], "unbanlist": ["Ogerpon-Hearthflame", "Ursaluna-Bloodmoon", "Walking Wake", "Yveltal", "Urshifu", "Naganadel"]},
	{"name": "[Gen 9] National Dex STABmons", "mod": "gen9", "searchShow": false, "ruleset": ["Standard NatDex", "STABmons Move Legality", "!Sleep Clause Mod", "Sleep Moves Clause", "Terastal Clause"], "banlist": ["Araquanid", "Arceus", "Azumarill", "Baxcalibur", "Blastoise-Mega", "Blaziken-Mega", "Basculegion", "Basculegion-F", "Calyrex-Ice", "Calyrex-Shadow", "Chien-Pao", "Chi-Yu", "Cloyster", "Darkrai", "Darmanitan-Galar", "Deoxys-Attack", "Deoxys-Normal", "Dialga", "Dialga-Origin", "Dracovish", "Dragapult", "Dragonite", "Enamorus-Incarnate", "Espathra", "Eternatus", "Flutter Mane", "Garchomp", "Gengar-Mega", "Genesect", "Giratina", "Giratina-Origin", "Groudon", "Gouging Fire", "Ho-Oh", "Iron Bundle", "Kangaskhan-Mega", "Kartana", "Koraidon", "Komala", "Kyogre", "Kyurem", "Kyurem-Black", "Kyurem-White", "Landorus-Incarnate", "Lilligant-Hisui", "Lucario-Mega", "Lugia", "Lunala", "Magearna", "Manaphy", "Marshadow", "Metagross-Mega", "Mewtwo", "Miraidon", "Naganadel", "Necrozma-Dawn-Wings", "Necrozma-Dusk-Mane", "Ogerpon-Hearthflame", "Ogerpon-Wellspring", "Palkia", "Palkia-Origin", "Porygon-Z", "Pheromosa", "Rayquaza", "Reshiram", "Salamence-Mega", "Shaymin-Sky", "Silvally", "Solgaleo", "Spectrier", "Tapu Koko", "Tapu Lele", "Terapagos", "Thundurus-Therian", "Ursaluna-Bloodmoon", "Urshifu-Single-Strike", "Walking Wake", "Xerneas", "Xurkitree", "Yveltal", "Zacian", "Zacian-Crowned", "Zamazenta-Crowned", "Zekrom", "Zoroark-Hisui", "Zygarde-50%", "Arena Trap", "Moody", "Shadow Tag", "Power Construct", "Damp Rock", "King's Rock", "Quick Claw", "Razor Fang", "Assist", "Baton Pass", "Last Respects", "Shed Tail"], "restricted": ["Astral Barrage", "Belly Drum", "Bolt Beak", "Chatter", "Clangorous Soul", "Dire Claw", "Double Iron Bash", "Dragon Energy", "Electrify", "Extreme Speed", "Fillet Away", "Final Gambit", "Fishious Rend", "Geomancy", "Gigaton Hammer", "No Retreat", "Rage Fist", "Revival Blessing", "Shell Smash", "Shift Gear", "Thousand Arrows", "Trick-or-Treat", "Triple Arrows", "V-create", "Victory Dance", "Wicked Blow", "Wicked Torque"]},
	{"name": "[Gen 8] National Dex Ubers", "mod": "gen8", "searchShow": false, "ruleset": ["Standard NatDex", "!Evasion Clause", "Evasion Moves Clause", "Evasion Abilities Clause", "Mega Rayquaza Clause", "Dynamax Clause"], "banlist": ["ND AG", "Ultranecrozium Z", "Moody", "Shadow Tag", "Baton Pass"]},
	{"name": "[Gen 9] National Dex Ubers UU", "mod": "gen9", "searchShow": false, "ruleset": ["[Gen 9] National Dex Ubers"], "banlist": ["Alomomola", "Arceus-Normal", "Arceus-Dark", "Arceus-Ground", "Calyrex-Ice", "Deoxys-Attack", "Deoxys-Speed", "Ditto", "Dondozo", "Eternatus", "Giratina-Origin", "Groudon-Primal", "Ho-Oh", "Kyogre-Primal", "Lunala", "Marshadow", "Mewtwo-Mega-Y", "Necrozma-Dusk-Mane", "Necrozma-Ultra", "Salamence-Mega", "Smeargle", "Yveltal", "Zacian-Crowned", "Zygarde-50%", "Arceus-Dragon", "Arceus-Fairy", "Arceus-Fire", "Arceus-Flying", "Arceus-Ghost", "Arceus-Water", "Blaziken-Mega", "Chi-Yu", "Chien-Pao", "Dracovish", "Flutter Mane", "Groudon", "Kyogre", "Kyurem-Black", "Rayquaza", "Shaymin-Sky", "Zacian", "Zekrom", "Power Construct", "Light Clay", "Ultranecrozium Z", "Last Respects"]},
	{"name": "[Gen 8] National Dex UU", "mod": "gen8", "searchShow": false, "ruleset": ["[Gen 8] National Dex"], "banlist": ["ND OU", "ND UUBL", "Drizzle", "Drought", "Light Clay", "Slowbronite"]},
	{"name": "[Gen 8] National Dex RU", "mod": "gen8", "searchShow": false, "ruleset": ["[Gen 8] National Dex UU"], "banlist": ["ND UU", "ND RUBL"]},
	{"name": "[Gen 8] National Dex Doubles", "mod": "gen8", "searchShow": false, "gameType": "doubles", "ruleset": ["Standard Doubles", "NatDex Mod", "Evasion Abilities Clause", "Dynamax Clause"], "banlist": ["Arceus", "Calyrex-Ice", "Calyrex-Shadow", "Dialga", "Eternatus", "Gengar-Mega", "Giratina", "Giratina-Origin", "Groudon", "Ho-Oh", "Kyogre", "Kyurem-White", "Lugia", "Lunala", "Magearna", "Melmetal", "Mewtwo", "Necrozma-Dawn-Wings", "Necrozma-Dusk-Mane", "Palkia", "Rayquaza", "Reshiram", "Solgaleo", "Urshifu-Base", "Xerneas", "Yveltal", "Zacian", "Zacian-Crowned", "Zamazenta", "Zamazenta-Crowned", "Zekrom", "Zygarde-Complete", "Power Construct", "Shadow Tag", "Beat Up", "Dark Void", "Eevium Z", "Guard Split", "Swagger"]},
	{"name": "[Gen 8] National Dex Monotype", "mod": "gen8", "searchShow": false, "ruleset": ["Standard NatDex", "Same Type Clause", "!Evasion Clause", "Evasion Moves Clause", "Evasion Items Clause", "Dynamax Clause"], "banlist": ["Arceus", "Blastoise-Mega", "Blaziken", "Blaziken-Mega", "Calyrex-Ice", "Calyrex-Shadow", "Darkrai", "Deoxys-Normal", "Deoxys-Attack", "Dialga", "Dracovish", "Dragapult", "Eternatus", "Genesect", "Gengar-Mega", "Giratina", "Giratina-Origin", "Greninja-Bond", "Greninja-Ash", "Groudon", "Ho-Oh", "Hoopa-Unbound", "Kangaskhan-Mega", "Kartana", "Kyogre", "Kyurem-Black", "Kyurem-White", "Lucario-Mega", "Lugia", "Lunala", "Magearna", "Marshadow", "Mawile-Mega", "Medicham-Mega", "Metagross-Mega", "Mewtwo", "Moltres-Galar", "Naganadel", "Necrozma-Dawn-Wings", "Necrozma-Dusk-Mane", "Palkia", "Pheromosa", "Rayquaza", "Reshiram", "Salamence-Mega", "Shaymin-Sky", "Solgaleo", "Spectrier", "Urshifu-Single-Strike", "Xerneas", "Yveltal", "Zacian", "Zacian-Crowned", "Zamazenta", "Zamazenta-Crowned", "Zekrom", "Zygarde-50%", "Zygarde-Complete", "Battle Bond", "Power Construct", "Moody", "Shadow Tag", "Damp Rock", "Focus Band", "King's Rock", "Quick Claw", "Razor Fang", "Smooth Rock", "Terrain Extender", "Baton Pass"]},
	{"name": "[Gen 8 DLC 1] National Dex AG", "mod": "gen8dlc1", "searchShow": false, "ruleset": ["Standard AG", "NatDex Mod"]},
	{"section": "Pet Mods"},
	{"name": "[Gen 9] Mix and Mega: Limited Supply Random Battle", "mod": "gen9mnmlimitedsupply", "ruleset": ["[Gen 9] Random Battle", "Terastal Clause"], "team": "randomMnMLS", "desc": "A Mix and Mega-based Random Battle made by the Pet Mods community.", "onBegin": JSFunction.new(PSFormatsList._f_onBegin_108, true), "onSwitchIn": JSFunction.new(PSFormatsList._f_onSwitchIn_109, true), "onSwitchOut": JSFunction.new(PSFormatsList._f_onSwitchOut_110, true)},
	{"name": "[Gen 9] ChatBats", "desc": "A Random Battles Solomod made by the Pet Mods chatroom on Showdown.", "mod": "chatbats", "searchShow": false, "team": "randomChatBats", "ruleset": ["Obtainable", "Species Clause", "HP Percentage Mod", "Sleep Clause Mod", "Data Preview", "Cancel Mod"], "onSwitchIn": JSFunction.new(PSFormatsList._f_onSwitchIn_111, true), "onBegin": JSFunction.new(PSFormatsList._f_onBegin_112, true)},
	{"name": "[Gen 9] Resetmons", "desc": "A metagame where there are only thirty moves, consisting entirely of Fakemon!", "threads": ["&bullet; <a href=\"https://www.smogon.com/forums/threads/3778771/\">Smogon Thread</a>", "&bullet; <a href=\"https://docs.google.com/spreadsheets/d/10QQL1a65rxz5JyQLEfSc5wzRaU7qCgB10s1iFKZDJp8/edit?gid=117595844#gid=117595844\">Info Sheet</a>", "&bullet; <a href=\"https://github.com/Pet-Mods/pmotm-sprites\">Want to see the sprites?</a>"], "mod": "gen9resetmons", "searchShow": false, "ruleset": ["Standard", "Data Preview", "Terastal Clause"], "banlist": ["All Pokemon"], "unbanlist": ["Arachedge", "Arcawing", "Blastose", "Caleflash", "Charmera", "Chlorofill", "Corrozen", "Dracord", "Entophasm", "Faefloss", "Gen6Gar", "Horspiral", "Moleison", "Morterror", "Mysterical", "Noxurchin", "Penguini", "Pilloflight", "Pristycle", "Pyrokinestone", "Rottern", "Salamenace", "Shoreyuken", "Slunkey", "Tapu Waka", "Terascatter", "Tricotree", "Tropisaur", "unnamed electric possum", "Vrooosh"], "onBegin": JSFunction.new(PSFormatsList._f_onBegin_113, true)},
	{"section": "Randomized Metas", "column": 3},
	{"name": "[Gen 9] Random Roulette", "desc": "Random Battles in a random generation! [Gen 1] Random Battle - [Gen 9] Random Battle.", "mod": "randomroulette", "team": "random", "bestOfDefault": true},
	{"name": "[Gen 9] Super Staff Bros Ultimate", "desc": "The fifth iteration of Super Staff Bros is here! Battle with a random team of pokemon created by the sim staff.", "mod": "gen9ssb", "team": "randomStaffBros", "bestOfDefault": true, "ruleset": ["HP Percentage Mod", "Cancel Mod", "Sleep Clause Mod"], "onBegin": JSFunction.new(PSFormatsList._f_onBegin_114, true), "onSwitchInPriority": 100, "onSwitchIn": JSFunction.new(PSFormatsList._f_onSwitchIn_115, true)},
	{"name": "[Gen 9] Monotype Random Battle", "mod": "gen9", "team": "random", "bestOfDefault": true, "ruleset": ["Obtainable", "Same Type Clause", "HP Percentage Mod", "Cancel Mod", "Sleep Clause Mod", "Illusion Level Mod"]},
	{"name": "[Gen 9] Random Battle (Shared Power, B12P6)", "desc": "[Gen 9] Random Battle with Team Preview, Bring 12 Pick 6, and Shared Power.", "mod": "sharedpower", "team": "random", "bestOfDefault": true, "ruleset": ["[Gen 9] Random Battle", "Team Preview", "Max Team Size = 12", "Picked Team Size = 6"], "onValidateRule": JSFunction.new(PSFormatsList._f_onValidateRule_116, true), "onBeforeSwitchIn": JSFunction.new(PSFormatsList._f_onBeforeSwitchIn_117, true)},
	{"name": "[Gen 9] Random Battle Mayhem", "desc": "[Gen 9] Random Battle with Team Preview and elements of Camomons, Inverse, Scalemons, and Shared Power.", "mod": "sharedpower", "team": "random", "bestOfDefault": true, "ruleset": ["[Gen 9] Random Battle", "Team Preview", "Camomons Mod", "Inverse Mod", "Scalemons Mod"], "onValidateRule": JSFunction.new(PSFormatsList._f_onValidateRule_118, true), "onBeforeSwitchIn": JSFunction.new(PSFormatsList._f_onBeforeSwitchIn_119, true)},
	{"name": "[Gen 9] Live Patch Battles Ver 1.0.0", "threads": ["&bullet; <a href=\"https://twitter.com/pokemonpatches\">https://twitter.com/pokemonpatches</a>"], "mod": "afd", "team": "random", "ruleset": ["[Gen 9] Random Battle"], "onBegin": JSFunction.new(PSFormatsList._f_onBegin_120, true)},
	{"name": "[Gen 9] Battle Factory", "desc": "Randomized teams of Pok&eacute;mon for a generated Smogon tier with sets that are competitively viable.", "mod": "gen9", "team": "randomFactory", "bestOfDefault": true, "ruleset": ["Standard"], "onBegin": JSFunction.new(PSFormatsList._f_onBegin_121, true)},
	{"name": "[Gen 9] 1v1 Factory", "desc": "Randomized teams of Pok&eacute;mon for a generated Smogon tier with sets that are competitively viable.", "threads": ["&bullet; <a href=\"https://www.smogon.com/forums/threads/3775744/\">1v1 Factory Set Discussion</a>"], "mod": "gen9", "team": "random1v1Factory", "bestOfDefault": true, "ruleset": ["[Gen 9] 1v1"]},
	{"name": "[Gen 9] BSS Factory", "desc": "Randomized 3v3 Singles featuring Pok&eacute;mon and movesets popular in Battle Stadium Singles.", "mod": "gen9", "searchShow": false, "team": "randomBSSFactory", "bestOfDefault": true, "ruleset": ["Flat Rules", "VGC Timer"]},
	{"name": "[Gen 9] Draft Factory", "desc": "Randomized matchups sourced from various 6v6 singles draft leagues.", "mod": "gen9", "searchShow": false, "team": "randomDraftFactory", "bestOfDefault": true, "ruleset": ["Standard Draft", "!Team Preview"], "onBegin": JSFunction.new(PSFormatsList._f_onBegin_122, true), "onTeamPreview": JSFunction.new(PSFormatsList._f_onTeamPreview_123, true)},
	{"name": "[Gen 9] Baby Random Battle", "mod": "gen9", "team": "randomBaby", "bestOfDefault": true, "ruleset": ["Obtainable", "Species Clause", "HP Percentage Mod", "Cancel Mod", "Sleep Clause Mod", "Illusion Level Mod"]},
	{"name": "[Gen 9] Hackmons Cup", "desc": "Randomized teams of level-balanced Pok&eacute;mon with absolutely any ability, moves, and item.", "mod": "gen9", "team": "randomHC", "bestOfDefault": true, "ruleset": ["HP Percentage Mod", "Cancel Mod"], "banlist": ["CAP", "Custom", "Future", "LGPE", "MissingNo.", "Pikachu-Cosplay", "Pichu-Spiky-eared", "Xerneas-Neutral"]},
	{"name": "[Gen 9] Doubles Hackmons Cup", "desc": "Randomized teams of level-balanced Pok&eacute;mon with absolutely any ability, moves, and item. Now with TWICE the Pok&eacute;mon per side!", "mod": "gen9", "team": "randomHC", "searchShow": false, "bestOfDefault": true, "gameType": "doubles", "ruleset": ["[Gen 9] Hackmons Cup"]},
	{"name": "[Gen 9] Broken Cup", "desc": "[Gen 9] Hackmons Cup but with only the most powerful Pok&eacute;mon, moves, abilities, and items.", "team": "randomHC", "bestOfDefault": true, "ruleset": ["HP Percentage Mod", "Cancel Mod"], "banlist": ["All Pokemon", "All Abilities", "All Items", "All Moves"], "unbanlist": ["10,000,000 Volt Thunderbolt", "Abomasnow-Mega", "Absol-Mega", "Accelerock", "Acid Spray", "Adaptability", "Aeroblast", "Aerodactyl-Mega", "Aftermath", "Aggron", "Aggron-Mega", "Aguav Berry", "Air Balloon", "Air Slash", "Alakazam-Mega", "Alluring Voice", "Altaria-Mega", "Ampharos-Mega", "Analytic", "Anchor Shot", "Anger Shell", "Annihilape", "Anticipation", "Apple Acid", "Aqua Step", "Arcanine", "Arcanine-Hisui", "Archaludon", "Archeops", "Arena Trap", "Armarouge", "Armor Cannon", "Aromatherapy", "Articuno", "Articuno-Galar", "As One (Glastrier)", "As One (Spectrier)", "Assault Vest", "Astral Barrage", "Attack Order", "Audino-Mega", "Aura Sphere", "Axe Kick", "Azelf", "Baddy Bad", "Baneful Bunker", "Banette-Mega", "Barb Barrage", "Basculegion", "Basculegion-F", "Baton Pass", "Baxcalibur", "Beads of Ruin", "Beak Blast", "Beast Boost", "Behemoth Bash", "Behemoth Blade", "Belly Drum", "Berserk", "Bitter Blade", "Bitter Malice", "Blacephalon", "Blastoise", "Blastoise-Mega", "Blaziken", "Blaziken-Mega", "Blazing Torque", "Bleakwind Storm", "Blissey", "Blizzard", "Blood Moon", "Blue Flare", "Blunder Policy", "Body Press", "Body Slam", "Bolt Beak", "Bolt Strike", "Boomburst", "Bouncy Bubble", "Brave Bird", "Bright Powder", "Brute Bonnet", "Bug Buzz", "Bullet Punch", "Burning Bulwark", "Buzzwole", "Buzzy Buzz", "Calm Mind", "Calyrex-Ice", "Calyrex-Shadow", "Camerupt-Mega", "Catastropika", "Ceaseless Edge", "Celebi", "Celesteela", "Centiskorch", "Ceruledge", "Charizard", "Charizard-Mega-X", "Charizard-Mega-Y", "Chatter", "Chesnaught", "Chesto Berry", "Chi-Yu", "Chien-Pao", "Chilan Berry", "Chilling Neigh", "Chilly Reception", "Choice Band", "Choice Scarf", "Choice Specs", "Cinderace", "Circle Throw", "Clanging Scales", "Clangorous Soul", "Clangorous Soulblaze", "Clear Amulet", "Clear Body", "Clear Smog", "Close Combat", "Cloyster", "Cobalion", "Coil", "Collision Course", "Comatose", "Combat Torque", "Competitive", "Compound Eyes", "Contrary", "Core Enforcer", "Cosmic Power", "Cotton Guard", "Court Change", "Covert Cloak", "Crabhammer", "Cresselia", "Crobat", "Cross Chop", "Curse", "Custap Berry", "Dark Pulse", "Darkest Lariat", "Darkrai", "Darmanitan-Galar-Zen", "Darmanitan-Zen", "Decidueye", "Decidueye-Hisui", "Defend Order", "Defiant", "Defog", "Delphox", "Deoxys", "Deoxys-Attack", "Deoxys-Defense", "Deoxys-Speed", "Desolate Land", "Dialga", "Dialga-Origin", "Diamond Storm", "Diancie", "Diancie-Mega", "Dire Claw", "Disable", "Discharge", "Dondozo", "Doom Desire", "Double Iron Bash", "Download", "Draco Meteor", "Draco Plate", "Dragapult", "Dragon Ascent", "Dragon Dance", "Dragon Darts", "Dragon Energy", "Dragon Hammer", "Dragon Pulse", "Dragon Tail", "Dragonite", "Drain Punch", "Dread Plate", "Drill Peck", "Drizzle", "Drought", "Drum Beating", "Dry Skin", "Duraludon", "Dusknoir", "Dynamax Cannon", "Earth Eater", "Earth Plate", "Earth Power", "Earthquake", "Eerie Spell", "Effect Spore", "Eject Pack", "Electivire", "Electric Surge", "Electro Drift", "Emboar", "Empoleon", "Enamorus", "Enamorus-Therian", "Encore", "Energy Ball", "Entei", "Eruption", "Espeon", "Esper Wing", "Eternatus", "Eternatus-Eternamax", "Exeggutor", "Exeggutor-Alola", "Expanding Force", "Expert Belt", "Explosion", "Extreme Evoboost", "Extreme Speed", "Fake Out", "Feraligatr", "Fezandipiti", "Fickle Beam", "Fiery Wrath", "Figy Berry", "Filter", "Fire Blast", "Fire Lash", "First Impression", "Fishious Rend", "Fist Plate", "Flame Body", "Flame Charge", "Flame Plate", "Flamethrower", "Flare Blitz", "Flareon", "Flash Cannon", "Fleur Cannon", "Flip Turn", "Floaty Fall", "Florges", "Flower Trick", "Fluffy", "Flutter Mane", "Focus Blast", "Focus Sash", "Forewarn", "Foul Play", "Freeze-Dry", "Freezing Glare", "Freezy Frost", "Frost Breath", "Full Metal Body", "Fur Coat", "Fusion Bolt", "Fusion Flare", "Future Sight", "G-Max Befuddle", "G-Max Cannonade", "G-Max Centiferno", "G-Max Resonance", "G-Max Steelsurge", "G-Max Stonesurge", "G-Max Sweetness", "G-Max Vine Lash", "G-Max Volcalith", "G-Max Wildfire", "G-Max Wind Rage", "Gallade-Mega", "Garchomp", "Garchomp-Mega", "Gardevoir-Mega", "Gear Grind", "Genesect", "Genesis Supernova", "Gengar-Mega", "Gholdengo", "Giga Drain", "Gigaton Hammer", "Giratina", "Giratina-Origin", "Glaceon", "Glacial Lance", "Glaive Rush", "Glalie-Mega", "Glare", "Glastrier", "Glimmora", "Glitzy Glow", "Gogoat", "Golisopod", "Good as Gold", "Goodra", "Goodra-Hisui", "Gooey", "Gorilla Tactics", "Gouging Fire", "Grassy Surge", "Grav Apple", "Great Tusk", "Greninja", "Greninja-Ash", "Grim Neigh", "Groudon", "Groudon-Primal", "Guardian of Alola", "Gunk Shot", "Guzzlord", "Gyarados", "Gyarados-Mega", "Hadron Engine", "Hammer Arm", "Haxorus", "Haze", "Head Charge", "Head Smash", "Headlong Rush", "Heal Bell", "Heal Order", "Healing Wish", "Heart Swap", "Heat Crash", "Heat Wave", "Heatran", "Heavy-Duty Boots", "Heracross-Mega", "High Horsepower", "High Jump Kick", "Hippowdon", "Ho-Oh", "Hone Claws", "Hoopa", "Hoopa-Unbound", "Horn Leech", "Houndoom-Mega", "Huge Power", "Hurricane", "Hustle", "Hydreigon", "Hydrapple", "Hydro Pump", "Hydro Steam", "Hyper Drill", "Iapapa Berry", "Ice Beam", "Ice Hammer", "Ice Scales", "Ice Shard", "Ice Spinner", "Icicle Plate", "Illusion", "Imposter", "Incineroar", "Infernape", "Innards Out", "Insect Plate", "Inteleon", "Intimidate", "Intrepid Sword", "Iron Barbs", "Iron Boulder", "Iron Bundle", "Iron Crown", "Iron Hands", "Iron Head", "Iron Jugulis", "Iron Leaves", "Iron Moth", "Iron Plate", "Iron Tail", "Iron Thorns", "Iron Treads", "Iron Valiant", "Ivy Cudgel", "Jet Punch", "Jirachi", "Jolteon", "Judgment", "Jungle Healing", "Kangaskhan-Mega", "Kartana", "Keldeo", "Keldeo-Resolute", "King's Rock", "King's Shield", "Kingambit", "Kingdra", "Knock Off", "Kommo-o", "Koraidon", "Kyogre", "Kyogre-Primal", "Kyurem", "Kyurem-Black", "Kyurem-White", "Landorus", "Landorus-Therian", "Lapras", "Last Respects", "Latias", "Latias-Mega", "Latios", "Latios-Mega", "Lava Plume", "Leaf Blade", "Leaf Storm", "Leafeon", "Leech Life", "Leech Seed", "Leftovers", "Leppa Berry", "Let's Snuggle Forever", "Levitate", "Libero", "Liechi Berry", "Life Orb", "Light Screen", "Light That Burns the Sky", "Light of Ruin", "Lightning Rod", "Liquidation", "Lopunny-Mega", "Lovely Kiss", "Low Kick", "Lucario", "Lucario-Mega", "Lugia", "Lum Berry", "Lumina Crash", "Lunala", "Lunar Blessing", "Lunar Dance", "Lunge", "Luster Purge", "Mach Punch", "Magearna", "Magic Bounce", "Magic Guard", "Magical Torque", "Magma Storm", "Magmortar", "Magnezone", "Mago Berry", "Make It Rain", "Malicious Moonsault", "Malignant Chain", "Mamoswine", "Manaphy", "Manectric-Mega", "Marshadow", "Marvel Scale", "Matcha Gotcha", "Max Guard", "Meadow Plate", "Megahorn", "Meganium", "Melmetal", "Meloetta", "Meloetta-Pirouette", "Memento", "Menacing Moonraze Maelstrom", "Mental Herb", "Meowscarada", "Mesprit", "Metagross", "Metagross-Mega", "Meteor Mash", "item: Metronome", "Mew", "Mewtwo", "Mewtwo-Mega-X", "Mewtwo-Mega-Y", "Mighty Cleave", "Milk Drink", "Milotic", "Mind Plate", "Mind's Eye", "Minimize", "Miraidon", "Mirror Herb", "Mist Ball", "Misty Surge", "Mold Breaker", "Moltres", "Moltres-Galar", "Moody", "Moonblast", "Moongeist Beam", "Moonlight", "Morning Sun", "Mortal Spin", "Mountain Gale", "Moxie", "Multiscale", "Munkidori", "Muscle Band", "Mystical Fire", "Mystical Power", "Naganadel", "Nasty Plot", "Natural Cure", "Nature's Madness", "Necrozma", "Necrozma-Dawn-Wings", "Necrozma-Dusk-Mane", "Necrozma-Ultra", "Neuroforce", "Neutralizing Gas", "Night Daze", "Night Shade", "Nihilego", "No Retreat", "Noivern", "Noxious Torque", "Nuzzle", "Oblivion Wing", "Obstruct", "Oceanic Operetta", "Octolock", "Ogerpon", "Ogerpon-Cornerstone", "Ogerpon-Hearthflame", "Ogerpon-Wellspring", "Okidogi", "Opportunist", "Orichalcum Pulse", "Origin Pulse", "Outrage", "Overdrive", "Overheat", "Pain Split", "Palafin-Hero", "Palkia", "Palkia-Origin", "Parental Bond", "Parting Shot", "Pecharunt", "Perish Body", "Perish Song", "Petaya Berry", "Pheromosa", "Photon Geyser", "Pidgeot-Mega", "Pinsir-Mega", "Pixie Plate", "Plasma Fists", "Play Rough", "Poison Heal", "Poison Point", "Poison Touch", "Pollen Puff", "Poltergeist", "Population Bomb", "Porygon-Z", "Power Gem", "Power Trip", "Power Whip", "Prankster", "Precipice Blades", "Primarina", "Primordial Sea", "Prism Armor", "Probopass", "Protean", "Protect", "Psyblade", "Psychic Fangs", "Psychic Surge", "move:Psychic", "Psycho Boost", "Psyshield Bash", "Psystrike", "Pulverizing Pancake", "Pure Power", "Purifying Salt", "Pursuit", "Pyro Ball", "Quaquaval", "Quick Claw", "Quiver Dance", "Rage Fist", "Raging Bolt", "Raging Bull", "Raging Fury", "Raikou", "Rapid Spin", "Rayquaza", "Rayquaza-Mega", "Razor Claw", "Recover", "Red Card", "Reflect", "Regenerator", "Regice", "Regidrago", "Regieleki", "Regigigas", "Regirock", "Registeel", "Reshiram", "Rest", "Revelation Dance", "Revival Blessing", "Rhyperior", "Rillaboom", "Roar", "Roaring Moon", "Rocky Helmet", "Roost", "Rough Skin", "Ruination", "Sacred Fire", "Sacred Sword", "Salac Berry", "Salamence", "Salamence-Mega", "Salt Cure", "Samurott", "Samurott-Hisui", "Sandsear Storm", "Sandy Shocks", "Sap Sipper", "Sappy Seed", "Scald", "Sceptile", "Sceptile-Mega", "Scizor-Mega", "Scope Lens", "Scream Tail", "Searing Shot", "Searing Sunraze Smash", "Secret Sword", "Seed Flare", "Seismic Toss", "Serene Grace", "Serperior", "Shadow Ball", "Shadow Bone", "Shadow Shield", "Shadow Sneak", "Shadow Tag", "Sharpedo-Mega", "Shaymin", "Shaymin-Sky", "Shed Skin", "Shed Tail", "Sheer Force", "Shell Side Arm", "Shell Smash", "Shield Dust", "Shift Gear", "Silk Scarf", "Silk Trap", "Silvally", "Simple", "Sinister Arrow Raid", "Sitrus Berry", "Sizzly Slide", "Skeledirge", "Sky Plate", "Slack Off", "Slaking", "Sleep Powder", "Slither Wing", "Slowbro-Mega", "Sludge Bomb", "Sludge Wave", "Snarl", "Snipe Shot", "Snorlax", "Soft-Boiled", "Solgaleo", "Solid Rock", "Soul-Heart", "Soul-Stealing 7-Star Strike", "Spacial Rend", "Sparkly Swirl", "Spectral Thief", "Spectrier", "Speed Boost", "Spikes", "Spiky Shield", "Spin Out", "Spirit Break", "Spirit Shackle", "Splash Plate", "Splintered Stormshards", "Splishy Splash", "Spooky Plate", "Spore", "Springtide Storm", "Stakataka", "Stakeout", "Stamina", "Static", "Stealth Rock", "Steam Eruption", "Steelix-Mega", "Sticky Web", "Stoked Sparksurfer", "Stone Axe", "Stone Edge", "Stone Plate", "Stored Power", "Storm Drain", "Storm Throw", "Strange Steam", "Strength Sap", "Sturdy", "Sucker Punch", "Suicune", "Sunsteel Strike", "Super Fang", "Supercell Slam", "Superpower", "Supreme Overlord", "Surf", "Surging Strikes", "Swampert", "Swampert-Mega", "Sword of Ruin", "Swords Dance", "Sylveon", "Synthesis", "Tablets of Ruin", "Tachyon Cutter", "Tail Glow", "Tangling Hair", "Tangrowth", "Tapu Bulu", "Tapu Fini", "Tapu Koko", "Tapu Lele", "Taunt", "Techno Blast", "Teleport", "Tera Blast", "Tera Starstorm", "Terapagos-Stellar", "Terapagos-Terastal", "Teravolt", "Terrakion", "Thermal Exchange", "Thick Fat", "Thousand Arrows", "Thousand Waves", "Throat Spray", "Thunder Cage", "Thunder Wave", "Thunder", "Thunderbolt", "Thunderclap", "Thunderous Kick", "Thundurus", "Thundurus-Therian", "Tidy Up", "Ting-Lu", "Tinted Lens", "Togekiss", "Topsy-Turvy", "Torch Song", "Tornadus", "Tornadus-Therian", "Torterra", "Tough Claws", "Toxic Chain", "Toxic Debris", "Toxic Plate", "Toxic Spikes", "Toxic", "Tri Attack", "Triage", "Triple Arrows", "Triple Axel", "Turboblaze", "Type: Null", "Typhlosion", "Typhlosion-Hisui", "Tyranitar", "Tyranitar-Mega", "U-turn", "Umbreon", "Unaware", "Unburden", "Ursaluna", "Ursaluna-Bloodmoon", "Urshifu", "Urshifu-Rapid-Strike", "Uxie", "V-create", "Vanilluxe", "Vaporeon", "Venusaur", "Venusaur-Mega", "Vessel of Ruin", "Victini", "Victory Dance", "Virizion", "Volcanion", "Volcarona", "Volt Absorb", "Volt Switch", "Volt Tackle", "Walking Wake", "Walrein", "Water Absorb", "Water Bubble", "Water Shuriken", "Water Spout", "Waterfall", "Wave Crash", "Weakness Policy", "Well-Baked Body", "Whirlwind", "White Herb", "Wicked Blow", "Wicked Torque", "Wide Lens", "Wiki Berry", "Wild Charge", "Wildbolt Storm", "Will-O-Wisp", "Wise Glasses", "Wish", "Wishiwashi-School", "Wo-Chien", "Wonder Guard", "Wood Hammer", "Wyrdeer", "Xerneas", "Xurkitree", "Yawn", "Yveltal", "Zacian", "Zacian-Crowned", "Zamazenta", "Zamazenta-Crowned", "Zap Plate", "Zapdos", "Zapdos-Galar", "Zarude", "Zekrom", "Zeraora", "Zing Zap", "Zippy Zap", "Zygarde", "Zygarde-Complete"]},
	{"name": "[Gen 9] Challenge Cup 1v1", "desc": "Get a randomized team of level-balanced Pok&eacute;mon with absolutely any legal ability, moves, and item, and choose one to battle.", "mod": "gen9", "team": "randomCC", "bestOfDefault": true, "ruleset": ["Obtainable", "HP Percentage Mod", "Cancel Mod", "Team Preview", "Terastal Clause", "Picked Team Size = 1"]},
	{"name": "[Gen 9] Challenge Cup 2v2", "desc": "Get a randomized team of level-balanced Pok&eacute;mon with absolutely any legal ability, moves, and item, and choose two to battle in a doubles format.", "mod": "gen9", "team": "randomCC", "gameType": "doubles", "bestOfDefault": true, "ruleset": ["Obtainable", "HP Percentage Mod", "Cancel Mod", "Team Preview", "Picked Team Size = 2"]},
	{"name": "[Gen 9] Challenge Cup 6v6", "desc": "Randomized teams of level-balanced Pok&eacute;mon with absolutely any legal ability, moves, and item.", "mod": "gen9", "team": "randomCC", "searchShow": false, "bestOfDefault": true, "ruleset": ["Obtainable", "HP Percentage Mod", "Cancel Mod"]},
	{"name": "[Gen 9] Metronome Battle", "mod": "gen9", "gameType": "doubles", "bestOfDefault": true, "ruleset": ["Max Team Size = 2", "HP Percentage Mod", "Cancel Mod"], "banlist": ["type:Steel", "teratype:Steel", "Chandelure-Mega", "Pokestar Spirit", "Pecharunt", "Terapagos", "Shedinja + Sturdy", "Cheek Pouch", "Commander", "Cursed Body", "Dry Skin", "Earth Eater", "Fur Coat", "Gorilla Tactics", "Grassy Surge", "Huge Power", "Ice Body", "Iron Barbs", "Moody", "Neutralizing Gas", "Opportunist", "Parental Bond", "Perish Body", "Poison Heal", "Power Construct", "Pressure", "Pure Power", "Rain Dish", "Rough Skin", "Sand Spit", "Sand Stream", "Seed Sower", "Spicy Spray", "Stamina", "Toxic Chain", "Volt Absorb", "Water Absorb", "Wonder Guard", "Harvest + Jaboca Berry", "Harvest + Rowap Berry", "Aguav Berry", "Assault Vest", "Berry", "Berry Juice", "Berserk Gene", "Black Sludge", "Chandelurite", "Chimechite", "Enigma Berry", "Figy Berry", "Gold Berry", "Iapapa Berry", "Kangaskhanite", "Leftovers", "Mago Berry", "Mawilite", "Medichamite", "Scovillainite", "Starminite", "Steel Memory", "Oran Berry", "Rocky Helmet", "Shell Bell", "Sitrus Berry", "Tatsugirinite", "Wiki Berry"], "onValidateSet": JSFunction.new(PSFormatsList._f_onValidateSet_124, true)},
	{"name": "[Gen 8] Random Battle", "desc": "Randomized teams of level-balanced Pok&eacute;mon with sets that are generated to be competitively viable.", "mod": "gen8", "team": "random", "bestOfDefault": true, "ruleset": ["PotD", "Obtainable", "Species Clause", "HP Percentage Mod", "Cancel Mod", "Sleep Clause Mod", "Illusion Level Mod"]},
	{"name": "[Gen 8] Free-For-All Random Battle", "mod": "gen8", "team": "random", "gameType": "freeforall", "searchShow": false, "tournamentShow": false, "rated": false, "ruleset": ["Obtainable", "Species Clause", "HP Percentage Mod", "Cancel Mod", "Sleep Clause Mod", "Illusion Level Mod"]},
	{"name": "[Gen 8] Multi Random Battle", "mod": "gen8", "team": "random", "gameType": "multi", "searchShow": false, "tournamentShow": false, "rated": false, "ruleset": ["Max Team Size = 3", "Obtainable", "Species Clause", "HP Percentage Mod", "Cancel Mod", "Sleep Clause Mod", "Illusion Level Mod"]},
	{"name": "[Gen 8] Battle Factory", "desc": "Randomized teams of Pok&eacute;mon for a generated Smogon tier with sets that are competitively viable.", "mod": "gen8", "team": "randomFactory", "searchShow": false, "bestOfDefault": true, "ruleset": ["Standard", "Dynamax Clause"], "onBegin": JSFunction.new(PSFormatsList._f_onBegin_125, true)},
	{"name": "[Gen 8] BSS Factory", "desc": "Randomized 3v3 Singles featuring Pok&eacute;mon and movesets popular in Battle Stadium Singles.", "mod": "gen8", "team": "randomBSSFactory", "searchShow": false, "bestOfDefault": true, "ruleset": ["Flat Rules"]},
	{"name": "[Gen 8] Hackmons Cup", "desc": "Randomized teams of level-balanced Pok&eacute;mon with absolutely any ability, moves, and item.", "mod": "gen8", "team": "randomHC", "searchShow": false, "bestOfDefault": true, "ruleset": ["HP Percentage Mod", "Cancel Mod"], "banlist": ["Nonexistent"]},
	{"name": "[Gen 8] CAP 1v1", "desc": "Randomly generated 1v1-style teams only including Pok&eacute;mon made by the Create-A-Pok&eacute;mon Project.", "mod": "gen8", "team": "randomCAP1v1", "searchShow": false, "bestOfDefault": true, "ruleset": ["Picked Team Size = 1", "Max Team Size = 3", "Species Clause", "Team Preview", "HP Percentage Mod", "Cancel Mod", "Sleep Clause Mod", "Dynamax Clause"]},
	{"name": "[Gen 8 BDSP] Random Battle", "desc": "Randomized teams of level-balanced Pok&eacute;mon with sets that are generated to be competitively viable.", "mod": "gen8bdsp", "team": "random", "bestOfDefault": true, "searchShow": false, "ruleset": ["[Gen 8] Random Battle", "!PotD"]},
	{"name": "[Gen 7] Random Battle", "desc": "Randomized teams of level-balanced Pok&eacute;mon with sets that are generated to be competitively viable.", "mod": "gen7", "team": "random", "bestOfDefault": true, "ruleset": ["Obtainable", "Sleep Clause Mod", "HP Percentage Mod", "Cancel Mod", "Illusion Level Mod"]},
	{"name": "[Gen 7] Battle Factory", "desc": "Randomized teams of Pok&eacute;mon for a generated Smogon tier with sets that are competitively viable.", "mod": "gen7", "team": "randomFactory", "searchShow": false, "bestOfDefault": true, "ruleset": ["Obtainable", "Sleep Clause Mod", "Team Preview", "HP Percentage Mod", "Cancel Mod", "Mega Rayquaza Clause"], "onBegin": JSFunction.new(PSFormatsList._f_onBegin_126, true)},
	{"name": "[Gen 7] BSS Factory", "desc": "Randomized 3v3 Singles featuring Pok&eacute;mon and movesets popular in Battle Spot Singles.", "mod": "gen7", "team": "randomBSSFactory", "searchShow": false, "bestOfDefault": true, "ruleset": ["Flat Rules"]},
	{"name": "[Gen 7] Hackmons Cup", "desc": "Randomized teams of level-balanced Pok&eacute;mon with absolutely any ability, moves, and item.", "mod": "gen7", "team": "randomHC", "searchShow": false, "challengeShow": false, "ruleset": ["HP Percentage Mod", "Cancel Mod"], "banlist": ["Nonexistent"]},
	{"name": "[Gen 7 Let's Go] Random Battle", "mod": "gen7letsgo", "team": "random", "searchShow": false, "bestOfDefault": true, "ruleset": ["Obtainable", "HP Percentage Mod", "Cancel Mod", "Sleep Clause Mod"]},
	{"name": "[Gen 6] Random Battle", "mod": "gen6", "team": "random", "bestOfDefault": true, "ruleset": ["Obtainable", "Sleep Clause Mod", "HP Percentage Mod", "Cancel Mod", "Illusion Level Mod"]},
	{"name": "[Gen 6] Battle Factory", "desc": "Randomized teams of Pok&eacute;mon for a generated Smogon tier with sets that are competitively viable.", "mod": "gen6", "team": "randomFactory", "searchShow": false, "challengeShow": false, "ruleset": ["Obtainable", "Sleep Clause Mod", "Team Preview", "HP Percentage Mod", "Cancel Mod", "Mega Rayquaza Clause"], "onBegin": JSFunction.new(PSFormatsList._f_onBegin_127, true)},
	{"name": "[Gen 5] Random Battle", "mod": "gen5", "team": "random", "bestOfDefault": true, "ruleset": ["Obtainable", "Sleep Clause Mod", "HP Percentage Mod", "Cancel Mod", "Illusion Level Mod"]},
	{"name": "[Gen 4] Random Battle", "mod": "gen4", "team": "random", "bestOfDefault": true, "ruleset": ["Obtainable", "Sleep Clause Mod", "HP Percentage Mod", "Cancel Mod"]},
	{"name": "[Gen 3] Random Battle", "mod": "gen3", "team": "random", "bestOfDefault": true, "ruleset": ["Standard"]},
	{"name": "[Gen 2] Random Battle", "mod": "gen2", "team": "random", "bestOfDefault": true, "ruleset": ["Standard"]},
	{"name": "[Gen 1] Random Battle", "mod": "gen1", "team": "random", "bestOfDefault": true, "ruleset": ["Standard"]},
	{"name": "[Gen 1] Challenge Cup", "desc": "Randomized teams of level-balanced Pok&eacute;mon with absolutely any legal moves.", "mod": "gen1", "team": "randomCC", "searchShow": false, "challengeShow": false, "ruleset": ["Obtainable", "HP Percentage Mod", "Cancel Mod", "Desync Clause Mod", "Sleep Clause Mod", "Freeze Clause Mod"]},
	{"name": "[Gen 1] Hackmons Cup", "desc": "Randomized teams of level-balanced Pok&eacute;mon with absolutely any moves, types, and stats.", "mod": "gen1", "team": "randomHC", "searchShow": false, "challengeShow": false, "ruleset": ["HP Percentage Mod", "Cancel Mod", "Desync Clause Mod", "Sleep Clause Mod", "Freeze Clause Mod", "Team Type Preview"], "banlist": ["Nonexistent"], "onModifySpecies": JSFunction.new(PSFormatsList._f_onModifySpecies_128, true), "onSwitchIn": JSFunction.new(PSFormatsList._f_onSwitchIn_129, true)},
	{"section": "Past Gens OU", "column": 4},
	{"name": "[Gen 8] OU", "mod": "gen8", "ruleset": ["Standard", "Dynamax Clause"], "banlist": ["Uber", "AG", "Arena Trap", "Moody", "Power Construct", "Sand Veil", "Shadow Tag", "Snow Cloak", "King's Rock", "Baton Pass"]},
	{"name": "[Gen 7] OU", "mod": "gen7", "ruleset": ["Standard"], "banlist": ["Uber", "Arena Trap", "Power Construct", "Shadow Tag", "Baton Pass"]},
	{"name": "[Gen 6] OU", "mod": "gen6", "ruleset": ["Standard", "Evasion Abilities Clause"], "banlist": ["Uber", "Arena Trap", "Shadow Tag", "King's Rock", "Quick Claw", "Razor Fang", "Soul Dew", "Baton Pass", "Swagger"]},
	{"name": "[Gen 5] OU", "mod": "gen5", "ruleset": ["Standard", "Evasion Abilities Clause", "Sleep Moves Clause", "Gems Clause", "Baton Pass Stat Clause"], "banlist": ["Uber", "Arena Trap", "Drizzle ++ Swift Swim", "Drought ++ Chlorophyll", "Sand Rush", "Shadow Tag", "King's Rock", "Razor Fang", "Soul Dew", "Assist", "Swagger"]},
	{"name": "[Gen 4] OU", "mod": "gen4", "ruleset": ["Standard", "Evasion Abilities Clause", "Baton Pass Stat Trap Clause", "Freeze Clause Mod", "Sleep Moves Clause", "!Sleep Clause Mod"], "banlist": ["AG", "Uber", "Arena Trap", "Quick Claw", "Soul Dew", "Swagger"]},
	{"name": "[Gen 3] OU", "mod": "gen3", "ruleset": ["Standard", "One Boost Passer Clause", "Accuracy Trap Clause", "Freeze Clause Mod", "Speed Pass Clause"], "banlist": ["Uber", "Smeargle + Ingrain", "Sand Veil", "Soundproof", "Quick Claw", "Assist", "Baton Pass + Block", "Baton Pass + Mean Look", "Baton Pass + Spider Web", "Swagger"]},
	{"name": "[Gen 2] OU", "mod": "gen2", "ruleset": ["Standard"], "banlist": ["Uber", "Mean Look + Baton Pass", "Spider Web + Baton Pass"]},
	{"name": "[Gen 1] OU", "mod": "gen1", "ruleset": ["Standard"], "banlist": ["Uber"]},
	{"section": "Past Gens Doubles OU", "column": 4},
	{"name": "[Gen 8] Doubles OU", "mod": "gen8", "gameType": "doubles", "ruleset": ["Standard Doubles", "Dynamax Clause"], "banlist": ["DUber", "Power Construct", "Shadow Tag", "Swagger"]},
	{"name": "[Gen 7] Doubles OU", "mod": "gen7", "gameType": "doubles", "ruleset": ["Standard Doubles"], "banlist": ["DUber", "Power Construct", "Eevium Z", "Dark Void", "Swagger"]},
	{"name": "[Gen 6] Doubles OU", "mod": "gen6", "gameType": "doubles", "ruleset": ["Standard Doubles"], "banlist": ["DUber", "Soul Dew", "Dark Void", "Swagger"]},
	{"name": "[Gen 5] Doubles OU", "mod": "gen5", "gameType": "doubles", "searchShow": false, "ruleset": ["Standard", "Evasion Abilities Clause", "Sleep Clause Mod"], "banlist": ["DUber", "Shadow Tag", "Soul Dew", "Dark Void", "Gravity", "Swagger"]},
	{"name": "[Gen 4] Doubles OU", "mod": "gen4", "gameType": "doubles", "searchShow": false, "ruleset": ["Standard", "Evasion Abilities Clause"], "banlist": ["AG", "Uber", "Soul Dew", "Explosion", "Dark Void", "Self-Destruct", "Swagger", "Thunder Wave"], "unbanlist": ["Machamp", "Manaphy", "Mew", "Salamence", "Wobbuffet", "Wynaut"]},
	{"name": "[Gen 3] Doubles OU", "mod": "gen3", "gameType": "doubles", "searchShow": false, "ruleset": ["Standard", "!Switch Priority Clause Mod"], "banlist": ["Uber", "Quick Claw", "Soul Dew", "Explosion", "Self-Destruct", "Swagger"], "unbanlist": ["Wobbuffet", "Wynaut"]},
	{"section": "Sw/Sh Singles", "column": 4},
	{"name": "[Gen 8] Ubers", "mod": "gen8", "searchShow": false, "ruleset": ["Standard", "Dynamax Clause"], "banlist": ["AG", "Shadow Tag", "Baton Pass"]},
	{"name": "[Gen 8] UU", "mod": "gen8", "searchShow": false, "ruleset": ["[Gen 8] OU"], "banlist": ["OU", "UUBL", "Light Clay"]},
	{"name": "[Gen 8] RU", "mod": "gen8", "searchShow": false, "ruleset": ["[Gen 8] UU"], "banlist": ["UU", "RUBL"]},
	{"name": "[Gen 8] NU", "mod": "gen8", "searchShow": false, "ruleset": ["[Gen 8] RU"], "banlist": ["RU", "NUBL", "Drizzle", "Drought", "Slush Rush"]},
	{"name": "[Gen 8] PU", "mod": "gen8", "searchShow": false, "ruleset": ["[Gen 8] NU"], "banlist": ["NU", "PUBL"]},
	{"name": "[Gen 8] LC", "mod": "gen8", "searchShow": false, "ruleset": ["Little Cup", "Standard", "Dynamax Clause"], "banlist": ["Corsola-Galar", "Cutiefly", "Drifloon", "Gastly", "Gothita", "Magby", "Rufflet", "Scraggy", "Scyther", "Sneasel", "Swirlix", "Tangela", "Vulpix-Alola", "Woobat", "Zigzagoon-Base", "Chlorophyll", "Moody", "Baton Pass", "Sticky Web"]},
	{"name": "[Gen 8] Monotype", "desc": "All the Pok&eacute;mon on a team must share a type.", "mod": "gen8", "searchShow": false, "ruleset": ["Same Type Clause", "Standard", "Evasion Abilities Clause", "Dynamax Clause"], "banlist": ["Blaziken", "Calyrex-Ice", "Calyrex-Shadow", "Dialga", "Dracovish", "Eternatus", "Genesect", "Giratina", "Giratina-Origin", "Groudon", "Ho-Oh", "Kartana", "Kyogre", "Kyurem-Black", "Kyurem-White", "Landorus-Incarnate", "Lugia", "Lunala", "Magearna", "Marshadow", "Mewtwo", "Naganadel", "Necrozma-Dawn-Wings", "Necrozma-Dusk-Mane", "Palkia", "Pheromosa", "Rayquaza", "Reshiram", "Solgaleo", "Urshifu-Single-Strike", "Xerneas", "Yveltal", "Zacian", "Zacian-Crowned", "Zamazenta", "Zamazenta-Crowned", "Zekrom", "Zygarde-50%", "Moody", "Power Construct", "Shadow Tag", "Damp Rock", "Focus Band", "King's Rock", "Quick Claw", "Smooth Rock", "Terrain Extender", "Baton Pass"]},
	{"name": "[Gen 8] 1v1", "desc": "Bring three Pok&eacute;mon to Team Preview and choose one to battle.", "mod": "gen8", "searchShow": false, "ruleset": ["Picked Team Size = 1", "Max Team Size = 3", "Obtainable", "Species Clause", "Nickname Clause", "OHKO Clause", "Evasion Moves Clause", "Accuracy Moves Clause", "Team Preview", "HP Percentage Mod", "Cancel Mod", "Dynamax Clause", "Endless Battle Clause"], "banlist": ["Calyrex-Ice", "Calyrex-Shadow", "Cinderace", "Dialga", "Dragonite", "Eternatus", "Genesect", "Giratina", "Giratina-Origin", "Groudon", "Ho-Oh", "Jirachi", "Kyogre", "Kyurem-Black", "Kyurem-White", "Lugia", "Lunala", "Magearna", "Marshadow", "Melmetal", "Mew", "Mewtwo", "Mimikyu", "Necrozma", "Necrozma-Dawn-Wings", "Necrozma-Dusk-Mane", "Palkia", "Rayquaza", "Reshiram", "Sableye", "Snorlax", "Solgaleo", "Victini", "Xerneas", "Yveltal", "Zacian", "Zacian-Crowned", "Zamazenta", "Zamazenta-Crowned", "Zekrom", "Moody", "Power Construct", "Bright Powder", "Focus Band", "Focus Sash", "Lax Incense", "Quick Claw", "Hypnosis", "Perish Song", "Sing"]},
	{"name": "[Gen 8] Anything Goes", "mod": "gen8", "searchShow": false, "ruleset": ["Standard AG"]},
	{"name": "[Gen 8] ZU", "desc": "The unofficial usage-based tier below PU.", "mod": "gen8", "searchShow": false, "ruleset": ["[Gen 8] PU"], "banlist": ["PU", "ZUBL", "Damp Rock", "Grassy Seed"]},
	{"name": "[Gen 8] CAP", "desc": "The Create-A-Pok&eacute;mon project is a community dedicated to exploring and understanding the competitive Pok&eacute;mon metagame by designing, creating, and playtesting new Pok&eacute;mon concepts.", "mod": "gen8", "searchShow": false, "ruleset": ["[Gen 8] OU", "+CAP"], "banlist": ["Crucibellite"]},
	{"name": "[Gen 8] Battle Stadium Singles", "mod": "gen8", "searchShow": false, "bestOfDefault": true, "ruleset": ["Flat Rules", "!! Adjust Level = 50", "Min Source Gen = 8", "VGC Timer", "Limit Two Restricted"], "restricted": ["Restricted Legendary"]},
	{"name": "[Gen 8 BDSP] OU", "mod": "gen8bdsp", "searchShow": false, "ruleset": ["Standard", "Evasion Abilities Clause"], "banlist": ["Uber", "Arena Trap", "Drizzle", "Moody", "Shadow Tag", "King's Rock", "Razor Fang", "Baton Pass"]},
	{"name": "[Gen 8 BDSP] Ubers", "mod": "gen8bdsp", "searchShow": false, "ruleset": ["Standard"], "banlist": ["AG", "Baton Pass"]},
	{"name": "[Gen 8] Custom Game", "mod": "gen8", "searchShow": false, "debug": true, "battle": {"trunc": JS.trunc_}, "ruleset": ["Team Preview", "Cancel Mod", "Max Team Size = 24", "Max Move Count = 24", "Max Level = 9999", "Default Level = 100"]},
	{"section": "Sw/Sh Doubles", "column": 4},
	{"name": "[Gen 8] Doubles Ubers", "mod": "gen8", "gameType": "doubles", "searchShow": false, "ruleset": ["Standard Doubles", "!Gravity Sleep Clause"], "banlist": []},
	{"name": "[Gen 8] Doubles UU", "mod": "gen8", "gameType": "doubles", "searchShow": false, "ruleset": ["[Gen 8] Doubles OU"], "banlist": ["DOU", "DBL"]},
	{"name": "[Gen 8] VGC 2022", "mod": "gen8", "gameType": "doubles", "searchShow": false, "bestOfDefault": true, "ruleset": ["Flat Rules", "!! Adjust Level = 50", "Min Source Gen = 8", "VGC Timer", "Limit Two Restricted"], "restricted": ["Restricted Legendary"]},
	{"name": "[Gen 8] VGC 2021", "mod": "gen8", "gameType": "doubles", "searchShow": false, "bestOfDefault": true, "ruleset": ["Flat Rules", "!! Adjust Level = 50", "Min Source Gen = 8", "VGC Timer"]},
	{"name": "[Gen 8] VGC 2020", "mod": "gen8dlc1", "gameType": "doubles", "searchShow": false, "bestOfDefault": true, "ruleset": ["Flat Rules", "!! Adjust Level = 50", "Min Source Gen = 8", "VGC Timer"]},
	{"name": "[Gen 8 BDSP] Doubles OU", "mod": "gen8bdsp", "gameType": "doubles", "searchShow": false, "ruleset": ["Standard Doubles", "Evasion Abilities Clause", "Evasion Items Clause"], "banlist": ["DUber", "Dark Void"]},
	{"name": "[Gen 8] Doubles Custom Game", "mod": "gen8", "gameType": "doubles", "searchShow": false, "battle": {"trunc": JS.trunc_}, "debug": true, "ruleset": ["Team Preview", "Cancel Mod", "Max Team Size = 24", "Max Move Count = 24", "Max Level = 9999", "Default Level = 100"]},
	{"section": "US/UM Singles", "column": 4},
	{"name": "[Gen 7] Ubers", "mod": "gen7", "searchShow": false, "ruleset": ["Standard", "Mega Rayquaza Clause"], "banlist": ["Baton Pass", "Hypnosis + Gengarite"]},
	{"name": "[Gen 7] UU", "mod": "gen7", "searchShow": false, "ruleset": ["[Gen 7] OU"], "banlist": ["OU", "UUBL", "Drizzle", "Drought", "Kommonium Z", "Mewnium Z"]},
	{"name": "[Gen 7] RU", "mod": "gen7", "searchShow": false, "ruleset": ["[Gen 7] UU"], "banlist": ["UU", "RUBL", "Mimikyu", "Aurora Veil"], "unbanlist": ["Drought"]},
	{"name": "[Gen 7] NU", "mod": "gen7", "searchShow": false, "ruleset": ["[Gen 7] RU"], "banlist": ["RU", "NUBL", "Drought"]},
	{"name": "[Gen 7] PU", "mod": "gen7", "searchShow": false, "ruleset": ["[Gen 7] NU"], "banlist": ["NU", "PUBL"]},
	{"name": "[Gen 7] LC", "mod": "gen7", "searchShow": false, "ruleset": ["Little Cup", "Standard"], "banlist": ["Aipom", "Cutiefly", "Drifloon", "Gligar", "Gothita", "Meditite", "Misdreavus", "Murkrow", "Porygon", "Scyther", "Sneasel", "Swirlix", "Tangela", "Trapinch", "Vulpix-Base", "Vulpix-Alola", "Wingull", "Yanma", "Eevium Z", "Baton Pass", "Dragon Rage", "Sonic Boom", "Sticky Web", "Swagger"]},
	{"name": "[Gen 7] Monotype", "desc": "All the Pok&eacute;mon on a team must share a type.", "mod": "gen7", "searchShow": false, "ruleset": ["Same Type Clause", "Standard", "Evasion Abilities Clause"], "banlist": ["Aegislash", "Arceus", "Blaziken", "Darkrai", "Deoxys-Normal", "Deoxys-Attack", "Dialga", "Genesect", "Gengar-Mega", "Giratina", "Giratina-Origin", "Groudon", "Ho-Oh", "Hoopa-Unbound", "Kangaskhan-Mega", "Kartana", "Kyogre", "Kyurem-White", "Lucario-Mega", "Lugia", "Lunala", "Magearna", "Marshadow", "Mawile-Mega", "Medicham-Mega", "Metagross-Mega", "Mewtwo", "Naganadel", "Necrozma-Dawn-Wings", "Necrozma-Dusk-Mane", "Palkia", "Pheromosa", "Rayquaza", "Reshiram", "Salamence-Mega", "Shaymin-Sky", "Solgaleo", "Tapu Lele", "Xerneas", "Yveltal", "Zekrom", "Zygarde", "Battle Bond", "Shadow Tag", "Damp Rock", "Focus Band", "King's Rock", "Quick Claw", "Razor Fang", "Smooth Rock", "Terrain Extender", "Baton Pass", "Swagger"]},
	{"name": "[Gen 7] 1v1", "desc": "Bring three Pok&eacute;mon to Team Preview and choose one to battle.", "mod": "gen7", "searchShow": false, "ruleset": ["Picked Team Size = 1", "Max Team Size = 3", "Obtainable", "Species Clause", "Nickname Clause", "OHKO Clause", "Sleep Moves Clause", "Evasion Moves Clause", "Accuracy Moves Clause", "Team Preview", "HP Percentage Mod", "Cancel Mod", "Endless Battle Clause"], "banlist": ["Arceus", "Darkrai", "Deoxys-Normal", "Deoxys-Attack", "Deoxys-Defense", "Dialga", "Giratina", "Giratina-Origin", "Groudon", "Ho-Oh", "Kangaskhan-Mega", "Kyogre", "Kyurem-Black", "Kyurem-White", "Lugia", "Lunala", "Marshadow", "Mew", "Mewtwo", "Mimikyu", "Necrozma-Dawn-Wings", "Necrozma-Dusk-Mane", "Palkia", "Rayquaza", "Reshiram", "Salamence-Mega", "Shaymin-Sky", "Snorlax", "Solgaleo", "Tapu Koko", "Xerneas", "Yveltal", "Zekrom", "Moody", "Focus Sash", "Perish Song", "Swagger", "Detect + Fightinium Z"]},
	{"name": "[Gen 7] Anything Goes", "mod": "gen7", "searchShow": false, "ruleset": ["Standard AG"]},
	{"name": "[Gen 7] ZU", "desc": "The unofficial usage-based tier below PU.", "mod": "gen7", "searchShow": false, "ruleset": ["[Gen 7] PU"], "banlist": ["PU", "ZUBL"]},
	{"name": "[Gen 7] CAP", "desc": "The Create-A-Pok&eacute;mon project is a community dedicated to exploring and understanding the competitive Pok&eacute;mon metagame by designing, creating, and playtesting new Pok&eacute;mon concepts.", "mod": "gen7", "searchShow": false, "ruleset": ["[Gen 7] OU", "+CAP"]},
	{"name": "[Gen 7] Battle Spot Singles", "mod": "gen7", "searchShow": false, "bestOfDefault": true, "ruleset": ["Flat Rules", "Min Source Gen = 6"], "banlist": ["Battle Bond"]},
	{"name": "[Gen 7 Let's Go] OU", "mod": "gen7letsgo", "searchShow": false, "ruleset": ["Standard", "Sleep Moves Clause"], "banlist": ["Uber"]},
	{"name": "[Gen 7] Custom Game", "mod": "gen7", "searchShow": false, "debug": true, "battle": {"trunc": JS.trunc_}, "ruleset": ["Team Preview", "Cancel Mod", "Max Team Size = 24", "Max Move Count = 24", "Max Level = 9999", "Default Level = 100"]},
	{"section": "US/UM Doubles", "column": 4},
	{"name": "[Gen 7] Doubles UU", "mod": "gen7", "gameType": "doubles", "searchShow": false, "ruleset": ["[Gen 7] Doubles OU"], "banlist": ["DOU", "DBL"]},
	{"name": "[Gen 7] VGC 2019", "mod": "gen7", "gameType": "doubles", "searchShow": false, "bestOfDefault": true, "ruleset": ["Flat Rules", "!! Adjust Level = 50", "Min Source Gen = 7", "VGC Timer", "Limit Two Restricted"], "restricted": ["Restricted Legendary"], "banlist": ["Unown", "Battle Bond"]},
	{"name": "[Gen 7] VGC 2018", "mod": "gen7", "gameType": "doubles", "searchShow": false, "bestOfDefault": true, "ruleset": ["Flat Rules", "!! Adjust Level = 50", "Min Source Gen = 7", "VGC Timer", "!! Timer Starting = 300"], "banlist": ["Oranguru + Symbiosis", "Passimian + Defiant", "Unown", "Custap Berry", "Enigma Berry", "Jaboca Berry", "Micle Berry", "Rowap Berry", "Battle Bond"]},
	{"name": "[Gen 7] VGC 2017", "mod": "gen7sm", "gameType": "doubles", "searchShow": false, "bestOfDefault": true, "ruleset": ["Flat Rules", "Old Alola Pokedex", "!! Adjust Level = 50", "Min Source Gen = 7", "VGC Timer", "!! Timer Starting = 900"], "banlist": ["Mega", "Custap Berry", "Enigma Berry", "Jaboca Berry", "Micle Berry", "Rowap Berry"]},
	{"name": "[Gen 7] Battle Spot Doubles", "mod": "gen7", "gameType": "doubles", "searchShow": false, "bestOfDefault": true, "ruleset": ["Flat Rules", "Min Source Gen = 6"], "banlist": ["Battle Bond"]},
	{"name": "[Gen 7 Let's Go] Doubles OU", "mod": "gen7letsgo", "gameType": "doubles", "searchShow": false, "ruleset": ["Standard Doubles", "Sleep Clause Mod"], "banlist": ["DUber"]},
	{"name": "[Gen 7] Doubles Custom Game", "mod": "gen7", "gameType": "doubles", "searchShow": false, "battle": {"trunc": JS.trunc_}, "debug": true, "ruleset": ["Team Preview", "Cancel Mod", "Max Team Size = 24", "Max Move Count = 24", "Max Level = 9999", "Default Level = 100"]},
	{"section": "OR/AS Singles", "column": 4},
	{"name": "[Gen 6] Ubers", "mod": "gen6", "searchShow": false, "ruleset": ["Standard", "Mega Rayquaza Clause"], "banlist": ["Baton Pass", "Swagger"]},
	{"name": "[Gen 6] UU", "mod": "gen6", "searchShow": false, "ruleset": ["Standard"], "banlist": ["Uber", "OU", "UUBL", "Arena Trap", "Drizzle", "Drought", "Shadow Tag", "Soul Dew", "Baton Pass", "Swagger"]},
	{"name": "[Gen 6] RU", "mod": "gen6", "searchShow": false, "ruleset": ["[Gen 6] UU"], "banlist": ["UU", "RUBL"]},
	{"name": "[Gen 6] NU", "mod": "gen6", "searchShow": false, "ruleset": ["[Gen 6] RU"], "banlist": ["RU", "NUBL"]},
	{"name": "[Gen 6] PU", "mod": "gen6", "searchShow": false, "ruleset": ["[Gen 6] NU"], "banlist": ["NU", "PUBL", "Chatter"]},
	{"name": "[Gen 6] LC", "mod": "gen6", "searchShow": false, "ruleset": ["Standard", "Little Cup", "Pomeg Glitch Clause"], "banlist": ["Drifloon", "Gligar", "Meditite", "Misdreavus", "Murkrow", "Scyther", "Sneasel", "Swirlix", "Tangela", "Yanma", "Baton Pass", "Dragon Rage", "Sonic Boom", "Swagger"]},
	{"name": "[Gen 6] Monotype", "desc": "All the Pok&eacute;mon on a team must share a type.", "mod": "gen6", "searchShow": false, "ruleset": ["Standard", "Evasion Abilities Clause", "Same Type Clause"], "banlist": ["Aegislash", "Altaria-Mega", "Arceus", "Blaziken", "Darkrai", "Deoxys-Normal", "Deoxys-Attack", "Deoxys-Speed", "Dialga", "Genesect", "Gengar-Mega", "Giratina", "Giratina-Origin", "Greninja", "Groudon", "Ho-Oh", "Hoopa-Unbound", "Kangaskhan-Mega", "Keldeo", "Kyogre", "Kyurem-White", "Lucario-Mega", "Lugia", "Mawile-Mega", "Medicham-Mega", "Metagross-Mega", "Mewtwo", "Palkia", "Rayquaza", "Reshiram", "Sableye-Mega", "Salamence-Mega", "Shaymin-Sky", "Slowbro-Mega", "Talonflame", "Xerneas", "Yveltal", "Zekrom", "Shadow Tag", "Damp Rock", "Focus Band", "King's Rock", "Quick Claw", "Razor Fang", "Smooth Rock", "Soul Dew", "Baton Pass", "Swagger"]},
	{"name": "[Gen 6] 1v1", "desc": "Bring three Pok&eacute;mon to Team Preview and choose one to battle.", "mod": "gen6", "searchShow": false, "ruleset": ["Max Team Size = 3", "Picked Team Size = 1", "Obtainable", "Nickname Clause", "OHKO Clause", "Evasion Moves Clause", "Accuracy Moves Clause", "Endless Battle Clause", "HP Percentage Mod", "Cancel Mod", "Team Preview"], "banlist": ["Arceus", "Charizard-Mega-X", "Charizard-Mega-Y", "Deoxys-Normal", "Deoxys-Attack", "Deoxys-Defense", "Dialga", "Giratina", "Giratina-Origin", "Groudon", "Ho-Oh", "Kangaskhan-Mega", "Kyogre", "Kyurem-White", "Lugia", "Mew", "Mewtwo", "Palkia", "Rayquaza", "Reshiram", "Salamence-Mega", "Shaymin-Sky", "Snorlax", "Xerneas", "Yveltal", "Zekrom", "Moody", "Focus Sash", "Soul Dew", "Dark Void", "Grass Whistle", "Hypnosis", "Perish Song", "Sing", "Sleep Powder", "Swagger", "Yawn"]},
	{"name": "[Gen 6] Anything Goes", "mod": "gen6", "searchShow": false, "ruleset": ["Standard AG"]},
	{"name": "[Gen 6] ZU", "mod": "gen6", "searchShow": false, "ruleset": ["[Gen 6] PU"], "banlist": ["PU", "ZUBL", "Light Clay"]},
	{"name": "[Gen 6] CAP", "desc": "The Create-A-Pok&eacute;mon project is a community dedicated to exploring and understanding the competitive Pok&eacute;mon metagame by designing, creating, and playtesting new Pok&eacute;mon concepts.", "mod": "gen6", "searchShow": false, "ruleset": ["[Gen 6] OU", "+CAP"], "banlist": ["Cawmodore"]},
	{"name": "[Gen 6] Battle Spot Singles", "mod": "gen6", "searchShow": false, "bestOfDefault": true, "ruleset": ["Flat Rules", "Min Source Gen = 6"], "banlist": ["Soul Dew"]},
	{"name": "[Gen 6] Custom Game", "mod": "gen6", "searchShow": false, "debug": true, "battle": {"trunc": JS.trunc_}, "ruleset": ["Team Preview", "Cancel Mod", "Max Team Size = 24", "Max Move Count = 24", "Max Level = 9999", "Default Level = 100"]},
	{"section": "OR/AS Doubles/Triples", "column": 4},
	{"name": "[Gen 6] VGC 2016", "mod": "gen6", "gameType": "doubles", "searchShow": false, "bestOfDefault": true, "ruleset": ["Flat Rules", "Min Source Gen = 6", "Limit Two Restricted"], "restricted": ["Restricted Legendary"], "banlist": ["Soul Dew"]},
	{"name": "[Gen 6] VGC 2015", "mod": "gen6", "gameType": "doubles", "searchShow": false, "bestOfDefault": true, "ruleset": ["Flat Rules", "Min Source Gen = 6"], "banlist": ["Soul Dew", "Articuno + Snow Cloak", "Zapdos + Static", "Moltres + Flame Body", "Dragonite + Barrier"]},
	{"name": "[Gen 6] VGC 2014", "mod": "gen6xy", "gameType": "doubles", "searchShow": false, "bestOfDefault": true, "ruleset": ["Flat Rules", "Kalos Pokedex", "Min Source Gen = 6"]},
	{"name": "[Gen 6] Battle Spot Doubles", "mod": "gen6", "gameType": "doubles", "searchShow": false, "bestOfDefault": true, "ruleset": ["Flat Rules", "Min Source Gen = 6"], "banlist": ["Soul Dew"]},
	{"name": "[Gen 6] Doubles Custom Game", "mod": "gen6", "gameType": "doubles", "searchShow": false, "battle": {"trunc": JS.trunc_}, "debug": true, "ruleset": ["Team Preview", "Cancel Mod", "Max Team Size = 24", "Max Move Count = 24", "Max Level = 9999", "Default Level = 100"]},
	{"name": "[Gen 6] Battle Spot Triples", "mod": "gen6", "gameType": "triples", "searchShow": false, "ruleset": ["Flat Rules", "Min Source Gen = 6"]},
	{"name": "[Gen 6] Triples Custom Game", "mod": "gen6", "gameType": "triples", "searchShow": false, "battle": {"trunc": JS.trunc_}, "debug": true, "ruleset": ["Team Preview", "Cancel Mod", "Max Team Size = 24", "Max Move Count = 24", "Max Level = 9999", "Default Level = 100"]},
	{"section": "B2/W2 Singles", "column": 4},
	{"name": "[Gen 5] Ubers", "mod": "gen5", "searchShow": false, "ruleset": ["Standard", "Sleep Clause Mod"]},
	{"name": "[Gen 5] UU", "mod": "gen5", "searchShow": false, "ruleset": ["Standard", "Evasion Abilities Clause", "Sleep Clause Mod"], "banlist": ["Uber", "OU", "UUBL", "Arena Trap", "Drought", "Sand Stream", "Snow Warning", "Prankster + Assist", "Prankster + Copycat", "Baton Pass", "Swagger"]},
	{"name": "[Gen 5] RU", "mod": "gen5", "searchShow": false, "ruleset": ["[Gen 5] UU", "Baton Pass Clause", "!Sleep Clause Mod", "Sleep Moves Clause"], "banlist": ["UU", "RUBL", "Shadow Tag", "Assist", "Shell Smash + Baton Pass"], "unbanlist": ["Prankster + Copycat", "Baton Pass"]},
	{"name": "[Gen 5] NU", "mod": "gen5", "searchShow": false, "ruleset": ["[Gen 5] RU", "!Sleep Moves Clause", "Sleep Clause Mod"], "banlist": ["RU", "NUBL", "Copycat"]},
	{"name": "[Gen 5] PU", "mod": "gen5", "searchShow": false, "ruleset": ["[Gen 5] NU", "Sleep Moves Clause"], "banlist": ["NU", "PUBL", "Damp Rock"]},
	{"name": "[Gen 5] Monotype", "desc": "All the Pok&eacute;mon on a team must share a type.", "mod": "gen5", "searchShow": false, "ruleset": ["[Gen 5] OU", "Same Type Clause", "!Gems Clause"], "banlist": ["Latios"], "unbanlist": ["Cloyster"]},
	{"name": "[Gen 5] LC", "mod": "gen5", "searchShow": false, "ruleset": ["Standard", "Little Cup", "Pomeg Glitch Clause", "Sleep Moves Clause"], "banlist": ["Gligar", "Meditite", "Misdreavus", "Murkrow", "Scraggy", "Scyther", "Sneasel", "Tangela", "Vulpix", "Yanma", "Sand Rush", "Sand Veil", "Berry Juice", "Soul Dew", "Baton Pass", "Dragon Rage", "Sonic Boom", "Swagger"]},
	{"name": "[Gen 5] 1v1", "desc": "Bring three Pok&eacute;mon to Team Preview and choose one to battle.", "mod": "gen5", "searchShow": false, "ruleset": ["Picked Team Size = 1", "Max Team Size = 3", "Standard", "Baton Pass Clause", "Accuracy Moves Clause", "Sleep Moves Clause"], "banlist": ["Arceus", "Blaziken", "Cottonee", "Darkrai", "Deoxys", "Dialga", "Dragonite", "Giratina", "Groudon", "Ho-Oh", "Jirachi", "Kyogre", "Kyurem-Black", "Kyurem-White", "Lugia", "Mew", "Mewtwo", "Palkia", "Rayquaza", "Reshiram", "Shaymin-Sky", "Thundurus-Incarnate", "Togekiss", "Victini", "Whimsicott", "Zekrom", "Focus Band", "Focus Sash", "Quick Claw", "Soul Dew", "Perish Song", "Swagger"]},
	{"name": "[Gen 5] CAP", "desc": "The Create-A-Pok&eacute;mon project is a community dedicated to exploring and understanding the competitive Pok&eacute;mon metagame by designing, creating, and playtesting new Pok&eacute;mon concepts.", "mod": "gen5", "searchShow": false, "ruleset": ["[Gen 5] OU", "+CAP"], "banlist": ["Cawmodore"]},
	{"name": "[Gen 5] ZU", "mod": "gen5", "searchShow": false, "ruleset": ["[Gen 5] PU"], "banlist": ["PU", "ZUBL", "King's Rock", "Quick Claw", "Razor Fang", "Baton Pass"], "unbanlist": ["Damp Rock"]},
	{"name": "[Gen 5] GBU Singles", "mod": "gen5", "searchShow": false, "bestOfDefault": true, "ruleset": ["Flat Rules"], "banlist": ["Chatot", "Dark Void", "Sky Drop", "Soul Dew"]},
	{"name": "[Gen 5] Custom Game", "mod": "gen5", "searchShow": false, "debug": true, "battle": {"trunc": JS.trunc_}, "ruleset": ["Team Preview", "Cancel Mod", "Max Team Size = 24", "Max Move Count = 24", "Max Level = 9999", "Default Level = 100"]},
	{"section": "B2/W2 Doubles", "column": 4},
	{"name": "[Gen 5] VGC 2013", "mod": "gen5", "gameType": "doubles", "searchShow": false, "bestOfDefault": true, "ruleset": ["Flat Rules"], "banlist": ["Chatot", "Dark Void", "Sky Drop", "Soul Dew"]},
	{"name": "[Gen 5] VGC 2012", "mod": "gen5bw1", "gameType": "doubles", "searchShow": false, "bestOfDefault": true, "ruleset": ["Flat Rules"], "banlist": ["Dark Void", "Sky Drop"]},
	{"name": "[Gen 5] VGC 2011", "mod": "gen5bw1", "gameType": "doubles", "searchShow": false, "bestOfDefault": true, "ruleset": ["Flat Rules", "Old Unova Pokedex"], "banlist": ["Sky Drop", "Belue Berry", "Durin Berry", "Nomel Berry", "Rabuta Berry", "Spelon Berry", "Watmel Berry"]},
	{"name": "[Gen 5] Doubles Custom Game", "mod": "gen5", "gameType": "doubles", "searchShow": false, "debug": true, "battle": {"trunc": JS.trunc_}, "ruleset": ["Team Preview", "Cancel Mod", "Max Team Size = 24", "Max Move Count = 24", "Max Level = 9999", "Default Level = 100"]},
	{"name": "[Gen 5] Triples Custom Game", "mod": "gen5", "gameType": "triples", "searchShow": false, "debug": true, "battle": {"trunc": JS.trunc_}, "ruleset": ["Team Preview", "Cancel Mod"]},
	{"section": "DPP Singles", "column": 4},
	{"name": "[Gen 4] Ubers", "mod": "gen4", "searchShow": false, "ruleset": ["Standard"], "banlist": ["AG"]},
	{"name": "[Gen 4] NU", "mod": "gen4", "searchShow": false, "ruleset": ["[Gen 4] UU", "Baton Pass Clause", "!Sleep Moves Clause", "Sleep Clause Mod"], "banlist": ["UU", "NUBL"], "unbanlist": ["Sand Veil", "Baton Pass"]},
	{"name": "[Gen 4] LC", "mod": "gen4", "searchShow": false, "ruleset": ["Standard", "Little Cup", "Pomeg Glitch Clause", "Evasion Abilities Clause", "Sleep Moves Clause"], "banlist": ["Meditite", "Misdreavus", "Murkrow", "Scyther", "Sneasel", "Tangela", "Yanma", "Berry Juice", "Deep Sea Tooth", "Dragon Rage", "Sonic Boom", "Swagger"]},
	{"name": "[Gen 4] Anything Goes", "mod": "gen4", "searchShow": false, "ruleset": ["Standard AG"]},
	{"name": "[Gen 4] 1v1", "desc": "Bring three Pok&eacute;mon to Team Preview and choose one to battle.", "mod": "gen4", "searchShow": false, "ruleset": ["Picked Team Size = 1", "Max Team Size = 3", "Standard", "Accuracy Moves Clause", "Sleep Moves Clause", "Team Preview"], "banlist": ["Arceus", "Clefable", "Darkrai", "Deoxys-Attack", "Deoxys-Normal", "Deoxys-Defense", "Deoxys-Speed", "Dialga", "Garchomp", "Giratina", "Groudon", "Ho-Oh", "Jirachi", "Kyogre", "Latias", "Latios", "Lugia", "Machamp", "Manaphy", "Mew", "Mewtwo", "Palkia", "Porygon-Z", "Rayquaza", "Salamence", "Shaymin", "Shaymin-Sky", "Snorlax", "Togekiss", "Focus Band", "Focus Sash", "Quick Claw", "Soul Dew", "Destiny Bond", "Explosion", "Perish Song", "Self-Destruct"]},
	{"name": "[Gen 4] CAP", "desc": "The Create-A-Pok&eacute;mon project is a community dedicated to exploring and understanding the competitive Pok&eacute;mon metagame by designing, creating, and playtesting new Pok&eacute;mon concepts.", "mod": "gen4", "searchShow": false, "ruleset": ["[Gen 4] OU", "+CAP"]},
	{"name": "[Gen 4] PU", "mod": "gen4", "searchShow": false, "ruleset": ["[Gen 4] NU", "!Baton Pass Clause"], "banlist": ["NU", "PUBL", "Baton Pass"]},
	{"name": "[Gen 4] ZU", "mod": "gen4", "searchShow": false, "ruleset": ["[Gen 4] PU", "Baton Pass Clause"], "banlist": ["PU", "ZUBL", "Damp Rock"], "unbanlist": ["Baton Pass"]},
	{"name": "[Gen 4] Platinum OU", "desc": "A time capsule metagame that reflects the state of [Gen 4] OU before the release of Pok&eacute;mon HeartGold and SoulSilver.", "mod": "gen4pt", "searchShow": false, "ruleset": ["Standard"], "banlist": ["AG", "Uber", "Soul Dew"], "unbanlist": ["Acupressure", "King's Rock", "Razor Fang", "Bright Powder", "Lax Incense"]},
	{"name": "[Gen 4] Custom Game", "mod": "gen4", "searchShow": false, "debug": true, "battle": {"trunc": JS.trunc_}, "ruleset": ["Cancel Mod", "Max Team Size = 24", "Max Move Count = 24", "Max Level = 9999", "Default Level = 100"]},
	{"section": "DPP Doubles", "column": 4},
	{"name": "[Gen 4] VGC 2010", "mod": "gen4", "gameType": "doubles", "searchShow": false, "bestOfDefault": true, "ruleset": ["Flat Rules"], "restricted": ["Restricted Legendary"], "banlist": ["Soul Dew"], "onValidateTeam": JSFunction.new(PSFormatsList._f_onValidateTeam_130, true), "onChooseTeam": JSFunction.new(PSFormatsList._f_onChooseTeam_131, true)},
	{"name": "[Gen 4] VGC 2009", "mod": "gen4pt", "gameType": "doubles", "bestOfDefault": true, "searchShow": false, "ruleset": ["Flat Rules", "! Adjust Level Down", "Max Level = 50"], "banlist": ["Tyranitar", "Rotom", "Judgment", "Soul Dew"]},
	{"name": "[Gen 4] Doubles Custom Game", "mod": "gen4", "gameType": "doubles", "searchShow": false, "debug": true, "battle": {"trunc": JS.trunc_}, "ruleset": ["Cancel Mod", "Max Team Size = 24", "Max Move Count = 24", "Max Level = 9999", "Default Level = 100"]},
	{"section": "Past Generations", "column": 4},
	{"name": "[Gen 3] Ubers", "mod": "gen3", "searchShow": false, "ruleset": ["Standard", "Deoxys Camouflage Clause Mod", "One Baton Pass Clause"], "banlist": ["Wobbuffet + Leftovers", "Wynaut + Leftovers", "Baton Pass"]},
	{"name": "[Gen 3] RU", "mod": "gen3", "searchShow": false, "ruleset": ["Standard"], "banlist": ["Uber", "OU", "UUBL", "UU", "RUBL", "Glalie", "Smeargle + Ingrain", "Arena Trap", "Baton Pass", "Swagger"]},
	{"name": "[Gen 3] UU", "mod": "gen3", "searchShow": false, "ruleset": ["Standard"], "banlist": ["Uber", "OU", "UUBL", "Smeargle + Ingrain", "Arena Trap", "Baton Pass", "Swagger"]},
	{"name": "[Gen 3] NU", "mod": "gen3", "searchShow": false, "ruleset": ["Standard", "One Boost Passer Clause"], "banlist": ["Uber", "OU", "UUBL", "UU", "RUBL", "RU", "NUBL", "Smeargle + Ingrain"]},
	{"name": "[Gen 3] PU", "mod": "gen3", "searchShow": false, "ruleset": ["Standard", "Baton Pass Stat Clause"], "banlist": ["Uber", "OU", "UUBL", "UU", "RUBL", "RU", "NUBL", "NU", "PUBL", "Baton Pass + Substitute"]},
	{"name": "[Gen 3] 1v1", "desc": "Bring three Pok&eacute;mon to Team Preview and choose one to battle.", "mod": "gen3", "searchShow": false, "ruleset": ["Picked Team Size = 1", "Max Team Size = 3", "Standard", "Accuracy Moves Clause", "Sleep Moves Clause", "Team Preview"], "banlist": ["Clefable", "Deoxys", "Deoxys-Attack", "Deoxys-Defense", "Deoxys-Speed", "Groudon", "Ho-Oh", "Kyogre", "Latias", "Latios", "Lugia", "Mew", "Mewtwo", "Rayquaza", "Slaking", "Snorlax", "Suicune", "Zapdos", "Destiny Bond", "Explosion", "Perish Song", "Self-Destruct", "Focus Band", "King's Rock", "Quick Claw"]},
	{"name": "[Gen 3] UUBL", "mod": "gen3", "searchShow": false, "ruleset": ["Standard", "One Boost Passer Clause", "Accuracy Moves Clause", "Freeze Clause Mod", "Speed Pass Clause"], "banlist": ["Uber", "OU", "Smeargle + Ingrain", "Baton Pass + Block", "Baton Pass + Mean Look", "Baton Pass + Spider Web", "Assist", "Confuse Ray", "Supersonic", "Swagger", "Sweet Kiss", "Flail", "Reversal", "Flatter", "Teeter Dance", "King's Rock", "Quick Claw"], "unbanlist": ["Regice", "Porygon2", "Sand Veil"]},
	{"name": "[Gen 3] ZU", "mod": "gen3", "searchShow": false, "ruleset": ["Standard", "Sleep Moves Clause", "Baton Pass Stat Trap Clause"], "banlist": ["Uber", "OU", "UUBL", "UU", "RUBL", "RU", "NUBL", "NU", "PUBL", "PU", "ZUBL", "Swagger", "Baton Pass + Substitute"]},
	{"name": "[Gen 3] LC", "mod": "gen3", "searchShow": false, "ruleset": ["Standard", "Little Cup", "Pomeg Glitch Clause", "Sleep Moves Clause", "Accuracy Moves Clause"], "banlist": ["Abra", "Chansey", "Diglett", "Meditite", "Omanyte", "Porygon", "Scyther", "Wynaut", "Zigzagoon", "Deep Sea Tooth", "Baton Pass", "Dragon Rage", "Sonic Boom", "Swagger", "Thunder Wave"]},
	{"name": "[Gen 3] FRLG OU", "mod": "gen3frlg", "searchShow": false, "ruleset": ["Standard", "One Boost Passer Clause", "Freeze Clause Mod"], "banlist": ["Uber", "Sand Veil", "King's Rock"]},
	{"name": "[Gen 3] ADV 200", "mod": "gen3rs", "searchShow": false, "ruleset": ["Standard", "One Boost Passer Clause"], "banlist": ["Uber", "Swagger"]},
	{"name": "[Gen 3] ADV 200 Doubles", "mod": "gen3rs", "gameType": "doubles", "searchShow": false, "ruleset": ["Standard", "!Switch Priority Clause Mod"], "banlist": ["Uber", "Quick Claw", "Soul Dew", "Swagger"]},
	{"name": "[Gen 3] Orre Colosseum", "mod": "gen3colosseum", "searchShow": false, "gameType": "doubles", "ruleset": ["Obtainable", "Team Preview", "Species Clause", "Stadium Sleep Clause", "Freeze Clause Mod", "Max Team Size = 6", "VGC Timer", "Nickname Clause", "Beat Up Nicknames Mod", "Endless Battle Clause", "Cancel Mod", "Picked Team Size = 4", "Exact HP Mod", "Item Clause = 1", "Open Team Sheets"], "banlist": ["Restricted Legendary", "Mythical", "Soul Dew"], "bestOfDefault": true, "onBegin": JSFunction.new(PSFormatsList._f_onBegin_132, true)},
	{"name": "[Gen 3] Hoenn Stadium", "threads": ["&bullet; <a href=\"https://www.smogon.com/forums/threads/3687813/\">ADV Sample Teams</a>", "&bullet; <a href=\"https://www.smogon.com/forums/threads/orre-colosseum-now-playable.3698894/\"> Orre Colosseum</a>", "&bullet; <a href-\"https://discord.gg/cSZE6MZX5Q\">Join the discord server</a>"], "mod": "gen3colosseum", "searchShow": false, "gameType": "singles", "ruleset": ["Obtainable", "Team Preview", "Species Clause", "Stadium Sleep Clause", "Freeze Clause Mod", "Max Team Size = 6", "VGC Timer", "Nickname Clause", "Beat Up Nicknames Mod", "Endless Battle Clause", "Cancel Mod", "Picked Team Size = 3", "Exact HP Mod", "Item Clause = 1", "Open Team Sheets"], "banlist": ["Soul Dew", "Restricted Legendary", "Mythical", "Wobbuffet + Leftovers", "Wynaut + Leftovers"], "restricted": [], "bestOfDefault": true, "onBegin": JSFunction.new(PSFormatsList._f_onBegin_133, true)},
	{"name": "[Gen 3] Custom Game", "mod": "gen3", "searchShow": false, "debug": true, "battle": {"trunc": JS.trunc_}, "ruleset": ["HP Percentage Mod", "Cancel Mod", "Max Team Size = 24", "Max Move Count = 24", "Max Level = 9999", "Default Level = 100"]},
	{"name": "[Gen 3] Doubles Custom Game", "mod": "gen3", "gameType": "doubles", "searchShow": false, "debug": true, "ruleset": ["HP Percentage Mod", "Cancel Mod", "Max Team Size = 24", "Max Move Count = 24", "Max Level = 9999", "Default Level = 100"]},
	{"name": "[Gen 2] Ubers", "mod": "gen2", "searchShow": false, "ruleset": ["Standard"]},
	{"name": "[Gen 2] UU", "mod": "gen2", "searchShow": false, "ruleset": ["[Gen 2] OU"], "banlist": ["OU", "UUBL", "Agility + Baton Pass"], "unbanlist": ["Mean Look + Baton Pass", "Spider Web + Baton Pass"]},
	{"name": "[Gen 2] NU", "mod": "gen2", "searchShow": false, "ruleset": ["[Gen 2] UU"], "banlist": ["UU", "NUBL", "Swagger"], "unbanlist": ["Agility + Baton Pass"]},
	{"name": "[Gen 2] PU", "mod": "gen2", "searchShow": false, "ruleset": ["[Gen 2] NU"], "banlist": ["NU", "PUBL", "Baton Pass + Mean Look", "Baton Pass + Spider Web"], "unbanlist": ["Swagger"]},
	{"name": "[Gen 2] 1v1", "mod": "gen2", "searchShow": false, "ruleset": ["Picked Team Size = 1", "Max Team Size = 3", "Standard", "Accuracy Moves Clause", "Sleep Moves Clause", "Team Preview"], "banlist": ["Alakazam", "Celebi", "Clefable", "Ho-Oh", "Lugia", "Mew", "Mewtwo", "Snorlax", "Zapdos", "Berserk Gene", "Focus Band", "King's Rock", "Quick Claw", "Attract", "Destiny Bond", "Explosion", "Perish Song", "Present", "Self-Destruct", "Confuse Ray", "Supersonic", "Swagger", "Sweet Kiss"]},
	{"name": "[Gen 2] ZU", "mod": "gen2", "searchShow": false, "ruleset": ["[Gen 2] PU"], "banlist": ["PU", "ZUBL", "Baton Pass + Mean Look", "Baton Pass + Spider Web"], "unbanlist": ["Baton Pass"]},
	{"name": "[Gen 2] NC 2000", "mod": "gen2stadium2", "bestOfDefault": true, "searchShow": false, "ruleset": ["Picked Team Size = 3", "Min Level = 50", "Max Level = 55", "Max Total Level = 155", "Obtainable", "Stadium Sleep Clause", "Freeze Clause Mod", "Species Clause", "Item Clause = 1", "Endless Battle Clause", "Cancel Mod", "Event Moves Clause", "Nickname Clause", "Beat Up Nicknames Mod", "Team Preview"], "banlist": ["Uber"]},
	{"name": "[Gen 2] Stadium OU", "mod": "gen2stadium2", "searchShow": false, "ruleset": ["Standard"], "banlist": ["Uber"]},
	{"name": "[Gen 2] Custom Game", "mod": "gen2", "searchShow": false, "debug": true, "battle": {"trunc": JS.trunc_}, "ruleset": ["HP Percentage Mod", "Cancel Mod", "Max Team Size = 24", "Max Move Count = 24", "Max Level = 9999", "Default Level = 100"]},
	{"name": "[Gen 1] Ubers", "mod": "gen1", "searchShow": false, "ruleset": ["Standard"]},
	{"name": "[Gen 1] UU", "mod": "gen1", "searchShow": false, "ruleset": ["[Gen 1] OU"], "banlist": ["OU", "UUBL", "Bind", "Clamp", "Confuse Ray", "Fire Spin", "Supersonic", "Wrap"]},
	{"name": "[Gen 1] NU", "mod": "gen1", "searchShow": false, "ruleset": ["[Gen 1] UU"], "banlist": ["UU", "NUBL"]},
	{"name": "[Gen 1] PU", "mod": "gen1", "searchShow": false, "ruleset": ["[Gen 1] NU"], "banlist": ["NU", "PUBL"]},
	{"name": "[Gen 1] ZU", "mod": "gen1", "searchShow": false, "ruleset": ["[Gen 1] PU"], "banlist": ["PU", "ZUBL"]},
	{"name": "[Gen 1] LC", "mod": "gen1", "searchShow": false, "ruleset": ["Little Cup", "Standard", "!Max Level", "Adjust Level = 5", "Sleep Moves Clause", "Accuracy Moves Clause"], "banlist": ["Dragon Rage", "Fire Spin", "Sonic Boom", "Wrap"]},
	{"name": "[Gen 1] 1v1", "mod": "gen1", "searchShow": false, "ruleset": ["Picked Team Size = 1", "Max Team Size = 3", "Standard", "Accuracy Moves Clause", "Sleep Moves Clause", "Team Preview"], "banlist": ["Mew", "Mewtwo", "Bind", "Clamp", "Explosion", "Fire Spin", "Self-Destruct", "Wrap"]},
	{"name": "[Gen 1] NC 1997", "mod": "gen1jpn", "bestOfDefault": true, "searchShow": false, "ruleset": ["Picked Team Size = 3", "Min Level = 50", "Max Level = 55", "Max Total Level = 155", "Obtainable", "Team Preview", "Stadium Sleep Clause", "Species Clause", "Nickname Clause", "Cancel Mod", "NC 1997 Move Legality"], "banlist": ["Uber"]},
	{"name": "[Gen 1] Japanese OU", "desc": "Generation 1 with Japanese battle mechanics.", "mod": "gen1jpn", "searchShow": false, "ruleset": ["Standard"], "banlist": ["Uber"]},
	{"name": "[Gen 1] Stadium OU", "mod": "gen1stadium", "searchShow": false, "ruleset": ["Standard"], "banlist": ["Uber", "Nidoking + Fury Attack + Thrash", "Exeggutor + Poison Powder + Stomp", "Exeggutor + Sleep Powder + Stomp", "Exeggutor + Stun Spore + Stomp", "Jolteon + Focus Energy + Thunder Shock", "Flareon + Focus Energy + Ember"]},
	{"name": "[Gen 1] Stadium Rentals", "desc": "Only Pok&eacute;mon sets that can be rented through the American Stadium Pok&eacute; Cup are legal.", "mod": "gen1stadium", "searchShow": false, "ruleset": ["Standard AG", "Stadium Poke Cup Rentals", "Species Clause"], "banlist": ["Uber"]},
	{"name": "[Gen 1] Tradebacks OU", "desc": "RBY OU with movepool additions from the Time Capsule.", "mod": "gen1", "searchShow": false, "ruleset": ["[Gen 1] OU", "Allow Tradeback"]},
	{"name": "[Gen 1] Custom Game", "mod": "gen1", "searchShow": false, "debug": true, "battle": {"trunc": JS.trunc_}, "ruleset": ["HP Percentage Mod", "Cancel Mod", "Desync Clause Mod", "Max Team Size = 24", "Max Move Count = 24", "Max Level = 9999", "Default Level = 100"]},
]

static func _f_checkCanLearn_1(battle, move = null, species = null, setSources = null, set_ = null):
	if not (JS.call_method(JS.getp(battle, "ruleTable"), "has", ["natdexmod"])):
		return JS.call_method(battle, "checkCanLearn", [move, species, setSources, set_])
	var TeamValidator = JS.getp(JS.require("sim/team-validator"), "TeamValidator")
	var natDex = JS.call_method(JS.call_method(TeamValidator, "get", [("gen" + JS.string(JS.getp(battle, "gen")) + "nationaldexag")]), "checkCanLearn", [move, species, JS.call_method(battle, "allSources", [species]), set_])
	if (JS.type_of(natDex) == "string"):
		return JS.call_method(battle, "checkCanLearn", [move, species, setSources, set_])
	return natDex

static func _f_onValidateSet_2(battle, set_ = null):
	if not (JS.call_method(JS.getp(battle, "ruleTable"), "has", ["natdexmod"])):
		return null
	var species = JS.getp(battle, "dex").species.get_(JS.getp(set_, "species"))
	var tier = JS.getp(species, "tier")
	if (tier == "Illegal"):
		tier = JS.getp(JS.getp(battle, "dex").mod("gen9").species.get_(JS.getp(species, "name")), "natDexTier")
	if (tier == "Illegal"):
		if JS.call_method(JS.getp(battle, "ruleTable"), "has", [("+pokemon:" + JS.string(JS.getp(species, "id")))]):
			return null
		return [((JS.getp(set_, "name") if (JS.getp(set_, "name")) else JS.getp(set_, "species")) + " does not exist in the National Dex.")]
	var requireObtainable = JS.call_method(JS.getp(battle, "ruleTable"), "has", ["obtainable"])
	if requireObtainable:
		if (JS.getp(species, "natDexTier") == "Unreleased"):
			var basePokemon = JS.call_method(battle, "toID", [JS.getp(species, "baseSpecies")])
			if ((((JS.call_method(JS.getp(battle, "ruleTable"), "has", [("+pokemon:" + JS.string(JS.getp(species, "id")))])) or (JS.call_method(JS.getp(battle, "ruleTable"), "has", [("+basepokemon:" + JS.string(basePokemon))])))) or (JS.call_method(JS.getp(battle, "ruleTable"), "has", ["+pokemontag:unobtainable"]))):
				return null
			return [((JS.getp(set_, "name") if (JS.getp(set_, "name")) else JS.getp(set_, "species")) + " does not exist in the National Dex.")]
		var _it1 = JS.getp(set_, "moves")
		var _i2 = 0
		while _i2 < _it1.size():
			var moveid = _it1[_i2]
			_i2 += 1
			var move = JS.getp(battle, "dex").moves.get_(moveid)
			if ((JS.seq(JS.getp(move, "isNonstandard"), "Unobtainable")) and (JS.seq(JS.getp(move, "gen"), JS.getp(battle, "dex").gen))):
				if JS.call_method(JS.getp(battle, "ruleTable"), "has", [("+move:" + JS.string(JS.getp(move, "id")))]):
					continue
				var problem = (JS.getp(set_, "name") + "'s move " + JS.getp(move, "name") + " does not exist in the National Dex.")
				if JS.call_method(JS.getp(battle, "ruleTable"), "has", ["omunobtainablemoves"]):
					var _t3 = JS.call_method(battle, "getValidationSpecies", [set_])
					var outOfBattleSpecies = JS.getp(_t3, "outOfBattleSpecies")
					if not (JS.call_method(battle, "omCheckCanLearn", [move, outOfBattleSpecies, JS.call_method(battle, "allSources", [outOfBattleSpecies]), set_, problem])):
						continue
				return [problem]
	if not (JS.getp(set_, "item")):
		return null
	var item = JS.getp(battle, "dex").items.get_(JS.getp(set_, "item"))
	var gen = JS.getp(battle, "dex").gen
	while ((JS.getp(item, "isNonstandard")) and ((gen >= 7))):
		item = JS.getp(battle, "dex").forGen(gen).items.get_(JS.getp(item, "id"))
		gen = gen - 1
	if ((requireObtainable) and (JS.getp(item, "isNonstandard"))):
		if JS.call_method(JS.getp(battle, "ruleTable"), "has", [("+item:" + JS.string(JS.getp(item, "id")))]):
			return null
		return [(JS.getp(set_, "name") + "'s item " + JS.getp(item, "name") + " does not exist in Gen " + JS.string(JS.getp(battle, "dex").gen) + ".")]

static func _f_onBegin_3(battle):
	battle.add("raw|<div class=\"broadcast-blue\"><b>Each team has 9 Pok&eacute;mon, one from each generation (1-9).</b></div>")

static func _f_onValidateTeam_4(battle, team = null):
	var nums = JSSet.new()
	var _it1 = team
	var _i2 = 0
	while _i2 < _it1.size():
		var set_ = _it1[_i2]
		_i2 += 1
		var name_ = JS.getp(set_, "name")
		var species = JS.getp(battle, "dex").species.get_(name_)
		if nums.has(JS.getp(species, "num")):
			return ["Your Pokémon must have different nicknames.", ("(You have more than one Pokémon named after a form of '" + JS.getp(species, "name") + "')")]
		if ((JS.getp(species, "exists")) and ((not JS.seq(JS.getp(species, "name"), JS.getp(set_, "species"))))):
			nums.add(JS.getp(species, "num"))
	if not (JS.truthy(nums.size)):
		return [(JS.getp(JS.getp(battle, "format"), "name") + " works using nicknames; your team has 0 nicknamed Pokémon."), "(If this was intentional, add a nickname to one Pokémon that isn't the name of a Pokémon species.)"]

static func _f_checkCanLearn_5(battle, move = null, species = null, lsetData = null, set_ = null):
	if ((not (JS.truthy((null if JS.nullish(JS.getp((set_), "sp")) else JS.getp(JS.getp((set_), "sp"), "exists"))))) or (not (JS.truthy((null if JS.nullish(JS.getp((set_), "crossSpecies")) else JS.getp(JS.getp((set_), "crossSpecies"), "exists")))))):
		return JS.call_method(battle, "checkCanLearn", [move, species, lsetData, set_])
	var problem = JS.call_method(battle, "checkCanLearn", [move, JS.getp((set_), "sp")])
	if not (problem):
		return JS.NULL
	if JS.call_method(battle, "checkCanLearn", [move, JS.getp((set_), "crossSpecies")]):
		return problem
	return JS.NULL

static func _f_validateSet_6(battle, set_ = null, teamHas = null):
	var crossSpecies = JS.getp(battle, "dex").species.get_(JS.getp(set_, "name"))
	var _t1 = JS.getp(JS.getp(battle, "dex").formats.get_("Obtainable Misc"), "onChangeSet")
	var _t2 = (null if JS.nullish(_t1) else JS.call_fn(_t1, battle, [set_, JS.getp(battle, "format")]))
	var problems = (_t2 if JS.truthy(_t2) else JS.NULL)
	if (((problems is Array)) and (JS.truthy(problems.size()))):
		return problems
	var crossNonstandard = ((((not (JS.call_method(JS.getp(battle, "ruleTable"), "has", ["natdexmod"]))) and (JS.seq(JS.getp(crossSpecies, "isNonstandard"), "Past")))) or (JS.seq(JS.getp(crossSpecies, "isNonstandard"), "Future")))
	var crossIsCap = ((not (JS.call_method(JS.getp(battle, "ruleTable"), "has", ["+tag:cap"]))) and (JS.seq(JS.getp(crossSpecies, "isNonstandard"), "CAP")))
	if ((((not (JS.getp(crossSpecies, "exists"))) or (crossNonstandard))) or (crossIsCap)):
		return JS.call_method(battle, "validateSet", [set_, teamHas])
	var species = JS.getp(battle, "dex").species.get_(JS.getp(set_, "species"))
	var check = JS.call_method(battle, "checkSpecies", [set_, species, species, {}])
	if check:
		return [check]
	var nonstandard = ((not (JS.call_method(JS.getp(battle, "ruleTable"), "has", ["natdexmod"]))) and (JS.seq(JS.getp(species, "isNonstandard"), "Past")))
	var isCap = ((not (JS.call_method(JS.getp(battle, "ruleTable"), "has", ["+tag:cap"]))) and (JS.seq(JS.getp(species, "isNonstandard"), "CAP")))
	if ((((((not (JS.getp(species, "exists"))) or (nonstandard))) or (isCap))) or (JS.seq(species, crossSpecies))):
		return JS.call_method(battle, "validateSet", [set_, teamHas])
	if not (JS.getp(species, "nfe")):
		return [(JS.getp(species, "name") + " cannot cross evolve because it doesn't evolve.")]
	var crossIsUnreleased = ((((((JS.getp(crossSpecies, "tier") == "Unreleased")) and (JS.seq(JS.getp(crossSpecies, "isNonstandard"), "Unobtainable")))) and (not (JS.call_method(JS.getp(battle, "ruleTable"), "has", ["+unobtainable"])))))
	if ((((JS.truthy(JS.getp(crossSpecies, "battleOnly"))) or (crossIsUnreleased))) or (not (JS.getp(crossSpecies, "prevo")))):
		return [(JS.getp(species, "name") + " cannot cross evolve into " + JS.getp(crossSpecies, "name") + " because it isn't an evolution.")]
	if JS.getp(battle, "ruleTable").isRestrictedSpecies(crossSpecies):
		return [(JS.getp(species, "name") + " cannot cross evolve into " + JS.getp(crossSpecies, "name") + " because it is banned.")]
	var crossPrevoSpecies = JS.getp(battle, "dex").species.get_(JS.getp(crossSpecies, "prevo"))
	if (not JS.seq((not JS.getp(crossPrevoSpecies, "prevo")), (not JS.getp(species, "prevo")))):
		return [(JS.getp(species, "name") + " cannot cross evolve into " + JS.getp(crossSpecies, "name") + " because they are not consecutive evolution stages.")]
	var item = JS.getp(battle, "dex").items.get_(JS.getp(set_, "item"))
	if JS.truthy((null if JS.nullish(JS.getp(item, "itemUser")) else JS.getp(JS.getp(item, "itemUser"), "length"))):
		if ((not (JS.includes(JS.getp(item, "itemUser"), JS.getp(crossSpecies, "name")))) or ((not JS.seq(JS.getp(crossSpecies, "name"), JS.getp(species, "name"))))):
			return [(JS.getp(species, "name") + " cannot use " + JS.getp(item, "name") + " because it is cross evolved into " + JS.getp(crossSpecies, "name") + ".")]
	var ability = JS.getp(battle, "dex").abilities.get_(JS.getp(set_, "ability"))
	if ((not (JS.getp(battle, "ruleTable").isRestricted(("ability:" + JS.string(JS.getp(ability, "id")))))) or (JS.includes(JS.values(JS.getp(species, "abilities")), JS.getp(ability, "name")))):
		JS.setp(set_, "species", JS.getp(crossSpecies, "name"))
	JS.setp((set_), "sp", species)
	JS.setp((set_), "crossSpecies", crossSpecies)
	problems = JS.call_method(battle, "validateSet", [set_, teamHas])
	JS.setp(set_, "name", JS.getp(crossSpecies, "name"))
	JS.setp(set_, "species", JS.getp(species, "name"))
	return problems

static func _f_onModifySpecies_7(battle, species = null, target = null, source = null, effect = null):
	if not (target):
		return null
	if ((JS.truthy(effect)) and (JS.includes(["imposter", "transform"], JS.getp(effect, "id")))):
		return null
	if JS.seq(JS.getp(target.set_, "name"), JS.getp(target.set_, "species")):
		return null
	var crossSpecies = battle.dex.species.get_(JS.getp(target.set_, "name"))
	if not (JS.getp(crossSpecies, "exists")):
		return null
	if ((JS.truthy(JS.getp(species, "battleOnly"))) or (not (JS.getp(species, "nfe")))):
		return null
	var crossIsUnreleased = ((((((JS.getp(crossSpecies, "tier") == "Unreleased")) and (JS.seq(JS.getp(crossSpecies, "isNonstandard"), "Unobtainable")))) and (not (JS.call_method(battle.ruleTable, "has", ["+unobtainable"])))))
	if ((((JS.truthy(JS.getp(crossSpecies, "battleOnly"))) or (crossIsUnreleased))) or (not (JS.getp(crossSpecies, "prevo")))):
		return null
	var crossPrevoSpecies = battle.dex.species.get_(JS.getp(crossSpecies, "prevo"))
	if (not JS.seq((not JS.getp(crossPrevoSpecies, "prevo")), (not JS.getp(species, "prevo")))):
		return null
	var mixedSpecies = JS.call_fn(battle.dex.deepClone, battle.dex, [species])
	JS.setp(mixedSpecies, "weightkg", JS.call_method(JS.max_(0.1, ((JS.getp(species, "weightkg") + JS.getp(crossSpecies, "weightkg")) - JS.getp(crossPrevoSpecies, "weightkg"))), "toFixed", [1]))
	JS.setp(mixedSpecies, "nfe", false)
	JS.setp(mixedSpecies, "evos", [])
	JS.setp(mixedSpecies, "eggGroups", JS.getp(crossSpecies, "eggGroups"))
	JS.setp(mixedSpecies, "abilities", JS.getp(crossSpecies, "abilities"))
	JS.setp(mixedSpecies, "bst", 0)
	var i = null
	for _k1 in JS.keys(JS.getp(species, "baseStats")):
		i = _k1
		var statChange = (JS.getp(JS.getp(crossSpecies, "baseStats"), i) - JS.getp(JS.getp(crossPrevoSpecies, "baseStats"), i))
		JS.setp(JS.getp(mixedSpecies, "baseStats"), i, JS.call_fn(battle.clampIntRange, battle, [(JS.getp(JS.getp(species, "baseStats"), i) + statChange), 1, 255]))
		JS.setp(mixedSpecies, "bst", JS.add(JS.getp(mixedSpecies, "bst"), JS.getp(JS.getp(mixedSpecies, "baseStats"), i)))
	if (not JS.seq(JS.getp(JS.getp(crossSpecies, "types"), 0), JS.getp(JS.getp(crossPrevoSpecies, "types"), 0))):
		JS.setp(JS.getp(mixedSpecies, "types"), 0, JS.getp(JS.getp(crossSpecies, "types"), 0))
	if (not JS.seq(JS.getp(JS.getp(crossSpecies, "types"), 1), JS.getp(JS.getp(crossPrevoSpecies, "types"), 1))):
		JS.setp(JS.getp(mixedSpecies, "types"), 1, (JS.getp(JS.getp(crossSpecies, "types"), 1) if (JS.getp(JS.getp(crossSpecies, "types"), 1)) else JS.getp(JS.getp(crossSpecies, "types"), 0)))
	if JS.seq(JS.getp(JS.getp(mixedSpecies, "types"), 0), JS.getp(JS.getp(mixedSpecies, "types"), 1)):
		JS.setp(mixedSpecies, "types", [JS.getp(JS.getp(mixedSpecies, "types"), 0)])
	return mixedSpecies

static func _f_onBegin_8(battle):
	var _it1 = battle.getAllPokemon()
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		pokemon.baseSpecies = pokemon.species

static func _f_onValidateTeam_9(battle, team = null):
	var statsTable = []
	var _it1 = JS.iter(JS.entries_of(team))
	var _i2 = 0
	while _i2 < _it1.size():
		var _t3 = _it1[_i2]
		var i = JS.getp(_t3, 0)
		var set_ = JS.getp(_t3, 1)
		_i2 += 1
		var species = [JS.getp(battle, "dex").species.get_(JS.getp(set_, "species"))]
		if not (JS.truthy(JS.getp(species[0], "types"))):
			return [("Invalid pokemon " + (JS.getp(set_, "name") if (JS.getp(set_, "name")) else JS.getp(set_, "species")))]
		if JS.seq(i, 0):
			var _f4 = func(stat = null):
				return (JS.to_num(JS.getp(JS.getp(species[0], "baseStats"), stat)) > 100)
			statsTable = JS.filter(JS.keys(JS.getp(species[0], "baseStats")), _f4)
		else:
			var _f5 = func(stat_2 = null):
				return (JS.to_num(JS.getp(JS.getp(species[0], "baseStats"), stat_2)) > 100)
			statsTable = JS.filter(statsTable, _f5)
		var item = JS.getp(battle, "dex").items.get_(JS.getp(set_, "item"))
		if (null if JS.nullish(JS.getp(item, "megaStone")) else JS.getp(JS.getp(item, "megaStone"), JS.getp(species[0], "name"))):
			species[0] = JS.getp(battle, "dex").species.get_(JS.getp(JS.getp(item, "megaStone"), JS.getp(species[0], "name")))
			var _f6 = func(stat_3 = null):
				return (JS.to_num(JS.getp(JS.getp(species[0], "baseStats"), stat_3)) > 100)
			statsTable = JS.filter(statsTable, _f6)
		if ((JS.seq(JS.getp(item, "id"), "ultranecroziumz")) and ((JS.getp(species[0], "baseSpecies") == "Necrozma"))):
			species[0] = JS.getp(battle, "dex").species.get_("Necrozma-Ultra")
			var _f7 = func(stat_4 = null):
				return (JS.to_num(JS.getp(JS.getp(species[0], "baseStats"), stat_4)) > 100)
			statsTable = JS.filter(statsTable, _f7)
		if not (JS.truthy(statsTable.size())):
			return ["All Pokémon on your team must have the same base stat over 100."]

static func _f_onBegin_10(battle):
	battle.add("raw|<div class=\"broadcast-green\"><strong>Welcome to Resetmons!</strong><br>You can find our thread and metagame resources <a href=\"https://www.smogon.com/forums/threads3778771/\" target=\"_blank\">here</a>.<br>Be sure to swing by the <a href=\"https://play.pokemonshowdown.com/petmods\" target=\"_blank\">Pet Mods room</a> to discuss the metagame and participate in roomtours!</div>")
	battle.add("raw|<b>Make sure to check out the <a href=\"https://docs.google.com/spreadsheets/d/10QQL1a65rxz5JyQLEfSc5wzRaU7qCgB10s1iFKZDJp8/edit?gid=117595844#gid=117595844\" target=\"_blank\">spreadsheet</a> for all moves and mons!</b>")

static func _f_onValidateTeam_11(battle, team = null):
	var itemTable = JSSet.new()
	var _it1 = team
	var _i2 = 0
	while _i2 < _it1.size():
		var set_ = _it1[_i2]
		_i2 += 1
		var item = JS.getp(battle, "dex").items.get_(JS.getp(set_, "item"))
		if ((((((not (((JS.getp(item, "forcedForme")) and (not (JS.getp(item, "zMove")))))) and (not (JS.truthy(JS.getp(item, "megaStone")))))) and (not (JS.getp(item, "isPrimalOrb"))))) and (not (JS.getp(item, "name").begins_with("Rusted")))):
			continue
		var natdex = JS.call_method(JS.getp(battle, "ruleTable"), "has", ["natdexmod"])
		if ((natdex) and ((not JS.seq(JS.getp(item, "id"), "ultranecroziumz")))):
			continue
		var species = JS.getp(battle, "dex").species.get_(JS.getp(set_, "species"))
		if ((JS.getp(species, "isNonstandard")) and (not (JS.call_method(JS.getp(battle, "ruleTable"), "has", [("+tag:" + JS.string(JS.call_method(battle, "toID", [JS.getp(species, "isNonstandard")])))])))):
			return [(JS.getp(species, "baseSpecies") + " does not exist in gen 9.")]
		if (((((((((null if JS.nullish(JS.getp(item, "itemUser")) else JS.call_method(JS.getp(item, "itemUser"), "includes", [JS.getp(species, "name")]))) or (JS.seq(JS.getp(item, "forcedForme"), JS.getp(species, "name"))))) and (not (JS.truthy(JS.getp(item, "megaStone")))))) and (not (JS.getp(item, "isPrimalOrb"))))) or (((((natdex) and (JS.getp(species, "name").begins_with("Necrozma-")))) and (JS.seq(JS.getp(item, "id"), "ultranecroziumz"))))):
			continue
		if ((JS.getp(battle, "ruleTable").isRestrictedSpecies(species)) or (JS.seq(JS.call_method(battle, "toID", [JS.getp(set_, "ability")]), "powerconstruct"))):
			return [(JS.getp(species, "name") + " is not allowed to hold " + JS.getp(item, "name") + ".")]
		if itemTable.has(JS.getp(item, "id")):
			return ["You are limited to one of each Mega Stone/Primal Orb/Rusted item/Origin item/Ogerpon Mask/Arceus Plate/Silvally Memory.", ("(You have more than one " + JS.getp(item, "name") + ")")]
		itemTable.add(JS.getp(item, "id"))

static func _f_onBegin_12(battle):
	var _it1 = battle.getAllPokemon()
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		JS.setp(pokemon.m, "originalSpecies", JS.getp(pokemon.baseSpecies, "name"))

static func _f_onSwitchIn_13(battle, pokemon = null):
	var originalSpecies = battle.dex.species.get_(JS.getp((pokemon.species), "originalSpecies"))
	if JS.getp(originalSpecies, "exists"):
		var _t1 = ((null if JS.nullish(JS.getp(originalSpecies, "requiredItems")) else JS.getp(JS.getp(originalSpecies, "requiredItems"), 0)) if ((null if JS.nullish(JS.getp(originalSpecies, "requiredItems")) else JS.getp(JS.getp(originalSpecies, "requiredItems"), 0))) else JS.getp(originalSpecies, "requiredItem"))
		battle.add("-start", pokemon, (_t1 if (_t1) else JS.getp(originalSpecies, "requiredMove")), "[silent]")
		var oSpecies = battle.dex.species.get_(JS.getp(pokemon.m, "originalSpecies"))
		if (not JS.seq(JS.join(JS.getp(oSpecies, "types"), "/"), JS.join(JS.getp(pokemon.species, "types"), "/"))):
			battle.add("-start", pokemon, "typechange", JS.join(JS.getp(pokemon.species, "types"), "/"), "[silent]", "[from] format: Mix and Mega")

static func _f_onSwitchOut_14(battle, pokemon = null):
	var originalSpecies = battle.dex.species.get_(JS.getp((pokemon.species), "originalSpecies"))
	if ((JS.getp(originalSpecies, "exists")) and ((not JS.seq(JS.getp(pokemon.m, "originalSpecies"), JS.getp(originalSpecies, "baseSpecies"))))):
		var _t1 = ((null if JS.nullish(JS.getp(originalSpecies, "requiredItems")) else JS.getp(JS.getp(originalSpecies, "requiredItems"), 0)) if ((null if JS.nullish(JS.getp(originalSpecies, "requiredItems")) else JS.getp(JS.getp(originalSpecies, "requiredItems"), 0))) else JS.getp(originalSpecies, "requiredItem"))
		battle.add("-end", pokemon, (_t1 if (_t1) else JS.getp(originalSpecies, "requiredMove")), "[silent]")

static func _f_onValidateSet_15(battle, set_ = null):
	var species = JS.getp(battle, "dex").species.get_(JS.getp(set_, "species"))
	var _f1 = func(key = null):
		return (((not (key == "S"))) and ((((not (key == "H"))) or (not (JS.getp(species, "unreleasedHidden"))))))
	var _f2 = func(key_2 = null):
		return JS.getp(JS.getp(species, "abilities"), key_2)
	var _f3 = func(ability = null):
		return (not JS.seq(ability, JS.getp(set_, "ability")))
	var unSeenAbilities = JS.filter(JS.map(JS.filter(JS.keys(JS.getp(species, "abilities")), _f1), _f2), _f3)
	if ((JS.truthy(unSeenAbilities.size())) and ((not JS.seq(JS.call_method(battle, "toID", [JS.getp(set_, "ability")]), JS.call_method(battle, "toID", [JS.getp(JS.getp(species, "abilities"), "S")]))))):
		var _it4 = unSeenAbilities
		var _i5 = 0
		while _i5 < _it4.size():
			var abilityName = _it4[_i5]
			_i5 += 1
			var banReason = JS.getp(battle, "ruleTable").check(("ability:" + JS.string(JS.call_method(battle, "toID", [abilityName]))))
			if banReason:
				return [(JS.getp(set_, "name") + "'s ability " + abilityName + " is " + banReason + ".")]

static func _f_onBegin_16(battle):
	var _it1 = battle.getAllPokemon()
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		if JS.seq(pokemon.ability, JS.call_fn(battle.toID, battle, [JS.getp(JS.getp(pokemon.species, "abilities"), "S")])):
			continue
		var _f3 = func(key = null):
			return (((not (key == "S"))) and ((((not (key == "H"))) or (not (JS.getp(pokemon.species, "unreleasedHidden"))))))
		var _f4 = func(key_2 = null):
			return JS.call_fn(battle.toID, battle, [JS.getp(JS.getp(pokemon.species, "abilities"), key_2)])
		var _f5 = func(ability = null):
			return (not JS.seq(ability, pokemon.ability))
		JS.setp(pokemon.m, "innates", JS.filter(JS.map(JS.filter(JS.keys(JS.getp(pokemon.species, "abilities")), _f3), _f4), _f5))

static func _f_onBeforeSwitchIn_17(battle, pokemon = null):
	if JS.truthy(JS.getp(pokemon.m, "innates")):
		var _it1 = JS.iter(JS.getp(pokemon.m, "innates"))
		var _i2 = 0
		while _i2 < _it1.size():
			var innate = _it1[_i2]
			_i2 += 1
			if pokemon.hasAbility(innate):
				continue
			var effect = ("ability:" + JS.string(JS.call_fn(battle.toID, battle, [innate])))
			JS.setp(pokemon.volatiles, effect, battle.initEffectState({"id": effect, "target": pokemon}))

static func _f_onSwitchOut_18(battle, pokemon = null):
	var _f3 = func(i = null):
		return i.begins_with("ability:")
	var _it1 = JS.filter(JS.keys(pokemon.volatiles), _f3)
	var _i2 = 0
	while _i2 < _it1.size():
		var innate = _it1[_i2]
		_i2 += 1
		pokemon.removeVolatile(innate)

static func _f_onFaint_19(battle, pokemon = null):
	var _f3 = func(i = null):
		return i.begins_with("ability:")
	var _it1 = JS.filter(JS.keys(pokemon.volatiles), _f3)
	var _i2 = 0
	while _i2 < _it1.size():
		var innate = _it1[_i2]
		_i2 += 1
		var innateEffect = battle.dex.conditions.get_(innate)
		battle.singleEvent("End", innateEffect, JS.NULL, pokemon)

static func _f_onAfterMega_20(battle, pokemon = null):
	var _f3 = func(i = null):
		return i.begins_with("ability:")
	var _it1 = JS.filter(JS.keys(pokemon.volatiles), _f3)
	var _i2 = 0
	while _i2 < _it1.size():
		var innate = _it1[_i2]
		_i2 += 1
		pokemon.removeVolatile(innate)
	JS.setp(pokemon.m, "innates", null)

static func _f_onValidateRule_21(battle):
	if (not (JS.getp(JS.getp(battle, "format"), "gameType") == "singles")):
		JS.throw_error(JS.error(("Shared Power currently does not support " + JS.getp(JS.getp(battle, "format"), "gameType") + " battles."), "Error"))
		return null

static func _f_getSharedPower_22(battle, pokemon = null):
	var sharedPower = JSSet.new()
	var _it1 = pokemon.side.pokemon
	var _i2 = 0
	while _i2 < _it1.size():
		var ally = _it1[_i2]
		_i2 += 1
		if pokemon.battle.ruleTable.isRestricted(("ability:" + JS.string(ally.baseAbility))):
			continue
		if (JS.to_num(ally.previouslySwitchedIn) > 0):
			if (((not (pokemon.battle.dex.currentMod == "sharedpower"))) and (JS.includes(["trace", "mirrorarmor"], ally.baseAbility))):
				sharedPower.add("noability")
				continue
			sharedPower.add(ally.baseAbility)
	sharedPower.delete(pokemon.baseAbility)
	return sharedPower

static func _f_onBeforeSwitchIn_23(battle, pokemon = null):
	var format = battle.format
	if not (JS.truthy(JS.getp(format, "getSharedPower"))):
		format = battle.dex.formats.get_("gen9sharedpower")
	var _it1 = JS.iter(JS.call_method(format, "getSharedPower", [pokemon]))
	var _i2 = 0
	while _i2 < _it1.size():
		var ability = _it1[_i2]
		_i2 += 1
		var effect = ("ability:" + JS.string(JS.call_fn(battle.toID, battle, [ability])))
		JS.setp(pokemon.volatiles, effect, battle.initEffectState({"id": effect, "target": pokemon}))
		if not (JS.truthy(JS.getp(pokemon.m, "abils"))):
			JS.setp(pokemon.m, "abils", [])
		if not (JS.truthy(JS.call_method(JS.getp(pokemon.m, "abils"), "includes", [effect]))):
			JS.call_method(JS.getp(pokemon.m, "abils"), "push", [effect])

static func _f_endTurn_24(battle):
	var _it1 = battle.getAllActive(false, true)
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		if ((((((JS.truthy(JS.bit_and(battle.turn, 1))) and (JS.seq(pokemon.position, ((0 if JS.truthy(JS.bit_and(battle.turn, 2)) else 1)))))) and (JS.truthy(pokemon.hp)))) and (JS.truthy(pokemon.allies().size()))):
			JS.setp(pokemon.volatiles, "commanding", battle.initEffectState({"id": "commanding", "name": "Commanding", "target": pokemon}))
			JS.setp(pokemon.volatiles, "gastroacid", battle.initEffectState({"id": "gastroacid", "name": "Gastro Acid", "target": pokemon}))
			battle.add("-message", (pokemon.side.name + "'s " + ((pokemon.name + " (" + JS.getp(pokemon.species, "name") + ")") if (not JS.seq(pokemon.name, JS.getp(pokemon.species, "name"))) else pokemon.name) + " will be skipped next turn."))
		else:
			pokemon.removeVolatile("commanding")
			pokemon.removeVolatile("gastroacid")
	JS.call_fn(JS.getp(JS.getp(JS.getp(battle, "constructor"), "prototype"), "endTurn"), battle, [])

static func _f_getAllActive_25(battle, includeFainted = null, includeCommanding = null):
	var pokemonList = []
	var _it1 = battle.sides
	var _i2 = 0
	while _i2 < _it1.size():
		var side = _it1[_i2]
		_i2 += 1
		var _it3 = side.active
		var _i4 = 0
		while _i4 < _it3.size():
			var pokemon = _it3[_i4]
			_i4 += 1
			if ((((pokemon) and (((includeFainted) or (not (pokemon.fainted)))))) and (((includeCommanding) or (not (JS.truthy(JS.getp(pokemon.volatiles, "commanding"))))))):
				pokemonList.append(pokemon)
	return pokemonList

static func _f_allies_26(battle, all = null):
	var _f1 = func(ally = null):
		return ally
	var allies = JS.filter(battle.active, _f1)
	if not (all):
		var _f2 = func(ally_2 = null):
			return ((not JS.truthy(JS.getp(ally_2.volatiles, "commanding"))) if JS.truthy(ally_2.hp) else ally_2.hp)
		allies = JS.filter(allies, _f2)
	return allies

static func _f_onWeatherChange_27(battle):
	JS.setp(battle.field.weatherState, "duration", 0)

static func _f_onTerrainChange_28(battle):
	JS.setp(battle.field.terrainState, "duration", 0)

static func _f_onPseudoWeatherChange_29(battle, target = null, source = null, pseudoWeather = null):
	JS.setp(JS.getp(battle.field.pseudoWeather, JS.getp(pseudoWeather, "id")), "duration", 0)

static func _f_onSideConditionStart_30(battle, side = null, source = null, sideCondition = null):
	JS.setp(JS.getp(side.sideConditions, JS.getp(sideCondition, "id")), "duration", 0)

static func _f_validateSet_31(battle, set_ = null, teamHas = null):
	var dex = JS.getp(battle, "dex")
	var species = [dex.species.get_(JS.getp(set_, "species"))]
	var requiredItems = []
	var requiredMove = ""
	var requiredAbility = ""
	if JS.truthy(JS.getp(species[0], "requiredItems")):
		requiredItems = JS.getp(species[0], "requiredItems")
	if JS.getp(species[0], "requiredMove"):
		requiredMove = JS.getp(species[0], "requiredMove")
	if JS.getp(species[0], "requiredAbility"):
		requiredAbility = JS.getp(species[0], "requiredAbility")
	if JS.truthy(JS.getp(species[0], "battleOnly")):
		if (not (JS.type_of(JS.getp(species[0], "battleOnly")) == "string")):
			var _t1 = JS.call_method(battle, "validateForme", [set_])
			return (_t1 if JS.truthy(_t1) else [(JS.getp(species[0], "name") + " does not start the battle in that forme.")])
		species[0] = dex.species.get_(JS.getp(species[0], "battleOnly"))
	var effectFunctions = [dex.abilities, dex.items, dex.moves]
	var _f2 = func(f = null):
		return JS.getp(JS.call_method(f, "get", [JS.getp(set_, "ability")]), "exists")
	var _f3 = func(f_2 = null):
		return JS.getp(JS.call_method(f_2, "get", [JS.getp(set_, "item")]), "exists")
	var _f5 = func(move = null):
		var _f4 = func(f_3 = null):
			return JS.getp(JS.call_method(f_3, "get", [move]), "exists")
		return JS.some(effectFunctions, _f4)
	if ((((not (JS.some(effectFunctions, _f2))) and (not (((JS.getp(set_, "item")) and (JS.some(effectFunctions, _f3))))))) and (not (JS.every(JS.getp(set_, "moves"), _f5)))):
		return JS.call_method(battle, "validateSet", [set_, teamHas])
	var _f6 = func(e = null):
		return e.length()
	var allThings = JS.filter(([] + [JS.getp(set_, "ability")] + [JS.getp(set_, "item")] + JS.iter(JS.getp(set_, "moves"))), _f6)
	var _it7 = allThings
	var _i8 = 0
	while _i8 < _it7.size():
		var thing = _it7[_i8]
		_i8 += 1
		if ((JS.seq(JS.call_method(battle, "toID", [thing]), "trace")) or (JS.seq(JS.call_method(battle, "toID", [thing]), "neutralizinggas"))):
			return [(thing + " is currently bugged and is banned.")]
		if ((((not (JS.getp(dex.moves.get_(thing), "exists"))) and (not (JS.getp(dex.abilities.get_(thing), "exists"))))) and (not (JS.getp(dex.items.get_(thing), "exists")))):
			return [(thing + " does not exist.")]
	var _f11 = func(y = null):
		var _f10 = func(x = null):
			var _t9 = JS.getp(JS.call_method(x, "get", [y]), "isNonstandard")
			return ((not JS.call_method(JS.getp(battle, "ruleTable"), "has", [("+tag:" + JS.string(JS.call_method(battle, "toID", [JS.getp(JS.call_method(x, "get", [y]), "isNonstandard")])))])) if (_t9) else _t9)
		return JS.some(effectFunctions, _f10)
	if JS.some(allThings, _f11):
		return JS.call_method(battle, "validateSet", [set_, teamHas])
	var _f12 = func(e_2 = null):
		return JS.getp(battle, "dex").moves.get_(e_2)
	var _f13 = func(thing_2 = null):
		return (((not JS.seq(JS.getp(thing_2, "id"), "metronome"))) and (JS.getp(thing_2, "exists")))
	var moves = JS.filter(JS.map(allThings, _f12), _f13)
	var _it14 = moves
	var _i15 = 0
	while _i15 < _it14.size():
		var m = _it14[_i15]
		_i15 += 1
		if JS.getp(battle, "ruleTable").isBanned(("move:" + JS.string(JS.getp(m, "id")))):
			return [(JS.getp(set_, "species") + "'s move " + JS.getp(m, "name") + " is banned.")]
	var _f16 = func(e_3 = null):
		return JS.getp(battle, "dex").abilities.get_(e_3)
	var _f17 = func(thing_3 = null):
		return JS.getp(thing_3, "exists")
	var abilities = JS.filter(JS.map(allThings, _f16), _f17)
	var _it18 = abilities
	var _i19 = 0
	while _i19 < _it18.size():
		var a = _it18[_i19]
		_i19 += 1
		if JS.getp(battle, "ruleTable").isBanned(("ability:" + JS.string(JS.getp(a, "id")))):
			return [(JS.getp(set_, "species") + "'s ability " + JS.getp(a, "name") + " is banned.")]
	var _f20 = func(e_4 = null):
		return JS.getp(battle, "dex").items.get_(e_4)
	var _f21 = func(thing_4 = null):
		return JS.getp(thing_4, "exists")
	var items = JS.filter(JS.map(allThings, _f20), _f21)
	var _it22 = items
	var _i23 = 0
	while _i23 < _it22.size():
		var i = _it22[_i23]
		_i23 += 1
		if JS.getp(battle, "ruleTable").isBanned(("item:" + JS.string(JS.getp(i, "id")))):
			return [(JS.getp(set_, "species") + "'s item " + JS.getp(i, "name") + " is banned.")]
	var setHas = {}
	var _it24 = ([] + JS.iter(moves) + JS.iter(items) + JS.iter(abilities))
	var _i25 = 0
	while _i25 < _it24.size():
		var thing_5 = _it24[_i25]
		_i25 += 1
		if JS.getp(setHas, JS.getp(thing_5, "id")):
			return [(JS.getp(set_, "species") + " has multiple copies of " + JS.getp(thing_5, "name") + ".")]
		JS.setp(setHas, JS.getp(thing_5, "id"), true)
	var normalAbility = JS.getp(set_, "ability")
	if not (JS.truthy(abilities.size())):
		JS.setp(set_, "ability", "noability")
	else:
		JS.setp(set_, "ability", JS.getp(JS.getp(abilities, 0), "id"))
	var _f26 = func(abil = null):
		return (not JS.includes(JS.map(JS.values(JS.getp(species[0], "abilities")), JS.getp(battle, "toID")), JS.getp(abil, "id")))
	if ((JS.some(abilities, _f26)) and (JS.call_method(JS.getp(battle, "ruleTable"), "has", ["obtainableabilities"]))):
		if (not (JS.getp(set_, "ability") == "noability")):
			return [(JS.getp(set_, "species") + " has illegal abilities.")]
	var _f27 = func(a_2 = null):
		return JS.getp(a_2, "id")
	if ((requiredAbility) and (not (JS.includes(JS.map(abilities, _f27), JS.call_method(battle, "toID", [requiredAbility]))))):
		return [(JS.getp(set_, "species") + " requires " + requiredAbility + " on its set.")]
	if not (JS.truthy(moves.size())):
		return [(JS.getp(set_, "species") + " requires at least one move.")]
	if (JS.getp(set_, "moves").size() > JS.to_num(JS.getp(battle, "ruleTable").maxMoveCount)):
		return [(JS.getp(set_, "name") + " has " + JS.string(JS.getp(set_, "moves").size()) + " moves, which is more than the limit of " + JS.string(JS.getp(battle, "ruleTable").maxMoveCount) + ".")]
	var normalMoves = JS.getp(set_, "moves")
	JS.setp(set_, "moves", [JS.getp(JS.getp(moves, 0), "id")])
	var _f28 = func(move_2 = null):
		return JS.call_method(battle, "checkCanLearn", [move_2, species[0]])
	if ((JS.some(moves, _f28)) and (JS.call_method(JS.getp(battle, "ruleTable"), "has", ["obtainablemoves"]))):
		return [(JS.getp(set_, "species") + " has illegal moves.")]
	var _f29 = func(m_2 = null):
		return JS.getp(m_2, "id")
	if ((requiredMove) and (not (JS.includes(JS.map(moves, _f29), JS.call_method(battle, "toID", [requiredMove]))))):
		return [(JS.getp(set_, "species") + " requires " + requiredMove + " on its set.")]
	if ((not (JS.truthy(items.size()))) and (JS.truthy(requiredItems.size()))):
		return [(JS.getp(set_, "species") + " requires " + JS.join(requiredItems, ", ") + " on its set.")]
	var normalItem = JS.getp(set_, "item")
	if JS.truthy(items.size()):
		var _f30 = func(i_2 = null):
			return (JS.getp(i_2, "forcedForme") if (JS.getp(i_2, "forcedForme")) else JS.getp(i_2, "itemUser"))
		var _t31 = JS.find(items, _f30)
		JS.setp(set_, "item", JS.getp(((_t31 if (_t31) else JS.getp(items, 0))), "id"))
	else:
		JS.setp(set_, "item", "")
	if not (JS.call_method(JS.getp(battle, "ruleTable"), "has", ["+ability:noability"])):
		JS.call_method(JS.getp(battle, "ruleTable"), "set", ["+ability:noability", ""])
	var _it32 = moves
	var _i33 = 0
	while _i33 < _it32.size():
		var curMove = _it32[_i33]
		_i33 += 1
		JS.setp(set_, "moves", [JS.getp(curMove, "id")])
		var _f34 = func(m_3 = null):
			return JS.getp(m_3, "id")
		if ((((requiredMove) and (JS.includes(JS.map(moves, _f34), JS.getp(curMove, "id"))))) and ((not JS.seq(JS.getp(curMove, "id"), JS.call_method(battle, "toID", [requiredMove]))))):
			JS.getp(set_, "moves").append(requiredMove)
		var problems = JS.call_method(battle, "validateSet", [set_, teamHas])
		if JS.truthy(problems):
			var _f35 = func(p = null):
				return (not p.ends_with("needs to have an ability."))
			problems = JS.filter(problems, _f35)
		if JS.truthy((null if JS.nullish(problems) else JS.getp(problems, "length"))):
			return problems
	JS.setp(set_, "ability", normalAbility)
	JS.setp(set_, "item", normalItem)
	JS.setp(set_, "moves", normalMoves)
	return JS.NULL

static func _f_onBeforeSwitchIn_32(battle, pokemon = null):
	var ngas = false
	var _it1 = battle.getAllActive()
	var _i2 = 0
	while _i2 < _it1.size():
		var poke = _it1[_i2]
		_i2 += 1
		if JS.seq(JS.call_fn(battle.toID, battle, [poke.ability]), ("neutralizinggas")):
			ngas = true
			break
	var _f3 = func(e = null):
		return JS.seq(JS.call_fn(battle.toID, battle, [JS.getp(e, "thing")]), "abilityshield")
	if ((pokemon.hasItem("abilityshield")) or (JS.truthy(JS.call_method(JS.getp(JS.getp(pokemon.m, "scrambled"), "items"), "some", [_f3])))):
		ngas = false
	var _it4 = JS.iter(JS.getp(JS.getp(pokemon.m, "scrambled"), "abilities"))
	var _i5 = 0
	while _i5 < _it4.size():
		var ability = _it4[_i5]
		_i5 += 1
		if ((battle.field.getPseudoWeather("magicroom")) and (JS.seq(JS.getp(ability, "inSlot"), "Item"))):
			continue
		var effect = ("ability:" + JS.string(JS.call_fn(battle.toID, battle, [JS.getp(ability, "thing")])))
		JS.setp(pokemon.volatiles, effect, battle.initEffectState({"id": effect, "target": pokemon}))
		JS.setp(JS.getp(pokemon.volatiles, effect), "inSlot", JS.getp(ability, "inSlot"))
	var _it6 = JS.iter(JS.getp(JS.getp(pokemon.m, "scrambled"), "items"))
	var _i7 = 0
	while _i7 < _it6.size():
		var item = _it6[_i7]
		_i7 += 1
		if ((ngas) and (JS.seq(JS.getp(item, "inSlot"), "Ability"))):
			continue
		var effect_2 = ("item:" + JS.string(JS.call_fn(battle.toID, battle, [JS.getp(item, "thing")])))
		JS.setp(pokemon.volatiles, effect_2, battle.initEffectState({"id": effect_2, "target": pokemon}))
		JS.setp(JS.getp(pokemon.volatiles, effect_2), "inSlot", JS.getp(item, "inSlot"))
	if ngas:
		var _f8 = func(e_2 = null):
			return (JS.getp(e_2, "inSlot") == "Ability")
		if (JS.call_method((JS.getp(JS.getp(pokemon.m, "scrambled"), "moves")), "findIndex", [_f8]) >= 0):
			var _f9 = func(e_3 = null):
				return (JS.getp(e_3, "inSlot") == "Ability")
			var isMove = JS.call_method((JS.getp(JS.getp(pokemon.m, "scrambled"), "moves")), "findIndex", [_f9])
			var _f10 = func(m = null):
				return JS.seq(JS.call_fn(battle.toID, battle, [JS.getp(JS.getp(JS.getp(JS.getp(pokemon.m, "scrambled"), "moves"), isMove), "thing")]), JS.getp(m, "id"))
			var indexOfMove = JS.find_index(pokemon.moveSlots, _f10)
			if (indexOfMove >= 0):
				JS.splice(pokemon.moveSlots, indexOfMove, 1, [])
	if battle.field.getPseudoWeather("magicroom"):
		var _f11 = func(e_4 = null):
			return (JS.getp(e_4, "inSlot") == "Item")
		if (JS.call_method((JS.getp(JS.getp(pokemon.m, "scrambled"), "moves")), "findIndex", [_f11]) >= 0):
			var _f12 = func(e_5 = null):
				return (JS.getp(e_5, "inSlot") == "Item")
			var isMove_2 = JS.call_method((JS.getp(JS.getp(pokemon.m, "scrambled"), "moves")), "findIndex", [_f12])
			var _f13 = func(m_2 = null):
				return JS.seq(JS.call_fn(battle.toID, battle, [JS.getp(JS.getp(JS.getp(JS.getp(pokemon.m, "scrambled"), "moves"), isMove_2), "thing")]), JS.getp(m_2, "id"))
			var indexOfMove_2 = JS.find_index(pokemon.moveSlots, _f13)
			if (indexOfMove_2 >= 0):
				JS.splice(pokemon.moveSlots, indexOfMove_2, 1, [])

static func _f_onBegin_33(battle):
	var _it1 = battle.getAllPokemon()
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		JS.setp(pokemon.m, "scrambled", {"abilities": [], "items": [], "moves": []})
		if JS.getp(battle.dex.items.get_(JS.getp(pokemon.set_, "ability")), "exists"):
			JS.call_method(JS.getp(JS.getp(pokemon.m, "scrambled"), "items"), "push", [{"thing": JS.getp(battle.dex.items.get_(JS.getp(pokemon.set_, "ability")), "name"), "inSlot": "Ability"}])
		elif JS.getp(battle.dex.moves.get_(JS.getp(pokemon.set_, "ability")), "exists"):
			JS.call_method(JS.getp(JS.getp(pokemon.m, "scrambled"), "moves"), "push", [{"thing": JS.getp(battle.dex.moves.get_(JS.getp(pokemon.set_, "ability")), "name"), "inSlot": "Ability"}])
		if JS.getp(battle.dex.abilities.get_(JS.getp(pokemon.set_, "item")), "exists"):
			JS.call_method(JS.getp(JS.getp(pokemon.m, "scrambled"), "abilities"), "push", [{"thing": JS.getp(battle.dex.abilities.get_(JS.getp(pokemon.set_, "item")), "name"), "inSlot": "Item"}])
		elif ((JS.getp(battle.dex.moves.get_(JS.getp(pokemon.set_, "item")), "exists")) and ((not JS.seq(JS.getp(battle.dex.moves.get_(JS.getp(pokemon.set_, "item")), "id"), "metronome")))):
			JS.call_method(JS.getp(JS.getp(pokemon.m, "scrambled"), "moves"), "push", [{"thing": JS.getp(battle.dex.moves.get_(JS.getp(pokemon.set_, "item")), "name"), "inSlot": "Item"}])
		var _it3 = JS.getp(pokemon.set_, "moves")
		var _i4 = 0
		while _i4 < _it3.size():
			var move = _it3[_i4]
			_i4 += 1
			if JS.seq(JS.getp(battle.dex.moves.get_(move), "id"), "metronome"):
				continue
			if JS.getp(battle.dex.abilities.get_(move), "exists"):
				JS.call_method(JS.getp(JS.getp(pokemon.m, "scrambled"), "abilities"), "push", [{"thing": JS.getp(battle.dex.abilities.get_(move), "name"), "inSlot": "Move"}])
			elif JS.getp(battle.dex.items.get_(move), "exists"):
				JS.call_method(JS.getp(JS.getp(pokemon.m, "scrambled"), "items"), "push", [{"thing": JS.getp(battle.dex.items.get_(move), "name"), "inSlot": "Move"}])
		var newMoveSlots = []
		var _it5 = pokemon.baseMoveSlots
		var _i6 = 0
		while _i6 < _it5.size():
			var moveSlot = _it5[_i6]
			_i6 += 1
			if JS.seq(JS.getp(moveSlot, "id"), "metronome"):
				var TeamValidator = JS.getp(JS.require("sim/team-validator"), "TeamValidator")
				var cantMetronome = JS.call_method(JS.call_method(TeamValidator, "get", [battle.format]), "checkCanLearn", [battle.dex.moves.get_("metronome"), pokemon.species])
				if not (cantMetronome):
					newMoveSlots.append(moveSlot)
				else:
					JS.call_method(JS.getp(JS.getp(pokemon.m, "scrambled"), "items"), "push", [{"thing": JS.getp(battle.dex.items.get_("metronome"), "name"), "inSlot": "Move"}])
				continue
			if not (JS.getp(battle.dex.moves.get_(JS.getp(moveSlot, "id")), "exists")):
				continue
			newMoveSlots.append(moveSlot)
		JS.setp((pokemon), "baseMoveSlots", newMoveSlots)
		var _it7 = JS.iter(JS.getp(JS.getp(pokemon.m, "scrambled"), "moves"))
		var _i8 = 0
		while _i8 < _it7.size():
			var scrambledMove = _it7[_i8]
			_i8 += 1
			var move_2 = battle.dex.moves.get_(JS.getp(scrambledMove, "thing"))
			var ppUps = (0 if JS.getp(move_2, "noPPBoosts") else 3)
			var basePP = battle.calculatePP(move_2, ppUps)
			var newMove = {"move": JS.getp(move_2, "name"), "id": JS.getp(move_2, "id"), "pp": basePP, "maxpp": basePP, "target": JS.getp(move_2, "target"), "disabled": false, "used": false}
			pokemon.baseMoveSlots.append(newMove)
			pokemon.ppUps.append(ppUps)
		pokemon.moveSlots = JS.arr_slice(pokemon.baseMoveSlots)

static func _f_onValidateSet_34(battle, set_ = null):
	var fsMove = JS.getp(battle, "dex").moves.get_(JS.getp(JS.getp(set_, "moves"), 0))
	if JS.getp(battle, "ruleTable").isRestricted(("move:" + JS.string(JS.getp(fsMove, "id")))):
		return [(JS.getp(set_, "name") + "'s move " + JS.getp(fsMove, "name") + " cannot be used as a future move.")]

static func _f_onModifyMove_35(battle, move = null, pokemon = null):
	if ((JS.seq(JS.getp(move, "id"), JS.getp(JS.getp(pokemon.moveSlots, 0), "id"))) and (not (JS.truthy(JS.getp(JS.getp(move, "flags"), "futuremove"))))):
		JS.setp(JS.getp(move, "flags"), "futuremove", 1)
		JS.del(JS.getp(move, "flags"), "protect")
		var _f1 = func(source = null, t = null):
			if not (JS.truthy(t.side.addSlotCondition(t, "futuremove"))):
				battle.hint("Future moves fail when the targeted slot already has a future move focused on it.")
				return false
			var moveData = battle.dex.getActiveMove(JS.getp(move, "id"))
			JS.setp(JS.getp(moveData, "flags"), "futuremove", 1)
			JS.del(JS.getp(moveData, "flags"), "protect")
			JS.del(moveData, "smartTarget")
			if JS.seq(JS.getp(moveData, "id"), "beatup"):
				battle.singleEvent("ModifyMove", moveData, JS.NULL, pokemon, JS.NULL, JS.NULL, moveData)
			JS.assign(JS.getp(JS.getp(t.side.slotConditions, t.position), "futuremove"), {"duration": 3, "move": JS.getp(moveData, "id"), "source": source, "moveData": moveData})
			battle.add("-message", (source.name + " foresaw an attack!"))
			return battle.NOT_FAIL
		JS.setp(move, "onTry", _f1)

static func _f_onValidateSet_36(battle, set_ = null, format = null, setHas = null, teamHas = null):
	var species = JS.getp(battle, "dex").species.get_(JS.getp(set_, "species"))
	if JS.getp(JS.getp(battle, "dex").species.get_(JS.getp(species, "baseSpecies")), "isNonstandard"):
		return [(JS.getp(species, "name") + " does not exist in Gen 9.")]
	if (((((not JS.seq(JS.getp(species, "name"), JS.getp(species, "baseSpecies")))) and ((JS.getp(species, "baseSpecies") == "Arceus")))) and ((not JS.seq(JS.getp(JS.getp(battle, "dex").items.get_(JS.getp(set_, "item")), "onPlate"), JS.getp(JS.getp(species, "types"), 0))))):
		return [(JS.getp(species, "name") + " is required to hold the " + JS.getp(JS.getp(species, "requiredItems"), 0) + ".")]

static func _f_onValidateTeam_37(battle, team = null):
	var itemTable = JSSet.new()
	var _it1 = team
	var _i2 = 0
	while _i2 < _it1.size():
		var set_ = _it1[_i2]
		_i2 += 1
		var forte = JS.call_method(battle, "toID", [JS.getp(set_, "item")])
		if not (JS.truthy(forte)):
			continue
		var move = JS.getp(battle, "dex").moves.get_(forte)
		if ((JS.getp(move, "exists")) and ((not JS.seq(JS.getp(move, "id"), "metronome")))):
			if itemTable.has(forte):
				return ["You are limited to one of each move in the item slot per team.", ("(You have more than one " + JS.getp(move, "name") + ".)")]
			itemTable.add(forte)

static func _f_validateSet_38(battle, set_ = null, teamHas = null):
	var item = JS.getp(set_, "item")
	var species = JS.getp(battle, "dex").species.get_(JS.getp(set_, "species"))
	var move = JS.getp(battle, "dex").moves.get_(item)
	if ((((not (JS.getp(move, "exists"))) or (JS.seq(JS.getp(move, "id"), "metronome")))) or ((JS.getp(move, "category") == "Status"))):
		return JS.call_method(battle, "validateSet", [set_, teamHas])
	JS.setp(set_, "item", "")
	var _t1 = JS.call_method(battle, "validateSet", [set_, teamHas])
	var problems = (_t1 if JS.truthy(_t1) else [])
	JS.setp(set_, "item", item)
	if ((JS.call_method(JS.getp(battle, "ruleTable"), "has", ["obtainablemoves"])) and (JS.call_method(battle, "checkCanLearn", [move, species, JS.call_method(battle, "allSources", [species]), set_]))):
		problems.append((JS.getp(species, "name") + " can't learn " + JS.getp(move, "name") + "."))
	if JS.includes(JS.map(JS.getp(set_, "moves"), JS.getp(battle, "toID")), JS.getp(move, "id")):
		problems.append("Moves in the item slot can't be in the moveslots as well.")
	if JS.call_method(JS.getp(battle, "ruleTable"), "has", [("-move:" + JS.string(JS.getp(move, "id")))]):
		problems.append(("The move " + JS.getp(move, "name") + " is fully banned."))
	var _f2 = func(secondary = null):
		return ((JS.to_num((null if JS.nullish(JS.getp(secondary, "boosts")) else JS.getp(JS.getp(secondary, "boosts"), "accuracy"))) < 0) if JS.truthy((null if JS.nullish(JS.getp(secondary, "boosts")) else JS.getp(JS.getp(secondary, "boosts"), "accuracy"))) else (null if JS.nullish(JS.getp(secondary, "boosts")) else JS.getp(JS.getp(secondary, "boosts"), "accuracy")))
	var accuracyLoweringMove = (null if JS.nullish(JS.getp(move, "secondaries")) else JS.call_method(JS.getp(move, "secondaries"), "some", [_f2]))
	var _f3 = func(secondary_2 = null):
		return JS.seq(JS.getp(secondary_2, "volatileStatus"), "flinch")
	var flinchMove = (null if JS.nullish(JS.getp(move, "secondaries")) else JS.call_method(JS.getp(move, "secondaries"), "some", [_f3]))
	var _f4 = func(secondary_3 = null):
		return JS.seq(JS.getp(secondary_3, "status"), "frz")
	var _t5 = (null if JS.nullish(JS.getp(move, "secondaries")) else JS.call_method(JS.getp(move, "secondaries"), "some", [_f4]))
	var freezeMove = (_t5 if (_t5) else JS.seq(JS.getp(move, "id"), "triattack"))
	if ((JS.getp(battle, "ruleTable").isRestricted(("move:" + JS.string(JS.getp(move, "id"))))) or (((((((((((((((((((accuracyLoweringMove) or (JS.getp(move, "ohko")))) or (JS.truthy(JS.getp(move, "multihit"))))) or (JS.seq(JS.getp(move, "id"), "beatup")))) or (JS.truthy(JS.getp(JS.getp(move, "flags"), "charge"))))) or ((JS.to_num(JS.getp(move, "priority")) > 0)))) or (JS.truthy(JS.getp(move, "damageCallback"))))) or (flinchMove))) or (freezeMove))) and (not (JS.call_method(JS.getp(battle, "ruleTable"), "has", [("+move:" + JS.string(JS.getp(move, "id")))])))))):
		problems.append(("The move " + JS.getp(move, "name") + " can't be used as an item."))
	return (problems if JS.truthy(problems.size()) else JS.NULL)

static func _f_onBegin_39(battle):
	var _it1 = battle.getAllPokemon()
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		var move = battle.dex.getActiveMove(JS.getp(pokemon.set_, "item"))
		if ((JS.getp(move, "exists")) and ((not (JS.getp(move, "category") == "Status")))):
			JS.setp(pokemon.m, "forte", move)
			pokemon.item = "mail"

static func _f_onModifyMove_40(battle, move = null, pokemon = null, target = null):
	var forte = JS.getp(pokemon.m, "forte")
	if (((not (JS.getp(move, "category") == "Status"))) and (JS.truthy(forte))):
		JS.setp(move, "flags", JS.merge([JS.getp(move, "flags"), JS.getp(forte, "flags")]))
		if JS.truthy(JS.getp(forte, "self")):
			if ((JS.truthy(JS.getp(JS.getp(forte, "self"), "onHit"))) and (JS.truthy((null if JS.nullish(JS.getp(move, "self")) else JS.getp(JS.getp(move, "self"), "onHit"))))):
				for _k1 in JS.keys(JS.getp(forte, "self")):
					var i = _k1
					if i.begins_with("onHit"):
						continue
					JS.setp((JS.getp(move, "self")), i, JS.getp((JS.getp(forte, "self")), i))
			else:
				JS.setp(move, "self", JS.merge([JS.getp(move, "self"), JS.getp(forte, "self")]))
		if JS.truthy((null if JS.nullish(JS.getp(forte, "selfBoost")) else JS.getp(JS.getp(forte, "selfBoost"), "boosts"))):
			if not (JS.truthy((null if JS.nullish(JS.getp(move, "selfBoost")) else JS.getp(JS.getp(move, "selfBoost"), "boosts")))):
				JS.setp(move, "selfBoost", {"boosts": {}})
			var boostid = null
			for _k2 in JS.keys(JS.getp(JS.getp(forte, "selfBoost"), "boosts")):
				boostid = _k2
				if not (JS.truthy(JS.getp(JS.getp(JS.getp(move, "selfBoost"), "boosts"), boostid))):
					JS.setp(JS.getp(JS.getp(move, "selfBoost"), "boosts"), boostid, 0)
				JS.setp(JS.getp(JS.getp(move, "selfBoost"), "boosts"), boostid, JS.getp(JS.getp(JS.getp(move, "selfBoost"), "boosts"), boostid) + JS.getp(JS.getp(JS.getp(forte, "selfBoost"), "boosts"), boostid))
		if JS.truthy(JS.getp(forte, "secondaries")):
			JS.setp(move, "secondaries", ([] + JS.iter(((JS.getp(move, "secondaries") if JS.truthy(JS.getp(move, "secondaries")) else []))) + JS.iter(JS.getp(forte, "secondaries"))))
		JS.setp(move, "critRatio", ((((JS.getp(move, "critRatio") if JS.truthy(JS.getp(move, "critRatio")) else 1)) + ((JS.getp(forte, "critRatio") if JS.truthy(JS.getp(forte, "critRatio")) else 1))) - 1))
		var VALID_PROPERTIES = ["alwaysHit", "basePowerCallback", "breaksProtect", "chloroblastRecoil", "drain", "forceSTAB", "forceSwitch", "hasCrashDamage", "hasSheerForce", "ignoreAbility", "ignoreAccuracy", "ignoreDefensive", "ignoreEvasion", "ignoreImmunity", "mindBlownRecoil", "noDamageVariance", "ohko", "overrideDefensivePokemon", "overrideDefensiveStat", "overrideOffensivePokemon", "overrideOffensiveStat", "pseudoWeather", "recoil", "selfdestruct", "selfSwitch", "sleepUsable", "smartTarget", "stealsBoosts", "thawsTarget", "volatileStatus", "willCrit"]
		var _it3 = VALID_PROPERTIES
		var _i4 = 0
		while _i4 < _it3.size():
			var property = _it3[_i4]
			_i4 += 1
			if JS.truthy(JS.getp(forte, property)):
				JS.setp(move, property, JS.getp(forte, property))
		if JS.truthy(JS.getp(forte, "onEffectiveness")):
			var _f5 = func(typeMod = null, t = null, type = null, m = null):
				return JS.call_fn(JS.getp(forte, "onEffectiveness"), battle, [typeMod, t, type, m])
			JS.setp(move, "onEffectiveness", _f5)
		(null if JS.nullish(JS.getp(forte, "onModifyMove")) else JS.call_fn(JS.getp(forte, "onModifyMove"), battle, [move, pokemon, target]))

static func _f_onModifyPriority_41(battle, priority = null, source = null, target = null, move = null):
	var forte = (null if JS.nullish(source) else JS.getp(source.m, "forte"))
	if (((not (JS.getp(move, "category") == "Status"))) and (JS.truthy(forte))):
		if ((source.hasAbility("Triage")) and (JS.truthy(JS.getp(JS.getp(forte, "flags"), "heal")))):
			return (priority + ((0 if JS.truthy(JS.getp(JS.getp(move, "flags"), "heal")) else 3)))
		return JS.add(priority, JS.getp(forte, "priority"))

static func _f_onModifyType_42(battle, move = null, pokemon = null, target = null):
	var forte = JS.getp(pokemon.m, "forte")
	if (((not (JS.getp(move, "category") == "Status"))) and (JS.truthy(forte))):
		battle.singleEvent("ModifyType", forte, JS.NULL, pokemon, target, move, move)

static func _f_onHit_43(battle, target = null, source = null, move = null):
	var forte = JS.getp(source.m, "forte")
	if (((not ((null if JS.nullish(move) else JS.getp(move, "category")) == "Status"))) and (JS.truthy(forte))):
		battle.singleEvent("Hit", forte, {}, target, source, move)
		if JS.truthy(JS.getp(forte, "self")):
			battle.singleEvent("Hit", JS.getp(forte, "self"), {}, source, source, move)
		battle.singleEvent("AfterHit", forte, {}, target, source, move)

static func _f_onAfterSubDamage_44(battle, damage = null, target = null, source = null, move = null):
	var forte = JS.getp(source.m, "forte")
	if (((not ((null if JS.nullish(move) else JS.getp(move, "category")) == "Status"))) and (JS.truthy(forte))):
		battle.singleEvent("AfterSubDamage", forte, JS.NULL, target, source, move, damage)

static func _f_onModifySecondaries_45(battle, secondaries = null, target = null, source = null, move = null):
	var _f1 = func(s = null):
		return (not not (JS.truthy(JS.getp(s, "self"))))
	if JS.some(secondaries, _f1):
		JS.setp(move, "selfDropped", false)

static func _f_onAfterMoveSecondarySelf_46(battle, source = null, target = null, move = null):
	var forte = JS.getp(source.m, "forte")
	if (((not ((null if JS.nullish(move) else JS.getp(move, "category")) == "Status"))) and (JS.truthy(forte))):
		battle.singleEvent("AfterMoveSecondarySelf", forte, JS.NULL, source, target, move)

static func _f_onBasePower_47(battle, basePower = null, source = null, target = null, move = null):
	var forte = JS.getp(source.m, "forte")
	if (((not (JS.getp(move, "category") == "Status"))) and (JS.truthy((null if JS.nullish(forte) else JS.getp(forte, "onBasePower"))))):
		JS.call_fn(JS.getp(forte, "onBasePower"), battle, [basePower, source, target, move])

static func _f_getItem_48(battle):
	var move = battle.battle.dex.moves.get_(JS.getp(battle.m, "forte"))
	if not (JS.getp(move, "exists")):
		return JS.call_fn(JS.getp(battle, "getItem"), battle, [])
	return JS.merge([battle.battle.dex.items.get_("mail"), {"name": JS.getp(move, "name"), "id": JS.getp(move, "id"), "ignoreKlutz": true, "onTakeItem": false}])

static func _f_getEvoFamily_49(battle, speciesid = null):
	var species = JS.call_method(JS.getp(PSDexMod.Dex, "species"), "get", [speciesid])
	while JS.truthy(JS.getp(species, "prevo")):
		var prevoSpecies = JS.call_method(JS.getp(PSDexMod.Dex, "species"), "get", [JS.getp(species, "prevo")])
		if (JS.to_num(JS.getp(JS.getp(prevoSpecies, "evos"), "length")) > 1):
			break
		species = prevoSpecies
	return JS.getp(species, "id")

static func _f_validateSet_50(battle, set_ = null, teamHas = null):
	if not (JS.truthy(JS.getp(teamHas, "abilityMap"))):
		JS.setp(teamHas, "abilityMap", {})
		var _it1 = JS.iter(JS.call_method(JS.getp(PSDexMod.Dex, "species"), "all", []))
		var _i2 = 0
		while _i2 < _it1.size():
			var pokemon = _it1[_i2]
			_i2 += 1
			if ((JS.truthy(JS.getp(pokemon, "isNonstandard"))) and (not (JS.call_method(JS.getp(battle, "ruleTable"), "has", [("+tag:" + JS.string(JS.call_method(battle, "toID", [JS.getp(pokemon, "isNonstandard")])))])))):
				continue
			if JS.truthy(JS.getp(pokemon, "battleOnly")):
				continue
			if JS.getp(battle, "ruleTable").isBannedSpecies(pokemon):
				continue
			var _it3 = JS.values(JS.getp(pokemon, "abilities"))
			var _i4 = 0
			while _i4 < _it3.size():
				var key = _it3[_i4]
				_i4 += 1
				var abilityId = JS.call_fn(JS.getp(battle, "dex").toID, JS.getp(battle, "dex"), [key])
				if JS.has_key(JS.getp(teamHas, "abilityMap"), abilityId):
					JS.call_method(JS.getp(JS.getp(teamHas, "abilityMap"), abilityId), JS.key(("push" if JS.truthy(JS.getp(pokemon, "evos")) else "unshift")), [JS.getp(pokemon, "id")])
				else:
					JS.setp(JS.getp(teamHas, "abilityMap"), abilityId, [JS.getp(pokemon, "id")])
	var problem = JS.call_method(battle, "validateForme", [set_])
	if JS.truthy(problem.size()):
		return problem
	var species = JS.getp(battle, "dex").species.get_(JS.getp(set_, "species"))
	if ((not (JS.getp(species, "exists"))) or ((JS.to_num(JS.getp(species, "num")) < 1))):
		return [("The Pokémon \"" + JS.getp(set_, "species") + "\" does not exist.")]
	if ((JS.getp(species, "isNonstandard")) and (not (JS.call_method(JS.getp(battle, "ruleTable"), "has", [("+tag:" + JS.string(JS.call_method(battle, "toID", [JS.getp(species, "isNonstandard")])))])))):
		return [(JS.getp(species, "name") + " is not obtainable in Generation " + JS.string(JS.getp(battle, "dex").gen) + ".")]
	var name_ = JS.getp(set_, "name")
	if JS.getp(battle, "ruleTable").isBannedSpecies(species):
		return JS.call_method(battle, "validateSet", [set_, teamHas])
	var ability = JS.getp(battle, "dex").abilities.get_(JS.getp(set_, "ability"))
	if ((not (JS.getp(ability, "exists"))) or (JS.getp(ability, "isNonstandard"))):
		return [(name_ + " needs to have a valid ability.")]
	var pokemonWithAbility = JS.getp(JS.getp(teamHas, "abilityMap"), JS.getp(ability, "id"))
	if not (JS.truthy(pokemonWithAbility)):
		return [(JS.getp(ability, "name") + " is not available on a legal Pokémon.")]
	JS.setp((JS.getp(battle, "format")), "debug", true)
	if not (JS.truthy(JS.getp(teamHas, "abilitySources"))):
		JS.setp(teamHas, "abilitySources", {})
	JS.setp(JS.getp(teamHas, "abilitySources"), JS.call_method(battle, "toID", [JS.getp(set_, "species")]), [])
	var validSources = JS.getp(JS.getp(teamHas, "abilitySources"), JS.call_method(battle, "toID", [JS.getp(set_, "species")]))
	var canonicalSource = ""
	var hpType = JS.getp(set_, "hpType")
	var _it5 = JS.iter(pokemonWithAbility)
	var _i6 = 0
	while _i6 < _it5.size():
		var donor = _it5[_i6]
		_i6 += 1
		var donorSpecies = JS.getp(battle, "dex").species.get_(donor)
		var format = JS.getp(battle, "format")
		if not (JS.truthy(JS.getp(format, "getEvoFamily"))):
			format = JS.getp(battle, "dex").formats.get_("gen9inheritance")
		var evoFamily = JS.call_method(format, "getEvoFamily", [JS.getp(donorSpecies, "id")])
		if JS.includes(validSources, evoFamily):
			continue
		JS.setp(set_, "species", JS.getp(donorSpecies, "name"))
		JS.setp(set_, "name", JS.getp(donorSpecies, "baseSpecies"))
		var min20IVs = ["Iron Boulder", "Gouging Fire", "Iron Crown", "Raging Bolt"]
		if JS.includes(min20IVs, JS.getp(donorSpecies, "name")):
			var iv = null
			for _k7 in JS.keys(JS.getp(set_, "ivs")):
				iv = _k7
				if (JS.to_num(JS.getp(JS.getp(set_, "ivs"), iv)) < 20):
					JS.setp(JS.getp(set_, "ivs"), iv, 20)
		var problems = JS.call_method(battle, "validateSet", [set_, teamHas])
		if not (JS.truthy((null if JS.nullish(problems) else JS.getp(problems, "length")))):
			validSources.append(evoFamily)
			canonicalSource = JS.getp(donorSpecies, "name")
		if (validSources.size() > 1):
			break
	JS.setp((JS.getp(battle, "format")), "debug", false)
	JS.setp(set_, "name", name_)
	JS.setp(set_, "species", JS.getp(species, "name"))
	JS.setp(set_, "hpType", hpType)
	if not (JS.truthy(validSources.size())):
		if (JS.to_num(JS.getp(pokemonWithAbility, "length")) > 1):
			return [(name_ + "'s set is illegal.")]
		return [(name_ + " has an illegal set with an ability from " + JS.getp(JS.getp(battle, "dex").species.get_(JS.getp(pokemonWithAbility, 0)), "name") + ".")]
	JS.setp(set_, "pokeball", ((JS.getp(set_, "pokeball") if (JS.getp(set_, "pokeball")) else "") + "0" + canonicalSource))
	return JS.NULL

static func _f_onValidateTeam_51(battle, team = null, f = null, teamHas = null):
	if JS.call_method(JS.getp(battle, "ruleTable"), "has", ["abilityclause"]):
		var abilityTable = JS.getp(battle, "dex").Multiset.new()
		var base = {"airlock": "cloudnine", "armortail": "queenlymajesty", "battlearmor": "shellarmor", "clearbody": "whitesmoke", "dazzling": "queenlymajesty", "emergencyexit": "wimpout", "filter": "solidrock", "gooey": "tanglinghair", "insomnia": "vitalspirit", "ironbarbs": "roughskin", "keeneye": "illuminate", "libero": "protean", "minus": "plus", "moxie": "chillingneigh", "powerofalchemy": "receiver", "propellertail": "stalwart", "teravolt": "moldbreaker", "turboblaze": "moldbreaker"}
		var num = JS.parse_int(JS.getp(battle, "ruleTable").valueRules.get_("abilityclause"))
		var _it1 = team
		var _i2 = 0
		while _i2 < _it1.size():
			var set_ = _it1[_i2]
			_i2 += 1
			var ability = JS.call_method(battle, "toID", [JS.getp(JS.split(JS.getp(set_, "ability"), "0"), 0)])
			if not (JS.truthy(ability)):
				continue
			if JS.has_key(base, ability):
				ability = JS.getp(base, ability)
			if (JS.call_method(abilityTable, "get", [ability]) >= num):
				return [("You are limited to " + JS.string(num) + " of each ability by " + JS.string(num) + " Ability Clause."), ("(You have more than " + JS.string(num) + " " + JS.getp(JS.getp(battle, "dex").abilities.get_(ability), "name") + " variants)")]
			JS.call_method(abilityTable, "add", [ability])
	var evoFamilyLists = []
	var _it3 = team
	var _i4 = 0
	while _i4 < _it3.size():
		var set__2 = _it3[_i4]
		_i4 += 1
		var abilitySources = (null if JS.nullish(JS.getp(teamHas, "abilitySources")) else JS.getp(JS.getp(teamHas, "abilitySources"), JS.call_method(battle, "toID", [JS.getp(set__2, "species")])))
		if not (JS.truthy(abilitySources)):
			continue
		var format = JS.getp(battle, "format")
		if not (JS.truthy(JS.getp(format, "getEvoFamily"))):
			format = JS.getp(battle, "dex").formats.get_("gen9inheritance")
		evoFamilyLists.append(JS.call_method(abilitySources, "map", [JS.getp(format, "getEvoFamily")]))
	var requiredFamilies = {}
	var _it5 = evoFamilyLists
	var _i6 = 0
	while _i6 < _it5.size():
		var evoFamilies = _it5[_i6]
		_i6 += 1
		if (not JS.seq(JS.getp(evoFamilies, "length"), 1)):
			continue
		var _t7 = evoFamilies
		var familyId = JS.getp(_t7, 0)
		if not (JS.has_key(requiredFamilies, familyId)):
			JS.setp(requiredFamilies, familyId, 1)
		else:
			JS.setp(requiredFamilies, familyId, JS.to_num(JS.getp(requiredFamilies, familyId)) + 1)
		if (JS.to_num(JS.getp(requiredFamilies, familyId)) > 1):
			return ["You are limited to up to one inheritance from each evolution family by the Donor Clause.", ("(You inherit more than once from " + JS.getp(JS.getp(battle, "dex").species.get_(familyId), "name") + ").")]

static func _f_onBegin_52(battle):
	var _it1 = battle.getAllPokemon()
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		if JS.call_method(pokemon.pokeball, "includes", ["0"]):
			var donor = JS.getp(JS.call_method(pokemon.pokeball, "split", ["0"]), 1)
			JS.setp(pokemon.m, "donor", JS.call_fn(battle.toID, battle, [donor]))
			JS.setp((pokemon), "pokeball", JS.call_fn(battle.toID, battle, [JS.getp(JS.call_method(pokemon.pokeball, "split", ["0"]), 0)]))

static func _f_onSwitchIn_53(battle, pokemon = null):
	if not (JS.truthy(JS.getp(pokemon.m, "donor"))):
		return null
	var donorTemplate = battle.dex.species.get_(JS.getp(pokemon.m, "donor"))
	if not (JS.getp(donorTemplate, "exists")):
		return null
	battle.add("-start", pokemon, JS.getp(donorTemplate, "name"), "[silent]")

static func _f_onValidateSet_54(battle, set_ = null):
	var problems = []
	var _it1 = JS.iter(JS.entries_of(JS.getp(set_, "moves")))
	var _i2 = 0
	while _i2 < _it1.size():
		var _t3 = _it1[_i2]
		var i = JS.getp(_t3, 0)
		var moveid = JS.getp(_t3, 1)
		_i2 += 1
		var move = JS.getp(battle, "dex").moves.get_(moveid)
		if ((JS.includes([0, 1], i)) and (JS.getp(battle, "ruleTable").isRestricted(("move:" + JS.string(JS.getp(move, "id")))))):
			problems.append(((JS.getp(set_, "name") if (JS.getp(set_, "name")) else JS.getp(set_, "species")) + "'s move " + JS.getp(move, "name") + " cannot be linked."))
	return problems

static func _f_onSwitchIn_55(battle, pokemon = null):
	battle.add("-start", pokemon, JS.getp(pokemon.getNature(), "name"), "[silent]")

static func _f_statModify_56(battle, baseStats = null, set_ = null, statName = null):
	var tr_ = battle.trunc
	var nature = battle.dex.natures.get_(JS.getp(set_, "nature"))
	var baseStatName = statName
	if JS.getp(nature, "plus"):
		if JS.seq(statName, JS.getp(nature, "minus")):
			baseStatName = JS.getp(nature, "plus")
		elif JS.seq(statName, JS.getp(nature, "plus")):
			baseStatName = JS.getp(nature, "minus")
	var stat = JS.getp(baseStats, baseStatName)
	if (statName == "hp"):
		return JS.invoke(tr_, [(JS.div((JS.invoke(tr_, [((((2 * stat) + JS.getp(JS.getp(set_, "ivs"), statName)) + JS.invoke(tr_, [JS.div(JS.getp(JS.getp(set_, "evs"), statName), 4)])) + 100)]) * JS.getp(set_, "level")), 100) + 10)])
	stat = JS.invoke(tr_, [(JS.div((JS.invoke(tr_, [(((2 * stat) + JS.getp(JS.getp(set_, "ivs"), statName)) + JS.invoke(tr_, [JS.div(JS.getp(JS.getp(set_, "evs"), statName), 4)]))]) * JS.getp(set_, "level")), 100) + 5)])
	if JS.seq(JS.getp(nature, "plus"), statName):
		stat = (JS.min_(stat, 595) if JS.call_method(battle.ruleTable, "has", ["overflowstatmod"]) else stat)
		stat = JS.invoke(tr_, [JS.div(JS.invoke(tr_, [(stat * 110), 16]), 100)])
	return stat

static func _f_getDamage_57(battle, source = null, target = null, move = null, suppressMessages = null):
	if suppressMessages == null:
		suppressMessages = false
	if (JS.type_of(move) == "string"):
		move = battle.dex.getActiveMove(move)
	if (JS.type_of(move) == "number"):
		var basePower = move
		move = JS.getp(PSDexMod.Dex, "Move").new({"basePower": basePower, "type": "???", "category": "Physical", "willCrit": false})
		JS.setp(move, "hit", 0)
	if not (target.runImmunity(move, (not suppressMessages))):
		return false
	if JS.getp(move, "ohko"):
		return (target.hp if JS.seq(battle.battle.gen, 3) else target.maxhp)
	if JS.truthy(JS.getp(move, "damageCallback")):
		return JS.call_fn(JS.getp(move, "damageCallback"), battle.battle, [source, target])
	if JS.seq(JS.getp(move, "damage"), "level"):
		return source.level
	elif JS.truthy(JS.getp(move, "damage")):
		return JS.getp(move, "damage")
	var category = battle.battle.getCategory(move)
	var basePower_2 = JS.getp(move, "basePower")
	if JS.truthy(JS.getp(move, "basePowerCallback")):
		basePower_2 = JS.call_fn(JS.getp(move, "basePowerCallback"), battle.battle, [source, target, move])
	if not (JS.truthy(basePower_2)):
		return (null if JS.seq(basePower_2, 0) else basePower_2)
	basePower_2 = JS.call_fn(battle.battle.clampIntRange, battle.battle, [basePower_2, 1])
	var critMult = null
	var critRatio = battle.battle.runEvent("ModifyCritRatio", source, target, move, (JS.getp(move, "critRatio") if JS.truthy(JS.getp(move, "critRatio")) else 0))
	if (JS.to_num(battle.battle.gen) <= 5):
		critRatio = JS.call_fn(battle.battle.clampIntRange, battle.battle, [critRatio, 0, 5])
		critMult = [0, 16, 8, 4, 3, 2]
	else:
		critRatio = JS.call_fn(battle.battle.clampIntRange, battle.battle, [critRatio, 0, 4])
		if JS.seq(battle.battle.gen, 6):
			critMult = [0, 16, 8, 2, 1]
		else:
			critMult = [0, 24, 8, 2, 1]
	var moveHit = target.getMoveHitData(move)
	JS.setp(moveHit, "crit", (JS.getp(move, "willCrit") if (JS.getp(move, "willCrit")) else false))
	if (JS.getp(move, "willCrit") == null):
		if JS.truthy(critRatio):
			JS.setp(moveHit, "crit", battle.battle.randomChance(1, JS.getp(critMult, critRatio)))
	if JS.getp(moveHit, "crit"):
		JS.setp(moveHit, "crit", battle.battle.runEvent("CriticalHit", target, JS.NULL, move))
	basePower_2 = battle.battle.runEvent("BasePower", source, target, move, basePower_2, true)
	if not (JS.truthy(basePower_2)):
		return 0
	basePower_2 = JS.call_fn(battle.battle.clampIntRange, battle.battle, [basePower_2, 1])
	if ((((not (JS.truthy(JS.getp(source.volatiles, "dynamax")))) and (JS.getp(move, "isMax")))) or (((JS.getp(move, "isMax")) and (JS.getp(battle.dex.moves.get_(JS.getp(move, "baseMove")), "isMax"))))):
		basePower_2 = 0
	var dexMove = battle.dex.moves.get_(JS.getp(move, "id"))
	if ((((((((((source.terastallized) and (((not JS.includes(source.stellarBoostedTypes, JS.getp(move, "type"))) if (source.terastallized == "Stellar") else source.hasType(JS.getp(move, "type")))))) and ((basePower_2 < 60)))) and ((JS.to_num(JS.getp(dexMove, "priority")) <= 0)))) and (not (JS.truthy(JS.getp(dexMove, "multihit")))))) and (not (((((JS.seq(JS.getp(move, "basePower"), 0)) or (JS.seq(JS.getp(move, "basePower"), 150)))) and (JS.truthy(JS.getp(move, "basePowerCallback"))))))):
		basePower_2 = 60
	var level = source.level
	var attacker = (target if JS.seq(JS.getp(move, "overrideOffensivePokemon"), "target") else source)
	var defender = (source if JS.seq(JS.getp(move, "overrideDefensivePokemon"), "source") else target)
	var isPhysical = (JS.getp(move, "category") == "Physical")
	var attackStat = (JS.getp(move, "overrideOffensiveStat") if (JS.getp(move, "overrideOffensiveStat")) else (("atk" if isPhysical else "spa")))
	var defenseStat = (JS.getp(move, "overrideDefensiveStat") if (JS.getp(move, "overrideDefensiveStat")) else (("def" if isPhysical else "spd")))
	var statTable = {"atk": "Atk", "def": "Def", "spa": "SpA", "spd": "SpD", "spe": "Spe"}
	var otherHalf = {"atk": "spa", "def": "spd", "spa": "atk", "spd": "def"}
	var atkBoosts = JS.getp(attacker.boosts, attackStat)
	var defBoosts = JS.getp(defender.boosts, defenseStat)
	var otherAtkBoosts = (0 if (attackStat == "spe") else JS.getp(attacker.boosts, JS.getp(otherHalf, attackStat)))
	var otherDefBoosts = (0 if (defenseStat == "spe") else JS.getp(defender.boosts, JS.getp(otherHalf, defenseStat)))
	var ignoreNegativeOffensive = (not not (JS.getp(move, "ignoreNegativeOffensive")))
	var ignorePositiveDefensive = (not not (JS.getp(move, "ignorePositiveDefensive")))
	if JS.getp(moveHit, "crit"):
		ignoreNegativeOffensive = true
		ignorePositiveDefensive = true
	var ignoreOffensive = (not not (((JS.getp(move, "ignoreOffensive")) or (((ignoreNegativeOffensive) and ((((atkBoosts < 0)) or ((otherAtkBoosts < 0)))))))))
	var ignoreDefensive = (not not (((JS.getp(move, "ignoreDefensive")) or (((ignorePositiveDefensive) and ((((defBoosts > 0)) or ((otherDefBoosts > 0)))))))))
	if ignoreOffensive:
		battle.battle.debug("Negating (sp)atk boost/penalty.")
		if (atkBoosts < 0):
			atkBoosts = 0
		if (otherAtkBoosts < 0):
			otherAtkBoosts = 0
	if ignoreDefensive:
		battle.battle.debug("Negating (sp)def boost/penalty.")
		if (defBoosts > 0):
			defBoosts = 0
		if (otherDefBoosts > 0):
			otherDefBoosts = 0
	var attack = attacker.calculateStat(attackStat, atkBoosts, 1, source)
	var defense = defender.calculateStat(defenseStat, defBoosts, 1, target)
	if JS.truthy(JS.getp(otherHalf, attackStat)):
		attack = attack + attacker.calculateStat(JS.getp(otherHalf, attackStat), otherAtkBoosts, 1, source)
	if JS.truthy(JS.getp(otherHalf, defenseStat)):
		defense = defense + defender.calculateStat(JS.getp(otherHalf, defenseStat), otherDefBoosts, 1, target)
	attackStat = (("atk" if (category == "Physical") else "spa"))
	attack = battle.battle.runEvent(("Modify" + JS.getp(statTable, attackStat)), source, target, move, attack)
	defense = battle.battle.runEvent(("Modify" + JS.getp(statTable, defenseStat)), target, source, move, defense)
	if (((((JS.to_num(battle.battle.gen) <= 4)) and (JS.includes(["explosion", "selfdestruct"], JS.getp(move, "id"))))) and ((defenseStat == "def"))):
		defense = JS.call_fn(battle.battle.clampIntRange, battle.battle, [JS.floor_(JS.div(defense, 2)), 1])
	var tr_ = battle.battle.trunc
	var baseDamage = JS.invoke(tr_, [JS.div(JS.invoke(tr_, [JS.div(JS.invoke(tr_, [((JS.invoke(tr_, [(JS.div((2 * level), 5) + 2)]) * basePower_2) * attack)]), defense)]), 50)])
	return battle.modifyDamage(baseDamage, source, target, move, suppressMessages)

static func _f_onBegin_58(battle):
	var _it1 = battle.getAllPokemon()
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		JS.setp(pokemon.m, "trackPP", JSMap.new())

static func _f_onBeforeSwitchIn_59(battle, pokemon = null):
	JS.setp(pokemon.m, "curMoves", JS.call_fn(battle.dex.deepClone, battle.dex, [pokemon.moves]))
	var ngas = false
	var _it1 = battle.getAllActive()
	var _i2 = 0
	while _i2 < _it1.size():
		var poke = _it1[_i2]
		_i2 += 1
		if JS.seq(JS.call_fn(battle.toID, battle, [poke.ability]), ("neutralizinggas")):
			ngas = true
			break
	var BAD_ABILITIES = ["trace", "imposter", "neutralizinggas", "illusion", "wanderingspirit"]
	var _f3 = func(mon = null):
		return ((((mon) and ((not JS.seq(mon, pokemon))))) and (not (mon.fainted)))
	var ally = JS.find(pokemon.side.active, _f3)
	if ((ally) and ((not JS.seq(ally.ability, pokemon.ability)))):
		if ((not (JS.getp(pokemon.m, "innate"))) and (not (JS.includes(BAD_ABILITIES, JS.call_fn(battle.toID, battle, [ally.ability]))))):
			JS.setp(pokemon.m, "innate", ("ability:" + JS.string(ally.ability)))
			if ((((not (ngas)) or (JS.truthy(JS.getp(JS.getp(ally.getAbility(), "flags"), "cantsuppress"))))) or (pokemon.hasItem("Ability Shield"))):
				JS.setp(pokemon.volatiles, JS.getp(pokemon.m, "innate"), battle.initEffectState({"id": JS.getp(pokemon.m, "innate"), "target": pokemon, "pic": ally}))
		if ((not (JS.getp(ally.m, "innate"))) and (not (JS.includes(BAD_ABILITIES, JS.call_fn(battle.toID, battle, [pokemon.ability]))))):
			JS.setp(ally.m, "innate", ("ability:" + JS.string(pokemon.ability)))
			if ((((not (ngas)) or (JS.truthy(JS.getp(JS.getp(pokemon.getAbility(), "flags"), "cantsuppress"))))) or (ally.hasItem("Ability Shield"))):
				JS.setp(ally.volatiles, JS.getp(ally.m, "innate"), battle.initEffectState({"id": JS.getp(ally.m, "innate"), "target": ally, "pic": pokemon}))

static func _f_onSwitchOut_60(battle, pokemon = null):
	if JS.getp(pokemon.m, "innate"):
		pokemon.removeVolatile(JS.getp(pokemon.m, "innate"))
		JS.del(pokemon.m, "innate")
	var _f1 = func(mon = null):
		return ((((mon) and ((not JS.seq(mon, pokemon))))) and (not (mon.fainted)))
	var ally = JS.find(pokemon.side.active, _f1)
	if (null if JS.nullish(ally) else JS.getp(ally.m, "innate")):
		ally.removeVolatile(JS.getp(ally.m, "innate"))
		JS.del(ally.m, "innate")

static func _f_onFaint_61(battle, pokemon = null):
	if JS.getp(pokemon.m, "innate"):
		pokemon.removeVolatile(JS.getp(pokemon.m, "innate"))
		JS.del(pokemon.m, "innate")
	var _f1 = func(mon = null):
		return ((((mon) and ((not JS.seq(mon, pokemon))))) and (not (mon.fainted)))
	var ally = JS.find(pokemon.side.active, _f1)
	if (null if JS.nullish(ally) else JS.getp(ally.m, "innate")):
		ally.removeVolatile(JS.getp(ally.m, "innate"))
		JS.del(ally.m, "innate")

static func _f_onValidateSet_62(battle, set_ = null):
	var species = JS.getp(battle, "dex").species.get_(JS.getp(set_, "species"))
	var _f1 = func(key = null):
		return (((not (key == "S"))) and ((((not (key == "H"))) or (not (JS.getp(species, "unreleasedHidden"))))))
	var _f2 = func(key_2 = null):
		return JS.getp(JS.getp(species, "abilities"), key_2)
	var _f3 = func(ability = null):
		return (not JS.seq(ability, JS.getp(set_, "ability")))
	var unSeenAbilities = JS.filter(JS.map(JS.filter(JS.keys(JS.getp(species, "abilities")), _f1), _f2), _f3)
	if ((JS.truthy(unSeenAbilities.size())) and ((not JS.seq(JS.call_method(battle, "toID", [JS.getp(set_, "ability")]), JS.call_method(battle, "toID", [JS.getp(JS.getp(species, "abilities"), "S")]))))):
		var _it4 = unSeenAbilities
		var _i5 = 0
		while _i5 < _it4.size():
			var abilityName = _it4[_i5]
			_i5 += 1
			var banReason = JS.getp(battle, "ruleTable").check(("ability:" + JS.string(JS.call_method(battle, "toID", [abilityName]))))
			if banReason:
				return [(JS.getp(set_, "name") + "'s ability " + abilityName + " is " + banReason + ".")]

static func _f_onBegin_63(battle):
	var _it1 = battle.getAllPokemon()
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		if JS.seq(pokemon.ability, JS.call_fn(battle.toID, battle, [JS.getp(JS.getp(pokemon.species, "abilities"), "S")])):
			continue
		var _f3 = func(key = null):
			return (((not (key == "S"))) and ((((not (key == "H"))) or (not (JS.getp(pokemon.species, "unreleasedHidden"))))))
		var _f4 = func(key_2 = null):
			return JS.call_fn(battle.toID, battle, [JS.getp(JS.getp(pokemon.species, "abilities"), key_2)])
		var _f5 = func(ability = null):
			return (not JS.seq(ability, pokemon.ability))
		JS.setp(pokemon.m, "innates", JS.filter(JS.map(JS.filter(JS.keys(JS.getp(pokemon.species, "abilities")), _f3), _f4), _f5))

static func _f_onBeforeSwitchIn_64(battle, pokemon = null):
	if JS.truthy(JS.getp(pokemon.m, "innates")):
		var _it1 = JS.iter(JS.getp(pokemon.m, "innates"))
		var _i2 = 0
		while _i2 < _it1.size():
			var innate = _it1[_i2]
			_i2 += 1
			if pokemon.hasAbility(innate):
				continue
			var effect = ("ability:" + JS.string(JS.call_fn(battle.toID, battle, [innate])))
			JS.setp(pokemon.volatiles, effect, battle.initEffectState({"id": effect, "target": pokemon}))

static func _f_onSwitchOut_65(battle, pokemon = null):
	var _f3 = func(i = null):
		return i.begins_with("ability:")
	var _it1 = JS.filter(JS.keys(pokemon.volatiles), _f3)
	var _i2 = 0
	while _i2 < _it1.size():
		var innate = _it1[_i2]
		_i2 += 1
		pokemon.removeVolatile(innate)

static func _f_onFaint_66(battle, pokemon = null):
	var _f3 = func(i = null):
		return i.begins_with("ability:")
	var _it1 = JS.filter(JS.keys(pokemon.volatiles), _f3)
	var _i2 = 0
	while _i2 < _it1.size():
		var innate = _it1[_i2]
		_i2 += 1
		var innateEffect = battle.dex.conditions.get_(innate)
		battle.singleEvent("End", innateEffect, JS.NULL, pokemon)

static func _f_onAfterMega_67(battle, pokemon = null):
	var _f3 = func(i = null):
		return i.begins_with("ability:")
	var _it1 = JS.filter(JS.keys(pokemon.volatiles), _f3)
	var _i2 = 0
	while _i2 < _it1.size():
		var innate = _it1[_i2]
		_i2 += 1
		pokemon.removeVolatile(innate)
	JS.setp(pokemon.m, "innates", null)

static func _f_validateSet_68(battle, set_ = null, teamHas = null):
	var pokemoves = 0
	var problems = []
	var moves = []
	if JS.truthy((null if JS.nullish(JS.getp(set_, "moves")) else JS.getp(set_, "moves").size())):
		if (JS.getp(set_, "moves").size() > JS.to_num(JS.getp(battle, "ruleTable").maxMoveCount)):
			problems.append((JS.getp(set_, "name") + " has " + JS.string(JS.getp(set_, "moves").size()) + " moves, which is more than the limit of " + JS.string(JS.getp(battle, "ruleTable").maxMoveCount) + "."))
			return problems
		var originalMoves = ([] + JS.iter(JS.getp(set_, "moves")))
		JS.setp(set_, "moves", [])
		var _it1 = originalMoves
		var _i2 = 0
		while _i2 < _it1.size():
			var moveid = _it1[_i2]
			_i2 += 1
			var pokemove = JS.getp(battle, "dex").species.get_(moveid)
			if not (JS.getp(pokemove, "exists")):
				JS.getp(set_, "moves").append(moveid)
				continue
			if ((JS.getp(pokemove, "isNonstandard")) and (not (((((JS.call_method(JS.getp(battle, "ruleTable"), "has", [("+tag:" + JS.string(JS.call_method(battle, "toID", [JS.getp(pokemove, "isNonstandard")])))])) or (JS.call_method(JS.getp(battle, "ruleTable"), "has", [("+pokemon:" + JS.string(JS.getp(pokemove, "id")))])))) or (JS.call_method(JS.getp(battle, "ruleTable"), "has", [("+basepokemon:" + JS.string(JS.call_method(battle, "toID", [JS.getp(pokemove, "baseSpecies")])))])))))):
				problems.append((JS.getp(pokemove, "isNonstandard") + " Pokémon are not allowed to be used as Pokemoves."))
				continue
			if ((JS.getp(battle, "ruleTable").isRestrictedSpecies(pokemove)) or (JS.getp(battle, "ruleTable").isBannedSpecies(pokemove))):
				problems.append((JS.getp(pokemove, "name") + " is unable to be used as a Pokemove."))
				continue
			pokemoves = pokemoves + 1
			moves.append(moveid)
	var _t3 = JS.getp(battle, "ruleTable").valueRules.get_("allowedpokemoves")
	var allowedPokemoves = JS.to_num((_t3 if (_t3) else "1"))
	if (pokemoves > allowedPokemoves):
		JS.push(problems, [(JS.getp(set_, "species") + " has " + JS.string(pokemoves) + " Pokemoves."), ("(Pokémon can only have " + JS.string(allowedPokemoves) + " Pokemove" + ("" if JS.seq(allowedPokemoves, 1) else "s") + " each.)")])
	if JS.truthy(JS.call_method(battle, "validateSet", [set_, teamHas])):
		return JS.call_method(battle, "validateSet", [set_, teamHas])
	JS.push(JS.getp(set_, "moves"), JS.iter(moves))
	return (problems if JS.truthy(problems.size()) else JS.NULL)

static func _f_onBegin_69(battle):
	var _it1 = battle.getAllPokemon()
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		JS.setp(pokemon.m, "pokemoves", [])
		var _it3 = pokemon.moves
		var _i4 = 0
		while _i4 < _it3.size():
			var move = _it3[_i4]
			_i4 += 1
			var pokemove = battle.dex.species.get_(move)
			if JS.getp(pokemove, "exists"):
				JS.call_method(JS.getp(pokemon.m, "pokemoves"), "push", [pokemove])
				var _f5 = func(x = null):
					return JS.seq(JS.getp(x, "id"), JS.getp(pokemove, "id"))
				var idx = JS.find_index(pokemon.moveSlots, _f5)
				if (idx >= 0):
					JS.setp(pokemon.baseMoveSlots, idx, {"move": JS.getp(pokemove, "name"), "id": JS.getp(pokemove, "id"), "pp": 8, "maxpp": 8, "target": "normal", "disabled": false, "disabledSource": "", "used": false})
					JS.setp(pokemon.moveSlots, idx, JS.getp(pokemon.baseMoveSlots, idx))

static func _f_onSwitchIn_70(battle, pokemon = null):
	if not (JS.truthy((null if JS.nullish(JS.getp(pokemon.m, "pokemoves")) else JS.getp(JS.getp(pokemon.m, "pokemoves"), "length")))):
		return null
	var _it1 = JS.iter(JS.getp(pokemon.m, "pokemoves"))
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemove = _it1[_i2]
		_i2 += 1
		battle.add("-start", pokemon, JS.getp(pokemove, "name"), "[silent]")

static func _f_onModifyMove_71(battle, move = null, pokemon = null, target = null):
	var species = battle.dex.species.get_(JS.getp(move, "id"))
	if JS.getp(species, "exists"):
		JS.setp(move, "type", JS.getp(JS.getp(species, "types"), 0))
		JS.setp(move, "basePower", JS.max_(JS.getp(JS.getp(species, "baseStats"), "atk"), JS.getp(JS.getp(species, "baseStats"), "spa")))
		JS.setp(move, "accuracy", 100)
		JS.setp(move, "flags", {})
		JS.setp(JS.getp(move, "flags"), "protect", 1)
		JS.setp(move, "category", ("Special" if (JS.to_num(JS.getp(JS.getp(species, "baseStats"), "spa")) > JS.to_num(JS.getp(JS.getp(species, "baseStats"), "atk"))) else ("Physical" if (JS.to_num(JS.getp(JS.getp(species, "baseStats"), "spa")) < JS.to_num(JS.getp(JS.getp(species, "baseStats"), "atk"))) else ("Physical" if (pokemon.getStat("atk", false, true) > pokemon.getStat("spa", false, true)) else "Special"))))
		var _f1 = func(t = null, s = null, m = null):
			if JS.seq(JS.getp(s.getAbility(), "name"), JS.getp(JS.getp(species, "abilities"), "0")):
				return null
			var effect = ("ability:" + JS.string(JS.call_fn(battle.toID, battle, [JS.getp(JS.getp(species, "abilities"), "0")])))
			if JS.truthy(JS.getp(s.volatiles, effect)):
				return null
			s.addVolatile(effect)
			if JS.truthy(JS.getp(s.volatiles, effect)):
				JS.setp((JS.getp(s.volatiles, effect)), "id", JS.call_fn(battle.toID, battle, [effect]))
				JS.setp((JS.getp(s.volatiles, effect)), "target", s)
		JS.setp(move, "onAfterHit", _f1)
		var _f2 = func(d = null, t_2 = null, s_2 = null, m_2 = null):
			if JS.seq(JS.getp(s_2.getAbility(), "name"), JS.getp(JS.getp(species, "abilities"), "0")):
				return null
			var effect_2 = ("ability:" + JS.string(JS.call_fn(battle.toID, battle, [JS.getp(JS.getp(species, "abilities"), "0")])))
			if JS.truthy(JS.getp(s_2.volatiles, effect_2)):
				return null
			s_2.addVolatile(effect_2)
			if JS.truthy(JS.getp(s_2.volatiles, effect_2)):
				JS.setp((JS.getp(s_2.volatiles, effect_2)), "id", JS.call_fn(battle.toID, battle, [effect_2]))
				JS.setp((JS.getp(s_2.volatiles, effect_2)), "target", s_2)
		JS.setp(move, "onAfterSubDamage", _f2)

static func _f_switchIn_72(battle, pokemon = null, pos = null, sourceEffect = null, isDrag = null):
	if ((not (pokemon)) or (pokemon.isActive)):
		battle.battle.hint("A switch failed because the Pokémon trying to switch in is already in.")
		return false
	var side = pokemon.side
	if (pos >= side.active.size()):
		JS.throw_error(JS.error(("Invalid switch position " + JS.string(pos) + " / " + JS.string(side.active.size())), "Error"))
		return null
	var oldActive = JS.getp(side.active, pos)
	var unfaintedActive = (oldActive if JS.truthy((null if JS.nullish(oldActive) else oldActive.hp)) else JS.NULL)
	if unfaintedActive:
		oldActive.beingCalledBack = true
		var switchCopyFlag = false
		if ((JS.truthy(sourceEffect)) and (JS.type_of(JS.getp((sourceEffect), "selfSwitch")))):
			if (JS.type_of(JS.getp((sourceEffect), "selfSwitch")) == "string"):
				switchCopyFlag = JS.getp((sourceEffect), "selfSwitch")
		else:
			if ((not (isDrag)) and (not (JS.truthy(sourceEffect)))):
				switchCopyFlag = "copyvolatile"
		if ((not (oldActive.skipPursuit)) and (not (isDrag))):
			battle.battle.runEvent("BeforeSwitchOut", oldActive)
			if (JS.to_num(battle.battle.gen) >= 5):
				battle.battle.eachEvent("Update")
		oldActive.skipPursuit = false
		if not (JS.truthy(battle.battle.runEvent("SwitchOut", oldActive))):
			return false
		if not (JS.truthy(oldActive.hp)):
			return false
		oldActive.illusion = JS.NULL
		battle.battle.singleEvent("End", oldActive.getAbility(), oldActive.abilityState, oldActive)
		battle.battle.singleEvent("End", oldActive.getItem(), oldActive.itemState, oldActive)
		battle.battle.queue.cancelAction(oldActive)
		var newMove = JS.NULL
		if ((JS.seq(battle.battle.gen, 4)) and (JS.truthy(sourceEffect))):
			newMove = oldActive.lastMove
		if switchCopyFlag:
			pokemon.copyVolatileFrom(oldActive, switchCopyFlag)
		if JS.truthy(newMove):
			pokemon.lastMove = newMove
		oldActive.clearVolatile()
	if oldActive:
		oldActive.isActive = false
		oldActive.isStarted = false
		oldActive.usedItemThisTurn = false
		oldActive.statsRaisedThisTurn = false
		oldActive.statsLoweredThisTurn = false
		oldActive.position = pokemon.position
		if oldActive.fainted:
			oldActive.status = ""
		pokemon.position = pos
		JS.setp(side.pokemon, pokemon.position, pokemon)
		JS.setp(side.pokemon, oldActive.position, oldActive)
	pokemon.isActive = true
	JS.setp(side.active, pos, pokemon)
	pokemon.activeTurns = 0
	pokemon.activeMoveActions = 0
	var _it1 = pokemon.moveSlots
	var _i2 = 0
	while _i2 < _it1.size():
		var moveSlot = _it1[_i2]
		_i2 += 1
		JS.setp(moveSlot, "used", false)
	pokemon.abilityState = battle.battle.initEffectState({"id": pokemon.ability, "target": pokemon})
	pokemon.itemState = battle.battle.initEffectState({"id": pokemon.item, "target": pokemon})
	battle.battle.runEvent("BeforeSwitchIn", pokemon)
	if JS.truthy(sourceEffect):
		battle.battle.add(("drag" if isDrag else "switch"), pokemon, pokemon.getFullDetails, ("[from] " + JS.string(sourceEffect)))
	else:
		battle.battle.add(("drag" if isDrag else "switch"), pokemon, pokemon.getFullDetails)
	pokemon.previouslySwitchedIn = JS.to_num(pokemon.previouslySwitchedIn) + 1
	if ((isDrag) and ((JS.to_num(battle.battle.gen) >= 5))):
		battle.runSwitch(pokemon)
	else:
		battle.battle.queue.insertChoice({"choice": "runSwitch", "pokemon": pokemon})
	return true

static func _f_onValidateRule_73(battle):
	if (not (JS.getp(JS.getp(battle, "format"), "gameType") == "singles")):
		JS.throw_error(JS.error(("Sharing is Caring currently does not support " + JS.getp(JS.getp(battle, "format"), "gameType") + " battles."), "Error"))
		return null

static func _f_getSharedItems_74(battle, pokemon = null):
	var items = JSSet.new()
	var _it1 = pokemon.side.pokemon
	var _i2 = 0
	while _i2 < _it1.size():
		var ally = _it1[_i2]
		_i2 += 1
		if ((not (JS.truthy(ally.item))) or (ally.fainted)):
			continue
		items.add(ally.item)
	items.delete(pokemon.item)
	return items

static func _f_onBeforeSwitchIn_75(battle, pokemon = null):
	var format = battle.format
	if not (JS.truthy(JS.getp(format, "getSharedItems"))):
		format = battle.dex.formats.get_("gen9sharingiscaring")
	if not (JS.truthy(JS.getp(pokemon.m, "sharedItemsUsed"))):
		JS.setp(pokemon.m, "sharedItemsUsed", [])
	var _it1 = JS.iter(JS.call_method(format, "getSharedItems", [pokemon]))
	var _i2 = 0
	while _i2 < _it1.size():
		var item = _it1[_i2]
		_i2 += 1
		if JS.truthy(JS.call_method(JS.getp(pokemon.m, "sharedItemsUsed"), "includes", [item])):
			continue
		var effect = ("item:" + JS.string(JS.call_fn(battle.toID, battle, [item])))
		JS.setp(pokemon.volatiles, effect, battle.initEffectState({"id": effect, "target": pokemon}))

static func _f_onValidateRule_76(battle):
	if (not JS.seq(JS.getp(battle, "dex").gen, 9)):
		JS.throw_error(JS.error("Tera Donation is not supported in generations without terastallization.", "Error"))
		return null

static func _f_onSwitchIn_77(battle, pokemon = null):
	if JS.seq(battle.turn, 0):
		battle.actions.terastallize(pokemon)
		var teraType = pokemon.teraType
		var _it1 = pokemon.side.pokemon
		var _i2 = 0
		while _i2 < _it1.size():
			var poke = _it1[_i2]
			_i2 += 1
			JS.setp(poke.m, "thirdType", teraType)
	if not (pokemon.terastallized):
		battle.add("-start", pokemon, "typechange", JS.join(((pokemon.illusion if (pokemon.illusion) else pokemon)).getTypes(true), "/"), "[silent]")

static func _f_onModifyMove_78(battle, move = null, pokemon = null, target = null):
	if JS.seq(JS.getp(move, "id"), "terablast"):
		var teraType = JS.getp(pokemon.m, "thirdType")
		var _f1 = func(p = null, t = null, m = null):
			if JS.seq(((p.terastallized if (p.terastallized) else teraType)), "Stellar"):
				return 100
			return 80
		JS.setp(move, "basePowerCallback", _f1)
		if JS.truthy(teraType):
			if (pokemon.getStat("atk", false, true) > pokemon.getStat("spa", false, true)):
				JS.setp(move, "category", "Physical")
			if JS.seq(teraType, "Stellar"):
				JS.setp(move, "self", {"boosts": {"atk": -1, "spa": -1}})

static func _f_onModifyType_79(battle, move = null, pokemon = null, target = null):
	if JS.seq(JS.getp(move, "id"), "terablast"):
		var teraType = JS.getp(pokemon.m, "thirdType")
		if JS.truthy(teraType):
			JS.setp(move, "type", teraType)

static func _f_onPrepareHit_80(battle, target = null, source = null, move = null):
	if ((JS.seq(JS.getp(move, "id"), "terablast")) and (JS.truthy(JS.getp(source.m, "thirdType")))):
		battle.attrLastMove(("[anim] Tera Blast " + JS.string(JS.getp(source.m, "thirdType"))))

static func _f_modifyDamage_81(battle, baseDamage = null, pokemon = null, target = null, move = null, suppressMessages = null):
	var tr_ = battle.battle.trunc
	if not (JS.getp(move, "type")):
		JS.setp(move, "type", "???")
	var type = JS.getp(move, "type")
	baseDamage = baseDamage + 2
	if JS.getp(move, "spreadHit"):
		var spreadModifier = (0.5 if (battle.battle.gameType == "freeforall") else 0.75)
		battle.battle.debug(("Spread modifier: " + JS.string(spreadModifier)))
		baseDamage = battle.battle.modify(baseDamage, spreadModifier)
	elif ((JS.seq(JS.getp(move, "multihitType"), "parentalbond")) and ((JS.to_num(JS.getp(move, "hit")) > 1))):
		var bondModifier = (0.25 if (JS.to_num(battle.battle.gen) > 6) else 0.5)
		battle.battle.debug(("Parental Bond modifier: " + JS.string(bondModifier)))
		baseDamage = battle.battle.modify(baseDamage, bondModifier)
	baseDamage = battle.battle.priorityEvent("WeatherModifyDamage", pokemon, target, move, baseDamage)
	var isCrit = JS.getp(target.getMoveHitData(move), "crit")
	if isCrit:
		baseDamage = JS.invoke(tr_, [(baseDamage * ((JS.getp(move, "critModifier") if JS.truthy(JS.getp(move, "critModifier")) else ((1.5 if (JS.to_num(battle.battle.gen) >= 6) else 2)))))])
	baseDamage = battle.battle.randomizer(baseDamage)
	if (not (type == "???")):
		var stab = 1
		var isSTAB = ((((JS.getp(move, "forceSTAB")) or (pokemon.hasType(type)))) or (JS.includes(pokemon.getTypes(false, true), type)))
		if isSTAB:
			stab = 1.5
		if JS.seq(((pokemon.terastallized if (pokemon.terastallized) else JS.getp(pokemon.m, "thirdType"))), "Stellar"):
			if not (JS.includes(pokemon.stellarBoostedTypes, type)):
				stab = (2 if isSTAB else [4915, 4096])
				if (not (JS.getp(pokemon.species, "name") == "Terapagos-Stellar")):
					pokemon.stellarBoostedTypes.append(type)
		else:
			if ((JS.seq(pokemon.terastallized, type)) and (JS.includes(pokemon.getTypes(false, true), type))):
				stab = 2
			stab = battle.battle.runEvent("ModifySTAB", pokemon, target, move, stab)
		baseDamage = battle.battle.modify(baseDamage, stab)
	var typeMod = target.runEffectiveness(move)
	typeMod = JS.call_fn(battle.battle.clampIntRange, battle.battle, [typeMod, -6, 6])
	JS.setp(target.getMoveHitData(move), "typeMod", typeMod)
	if (typeMod > 0):
		if not (suppressMessages):
			battle.battle.add("-supereffective", target)
		var i = 0
		while (i < typeMod):
			baseDamage = baseDamage * 2
			i = i + 1
	if (typeMod < 0):
		if not (suppressMessages):
			battle.battle.add("-resisted", target)
		var i_2 = 0
		while (i_2 > typeMod):
			baseDamage = JS.invoke(tr_, [JS.div(baseDamage, 2)])
			i_2 = i_2 - 1
	if ((isCrit) and (not (suppressMessages))):
		battle.battle.add("-crit", target)
	if ((((JS.seq(pokemon.status, "brn")) and ((JS.getp(move, "category") == "Physical")))) and (not (pokemon.hasAbility("guts")))):
		if (((JS.to_num(battle.battle.gen) < 6)) or ((not JS.seq(JS.getp(move, "id"), "facade")))):
			baseDamage = battle.battle.modify(baseDamage, 0.5)
	if ((JS.seq(battle.battle.gen, 5)) and (not (JS.truthy(baseDamage)))):
		baseDamage = 1
	baseDamage = battle.battle.runEvent("ModifyDamage", pokemon, target, move, baseDamage)
	var bypassProtect = JS.getp(target.getMoveHitData(move), "bypassProtect")
	if JS.truthy(bypassProtect):
		baseDamage = battle.battle.modify(baseDamage, 0.25)
		if (((not JS.seq(bypassProtect, true))) and ((JS.getp(bypassProtect, "effectType") == "Ability"))):
			battle.battle.add("-ability", pokemon, JS.getp(bypassProtect, "name"))
		battle.battle.add("-zbroken", target)
	if (((not JS.seq(battle.battle.gen, 5))) and (not (JS.truthy(baseDamage)))):
		return 1
	return JS.invoke(tr_, [baseDamage, 16])

static func _f_getTypes_82(battle, excludeAdded = null, preterastallized = null):
	if ((((not (preterastallized)) and (battle.terastallized))) and ((not (battle.terastallized == "Stellar")))):
		return [battle.terastallized]
	var types = battle.battle.runEvent("Type", battle, JS.NULL, JS.NULL, battle.types)
	if not (JS.truthy(JS.getp(types, "length"))):
		JS.call_method(types, "push", [("Normal" if (JS.to_num(battle.battle.gen) >= 5) else "???")])
	if ((not (excludeAdded)) and (battle.addedType)):
		return JS.call_method(types, "concat", [battle.addedType])
	var addTeraType = JS.getp(battle.m, "thirdType")
	if JS.truthy(addTeraType):
		return JS.array_from(JSSet.new(([] + JS.iter(types) + [addTeraType])))
	return types

static func _f_runEffectiveness_83(battle, move = null):
	if ((((battle.terastallized) or (JS.truthy(JS.getp(battle.m, "thirdType"))))) and ((JS.getp(move, "type") == "Stellar"))):
		return 1
	var totalTypeMod = 0
	var _it1 = battle.getTypes()
	var _i2 = 0
	while _i2 < _it1.size():
		var type = _it1[_i2]
		_i2 += 1
		var typeMod = battle.battle.dex.getEffectiveness(move, type)
		typeMod = battle.battle.singleEvent("Effectiveness", move, JS.NULL, battle, type, move, typeMod)
		totalTypeMod = JS.add(totalTypeMod, battle.battle.runEvent("Effectiveness", battle, type, move, typeMod))
	return totalTypeMod

static func _f_onSwitchIn_84(battle, pokemon = null):
	battle.add("-start", pokemon, pokemon.teraType, "[silent]")

static func _f_onBegin_85(battle):
	var _it1 = battle.getAllPokemon()
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		pokemon.hpType = JS.replace(JS.replace(JS.replace(JS.replace(JS.replace(JS.replace(pokemon.hpType, JS.regex("(Ghost|Fairy)", "g"), "Psychic"), JS.regex("Bug", "g"), "Grass"), JS.regex("Ice", "g"), "Water"), JS.regex("(Rock|Ground)", "g"), "Fighting"), JS.regex("Flying", "g"), "Normal"), JS.regex("Poison", "g"), "Dark")
		pokemon.teraType = JS.replace(JS.replace(JS.replace(JS.replace(JS.replace(JS.replace(pokemon.teraType, JS.regex("(Ghost|Fairy)", "g"), "Psychic"), JS.regex("Bug", "g"), "Grass"), JS.regex("Ice", "g"), "Water"), JS.regex("(Rock|Ground)", "g"), "Fighting"), JS.regex("Flying", "g"), "Normal"), JS.regex("Poison", "g"), "Dark")

static func _f_onSwitchIn_86(battle, pokemon = null):
	battle.add("-start", pokemon, "typechange", JS.join(((pokemon.illusion if (pokemon.illusion) else pokemon)).getTypes(true), "/"), "[silent]")
	pokemon.apparentType = JS.join(pokemon.getTypes(true), "/")

static func _f_onAfterMega_87(battle, pokemon = null):
	battle.add("-start", pokemon, "typechange", JS.join(((pokemon.illusion if (pokemon.illusion) else pokemon)).getTypes(true), "/"), "[silent]")
	pokemon.apparentType = JS.join(pokemon.getTypes(true), "/")

static func _f_onValidateTeam_88(battle, team = null):
	var familyTable = JSSet.new()
	var _it1 = team
	var _i2 = 0
	while _i2 < _it1.size():
		var set_ = _it1[_i2]
		_i2 += 1
		var species = JS.getp(battle, "dex").species.get_(JS.getp(set_, "species"))
		while JS.getp(species, "prevo"):
			species = JS.getp(battle, "dex").species.get_(JS.getp(species, "prevo"))
		if familyTable.has(JS.getp(species, "id")):
			return ["You are limited to one Pok&eacute;mon from each family by the Family Clause.", ("(You have more than one evolution of " + JS.getp(species, "name") + ".)")]
		familyTable.add(JS.getp(species, "id"))

static func _f_tiebreak_89(battle):
	if battle.ended:
		return false
	battle.inputLog.append(">tiebreak")
	battle.add("message", "Time's up! Going to tiebreaker...")
	var _f2 = func(side = null):
		var _f1 = func(pokemon = null):
			return (not pokemon.fainted)
		return (JS.filter(side.pokemon, _f1).size())
	var notFainted = JS.map(battle.sides, _f2)
	var _f3 = func(side_2 = null, i = null):
		return ((side_2.name + ": " + JS.string(JS.getp(notFainted, i)) + " Pokemon left"))
	battle.add("-message", JS.join(JS.map(battle.sides, _f3), "; "))
	var maxNotFainted = JS.max_.callv(JS.iter(notFainted))
	var _f4 = func(side_3 = null, i_2 = null):
		return JS.seq(JS.getp(notFainted, i_2), maxNotFainted)
	var tiedSides = JS.filter(battle.sides, _f4)
	if (tiedSides.size() <= 1):
		return battle.win(JS.getp(tiedSides, 1))
	var _f7 = func(side_4 = null):
		var _f5 = func(pokemon_2 = null):
			return JS.div(pokemon_2.hp, pokemon_2.maxhp)
		var _f6 = func(a = null, b = null):
			return (a + b)
		return (JS.div((JS.reduce(JS.map(side_4.pokemon, _f5), _f6) * 100), 6))
	var hpPercentage = JS.map(tiedSides, _f7)
	var _f8 = func(side_5 = null, i_3 = null):
		return ((side_5.name + ": " + JS.string(JS.round_(JS.getp(hpPercentage, i_3))) + "% total HP left"))
	battle.add("-message", JS.join(JS.map(tiedSides, _f8), "; "))
	var maxPercentage = JS.max_.callv(JS.iter(hpPercentage))
	var _f9 = func(side_6 = null, i_4 = null):
		return JS.seq(JS.getp(hpPercentage, i_4), maxPercentage)
	tiedSides = JS.filter(tiedSides, _f9)
	if (tiedSides.size() <= 1):
		return battle.win(JS.getp(tiedSides, 1))
	var _f12 = func(side_7 = null):
		var _f10 = func(pokemon_3 = null):
			return pokemon_3.hp
		var _f11 = func(a_2 = null, b_2 = null):
			return (a_2 + b_2)
		return (JS.reduce(JS.map(side_7.pokemon, _f10), _f11))
	var hpTotal = JS.map(tiedSides, _f12)
	var _f13 = func(side_8 = null, i_5 = null):
		return ((side_8.name + ": " + JS.string(JS.round_(JS.getp(hpTotal, i_5))) + " total HP left"))
	battle.add("-message", JS.join(JS.map(tiedSides, _f13), "; "))
	var maxTotal = JS.max_.callv(JS.iter(hpTotal))
	var _f14 = func(side_9 = null, i_6 = null):
		return JS.seq(JS.getp(hpTotal, i_6), maxTotal)
	tiedSides = JS.filter(tiedSides, _f14)
	if (tiedSides.size() <= 1):
		return battle.win(JS.getp(tiedSides, 1))
	return battle.tie()

static func _f_checkWin_90(battle, faintData = null):
	var team1PokemonLeft = JS.getp(battle.sides, 0).pokemonLeft
	var team2PokemonLeft = JS.getp(battle.sides, 1).pokemonLeft
	if ((not (JS.truthy(team1PokemonLeft))) and (not (JS.truthy(team2PokemonLeft)))):
		battle.win(((null if JS.nullish(faintData) else JS.getp(faintData, "target").side) if ((null if JS.nullish(faintData) else JS.getp(faintData, "target").side)) else JS.NULL))
		return true
	var _it1 = battle.sides
	var _i2 = 0
	while _i2 < _it1.size():
		var side = _it1[_i2]
		_i2 += 1
		if not (JS.truthy(side.pokemonLeft)):
			battle.win(side)
			return true

static func _f_onValidateTeam_91(battle, team = null, format = null, teamHas = null):
	var problems = []
	if not (JS.truthy(JS.getp(teamHas, "trademarks"))):
		return null
	var _it1 = JS.iter(JS.call_method(JS.getp(teamHas, "trademarks"), "keys", []))
	var _i2 = 0
	while _i2 < _it1.size():
		var trademark = _it1[_i2]
		_i2 += 1
		if (JS.to_num(JS.call_method(JS.getp(teamHas, "trademarks"), "get", [trademark])) > 1):
			JS.push(problems, ["You are limited to 1 of each Trademark.", ("(You have " + JS.string(JS.call_method(JS.getp(teamHas, "trademarks"), "get", [trademark])) + " Pokémon with " + JS.string(trademark) + " as a Trademark.)")])
	return problems

static func _f_validateSet_92(battle, set_ = null, teamHas = null):
	var dex = JS.getp(battle, "dex")
	var ability = dex.moves.get_(JS.getp(set_, "ability"))
	if not (JS.getp(ability, "exists")):
		return JS.call_method(battle, "validateSet", [set_, teamHas])
	if (not (JS.getp(ability, "category") == "Status")):
		return [(JS.getp(ability, "name") + " is not a status move and cannot be used as a trademark.")]
	if JS.getp(battle, "ruleTable").isRestricted(("move:" + JS.string(JS.getp(ability, "id")))):
		return [(JS.getp(ability, "name") + " is restricted from being used as a trademark.")]
	if JS.includes(JS.map(JS.getp(set_, "moves"), JS.getp(battle, "toID")), JS.getp(ability, "id")):
		return [(JS.getp(set_, "name") + " may not use " + JS.getp(ability, "name") + " as both a trademark and one of its moves simultaneously.")]
	var customRules = (JS.getp(JS.getp(battle, "format"), "customRules") if JS.truthy(JS.getp(JS.getp(battle, "format"), "customRules")) else [])
	if not (JS.includes(customRules, "!obtainableabilities")):
		customRules.append("!obtainableabilities")
	if not (JS.includes(customRules, "+noability")):
		customRules.append("+noability")
	var TeamValidator = JS.getp(JS.require("sim/team-validator"), "TeamValidator")
	var validator = TeamValidator.new(dex.formats.get_((JS.string(JS.getp(JS.getp(battle, "format"), "id")) + "@@@" + JS.join(customRules, ","))))
	var moves = JS.getp(set_, "moves")
	JS.setp(set_, "moves", [JS.getp(ability, "id")])
	JS.setp(set_, "ability", "No Ability")
	var _t1 = JS.call_method(validator, "validateSet", [set_, {}])
	var problems = (_t1 if JS.truthy(_t1) else [])
	if JS.truthy(problems.size()):
		return problems
	JS.setp(set_, "moves", moves)
	JS.setp(set_, "ability", "No Ability")
	var _t2 = JS.call_method(validator, "validateSet", [set_, teamHas])
	problems = JS.concat(problems, [(_t2 if JS.truthy(_t2) else [])])
	JS.setp(set_, "ability", JS.getp(ability, "id"))
	if not (JS.truthy(JS.getp(teamHas, "trademarks"))):
		JS.setp(teamHas, "trademarks", JS.getp(battle, "dex").Multiset.new())
	JS.call_method(JS.getp(teamHas, "trademarks"), "add", [JS.getp(ability, "name")])
	return (problems if JS.truthy(problems.size()) else JS.NULL)

static func _f_onModifyMove_93(battle, move = null, pokemon = null, target = null):
	if (JS.getp(move, "category") == "Status"):
		return null
	var specialTypes = ["Dark", "Dragon", "Electric", "Fairy", "Fire", "Grass", "Ice", "Psychic", "Water"]
	if JS.includes(specialTypes, JS.getp(move, "type")):
		JS.setp(move, "category", "Special")
	elif (JS.getp(move, "type") == "Stellar"):
		JS.setp(move, "category", ("Physical" if (pokemon.getStat("atk", false, true) > pokemon.getStat("spa", false, true)) else "Special"))
	else:
		JS.setp(move, "category", "Physical")

static func _f_onValidateTeam_94(battle, team = null):
	var itemTable = JSSet.new()
	var _it1 = team
	var _i2 = 0
	while _i2 < _it1.size():
		var set_ = _it1[_i2]
		_i2 += 1
		var item = JS.getp(battle, "dex").items.get_(JS.getp(set_, "item"))
		if ((((((not (((JS.getp(item, "forcedForme")) and (not (JS.getp(item, "zMove")))))) and (not (JS.truthy(JS.getp(item, "megaStone")))))) and (not (JS.getp(item, "isPrimalOrb"))))) and (not (JS.getp(item, "name").begins_with("Rusted")))):
			continue
		var natdex = JS.call_method(JS.getp(battle, "ruleTable"), "has", ["natdexmod"])
		if ((natdex) and ((not JS.seq(JS.getp(item, "id"), "ultranecroziumz")))):
			continue
		var species = JS.getp(battle, "dex").species.get_(JS.getp(set_, "species"))
		if ((JS.getp(species, "isNonstandard")) and (not (JS.call_method(JS.getp(battle, "ruleTable"), "has", [("+tag:" + JS.string(JS.call_method(battle, "toID", [JS.getp(species, "isNonstandard")])))])))):
			return [(JS.getp(species, "baseSpecies") + " does not exist in gen 9.")]
		if (((((((((null if JS.nullish(JS.getp(item, "itemUser")) else JS.call_method(JS.getp(item, "itemUser"), "includes", [JS.getp(species, "name")]))) or (JS.seq(JS.getp(item, "forcedForme"), JS.getp(species, "name"))))) and (not (JS.truthy(JS.getp(item, "megaStone")))))) and (not (JS.getp(item, "isPrimalOrb"))))) or (((((natdex) and (JS.getp(species, "name").begins_with("Necrozma-")))) and (JS.seq(JS.getp(item, "id"), "ultranecroziumz"))))):
			continue
		if ((JS.getp(battle, "ruleTable").isRestrictedSpecies(species)) or (JS.seq(JS.call_method(battle, "toID", [JS.getp(set_, "ability")]), "powerconstruct"))):
			return [(JS.getp(species, "name") + " is not allowed to hold " + JS.getp(item, "name") + ".")]
		if itemTable.has(JS.getp(item, "id")):
			return ["You are limited to one of each Mega Stone/Primal Orb/Rusted item/Origin item/Ogerpon Mask/Arceus Plate/Silvally Memory.", ("(You have more than one " + JS.getp(item, "name") + ")")]
		itemTable.add(JS.getp(item, "id"))

static func _f_onBegin_95(battle):
	var _it1 = battle.getAllPokemon()
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		JS.setp(pokemon.m, "originalSpecies", JS.getp(pokemon.baseSpecies, "name"))

static func _f_onSwitchIn_96(battle, pokemon = null):
	var originalSpecies = battle.dex.species.get_(JS.getp((pokemon.species), "originalSpecies"))
	if JS.getp(originalSpecies, "exists"):
		var _t1 = ((null if JS.nullish(JS.getp(originalSpecies, "requiredItems")) else JS.getp(JS.getp(originalSpecies, "requiredItems"), 0)) if ((null if JS.nullish(JS.getp(originalSpecies, "requiredItems")) else JS.getp(JS.getp(originalSpecies, "requiredItems"), 0))) else JS.getp(originalSpecies, "requiredItem"))
		battle.add("-start", pokemon, (_t1 if (_t1) else JS.getp(originalSpecies, "requiredMove")), "[silent]")
		var oSpecies = battle.dex.species.get_(JS.getp(pokemon.m, "originalSpecies"))
		if (not JS.seq(JS.join(JS.getp(oSpecies, "types"), "/"), JS.join(JS.getp(pokemon.species, "types"), "/"))):
			battle.add("-start", pokemon, "typechange", JS.join(JS.getp(pokemon.species, "types"), "/"), "[silent]", "[from] format: Mix and Mega")

static func _f_onSwitchOut_97(battle, pokemon = null):
	var originalSpecies = battle.dex.species.get_(JS.getp((pokemon.species), "originalSpecies"))
	if ((JS.getp(originalSpecies, "exists")) and ((not JS.seq(JS.getp(pokemon.m, "originalSpecies"), JS.getp(originalSpecies, "baseSpecies"))))):
		var _t1 = ((null if JS.nullish(JS.getp(originalSpecies, "requiredItems")) else JS.getp(JS.getp(originalSpecies, "requiredItems"), 0)) if ((null if JS.nullish(JS.getp(originalSpecies, "requiredItems")) else JS.getp(JS.getp(originalSpecies, "requiredItems"), 0))) else JS.getp(originalSpecies, "requiredItem"))
		battle.add("-end", pokemon, (_t1 if (_t1) else JS.getp(originalSpecies, "requiredMove")), "[silent]")

static func _f_onValidateTeam_98(battle, team = null):
	var itemTable = JSSet.new()
	var _it1 = team
	var _i2 = 0
	while _i2 < _it1.size():
		var set_ = _it1[_i2]
		_i2 += 1
		var item = JS.getp(battle, "dex").items.get_(JS.getp(set_, "item"))
		if ((((((not (((JS.getp(item, "forcedForme")) and (not (JS.getp(item, "zMove")))))) and (not (JS.truthy(JS.getp(item, "megaStone")))))) and (not (JS.getp(item, "isPrimalOrb"))))) and (not (JS.getp(item, "name").begins_with("Rusted")))):
			continue
		var natdex = JS.call_method(JS.getp(battle, "ruleTable"), "has", ["natdexmod"])
		if ((natdex) and ((not JS.seq(JS.getp(item, "id"), "ultranecroziumz")))):
			continue
		var species = JS.getp(battle, "dex").species.get_(JS.getp(set_, "species"))
		if ((JS.getp(species, "isNonstandard")) and (not (JS.call_method(JS.getp(battle, "ruleTable"), "has", [("+tag:" + JS.string(JS.call_method(battle, "toID", [JS.getp(species, "isNonstandard")])))])))):
			return [(JS.getp(species, "baseSpecies") + " does not exist in gen 9.")]
		if (((((((((null if JS.nullish(JS.getp(item, "itemUser")) else JS.call_method(JS.getp(item, "itemUser"), "includes", [JS.getp(species, "name")]))) or (JS.seq(JS.getp(item, "forcedForme"), JS.getp(species, "name"))))) and (not (JS.truthy(JS.getp(item, "megaStone")))))) and (not (JS.getp(item, "isPrimalOrb"))))) or (((((natdex) and (JS.getp(species, "name").begins_with("Necrozma-")))) and (JS.seq(JS.getp(item, "id"), "ultranecroziumz"))))):
			continue
		if ((JS.getp(battle, "ruleTable").isRestrictedSpecies(species)) or (JS.seq(JS.call_method(battle, "toID", [JS.getp(set_, "ability")]), "powerconstruct"))):
			return [(JS.getp(species, "name") + " is not allowed to hold " + JS.getp(item, "name") + ".")]
		if itemTable.has(JS.getp(item, "id")):
			return ["You are limited to one of each Mega Stone/Primal Orb/Rusted item/Origin item/Ogerpon Mask/Arceus Plate/Silvally Memory.", ("(You have more than one " + JS.getp(item, "name") + ")")]
		itemTable.add(JS.getp(item, "id"))

static func _f_onBegin_99(battle):
	var _it1 = battle.getAllPokemon()
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		JS.setp(pokemon.m, "originalSpecies", JS.getp(pokemon.baseSpecies, "name"))

static func _f_onSwitchIn_100(battle, pokemon = null):
	var originalSpecies = battle.dex.species.get_(JS.getp((pokemon.species), "originalSpecies"))
	if JS.getp(originalSpecies, "exists"):
		var _t1 = ((null if JS.nullish(JS.getp(originalSpecies, "requiredItems")) else JS.getp(JS.getp(originalSpecies, "requiredItems"), 0)) if ((null if JS.nullish(JS.getp(originalSpecies, "requiredItems")) else JS.getp(JS.getp(originalSpecies, "requiredItems"), 0))) else JS.getp(originalSpecies, "requiredItem"))
		battle.add("-start", pokemon, (_t1 if (_t1) else JS.getp(originalSpecies, "requiredMove")), "[silent]")
		var oSpecies = battle.dex.species.get_(JS.getp(pokemon.m, "originalSpecies"))
		if (not JS.seq(JS.join(JS.getp(oSpecies, "types"), "/"), JS.join(JS.getp(pokemon.species, "types"), "/"))):
			battle.add("-start", pokemon, "typechange", JS.join(JS.getp(pokemon.species, "types"), "/"), "[silent]", "[from] format: Mix and Mega")

static func _f_onSwitchOut_101(battle, pokemon = null):
	var originalSpecies = battle.dex.species.get_(JS.getp((pokemon.species), "originalSpecies"))
	if ((JS.getp(originalSpecies, "exists")) and ((not JS.seq(JS.getp(pokemon.m, "originalSpecies"), JS.getp(originalSpecies, "baseSpecies"))))):
		var _t1 = ((null if JS.nullish(JS.getp(originalSpecies, "requiredItems")) else JS.getp(JS.getp(originalSpecies, "requiredItems"), 0)) if ((null if JS.nullish(JS.getp(originalSpecies, "requiredItems")) else JS.getp(JS.getp(originalSpecies, "requiredItems"), 0))) else JS.getp(originalSpecies, "requiredItem"))
		battle.add("-end", pokemon, (_t1 if (_t1) else JS.getp(originalSpecies, "requiredMove")), "[silent]")

static func _f_onValidateTeam_102(battle, team = null):
	var itemTable = JSSet.new()
	var _it1 = team
	var _i2 = 0
	while _i2 < _it1.size():
		var set_ = _it1[_i2]
		_i2 += 1
		var item = JS.getp(battle, "dex").items.get_(JS.getp(set_, "item"))
		if ((((((((((((((((((((not (((JS.getp(item, "forcedForme")) and (not (JS.getp(item, "zMove")))))) and (not (JS.truthy(JS.getp(item, "megaStone")))))) and (not (JS.getp(item, "isPrimalOrb"))))) and (not (JS.getp(item, "name").begins_with("Rusted"))))) and (not (JS.getp(item, "name").ends_with("Plate"))))) and (not (JS.getp(item, "name").ends_with("Memory"))))) and (not (JS.getp(item, "name").begins_with("Mask"))))) and (not (JS.getp(item, "name").ends_with("Drive"))))) and (not (JS.getp(item, "name").ends_with("Core"))))) and (not (JS.getp(item, "name").ends_with("Crystal"))))) and (not (JS.getp(item, "name").ends_with("Globe")))):
			continue
		var species = JS.getp(battle, "dex").species.get_(JS.getp(set_, "species"))
		if ((JS.getp(species, "isNonstandard")) and (not (JS.call_method(JS.getp(battle, "ruleTable"), "has", [("+tag:" + JS.string(JS.call_method(battle, "toID", [JS.getp(species, "isNonstandard")])))])))):
			return [(JS.getp(species, "baseSpecies") + " does not exist in gen 9.")]
		if ((((JS.getp(battle, "ruleTable").isRestrictedSpecies(species)) or (JS.getp(battle, "ruleTable").isRestricted(("item:" + JS.string(JS.getp(item, "id"))))))) or (JS.getp(battle, "ruleTable").isRestricted(("ability:" + JS.string(JS.getp(JS.getp(battle, "dex").abilities.get_(JS.getp(set_, "ability")), "id")))))):
			var _t3 = ((JS.getp(item, "megaStone") if JS.truthy(JS.getp(item, "megaStone")) else JS.getp(item, "isPrimalOrb")))
			var nativeMegaPrimal = ((null if JS.nullish(JS.getp(item, "itemUser")) else JS.call_method(JS.getp(item, "itemUser"), "includes", [JS.getp(species, "baseSpecies")])) if JS.truthy(_t3) else _t3)
			var nativeRusted = ((JS.getp(item, "name").begins_with("Rusted")) and ((((null if JS.nullish(JS.getp(item, "itemUser")) else JS.call_method(JS.getp(item, "itemUser"), "includes", [JS.getp(species, "baseSpecies")]))) or (JS.getp(item, "name").contains(JS.getp(species, "baseSpecies"))))))
			var isForcedForme = ((not (not (JS.getp(item, "forcedForme")))) and (JS.seq(JS.getp(species, "baseSpecies"), JS.getp(JS.getp(battle, "dex").species.get_(JS.getp(item, "forcedForme")), "baseSpecies"))))
			if ((((not (nativeMegaPrimal)) and (not (nativeRusted)))) and (not (isForcedForme))):
				return [(JS.getp(species, "name") + " is not allowed to hold " + JS.getp(item, "name") + ".")]
		if itemTable.has(JS.getp(item, "id")):
			return ["You are limited to one of each Mega Stone/Primal Orb/Rusted item/Origin item/Genesect Drive/Ogerpon Mask/Arceus Plate/Silvally Memory.", ("(You have more than one " + JS.getp(item, "name") + ")")]
		itemTable.add(JS.getp(item, "id"))

static func _f_onBegin_103(battle):
	var _it1 = battle.getAllPokemon()
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		JS.setp(pokemon.m, "originalSpecies", JS.getp(pokemon.baseSpecies, "name"))

static func _f_onSwitchIn_104(battle, pokemon = null):
	var originalSpecies = battle.dex.species.get_(JS.getp((pokemon.species), "originalSpecies"))
	if ((JS.getp(originalSpecies, "exists")) and ((not JS.seq(JS.getp(pokemon.m, "originalSpecies"), JS.getp(originalSpecies, "baseSpecies"))))):
		var _t1 = ((null if JS.nullish(JS.getp(originalSpecies, "requiredItems")) else JS.getp(JS.getp(originalSpecies, "requiredItems"), 0)) if ((null if JS.nullish(JS.getp(originalSpecies, "requiredItems")) else JS.getp(JS.getp(originalSpecies, "requiredItems"), 0))) else JS.getp(originalSpecies, "requiredItem"))
		battle.add("-start", pokemon, (_t1 if (_t1) else JS.getp(originalSpecies, "requiredMove")), "[silent]")
		var oSpecies = battle.dex.species.get_(JS.getp(pokemon.m, "originalSpecies"))
		if (not JS.seq(JS.join(JS.getp(oSpecies, "types"), "/"), JS.join(JS.getp(pokemon.species, "types"), "/"))):
			battle.add("-start", pokemon, "typechange", JS.join(JS.getp(pokemon.species, "types"), "/"), "[silent]", "[from] format: National Dex Mix and Mega")

static func _f_onSwitchOut_105(battle, pokemon = null):
	var originalSpecies = battle.dex.species.get_(JS.getp((pokemon.species), "originalSpecies"))
	if ((JS.getp(originalSpecies, "exists")) and ((not JS.seq(JS.getp(pokemon.m, "originalSpecies"), JS.getp(originalSpecies, "baseSpecies"))))):
		var _t1 = ((null if JS.nullish(JS.getp(originalSpecies, "requiredItems")) else JS.getp(JS.getp(originalSpecies, "requiredItems"), 0)) if ((null if JS.nullish(JS.getp(originalSpecies, "requiredItems")) else JS.getp(JS.getp(originalSpecies, "requiredItems"), 0))) else JS.getp(originalSpecies, "requiredItem"))
		battle.add("-end", pokemon, (_t1 if (_t1) else JS.getp(originalSpecies, "requiredMove")), "[silent]")

static func _f_onValidateSet_106(battle, set_ = null, format = null, setHas = null, teamHas = null):
	if JS.getp(set_, "item"):
		var item = JS.getp(battle, "dex").items.get_(JS.getp(set_, "item"))
		if ((JS.truthy(JS.getp(item, "megaStone"))) and (not (((JS.call_method(JS.getp(battle, "ruleTable"), "has", [("+item:" + JS.string(JS.getp(item, "id")))])) or (JS.call_method(JS.getp(battle, "ruleTable"), "has", ["+tag:mega"])))))):
			return ["Mega Evolution is banned."]
		if ((JS.getp(item, "zMove")) and (not (JS.call_method(JS.getp(battle, "ruleTable"), "has", [("+item:" + JS.string(JS.getp(item, "id")))])))):
			return [(JS.getp(item, "name") + " is banned.")]

static func _f_onValidateTeam_107(battle, team = null, format = null):
	var restrictedPokemonCount = JS.getp(battle, "dex").Multiset.new()
	var _it1 = team
	var _i2 = 0
	while _i2 < _it1.size():
		var set_ = _it1[_i2]
		_i2 += 1
		var species = JS.getp(battle, "dex").species.get_(JS.getp(set_, "species"))
		if not (JS.getp(battle, "ruleTable").isRestrictedSpecies(species)):
			continue
		JS.call_method(restrictedPokemonCount, "add", [JS.getp(species, "baseSpecies")])
	var _it3 = JS.iter(restrictedPokemonCount)
	var _i4 = 0
	while _i4 < _it3.size():
		var _t5 = _it3[_i4]
		var baseSpecies = JS.getp(_t5, 0)
		var count = JS.getp(_t5, 1)
		_i4 += 1
		if (count > 1):
			return [("You are limited to one " + baseSpecies + " forme."), ("(You have " + JS.string(count) + " " + baseSpecies + " forme" + ("" if JS.seq(count, 1) else "s") + ".)")]

static func _f_onBegin_108(battle):
	battle.add("raw|<div class='broadcast-green'><b>Make sure to check out the <a href=\"https://docs.google.com/spreadsheets/d/1OS3D5qEMS3peHS2XwIM61AVxw7fktgU_bCWHwsW00Ow/\" target=\"_blank\">spreadsheet</a> for all the mons and items, and use `/mnm pokemon @ item` to find their stats!</b></div>")
	battle.add("raw|Welcome to Mix and Mega: Limited Supply!")
	battle.add("raw|This is a Gen 9 Mix and Mega based Random battles format.<br>You can find our thread and metagame resources <a href=\"https://www.smogon.com/forums/threads/3778874\" target=\"_blank\">here</a>.<br>Be sure to swing by the <a href=\"https://play.pokemonshowdown.com/petmods\" target=\"_blank\">Pet Mods room</a> to discuss the metagame and participate in roomtours!")
	var _it1 = battle.getAllPokemon()
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		JS.setp(pokemon.m, "originalSpecies", JS.getp(pokemon.baseSpecies, "name"))

static func _f_onSwitchIn_109(battle, pokemon = null):
	var originalSpecies = battle.dex.species.get_(JS.getp((pokemon.species), "originalSpecies"))
	if JS.getp(originalSpecies, "exists"):
		var _t1 = ((null if JS.nullish(JS.getp(originalSpecies, "requiredItems")) else JS.getp(JS.getp(originalSpecies, "requiredItems"), 0)) if ((null if JS.nullish(JS.getp(originalSpecies, "requiredItems")) else JS.getp(JS.getp(originalSpecies, "requiredItems"), 0))) else JS.getp(originalSpecies, "requiredItem"))
		battle.add("-start", pokemon, (_t1 if (_t1) else JS.getp(originalSpecies, "requiredMove")), "[silent]")
		var oSpecies = battle.dex.species.get_(JS.getp(pokemon.m, "originalSpecies"))
		if (not JS.seq(JS.join(JS.getp(oSpecies, "types"), "/"), JS.join(JS.getp(pokemon.species, "types"), "/"))):
			battle.add("-start", pokemon, "typechange", JS.join(JS.getp(pokemon.species, "types"), "/"), "[silent]", "[from] format: Mix and Mega Limited Supply")

static func _f_onSwitchOut_110(battle, pokemon = null):
	var originalSpecies = battle.dex.species.get_(JS.getp((pokemon.species), "originalSpecies"))
	if ((JS.getp(originalSpecies, "exists")) and ((not JS.seq(JS.getp(pokemon.m, "originalSpecies"), JS.getp(originalSpecies, "baseSpecies"))))):
		var _t1 = ((null if JS.nullish(JS.getp(originalSpecies, "requiredItems")) else JS.getp(JS.getp(originalSpecies, "requiredItems"), 0)) if ((null if JS.nullish(JS.getp(originalSpecies, "requiredItems")) else JS.getp(JS.getp(originalSpecies, "requiredItems"), 0))) else JS.getp(originalSpecies, "requiredItem"))
		battle.add("-end", pokemon, (_t1 if (_t1) else JS.getp(originalSpecies, "requiredMove")), "[silent]")

static func _f_onSwitchIn_111(battle, pokemon = null):
	battle.add("-start", pokemon, "typechange", JS.join(JS.getp(pokemon.species, "types"), "/"), "[silent]")

static func _f_onBegin_112(battle):
	battle.add("raw|<div class='broadcast-green'><b>Need help with all of the new moves, abilities, and wacky sets?<br />Then make sure to check out the <a href=\"https://www.smogon.com/forums/threads/chatbats.3760234/post-10645803\" target=\"_blank\">ChatBats Compendium</a> or use /dt!</b></div>")
	battle.add("raw|Welcome to ChatBats!")
	battle.add("raw|ChatBats is a Random Battles format created by the Pet Mods room here on Showdown!")
	battle.add("raw|If you want to help create new sets, we will host events periodically in the Pet Mods room!")
	battle.add("raw|Anyone who is there can help create a new set for a random mon, changing moves, abilities, stats, and even custom formes.")

static func _f_onBegin_113(battle):
	battle.add("raw|<div class=\"broadcast-green\"><strong>Welcome to Resetmons!</strong><br>You can find our thread and metagame resources <a href=\"https://www.smogon.com/forums/threads3778771/\" target=\"_blank\">here</a>.<br>Be sure to swing by the <a href=\"https://play.pokemonshowdown.com/petmods\" target=\"_blank\">Pet Mods room</a> to discuss the metagame and participate in roomtours!</div>")
	battle.add("raw|<b>Make sure to check out the <a href=\"https://docs.google.com/spreadsheets/d/10QQL1a65rxz5JyQLEfSc5wzRaU7qCgB10s1iFKZDJp8/edit?gid=117595844#gid=117595844\" target=\"_blank\">spreadsheet</a> for all moves and mons!</b>")

static func _f_onBegin_114(battle):
	battle.add("raw|<div class='broadcast-green'><b>Wondering what all these custom moves, abilities, and items do?<br />Check out the <a href=\"https://www.smogon.com/articles/super-staff-bros-ultimate\" target=\"_blank\">Super Staff Bros: Ultimate Guide</a> or use /ssb to find out!</b></div>")
	if JS.call_method(battle.ruleTable, "has", ["dynamaxclause"]):
		battle.add("message", "Fox only")
		battle.add("message", "No items")
		battle.add("message", "Final Destination")
		return null
	elif JS.call_method(battle.ruleTable, "has", ["zmoveclause"]):
		battle.add("message", "April Fool's Day")
		return null
	battle.add("message", "EVERYONE IS HERE!")
	battle.add("message", "FIGHT!")

static func _f_onSwitchIn_115(battle, pokemon = null):
	var name_ = JS.call_fn(battle.toID, battle, [(pokemon.illusion.name if pokemon.illusion else pokemon.name)])
	if ((((((JS.getp(battle.dex.species.get_(name_), "exists")) or (JS.getp(battle.dex.moves.get_(name_), "exists")))) or (JS.getp(battle.dex.abilities.get_(name_), "exists")))) or ((name_ == "blitz"))):
		name_ = (name_ + "user")
	var status = battle.dex.conditions.get_(name_)
	if (null if JS.nullish(status) else JS.getp(status, "exists")):
		pokemon.addVolatile(name_, pokemon)
	if (((not JS.seq(JS.join(((pokemon.illusion if (pokemon.illusion) else pokemon)).getTypes(true, true), "/"), JS.join(JS.getp(battle.dex.forGen(9).species.get_(JS.getp(((pokemon.illusion if (pokemon.illusion) else pokemon)).species, "name")), "types"), "/")))) and (not (pokemon.terastallized))):
		battle.add("-start", pokemon, "typechange", JS.join(((pokemon.illusion if (pokemon.illusion) else pokemon)).getTypes(true), "/"), "[silent]")

static func _f_onValidateRule_116(battle):
	if (not (JS.getp(JS.getp(battle, "format"), "gameType") == "singles")):
		JS.throw_error(JS.error(("Shared Power currently does not support " + JS.getp(JS.getp(battle, "format"), "gameType") + " battles."), "Error"))
		return null

static func _f_onBeforeSwitchIn_117(battle, pokemon = null):
	var format = battle.format
	if not (JS.truthy(JS.getp(format, "getSharedPower"))):
		format = battle.dex.formats.get_("gen9sharedpower")
	var _it1 = JS.iter(JS.call_method(format, "getSharedPower", [pokemon]))
	var _i2 = 0
	while _i2 < _it1.size():
		var ability = _it1[_i2]
		_i2 += 1
		var effect = ("ability:" + JS.string(JS.call_fn(battle.toID, battle, [ability])))
		JS.setp(pokemon.volatiles, effect, battle.initEffectState({"id": effect, "target": pokemon}))
		if not (JS.truthy(JS.getp(pokemon.m, "abils"))):
			JS.setp(pokemon.m, "abils", [])
		if not (JS.truthy(JS.call_method(JS.getp(pokemon.m, "abils"), "includes", [effect]))):
			JS.call_method(JS.getp(pokemon.m, "abils"), "push", [effect])

static func _f_onValidateRule_118(battle):
	if (not (JS.getp(JS.getp(battle, "format"), "gameType") == "singles")):
		JS.throw_error(JS.error(("Shared Power currently does not support " + JS.getp(JS.getp(battle, "format"), "gameType") + " battles."), "Error"))
		return null

static func _f_onBeforeSwitchIn_119(battle, pokemon = null):
	var format = battle.format
	if not (JS.truthy(JS.getp(format, "getSharedPower"))):
		format = battle.dex.formats.get_("gen9sharedpower")
	var _it1 = JS.iter(JS.call_method(format, "getSharedPower", [pokemon]))
	var _i2 = 0
	while _i2 < _it1.size():
		var ability = _it1[_i2]
		_i2 += 1
		var effect = ("ability:" + JS.string(JS.call_fn(battle.toID, battle, [ability])))
		JS.setp(pokemon.volatiles, effect, battle.initEffectState({"id": effect, "target": pokemon}))
		if not (JS.truthy(JS.getp(pokemon.m, "abils"))):
			JS.setp(pokemon.m, "abils", [])
		if not (JS.truthy(JS.call_method(JS.getp(pokemon.m, "abils"), "includes", [effect]))):
			JS.call_method(JS.getp(pokemon.m, "abils"), "push", [effect])

static func _f_onBegin_120(battle):
	battle.add("raw|<div class=\"broadcast-blue\"><b><a href=\"https://twitter.com/pokemonpatches\">Check out the patch notes!</a></b></div>")

static func _f_onBegin_121(battle):
	battle.add(("raw|<div class=\"broadcast-blue\"><b>Battle Factory Tier: " + JS.string(JS.getp(battle.teamGenerator, "factoryTier")) + "</b></div>"))

static func _f_onBegin_122(battle):
	var _it1 = battle.getAllPokemon()
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		if not (JS.truthy(JS.getp((pokemon.set_), "teraCaptain"))):
			pokemon.canTerastallize = JS.NULL
	battle.add("rule", "Tera Captain Clause: Only Tera Captains can Terastallize")

static func _f_onTeamPreview_123(battle):
	battle.add("clearpoke")
	var _it1 = battle.getAllPokemon()
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		var details = JS.replace(JS.replace(pokemon.details, ", shiny", ""), JS.regex("(Greninja|Gourgeist|Pumpkaboo|Xerneas|Zacian|Zamazenta|Dudunsparce)(-[a-zA-Z?-]+)?", "g"), "$1-*")
		battle.add("poke", pokemon.side.id, details, "")
	battle.makeRequest("teampreview")
	var _it3 = battle.sides
	var _i4 = 0
	while _i4 < _it3.size():
		var side = _it3[_i4]
		_i4 += 1
		var buf = ""
		var _it5 = side.pokemon
		var _i6 = 0
		while _i6 < _it5.size():
			var pokemon_2 = _it5[_i6]
			_i6 += 1
			if not (JS.truthy(JS.getp((pokemon_2.set_), "teraCaptain"))):
				continue
			buf = buf + (" / " if buf else ("raw|" + side.name + "'s Tera Captains:<br />"))
			buf = buf + ("<psicon pokemon=\"" + JS.string(JS.getp(pokemon_2.species, "id")) + "\" /><psicon type=\"" + pokemon_2.teraType + "\" />")
		battle.add((buf))

static func _f_onValidateSet_124(battle, set_ = null):
	var species = JS.getp(battle, "dex").species.get_(JS.getp(set_, "species"))
	if (JS.to_num(JS.getp(species, "bst")) > 625):
		return [(JS.getp(species, "name") + " is banned."), "(Pokémon with a BST higher than 625 are banned)"]
	var item = JS.getp(battle, "dex").items.get_(JS.getp(set_, "item"))
	if ((JS.getp(set_, "item")) and (JS.truthy(JS.getp(item, "megaStone")))):
		var megaSpecies = JS.getp(battle, "dex").species.get_(JS.getp(JS.getp(item, "megaStone"), JS.getp(species, "baseSpecies")))
		if (JS.to_num(JS.getp(megaSpecies, "bst")) > 625):
			return [((JS.getp(set_, "name") if (JS.getp(set_, "name")) else JS.getp(set_, "species")) + "'s item " + JS.getp(item, "name") + " is banned."), "(Pokémon with a BST higher than 625 are banned)"]
	if (((not JS.seq(JS.getp(set_, "moves").size(), 1))) or ((not JS.seq(JS.getp(JS.getp(battle, "dex").moves.get_(JS.getp(JS.getp(set_, "moves"), 0)), "id"), "metronome")))):
		return [((JS.getp(set_, "name") if (JS.getp(set_, "name")) else JS.getp(set_, "species")) + " has illegal moves."), "(Pokémon can only have one Metronome in their moveset)"]

static func _f_onBegin_125(battle):
	battle.add(("raw|<div class=\"broadcast-blue\"><b>Battle Factory Tier: " + JS.string(JS.getp(battle.teamGenerator, "factoryTier")) + "</b></div>"))

static func _f_onBegin_126(battle):
	battle.add(("raw|<div class=\"broadcast-blue\"><b>Battle Factory Tier: " + JS.string(JS.getp(battle.teamGenerator, "factoryTier")) + "</b></div>"))

static func _f_onBegin_127(battle):
	battle.add(("raw|<div class=\"broadcast-blue\"><b>Battle Factory Tier: " + JS.string(JS.getp(battle.teamGenerator, "factoryTier")) + "</b></div>"))

static func _f_onModifySpecies_128(battle, species = null, target = null, source = null, effect = null):
	if not (target):
		return null
	return JS.merge([species, JS.getp((target.set_), "hc")])

static func _f_onSwitchIn_129(battle, pokemon = null):
	battle.add("-start", pokemon, "typechange", JS.join(pokemon.getTypes(true), "/"), "[silent]")
	for _k1 in JS.keys(JS.getp(pokemon.species, "baseStats")):
		var i = _k1
		if (i == "spd"):
			continue
		battle.add("-start", pokemon, (JS.string(JS.getp(JS.getp(pokemon.species, "baseStats"), i)) + ("spc" if (i == "spa") else i)), "[silent]")

static func _f_onValidateTeam_130(battle, team = null):
	var problems = []
	var restrictedSpecies = []
	var nonRestrictedSpecies = []
	var _it1 = team
	var _i2 = 0
	while _i2 < _it1.size():
		var set_ = _it1[_i2]
		_i2 += 1
		var species = JS.getp(battle, "dex").species.get_(JS.getp(set_, "species"))
		if JS.getp(battle, "ruleTable").isRestrictedSpecies(species):
			restrictedSpecies.append(JS.getp(species, "name"))
		else:
			nonRestrictedSpecies.append(JS.getp(species, "name"))
	if (restrictedSpecies.size() > 4):
		problems.append(("You can only use up to four restricted Pokémon; you have: " + JS.join(restrictedSpecies, ", ")))
	if (nonRestrictedSpecies.size() < 2):
		problems.append(("You must use at least two non-restricted Pokémon; you have: " + (JS.getp(nonRestrictedSpecies, 0) if JS.truthy(nonRestrictedSpecies.size()) else "None") + "."))
	return problems

static func _f_onChooseTeam_131(battle, positions = null, pokemon = null, autoChoose = null):
	if autoChoose:
		positions = []
		var restrictedCount = 0
		var i = 0
		while (i < pokemon.size()):
			if battle.ruleTable.isRestrictedSpecies(JS.getp(pokemon, i).species):
				restrictedCount = restrictedCount + 1
				if (restrictedCount > 2):
					i = i + 1
					continue
			positions.append(i)
			i = i + 1
		return positions
	var _f1 = func(pos = null):
		return battle.ruleTable.isRestrictedSpecies(JS.getp(pokemon, pos).species)
	var restrictedCount_2 = JS.filter(positions, _f1).size()
	if (restrictedCount_2 > 2):
		return "You can only bring up to two restricted Pokémon to the battle."

static func _f_onBegin_132(battle):
	battle.add("rule", "Self-KO Clause: If your last Pokémon faints to a self-KO move or effect, you will lose the battle")

static func _f_onBegin_133(battle):
	battle.add("rule", "Self-KO Clause: If your last Pokémon faints to a self-KO move or effect you will lose the battle")

