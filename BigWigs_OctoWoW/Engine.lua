--------------------------------------------------------------------------------
-- Moteur commun aux boss OctoWoW sur le client Forever.
-- Même API que BigWigs_Forever (NewBoss, OnEncounterStart, CDBar, Message...),
-- mais sans dépendre de ENCOUNTER_START ni du journal de combat : le moteur
-- détecte lui-même le pull, la mort du boss et le wipe.
--

local _, ns = ...

local french = GetLocale() == "frFR"
local bosses = {}
ns.bosses = bosses

local function secret(v)
	return issecretvalue ~= nil and issecretvalue(v)
end
ns.secret = secret

local function tr(entry)
	return french and entry.fr or entry.en
end

local function npcId(unit)
	local guid = UnitGUID(unit)
	if not guid or secret(guid) then return end
	return tonumber((guid:match("^%a+%-%d+%-%d+%-%d+%-%d+%-(%d+)%-%x+$")))
end
ns.npcId = npcId

local function unitName(unit)
	local name = UnitName(unit)
	if name and not secret(name) then return name end
end

local scanUnits = { "target", "focus", "mouseover", "targettarget", "boss1", "boss2", "boss3", "boss4", "boss5" }
for i = 1, 40 do
	scanUnits[#scanUnits+1] = "nameplate" .. i
	scanUnits[#scanUnits+1] = "raid" .. i .. "target"
end
for i = 1, 4 do
	scanUnits[#scanUnits+1] = "party" .. i .. "target"
end

-- index nom / identifiant -> { boss, nom, compte pour la victoire }
local byName, byNpc = {}, {}
local function index(map, key, mod, name, kill)
	map[key] = map[key] or {}
	map[key][#map[key]+1] = { mod = mod, name = name, kill = kill }
end

local function groupInCombat()
	if UnitAffectingCombat("player") then return true end
	local prefix = IsInRaid() and "raid" or "party"
	for i = 1, GetNumGroupMembers() do
		if UnitAffectingCombat(prefix .. i) then return true end
	end
	return false
end

--------------------------------------------------------------------------------
-- Capacités
--

local function announce(mod, ability)
	local _, class = UnitClass("player")
	if ability.who and not ability.who[class] then return end
	mod:Message(ability.key, ability.color or "yellow", tr(ability), ability.icon)
	mod:PlaySound(ability.key, ability.sound or "info")
end

-- Lance la barre, puis recommence à l'échéance si la capacité a un délai connu.
-- Sans détection du sort en jeu, les barres suivantes sont des estimations.
local startTimer
function startTimer(mod, ability, delay)
	mod:StopBar(tr(ability))
	mod:CancelCallback(ability.key)
	-- « who » vide : capacité trop fréquente pour mériter une barre
	if delay < 1 or (ability.who and not next(ability.who)) then return end
	mod.due[ability.key] = GetTime() + delay
	mod:CDBar(ability.key, delay, tr(ability), ability.icon)
	mod:ScheduleCallback(ability.key, delay, function()
		if mod.live[ability.key] then
			-- sort attendu mais pas encore vu : on patiente, puis on repart sur l'estimation
			mod:ScheduleCallback(ability.key, 8, function()
				mod.live[ability.key] = nil
				if ability.cd and ability.cd > 9 then startTimer(mod, ability, ability.cd - 8) end
			end)
			return
		end
		if ability.cd then
			mod.lastEstimate[ability.key] = GetTime()
			announce(mod, ability)
			startTimer(mod, ability, ability.cd)
		elseif ability.once then
			announce(mod, ability)
		end
	end)
end

-- Capacité réellement détectée (sort, cri, effet) : recale la barre.
-- elapsed : temps écoulé depuis le début du sort ; quiet : déjà affiché
local function detected(mod, ability, elapsed, quiet)
	local now = GetTime()
	elapsed = elapsed or 0
	-- daté du début du sort : sa fin ne doit pas compter comme un nouveau sort
	local started = now - elapsed
	if started - (mod.lastSeen[ability.key] or -100) < 4 then return end
	mod.lastSeen[ability.key] = started
	mod.live[ability.key] = true
	if ns.Trace then ns.Trace("RECONNU " .. mod.def.module .. " " .. ability.key) end
	-- pas de second message si l'estimation vient de l'annoncer
	if not quiet and now - (mod.lastEstimate[ability.key] or -100) >= 4 then
		announce(mod, ability)
	end
	if ability.cast and elapsed == 0 then
		mod:CastBar(ability.key, ability.cast, tr(ability), ability.icon)
	end
	if ability.cd then
		startTimer(mod, ability, ability.cd - elapsed)
	else
		mod:StopBar(tr(ability))
		mod:CancelCallback(ability.key)
	end
end
ns.detected = detected

local function findBySpell(mod, spellId)
	if not spellId or secret(spellId) then return end
	local info = C_Spell.GetSpellName(spellId)
	for _, ability in ipairs(mod.def.abilities) do
		if ability.spells then
			for i = 1, #ability.spells do
				if ability.spells[i] == spellId then return ability end
			end
		end
		if info and not secret(info) and (ability.spell == info or ability.en == info or ability.fr == info) then
			return ability
		end
	end
end

--------------------------------------------------------------------------------
-- Déclaration d'un boss
--

function ns.NewBoss(def)
	-- suffixe : évite les doublons avec les modules officiels (ex. Onyxia)
	local mod = BigWigs:NewBoss(def.module .. " (Octo)", def.zone or 409)
	if not mod then return end
	mod.def = def
	-- BigWigs efface un module 5 s après la fin d'une rencontre ratée. Si elle a
	-- déjà redémarré (Ragnaros), cette remise à zéro tardive doit être ignorée.
	local wipe = mod.Wipe
	function mod:Wipe(...)
		if self.inEncounter then return end
		return wipe(self, ...)
	end
	mod:SetAllowWin(true)
	if def.encounter then mod:SetEncounterID(def.encounter) end
	if def.npcs then mod:RegisterEnableMob(unpack(def.npcs)) end
	def.names = def.names or { def.module }
	ns.PrepareBoss(def)

	local locale = {}
	local function addOption(entry)
		locale[entry.key] = tr(entry)
		locale[entry.key .. "_desc"] = tr(entry)
		if entry.icon then locale[entry.key .. "_icon"] = "Interface\\Icons\\" .. entry.icon end
	end
	def.abilities = def.abilities or {}
	for _, ability in ipairs(def.abilities) do addOption(ability) end
	for _, aura in ipairs(def.auras or {}) do addOption(aura) end
	for _, extra in ipairs(def.extras or {}) do addOption(extra) end
	local L = mod:SetDefaultLocale(locale)
	mod.icons = {}
	for _, list in ipairs({ def.abilities, def.auras or {}, def.extras or {} }) do
		for _, entry in ipairs(list) do mod.icons[entry.key] = entry.icon end
	end
	mod.displayName = french and def.fr or def.module
	ns.DeclareAuras(mod)
	mod.L = L

	function mod:GetOptions()
		local options = {}
		for _, list in ipairs({ def.abilities, def.auras or {}, def.extras or {} }) do
			for _, entry in ipairs(list) do
				options[#options+1] = entry.cast and { entry.key, "CASTBAR" } or entry.key
			end
		end
		return options
	end

	function mod:OnEncounterStart()
		self.lastSeen, self.lastEstimate, self.auraSeen, self.dead, self.healthSeen = {}, {}, {}, {}, {}
		self.due, self.live, self.auraExpires = {}, {}, {}
		self.pulledAt = GetTime()
		ns.StartLive(self)
		for _, ability in ipairs(def.abilities) do
			if ability.first then startTimer(self, ability, ability.first) end
		end
		self:RegisterEvent("UNIT_SPELLCAST_START", "UnitCast")
		self:RegisterEvent("UNIT_SPELLCAST_CHANNEL_START", "UnitCast")
		self:RegisterEvent("UNIT_SPELLCAST_SUCCEEDED", "UnitCast")
		self:RegisterEvent("UNIT_AURA", "PlayerAuras")
		if def.onEngage then def.onEngage(self) end
	end

	function mod:UnitCast(event, unit, castGUID, spellId, castBarID)
		if not unit or secret(unit) or not UnitCanAttack("player", unit) or UnitIsPlayer(unit) then return end
		if spellId and not secret(spellId) then
			local ability = findBySpell(self, spellId)
			if ability then return detected(self, ability) end
		end
		ns.HiddenCast(self, event, unit, spellId)
	end

	function mod:PlayerAuras(_, unit)
		if unit ~= "player" then return end
		local present = {}
		local function found(aura)
			if present[aura.key] then return end
			present[aura.key] = true
			if not self.auraSeen[aura.key] then
				self:Message(aura.key, "blue", tr(aura), aura.icon)
				self:PlaySound(aura.key, "warning")
			end
		end
		-- quand la liste des effets est masquée, on peut encore demander un effet précis
		for _, aura in ipairs(def.auras or {}) do
			for _, spellId in ipairs(aura.ids or {}) do
				local data = ns.MyAura(spellId)
				if data then
					local stacks = data.applications
					if secret(stacks) then stacks = aura.stacks end
					if (stacks or 0) >= (aura.stacks or 0) then found(aura) end
				end
			end
		end
		-- un effet de zone reçu prouve que le boss vient de lancer son sort
		for _, ability in ipairs(def.abilities) do
			for _, spellId in ipairs(ability.ids or {}) do
				local data = ns.MyAura(spellId)
				local expires = data and data.expirationTime
				if data and not secret(expires) then
					if expires ~= self.auraExpires[spellId] then
						self.auraExpires[spellId] = expires
						detected(self, ability)
					end
				end
			end
		end
		for i = 1, 40 do
			-- le client refuse cette lecture pendant certains combats
			local ok, data = pcall(C_UnitAuras.GetAuraDataByIndex, "player", i, "HARMFUL")
			if not ok or not data then break end
			if data.name and not secret(data.name) then
				for _, aura in ipairs(def.auras or {}) do
					if data.name == aura.spell or data.name == aura.spellfr then
						local stacks = data.applications
						if not stacks or secret(stacks) then stacks = 0 end
						if stacks >= (aura.stacks or 0) then found(aura) end
					end
				end
			end
		end
		self.auraSeen = present
	end

	if def.npcs then
		for _, id in ipairs(def.npcs) do index(byNpc, id, mod, def.names[1], true) end
	end
	for _, name in ipairs(def.names) do index(byName, name, mod, name, true) end
	for _, name in ipairs(def.also or {}) do index(byName, name, mod, name, false) end
	bosses[#bosses+1] = mod
	return mod
end

-- Win() une seule fois : BigWigs ne désactive le module qu'une seconde après
function ns.Win(mod)
	if mod:IsEngaged() and GetTime() - (mod.wonAt or -100) > 60 then
		mod.wonAt = GetTime()
		mod:Win()
	end
end

-- Pour les fonctions propres à un boss
ns.tr = tr
-- effet que le joueur se lance à lui-même (le jeu le classe à part)
function ns.SelfAura(aura)
	aura.self = true
	return aura
end
function ns.Alert(mod, key, color, sound)
	local L = mod.L
	mod:Message(key, color or "yellow", L[key], mod.icons[key])
	mod:PlaySound(key, sound or "info")
end
function ns.Detected(mod, key, quiet)
	for _, ability in ipairs(mod.def.abilities) do
		if ability.key == key then return detected(mod, ability, 0, quiet) end
	end
end
function ns.Restart(mod, key, delay)
	for _, ability in ipairs(mod.def.abilities) do
		if ability.key == key then
			if delay then return startTimer(mod, ability, delay) end
			mod:StopBar(tr(ability))
			mod:CancelCallback(key)
		end
	end
end

--------------------------------------------------------------------------------
-- Détection du pull, de la mort et du wipe
--

local calmSince

local function scan()
	local engaged
	for _, mod in ipairs(bosses) do
		if mod:IsEnabled() and mod:IsEngaged() then engaged = mod end
	end

	for _, unit in ipairs(scanUnits) do
		if UnitExists(unit) then
			local id, name = npcId(unit), unitName(unit)
			local list = (id and byNpc[id]) or (name and byName[name])
			for _, hit in ipairs(list or {}) do
				local mod = hit.mod
				if UnitIsDead(unit) then
					if hit.kill and not mod.def.nowin and mod:IsEnabled() and mod:IsEngaged() then
						mod.dead[hit.name] = true
						local all = true
						for i = 1, #mod.def.names do
							if not mod.dead[mod.def.names[i]] then all = false end
						end
						if all then ns.Win(mod) end
					end
				else
					if not mod:IsEnabled() then mod:Enable() end
					if not mod:IsEngaged() and UnitAffectingCombat(unit) and GetTime() - (mod.wonAt or -100) > 60 then
						mod:Engage()
					end
					local health = mod.def.health
					if health and hit.kill and mod:IsEngaged() then
						local hp, max = UnitHealth(unit), UnitHealthMax(unit)
						if hp and max and not secret(hp) and not secret(max) and max > 0 then
							for i, step in ipairs(health) do
								if not mod.healthSeen[i] and hp / max * 100 <= step.at then
									mod.healthSeen[i] = true
									ns.Alert(mod, step.key, "orange", "long")
								end
							end
						end
					end
				end
			end
		end
	end

	if engaged and not groupInCombat() then
		calmSince = calmSince or GetTime()
		if GetTime() - calmSince > 6 then
			calmSince = nil
			engaged:Wipe()
		end
	else
		calmSince = nil
	end
end

C_Timer.NewTicker(0.5, function()
	local inInstance, kind = IsInInstance()
	if inInstance and kind == "raid" then scan() end
end)

--------------------------------------------------------------------------------
-- Cris des boss (texte anglais envoyé par le serveur)
--

local yells = CreateFrame("Frame")
yells:RegisterEvent("CHAT_MSG_MONSTER_YELL")
yells:RegisterEvent("CHAT_MSG_MONSTER_EMOTE")
yells:RegisterEvent("CHAT_MSG_RAID_BOSS_EMOTE")
local function dispatch(mod, msg)
	for _, yell in ipairs(mod.def.yells or {}) do
		if msg:find(yell[1], 1, true) then
			if not mod:IsEnabled() then mod:Enable() end
			yell[2](mod)
			return true
		end
	end
end

yells:SetScript("OnEvent", function(_, event, msg, sender)
	if not msg then return end
	local inInstance, kind = IsInInstance()
	if not (inInstance and kind == "raid") then return end
	local hidden = secret(msg)
	for _, mod in ipairs(bosses) do
		if mod:IsEnabled() and mod:IsEngaged() then
			ns.ShowSpeech(mod, event, msg, sender)
			if hidden then ns.Signal(mod, event) return end
			if dispatch(mod, msg) then return end
		end
	end
	if hidden then return end
	for _, mod in ipairs(bosses) do
		if not mod:IsEngaged() and dispatch(mod, msg) then return end
	end
end)

--------------------------------------------------------------------------------
-- Écriture courte des modules
--

-- capacité : clé, nom anglais, nom français, icône, premier délai, délai suivant
function ns.A(key, en, fr, icon, first, cd, extra)
	local a = extra or {}
	a.key, a.en, a.fr, a.icon, a.first, a.cd = key, en, fr, icon, first, cd
	return a
end
-- débuff sur soi : clé, nom du sort (en, fr), message (en, fr), icône, cumuls
function ns.P(key, spell, spellfr, en, fr, icon, stacks)
	return { key = key, spell = spell, spellfr = spellfr, en = en, fr = fr, icon = icon, stacks = stacks }
end
-- alerte sans timer
function ns.X(key, en, fr, icon)
	return { key = key, en = en, fr = fr, icon = icon }
end
-- cris : alerte, barre, capacité détectée, victoire
function ns.Say(text, key)
	return { text, function(mod) if mod:IsEngaged() then ns.Alert(mod, key, "orange", "long") end end }
end
function ns.SayBar(text, key, seconds)
	return { text, function(mod)
		mod:CDBar(key, seconds, mod.L[key], mod.icons[key])
		ns.Alert(mod, key, "orange", "long")
	end }
end
function ns.SayCast(text, key)
	return { text, function(mod) if mod:IsEngaged() then ns.Detected(mod, key) end end }
end
function ns.SayWin(text)
	return { text, function(mod) ns.Win(mod) end }
end

--------------------------------------------------------------------------------
-- Début et fin de rencontre
-- En combat, le client masque noms, identifiants et cris des boss : ce signal
-- est le seul repère fiable du pull. Le nom de la rencontre, lui, est lisible.
--

local function findByEncounter(id, name)
	for _, mod in ipairs(bosses) do
		if mod.def.encounter == id then return mod end
	end
	if not name or secret(name) then return end
	for _, mod in ipairs(bosses) do
		if mod.def.module == name then return mod end
	end
	for _, mod in ipairs(bosses) do
		for _, bossName in ipairs(mod.def.names) do
			if name:find(bossName, 1, true) then return mod end
		end
	end
end

local encounters = CreateFrame("Frame")
encounters:RegisterEvent("ENCOUNTER_START")
encounters:RegisterEvent("ENCOUNTER_END")
encounters:SetScript("OnEvent", function(_, event, id, name, _, _, success)
	if not id or secret(id) then return end
	local mod = findByEncounter(id, name)
	if not mod then return end
	mod.inEncounter = event == "ENCOUNTER_START"
	if mod.inEncounter then
		if not mod:IsEnabled() then mod:Enable() end
		if not mod:IsEngaged() then
			mod.wonAt = nil
			mod:Engage()
		end
	elseif mod:IsEnabled() and mod:IsEngaged() then
		if success == 1 then ns.Win(mod) else mod:Wipe() end
	end
end)

--------------------------------------------------------------------------------
-- Suivi des combats quand le jeu masque le contenu des évènements.
-- Pendant une rencontre, un addon ne peut pas lire le texte d'un cri ni le nom
-- d'un sort, mais il peut :
--  * les faire afficher tels quels par BigWigs ;
--  * connaître l'instant exact, la durée et la présence d'une cible ;
--  * demander au jeu de jouer un son quand un effet précis arrive sur le joueur.
-- Mêmes méthodes que les modules officiels de BigWigs_Forever.
--

local GetTime = GetTime

local function hasTarget(unit)
	if not UnitSpellTargetName then return false end
	local ok, name = pcall(UnitSpellTargetName, unit)
	return ok and name ~= nil
end

local function gameSpellName(id)
	local ok, name = pcall(C_Spell.GetSpellName, id)
	if ok and name and not secret(name) then return name end
end

-- un identifiant n'est gardé que si le jeu lui donne bien le nom attendu
local english = GetLocale() == "enUS" or GetLocale() == "enGB"
local kept, dropped = 0, {}
local function valid(id)
	local name = gameSpellName(id)
	if name and (not english or name == ns.spellNames[id]) then
		kept = kept + 1
		return true
	end
	dropped[#dropped+1] = id
	return false
end

--------------------------------------------------------------------------------
-- Préparation d'un boss
--

function ns.PrepareBoss(def)
	def.abilities = def.abilities or {}
	def.extras = def.extras or {}
	local ids, casts = ns.auraIds[def.module] or {}, ns.castIds[def.module] or {}
	for _, list in ipairs({ def.abilities, def.auras or {} }) do
		for _, entry in ipairs(list) do
			local known = ids[entry.key]
			if known then
				entry.ids, entry.sound2 = {}, known.sound
				for _, id in ipairs(known) do
					if valid(id) then entry.ids[#entry.ids+1] = id end
				end
			end
		end
	end
	for _, ability in ipairs(def.abilities) do
		ability.length = ability.length or ability.cast
		local id = casts[ability.key]
		if id and not ability.length then
			local ok, info = pcall(C_Spell.GetSpellInfo, id)
			local time = ok and info and info.castTime
			if time and not secret(time) and time >= 400 then ability.length = time / 1000 end
		end
	end
	def.extras[#def.extras+1] = { key = "casts", en = "Boss spells (name and target)", fr = "Sorts du boss (nom et cible)", icon = "Spell_Holy_MagicalSentry" }
	def.extras[#def.extras+1] = { key = "speech", en = "Boss emotes and yells", fr = "Emotes et cris du boss", icon = "Ability_Warrior_BattleShout" }
end

--------------------------------------------------------------------------------
-- Textes du boss, affichés tels quels
--

function ns.ShowSpeech(mod, event, msg, sender)
	if event == "CHAT_MSG_MONSTER_YELL" and not mod.def.yells and not mod.def.showYells then return end
	local now = GetTime()
	-- le même texte arrive parfois deux fois de suite
	if mod.speechAt and now - mod.speechAt < 0.2 and mod.speechEvent == event then return end
	mod.speechAt, mod.speechEvent = now, event
	local text = msg
	local ok, formatted = pcall(string.format, msg, sender)
	if ok and formatted then text = formatted end
	pcall(mod.Message, mod, "speech", event == "CHAT_MSG_MONSTER_YELL" and "yellow" or "orange", text, mod.icons.speech)
	if event == "CHAT_MSG_RAID_BOSS_EMOTE" then mod:PlaySound("speech", "alert") end
end

--------------------------------------------------------------------------------
-- Signaux : l'arrivée d'un cri ou d'une emote suffit à recaler une barre
--

local kinds = {
	CHAT_MSG_MONSTER_YELL = "yell",
	CHAT_MSG_MONSTER_EMOTE = "emote",
	CHAT_MSG_RAID_BOSS_EMOTE = "raidemote",
}
function ns.Signal(mod, event)
	local kind = kinds[event]
	local signal = mod.def.signals and mod.def.signals[kind]
	if ns.Trace then ns.Trace("SIGNAL " .. mod.def.module .. " " .. kind) end
	if not signal then return end
	local now = GetTime()
	mod.signalAt = mod.signalAt or {}
	local last = mod.signalAt[kind]
	if last and now - last < 1 then return end
	mod.signalAt[kind] = now
	if type(signal) == "function" then
		signal(mod, now - mod.pulledAt, last and now - last)
	else
		ns.Detected(mod, signal, true)
	end
end

-- vrai si la capacité est attendue à moins de « margin » secondes
function ns.Near(mod, key, margin)
	local due = mod.due[key]
	return due and math.abs(GetTime() - due) <= margin or false
end

--------------------------------------------------------------------------------
-- Sorts masqués : affichés avec leur vrai nom, reconnus par leur durée
--

-- un sort répété à rythme court et régulier est le sort de base du boss
local function isFiller(state, now)
	local times = state.times
	times[#times+1] = now
	if #times > 4 then table.remove(times, 1) end
	if #times < 4 then return false end
	local a, b, c = times[2] - times[1], times[3] - times[2], times[4] - times[3]
	return c < 7 and math.abs(a - b) < 0.7 and math.abs(b - c) < 0.7
end

local function expected(mod, ability, now)
	local seen = mod.lastSeen[ability.key]
	if seen and ability.cd then return now - seen >= ability.cd * 0.5 end
	if not seen and ability.first then return now - mod.pulledAt >= ability.first * 0.4 end
	return true
end

local function recognize(mod, test, now)
	local best, bestGap
	for _, ability in ipairs(mod.def.abilities) do
		if test(ability) and expected(mod, ability, now) then
			local gap = mod.due[ability.key] and math.abs(now - mod.due[ability.key]) or 60
			if not best or gap < bestGap then best, bestGap = ability, gap end
		end
	end
	return best
end

local function isBossUnit(unit)
	if unit:find("^boss%d") then return true end
	if UnitExists("boss1") then return false end
	-- sans cadre de boss : un seul point de vue suffit
	return unit == "target" and UnitLevel(unit) == -1
end

function ns.HiddenCast(mod, event, unit, spellId)
	local live = mod.casting
	if not live then return end
	local boss = isBossUnit(unit)
	if not boss and not (mod.def.showAdds and unit:find("^nameplate") and UnitLevel(unit) ~= -1) then return end
	local now = GetTime()
	local state = live[unit]
	if not state then state = { times = {} } live[unit] = state end

	if event == "UNIT_SPELLCAST_SUCCEEDED" then
		local started = state.started
		state.started = nil
		if not started then return end
		local length = now - started
		local ability = recognize(mod, function(a)
			return a.length and not a.channel and math.abs(a.length - length) <= 0.35
		end, now)
		if ns.Trace then ns.Trace(("SORT %s %.2f %s"):format(unit, length, ability and ability.key or "?")) end
		if ability then ns.detected(mod, ability, length, true) end
		return
	end

	if event == "UNIT_SPELLCAST_CHANNEL_START" then
		local ability = recognize(mod, function(a) return a.channel end, now)
		if ability then ns.detected(mod, ability, 0, true) end
	else
		state.started = now
		-- seul sort incanté du boss : inutile d'attendre la fin (beaucoup sont interrompus)
		local ability = recognize(mod, function(a) return a.sole end, now)
		if ability then ns.detected(mod, ability, 0, true) end
		if mod.def.onCast then mod.def.onCast(mod, unit, now) end
	end

	if isFiller(state, now) then return end
	local targeted = hasTarget(unit)
	pcall(mod.SecretMessage, mod, "casts", targeted and "yellow" or "red", spellId, targeted and unit or nil)
	if targeted then
		-- le jeu n'affiche ce texte que si le joueur est visé
		pcall(function()
			mod:SendMessage("BigWigs_SecretEmphasizedMessage", mod, "casts", ns.tr({ en = "%s on YOU", fr = "%s sur VOUS" }):format(C_Spell.GetSpellName(spellId)), "blue", PlayerIsSpellTarget(unit))
		end)
	else
		mod:PlaySound("casts", "alert")
	end
end

--------------------------------------------------------------------------------
-- Effets sur le joueur
--

function ns.MyAura(spellId)
	local ok, data = pcall(C_UnitAuras.GetPlayerAuraBySpellID, spellId)
	if ok and data and not secret(data) then return data end
end

-- Le jeu joue lui-même un son à l'arrivée de ces effets, même en plein combat.
function ns.DeclareAuras(mod)
	local list = {}
	for _, aura in ipairs(mod.def.auras or {}) do
		if aura.sound2 and aura.ids and #aura.ids > 0 then
			local entry = { soundOnApplied = aura.sound2, isPlayerSource = aura.self or nil }
			for i, id in ipairs(aura.ids) do entry[i] = id end
			list[#list+1] = entry
		end
	end
	if #list == 0 then return end
	mod.auraList = list
	if mod.SetAuraData then mod:SetAuraData(list) end
end

-- BigWigs ne pose ces sons que dans la zone du module : complément pour les
-- raids propres à OctoWoW, dont la carte n'est pas celle déclarée.
local registered, registeredCount = {}, 0
local function restricted()
	local check = C_RestrictedActions and C_RestrictedActions.IsAddOnRestrictionActive
	if not check then return false end
	local ok, active = pcall(check, 1)
	return ok and active
end

local function registerSounds()
	local inInstance, kind = IsInInstance()
	if not (inInstance and kind == "raid") or restricted() then return end
	if not (C_UnitAuras and C_UnitAuras.AddAuraSound) then return end
	local _, _, _, _, _, _, _, map = GetInstanceInfo()
	local media = LibStub and LibStub("LibSharedMedia-3.0", true)
	if not media then return end
	for _, mod in ipairs(ns.bosses) do
		local here = mod.def.map == map or (not mod.def.map and (mod.def.zone or 409) == map)
		if mod.auraList and here and not mod:IsZoneID(map) and not registered[mod] then
			registered[mod] = true
			for _, entry in ipairs(mod.auraList) do
				-- SetAuraData a remplacé le nom court par le nom LibSharedMedia
				local file = media:Fetch("sound", entry.soundOnApplied, true)
				for _, id in ipairs(entry) do
					local info = { spellID = id, unitToken = "player", outputChannel = "master", throttleSeconds = 1 }
					if type(file) == "number" then info.soundFileID = file else info.soundFileName = file end
					local ok, sound = pcall(C_UnitAuras.AddAuraSound, 0, info)
					if file and ok and sound then registeredCount = registeredCount + 1 end
				end
			end
		end
	end
end

local zone = CreateFrame("Frame")
zone:RegisterEvent("PLAYER_ENTERING_WORLD")
zone:RegisterEvent("ZONE_CHANGED_NEW_AREA")
pcall(zone.RegisterEvent, zone, "ADDON_RESTRICTION_STATE_CHANGED")
zone:SetScript("OnEvent", function() C_Timer.After(2, registerSounds) end)

--------------------------------------------------------------------------------
-- Seuils de vie : la vie est masquée, mais le jeu peut rendre un texte visible
-- entre deux pourcentages
--

local holder, texts
local function hideHealth()
	if holder then holder:Hide() end
end

local function showHealth(mod)
	if not (UnitHealthPercent and C_CurveUtil and C_CurveUtil.CreateCurve) then return end
	if not holder then
		holder = CreateFrame("Frame", nil, UIParent)
		holder:SetSize(10, 10)
		holder:SetPoint("CENTER", UIParent, "CENTER", 0, 170)
		texts = {}
		local wait = 0
		holder:SetScript("OnUpdate", function(self, elapsed)
			wait = wait + elapsed
			if wait < 0.2 then return end
			wait = 0
			if not self.mod:IsEngaged() then return self:Hide() end
			local unit = UnitExists("boss1") and "boss1" or "target"
			for i = 1, self.count do
				local text = texts[i]
				if not pcall(function() text:SetAlpha(UnitHealthPercent(unit, true, text.curve)) end) then
					return self:Hide()
				end
			end
		end)
	end
	local health = mod.def.health
	local ok = pcall(function()
		for i, step in ipairs(health) do
			local text = texts[i]
			if not text then
				text = holder:CreateFontString(nil, "OVERLAY", "GameFontNormalHuge")
				text:SetPoint("CENTER")
				text:SetTextColor(1, 0.5, 0)
				texts[i] = text
			end
			text:SetText(mod.L[step.key])
			text:SetAlpha(0)
			local curve = C_CurveUtil.CreateCurve()
			curve:SetType(1) -- par paliers
			curve:AddPoint(0, 0)
			curve:AddPoint(math.max(step.at - 5, 0.5) / 100, 1)
			curve:AddPoint(step.at / 100, 0)
			text.curve = curve
		end
	end)
	for i = 1, #texts do texts[i]:SetShown(i <= #health) end
	holder.mod, holder.count = mod, #health
	holder:SetShown(ok)
end

function ns.StartLive(mod)
	mod.casting = {}
	mod.signalAt, mod.phase = {}, 1
	hideHealth()
	if mod.def.health then showHealth(mod) end
end

--------------------------------------------------------------------------------
-- /bwocto info
--

function ns.Info()
	print(("BigWigs OctoWoW : %d boss, %d effets reconnus, %d écartés, %d sons ajoutés ici."):format(#ns.bosses, kept, #dropped, registeredCount))
	if #dropped > 0 then print("Écartés : " .. table.concat(dropped, ", ")) end
end
