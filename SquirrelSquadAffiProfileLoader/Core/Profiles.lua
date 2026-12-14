local _, SST = ...

-- Profile kontoweit in SquirrelSquadAffiDB.profiles: [name] = { addons = { [addon] = true } }.
local Profiles = {}
Profiles.__index = Profiles
SST.Profiles = Profiles

function Profiles.new(db)
  db.profiles = db.profiles or {}
  return setmetatable({ db = db }, Profiles)
end

-- Gespeicherter Name zu einer Eingabe, ohne Groß/Klein zu beachten.
function Profiles:resolve(name)
  if not name or name == "" then return nil end
  if self.db.profiles[name] then return name end
  local lower = name:lower()
  for k in pairs(self.db.profiles) do
    if k:lower() == lower then return k end
  end
  return nil
end

function Profiles:names()
  local out = {}
  for k in pairs(self.db.profiles) do out[#out + 1] = k end
  table.sort(out, function(a, b) return a:lower() < b:lower() end)
  return out
end

function Profiles:get(name)
  local key = self:resolve(name)
  return key and self.db.profiles[key].addons or nil, key
end

function Profiles:count(name)
  local set = self:get(name)
  local c = 0
  for _ in pairs(set or {}) do c = c + 1 end
  return c
end

-- Speichert eine Kopie der Menge; ein vorhandenes Profil gleichen Namens wird überschrieben.
function Profiles:save(name, set)
  local key = self:resolve(name) or name
  local copy = {}
  for k, v in pairs(set) do if v then copy[k] = true end end
  self.db.profiles[key] = { addons = copy }
  return key
end

-- Umbenennen; nur Groß und Klein ändern geht auch. Belegter Zielname oder fehlendes Profil: nil.
function Profiles:rename(old, new)
  local key = self:resolve(old)
  new = new and new:gsub("^%s+", ""):gsub("%s+$", "") or ""
  if not key or new == "" then return nil end
  local taken = self:resolve(new)
  if taken and taken ~= key then return nil end
  local data = self.db.profiles[key]
  self.db.profiles[key] = nil
  self.db.profiles[new] = data
  return new
end

function Profiles:delete(name)
  local key = self:resolve(name)
  if not key then return nil end
  self.db.profiles[key] = nil
  return key
end

return Profiles
