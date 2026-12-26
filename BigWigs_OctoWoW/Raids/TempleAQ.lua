local _, ns = ...
local B, A, P, X = ns.NewBoss, ns.A, ns.P, ns.X
local Say, SayBar, SayCast, SayWin = ns.Say, ns.SayBar, ns.SayCast, ns.SayWin

B({ module = "The Prophet Skeram", fr = "Le Prophète Skeram", zone = 531, npcs = {15263}, names = {"The Prophet Skeram"},
	abilities = { A("mc", "True Fulfillment", "Accomplissement (contrôle mental)", "Spell_Shadow_Charm", nil, nil, { color = "red" }) },
	extras = { X("split", "Split soon", "Illusions bientôt", "Spell_Shadow_Teleport") },
	health = { { at = 78, key = "split" }, { at = 53, key = "split" }, { at = 28, key = "split" } },
})
B({ module = "The Bug Family", fr = "La famille insecte", zone = 531, names = {"Lord Kri", "Princess Yauj", "Vem"},
	abilities = {
		A("fear", "Panic", "Panique", "Spell_Shadow_DeathScream", 10, 20),
		A("volley", "Toxic Volley", "Volée toxique", "Spell_Nature_CorrosiveBreath", 8, 10),
		A("heal", "Great Heal", "Soins supérieurs - interrompez !", "Spell_Holy_Heal", nil, nil, { cast = 2, color = "red", sound = "alarm" }),
	},
	auras = { P("cloud", "Toxic Vapors", nil, "Poison cloud - move!", "Vapeurs toxiques : bougez !", "Spell_Nature_AbolishMagic") },
})
B({ module = "Battleguard Sartura", fr = "Garde de guerre Sartura", zone = 531, npcs = {15516}, names = {"Battleguard Sartura"},
	abilities = {
		A("ww", "Whirlwind", "Tourbillon", "Ability_Whirlwind", 8, 22, { color = "red" }),
		A("berserk", "Berserk", "Berserk", "Spell_Shadow_UnholyFrenzy", 600, nil, { once = true }),
	},
	yells = { SayWin("I serve to the last") },
})
B({ module = "Fankriss the Unyielding", fr = "Fankriss l'Inflexible", zone = 531, npcs = {15510}, names = {"Fankriss the Unyielding"},
	abilities = { A("entangle", "Entangle", "Enchevêtrement", "Spell_Nature_Web") },
	auras = { P("wound", "Mortal Wound", "Blessure mortelle", "3+ Mortal Wound - swap!", "3+ Blessure mortelle : changez de tank !", "Ability_CriticalStrike", 3) },
})
B({ module = "Viscidus", zone = 531, npcs = {15299},
	abilities = { A("volley", "Poison Bolt Volley", "Volée d'éclairs empoisonnés", "Spell_Nature_CorrosiveBreath", 10, 12) },
	auras = { P("toxin", "Toxin", nil, "Toxin - move!", "Toxine : bougez !", "Spell_Nature_AbolishMagic") },
	extras = { X("slow", "Slowing - keep frosting", "Ralentit : continuez le givre", "Spell_Frost_FrostBolt02"), X("freeze", "Freezing up", "Il gèle", "Spell_Frost_FrostBolt02"),
		X("frozen", "Frozen - melee now!", "Gelé : au corps à corps !", "Spell_Frost_Glacier"), X("crack", "Cracking", "Il se fissure", "Ability_Whirlwind"), X("shatter", "About to shatter!", "Prêt à éclater !", "Ability_Whirlwind") },
	yells = { Say("begins to slow", "slow"), Say("is freezing up", "freeze"), Say("is frozen solid", "frozen"), Say("begins to crack", "crack"), Say("ready to shatter", "shatter") },
})
B({ module = "Princess Huhuran", signals = { emote = "frenzy" }, fr = "Princesse Huhuran", zone = 531, npcs = {15509}, names = {"Princess Huhuran"},
	abilities = {
		A("sting", "Wyvern Sting", "Piqûre de wyverne", "INV_Spear_02", 18, 20),
		A("frenzy", "Frenzy", "Frénésie", "Ability_Druid_ChallangingRoar", 10, 15, { who = { HUNTER = true } }),
		A("poison", "Noxious Poison", "Poison nocif", "Spell_Nature_CorrosiveBreath", 10, 12),
		A("berserk", "Berserk", "Berserk", "Spell_Shadow_UnholyFrenzy"),
	},
	extras = { X("soon", "Berserk soon (30%)", "Berserk bientôt (30 %)", "Spell_Shadow_UnholyFrenzy") },
	health = { { at = 33, key = "soon" } },
})
B({ module = "The Twin Emperors", fr = "Les empereurs jumeaux", zone = 531, names = {"Emperor Vek'lor", "Emperor Vek'nilash"},
	abilities = {
		A("teleport", "Twin Teleport", "Téléportation jumelle", "Spell_Arcane_Blink", 30, 35, { color = "red", sound = "alarm" }),
		A("berserk", "Berserk", "Berserk", "Spell_Shadow_UnholyFrenzy", 900, nil, { once = true }),
	},
	auras = { P("blizzard", "Blizzard", "Blizzard", "Blizzard - move!", "Blizzard : bougez !", "Spell_Frost_IceStorm") },
})
B({ module = "Ouro", zone = 531, npcs = {15517},
	abilities = {
		A("sweep", "Sweep", "Balayage", "Spell_Nature_Thorns", 20, 20, { cast = 1.5 }),
		A("blast", "Sand Blast", "Explosion de sable", "Spell_Nature_Cyclone", 20, 22, { cast = 2, color = "red", sound = "alarm" }),
		A("submerge", "Submerge", "Il s'enfouit", "Spell_Nature_Earthquake", 89),
	},
	extras = { X("soon", "Berserk soon (20%)", "Berserk bientôt (20 %)", "Spell_Shadow_UnholyFrenzy") },
	health = { { at = 23, key = "soon" } },
})
B({ module = "C'Thun", zone = 531, npcs = {15727}, names = {"C'Thun"}, also = {"Eye of C'Thun"},
	abilities = {
		A("glare", "Dark Glare", "Regard sombre", "Spell_Shadow_ShadowBolt", 45, 87, { color = "red", sound = "alarm" }),
		A("eyes", "Eye Tentacles", "Tentacules oculaires", "Spell_Nature_CallStorm", 45, 45),
		A("claw", "Claw Tentacle", "Tentacule griffu", "Spell_Nature_Earthquake", 8, 8, { who = {} }),
	},
	auras = { P("acid", "Digestive Acid", nil, "5+ Digestive Acid - get out!", "5+ Acide digestif : sortez !", "Ability_Creature_Disease_02", 5) },
	extras = { X("weak", "Weakened - 45s!", "Affaibli : 45 s !", "INV_Qirajidol_Life") },
	signals = { emote = function(mod, time) if time > 90 then ns.Weakened(mod) end end },
	yells = { { "is weakened", function(mod) ns.Weakened(mod) end } },
})
function ns.Weakened(mod)
		ns.Restart(mod, "glare")
		ns.Restart(mod, "claw")
		mod:CDBar("weak", 45, mod.L.weak, mod.icons.weak)
		ns.Alert(mod, "weak", "green", "long")
		ns.Restart(mod, "eyes", 83)
end
