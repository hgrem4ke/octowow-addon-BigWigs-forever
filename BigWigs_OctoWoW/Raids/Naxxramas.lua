local _, ns = ...
local B, A, P, X = ns.NewBoss, ns.A, ns.P, ns.X
local Say, SayBar, SayCast, SayWin = ns.Say, ns.SayBar, ns.SayCast, ns.SayWin

B({ module = "Anub'Rekhan", zone = 533, npcs = {15956},
	abilities = {
		A("swarm", "Locust Swarm", "Nuée de sauterelles", "Spell_Nature_InsectSwarm", 80, 80, { cast = 3, color = "red", sound = "alarm" }),
		A("web", "Web", "Toile", "Spell_Nature_Web", 12, 12, { who = {} }),
	},
	auras = { P("swarmme", "Locust Swarm", nil, "Locust Swarm on you - move!", "Nuée sur vous : éloignez-vous !", "Spell_Nature_InsectSwarm") },
})
B({ module = "Grand Widow Faerlina", fr = "Grande veuve Faerlina", zone = 533, npcs = {15953}, names = {"Grand Widow Faerlina"},
	abilities = { A("enrage", "Enrage", "Enrager", "Spell_Shadow_UnholyFrenzy", 60, 60, { color = "red", sound = "alarm" }) },
})
B({ module = "Maexxna", zone = 533, npcs = {15952},
	abilities = {
		A("poison", "Necrotic Poison", "Poison nécrotique", "Ability_Creature_Poison_03", 15, 30),
		A("wrap", "Web Wrap", "Entoilage", "Spell_Nature_Web", 20, 40),
		A("spray", "Web Spray", "Jet de toile", "Ability_Ensnare", 40, 40, { color = "red" }),
		A("spiders", "Spiderlings", "Petites araignées", "INV_Misc_MonsterSpiderCarapace_01", 30, 40),
	},
	extras = { X("soon", "Enrage soon (30%)", "Enrager bientôt (30 %)", "Spell_Shadow_UnholyFrenzy") },
	health = { { at = 33, key = "soon" } },
})
B({ module = "Noth the Plaguebringer", fr = "Noth le Porte-peste", zone = 533, npcs = {15954}, names = {"Noth the Plaguebringer"},
	abilities = {
		A("curse", "Curse of the Plaguebringer", "Malédiction du Porte-peste", "Spell_Shadow_CurseOfAchimonde", 8, 50),
		A("blink", "Blink", "Transfert", "Spell_Arcane_Blink", 30, 30),
		A("balcony", "Balcony phase", "Phase au balcon", "Spell_Magic_LesserInvisibilty", 90),
		A("wave", "Add wave", "Vague de renforts", "Ability_Warrior_Charge", 10, 30),
	},
})
B({ module = "Heigan the Unclean", fr = "Heigan l'Impur", zone = 533, npcs = {15936}, names = {"Heigan the Unclean"},
	abilities = {
		A("disease", "Decrepit Fever", "Fièvre de décrépitude", "Ability_Creature_Disease_03", 30, 22),
		A("burn", "Mana Burn", "Brûlure de mana", "Spell_Shadow_ManaBurn", 15, 5, { who = {} }),
		A("dance", "Dance phase", "Phase de danse", "Spell_Arcane_Blink", 90),
	},
	yells = { { "The end is upon you", function(mod) ns.Dance(mod) end } },
	signals = { yell = function(mod) if ns.Near(mod, "dance", 8) then ns.Dance(mod) end end },
})
function ns.Dance(mod)
		if not mod:IsEngaged() then return end
		ns.Restart(mod, "disease")
		ns.Restart(mod, "burn")
		mod:CDBar("dance", 45, ns.tr({ en = "Back to the platform", fr = "Retour sur l'estrade" }), mod.icons.dance)
		mod:ScheduleCallback("dancing", 45, function()
			ns.Restart(mod, "disease", 5)
			ns.Restart(mod, "burn", 10)
			ns.Restart(mod, "dance", 90)
		end)
