local _, SST = ...

-- Addonliste, Abhängigkeiten und Umschalten. Spricht den Client nur über `api` an,
-- damit die Logik ohne Spiel testbar bleibt (siehe Manager.wowApi).
local Manager = {}
Manager.__index = Manager
SST.Manager = Manager

local function stripCodes(s)
  s = tostring(s or "")
  s = s:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|T.-|t", "")
  return (s:gsub("^%s+", ""):gsub("%s+$", ""))
end
Manager.stripCodes = stripCodes

-- Echte Clientanbindung. Umschalten passiert zweimal: ohne Charakter (alle Charaktere)
-- und für den aktuellen Charakter. Der Client führt beides getrennt, und die Statusabfrage
-- für den aktuellen Charakter sieht nur den zweiten Eintrag (Befund Spieltest 14-12-2026).
-- `C` und `player` sind für Tests austauschbar.
function Manager.wowApi(C, player)
  C = C or C_AddOns
  local function me() return player or UnitName("player") end
  return {
    count = function() return C.GetNumAddOns() end,
    info = function(i)
      local name, title, notes, loadable, reason = C.GetAddOnInfo(i)
      return { name = name, title = title, notes = notes, loadable = loadable, reason = reason }
    end,
    enableState = function(name) return C.GetAddOnEnableState(name, me()) or 0 end,
    enableStateAll = function(name) return C.GetAddOnEnableState(name) or 0 end,
    loaded = function(name) return C.IsAddOnLoaded(name) and true or false end,
    onDemand = function(name) return C.IsAddOnLoadOnDemand(name) and true or false end,
    deps = function(name) return { C.GetAddOnDependencies(name) } end,
    meta = function(name, key) return C.GetAddOnMetadata(name, key) end,
    locale = function() return GetLocale and GetLocale() or "enUS" end,
    enable = function(name) C.EnableAddOn(name); C.EnableAddOn(name, me()) end,
    disable = function(name) C.DisableAddOn(name); C.DisableAddOn(name, me()) end,
    saveChanges = function() if C.SaveAddOns then C.SaveAddOns() end end,
    reload = function() ReloadUI() end,
    inCombat = function() return InCombatLockdown() and true or false end,
  }
end

function Manager.new(api, selfName)
  return setmetatable({ api = api, selfName = selfName, wanted = {} }, Manager)
end

-- Zustand nach dem nächsten Reload. Was wir in dieser Sitzung umgeschaltet haben, gilt vor der
-- Clientabfrage: Der Client speichert das Umschalten (AddOns.txt), meldet über GetAddOnEnableState
-- aber bis zum Reload den alten Zustand (Befund Spieltest 14-12-2026, GlowingBars).
function Manager:isEnabled(name)
  local w = self.wanted[name]
  if w ~= nil then return w end
  return (self.api.enableState(name) or 0) > 0
end

function Manager:_set(name, on)
  if on then self.api.enable(name) else self.api.disable(name) end
  self.wanted[name] = on and true or false
end

-- Alle Addons, nach Titel sortiert. `enabled` = nach dem nächsten Reload aktiv,
-- `loaded` = jetzt geladen, `pending` = Reload nötig, damit es wirkt.
function Manager:list(filter)
  local out, needle = {}, filter and filter ~= "" and filter:lower() or nil
  for i = 1, self.api.count() do
    local info = self.api.info(i)
    if info and info.name then
      local title = stripCodes(info.title ~= nil and info.title ~= "" and info.title or info.name)
      if not needle or info.name:lower():find(needle, 1, true) or title:lower():find(needle, 1, true) then
        local enabled = self:isEnabled(info.name)
        local loaded = self.api.loaded(info.name)
        local onDemand = self.api.onDemand and self.api.onDemand(info.name) or false
        local blocked = info.reason ~= nil and info.reason ~= "" and info.reason ~= "DISABLED"
        -- Aktiv, aber nicht geladen ist kein offener Reload, wenn es bei Bedarf lädt oder gar nicht laden kann.
        local pending = enabled ~= loaded and not (enabled and (onDemand or blocked))
        local category, group
        if self.api.meta then
          local loc = self.api.locale and self.api.locale() or "enUS"
          category = self.api.meta(info.name, "Category-" .. loc) or self.api.meta(info.name, "Category")
          group = self.api.meta(info.name, "Group")
          if category == "" then category = nil end
          if group == "" then group = nil end
        end
        out[#out + 1] = {
          category = category, group = group,
          name = info.name, title = title, notes = stripCodes(info.notes),
          enabled = enabled, loaded = loaded, pending = pending, onDemand = onDemand,
          reason = info.reason, isSelf = info.name == self.selfName,
        }
      end
    end
  end
  table.sort(out, function(a, b)
    if a.title:lower() ~= b.title:lower() then return a.title:lower() < b.title:lower() end
    return a.name < b.name
  end)
  return out
