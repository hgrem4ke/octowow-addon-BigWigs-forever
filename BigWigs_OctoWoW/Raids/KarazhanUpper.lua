local _, ns = ...
local B, A, P, X = ns.NewBoss, ns.A, ns.P, ns.X
local Say, SayBar, SayCast, SayWin = ns.Say, ns.SayBar, ns.SayCast, ns.SayWin

B({ map = 814, module = "Keeper Gnarlmoon", names = {"Keeper Gnarlmoon"},
	abilities = {
		A("shift", "Lunar Shift", "Transfert lunaire", "Spell_Nature_WispSplode", 26, 26, { cast = 5, color = "red" }),
		A("ravens", "Ravens", "Corbeaux", "Ability_Hunter_Pet_Owl", 15, 25),
	},
})
B({ map = 814, module = "Ley-Watcher Incantagos", names = {"Ley-Watcher Incantagos"},
	abilities = { A("line", "Ley Line", "Ligne tellurique", "Spell_Arcane_PortalUnderCity", 30, 30, { spell = "Summon Manascale Ley-Guide" }) },
})
B({ map = 814, module = "Anomalus",
	abilities = { A("overload", "Arcane Overload", "Surcharge arcanique", "Spell_Nature_WispSplode", 7, 15) },
	auras = { P("bomb", "Arcane Overload", "Surcharge arcanique", "Overload on you - run out!", "Surcharge sur vous : sortez !", "Spell_Nature_WispSplode"),
		P("prison", "Arcane Prison", nil, "Arcane Prison!", "Prison arcanique !", "Spell_Frost_Glacier") },
})
B({ map = 814, module = "Echo of Medivh", names = {"Echo of Medivh"},
	abilities = { A("corrupt", "Corruption of Medivh", "Corruption de Medivh", "Spell_Shadow_AbominationExplosion", 12, 12) },
	auras = { P("corruptme", "Corruption of Medivh", nil, "Corrupted - STAY AWAY!", "Corrompu : éloignez-vous !", "Spell_Shadow_AbominationExplosion"),
		P("doom", "Doom of Medivh", nil, "Doom of Medivh on you", "Malheur de Medivh sur vous", "Spell_Shadow_NightOfTheDead") },
})
B({ map = 814, module = "King", fr = "Échecs (Roi)",
	abilities = {
		A("bash", "Shield Bash", "Coup de bouclier", "Ability_Warrior_ShieldBash", 11, 11),
		A("fury", "King's Fury", "Fureur du roi - cachez-vous !", "Spell_Holy_HolyNova", nil, nil, { cast = 5, color = "red", sound = "alarm" }),
	},
	auras = { P("subservience", "Dark Subservience", nil, "Bow to the Queen NOW!", "Inclinez-vous devant la Reine !", "Spell_Shadow_GrimWard") },
})
B({ map = 814, module = "Sanv Tas'dal", names = {"Sanv Tas'dal"},
	abilities = { A("hatred", "Overflowing Hatred", "Haine débordante", "Spell_Shadow_ShadowBolt", nil, nil, { cast = 6, color = "red" }) },
	auras = { P("phase", "Phase Shifted", nil, "Phase shifted", "Déphasé", "Spell_Shadow_AntiShadow") },
})
B({ map = 814, module = "Rupturan the Broken", names = {"Rupturan the Broken"},
	abilities = { A("stomp", "Earthstomp", "Choc terrestre", "Ability_WarStomp", nil, nil, { cast = 5 }) },
})
B({ map = 814, module = "Kruul",
	abilities = {
		A("curses", "Curses", "Malédictions", "Spell_Shadow_CurseOfTounges", 30, 30),
		A("strikes", "Remorseless Strikes", "Frappes impitoyables", "Ability_Warrior_SavageBlow", 2, 4, { who = {} }),
	},
	auras = { P("mark", "Mark of the Highlord", nil, "Mark of the Highlord on you", "Marque du généralissime sur vous", "Spell_Shadow_AntiShadow") },
})
B({ map = 814, module = "Mephistroth",
	abilities = { A("shards", "Shards phase", "Phase des éclats", "INV_Misc_Gem_Amethyst_01", 25, 120, { color = "red" }) },
	auras = { P("shackles", "Shackles of the Legion", nil, "Shackles - DON'T MOVE!", "Entraves : NE BOUGEZ PAS !", "INV_Belt_18") },
})