end
B({ module = "Loatheb", fr = "Horreb", zone = 533, npcs = {16011},
	abilities = {
		A("doom", "Inevitable Doom", "Destin inévitable", "Spell_Shadow_NightOfTheDead", 120, 30, { color = "red" }),
		A("curse", "Remove Curse", "Délivrance de la malédiction", "Spell_Holy_RemoveCurse", 5, 30),
		A("spore", "Next spore", "Prochaine spore", "Ability_Creature_Disease_02", 13, 13, { who = {} }),
	},
})
B({ module = "Instructor Razuvious", signals = { raidemote = "shout" }, fr = "Instructeur Razuvious", zone = 533, npcs = {16061}, names = {"Instructor Razuvious"},
	abilities = { A("shout", "Disrupting Shout", "Cri perturbant", "Ability_Warrior_WarCry", 14, 25, { color = "red", sound = "alarm" }) },
	yells = { SayCast("lets loose a triumphant shout", "shout") },
})
B({ module = "Gothik the Harvester", fr = "Gothik le Moissonneur", zone = 533, npcs = {16060}, names = {"Gothik the Harvester"},
	abilities = {
		A("room", "Gothik comes down", "Gothik descend", "Spell_Magic_LesserInvisibilty", 274, nil, { once = true }),
		A("trainee", "Trainees", "Jeunes recrues", "Ability_Seal", 24, 20, { who = {} }),
		A("dk", "Deathknights", "Chevaliers de la mort", "INV_Boots_Plate_08", 74, 25, { who = {} }),
		A("rider", "Rider", "Cavalier", "Spell_Shadow_DeathPact", 134, 30, { who = {} }),
	},
})
B({ module = "The Four Horsemen", fr = "Les quatre cavaliers", zone = 533, names = {"Thane Korth'azz", "Highlord Mograine", "Sir Zeliek", "Lady Blaumeux"},
	abilities = {
		A("mark", "Marks", "Marques", "Spell_Shadow_CurseOfAchimonde", 20, 12, { color = "red" }),
		A("meteor", "Meteor", "Météore", "Spell_Fire_Fireball02", 20, 13),
		A("wrath", "Holy Wrath", "Colère divine", "Spell_Holy_Excorcism", 20, 12, { who = {} }),
		A("void", "Void Zone", "Zone de vide", "Spell_Shadow_AntiShadow", 15, 13, { who = {} }),
	},
})
B({ module = "Patchwerk", signals = { emote = function(mod) ns.Alert(mod, "frenzy", "red", "alarm") end }, fr = "Le Recousu", zone = 533, npcs = {16028},
	abilities = { A("enrage", "Enrage", "Enrager", "Spell_Shadow_UnholyFrenzy", 420, nil, { once = true }) },
	extras = { X("frenzy", "Enraged at 5%!", "Enragé à 5 % !", "Spell_Shadow_UnholyFrenzy") },
	yells = { Say("becomes enraged", "frenzy") },
})
B({ module = "Grobbulus", zone = 533, npcs = {15931},
	abilities = {
		A("spray", "Slime Spray", "Jet de gelée", "INV_Misc_Slime_01", 20, 30),
		A("cloud", "Poison Cloud", "Nuage de poison", "Ability_Creature_Disease_02", 16, 16),
		A("enrage", "Enrage", "Enrager", "Spell_Shadow_UnholyFrenzy", 720, nil, { once = true }),
	},
	auras = { P("inject", "Mutating Injection", nil, "Injection - run out!", "Injection sur vous : sortez !", "Spell_Shadow_CallofBone") },
})
B({ module = "Gluth", signals = { emote = "frenzy" }, zone = 533, npcs = {15932},
	abilities = {
		A("decimate", "Decimate", "Décimer", "INV_Shield_01", 105, 105, { color = "red", sound = "alarm" }),
		A("fear", "Terrifying Roar", "Rugissement terrifiant", "Spell_Shadow_PsychicScream", 20, 20),
		A("frenzy", "Frenzy", "Frénésie", "Ability_Druid_ChallangingRoar", 10, 10, { who = { HUNTER = true } }),
		A("enrage", "Berserk", "Berserk", "Spell_Shadow_UnholyFrenzy", 330, nil, { once = true }),
	},
	auras = { P("wound", "Mortal Wound", "Blessure mortelle", "3+ Mortal Wound - swap!", "3+ Blessure mortelle : changez de tank !", "Ability_CriticalStrike", 3) },
})
B({ module = "Thaddius", signals = { emote = function(mod) ns.Alert(mod, "overload", "orange", "alarm") end },
	auras = { P("positive", "Positive Charge", nil, "POSITIVE charge (+)", "Charge POSITIVE (+)", "Spell_ChargePositive"), P("negative", "Negative Charge", nil, "NEGATIVE charge (-)", "Charge NÉGATIVE (-)", "Spell_ChargeNegative") },
	zone = 533, npcs = {15928}, names = {"Thaddius"}, also = {"Stalagg", "Feugen"},
	abilities = {
		A("pull", "Magnetic Pull", "Attraction magnétique", "Spell_Nature_Lightning", 20.5, 20.5),
		A("shift", "Polarity Shift", "Changement de polarité", "Spell_Nature_Lightning", nil, 27, { cast = 3, color = "red", sound = "alarm" }),
	},
	extras = { X("overload", "Overload!", "Surcharge !", "Spell_Shadow_UnholyFrenzy") },
	yells = { Say("overloads", "overload"), SayCast("Now YOU feel pain", "shift") },
})
B({ module = "Sapphiron", fr = "Saphiron", zone = 533, npcs = {15989},
	abilities = {
		A("drain", "Life Drain", "Drain de vie - délivrez !", "Spell_Shadow_LifeDrain02", 12, 24, { color = "red" }),
		A("air", "Air phase", "Phase aérienne", "INV_Misc_Head_Dragon_Blue", 40),
		A("breath", "Frost Breath", "Souffle de givre - cachez-vous !", "Spell_Frost_FrostShock", nil, nil, { cast = 7, color = "red", sound = "alarm" }),
		A("enrage", "Berserk", "Berserk", "Spell_Shadow_UnholyFrenzy", 900, nil, { once = true }),
	},
	auras = { P("block", "Icebolt", nil, "You are an ice block", "Vous êtes un bloc de glace", "Spell_Frost_FrostBolt02"),
		P("chill", "Chill", nil, "Blizzard - move!", "Blizzard : bougez !", "Spell_Frost_IceStorm") },
})
B({ module = "Kel'Thuzad", zone = 533, npcs = {15990},
	abilities = {
		A("mc", "Chains of Kel'Thuzad", "Chaînes de Kel'Thuzad", "Spell_Shadow_Charm", nil, 45, { color = "red" }),
		A("blast", "Frost Blast", "Trait de givre", "Spell_Frost_FreezingBreath", nil, 30, { color = "red", sound = "alarm" }),
		A("fissure", "Shadow Fissure", "Fissure d'ombre", "Spell_Shadow_AntiShadow"),
		A("bolt", "Frostbolt", "Éclair de givre - interrompez !", "Spell_Frost_FrostBolt02", nil, nil, { cast = 2 }),
	},
	auras = { P("blastme", "Frost Blast", nil, "Frost Blast on you!", "Trait de givre sur vous !", "Spell_Frost_FreezingBreath"), P("mana", "Detonate Mana", nil, "Mana bomb - move away!", "Détonation de mana : écartez-vous !", "Spell_Nature_WispSplode") },
	extras = { X("p1", "Phase 2", "Phase 2", "Spell_Magic_LesserInvisibilty"), X("p3", "Phase 3 - guardians", "Phase 3 : gardiens", "Ability_Warrior_Charge") },
	onEngage = function(mod) mod:CDBar("p1", 320, mod.L.p1, mod.icons.p1) end,
	yells = { SayCast("Your soul, is bound to me now", "mc"), SayCast("There will be no escape", "mc"),
		SayCast("I will freeze the blood in your veins", "blast"), Say("Master! I require aid", "p3") },
})
