local _, ns = ...
local B, A, P, X = ns.NewBoss, ns.A, ns.P, ns.X
local Say, SayBar, SayCast, SayWin = ns.Say, ns.SayBar, ns.SayCast, ns.SayWin

local dragon = function() return
	A("buffet", "Wing Buffet", "Frappe des ailes", "INV_Misc_MonsterScales_14", 30, 29, { cast = 1 }),
	A("shadowflame", "Shadow Flame", "Flamme d'ombre", "Spell_Fire_Incinerate", 16, 14, { cast = 2, color = "red", sound = "alarm" })
end

B({ module = "Razorgore the Untamed", signals = { emote = function(mod, time) if time > 60 then ns.RazorgoreFree(mod) end end }, fr = "Tranchetripe l'Indompté", zone = 469, npcs = {12435}, names = {"Razorgore the Untamed"}, also = {"Grethok the Controller"},
	abilities = {
		A("adds", "Adds arrive", "Arrivée des renforts", "Spell_Holy_PrayerOfHealing", 46),
		A("volley", "Fireball Volley", "Volée de boules de feu", "Spell_Fire_FlameBolt", nil, 17, { cast = 2, sole = true, color = "red" }),
		A("conflag", "Conflagration", "Conflagration", "Spell_Fire_Incinerate", nil, 19),
		A("stomp", "War Stomp", "Choc martial", "Ability_WarStomp", nil, 30),
	},
	auras = { P("egg", "Mind Exhaustion", nil, "Mind Exhaustion on you", "Épuisement mental sur vous", "Spell_Shadow_Teleport") },
	extras = { X("p3", "Phase 3", "Phase 3", "INV_Misc_Head_Dragon_01") },
	yells = { { "power of the orb", function(mod) if mod:IsEngaged() then ns.RazorgoreFree(mod) end end } },
})
-- tous les œufs sont détruits : ses propres sorts ne commencent que maintenant
function ns.RazorgoreFree(mod)
	if mod.phase == 3 then return end
	mod.phase = 3
	ns.Alert(mod, "p3", "orange", "long")
	ns.Restart(mod, "adds")
	ns.Restart(mod, "conflag", 5)
	ns.Restart(mod, "stomp", 14)
end

B({ module = "Vaelastrasz the Corrupt", fr = "Vaelastrasz le Corrompu", zone = 469, npcs = {13020}, names = {"Vaelastrasz the Corrupt"},
	abilities = {
		A("adrenaline", "Burning Adrenaline", "Montée d'adrénaline", "INV_Gauntlets_03", 15, 15, { color = "red" }),
		A("breath", "Flame Breath", "Souffle de flammes", "Spell_Fire_Fire", 8, 7.5, { sole = true }),
		A("blaze", "Blaze of Glory", "Brasier de gloire (cumul)", "Spell_Fire_Incinerate", 15, 15),
		A("nova", "Fire Nova", "Nova de feu", "Spell_Fire_SealOfFire", 2, 3, { who = {} }),
	},
	auras = { ns.SelfAura(P("bomb", "Burning Adrenaline", "Montée d'adrénaline", "YOU are burning - move out!", "Adrénaline sur VOUS : écartez-vous !", "INV_Gauntlets_03")) },
})

