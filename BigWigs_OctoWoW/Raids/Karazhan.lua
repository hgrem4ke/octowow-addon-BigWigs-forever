local _, ns = ...
local B, A, P, X = ns.NewBoss, ns.A, ns.P, ns.X
local Say, SayBar, SayCast, SayWin = ns.Say, ns.SayBar, ns.SayCast, ns.SayWin

B({ map = 532, module = "Brood Queen Araxxna", signals = { yell = function(mod, time) if time > 10 then ns.Detected(mod, "eggs", true) end end }, names = {"Brood Queen Araxxna"},
	abilities = {
		A("volley", "Poison Bolt Volley", "Volée de poison", "Spell_Nature_CorrosiveBreath", 9, 10),
		A("eggs", "Eggs", "Œufs", "INV_Egg_03", 30, 30, { color = "red" }),
	},
	yells = { SayCast("My minions shall consume you", "eggs") },
})
B({ map = 532, module = "Clawlord Howlfang", names = {"Clawlord Howlfang"},
	abilities = { A("curse", "Curse", "Malédiction", "Spell_Shadow_CurseOfTounges", 50, 48) },
	auras = { P("presence", "Terrifying Presence", nil, "4+ Terrifying Presence - out!", "4+ Présence terrifiante : sortez !", "Spell_Shadow_PsychicScream", 4) },
})
B({ map = 532, module = "Grizikil",
	abilities = {
		A("wave", "Flame Wave", "Vague de flammes", "Spell_Fire_Fire", 30, 28),
		A("rain", "Grellkin Rain of Fire", "Pluie de feu", "Spell_Shadow_RainOfFire", 14, 12, { cast = 3, color = "red" }),
	},
})
B({ map = 532, module = "Lord Blackwald II", signals = { yell = function(mod) if ns.Near(mod, "summon", 12) then ns.Detected(mod, "summon", true) end end }, names = {"Lord Blackwald II"},
	abilities = {
		A("summon", "Shadowbane add", "Renfort Plaie-d'ombre", "Spell_Shadow_SummonFelHunter", 31, 45),
		A("boon", "Blackwalds Boon", "Don de Blackwald", "Spell_Shadow_SealOfKings", 19.5, 25),
		A("soul", "Empowered Soul", "Âme renforcée", "Spell_Shadow_Haunting", 28, 30, { color = "red" }),
		A("storm", "Reaver Storm", "Tempête du ravageur", "Ability_Whirlwind", nil, nil, { cast = 1.5 }),
	},
	auras = { P("soulme", "Empowered Soul", nil, "Empowered Soul on you!", "Âme renforcée sur vous !", "Spell_Shadow_Haunting") },
	yells = { SayCast("I call upon the Scythe of Elune", "summon") },
})
B({ map = 532, module = "Moroes",
	abilities = {
		A("dust", "Glittering Dust", "Poussière scintillante", "INV_Misc_Dust_01", 20, 22),
		A("bomb", "Smoke Bomb", "Bombe fumigène", "Spell_Shadow_GatherShadows", 15, 16),
		A("reflect", "Reflection", "Renvoi des sorts - stop !", "Spell_Frost_FrostWard", nil, nil, { color = "red", sound = "alarm" }),
	},
})
B({ map = 532, module = "Dark Rider Champion",
	abilities = { A("storm", "Reaver Storm", "Tempête du ravageur", "Ability_Whirlwind", 5.5, 8, { cast = 1.5 }) },
})
