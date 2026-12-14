local _, SST = ...

-- Chatbefehle /affi. `ctx` = { manager, profiles, print, toggleWindow, refresh }.
local Commands = {}
SST.Commands = Commands

local HELP = {
  "|cffffd100/affi|r Fenster öffnen oder schließen",
  "|cffffd100/affi liste [Filter]|r Addons mit Status",
  "|cffffd100/affi an <Addon>|r  |cffffd100/affi aus <Addon>|r umschalten (wirkt nach /rl)",
  "|cffffd100/affi nur <Addon> [Addon …]|r nur diese plus Abhängigkeiten an, dann Reload",
  "|cffffd100/affi speichern <Profil>|r aktuelle Auswahl als Profil",
  "|cffffd100/affi profil [Name]|r Profil laden und Reload, ohne Name: Profilliste",
  "|cffffd100/affi löschen <Profil>|r Profil entfernen",
  "|cffffd100/affi optionen|r Eintrag in den Spieloptionen öffnen",
  "|cffffd100/affi minimap|r Minimap Knopf ein oder aus",
  "|cffffd100/rl|r oder |cffffd100/affi rl|r Oberfläche neu laden",
}

local ALIASES = {
  hilfe = "help", help = "help", ["?"] = "help",
  liste = "list", list = "list", ls = "list",
  an = "on", on = "on", ein = "on", enable = "on",
  aus = "off", off = "off", disable = "off",
  nur = "only", only = "only", solo = "only",
  speichern = "save", save = "save",
  profil = "profile", profile = "profile", profiles = "profile", profile_list = "profile",
  ["löschen"] = "delete", loeschen = "delete", delete = "delete", del = "delete",
  rl = "reload", reload = "reload",
  status = "status", diag = "status",
  optionen = "options", options = "options", opt = "options",
  minimap = "minimap", mm = "minimap",
}