-- Labo d'alchimie. Ton'Raka vise un joueur et charge 8 s plus tard, encore et encore
-- jusqu'à percuter un pilier : d'ici là, le boss subit 80 % de dégâts en moins.
B({ module = "Ezzel Darkbrewer", fr = "Ezzel Darkbrewer", zone = 469, names = {"Ezzel Darkbrewer"}, also = {"Ton'Raka"},
	abilities = {
		A("charge", "Charge (target: behind a pillar)", "Charge (cible : derrière un pilier)", "Ability_Mount_MountainRam", nil, nil, { cast = 8, color = "red", sound = "alarm" }),
	},
	auras = {
		P("acid", "Acid Bomb", nil, "ACID - move!", "ACIDE : bougez !", "Ability_Creature_Poison_06"),
		P("fire", "Alchemist's Fire", nil, "Alchemist's Fire - leave the raid!", "Feu d'alchimiste : sortez du raid !", "INV_Potion_33"),
	},
	extras = {
		X("soon", "Charge soon!", "Charge imminente !", "Ability_Mount_MountainRam"),
		X("tongues", "Transmute soon - Curse of Tongues!", "Transmutation proche : malédiction des langages !", "Spell_Shadow_CurseOfTounges"),
		X("transmute", "TRANSMUTE - KILL THE BOSS!", "TRANSMUTATION : TUEZ LE BOSS !", "Spell_Holy_HarmUndeadAura"),
	},
	health = { { at = 84, key = "soon" }, { at = 59, key = "soon" }, { at = 34, key = "soon" }, { at = 18, key = "tongues" } },
	signals = { raidemote = "charge" },
	yells = { { "begins charging", function(mod)
		if not mod:IsEngaged() then return end
		mod.signalAt.raidemote = GetTime()
		ns.Detected(mod, "charge", true)
	end } },
	-- Transmutation : longue incantation qu'aucune emote de charge n'accompagne
	onCast = function(mod, unit, started)
		mod:ScheduleCallback("transmute", 2.5, function()
			local charged = mod.signalAt.raidemote
			if charged and math.abs(charged - started) < 2 then return end
			local ok, bar = pcall(mod.UnitCastBarID, mod, unit)
			if ok and bar then
				ns.Alert(mod, "transmute", "red", "warning")
				mod:Bar("transmute", 5.5, mod.L.transmute, mod.icons.transmute)
			end
		end)
	end,
})

B({ module = "Broodlord Lashlayer", fr = "Seigneur des couvées Lashlayer", zone = 469, npcs = {12017}, names = {"Broodlord Lashlayer"},
	abilities = {
		A("ms", "Mortal Strike", "Frappe mortelle", "Ability_Warrior_SavageBlow", 25, 20),
		A("wave", "Blast Wave", "Vague explosive", "Spell_Holy_Excorcism_02", 20, 20),
		A("knock", "Knock Away", "Repousser", "INV_Gauntlets_05", 20, 12),
		A("serrated", "Serrated Wound", "Plaie dentelée", "Ability_Gouge", 20, 22),
	},
})

B({ module = "Firemaw", fr = "Gueule-de-feu", zone = 469, npcs = {11983}, names = {"Firemaw"},
	abilities = { dragon() },
	auras = { P("stacks", "Flame Buffet", nil, "5+ Flame Buffet - hide!", "5+ Frappe de flammes : cachez-vous !", "Spell_Fire_Fireball", 5) },
})
B({ module = "Ebonroc", fr = "Rochébène", zone = 469, npcs = {14601},
	abilities = { A("shadow", "Shadow of Ebonroc", "Ombre de Rochébène", "Spell_Shadow_GatherShadows", 8, 10, { color = "red" }), dragon() },
})
B({ module = "Flamegor", signals = { emote = "frenzy" }, fr = "Flamegor", zone = 469, npcs = {11981},
	abilities = { A("frenzy", "Frenzy", "Frénésie", "Ability_Druid_ChallangingRoar", 10, 10, { color = "orange", who = { HUNTER = true } }), dragon() },
})

B({ module = "Chromaggus", zone = 469, npcs = {14020},
	abilities = {
		A("breath", "Breath", "Souffle", "Spell_Arcane_PortalUnderCity", 30, 28, { color = "red", sound = "alarm" }),
		A("frenzy", "Frenzy", "Frénésie", "Ability_Druid_ChallangingRoar", 12, 15, { color = "orange", who = { HUNTER = true } }),
	},
	auras = { P("bronze", "Brood Affliction: Bronze", nil, "Bronze affliction - use sand!", "Affliction bronze : utilisez le sable !", "INV_Misc_Head_Dragon_Bronze") },
	extras = { X("vuln", "Vulnerability changed", "Vulnérabilité changée", "Spell_Arcane_PortalUnderCity"), X("enrage", "Enrage soon (20%)", "Enrager bientôt (20 %)", "Spell_Shadow_UnholyFrenzy") },
	yells = { Say("flinches as its skin shimmers", "vuln") },
	health = { { at = 22, key = "enrage" } },
})

