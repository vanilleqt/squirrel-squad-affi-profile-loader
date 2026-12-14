-- Nachbau der Clientanbindung aus Manager.wowApi. `addons` = Liste von
-- { name, title, deps = {...}, state = 0|2, loaded = bool, onDemand = bool, reason = string }.
local M = {}

function M.new(addons)
  local byName = {}
  for _, a in ipairs(addons) do byName[a.name] = a end
  local api = { calls = {}, reloads = 0, saves = 0, combat = false }
  api.count = function() return #addons end
  api.info = function(i)
    local a = addons[i]
    return { name = a.name, title = a.title or a.name, notes = a.notes, reason = a.reason }
  end
  api.enableState = function(name) return byName[name] and byName[name].state or 0 end
  api.loaded = function(name) return byName[name] and byName[name].loaded or false end
  api.onDemand = function(name) return byName[name] and byName[name].onDemand or false end
  api.deps = function(name) return byName[name] and byName[name].deps or {} end
  api.enable = function(name) byName[name].state = 2; api.calls[#api.calls + 1] = "+" .. name end
  api.disable = function(name) byName[name].state = 0; api.calls[#api.calls + 1] = "-" .. name end
  api.saveChanges = function() api.saves = api.saves + 1 end
  api.reload = function() api.reloads = api.reloads + 1 end
  api.inCombat = function() return api.combat end
  api.meta = function(name, key) return byName[name] and byName[name].meta and byName[name].meta[key] end
  api.locale = function() return "deDE" end
  return api
end

-- Typische Ausgangslage: Affi Loader, Nut Grinder mit QuestieDB, Questie, Details, Herb Runner.
function M.standard()
  return M.new({
    { name = "SquirrelSquadAffiProfileLoader", title = "Squirrel Squad Affi Profile Loader", state = 2, loaded = true },
    { name = "SquirrelSquadNutGrinder", title = "|cffc08040Squirrel Squad|r Nut Grinder", deps = { "QuestieDB" }, state = 0 },
    { name = "QuestieDB", state = 2, loaded = true },
    { name = "Questie", deps = { "QuestieDB" }, state = 2, loaded = true },
    { name = "Details", title = "Details! Damage Meter", state = 2, loaded = true },
    { name = "Details_Streamer", deps = { "Details" }, state = 0, onDemand = true },
    { name = "SquirrelSquadHerbRunner", title = "Squirrel Squad Herb Runner", state = 0 },
  })
end

return M