local function joinNames(list, max)
  max = max or 12
  local shown = {}
  for i = 1, math.min(#list, max) do shown[i] = list[i] end
  local s = table.concat(shown, ", ")
  if #list > max then s = s .. (" und %d weitere"):format(#list - max) end
  return s
end
Commands.joinNames = joinNames

local function resolveAddon(ctx, query)
  local name, candidates = ctx.manager:find(query)
  if name then return name end
  if #candidates == 0 then
    ctx.print(("Kein Addon gefunden für „%s“."):format(query))
  else
    ctx.print(("„%s“ ist mehrdeutig: %s"):format(query, joinNames(candidates)))
  end
  return nil
end

local function doReload(ctx)
  local ok = ctx.manager:reload()
  if not ok then ctx.print("Im Kampf kein Reload. Danach |cffffd100/rl|r eingeben.") end
  return ok
end

local function applyPlan(ctx, plan, label)
  if #plan.missing > 0 then ctx.print("Nicht installiert, übersprungen: " .. joinNames(plan.missing)) end
  if #plan.enable + #plan.disable == 0 then
    ctx.print(label .. ": schon aktiv.")
    if ctx.manager:pendingCount() > 0 then doReload(ctx) end
    return
  end
  ctx.manager:apply(plan)
  ctx.print(("%s: %d an, %d aus. Lade neu …"):format(label, #plan.enable, #plan.disable))
  if ctx.refresh then ctx.refresh() end
  doReload(ctx)
end

local handlers = {}

function handlers.help(ctx)
  ctx.print("Squirrel Squad Affi Profile Loader, Befehle:")
  for _, line in ipairs(HELP) do ctx.print("  " .. line) end
end

function handlers.list(ctx, rest)
  local list = ctx.manager:list(rest)
  if #list == 0 then ctx.print("Keine Addons gefunden.") return end
  for _, e in ipairs(list) do
    local mark = e.enabled and "|cff40ff40an|r" or "|cff808080aus|r"
    local extra = e.pending and " |cffffd100(nach Reload)|r" or ""
    if e.enabled and not e.loaded and not e.pending then
      extra = e.onDemand and " |cff9090ff(bei Bedarf)|r" or (" |cffff6060(" .. tostring(e.reason) .. ")|r")
    end
    ctx.print(("  %s  %s |cff808080%s|r%s"):format(mark, e.title, e.name ~= e.title and e.name or "", extra))
  end
  ctx.print(("%d Addons."):format(#list))
end

local function toggle(ctx, rest, on)
  if rest == "" then ctx.print("Welches Addon? Beispiel: |cffffd100/affi " .. (on and "an" or "aus") .. " Questie|r") return end
  local name = resolveAddon(ctx, rest)
  if not name then return end
  if not on and name == ctx.manager.selfName then ctx.print("Der Affi Profile Loader bleibt an.") return end
  local changed, stuck = ctx.manager:setEnabled(name, on)
  if stuck and #stuck > 0 then ctx.print("|cffff6060Client hat nicht übernommen:|r " .. joinNames(stuck) .. ". Details: |cffffd100/affi status " .. name .. "|r") end
  if #changed == 0 then
    ctx.print(("%s ist schon %s."):format(name, on and "an" or "aus"))
  else
    ctx.print(("%s: %s. Mit |cffffd100/rl|r übernehmen."):format(on and "An" or "Aus", joinNames(changed)))
    if not on then
      local deps = ctx.manager:dependents(name)
      if #deps > 0 then ctx.print("Achtung, braucht " .. name .. ": " .. joinNames(deps)) end
    end
  end
  if ctx.refresh then ctx.refresh() end
end

function handlers.on(ctx, rest) toggle(ctx, rest, true) end
function handlers.off(ctx, rest) toggle(ctx, rest, false) end

function handlers.only(ctx, rest)
  local set, any = {}, false
  for word in rest:gmatch("%S+") do
    local name = resolveAddon(ctx, word)
    if not name then return end
    set[name] = true; any = true
  end
  if not any then ctx.print("Welche Addons? Beispiel: |cffffd100/affi nur SquirrelSquadNutGrinder|r") return end
  applyPlan(ctx, ctx.manager:plan(set), "Nur")
end

function handlers.save(ctx, rest)
  if rest == "" then ctx.print("Profilname fehlt. Beispiel: |cffffd100/affi speichern dev-nut|r") return end
  local key = ctx.profiles:save(rest, ctx.manager:enabledSet())
  ctx.print(("Profil „%s“ gespeichert (%d Addons)."):format(key, ctx.profiles:count(key)))
  if ctx.refresh then ctx.refresh() end
end

function handlers.profile(ctx, rest)
  if rest == "" then
    local names = ctx.profiles:names()
    if #names == 0 then ctx.print("Noch keine Profile. Anlegen mit |cffffd100/affi speichern <Name>|r.") return end
    ctx.print("Profile:")
    for _, n in ipairs(names) do ctx.print(("  %s (%d Addons)"):format(n, ctx.profiles:count(n))) end
    return
  end
  local set, key = ctx.profiles:get(rest)
  if not set then ctx.print(("Profil „%s“ gibt es nicht."):format(rest)) return end
  applyPlan(ctx, ctx.manager:plan(set), "Profil " .. key)
end

function handlers.delete(ctx, rest)
  local key = ctx.profiles:delete(rest)
  if key then ctx.print(("Profil „%s“ gelöscht."):format(key)) else ctx.print(("Profil „%s“ gibt es nicht."):format(rest)) end
  if ctx.refresh then ctx.refresh() end
end

function handlers.reload(ctx) doReload(ctx) end

function handlers.options(ctx)
  if ctx.openOptions then ctx.openOptions() end
end

function handlers.minimap(ctx)
  if not ctx.toggleMinimap then return end
  ctx.print(ctx.toggleMinimap() and "Minimap Knopf an." or "Minimap Knopf aus. Wieder an mit |cffffd100/affi minimap|r.")
end

-- Diagnose: Rohwerte des Clients zu einem Addon.
function handlers.status(ctx, rest)
  local name = resolveAddon(ctx, rest)
  if not name then return end
  local api = ctx.manager.api
  local w = ctx.manager.wanted and ctx.manager.wanted[name]
  ctx.print(("%s: Client Charakter %s, alle %s, geladen %s, bei Bedarf %s, nach Reload %s"):format(name,
    tostring(api.enableState(name)), tostring(api.enableStateAll and api.enableStateAll(name) or "?"),
    tostring(api.loaded(name)), tostring(api.onDemand and api.onDemand(name) or false),
    w == nil and "wie Client" or (w and "an" or "aus")))
end

function Commands.run(ctx, msg)
  msg = (msg or ""):gsub("^%s+", ""):gsub("%s+$", "")
  if msg == "" then
    if ctx.toggleWindow then ctx.toggleWindow() else handlers.help(ctx) end
    return
  end
  local word, rest = msg:match("^(%S+)%s*(.-)$")
  local cmd = ALIASES[word] or ALIASES[(word:gsub("[A-Z]", string.lower))]
  if not cmd then
    ctx.print(("Unbekannter Befehl „%s“."):format(word))
    handlers.help(ctx)
    return
  end
  handlers[cmd](ctx, rest)
end

return Commands
