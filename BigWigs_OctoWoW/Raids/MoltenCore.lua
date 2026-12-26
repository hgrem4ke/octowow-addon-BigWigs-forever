local _, ns = ...

do
ns.NewBoss({
	module = "Lucifron", encounter = 663, npcs = {12118},
	abilities = {
		{ key = "curse", en = "Lucifron's Curse", fr = "Malédiction de Lucifron", icon = "Spell_Shadow_BlackPlague", spells = {19703}, first = 20, cd = 15, color = "orange", who = { MAGE = true, DRUID = true } },
		{ key = "doom", en = "Impending Doom", fr = "Malheur imminent", icon = "Spell_Shadow_NightOfTheDead", spells = {19702}, first = 10, cd = 20, color = "red", who = { PRIEST = true, PALADIN = true } },
		-- irrégulier ensuite : seule la première barre est fiable
		{ key = "mc", en = "Dominate Mind", fr = "Domination mentale", icon = "Spell_Shadow_ShadowWordDominate", spells = {20604}, first = 10.5, color = "red", sound = "alarm" },
		{ key = "shock", en = "Shadow Shock", fr = "Horion d'ombre", icon = "Spell_Shadow_ShadowBolt", spells = {19460}, first = 4.9, cd = 6, who = {} },
	},
})
end

do
ns.NewBoss({
	module = "Magmadar", signals = { emote = "frenzy" }, encounter = 664, npcs = {11982},
	abilities = {
		{ key = "panic", en = "Panic", fr = "Panique", icon = "Spell_Shadow_DeathScream", spells = {19408}, first = 10, cd = 30, color = "red", sound = "alert" },
		{ key = "frenzy", en = "Frenzy", fr = "Frénésie", icon = "Ability_Druid_ChallangingRoar", spells = {19451}, first = 15, cd = 19, color = "orange", sound = "alarm", who = { HUNTER = true } },
	},
})
end

do
ns.NewBoss({
	module = "Gehennas", encounter = 665, npcs = {12259},
	abilities = {
		{ key = "curse", en = "Gehennas' Curse", fr = "Malédiction de Gehennas", icon = "Spell_Shadow_BlackPlague", spells = {19716}, first = 5, cd = 25, color = "orange", who = { MAGE = true, DRUID = true } },
	},
	auras = {
		{ key = "rain", spell = "Rain of Fire", en = "Rain of Fire on you - move!", fr = "Pluie de feu sur vous : bougez !", icon = "Spell_Shadow_RainOfFire" },
	},
})
end

do
ns.NewBoss({
	module = "Garr", encounter = 666, npcs = {12057},
	abilities = {
		{ key = "pulse", en = "Antimagic Pulse", fr = "Pulsation antimagie", spell = "Antimagic Pulse", icon = "Spell_Holy_DispelMagic", spells = {19492}, first = 15, cd = 20, color = "yellow" },
	},
})
end

do
ns.NewBoss({
	module = "Baron Geddon", fr = "Baron Geddon", encounter = 668, npcs = {12056},
	abilities = {
		{ key = "bomb", en = "Living Bomb", fr = "Bombe vivante", icon = "INV_Enchant_EssenceAstralSmall", spells = {20475}, first = 15.5, cd = 12, color = "orange" },
		{ key = "inferno", en = "Inferno", fr = "Inferno", icon = "Spell_Fire_Incinerate", spells = {19695}, first = 18, cd = 18, cast = 8, color = "red", sound = "alarm" },
		{ key = "ignite", en = "Ignite Mana", fr = "Enflammer le mana", spell = "Ignite Mana", icon = "Spell_Fire_Incinerate", spells = {19659}, first = 10, cd = 25 },
	},
	auras = {
		{ key = "bombme", spell = "Living Bomb", en = "YOU are the bomb - run out!", fr = "Vous êtes la BOMBE : sortez !", icon = "INV_Enchant_EssenceAstralSmall" },
	},
})
end

