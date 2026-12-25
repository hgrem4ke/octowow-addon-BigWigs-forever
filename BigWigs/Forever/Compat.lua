-- BigWigs (Pepo) sur le client OctoWoW Forever : couche de compatibilite 1.12.
-- Chaque fichier de l'addon s'execute dans cet environnement prive, pour ne pas
-- remplacer de fonctions globales de Blizzard (ce qui bloquerait l'interface).
local ADDON, ns = ...
local G = _G
local env = {}
ns.env = env
ns.stats = { badEvents = {}, secretDropped = 0, syncs = 0, senders = {} }

local scriptVars = { this = true, event = true }
for i = 1, 11 do scriptVars["arg" .. i] = true end

local issecret = G.issecretvalue or function() return false end
env.issecret = issecret
local function clean(v, fallback) if issecret(v) then return fallback end return v end
env.clean = clean

-- Les bibliotheques Ace lisent des chemins au format 1.12 (Interface\AddOns\...:ligne:).
-- Le client moderne les ecrit [Interface/AddOns/...]:ligne: ; on les retraduit.
env.debugstack = function(start, top, bottom)
	start = (type(start) == "number" and start or 1) + 1
	local s
	if top then s = G.debugstack(start, top, bottom or 0) else s = G.debugstack(start) end
	s = (s or ""):gsub("%[(Interface[^%]\n]*)%]:", "%1:"):gsub("/", "\\")
	return s
end

-- ---------------------------------------------------------------- Lua 5.0
env.getglobal = function(n) return env[n] end
env.setglobal = function(n, v) env[n] = v end
env.table = setmetatable({
	getn = function(t) return #t end,
	setn = function() end,
}, { __index = G.table })
env.string = setmetatable({ gfind = G.string.gmatch }, { __index = G.string })
env.math = setmetatable({ mod = math.fmod }, { __index = G.math })
env.mod = math.fmod
env.getn = function(t) return #t end
env.gcinfo = G.gcinfo or function() return collectgarbage("count") end

-- ---------------------------------------------------------------- evenements
local function run(fn, self, ev, ...)
	local oThis, oEvent = rawget(env, "this"), rawget(env, "event")
	local old = {}
	for i = 1, 11 do old[i] = rawget(env, "arg" .. i) end
	local n = select("#", ...)
	rawset(env, "this", self or oThis)
	if ev ~= nil then rawset(env, "event", ev) end
	for i = 1, 11 do
		local v
		if i <= n then v = clean((select(i, ...))) end
		rawset(env, "arg" .. i, v)
	end
	local ok, err = pcall(fn)
	rawset(env, "this", oThis)
	rawset(env, "event", oEvent)
	for i = 1, 11 do rawset(env, "arg" .. i, old[i]) end
	if not ok then G.geterrorhandler()(err) end
end

local me
local function wrapScript(name, fn)
	if type(fn) ~= "function" then return fn end
	if name == "OnEvent" then
		return function(self, ev, ...)
			if ev and ev:find("^CHAT_MSG") then
				-- texte illisible (valeur secrete) : on ignore l'evenement
				if issecret((...)) then ns.stats.secretDropped = ns.stats.secretDropped + 1 return end
				if ev == "CHAT_MSG_ADDON" then
					local prefix, text, channel, sender = ...
					if issecret(sender) then return end
					sender = sender and sender:match("^[^%-]+") or sender
					me = me or G.UnitName("player")
					if sender == me then return end -- deja traite localement
					if prefix == "BigWigs" then
						ns.stats.syncs = ns.stats.syncs + 1
						ns.stats.senders[sender] = (ns.stats.senders[sender] or 0) + 1
					end
					return run(fn, self, ev, prefix, text, channel, sender)
				end
			end
			return run(fn, self, ev, ...)
		end
	elseif name == "OnUpdate" or name == "OnMouseWheel" or name == "OnClick" or name == "OnSizeChanged"
		or name == "OnValueChanged" or name == "OnMouseDown" or name == "OnMouseUp" or name == "OnDragStart"
		or name == "OnReceiveDrag" or name == "OnChar" or name == "OnTextChanged" then
		return function(self, ...) return run(fn, self, nil, ...) end
	end
	return function(self) return run(fn, self, nil) end
end

local function texturePatch(tex)
	local set = tex.SetTexture
	tex.SetTexture = function(self, a, b, c, d, ...)
		if type(a) == "number" and type(b) == "number" then
			return self:SetColorTexture(a, b, c or 0, d or 1)
		end
		return set(self, a, b, c, d, ...)
	end
	tex.SetGradientAlpha = function(self, dir, r1, g1, b1, a1, r2, g2, b2, a2)
		if self.SetGradient and G.CreateColor then
			self:SetGradient(dir, G.CreateColor(r1, g1, b1, a1), G.CreateColor(r2, g2, b2, a2))
		end
	end
	return tex
end

local function fontPatch(fs)
	local set = fs.SetFont
	if set then
		fs.SetFont = function(self, path, size, flags) return set(self, path, size, flags or "") end
	end
	return fs
end

-- cles ajoutees sur les cadres : a conserver quand une bibliotheque recycle un bouton
env.BWForeverKeep = { SetScript = true, HookScript = true, RegisterEvent = true, UnregisterEvent = true,
	CreateTexture = true, CreateFontString = true, SetMinResize = true, SetMaxResize = true, SetFont = true,
	SetPlayerBuff = true }

local function patch(f)
	local setScript, getScript, hookScript = f.SetScript, f.GetScript, f.HookScript
	if setScript then
		f.SetScript = function(self, name, fn) return setScript(self, name, wrapScript(name, fn)) end
	end
	if hookScript then
		f.HookScript = function(self, name, fn) return hookScript(self, name, wrapScript(name, fn)) end
	end
	local reg = f.RegisterEvent
	if reg then
		f.RegisterEvent = function(self, ev)
			local ok = pcall(reg, self, ev)
			if not ok then ns.stats.badEvents[ev] = true end
		end
	end
	local unreg = f.UnregisterEvent
	if unreg then f.UnregisterEvent = function(self, ev) pcall(unreg, self, ev) end end
	local ct = f.CreateTexture
	if ct then f.CreateTexture = function(self, ...) return texturePatch(ct(self, ...)) end end
	local cf = f.CreateFontString
	if cf then f.CreateFontString = function(self, ...) return fontPatch(cf(self, ...)) end end
	f.SetMinResize = function(self, w, h)
		if self.SetResizeBounds then self:SetResizeBounds(w, h) end
	end
	f.SetMaxResize = function() end
	return fontPatch(f)
end

env.CreateFrame = function(kind, name, parent, template, id)
	if template and template ~= "" then
		template = template .. ",BackdropTemplate"
	else
		template = "BackdropTemplate"
	end
	local f = patch(G.CreateFrame(kind, name, parent, template, id))
	if kind == "GameTooltip" and not f.SetPlayerBuff then
		f.SetPlayerBuff = function(self, i)
			if not i or i < 0 then return end
			if i >= 1000 then pcall(self.SetUnitDebuff, self, "player", i - 999)
			else pcall(self.SetUnitBuff, self, "player", i + 1) end
		end
	end
	return f
end

-- ---------------------------------------------------------------- groupe
env.GetNumRaidMembers = function() return G.IsInRaid() and G.GetNumGroupMembers() or 0 end
env.GetNumPartyMembers = function() return G.GetNumSubgroupMembers() end
env.IsRaidLeader = function() return G.IsInRaid() and G.UnitIsGroupLeader("player") and true or false end
env.IsRaidOfficer = function() return G.IsInRaid() and G.UnitIsGroupAssistant("player") and true or false end
env.IsPartyLeader = function() return G.UnitIsGroupLeader("player") and true or false end
env.UnitIsPartyLeader = function(u) return G.UnitIsGroupLeader(u) end

-- ---------------------------------------------------------------- unites
env.UnitName = function(u) if not u then return nil end local n = G.UnitName(u) return clean(n) end
env.UnitHealthMax = function(u) return clean(G.UnitHealthMax(u), 100) end
env.UnitHealth = function(u)
	local v = G.UnitHealth(u)
	if issecret(v) then return env.UnitHealthMax(u) end
	return v
end
env.UnitMana = function(u) return clean(G.UnitPower(u), 0) end
env.UnitManaMax = function(u) return clean(G.UnitPowerMax(u), 1) end
for _, n in ipairs({ "UnitExists", "UnitAffectingCombat", "UnitIsDead", "UnitIsDeadOrGhost",
	"UnitIsUnit", "UnitIsPlayer", "UnitIsEnemy", "UnitIsFriend", "UnitIsCharmed", "UnitPlayerControlled" }) do
	env[n] = function(...) return clean(G[n](...), false) end
end
env.CheckInteractDistance = function(u, i)
	if G.InCombatLockdown() then return false end
	local ok, r = pcall(G.CheckInteractDistance, u, i)
	return ok and clean(r, false)
end

local function aura(unit, i, filter)
	if not (G.C_UnitAuras and G.C_UnitAuras.GetAuraDataByIndex) then return end
	local ok, a = pcall(G.C_UnitAuras.GetAuraDataByIndex, unit, i, filter)
	if not ok or not a or issecret(a) then return end
	return a
end
env.UnitBuff = function(u, i)
	local a = aura(u, i, "HELPFUL")
	if a then return clean(a.icon), clean(a.applications, 0), clean(a.spellId) end
end
env.UnitDebuff = function(u, i)
	local a = aura(u, i, "HARMFUL")
	if a then return clean(a.icon), clean(a.applications, 0), clean(a.dispelName) end
end
-- GetPlayerBuff (indices 1.12 a partir de 0)
local buffs, nextId = {}, 0
env.GetPlayerBuff = function(i, filter)
	local f = (filter and filter:find("HARMFUL")) and "HARMFUL" or "HELPFUL"
	if not aura("player", i + 1, f) then return -1, 0 end
	local id = (f == "HARMFUL" and 1000 or 0) + i
	return id, 0
end
local function pbuff(id)
	if not id or id < 0 then return end
	if id >= 1000 then return aura("player", id - 999, "HARMFUL") end
	return aura("player", id + 1, "HELPFUL")
end
env.GetPlayerBuffTexture = function(id) local a = pbuff(id) return a and clean(a.icon) end
env.GetPlayerBuffApplications = function(id) local a = pbuff(id) return a and clean(a.applications, 0) or 0 end
env.GetPlayerBuffDispelType = function(id) local a = pbuff(id) return a and clean(a.dispelName) end
env.GetPlayerBuffID = function(id) local a = pbuff(id) return a and clean(a.spellId) end
env.GetPlayerBuffTimeLeft = function(id)
	local a = pbuff(id)
	local e = a and clean(a.expirationTime, 0) or 0
	return e > 0 and math.max(0, e - G.GetTime()) or 0
end
env.CancelPlayerBuff = function() end

-- ---------------------------------------------------------------- addons / sorts / objets
local CA = G.C_AddOns or G
for _, n in ipairs({ "GetAddOnMetadata", "GetAddOnInfo", "GetNumAddOns", "IsAddOnLoaded",
	"IsAddOnLoadOnDemand", "LoadAddOn", "EnableAddOn", "DisableAddOn", "GetAddOnDependencies" }) do
	env[n] = CA[n]
end
env.GetSpellName = function(i, book)
	if G.GetSpellBookItemName then return G.GetSpellBookItemName(i, book) end
	if G.C_SpellBook then
		local ok, n, sub = pcall(G.C_SpellBook.GetSpellBookItemName, i, 0)
		if ok then return n, sub end
	end
end
env.BOOKTYPE_SPELL = G.BOOKTYPE_SPELL or "spell"
env.GetSpellCooldown = function() return 0, 0, 1 end
env.GetItemQualityColor = G.GetItemQualityColor or (G.C_Item and G.C_Item.GetItemQualityColor)
env.GetContainerItemLink = G.C_Container and G.C_Container.GetContainerItemLink or G.GetContainerItemLink
env.GetPlayerMapPosition = G.GetPlayerMapPosition or function() return 0, 0 end
env.SetMapToCurrentZone = function() end
env.GetMouseFocus = G.GetMouseFocus or function() local t = G.GetMouseFoci and G.GetMouseFoci() return t and t[1] end

-- actions protegees sur ce client : un addon ne peut plus les faire
for _, n in ipairs({ "TargetByName", "TargetUnit", "TargetLastTarget", "ClearTarget", "CastSpellByName",
	"CastPetAction", "SpellStopCasting", "CastSpell" }) do
	env[n] = function() end
end

local function safe(fn) return function(...) if fn then local ok, a, b = pcall(fn, ...) if ok then return a, b end end end end
env.SetRaidTarget = safe(G.SetRaidTarget)
env.SetRaidTargetIcon = safe(G.SetRaidTargetIcon or G.SetRaidTarget)
env.GetRaidTargetIndex = function(u) local ok, v = pcall(G.GetRaidTargetIndex, u) if ok then return clean(v) end end
env.SendChatMessage = safe(G.SendChatMessage or (G.C_ChatInfo and G.C_ChatInfo.SendChatMessage))
env.DoEmote = safe(G.DoEmote)

local prefixes = {}
env.SendAddonMessage = function(prefix, msg, channel, target)
	local C = G.C_ChatInfo
	if not C then return end
	if not prefixes[prefix] then prefixes[prefix] = true pcall(C.RegisterAddonMessagePrefix, prefix) end
	if channel == "RAID" and not G.IsInRaid() and not G.IsInGroup() then return end
	pcall(C.SendAddonMessage, prefix, msg or "", channel, target)
end
if G.C_ChatInfo then
	for _, p in ipairs({ "BigWigs", "BWVB", "BWVR", "BWVQ", "TWT", "TWTv4=", "TWABuffs", "LOOT_OPENED", "BigWigsSR", "BWCA" }) do
		prefixes[p] = true
		pcall(G.C_ChatInfo.RegisterAddonMessagePrefix, p)
	end
end

-- ---------------------------------------------------------------- divers interface
local sounds = { TellMessage = "TELL_MESSAGE", RaidWarning = "RAID_WARNING", ReadyCheck = "READY_CHECK" }
env.PlaySound = function(id, channel)
	if type(id) == "string" then
		id = G.SOUNDKIT and G.SOUNDKIT[sounds[id] or id:upper()]
		if not id then return end
	end
	pcall(G.PlaySound, id, channel)
end
env.PlaySoundFile = function(path, channel)
	if type(path) == "string" then path = path:gsub("%.[Ww][Aa][Vv]$", ".ogg") end
	pcall(G.PlaySoundFile, path, channel or "Master")
end

env.DropDownList1 = G.DropDownList1 or { IsShown = function() return false end, Hide = function() end, IsVisible = function() return false end }
env.GetFullScreenFrame = G.GetFullScreenFrame or function() end
env.MainMenuBar = G.MainMenuBar or G.MainActionBar or G.UIParent
env.MouseIsOver = G.MouseIsOver or function(f) return f and f.IsMouseOver and f:IsMouseOver() end
env.HideDropDownMenu = G.HideDropDownMenu or function() end
env.CloseDropDownMenus = G.CloseDropDownMenus or function() end
env.UIDROPDOWNMENU_DEFAULT_TEXT_HEIGHT = G.UIDROPDOWNMENU_DEFAULT_TEXT_HEIGHT or 10
env.DebuffTypeColor = G.DebuffTypeColor or {
	none = { r = .8, g = 0, b = 0 }, Magic = { r = .2, g = .6, b = 1 }, Curse = { r = .6, g = 0, b = 1 },
	Disease = { r = .6, g = .4, b = 0 }, Poison = { r = 0, g = .6, b = 0 },
}

-- selecteur de couleur : ancienne interface -> SetupColorPickerAndShow
local real = G.ColorPickerFrame
if real and real.SetupColorPickerAndShow then
	local p = { r = 1, g = 1, b = 1 }
	function p:SetColorRGB(r, g, b) self.r, self.g, self.b = r, g, b end
	function p:GetColorRGB()
		if real:IsShown() then return real:GetColorRGB() end
		return self.r, self.g, self.b
	end
	function p:SetFrameStrata(s) real:SetFrameStrata(s) end
	function p:IsShown() return real:IsShown() end
	function p:Hide() real:Hide() end
	function p:Show()
		local function call(f, ...) if f then run(f, real, nil) end end
		real:SetupColorPickerAndShow({
			r = self.r, g = self.g, b = self.b,
			hasOpacity = self.hasOpacity and true or false,
			opacity = 1 - (self.opacity or 0),
			swatchFunc = function() call(self.func) end,
			opacityFunc = function() call(self.opacityFunc) end,
			cancelFunc = function() if self.cancelFunc then self.cancelFunc(self.previousValues) end end,
		})
	end
	env.ColorPickerFrame = p
	env.OpacitySliderFrame = { GetValue = function() return 1 - (real.GetColorAlpha and real:GetColorAlpha() or 1) end,
		SetValue = function() end }
end

env.hooksecurefunc = function(...) pcall(G.hooksecurefunc, ...) end
-- les bibliotheques remplacent ces fonctions : la copie reste dans notre environnement
for _, n in ipairs({ "CloseSpecialWindows", "CloseWindows", "ChatFrame_OnEvent",
	"RaidGroupButton_OnDragStart", "RaidGroupButton_OnDragStop" }) do
	rawset(env, n, G[n] or function() end)
end

-- textes du journal de combat 1.12 utilises par les modules
local strings = {
	UNITDIESOTHER = "%s dies.",
	SIMPLECASTSELFOTHER = "You cast %s on %s.", SIMPLEPERFORMSELFOTHER = "You perform %s on %s.",
	SPELLFAILCASTSELF = "You fail to cast %s: %s.", SPELLFAILPERFORMSELF = "You fail to perform %s: %s.",
	SPELLBLOCKEDSELFOTHER = "Your %s was blocked by %s.", SPELLDODGEDSELFOTHER = "Your %s was dodged by %s.",
	SPELLEVADEDSELFOTHER = "Your %s was evaded by %s.", SPELLIMMUNESELFOTHER = "Your %s failed. %s is immune.",
	IMMUNESPELLSELFOTHER = "%s is immune to your %s.", SPELLINTERRUPTSELFOTHER = "You interrupt %s's %s.",
	SPELLMISSSELFOTHER = "Your %s missed %s.", SPELLPARRIEDSELFOTHER = "Your %s is parried by %s.",
	SPELLREFLECTSELFOTHER = "Your %s is reflected back by %s.", SPELLRESISTSELFOTHER = "Your %s was resisted by %s.",
	SPELLRESISTSELFSELF = "You resist your %s.", SPELLLOGSELFOTHER = "Your %s hits %s for %d.",
	SPELLLOGCRITSELFOTHER = "Your %s crits %s for %d.", SPELLLOGCRITSCHOOLSELFOTHER = "Your %s crits %s for %d %s damage.",
	SPELLLOGSCHOOLSELFOTHER = "Your %s hits %s for %d %s damage.", SPELLLOGSCHOOLSELFSELF = "Your %s hits you for %d %s damage.",
	SPELLLOGSELFSELF = "Your %s hits you for %d.", SPELLLOGCRITSELFSELF = "Your %s crits you for %d.",
	SPELLLOGCRITSCHOOLSELFSELF = "Your %s crits you for %d %s damage.",
	SPELLLOGABSORBSELFOTHER = "Your %s is absorbed by %s.", SPELLLOGABSORBSELFSELF = "You absorb your %s.",
	SPELLTERSEPERFORM_SELF = "You perform %s.", SPELLTERSE_SELF = "You cast %s.",
	ABSORB_TRAILER = " (%d absorbed)", BLOCK_TRAILER = " (%d blocked)", RESIST_TRAILER = " (%d resisted)",
	VULNERABLE_TRAILER = " (+%d vulnerability bonus)", GLANCING_TRAILER = " (glancing)",
	CRUSHING_TRAILER = " (crushing)", AURAREMOVEDSELF = "%s fades from you.",
}
for k, v in pairs(strings) do env[k] = G[k] or v end

-- pose a la fin : les definitions ci-dessus restent dans l'environnement prive
setmetatable(env, {
	__index = G,
	__newindex = function(t, k, v)
		if scriptVars[k] then rawset(t, k, v) else G[k] = v end
	end,
})

-- ---------------------------------------------------------------- etat
G.SLASH_BWFOREVER1 = "/bwforever"
G.SlashCmdList.BWFOREVER = function(cmd)
	local s, out = ns.stats, G.DEFAULT_CHAT_FRAME
	local BW = G.BigWigs
	if not BW then out:AddMessage("BigWigs Forever : le coeur de l'addon ne s'est pas charge (voir les erreurs Lua).") return end
	if cmd and cmd:lower():match("test") then
		-- barre locale de 10 s, sans etre en raid ni chef
		if not BW:IsActive() then BW:ToggleActive(true) end
		G.BigWigsPulltimer:BigWigs_Pulltimer(10, G.UnitName("player"))
		return
	end
	out:AddMessage("BigWigs actif : " .. (BW:IsActive() and "oui" or "non (normal hors raid ; /bwforever test l'active)"))
	out:AddMessage("|cffffd100BigWigs Forever|r - synchros recues des autres joueurs : " .. s.syncs)
	for n, c in pairs(s.senders) do out:AddMessage("   " .. n .. " : " .. c) end
	out:AddMessage("messages illisibles (proteges par le client) ignores : " .. s.secretDropped)
	local n = 0
	for _ in pairs(s.badEvents) do n = n + 1 end
	out:AddMessage("evenements 1.12 absents de ce client : " .. n)
end
