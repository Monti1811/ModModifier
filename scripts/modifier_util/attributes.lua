local attributes = {
	
	speed = {

		"Unmoving",
		"Slow",
		"Unchanging",
		"Swiftly",
		"Quick",
		"Speedy",
		"Lightning",
	},

	durability = {

		"Brittle",
		"Fragile",
		"Unchanging",
		"Durable",
		"Robust",
		"Hardened",
		"Unbreakable",
	},

	damage = {

		"Pathetic",
		"Weak",
		"Unchanging",
		"Tough",
		"Strong",
		"Bloody",
		"Brutal",
	},

	armor = {

		"Broken",
		"Thin",
		"Unchanging",
		"Layered",
		"Thick",
		"Shielding",
		"Turtle",
	},

	range = {

		"Tiny",
		"Short",
		"Unchanging",
		"Sizable",
		"Long",
		"Giant",
		"Enormous",
	},

	coldinsulation = {

		"Ineffective",
		"Melting",
		"Unchanging",
		"Cool",
		"Cold",
		"Freezing",
		"Blizzard",
	},

	heatinsulation = {

		"Holeridden",
		"Sweaty",
		"Unchanging",
		"Cozy",
		"Warm",
		"Hot",
		"Fiery",
	},

	waterproofer = {

		"Wet",
		"Damp",
		"Unchanging",
		"Dry",
		"Waxy",
		"Waterproof",
		"Lotus",
	},

	glowingrange = {

		"Sinister",
		"Dark",
		"Unchanging",
		"Glowy",
		"Shiny",
		"Bright",
		"Blinding",
	},

	efficiency = {

		"Lazy",
		"Sloppy",
		"Unchanging",
		"Working",
		"Reliable",
		"Efficient",
		"Premium",

	},

	space = {

		"Minuscule",
		"Small",
		"Unchanging",
		"Large",
		"Copious",
		"Vast",
		"Huge",

	},

	magic = {

		"Clumsy",
		"Inexperienced",
		"Unchanging",
		"Apprentice",
		"Experienced",
		"Adept",
		"Exemplary",

	},

	leech = {

		"Spitting",
		"Sputtering",
		"Unchanging",
		"Sipping",
		"Drinking",
		"Gulping",
		"Siphon",

	},

	sanityregeneration = {

		"Insane",
		"Crazy",
		"Unchanging",
		"Soothing",
		"Calming",
		"Peaceful",
		"Blissful",

	},

	hungerreduction = {

		"Famished",
		"Starved",
		"Unchanging",
		"Sated",
		"Stuffed",
		"Jaded",
		"Gorged",

	},

	preservation = {
		"Rotten",
		"Decaying",
		"Unchanging",
		"Maintaining",
		"Sustaining",
		"Conserving",
		"Prolonging",
	},

	leveling = {
		"Struggling",
		"Mistaken",
		"Unchanging",
		"Aspirant",
		"Adventurous",
		"Veteran",
		"Unparalleled",
	},

	crit = {
		"Inept",
		"Impotent",
		"Unchanging",
		"Striking",
		"Accurate",
		"Skillful",
		"Meticulous",
	},

	dodge = {
		"Awkward",
		"Stumbling",
		"Unchanging",
		"Subtle",
		"Misleading",
		"Evasive",
		"Elusive",
	},

	toxic = {
		"Healing",
		"Curative",
		"Unchanging",
		"Bitter",
		"Paralytic",
		"Intoxicating",
		"Deadly",
	},

}

local more_modifiers_table = {
	
	speed = 				{"Breakneck","Immediate",},
	durability = 			{"Everlasting","Adamantine",},
	damage = 				{"Barbarous","Ferocious",},
	armor = 				{"Ironclad","Steelplated",},
	range = 				{"Colossal","Gargantuan",},
	coldinsulation = 		{"Glacial","Polar",},
	heatinsulation = 		{"Intense","Burning",},
	waterproofer = 			{"Sealed","Impermeable",},
	glowingrange = 			{"Shining","Blazing",},
	efficiency = 			{"Profitable","Virtuous",},
	space = 				{"Monumental","Mammoth",},
	magic = 				{"Masterful","Unsurpassable",},
	leech = 				{"Vampire","Dracula",},
	sanityregeneration = 	{"Euphoric","Heavenly",},
	hungerreduction = 		{"Glutted","Bursting",},
	preservation = 			{"Preserving","Refreshing",},
	leveling = 				{"Dreadbirther","Legendary",},
	crit = 					{"Scrupulous","Painstaking",},
	dodge = 				{"Illusory","Hallucinatory",},
	toxic =  			 	{"Virulent","Mephitic",},

}

return {attributes = attributes , more_modifiers_table = more_modifiers_table}