local _,_bw=...;setfenv(1,_bw.env);-- Sans journal de combat : on reconstitue ce qui reste observable sur les unites
-- (mort d'un boss, d'un add ou d'un joueur ; incantation si le client la laisse lire).
local _, ns = ...
local G = _G
local issecret = issecret

local hostileUnits = { "target", "focus", "mouseover", "targettarget", "boss1", "boss2", "boss3", "boss4", "boss5" }
for i = 1, 40 do hostileUnits[#hostileUnits + 1] = "raid" .. i .. "target" end
for i = 1, 4 do hostileUnits[#hostileUnits + 1] = "party" .. i .. "target" end
for i = 1, 20 do hostileUnits[#hostileUnits + 1] = "nameplate" .. i end

local alive, deadSeen, casting = {}, {}, {}

local function fire(ev, msg)
	local ace = AceLibrary("AceEvent-2.0")
	local oe, oa = rawget(ns.env, "event"), rawget(ns.env, "arg1")
	event, arg1 = ev, msg
	ace:TriggerEvent(ev, msg)
	event, arg1 = oe, oa
end
ns.fire = fire

local function scanHostile(unit, now)
	if not UnitExists(unit) or UnitIsPlayer(unit) or UnitIsFriend("player", unit) then return end
	local name, guid = UnitName(unit), G.UnitGUID(unit)
	if not name or not guid or issecret(guid) then return end
	if UnitIsDead(unit) then
		-- seulement si on l'a vu vivant : un cadavre deja la ne compte pas
		if alive[guid] and not deadSeen[guid] then
			deadSeen[guid] = true
			fire("CHAT_MSG_COMBAT_HOSTILE_DEATH", string.format(UNITDIESOTHER, name))
		end
		return
	end
	alive[guid] = true
	for _, fn in ipairs({ G.UnitCastingInfo, G.UnitChannelInfo }) do
		local spell = fn and fn(unit)
		if spell and not issecret(spell) then
			local key = guid .. spell
			if not casting[key] or now - casting[key] > 3 then
				casting[key] = now
				fire("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", name .. " begins to cast " .. spell .. ".")
			end
		end
	end
end

local wasDead = {}
local function scanFriendly(unit)
	if not UnitExists(unit) then return end
	local name = UnitName(unit)
	if not name then return end
	local dead = UnitIsDeadOrGhost(unit) and true or false
	if dead and wasDead[name] == false then
		local msg = UnitIsUnit(unit, "player") and "You die." or string.format(UNITDIESOTHER, name)
		fire("CHAT_MSG_COMBAT_FRIENDLY_DEATH", msg)
	end
	wasDead[name] = dead
end

function ns.scan()
	local now = G.GetTime()
	if not G.UnitAffectingCombat("player") and not G.IsInRaid() and not G.IsInGroup() then
		for k in pairs(alive) do alive[k] = nil end
		for k in pairs(deadSeen) do deadSeen[k] = nil end
	end
	for _, u in ipairs(hostileUnits) do scanHostile(u, now) end
	local n = GetNumRaidMembers()
	if n > 0 then
		for i = 1, n do scanFriendly("raid" .. i) end
	else
		scanFriendly("player")
		for i = 1, GetNumPartyMembers() do scanFriendly("party" .. i) end
	end
end

local f = G.CreateFrame("Frame")
local acc = 0
f:SetScript("OnUpdate", function(_, elapsed)
	acc = acc + elapsed
	if acc < 0.25 then return end
	acc = 0
	if not BigWigs or not BigWigs:IsActive() then return end
	local ok, err = pcall(ns.scan)
	if not ok then G.geterrorhandler()(err) end
end)

-- /pull disponible meme quand BigWigs est encore desactive (hors raid)
SLASH_BWPT_SHORTHAND1 = "/pull"
SlashCmdList.BWPT_SHORTHAND = function(msg)
	if not BigWigs:IsActive() then BigWigs:ToggleActive(true) end
	BigWigsPulltimer:BigWigs_PullCommand(tonumber(msg) or 6)
end

-- bouton "Edit" des ancres : ouvre les reglages de l'element (le menu d'origine restait vide)
function ns.editMenu(button, plugin)
	local dew = AceLibrary("Dewdrop-2.0")
	if dew:IsOpen(button) then dew:Close() return end
	local options = plugin and plugin.consoleOptions
	if not options then return end
	dew:Open(button,
		"children", function() dew:FeedAceOptionsTable(options) end,
		"cursorX", true, "cursorY", true)
end