end

Manager.OTHER = "Sonstige"

-- Elternaddon: `## Group`, sonst eine Pflichtabhängigkeit, mit deren Namen das Addon beginnt
-- (Details_Streamer unter Details, Auc-Advanced-SourceIndex unter Auc-Advanced).
function Manager:parentOf(e, byName)
  if e.group and e.group ~= e.name and byName[e.group] then return e.group end
  local best
  for _, d in ipairs(self.api.deps(e.name) or {}) do
    if d ~= e.name and byName[d] and e.name:sub(1, #d) == d and (not best or #d > #best) then best = d end
  end
  return best
end

-- Baum wie in der Addon Übersicht: Kategorien (alphabetisch, „Sonstige“ zuletzt),
-- darin Hauptaddons mit ihren Modulen. Module erben die Kategorie ihres Hauptaddons.
-- `opts.state(e)` ersetzt den Zustand (Profil bearbeiten), `opts.show` = "all", "on" oder "off".
-- Jeder Eintrag bekommt `on`: angezeigter Zustand für Häkchen, Zähler und Filter.
function Manager:tree(filter, opts)
  opts = opts or {}
  local all = self:list()
  local byName = {}
  for _, e in ipairs(all) do
    byName[e.name] = e
    if opts.state then e.on = opts.state(e) and true or false else e.on = e.enabled end
  end
  local show = (opts.show == "on" or opts.show == "off") and opts.show or nil
  local function root(e)
    local seen, cur = {}, e
    while true do
      local p = self:parentOf(cur, byName)
      if not p or seen[p] then return cur end
      seen[cur.name] = true
      cur = byName[p]
    end
  end
  local needle = filter and filter ~= "" and filter:lower() or nil
  local function match(e)
    if show and e.on ~= (show == "on") then return false end
    return not needle or e.name:lower():find(needle, 1, true) or e.title:lower():find(needle, 1, true)
  end
  local filtering = needle ~= nil or show ~= nil
  local nodes, order = {}, {}
  for _, e in ipairs(all) do
    local r = root(e)
    if not nodes[r.name] then nodes[r.name] = { entry = r, children = {} }; order[#order + 1] = r.name end
    if r ~= e then table.insert(nodes[r.name].children, e) end
  end
  local cats, catList = {}, {}
  for _, rn in ipairs(order) do
    local node = nodes[rn]
    local kids = {}
    for _, c in ipairs(node.children) do if match(c) then kids[#kids + 1] = c end end
    if match(node.entry) or #kids > 0 then
      if match(node.entry) and not filtering then kids = node.children end
      local shown = { entry = node.entry, children = kids, total = #node.children, enabled = 0 }
      for _, c in ipairs(node.children) do if c.on then shown.enabled = shown.enabled + 1 end end
      local cn = node.entry.category or Manager.OTHER
      if not cats[cn] then cats[cn] = { name = cn, nodes = {}, enabled = 0, total = 0 }; catList[#catList + 1] = cats[cn] end
      local cat = cats[cn]
      cat.nodes[#cat.nodes + 1] = shown
      cat.total = cat.total + 1 + #node.children
      if node.entry.on then cat.enabled = cat.enabled + 1 end
      cat.enabled = cat.enabled + shown.enabled
    end
  end
  table.sort(catList, function(a, b)
    if (a.name == Manager.OTHER) ~= (b.name == Manager.OTHER) then return b.name == Manager.OTHER end
    return a.name:lower() < b.name:lower()
  end)
  return catList
end

function Manager:exists(name)
  for i = 1, self.api.count() do
    local info = self.api.info(i)
    if info and info.name == name then return true end
  end
  return false
end

-- Name aus Eingabe: exakt (ohne Groß/Klein), sonst eindeutiger Anfang, sonst eindeutiges Teilwort.
-- Rückgabe: name oder nil plus Liste der Kandidaten.
function Manager:find(query)
  query = stripCodes(query):lower()
  if query == "" then return nil, {} end
  local starts, contains = {}, {}
  for _, e in ipairs(self:list()) do
    local n, t = e.name:lower(), e.title:lower()
    if n == query or t == query then return e.name, { e.name } end
    if n:sub(1, #query) == query or t:sub(1, #query) == query then starts[#starts + 1] = e.name
    elseif n:find(query, 1, true) or t:find(query, 1, true) then contains[#contains + 1] = e.name end
  end
  if #starts == 1 then return starts[1], starts end
  if #starts == 0 and #contains == 1 then return contains[1], contains end
  local all = {}
  for _, n in ipairs(starts) do all[#all + 1] = n end
  for _, n in ipairs(contains) do all[#all + 1] = n end
  return nil, all
end

-- Menge der Namen samt aller Pflichtabhängigkeiten (rekursiv, nur installierte).
function Manager:withDeps(names)
  local set, queue = {}, {}
  for n in pairs(names) do queue[#queue + 1] = n end
  while #queue > 0 do
    local n = table.remove(queue)
    if not set[n] and self:exists(n) then
      set[n] = true
      for _, d in ipairs(self.api.deps(n) or {}) do queue[#queue + 1] = d end
    end
  end
  return set
end

-- Addons, die `name` als Pflichtabhängigkeit haben und aktiv sind.
function Manager:dependents(name)
  local out = {}
  for _, e in ipairs(self:list()) do
    if e.enabled then
      for _, d in ipairs(self.api.deps(e.name) or {}) do
        if d == name then out[#out + 1] = e.name break end
      end
    end
  end
  return out
end

function Manager:enabledSet()
  local set = {}
  for _, e in ipairs(self:list()) do if e.enabled then set[e.name] = true end end
  return set
end

-- Ein Addon an oder aus. An: Abhängigkeiten mit an. Aus: das eigene Addon bleibt immer an.
-- Rückgabe: Liste der tatsächlich geänderten Namen.
function Manager:setEnabled(name, on)
  local changed = {}
  if on then
    for n in pairs(self:withDeps({ [name] = true })) do
      if not self:isEnabled(n) then self:_set(n, true); changed[#changed + 1] = n end
    end
  elseif name ~= self.selfName and self:isEnabled(name) then
    self:_set(name, false); changed[#changed + 1] = name
  end
  table.sort(changed)
  if #changed > 0 then self.api.saveChanges() end
  -- Keine Nachprüfung über den Client: der meldet bis zum Reload den alten Zustand.
  return changed, {}
end

-- Was ein Profil ändern würde: genau die Profiladdons samt Abhängigkeiten und dem eigenen Addon an,
-- alles andere aus. Nicht installierte Profileinträge landen in `missing`.
function Manager:plan(profileSet)
  local wanted = {}
  local missing = {}
  for n in pairs(profileSet) do
    if self:exists(n) then wanted[n] = true else missing[#missing + 1] = n end
  end
  if self.selfName then wanted[self.selfName] = true end
  wanted = self:withDeps(wanted)
  local enable, disable = {}, {}
  for _, e in ipairs(self:list()) do
    if wanted[e.name] and not e.enabled then enable[#enable + 1] = e.name end
    if not wanted[e.name] and e.enabled then disable[#disable + 1] = e.name end
  end
  table.sort(enable); table.sort(disable); table.sort(missing)
  return { enable = enable, disable = disable, missing = missing, wanted = wanted }
end

function Manager:apply(plan)
  for _, n in ipairs(plan.enable) do self:_set(n, true) end
  for _, n in ipairs(plan.disable) do self:_set(n, false) end
  if #plan.enable + #plan.disable > 0 then self.api.saveChanges() end
end

-- Anzahl Addons, deren Zustand erst nach einem Reload stimmt.
function Manager:pendingCount()
  local c = 0
  for _, e in ipairs(self:list()) do if e.pending then c = c + 1 end end
  return c
end

-- Reload, außer im Kampf. Rückgabe: true oder false plus Grund.
function Manager:reload()
  if self.api.inCombat() then return false, "combat" end
  self.api.reload()
  return true
end

return Manager