do
ns.NewBoss({
	module = "Shazzrah", encounter = 667, npcs = {12264},
	abilities = {
		{ key = "counterspell", en = "Counterspell", fr = "Contresort", icon = "Spell_Frost_IceShock", spells = {19715}, first = 14, cd = 16, color = "red", sound = "alarm", who = { MAGE = true, PRIEST = true, WARLOCK = true, DRUID = true, SHAMAN = true, PALADIN = true } },
		{ key = "curse", en = "Shazzrah's Curse", fr = "Malédiction de Shazzrah", icon = "Spell_Shadow_AntiShadow", spells = {19713}, first = 10, cd = 20, color = "orange", who = { MAGE = true, DRUID = true } },
		{ key = "deaden", en = "Deaden Magic", fr = "Amortir la magie", spell = "Deaden Magic", icon = "Spell_Holy_SealOfSalvation", spells = {19714}, first = 4.5, cd = 10, who = { PRIEST = true, SHAMAN = true } },
		{ key = "blink", en = "Blink", fr = "Transfert", icon = "Spell_Arcane_Blink", spells = {21655}, first = 25, cd = 30, color = "yellow", sound = "long" },
	},
})
end

do
ns.NewBoss({
	module = "Sulfuron Harbinger", showAdds = true, fr = "Messager de Sulfuron", encounter = 669, npcs = {12098},
	abilities = {
		{ key = "hand", en = "Hand of Ragnaros", fr = "Main de Ragnaros", icon = "Spell_Fire_Fireball02", spells = {19780}, first = 6, cd = 14 },
		{ key = "spear", en = "Flame Spear", fr = "Lance de flammes", icon = "Spell_Fire_FlameBlades", spells = {19781}, first = 2, cd = 14, who = {} },
		{ key = "inspire", en = "Inspire", fr = "Inspiration", icon = "Ability_Warrior_BattleShout", spells = {19779}, first = 12, cd = 22.9, color = "orange" },
		{ key = "mending", en = "Dark Mending", fr = "Soins sombres - interrompez !", spell = "Dark Mending", icon = "Spell_Shadow_ChillTouch", spells = {19775}, cast = 2, color = "red", sound = "alarm" },
	},
})
end

do
ns.NewBoss({
	module = "Golemagg the Incinerator", fr = "Golemagg l'Incinérateur", encounter = 670, npcs = {11988},
	abilities = {
		{ key = "pyro", en = "Pyroblast", fr = "Explosion pyrotechnique", icon = "Spell_Fire_Fireball02", spells = {20228}, who = {} },
	},
	auras = {
		{ key = "splash", spell = "Magma Splash", stacks = 5, en = "5+ Magma Splash - back off!", fr = "5+ Éclaboussures de magma : reculez !", icon = "Spell_Fire_Immolation" },
	},
	extras = {
		{ key = "soon", en = "Enrage soon (30%)", fr = "Enrager bientôt (30 %)", icon = "Ability_Druid_ChallangingRoar" },
		{ key = "enrage", en = "Enrage - Earthquake!", fr = "Enragé : séisme !", icon = "Spell_Nature_Earthquake" },
	},
	health = { { at = 30, key = "soon" }, { at = 25, key = "enrage" } },
})
end

do
ns.NewBoss({
	module = "Majordomo Executus", fr = "Chambellan Executus", encounter = 671, npcs = {12018},
	abilities = {
		-- bouclier de dégâts ou renvoi de la magie : un des deux toutes les 30 s
		{ key = "reflect", en = "Reflection", fr = "Renvoi", icon = "Spell_Frost_FrostWard", spells = {20619, 21075}, first = 30, cd = 30, color = "red", sound = "alarm" },
		{ key = "teleport", en = "Teleport", fr = "Téléportation", spell = "Teleport", icon = "Spell_Arcane_Blink", first = 10 },
	},
	yells = {
		{ "Impossible! Stay your attack, mortals... I submit!", function(mod) ns.Win(mod) end },
	},
})
end

do
local function submerge(mod)
	if not mod:IsEngaged() then return end
	ns.Restart(mod, "wrath")
	ns.Alert(mod, "submerge", "orange", "long")
	mod:CDBar("emerge", 90, mod.L.emerge, mod.icons.emerge)
	mod:ScheduleCallback("emerge", 90, function()
		ns.Alert(mod, "emerge", "yellow", "long")
		ns.Restart(mod, "wrath", 24)
	end)
end

