local _,_bw=...;setfenv(1,_bw.env);-- SpellStatus interceptait les fonctions de lancement de sorts (interdit sur ce client).
-- Version vide, pour que les plugins qui la demandent se chargent.
local lib = {}
function lib:IsCastingOrChanneling() return false end
function lib:IsActiveSpell() return false end
AceLibrary:Register(lib, "SpellStatusV2-2.0", 1)
