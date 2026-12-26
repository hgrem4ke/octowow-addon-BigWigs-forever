local _, ns = ...
local B, A, P, X = ns.NewBoss, ns.A, ns.P, ns.X
local Say, SayBar, SayCast, SayWin = ns.Say, ns.SayBar, ns.SayCast, ns.SayWin

B({ map = 819, module = "Karrsh the Sentinel", names = {"Karrsh the Sentinel"},
	abilities = { A("roar", "Furious Roar", "Rugissement furieux", "Ability_Druid_DemoralizingRoar", 12, 12) },
	auras = { P("seed", "Seed of Corruption", nil, "Seed of Corruption on you!", "Graine de corruption sur vous !", "Spell_Shadow_SeedOfDestruction") },
})
B({ map = 819, module = "Archdruid Kronn", names = {"Archdruid Kronn"}, also = {"Dreamform of Kronn"},
	abilities = { A("body", "Return to Body", "Retour au corps", "Spell_Nature_Sleep", nil, nil, { cast = 10 }) },
	auras = { P("fever", "Dream Fever", nil, "Dream Fever on you", "Fièvre onirique sur vous", "Spell_Nature_NullifyDisease") },
})
B({ map = 819, module = "Loktanag the Vile", names = {"Loktanag the Vile"},
	abilities = { A("secretion", "Infected Secretion", "Sécrétion infectée", "INV_Misc_Slime_01", 12, 13) },
})
B({ map = 819, module = "Chieftain Partath", names = {"Chieftain Partath"},
	abilities = { A("shade", "Shade of the Withermaw", "Ombre des Mort-bois", "Spell_Shadow_Twilight", nil, 52) },
})
B({ map = 819, module = "Peroth'arn",
	abilities = { A("absorb", "Nightmarish Absorption", "Absorption cauchemardesque", "Spell_Shadow_AntiMagicShell", nil, nil, { color = "red", sound = "alarm" }) },
})
B({ map = 819, module = "Selenaxx Foulheart", names = {"Selenaxx Foulheart"},
	abilities = { A("rain", "Rain of Destruction", "Pluie de destruction", "Spell_Shadow_RainOfFire", 10, 10) },
	auras = { P("rainme", "Rain of Destruction", nil, "Rain of Destruction - move!", "Pluie de destruction : bougez !", "Spell_Shadow_RainOfFire") },
})
B({ map = 819, module = "Ursol",
	abilities = {
		A("blessing", "Blessing of the Bear God", "Bénédiction du dieu-ours", "Ability_Druid_CatForm", 92, 92),
		A("roar", "Roar of Terror", "Rugissement de terreur", "Spell_Shadow_PsychicScream", nil, nil, { cast = 5, color = "red" }),
	},
})
-- Ces deux boss annoncent leur cible par une emote : son texte, avec le nom du
-- joueur visé, est affiché tel quel.
B({ map = 819, module = "Ormanos the Cracked", signals = { raidemote = function(mod) ns.Alert(mod, "charge", "red", "warning") end },
	extras = { X("charge", "Charge - target stacks with ranged!", "Charge : la cible se packe avec les distants !", "Ability_Warrior_Charge") },
})
B({ map = 819, module = "Rotgrowl", signals = { raidemote = function(mod) ns.Alert(mod, "bolt", "red", "warning") end },
	extras = { X("bolt", "Flaming Bolt - target stacks in melee!", "Trait enflammé : la cible se packe au corps à corps !", "Spell_Fire_Fireball02") },
})
