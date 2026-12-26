local _, ns = ...
local B, A, P, X = ns.NewBoss, ns.A, ns.P, ns.X
local Say, SayBar, SayCast, SayWin = ns.Say, ns.SayBar, ns.SayCast, ns.SayWin

B({ module = "High Priestess Jeklik", signals = { emote = "swarm" }, fr = "Grande prêtresse Jeklik", zone = 309, npcs = {14517}, names = {"High Priestess Jeklik"},
	abilities = {
		A("fear", "Terrifying Screech", "Cri terrifiant", "Spell_Shadow_PsychicScream", 18, 30),
		A("silence", "Sonic Burst", "Explosion sonique", "Spell_Shadow_Teleport", 12, 10),
		A("swarm", "Bat swarm", "Nuée de chauves-souris", "Spell_Shadow_UnsummonBuilding", 40, 65),
		A("heal", "Great Heal", "Soins supérieurs - interrompez !", "Spell_Holy_Heal", nil, nil, { cast = 4, color = "red", sound = "alarm" }),
	},
})
B({ module = "High Priest Venoxis", signals = { yell = function(mod, time, gap) if time > 15 and mod.phase == 1 then mod.phase = 2 ns.Alert(mod, "p2", "orange", "long") end end }, fr = "Grand prêtre Venoxis", zone = 309, npcs = {14507}, names = {"High Priest Venoxis"},
	abilities = {
		A("wrath", "Holy Wrath", "Colère divine", "Spell_Holy_Excorcism", 30, 20),
		A("nova", "Holy Nova", "Nova sacrée", "Spell_Holy_HolyNova", 7.5, 17),
		A("holyfire", "Holy Fire", "Flammes sacrées", "Spell_Holy_SearingLight", nil, nil, { cast = 3.5 }),
		A("renew", "Renew", "Rénovation - dissipez !", "Spell_Holy_Renew"),
	},
	auras = { P("cloud", "Poison Cloud", nil, "Poison Cloud - move!", "Nuage de poison : bougez !", "Spell_Nature_AbolishMagic") },
	extras = { X("p2", "Phase 2 - snake", "Phase 2 : serpent", "Spell_Nature_Polymorph") },
	yells = { Say("Let the coils of hate unfurl", "p2") },
})
B({ module = "High Priestess Mar'li", signals = { yell = function(mod, time) if time > 10 then ns.Alert(mod, "spider", "orange", "long") end end }, fr = "Grande prêtresse Mar'li", zone = 309, npcs = {14510}, names = {"High Priestess Mar'li"},
	abilities = {
		A("volley", "Poison Bolt Volley", "Volée d'éclairs empoisonnés", "Spell_Nature_CorrosiveBreath", 15, 15),
		A("adds", "Spiders", "Araignées", "INV_Misc_Head_Dragon_01", 20, 20),
		A("drain", "Drain Life", "Drain de vie - interrompez !", "Spell_Shadow_LifeDrain02", nil, nil, { cast = 7 }),
	},
	auras = { P("web", "Enveloping Webs", nil, "Webbed!", "Pris dans la toile !", "Spell_Nature_EarthBind") },
	extras = { X("spider", "Spider phase", "Phase araignée", "Spell_Nature_EarthBind") },
	yells = { Say("make of me your avatar", "spider") },
})
B({ module = "High Priest Thekal", signals = { emote = function(mod) ns.Alert(mod, "rez", "orange", "long") end }, fr = "Grand prêtre Thekal", zone = 309, npcs = {14509}, names = {"High Priest Thekal"}, also = {"Zealot Lor'Khan", "Zealot Zath"}, nowin = true,
	abilities = {
		A("heal", "Great Heal", "Soins supérieurs - interrompez !", "Spell_Holy_Heal", nil, nil, { cast = 4, color = "red", sound = "alarm" }),
		A("punch", "Force Punch", "Coup de force", "INV_Gauntlets_31", nil, 15),
		A("charge", "Charge", "Charge", "Ability_Warrior_Charge", nil, 15),
	},
	extras = { X("rez", "Zealot resurrected", "Zélote ressuscité", "Spell_Holy_Resurrection"), X("p2", "Phase 2 - tiger", "Phase 2 : tigre", "Ability_Mount_JungleTiger") },
	yells = { Say("is resurrected by a nearby ally", "rez"), Say("Shirvallah, fill me with your RAGE", "p2"), SayWin("Hakkar binds me no more") },
})
B({ module = "High Priestess Arlokk", fr = "Grande prêtresse Arlokk", zone = 309, npcs = {14515}, names = {"High Priestess Arlokk"},
	abilities = { A("vanish", "Vanish", "Disparition", "Ability_Vanish", 35, 75) },
	auras = { P("mark", "Mark of Arlokk", nil, "Marked - panthers on you!", "Marque : les panthères vous visent !", "Ability_Hunter_SniperShot") },
})
B({ module = "Bloodlord Mandokir", signals = { yell = function(mod) if ns.Near(mod, "gaze", 8) then ns.Detected(mod, "gaze", true) end end }, fr = "Seigneur sanglant Mandokir", zone = 309, npcs = {11382}, names = {"Bloodlord Mandokir"},
	abilities = {
		A("gaze", "Threatening Gaze", "Regard menaçant", "Spell_Shadow_Charm", 33, 20, { color = "red", sound = "alarm" }),
		A("ww", "Whirlwind", "Tourbillon", "Ability_Whirlwind", 20, 18),
		A("charge", "Charge", "Charge", "Ability_Warrior_Charge", 16, 30),
	},
	auras = { P("gazeme", "Threatening Gaze", nil, "Gaze on YOU - stop everything!", "Regard sur VOUS : arrêtez tout !", "Spell_Shadow_Charm") },
	yells = { SayCast("I'm watching you!", "gaze") },
})
B({ module = "Jin'do the Hexxer", fr = "Jin'do le Maléficieur", zone = 309, npcs = {11380}, names = {"Jin'do the Hexxer"},
	abilities = {
		A("banish", "Banish", "Bannissement", "Spell_Shadow_Cripple", 15, 25),
		A("totem", "Summon Brain Wash Totem", "Totem de lavage de cerveau - tuez-le !", "Spell_Totem_WardOfDraining", nil, nil, { color = "red", sound = "alarm" }),
		A("ward", "Powerful Healing Ward", "Totem de soins - tuez-le !", "Spell_Holy_LayOnHands"),
	},
	auras = { P("delusion", "Delusions of Jin'do", nil, "Delusions - kill the shades!", "Illusions : tuez les ombres !", "Spell_Shadow_UnholyFrenzy") },
})
B({ module = "Gahz'ranka", zone = 309, npcs = {15114},
	abilities = {
		A("frost", "Frost Breath", "Souffle de givre", "Spell_Frost_FrostNova", nil, 8, { cast = 2 }),
		A("geyser", "Massive Geyser", "Geyser", "Spell_Frost_SummonWaterElemental", nil, 19, { cast = 1.5 }),
	},
})
B({ module = "Gri'lek", zone = 309, npcs = {15082},
	abilities = {
		A("avatar", "Avatar", "Avatar", "Spell_Nature_Strength", 25, 25, { color = "red" }),
		A("tremor", "Ground Tremor", "Secousse", "Spell_Nature_ThunderClap", 18, 18),
	},
})
B({ module = "Hazza'rah", zone = 309, npcs = {15083},
	abilities = {
		A("sleep", "Sleep", "Sommeil", "Spell_Nature_Sleep", 12, 18),
		A("burn", "Chain Burn", "Brûlure en chaîne", "Spell_Shadow_ManaBurn", 20, 22),
		A("adds", "Nightmare Illusions", "Illusions cauchemardesques", "Spell_Shadow_UnsummonBuilding", 21, 24, { color = "red" }),
	},
})
B({ module = "Renataki", zone = 309, npcs = {15084},
	abilities = {
		A("vanish", "Vanish", "Disparition", "Ability_Vanish", 28, 48),
		A("gouge", "Gouge", "Suriner", "Ability_Gouge", 9, 9, { who = {} }),
	},
})
B({ module = "Wushoolay", zone = 309, npcs = {15085},
	abilities = { A("chain", "Chain Lightning", "Chaîne d'éclairs - interrompez !", "Spell_Nature_ChainLightning", nil, nil, { cast = 1.5 }) },
	auras = { P("cloud", "Lightning Cloud", nil, "Lightning Cloud - move!", "Nuage de foudre : bougez !", "Spell_Frost_Stun") },
})
B({ module = "Hakkar", zone = 309, npcs = {14834},
	abilities = {
		A("siphon", "Blood Siphon", "Siphon de sang - empoisonnez-vous !", "Spell_Shadow_LifeDrain", 90, 90, { color = "red", sound = "alarm" }),
		A("insanity", "Cause Insanity", "Rendre fou", "Spell_Shadow_ShadowWordDominate", 17, 21),
		A("enrage", "Enrage", "Enrager", "Spell_Shadow_UnholyFrenzy", 600, nil, { once = true }),
	},
	auras = { P("blood", "Poisonous Blood", nil, "Poisonous Blood acquired", "Sang empoisonné acquis", "Spell_Nature_CorrosiveBreath") },
})
