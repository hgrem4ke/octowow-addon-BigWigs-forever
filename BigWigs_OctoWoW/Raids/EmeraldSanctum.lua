local _, ns = ...
local B, A, P, X = ns.NewBoss, ns.A, ns.P, ns.X
local Say, SayBar, SayCast, SayWin = ns.Say, ns.SayBar, ns.SayCast, ns.SayWin

B({ map = 807, module = "Erennius",
	abilities = {
		A("howl", "Howl of Erennius", "Hurlement d'Erennius", "Spell_Shadow_PsychicScream", 37, 23),
		A("wail", "Wail of Erennius", "Complainte d'Erennius", "Spell_Shadow_DeathScream", nil, 26, { cast = 6, color = "red", sound = "alarm" }),
	},
})
B({ map = 807, module = "Solnius",
	abilities = {},
	extras = { X("awake", "Solnius awakens", "Solnius s'éveille", "Spell_Nature_Sleep") },
	yells = { Say("You think you can interfere with my eternal duty", "awake"), Say("You will not disturb the Awakener", "awake") },
})
