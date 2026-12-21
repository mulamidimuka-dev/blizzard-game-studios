# GÉNÉRÉ par tools/gen_data.py - ne pas éditer à la main.
extends RefCounted

const CHARACTERS: Array = [
	{
		"id": 1,
		"name": "Crimson",
		"group": "BGS",
		"title": "Vanguard Écarlate",
		"element": "Crimson",
		"color": "#C8102E",
		"gender": "m",
		"archetype": "striker",
		"arch_fr": "Striker",
		"hp": 0.9,
		"atk": 1.2,
		"spd": 1.05,
		"lore": "Chef de file des invités BGS, il tranche d'abord et réfléchit après.",
		"weapons": [
			{
				"type": "katana",
				"name": "Scarlet Fang",
				"s": "Crimson Phantom Step",
				"e": "Crimson Crescent Form",
				"u": "Thousand Crimson Falls"
			},
			{
				"type": "firearm",
				"name": "Crimson Repeater",
				"s": "Crimson Volley",
				"e": "Crimson Wing Mode",
				"u": "Crimson Eclipse Barrage"
			},
			{
				"type": "okatana",
				"name": "Blood Moon Cleaver",
				"s": "Crimson Severance",
				"e": "Celestial Crimson",
				"u": "Absolute Crimson Dominion"
			}
		]
	},
	{
		"id": 2,
		"name": "Azure",
		"group": "BGS",
		"title": "Tempête d'Azur",
		"element": "Azure",
		"color": "#2E6BE6",
		"gender": "m",
		"archetype": "speed",
		"arch_fr": "Vitesse",
		"hp": 0.85,
		"atk": 0.95,
		"spd": 1.25,
		"lore": "Maître des marées, il frappe comme une vague qui ne recule jamais.",
		"weapons": [
			{
				"type": "katana",
				"name": "Tide Whisper",
				"s": "Azure Phantom Step",
				"e": "Azure Crescent Form",
				"u": "Thousand Azure Falls"
			},
			{
				"type": "firearm",
				"name": "Azure Reverie",
				"s": "Azure Volley",
				"e": "Azure Wing Mode",
				"u": "Azure Eclipse Barrage"
			},
			{
				"type": "okatana",
				"name": "Abyssal Tsunami Edge",
				"s": "Azure Severance",
				"e": "Celestial Azure",
				"u": "Absolute Azure Dominion"
			}
		]
	},
	{
		"id": 3,
		"name": "Obsidian",
		"group": "BGS",
		"title": "Gardien d'Obsidienne",
		"element": "Obsidian",
		"color": "#3A3A4C",
		"gender": "m",
		"archetype": "tank",
		"arch_fr": "Tank",
		"hp": 1.35,
		"atk": 0.9,
		"spd": 0.85,
		"lore": "Un mur vivant forgé dans le verre volcanique.",
		"weapons": [
			{
				"type": "katana",
				"name": "Black Glass Vow",
				"s": "Obsidian Phantom Step",
				"e": "Obsidian Crescent Form",
				"u": "Thousand Obsidian Falls"
			},
			{
				"type": "firearm",
				"name": "Obsidian Hammerfall",
				"s": "Obsidian Volley",
				"e": "Obsidian Wing Mode",
				"u": "Obsidian Eclipse Barrage"
			},
			{
				"type": "okatana",
				"name": "Mountain Shard Colossus",
				"s": "Obsidian Severance",
				"e": "Celestial Obsidian",
				"u": "Absolute Obsidian Dominion"
			}
		]
	},
	{
		"id": 4,
		"name": "Aurora",
		"group": "BGS",
		"title": "Danseuse d'Aurore",
		"element": "Aurora",
		"color": "#F28CB8",
		"gender": "f",
		"archetype": "mystic",
		"arch_fr": "Mystique",
		"hp": 0.9,
		"atk": 1.15,
		"spd": 1.0,
		"lore": "Sa chorégraphie d'armes ouvre des rideaux de lumière.",
		"weapons": [
			{
				"type": "katana",
				"name": "Dawn Ribbon",
				"s": "Aurora Phantom Step",
				"e": "Aurora Crescent Form",
				"u": "Thousand Aurora Falls"
			},
			{
				"type": "firearm",
				"name": "Aurora Chorus",
				"s": "Aurora Volley",
				"e": "Aurora Wing Mode",
				"u": "Aurora Eclipse Barrage"
			},
			{
				"type": "okatana",
				"name": "Polar Dream Halberd",
				"s": "Aurora Severance",
				"e": "Celestial Aurora",
				"u": "Absolute Aurora Dominion"
			}
		]
	},
	{
		"id": 5,
		"name": "Emerald",
		"group": "BGS",
		"title": "Chasseuse d'Émeraude",
		"element": "Emerald",
		"color": "#1FAA7A",
		"gender": "f",
		"archetype": "gunner",
		"arch_fr": "Tireur",
		"hp": 0.95,
		"atk": 1.1,
		"spd": 1.0,
		"lore": "Pisteuse de la Forêt des Murmures, jamais une cible manquée.",
		"weapons": [
			{
				"type": "katana",
				"name": "Jade Thorn",
				"s": "Emerald Phantom Step",
				"e": "Emerald Crescent Form",
				"u": "Thousand Emerald Falls"
			},
			{
				"type": "firearm",
				"name": "Emerald Sniper Verse",
				"s": "Emerald Volley",
				"e": "Emerald Wing Mode",
				"u": "Emerald Eclipse Barrage"
			},
			{
				"type": "okatana",
				"name": "Verdant Wyrm Glaive",
				"s": "Emerald Severance",
				"e": "Celestial Emerald",
				"u": "Absolute Emerald Dominion"
			}
		]
	},
	{
		"id": 6,
		"name": "Solaris",
		"group": "BGS",
		"title": "Souverain Solaire",
		"element": "Solaris",
		"color": "#FFB52E",
		"gender": "m",
		"archetype": "striker",
		"arch_fr": "Striker",
		"hp": 0.9,
		"atk": 1.2,
		"spd": 1.05,
		"lore": "Porte le soleil dans son bras droit.",
		"weapons": [
			{
				"type": "katana",
				"name": "Noon Sovereign",
				"s": "Solaris Phantom Step",
				"e": "Solaris Crescent Form",
				"u": "Thousand Solaris Falls"
			},
			{
				"type": "firearm",
				"name": "Solaris Flare Pistol",
				"s": "Solaris Volley",
				"e": "Solaris Wing Mode",
				"u": "Solaris Eclipse Barrage"
			},
			{
				"type": "okatana",
				"name": "Zenith Sunbreaker",
				"s": "Solaris Severance",
				"e": "Celestial Solaris",
				"u": "Absolute Solaris Dominion"
			}
		]
	},
	{
		"id": 7,
		"name": "Dominic-D",
		"group": "BGS",
		"title": "Arc de Chrome",
		"element": "Chrome",
		"color": "#B8C4D6",
		"gender": "m",
		"archetype": "balanced",
		"arch_fr": "Équilibré",
		"hp": 1.0,
		"atk": 1.0,
		"spd": 1.0,
		"lore": "Avatar du studio : un duelliste polyvalent à la lame miroir.",
		"weapons": [
			{
				"type": "katana",
				"name": "Chrome Arc",
				"s": "Chrome Phantom Step",
				"e": "Chrome Crescent Form",
				"u": "Thousand Chrome Falls"
			},
			{
				"type": "firearm",
				"name": "Chrome Form",
				"s": "Chrome Volley",
				"e": "Chrome Wing Mode",
				"u": "Chrome Eclipse Barrage"
			},
			{
				"type": "okatana",
				"name": "Mirror Meridian",
				"s": "Chrome Severance",
				"e": "Celestial Chrome",
				"u": "Absolute Chrome Dominion"
			}
		]
	},
	{
		"id": 8,
		"name": "X-Dragon Vantis",
		"group": "BGS",
		"title": "Dragon Vantis",
		"element": "Dragon",
		"color": "#7B2CBF",
		"gender": "m",
		"archetype": "striker",
		"arch_fr": "Striker",
		"hp": 0.9,
		"atk": 1.2,
		"spd": 1.05,
		"lore": "Moitié homme, moitié dragon, lié au Kami no Ryū.",
		"weapons": [
			{
				"type": "katana",
				"name": "Dragon Fang Lunge",
				"s": "Dragon Phantom Step",
				"e": "Dragon Crescent Form",
				"u": "Thousand Dragon Falls"
			},
			{
				"type": "firearm",
				"name": "Vantis Cannon",
				"s": "Dragon Volley",
				"e": "Dragon Wing Mode",
				"u": "Dragon Eclipse Barrage"
			},
			{
				"type": "okatana",
				"name": "Wyrm Sovereign Blade",
				"s": "Dragon Severance",
				"e": "Celestial Dragon",
				"u": "Absolute Dragon Dominion"
			}
		]
	},
	{
		"id": 9,
		"name": "Xerøn Vantis",
		"group": "BGS",
		"title": "Ombre du Vide",
		"element": "Void",
		"color": "#4B2A8A",
		"gender": "m",
		"archetype": "mystic",
		"arch_fr": "Mystique",
		"hp": 0.9,
		"atk": 1.15,
		"spd": 1.0,
		"lore": "Frère sombre de X-Dragon Vantis, fendeur de réalité.",
		"weapons": [
			{
				"type": "katana",
				"name": "Void Seam",
				"s": "Void Phantom Step",
				"e": "Void Crescent Form",
				"u": "Thousand Void Falls"
			},
			{
				"type": "firearm",
				"name": "Nullpoint Revolver",
				"s": "Void Volley",
				"e": "Void Wing Mode",
				"u": "Void Eclipse Barrage"
			},
			{
				"type": "okatana",
				"name": "Event Horizon Cleaver",
				"s": "Void Severance",
				"e": "Celestial Void",
				"u": "Absolute Void Dominion"
			}
		]
	},
	{
		"id": 10,
		"name": "Xeron the Abyssal King",
		"group": "BGS",
		"title": "Roi des Abysses",
		"element": "Abyss",
		"color": "#1B1B5E",
		"gender": "m",
		"archetype": "tank",
		"arch_fr": "Tank",
		"hp": 1.35,
		"atk": 0.9,
		"spd": 0.85,
		"lore": "Règne sur les profondeurs de Yominokai.",
		"weapons": [
			{
				"type": "katana",
				"name": "Drowned Crown",
				"s": "Abyss Phantom Step",
				"e": "Abyss Crescent Form",
				"u": "Thousand Abyss Falls"
			},
			{
				"type": "firearm",
				"name": "Abyss Maw Cannon",
				"s": "Abyss Volley",
				"e": "Abyss Wing Mode",
				"u": "Abyss Eclipse Barrage"
			},
			{
				"type": "okatana",
				"name": "Kraken Throne Breaker",
				"s": "Abyss Severance",
				"e": "Celestial Abyss",
				"u": "Absolute Abyss Dominion"
			}
		]
	},
	{
		"id": 11,
		"name": "Rakthar",
		"group": "BGS",
		"title": "Bête Sanguinaire",
		"element": "Blood",
		"color": "#8B1A1A",
		"gender": "m",
		"archetype": "striker",
		"arch_fr": "Striker",
		"hp": 0.9,
		"atk": 1.2,
		"spd": 1.05,
		"lore": "Plus il saigne, plus il est dangereux.",
		"weapons": [
			{
				"type": "katana",
				"name": "Rending Claw",
				"s": "Blood Phantom Step",
				"e": "Blood Crescent Form",
				"u": "Thousand Blood Falls"
			},
			{
				"type": "firearm",
				"name": "Bloodhound Carbine",
				"s": "Blood Volley",
				"e": "Blood Wing Mode",
				"u": "Blood Eclipse Barrage"
			},
			{
				"type": "okatana",
				"name": "Hunger Moon Axe",
				"s": "Blood Severance",
				"e": "Celestial Blood",
				"u": "Absolute Blood Dominion"
			}
		]
	},
	{
		"id": 12,
		"name": "Nyxara",
		"group": "BGS",
		"title": "Reine de la Nuit",
		"element": "Night",
		"color": "#5B2A86",
		"gender": "f",
		"archetype": "speed",
		"arch_fr": "Vitesse",
		"hp": 0.85,
		"atk": 0.95,
		"spd": 1.25,
		"lore": "Disparaît dans l'ombre pour frapper dans le dos.",
		"weapons": [
			{
				"type": "katana",
				"name": "Midnight Thread",
				"s": "Night Phantom Step",
				"e": "Night Crescent Form",
				"u": "Thousand Night Falls"
			},
			{
				"type": "firearm",
				"name": "Nyxara Shadowfang",
				"s": "Night Volley",
				"e": "Night Wing Mode",
				"u": "Night Eclipse Barrage"
			},
			{
				"type": "okatana",
				"name": "Starless Scythe",
				"s": "Night Severance",
				"e": "Celestial Night",
				"u": "Absolute Night Dominion"
			}
		]
	},
	{
		"id": 13,
		"name": "Grom",
		"group": "BGS",
		"title": "Briseur de Montagne",
		"element": "Stone",
		"color": "#7A6A4F",
		"gender": "m",
		"archetype": "tank",
		"arch_fr": "Tank",
		"hp": 1.35,
		"atk": 0.9,
		"spd": 0.85,
		"lore": "Un colosse qui porte la pierre comme une armure.",
		"weapons": [
			{
				"type": "katana",
				"name": "Gravel Edge",
				"s": "Stone Phantom Step",
				"e": "Stone Crescent Form",
				"u": "Thousand Stone Falls"
			},
			{
				"type": "firearm",
				"name": "Grom Boulder Gun",
				"s": "Stone Volley",
				"e": "Stone Wing Mode",
				"u": "Stone Eclipse Barrage"
			},
			{
				"type": "okatana",
				"name": "Landslide Maul",
				"s": "Stone Severance",
				"e": "Celestial Stone",
				"u": "Absolute Stone Dominion"
			}
		]
	},
	{
		"id": 14,
		"name": "Varken",
		"group": "BGS",
		"title": "Prince du Venin",
		"element": "Venom",
		"color": "#6B8E23",
		"gender": "m",
		"archetype": "speed",
		"arch_fr": "Vitesse",
		"hp": 0.85,
		"atk": 0.95,
		"spd": 1.25,
		"lore": "Ses lames suintent un poison qui ronge l'âme.",
		"weapons": [
			{
				"type": "katana",
				"name": "Viper Kiss",
				"s": "Venom Phantom Step",
				"e": "Venom Crescent Form",
				"u": "Thousand Venom Falls"
			},
			{
				"type": "firearm",
				"name": "Varken Spitter",
				"s": "Venom Volley",
				"e": "Venom Wing Mode",
				"u": "Venom Eclipse Barrage"
			},
			{
				"type": "okatana",
				"name": "Toxic Bloom Naginata",
				"s": "Venom Severance",
				"e": "Celestial Venom",
				"u": "Absolute Venom Dominion"
			}
		]
	},
	{
		"id": 15,
		"name": "Krogath",
		"group": "BGS",
		"title": "Seigneur de Guerre",
		"element": "Warlord",
		"color": "#A0522D",
		"gender": "m",
		"archetype": "tank",
		"arch_fr": "Tank",
		"hp": 1.35,
		"atk": 0.9,
		"spd": 0.85,
		"lore": "Général sans armée ; il en devient une à lui seul.",
		"weapons": [
			{
				"type": "katana",
				"name": "Iron Verdict",
				"s": "Warlord Phantom Step",
				"e": "Warlord Crescent Form",
				"u": "Thousand Warlord Falls"
			},
			{
				"type": "firearm",
				"name": "Krogath Siege Rifle",
				"s": "Warlord Volley",
				"e": "Warlord Wing Mode",
				"u": "Warlord Eclipse Barrage"
			},
			{
				"type": "okatana",
				"name": "Warbanner Executioner",
				"s": "Warlord Severance",
				"e": "Celestial Warlord",
				"u": "Absolute Warlord Dominion"
			}
		]
	},
	{
		"id": 16,
		"name": "Kagetsu Ren",
		"group": "SAMURAI",
		"title": "Samouraï d'Âme",
		"element": "Moon",
		"color": "#3C4EE0",
		"gender": "m",
		"archetype": "balanced",
		"arch_fr": "Équilibré",
		"hp": 1.0,
		"atk": 1.0,
		"spd": 1.0,
		"lore": "Protagoniste. 19 ans, l'Âme du Samouraï. Trois armes, un seul esprit.",
		"weapons": [
			{
				"type": "katana",
				"name": "Tsukikage",
				"s": "Moon Phantom",
				"e": "Crescent Form",
				"u": "Thousand Moonfall"
			},
			{
				"type": "firearm",
				"name": "Kurohane",
				"s": "Phantom Volley",
				"e": "Black Wing Mode",
				"u": "Eclipse Barrage"
			},
			{
				"type": "okatana",
				"name": "Amatsuryū",
				"s": "Dragon Severance",
				"e": "Celestial Dragon",
				"u": "Absolute Moon Dominion"
			}
		]
	},
	{
		"id": 17,
		"name": "Hinata Kaze",
		"group": "SAMURAI",
		"title": "Lame du Vent Levant",
		"element": "Wind",
		"color": "#7FD6C2",
		"gender": "m",
		"archetype": "speed",
		"arch_fr": "Vitesse",
		"hp": 0.85,
		"atk": 0.95,
		"spd": 1.25,
		"lore": "Ami d'enfance de Ren, rapide comme une brise de printemps.",
		"weapons": [
			{
				"type": "katana",
				"name": "Morning Gale",
				"s": "Wind Phantom Step",
				"e": "Wind Crescent Form",
				"u": "Thousand Wind Falls"
			},
			{
				"type": "firearm",
				"name": "Kaze Hayabusa",
				"s": "Wind Volley",
				"e": "Wind Wing Mode",
				"u": "Wind Eclipse Barrage"
			},
			{
				"type": "okatana",
				"name": "Tailwind Kokutō",
				"s": "Wind Severance",
				"e": "Celestial Wind",
				"u": "Absolute Wind Dominion"
			}
		]
	},
	{
		"id": 18,
		"name": "Akari Tsukino",
		"group": "SAMURAI",
		"title": "Prêtresse de Lune",
		"element": "Lunar",
		"color": "#E8E4FF",
		"gender": "f",
		"archetype": "mystic",
		"arch_fr": "Mystique",
		"hp": 0.9,
		"atk": 1.15,
		"spd": 1.0,
		"lore": "Gardienne du sanctuaire du Quartier des Sakura.",
		"weapons": [
			{
				"type": "katana",
				"name": "Crescent Prayer",
				"s": "Lunar Phantom Step",
				"e": "Lunar Crescent Form",
				"u": "Thousand Lunar Falls"
			},
			{
				"type": "firearm",
				"name": "Tsukino Arrow-Gun",
				"s": "Lunar Volley",
				"e": "Lunar Wing Mode",
				"u": "Lunar Eclipse Barrage"
			},
			{
				"type": "okatana",
				"name": "Full Moon Shrine Blade",
				"s": "Lunar Severance",
				"e": "Celestial Lunar",
				"u": "Absolute Lunar Dominion"
			}
		]
	},
	{
		"id": 19,
		"name": "Ryōma Kurosaki",
		"group": "SAMURAI",
		"title": "Lame Noire",
		"element": "Shadow",
		"color": "#22222E",
		"gender": "m",
		"archetype": "striker",
		"arch_fr": "Striker",
		"hp": 0.9,
		"atk": 1.2,
		"spd": 1.05,
		"lore": "Ronin qui ne dévoile jamais son visage.",
		"weapons": [
			{
				"type": "katana",
				"name": "Kurosaki Seppuku-Giri",
				"s": "Shadow Phantom Step",
				"e": "Shadow Crescent Form",
				"u": "Thousand Shadow Falls"
			},
			{
				"type": "firearm",
				"name": "Yami Matchlock",
				"s": "Shadow Volley",
				"e": "Shadow Wing Mode",
				"u": "Shadow Eclipse Barrage"
			},
			{
				"type": "okatana",
				"name": "Night Lord's Nodachi",
				"s": "Shadow Severance",
				"e": "Celestial Shadow",
				"u": "Absolute Shadow Dominion"
			}
		]
	},
	{
		"id": 20,
		"name": "Shizuka Mizune",
		"group": "SAMURAI",
		"title": "Fée des Eaux Calmes",
		"element": "Water",
		"color": "#4FA3E0",
		"gender": "f",
		"archetype": "mystic",
		"arch_fr": "Mystique",
		"hp": 0.9,
		"atk": 1.15,
		"spd": 1.0,
		"lore": "Son calme est un lac : profond, et personne n'en voit le fond.",
		"weapons": [
			{
				"type": "katana",
				"name": "Still Water Edge",
				"s": "Water Phantom Step",
				"e": "Water Crescent Form",
				"u": "Thousand Water Falls"
			},
			{
				"type": "firearm",
				"name": "Mizune Reflection",
				"s": "Water Volley",
				"e": "Water Wing Mode",
				"u": "Water Eclipse Barrage"
			},
			{
				"type": "okatana",
				"name": "Tidal Moon Naginata",
				"s": "Water Severance",
				"e": "Celestial Water",
				"u": "Absolute Water Dominion"
			}
		]
	},
	{
		"id": 21,
		"name": "Haruto Kenzan",
		"group": "SAMURAI",
		"title": "Montagne Résolue",
		"element": "Mountain",
		"color": "#8C7B5A",
		"gender": "m",
		"archetype": "tank",
		"arch_fr": "Tank",
		"hp": 1.35,
		"atk": 0.9,
		"spd": 0.85,
		"lore": "Maître d'armes de l'Empire, inébranlable.",
		"weapons": [
			{
				"type": "katana",
				"name": "Kenzan Pinnacle",
				"s": "Mountain Phantom Step",
				"e": "Mountain Crescent Form",
				"u": "Thousand Mountain Falls"
			},
			{
				"type": "firearm",
				"name": "Rock Dragon Tanegashima",
				"s": "Mountain Volley",
				"e": "Mountain Wing Mode",
				"u": "Mountain Eclipse Barrage"
			},
			{
				"type": "okatana",
				"name": "Peak Breaker Zanbatō",
				"s": "Mountain Severance",
				"e": "Celestial Mountain",
				"u": "Absolute Mountain Dominion"
			}
		]
	},
	{
		"id": 22,
		"name": "Yume Shirayuki",
		"group": "SAMURAI",
		"title": "Neige du Rêve",
		"element": "Snow",
		"color": "#DDEBFF",
		"gender": "f",
		"archetype": "speed",
		"arch_fr": "Vitesse",
		"hp": 0.85,
		"atk": 0.95,
		"spd": 1.25,
		"lore": "Danse sur la neige sans laisser une empreinte.",
		"weapons": [
			{
				"type": "katana",
				"name": "Shirayuki Petal",
				"s": "Snow Phantom Step",
				"e": "Snow Crescent Form",
				"u": "Thousand Snow Falls"
			},
			{
				"type": "firearm",
				"name": "Frost Dream Pistol",
				"s": "Snow Volley",
				"e": "Snow Wing Mode",
				"u": "Snow Eclipse Barrage"
			},
			{
				"type": "okatana",
				"name": "White Dream Glaive",
				"s": "Snow Severance",
				"e": "Celestial Snow",
				"u": "Absolute Snow Dominion"
			}
		]
	},
	{
		"id": 23,
		"name": "Takenori Raizen",
		"group": "SAMURAI",
		"title": "Éclair de Bambou",
		"element": "Thunder",
		"color": "#F2D21E",
		"gender": "m",
		"archetype": "striker",
		"arch_fr": "Striker",
		"hp": 0.9,
		"atk": 1.2,
		"spd": 1.05,
		"lore": "Sa foudre suit la ligne du bambou, droite et sans pitié.",
		"weapons": [
			{
				"type": "katana",
				"name": "Raizen Flash",
				"s": "Thunder Phantom Step",
				"e": "Thunder Crescent Form",
				"u": "Thousand Thunder Falls"
			},
			{
				"type": "firearm",
				"name": "Thunder Bamboo Rifle",
				"s": "Thunder Volley",
				"e": "Thunder Wing Mode",
				"u": "Thunder Eclipse Barrage"
			},
			{
				"type": "okatana",
				"name": "Bamboo Thunder Tachi",
				"s": "Thunder Severance",
				"e": "Celestial Thunder",
				"u": "Absolute Thunder Dominion"
			}
		]
	},
	{
		"id": 24,
		"name": "Ayame Kirisame",
		"group": "SAMURAI",
		"title": "Pluie de Brume",
		"element": "Mist",
		"color": "#9BB4C9",
		"gender": "f",
		"archetype": "speed",
		"arch_fr": "Vitesse",
		"hp": 0.85,
		"atk": 0.95,
		"spd": 1.25,
		"lore": "Assassine des brumes de la Forêt des Murmures.",
		"weapons": [
			{
				"type": "katana",
				"name": "Kirisame Veil",
				"s": "Mist Phantom Step",
				"e": "Mist Crescent Form",
				"u": "Thousand Mist Falls"
			},
			{
				"type": "firearm",
				"name": "Mist Needle Revolver",
				"s": "Mist Volley",
				"e": "Mist Wing Mode",
				"u": "Mist Eclipse Barrage"
			},
			{
				"type": "okatana",
				"name": "Fog Reaper Naginata",
				"s": "Mist Severance",
				"e": "Celestial Mist",
				"u": "Absolute Mist Dominion"
			}
		]
	},
	{
		"id": 25,
		"name": "Sora Amatsuki",
		"group": "SAMURAI",
		"title": "Fils du Ciel",
		"element": "Sky",
		"color": "#6EC8FF",
		"gender": "m",
		"archetype": "balanced",
		"arch_fr": "Équilibré",
		"hp": 1.0,
		"atk": 1.0,
		"spd": 1.0,
		"lore": "Descendant d'une lignée céleste, lié au Tenkai.",
		"weapons": [
			{
				"type": "katana",
				"name": "Amatsuki Skyline",
				"s": "Sky Phantom Step",
				"e": "Sky Crescent Form",
				"u": "Thousand Sky Falls"
			},
			{
				"type": "firearm",
				"name": "Cloudpiercer",
				"s": "Sky Volley",
				"e": "Sky Wing Mode",
				"u": "Sky Eclipse Barrage"
			},
			{
				"type": "okatana",
				"name": "Heaven's Gate Ōdachi",
				"s": "Sky Severance",
				"e": "Celestial Sky",
				"u": "Absolute Sky Dominion"
			}
		]
	},
	{
		"id": 26,
		"name": "Renjiro Akuma",
		"group": "SAMURAI",
		"title": "Démon Pénitent",
		"element": "Demon",
		"color": "#B3122B",
		"gender": "m",
		"archetype": "striker",
		"arch_fr": "Striker",
		"hp": 0.9,
		"atk": 1.2,
		"spd": 1.05,
		"lore": "Ancien Kurayami racheté ; son bras garde la marque des oni.",
		"weapons": [
			{
				"type": "katana",
				"name": "Akuma Penitent",
				"s": "Demon Phantom Step",
				"e": "Demon Crescent Form",
				"u": "Thousand Demon Falls"
			},
			{
				"type": "firearm",
				"name": "Oni Smoke Pistol",
				"s": "Demon Volley",
				"e": "Demon Wing Mode",
				"u": "Demon Eclipse Barrage"
			},
			{
				"type": "okatana",
				"name": "Oni Slayer Kanabō",
				"s": "Demon Severance",
				"e": "Celestial Demon",
				"u": "Absolute Demon Dominion"
			}
		]
	},
	{
		"id": 27,
		"name": "Mika Hoshino",
		"group": "SAMURAI",
		"title": "Idole des Étoiles",
		"element": "Star",
		"color": "#FF9EC7",
		"gender": "f",
		"archetype": "gunner",
		"arch_fr": "Tireur",
		"hp": 0.95,
		"atk": 1.1,
		"spd": 1.0,
		"lore": "Idole du Coliseum K-POP ; sa chorégraphie est une arme.",
		"weapons": [
			{
				"type": "katana",
				"name": "Hoshino Sparkle",
				"s": "Star Phantom Step",
				"e": "Star Crescent Form",
				"u": "Thousand Star Falls"
			},
			{
				"type": "firearm",
				"name": "Star Idol Duet",
				"s": "Star Volley",
				"e": "Star Wing Mode",
				"u": "Star Eclipse Barrage"
			},
			{
				"type": "okatana",
				"name": "Constellation Fan-Blade",
				"s": "Star Severance",
				"e": "Celestial Star",
				"u": "Absolute Star Dominion"
			}
		]
	},
	{
		"id": 28,
		"name": "Daigo Arashi",
		"group": "SAMURAI",
		"title": "Tempête Vivante",
		"element": "Storm",
		"color": "#3B6D8F",
		"gender": "m",
		"archetype": "tank",
		"arch_fr": "Tank",
		"hp": 1.35,
		"atk": 0.9,
		"spd": 0.85,
		"lore": "Capitaine de la flotte impériale, ancien pirate repenti.",
		"weapons": [
			{
				"type": "katana",
				"name": "Arashi Squall",
				"s": "Storm Phantom Step",
				"e": "Storm Crescent Form",
				"u": "Thousand Storm Falls"
			},
			{
				"type": "firearm",
				"name": "Typhoon Blunderbuss",
				"s": "Storm Volley",
				"e": "Storm Wing Mode",
				"u": "Storm Eclipse Barrage"
			},
			{
				"type": "okatana",
				"name": "Hurricane Kanabō",
				"s": "Storm Severance",
				"e": "Celestial Storm",
				"u": "Absolute Storm Dominion"
			}
		]
	},
	{
		"id": 29,
		"name": "Kureha Momiji",
		"group": "SAMURAI",
		"title": "Érable Rouge",
		"element": "Maple",
		"color": "#D2491E",
		"gender": "f",
		"archetype": "balanced",
		"arch_fr": "Équilibré",
		"hp": 1.0,
		"atk": 1.0,
		"spd": 1.0,
		"lore": "Gardienne des érables sacrés de l'Empire.",
		"weapons": [
			{
				"type": "katana",
				"name": "Momiji Falling Leaf",
				"s": "Maple Phantom Step",
				"e": "Maple Crescent Form",
				"u": "Thousand Maple Falls"
			},
			{
				"type": "firearm",
				"name": "Autumn Flintlock",
				"s": "Maple Volley",
				"e": "Maple Wing Mode",
				"u": "Maple Eclipse Barrage"
			},
			{
				"type": "okatana",
				"name": "Crimson Maple Nagamaki",
				"s": "Maple Severance",
				"e": "Celestial Maple",
				"u": "Absolute Maple Dominion"
			}
		]
	},
	{
		"id": 30,
		"name": "Seiji Kaminari",
		"group": "SAMURAI",
		"title": "Foudre Sacrée",
		"element": "Lightning",
		"color": "#FFE066",
		"gender": "m",
		"archetype": "speed",
		"arch_fr": "Vitesse",
		"hp": 0.85,
		"atk": 0.95,
		"spd": 1.25,
		"lore": "Prêtre guerrier qui canalise la colère du ciel.",
		"weapons": [
			{
				"type": "katana",
				"name": "Kaminari Fang",
				"s": "Lightning Phantom Step",
				"e": "Lightning Crescent Form",
				"u": "Thousand Lightning Falls"
			},
			{
				"type": "firearm",
				"name": "Sacred Bolt Pistol",
				"s": "Lightning Volley",
				"e": "Lightning Wing Mode",
				"u": "Lightning Eclipse Barrage"
			},
			{
				"type": "okatana",
				"name": "Heavenly Thunder Tachi",
				"s": "Lightning Severance",
				"e": "Celestial Lightning",
				"u": "Absolute Lightning Dominion"
			}
		]
	},
	{
		"id": 31,
		"name": "Velkarion",
		"group": "DIMENSION",
		"title": "Dragon du Vide",
		"element": "Voiddragon",
		"color": "#5A2DA8",
		"gender": "m",
		"archetype": "tank",
		"arch_fr": "Tank",
		"hp": 1.35,
		"atk": 0.9,
		"spd": 0.85,
		"lore": "Dragon ancien d'une dimension effondrée.",
		"weapons": [
			{
				"type": "katana",
				"name": "Velkar Claw",
				"s": "Voiddragon Phantom Step",
				"e": "Voiddragon Crescent Form",
				"u": "Thousand Voiddragon Falls"
			},
			{
				"type": "firearm",
				"name": "Voidscale Cannon",
				"s": "Voiddragon Volley",
				"e": "Voiddragon Wing Mode",
				"u": "Voiddragon Eclipse Barrage"
			},
			{
				"type": "okatana",
				"name": "Rift Dragon Zanbatō",
				"s": "Voiddragon Severance",
				"e": "Celestial Voiddragon",
				"u": "Absolute Voiddragon Dominion"
			}
		]
	},
	{
		"id": 32,
		"name": "Zeraph",
		"group": "DIMENSION",
		"title": "Séraphin Déchu",
		"element": "Holy",
		"color": "#F5E6A3",
		"gender": "m",
		"archetype": "mystic",
		"arch_fr": "Mystique",
		"hp": 0.9,
		"atk": 1.15,
		"spd": 1.0,
		"lore": "Un ange qui a juré de ne plus pardonner.",
		"weapons": [
			{
				"type": "katana",
				"name": "Fallen Halo",
				"s": "Holy Phantom Step",
				"e": "Holy Crescent Form",
				"u": "Thousand Holy Falls"
			},
			{
				"type": "firearm",
				"name": "Zeraph Judgment",
				"s": "Holy Volley",
				"e": "Holy Wing Mode",
				"u": "Holy Eclipse Barrage"
			},
			{
				"type": "okatana",
				"name": "Sixwing Verdict",
				"s": "Holy Severance",
				"e": "Celestial Holy",
				"u": "Absolute Holy Dominion"
			}
		]
	},
	{
		"id": 33,
		"name": "Elysara",
		"group": "DIMENSION",
		"title": "Reine des Esprits",
		"element": "Spirit",
		"color": "#B48CFF",
		"gender": "f",
		"archetype": "mystic",
		"arch_fr": "Mystique",
		"hp": 0.9,
		"atk": 1.15,
		"spd": 1.0,
		"lore": "Souveraine d'une cour d'esprits oubliés.",
		"weapons": [
			{
				"type": "katana",
				"name": "Spirit Thread",
				"s": "Spirit Phantom Step",
				"e": "Spirit Crescent Form",
				"u": "Thousand Spirit Falls"
			},
			{
				"type": "firearm",
				"name": "Elysara Wisp Gun",
				"s": "Spirit Volley",
				"e": "Spirit Wing Mode",
				"u": "Spirit Eclipse Barrage"
			},
			{
				"type": "okatana",
				"name": "Spirit Court Glaive",
				"s": "Spirit Severance",
				"e": "Celestial Spirit",
				"u": "Absolute Spirit Dominion"
			}
		]
	},
	{
		"id": 34,
		"name": "Drakonis",
		"group": "DIMENSION",
		"title": "Flamme de Dragon",
		"element": "Dragonfire",
		"color": "#E8590C",
		"gender": "m",
		"archetype": "striker",
		"arch_fr": "Striker",
		"hp": 0.9,
		"atk": 1.2,
		"spd": 1.05,
		"lore": "Dernier héritier d'une forge de dragon.",
		"weapons": [
			{
				"type": "katana",
				"name": "Drakon Ember",
				"s": "Dragonfire Phantom Step",
				"e": "Dragonfire Crescent Form",
				"u": "Thousand Dragonfire Falls"
			},
			{
				"type": "firearm",
				"name": "Dragonfire Mortar",
				"s": "Dragonfire Volley",
				"e": "Dragonfire Wing Mode",
				"u": "Dragonfire Eclipse Barrage"
			},
			{
				"type": "okatana",
				"name": "Pyre Wyrm Cleaver",
				"s": "Dragonfire Severance",
				"e": "Celestial Dragonfire",
				"u": "Absolute Dragonfire Dominion"
			}
		]
	},
	{
		"id": 35,
		"name": "Vyrell",
		"group": "DIMENSION",
		"title": "Maître des Miroirs",
		"element": "Mirror",
		"color": "#9AD1D4",
		"gender": "m",
		"archetype": "speed",
		"arch_fr": "Vitesse",
		"hp": 0.85,
		"atk": 0.95,
		"spd": 1.25,
		"lore": "Chaque reflet est une lame supplémentaire.",
		"weapons": [
			{
				"type": "katana",
				"name": "Vyrell Reflection",
				"s": "Mirror Phantom Step",
				"e": "Mirror Crescent Form",
				"u": "Thousand Mirror Falls"
			},
			{
				"type": "firearm",
				"name": "Mirror Shard Pistol",
				"s": "Mirror Volley",
				"e": "Mirror Wing Mode",
				"u": "Mirror Eclipse Barrage"
			},
			{
				"type": "okatana",
				"name": "Hall of Mirrors Blade",
				"s": "Mirror Severance",
				"e": "Celestial Mirror",
				"u": "Absolute Mirror Dominion"
			}
		]
	},
	{
		"id": 36,
		"name": "Asterion",
		"group": "DIMENSION",
		"title": "Minotaure Stellaire",
		"element": "Cosmos",
		"color": "#2F2F7A",
		"gender": "m",
		"archetype": "tank",
		"arch_fr": "Tank",
		"hp": 1.35,
		"atk": 0.9,
		"spd": 0.85,
		"lore": "Gardien d'un labyrinthe fait d'étoiles.",
		"weapons": [
			{
				"type": "katana",
				"name": "Asterion Horn",
				"s": "Cosmos Phantom Step",
				"e": "Cosmos Crescent Form",
				"u": "Thousand Cosmos Falls"
			},
			{
				"type": "firearm",
				"name": "Starforge Cannon",
				"s": "Cosmos Volley",
				"e": "Cosmos Wing Mode",
				"u": "Cosmos Eclipse Barrage"
			},
			{
				"type": "okatana",
				"name": "Labyrinth Star Axe",
				"s": "Cosmos Severance",
				"e": "Celestial Cosmos",
				"u": "Absolute Cosmos Dominion"
			}
		]
	},
	{
		"id": 37,
		"name": "Kaelith",
		"group": "DIMENSION",
		"title": "Reine du Givre",
		"element": "Frost",
		"color": "#A5E3FF",
		"gender": "f",
		"archetype": "mystic",
		"arch_fr": "Mystique",
		"hp": 0.9,
		"atk": 1.15,
		"spd": 1.0,
		"lore": "Fige le temps avant de figer l'ennemi.",
		"weapons": [
			{
				"type": "katana",
				"name": "Kaelith Rime",
				"s": "Frost Phantom Step",
				"e": "Frost Crescent Form",
				"u": "Thousand Frost Falls"
			},
			{
				"type": "firearm",
				"name": "Glacier Pistol",
				"s": "Frost Volley",
				"e": "Frost Wing Mode",
				"u": "Frost Eclipse Barrage"
			},
			{
				"type": "okatana",
				"name": "Permafrost Halberd",
				"s": "Frost Severance",
				"e": "Celestial Frost",
				"u": "Absolute Frost Dominion"
			}
		]
	},
	{
		"id": 38,
		"name": "Morvex",
		"group": "DIMENSION",
		"title": "Seigneur de la Ruine",
		"element": "Decay",
		"color": "#556B2F",
		"gender": "m",
		"archetype": "striker",
		"arch_fr": "Striker",
		"hp": 0.9,
		"atk": 1.2,
		"spd": 1.05,
		"lore": "Tout ce qu'il touche se fane.",
		"weapons": [
			{
				"type": "katana",
				"name": "Morvex Rot",
				"s": "Decay Phantom Step",
				"e": "Decay Crescent Form",
				"u": "Thousand Decay Falls"
			},
			{
				"type": "firearm",
				"name": "Plague Carbine",
				"s": "Decay Volley",
				"e": "Decay Wing Mode",
				"u": "Decay Eclipse Barrage"
			},
			{
				"type": "okatana",
				"name": "Ruin Harvester",
				"s": "Decay Severance",
				"e": "Celestial Decay",
				"u": "Absolute Decay Dominion"
			}
		]
	},
	{
		"id": 39,
		"name": "Lunaria",
		"group": "DIMENSION",
		"title": "Chasseuse Lunaire",
		"element": "Lunar",
		"color": "#C9C2FF",
		"gender": "f",
		"archetype": "gunner",
		"arch_fr": "Tireur",
		"hp": 0.95,
		"atk": 1.1,
		"spd": 1.0,
		"lore": "Sa lumière guide les âmes perdues.",
		"weapons": [
			{
				"type": "katana",
				"name": "Lunaria Crescent",
				"s": "Lunar Phantom Step",
				"e": "Lunar Crescent Form",
				"u": "Thousand Lunar Falls"
			},
			{
				"type": "firearm",
				"name": "Moondust Rifle",
				"s": "Lunar Volley",
				"e": "Lunar Wing Mode",
				"u": "Lunar Eclipse Barrage"
			},
			{
				"type": "okatana",
				"name": "Eclipse Huntress Glaive",
				"s": "Lunar Severance",
				"e": "Celestial Lunar",
				"u": "Absolute Lunar Dominion"
			}
		]
	},
	{
		"id": 40,
		"name": "Thaeron",
		"group": "DIMENSION",
		"title": "Titan des Racines",
		"element": "Titan",
		"color": "#6E5A3C",
		"gender": "m",
		"archetype": "tank",
		"arch_fr": "Tank",
		"hp": 1.35,
		"atk": 0.9,
		"spd": 0.85,
		"lore": "Porte un monde sur ses épaules.",
		"weapons": [
			{
				"type": "katana",
				"name": "Thaeron Root",
				"s": "Titan Phantom Step",
				"e": "Titan Crescent Form",
				"u": "Thousand Titan Falls"
			},
			{
				"type": "firearm",
				"name": "Titan Siege Gun",
				"s": "Titan Volley",
				"e": "Titan Wing Mode",
				"u": "Titan Eclipse Barrage"
			},
			{
				"type": "okatana",
				"name": "World-Root Maul",
				"s": "Titan Severance",
				"e": "Celestial Titan",
				"u": "Absolute Titan Dominion"
			}
		]
	},
	{
		"id": 41,
		"name": "Sylvea",
		"group": "DIMENSION",
		"title": "Gardienne Sylvestre",
		"element": "Forest",
		"color": "#2F8F4E",
		"gender": "f",
		"archetype": "balanced",
		"arch_fr": "Équilibré",
		"hp": 1.0,
		"atk": 1.0,
		"spd": 1.0,
		"lore": "Esprit d'une forêt-monde en guerre.",
		"weapons": [
			{
				"type": "katana",
				"name": "Sylvea Briar",
				"s": "Forest Phantom Step",
				"e": "Forest Crescent Form",
				"u": "Thousand Forest Falls"
			},
			{
				"type": "firearm",
				"name": "Thornshot Revolver",
				"s": "Forest Volley",
				"e": "Forest Wing Mode",
				"u": "Forest Eclipse Barrage"
			},
			{
				"type": "okatana",
				"name": "Elder Bough Naginata",
				"s": "Forest Severance",
				"e": "Celestial Forest",
				"u": "Absolute Forest Dominion"
			}
		]
	},
	{
		"id": 42,
		"name": "Oryndra",
		"group": "DIMENSION",
		"title": "Ancienne des Marées",
		"element": "Tide",
		"color": "#1F6F8B",
		"gender": "f",
		"archetype": "tank",
		"arch_fr": "Tank",
		"hp": 1.35,
		"atk": 0.9,
		"spd": 0.85,
		"lore": "Voix d'un océan plus vieux que la lune.",
		"weapons": [
			{
				"type": "katana",
				"name": "Oryndra Undertow",
				"s": "Tide Phantom Step",
				"e": "Tide Crescent Form",
				"u": "Thousand Tide Falls"
			},
			{
				"type": "firearm",
				"name": "Tidal Bore Cannon",
				"s": "Tide Volley",
				"e": "Tide Wing Mode",
				"u": "Tide Eclipse Barrage"
			},
			{
				"type": "okatana",
				"name": "Leviathan Trident-Blade",
				"s": "Tide Severance",
				"e": "Celestial Tide",
				"u": "Absolute Tide Dominion"
			}
		]
	},
	{
		"id": 43,
		"name": "Nexar",
		"group": "DIMENSION",
		"title": "Seigneur du Temps",
		"element": "Chrono",
		"color": "#00A6A6",
		"gender": "m",
		"archetype": "speed",
		"arch_fr": "Vitesse",
		"hp": 0.85,
		"atk": 0.95,
		"spd": 1.25,
		"lore": "Il frappe déjà avant que vous n'ayez bougé.",
		"weapons": [
			{
				"type": "katana",
				"name": "Nexar Second-Hand",
				"s": "Chrono Phantom Step",
				"e": "Chrono Crescent Form",
				"u": "Thousand Chrono Falls"
			},
			{
				"type": "firearm",
				"name": "Chrono Pistol",
				"s": "Chrono Volley",
				"e": "Chrono Wing Mode",
				"u": "Chrono Eclipse Barrage"
			},
			{
				"type": "okatana",
				"name": "Hour Reaper Scythe",
				"s": "Chrono Severance",
				"e": "Celestial Chrono",
				"u": "Absolute Chrono Dominion"
			}
		]
	},
	{
		"id": 44,
		"name": "Calystria",
		"group": "DIMENSION",
		"title": "Reine de Cristal",
		"element": "Crystal",
		"color": "#E67FD9",
		"gender": "f",
		"archetype": "mystic",
		"arch_fr": "Mystique",
		"hp": 0.9,
		"atk": 1.15,
		"spd": 1.0,
		"lore": "Brise la lumière en mille tranchants.",
		"weapons": [
			{
				"type": "katana",
				"name": "Calystria Prism",
				"s": "Crystal Phantom Step",
				"e": "Crystal Crescent Form",
				"u": "Thousand Crystal Falls"
			},
			{
				"type": "firearm",
				"name": "Crystal Beam Rifle",
				"s": "Crystal Volley",
				"e": "Crystal Wing Mode",
				"u": "Crystal Eclipse Barrage"
			},
			{
				"type": "okatana",
				"name": "Facet Sovereign Glaive",
				"s": "Crystal Severance",
				"e": "Celestial Crystal",
				"u": "Absolute Crystal Dominion"
			}
		]
	},
	{
		"id": 45,
		"name": "Vørath",
		"group": "DIMENSION",
		"title": "Chaos Primordial",
		"element": "Chaos",
		"color": "#7A0F3D",
		"gender": "m",
		"archetype": "striker",
		"arch_fr": "Striker",
		"hp": 0.9,
		"atk": 1.2,
		"spd": 1.05,
		"lore": "Dernier guerrier des dimensions : il veut défaire l'ordre lui-même.",
		"weapons": [
			{
				"type": "katana",
				"name": "Vørath Entropy",
				"s": "Chaos Phantom Step",
				"e": "Chaos Crescent Form",
				"u": "Thousand Chaos Falls"
			},
			{
				"type": "firearm",
				"name": "Chaos Maw Cannon",
				"s": "Chaos Volley",
				"e": "Chaos Wing Mode",
				"u": "Chaos Eclipse Barrage"
			},
			{
				"type": "okatana",
				"name": "End-of-All Greatblade",
				"s": "Chaos Severance",
				"e": "Celestial Chaos",
				"u": "Absolute Chaos Dominion"
			}
		]
	}
]