ns.NewBoss({
	module = "Ragnaros", encounter = 672, npcs = {11502},
	abilities = {
		{ key = "wrath", en = "Wrath of Ragnaros (knockback)", fr = "Colère de Ragnaros (projection)", spell = "Wrath of Ragnaros", icon = "Spell_Fire_SoulBurn", spells = {20566}, first = 24, cd = 27, color = "red", sound = "alert" },
	},
	auras = {
		{ key = "fire", spell = "Elemental Fire", en = "Elemental Fire on you!", fr = "Feu élémentaire sur vous !", icon = "Spell_Fire_Fireball02" },
	},
	onEngage = function(mod) mod:StopBar(mod.L.start) end,
	extras = {
		{ key = "start", en = "Ragnaros attackable", fr = "Ragnaros attaquable", icon = "Spell_Fire_Incinerate" },
		{ key = "submerge", en = "Submerge - kill the Sons", fr = "Immersion : tuez les Fils", icon = "Spell_Fire_Volcano" },
		{ key = "emerge", en = "Emerge", fr = "Émergence", icon = "Spell_Fire_Volcano" },
		{ key = "blast", en = "Magma Blast - get in melee!", fr = "Explosion de magma : au corps à corps !", icon = "Spell_Fire_Fireball02" },
	},
	yells = {
		{ "Imprudent whelps!", function(mod) mod:Bar("start", 84.3, mod.L.start, mod.icons.start) end },
		{ "Behold Ragnaros, the Firelord!", function(mod) mod:Bar("start", 69.0, mod.L.start, mod.icons.start) end },
		{ "TOO SOON! YOU HAVE AWAKENED ME", function(mod) mod:Bar("start", 55.7, mod.L.start, mod.icons.start) end },
		{ "These mortal infidels, my lord!", function(mod) mod:Bar("start", 42.3, mod.L.start, mod.icons.start) end },
		{ "FOOL! YOU ALLOWED THESE INSECTS", function(mod) mod:Bar("start", 34.1, mod.L.start, mod.icons.start) end },
		{ "NOW FOR YOU, INSECTS!", function(mod) mod:Bar("start", 10.2, mod.L.start, mod.icons.start) end },
		{ "TASTE THE FLAMES OF SULFURON!", function(mod) if mod:IsEngaged() then ns.Detected(mod, "wrath") end end },
		{ "COME FORTH, MY SERVANTS!", submerge },
		{ "YOU CANNOT DEFEAT THE LIVING FLAME!", submerge },
		{ "MY PATIENCE IS DWINDLING!", function(mod) if mod:IsEngaged() then ns.Alert(mod, "blast", "red", "alarm") end end },
	},
})
end

do
ns.NewBoss({
	module = "Incindis",
	abilities = {
		{ key = "stomp", en = "Quaking Stomp + Fire Nova", fr = "Piétinement + Nova de feu", spell = "Quaking Stomp", icon = "Spell_Fire_SealOfFire", first = 28, cd = 28, length = 4.6, color = "red", sound = "alert" },
	},
	extras = {
		{ key = "eggs", en = "Eggs! Kill them within 10s", fr = "Œufs ! Tuez-les en moins de 10 s", icon = "INV_Egg_03" },
	},
	health = { { at = 50, key = "eggs" } },
})
end

do
ns.NewBoss({
	module = "Twin Golems", fr = "Golems jumeaux", names = {"Smoldaris", "Basalthar"},
	abilities = {
		{ key = "slam", en = "Crushing Slam", fr = "Heurt écrasant", spell = "Crushing Slam", icon = "Ability_Warrior_PunishingBlow", first = 14, cd = 16 },
		{ key = "gout", en = "Gout of Flame", fr = "Jet de flammes", spell = "Gout of Flame", icon = "Spell_Fire_Fire", first = 12.5, cd = 11.5, channel = true, color = "orange" },
		{ key = "bulwark", en = "Molten Bulwark - switch target", fr = "Rempart de lave : changez de cible", spell = "Molten Bulwark", icon = "Spell_Fire_FireArmor", color = "red", sound = "alarm" },
	},
})
end

do
ns.NewBoss({
	module = "Sorcerer-Thane Thaurissan", signals = { raidemote = "rune" }, fr = "Thane-sorcier Thaurissan",
	abilities = {
		{ key = "rune", en = "Next rune", fr = "Prochaine rune", icon = "Spell_Shadow_Teleport", first = 20, cd = 20.5 },
	},
	auras = {
		{ key = "detonation", spell = "Rune of Detonation", en = "Rune of Detonation - move away!", fr = "Rune de détonation : écartez-vous !", icon = "Spell_Shadow_Teleport" },
		{ key = "combustion", spell = "Rune of Combustion", en = "Rune of Combustion on you!", fr = "Rune de combustion sur vous !", icon = "Spell_Fire_SealOfFire" },
		{ key = "power", spell = "Rune of Power", en = "Rune of Power on you", fr = "Rune de puissance sur vous", icon = "Spell_Holy_SealOfWrath" },
	},
})
end
