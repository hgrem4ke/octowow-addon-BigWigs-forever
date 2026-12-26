local _, ns = ...
local B, A, P, X = ns.NewBoss, ns.A, ns.P, ns.X
local Say, SayBar, SayCast, SayWin = ns.Say, ns.SayBar, ns.SayCast, ns.SayWin

B({ module = "Kurinnaxx", zone = 509, npcs = {15348},
	abilities = {
		A("trap", "Sand Trap", "Piège de sable", "INV_Misc_Dust_02", 20, 20),
		A("enrage", "Enrage", "Enrager", "Spell_Shadow_UnholyFrenzy"),
	},
	auras = { P("trapme", "Sand Trap", nil, "Sand Trap on you!", "Piège de sable sur vous !", "INV_Misc_Dust_02"), P("wound", "Mortal Wound", "Blessure mortelle", "3+ Mortal Wound - swap!", "3+ Blessure mortelle : changez de tank !", "Ability_CriticalStrike", 3) },
})
local rajaxx = { module = "General Rajaxx", signals = { yell = function(mod, time) if time > 5 then ns.Alert(mod, "wave", "yellow", "long") end end }, fr = "Général Rajaxx", zone = 509, npcs = {15341}, names = {"General Rajaxx"},
	abilities = {
		A("crash", "Thundercrash", "Coup de tonnerre", "Ability_ThunderClap", 11, 24),
	},
	extras = { X("wave", "New wave", "Nouvelle vague", "Ability_Warrior_BattleShout") },
	yells = {},
}
for _, text in ipairs({ "Remember, Rajaxx, when I said", "The time of our retribution", "No longer will we wait behind", "Fear is for the enemy",
	"Staghelm will whimper", "Fandral! Your time has come", "Impudent fool! I will kill you" }) do
	rajaxx.yells[#rajaxx.yells+1] = { text, function(mod) ns.Alert(mod, "wave", "yellow", "long") end }
end
B(rajaxx)
B({ module = "Moam", signals = { emote = function(mod) ns.Alert(mod, "eruption", "red", "alarm") end }, zone = 509, npcs = {15340},
	abilities = { A("paralyze", "Stone form (adds)", "Forme de pierre (renforts)", "Spell_Shadow_UnsummonBuilding", 90, 180, { color = "red" }) },
	extras = { X("eruption", "Arcane Eruption soon!", "Éruption arcanique imminente !", "Spell_Nature_WispSplode") },
	yells = { Say("bristles with energy", "eruption") },
})
B({ module = "Buru the Gorger", signals = { emote = function(mod) ns.Alert(mod, "watch", "orange", "alarm") end }, fr = "Buru Grandgosier", zone = 509, npcs = {15370}, names = {"Buru the Gorger"},
	abilities = { A("dismember", "Dismember", "Démembrement", "Ability_BackStab", nil, 10, { who = {} }) },
	extras = { X("watch", "Buru has a new target", "Buru change de cible", "Ability_Hunter_SniperShot") },
	yells = { Say("sets eyes on", "watch") },
})
B({ module = "Ayamiss the Hunter", fr = "Ayamiss le Chasseur", zone = 509, npcs = {15369}, names = {"Ayamiss the Hunter"},
	abilities = { A("larva", "Next larva (sacrifice)", "Prochaine larve (sacrifice)", "Ability_Creature_Poison_05", 14, 14) },
	extras = { X("p2", "Phase 2 - on the ground", "Phase 2 : au sol", "Ability_Hunter_Pet_Wasp") },
	health = { { at = 70, key = "p2" } },
})
B({ module = "Ossirian the Unscarred", fr = "Ossirian l'Intouché", zone = 509, npcs = {15339}, names = {"Ossirian the Unscarred"},
	abilities = {
		A("supreme", "Strength of Ossirian", "Force d'Ossirian - cristal !", "Spell_Shadow_CurseOfTounges", 45, 45, { color = "red", sound = "alarm" }),
		A("stomp", "War Stomp", "Choc martial", "Ability_WarStomp", 25, 30),
		A("cyclone", "Enveloping Winds", "Vents enveloppants", "Spell_Nature_Cyclone", 20, 20),
	},
})