local calls = {
	{ "Druid", "Druids", "Druides", "Druids and your silly shapeshifting" },
	{ "Hunter", "Hunters", "Chasseurs", "Hunters, why rely on your weapons" },
	{ "Mage", "Mages", "Mages", "Mages too?" },
	{ "Paladin", "Paladins", "Paladins", "Paladins, are you certain" },
	{ "Priest", "Priests", "Prêtres", "Priests! If you're going to keep" },
	{ "Rogue", "Rogues", "Voleurs", "Rogues? Stop hiding" },
	{ "Shaman", "Shamans", "Chamans", "Shamans, show me" },
	{ "Warlock", "Warlocks", "Démonistes", "Warlocks, you shouldn't" },
	{ "Warrior", "Warriors", "Guerriers", "Warriors, I know you can hit harder" },
}
local function landed(mod)
	mod.phase, mod.callAt = 2, GetTime()
	ns.Restart(mod, "volley")
	ns.Restart(mod, "shadowflame", 19.7)
	ns.Restart(mod, "fear", 18.5)
	ns.Restart(mod, "veil", 5)
	mod:CDBar("call", 26.5, mod.L.call, mod.icons.call)
end
-- Texte masqué en combat : l'ordre des cris suffit. Fin de phase 1, puis
-- l'atterrissage 13 s après, puis un appel de classe toutes les 24 à 35 s.
local function nefYell(mod, time, gap)
	if mod.phase == 1 then
		if gap and gap >= 10 and gap <= 17 and mod.landingAt then
			landed(mod)
		elseif time > 40 then
			mod.landingAt = GetTime()
			mod:CDBar("landing", 13, mod.L.landing, mod.icons.landing)
		end
	elseif GetTime() - mod.callAt >= 20 then
		mod.callAt = GetTime()
		mod:PlaySound("call", "warning")
		mod:CDBar("call", 30, mod.L.call, mod.icons.call)
	end
end
local nef = { module = "Nefarian", signals = { yell = nefYell },
	onEngage = function(mod) mod.landingAt, mod.callAt = nil, 0 end,
	auras = { P("callme", "Class call", nil, "CLASS CALL on you!", "APPEL DE CLASSE sur vous !", "Spell_Shadow_Charm") },
	 zone = 469, npcs = {11583}, names = {"Nefarian"}, also = {"Lord Victor Nefarius"},
	abilities = {
		A("volley", "Shadow Bolt Volley", "Volée de traits de l'ombre", "Spell_Shadow_ShadowBolt", 15, 15, { cast = 2 }),
		A("shadowflame", "Shadow Flame", "Flamme d'ombre", "Spell_Fire_Incinerate", nil, 17, { cast = 2, color = "red", sound = "alarm" }),
		A("fear", "Bellowing Roar", "Rugissement (peur)", "Spell_Shadow_PsychicScream", nil, 25, { cast = 1.5, color = "red" }),
		A("veil", "Veil of Shadow", "Voile de l'ombre", "Spell_Shadow_GatherShadows", nil, 10),
	},
	extras = { X("landing", "Nefarian lands", "Atterrissage de Nefarian", "INV_Misc_Head_Dragon_Black"),
		X("call", "Next class call", "Prochain appel de classe", "Spell_Shadow_Charm"),
		X("bones", "Bone constructs rise", "Les squelettes se relèvent", "INV_Misc_Bone_HumanSkull_01") },
	yells = {
		SayBar("Well done, my minions", "landing", 13),
		{ "BURN! You wretches!", function(mod) landed(mod) end },
		Say("Impossible! Rise my minions", "bones"),
	},
}
for _, c in ipairs(calls) do
	local key = "call" .. c[1]
	nef.extras[#nef.extras+1] = X(key, c[2] .. " called!", "Appel : " .. c[3] .. " !", "Spell_Shadow_Charm")
	nef.yells[#nef.yells+1] = { c[4], function(mod)
		ns.Alert(mod, key, "red", "alarm")
		mod:CDBar("call", 30, mod.L.call, mod.icons.call)
	end }
end
B(nef)
