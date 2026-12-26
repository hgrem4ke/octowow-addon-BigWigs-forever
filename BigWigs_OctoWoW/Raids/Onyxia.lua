local _, ns = ...
local B, A, P, X = ns.NewBoss, ns.A, ns.P, ns.X
local Say, SayBar, SayCast, SayWin = ns.Say, ns.SayBar, ns.SayCast, ns.SayWin

B({ module = "Onyxia", zone = 249, npcs = {10184},
	abilities = {
		A("breath", "Flame Breath", "Souffle de flammes", "Spell_Fire_Fire", 10, 13),
		A("buffet", "Wing Buffet", "Frappe des ailes", "INV_Misc_MonsterScales_14", nil, nil, { cast = 1 }),
		A("fireball", "Fireball", "Boule de feu", "Spell_Fire_FlameBolt"),
		A("fear", "Bellowing Roar", "Rugissement (peur)", "Spell_Shadow_PsychicScream", nil, 23, { cast = 1.5, color = "red", sound = "alarm" }),
	},
	extras = { X("p2", "Phase 2 - 65%", "Phase 2 - 65 %", "Spell_Fire_Fire"), X("p3", "Phase 3 - 40%", "Phase 3 - 40 %", "Spell_Shadow_PsychicScream") },
	health = { { at = 65, key = "p2" }, { at = 40, key = "p3" } },
})

B({ module = "Broodcommander Axelus", zone = 249, names = {"Broodcommander Axelus"},
	abilities = {
		A("chains", "Searing Chains", "Chaînes incendiaires", "Spell_Fire_Immolation", 12.5, 14.5, { color = "red" }),
		A("warder", "Warder spawn", "Arrivée d'un gardien", "INV_Misc_Head_Dragon_01", 15, 45),
	},
	auras = { P("chainme", "Searing Chains", nil, "Searing Chains on you!", "Chaînes incendiaires sur vous !", "Spell_Fire_Immolation") },
})
