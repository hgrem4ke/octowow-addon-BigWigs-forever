--------------------------------------------------------------------------------
-- /bwocto log : enregistre ce que le client reçoit réellement pendant un combat,
-- pour calibrer les modules. Résultat dans
-- WTF\Account\<compte>\SavedVariables\BigWigs_OctoWoW.lua
--

local _, ns = ...

local function secret(v)
	return issecretvalue ~= nil and issecretvalue(v)
end

local function npcId(unit)
	local guid = UnitGUID(unit)
	if not guid or secret(guid) then return end
	return tonumber((guid:match("^%a+%-%d+%-%d+%-%d+%-%d+%-(%d+)%-%x+$")))
end

local frame = CreateFrame("Frame")
local active = false
local start = 0
local events = {
	"ENCOUNTER_START", "ENCOUNTER_END", "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED",
	"CHAT_MSG_MONSTER_YELL", "CHAT_MSG_MONSTER_EMOTE", "CHAT_MSG_RAID_BOSS_EMOTE",
	"UNIT_SPELLCAST_START", "UNIT_SPELLCAST_CHANNEL_START", "UNIT_SPELLCAST_SUCCEEDED",
	"INSTANCE_ENCOUNTER_ENGAGE_UNIT", "ENCOUNTER_WARNING", "ENCOUNTER_TIMELINE_EVENT_ADDED",
}

local function show(v)
	if v == nil then return "nil" end
	if secret(v) then return "SECRET" end
	return tostring(v)
end

local function add(line)
	local log = BigWigsOctoWoWLog
	log[#log+1] = ("%.1f | %s"):format(GetTime() - start, line)
	-- garde les lignes les plus récentes
	if #log > 4000 then
		for _ = 1, 500 do table.remove(log, 1) end
	end
end

-- lignes ajoutées par le moteur (sorts reconnus, signaux)
function ns.Trace(line)
	if active and BigWigsOctoWoWLog then add(line) end
end

local function units()
	local list = {}
	for i = 1, 5 do
		local unit = "boss" .. i
		if UnitExists(unit) then
			local ok, health = pcall(UnitHealth, unit)
			list[#list+1] = unit .. "=" .. show(UnitName(unit)) .. " vie=" .. (ok and show(health) or "erreur")
		end
	end
	return table.concat(list, " ; ")
end

local function record(event, a, b, c, d, e)
	local line
	if event:find("^UNIT_SPELLCAST") then
		if not a or secret(a) or not UnitExists(a) or UnitPlayerControlled(a) then return end
		-- un seul point de vue par sort
		if not (a:find("^boss%d") or a:find("^nameplate") or (a == "target" and not UnitExists("boss1"))) then return end
		local spellName
		if c and not secret(c) then spellName = C_Spell.GetSpellName(c) end
		line = table.concat({ event, show(a), show(UnitName(a)), "npc=" .. show(npcId(a)), "spell=" .. show(c), show(spellName) }, " | ")
	elseif event == "INSTANCE_ENCOUNTER_ENGAGE_UNIT" then
		line = event .. " | " .. units()
	else
		line = table.concat({ event, show(a), show(b), show(c) }, " | ")
		if event == "ENCOUNTER_START" then line = line .. " | " .. units() end
		if event == "ENCOUNTER_END" then line = line .. " | succes=" .. show(e) end
	end
	add(line)
end

local function begin()
	active = true
	start = GetTime()
	BigWigsOctoWoWLog = BigWigsOctoWoWLog or {}
	local _, _, _, _, _, _, _, instanceId = GetInstanceInfo()
	add("session " .. date("%d/%m %H:%M") .. " | instance=" .. show(instanceId) .. " | locale=" .. GetLocale())
	for _, event in ipairs(events) do pcall(frame.RegisterEvent, frame, event) end
end

-- Démarre tout seul à la première entrée en raid. Le jeu écrit le fichier à la
-- déconnexion, sans rien à taper.
local started = false
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:SetScript("OnEvent", function(_, event, a, b, c, d, e)
	if event == "PLAYER_ENTERING_WORLD" then
		local inInstance, kind = IsInInstance()
		if not started and inInstance and kind == "raid" then
			started = true
			begin()
		end
	else
		record(event, a, b, c, d, e)
	end
end)

SLASH_BWOCTO1 = "/bwocto"
SlashCmdList.BWOCTO = function(input)
	if input:lower():match("^%s*log") then
		if active then
			active = false
			frame:UnregisterAllEvents()
			frame:RegisterEvent("PLAYER_ENTERING_WORLD")
		else
			begin()
		end
		print("BigWigs OctoWoW : enregistrement " .. (active and "activé." or "arrêté."))
	else
		ns.Info()
		print("/bwocto log : arrête ou relance l'enregistrement")
	end
end
