local load = require("spec.helpers.load")
local fakeapi = require("spec.helpers.fakeapi")

-- Attrappe: jede unbekannte Methode ist ein No-op, Breiten sind Zahlen, Sichtbarkeit wird gemerkt.
local function obj()
  local o = { shown = true }
  return setmetatable(o, { __index = function(t, k)
    if type(k) ~= "string" or not k:find("^%u") then return nil end
    local fn
    if k == "Show" then fn = function(self) self.shown = true end
    elseif k == "Hide" then fn = function(self) self.shown = false end
    elseif k == "IsShown" then fn = function(self) return self.shown end
    elseif k == "SetShown" then fn = function(self, v) self.shown = v and true or false end
    elseif k == "SetText" then fn = function(self, v) self.text = v end
    elseif k == "GetText" then fn = function(self) return self.text end
    elseif k == "SetScript" then fn = function(self, name, f) self[name] = f end
    elseif k == "HookScript" then fn = function(self, name, f) self[name] = f end
    elseif k == "SetChecked" then fn = function(self, v) self.checked = v end
    elseif k == "GetChecked" then fn = function(self) return self.checked end
    elseif k == "GetParent" then fn = function(self) return self.parent end
    elseif k == "GetFontString" or k == "CreateFontString" or k == "CreateTexture" then fn = function() return obj() end
    elseif k == "GetStringWidth" then fn = function() return 50 end
    elseif k == "GetWidth" then fn = function() return 140 end
    elseif k == "GetHeight" then fn = function() return 300 end
    elseif k == "StartSizing" then fn = function(self) self.sizing = true end
    elseif k == "StopMovingOrSizing" then fn = function(self) self.sizing = false end
    elseif k == "GetPoint" then fn = function() return "CENTER", nil, "CENTER", 0, 0 end
    else fn = function() end end
    rawset(t, k, fn)
    return fn
  end })
end

describe("Window", function()
  it("baut den Baum, klappt auf und schaltet per Häkchen", function()
    local frames = {}
    _G.CreateFrame = function(_, name, parent)
      local o = obj(); o.parent = parent
      if name then _G[name] = o end
      frames[#frames + 1] = o
      return o
    end
    _G.UIParent, _G.UISpecialFrames, _G.GameTooltip = obj(), {}, obj()
    _G.tinsert = table.insert
    _G.SquirrelSquadAffiDB = {}
    local SST = load({ "Core/Manager.lua", "Core/Profiles.lua", "Core/Commands.lua", "UI/Window.lua" })
    local api = fakeapi.standard()
    SST.manager = SST.Manager.new(api, "SquirrelSquadAffiProfileLoader")
    SST.profiles = SST.Profiles.new(SquirrelSquadAffiDB)
    SST.print = function() end
    SST.run = function() end

    SST.Window.toggle()
    assert.is_true(SST.Window.isShown())
    SST.Window.refresh()
    local f = _G.SquirrelSquadAffiFrame
    local function visible()
      local out = {}
      for _, r in ipairs(f.rows) do if r.shown then out[#out + 1] = r.kind .. ":" .. r.key end end
      return out
    end
    assert.are.same({ "header:Sonstige", "addon:Details", "addon:Questie", "addon:QuestieDB",
                      "addon:SquirrelSquadAffiProfileLoader", "addon:SquirrelSquadHerbRunner", "addon:SquirrelSquadNutGrinder" }, visible())

    -- Details aufklappen zeigt das Modul
    f.rows[2].toggle.OnClick(f.rows[2].toggle)
    assert.are.equal("addon:Details_Streamer", visible()[3])

    -- Häkchen bei Questie entfernen schaltet ab
    local q = f.rows[4]
    assert.are.equal("Questie", q.key)
    q.check.checked = false
    q.check.OnClick(q.check)
    assert.are.equal(0, api.enableState("Questie"))

    -- Kategorie zuklappen
    f.rows[1].OnMouseUp(f.rows[1])
    assert.are.same({ "header:Sonstige" }, visible())
    _G.CreateFrame, _G.SquirrelSquadAffiFrame, _G.SquirrelSquadAffiDB = nil, nil, nil
  end)

  it("bearbeitet Profile, filtert an und aus und ändert die Größe", function()
    _G.CreateFrame = function(_, name, parent)
      local o = obj(); o.parent = parent
      if name then _G[name] = o end
      return o
    end
    _G.UIParent, _G.UISpecialFrames, _G.GameTooltip = obj(), {}, obj()
    _G.tinsert = table.insert
    _G.IsShiftKeyDown = function() return false end
    _G.SquirrelSquadAffiDB = {}
    local SST = load({ "Core/Manager.lua", "Core/Profiles.lua", "Core/Commands.lua", "UI/Window.lua" })
    local api = fakeapi.standard()
    SST.manager = SST.Manager.new(api, "SquirrelSquadAffiProfileLoader")
    SST.profiles = SST.Profiles.new(SquirrelSquadAffiDB)
    local runs, printed = {}, {}
    SST.print = function(s) printed[#printed + 1] = s end
    SST.run = function(msg) runs[#runs + 1] = msg end
    SST.profiles:save("dev", { Questie = true, QuestieDB = true })

    SST.Window.toggle()
    local f = _G.SquirrelSquadAffiFrame
    local function rowOf(name)
      for _, r in ipairs(f.rows) do if r.shown and r.key == name then return r end end
    end
    local function visible()
      local out = {}
      for _, r in ipairs(f.rows) do if r.shown and r.kind == "addon" then out[#out + 1] = r.key end end
      return out
    end

    -- Klick auf das Profil öffnet es zum Bearbeiten, Häkchen zeigen das Profil
    local b = f.profileButtons[1]
    b.OnClick(b, "LeftButton")
    assert.are.equal("dev", SST.Window.editing())
    assert.is_true(f.edit.shown)
    assert.are.equal("dev", f.nameBox.text)
    assert.is_true(rowOf("Questie").check.checked)
    assert.is_false(rowOf("Details").check.checked)

    -- Häkchen ändert nur das Profil, nicht den Client
    local d = rowOf("Details").check
    d.checked = true
    d.OnClick(d)
    assert.are.equal(2, api.enableState("Details"))
    local q = rowOf("Questie").check
    q.checked = false
    q.OnClick(q)
    assert.are.equal(2, api.enableState("Questie"))
    assert.is_true(rowOf("Details").check.checked)

    -- Umbenennen und speichern
    f.nameBox.text = "dev nut"
    f.edit.save.OnClick(f.edit.save)
    assert.is_nil(SST.Window.editing())
    assert.is_false(f.edit.shown)
    assert.are.same({ "dev nut" }, SST.profiles:names())
    assert.are.same({ Details = true, QuestieDB = true }, (SST.profiles:get("dev nut")))

    -- Laden aus dem Bearbeitungsbalken speichert und lädt
    b.OnClick(b, "LeftButton")
    f.edit.load.OnClick(f.edit.load)
    assert.are.same({ "profil dev nut" }, runs)
    assert.is_nil(SST.Window.editing())

    -- Abbrechen verwirft Änderungen
    b.OnClick(b, "LeftButton")
    local h = rowOf("SquirrelSquadHerbRunner").check
    h.checked = true
    h.OnClick(h)
    f.edit.cancel.OnClick(f.edit.cancel)
    assert.are.same({ Details = true, QuestieDB = true }, (SST.profiles:get("dev nut")))

    -- Filter An und Aus: beschriftet und mit Tooltip
    assert.are.equal("Zeige:", f.filterLabel.text)
    assert.are.equal("function", type(f.filterButtons.off.OnEnter))
    f.filterButtons.off.OnClick(f.filterButtons.off)
    assert.are.same({ "Details", "Details_Streamer", "SquirrelSquadHerbRunner", "SquirrelSquadNutGrinder" }, visible())
    assert.are.equal("off", SquirrelSquadAffiDB.ui.show)
    f.filterButtons.on.OnClick(f.filterButtons.on)
    assert.are.same({ "Details", "Questie", "QuestieDB", "SquirrelSquadAffiProfileLoader" }, visible())
    f.filterButtons.all.OnClick(f.filterButtons.all)
    assert.are.equal(6, #visible())

    -- Größe ändern über den Griff, Größe bleibt gespeichert
    f.grip.OnMouseDown(f.grip, "LeftButton")
    assert.is_true(f.sizing)
    f.grip.OnMouseUp(f.grip, "LeftButton")
    assert.is_false(f.sizing)
    assert.are.same({ 140, 300 }, SquirrelSquadAffiDB.ui.size)
    _G.CreateFrame, _G.SquirrelSquadAffiFrame, _G.SquirrelSquadAffiDB, _G.IsShiftKeyDown = nil, nil, nil, nil
  end)

  it("Minimap Knopf und Optionseintrag", function()
    _G.CreateFrame = function(_, name, parent)
      local o = obj(); o.parent = parent
      if name then _G[name] = o end
      return o
    end
    _G.Minimap, _G.GameTooltip = obj(), obj()
    _G.IsShiftKeyDown = function() return false end
    _G.SquirrelSquadAffiDB = {}
    local registered
    _G.Settings = {
      RegisterCanvasLayoutCategory = function(panel, title) registered = { panel = panel, title = title, GetID = function() return 7 end } return registered end,
      RegisterAddOnCategory = function() end,
      OpenToCategory = function(id) registered.opened = id end,
    }
    local SST = load({ "UI/MinimapButton.lua", "UI/Options.lua" })
    local runs = {}
    SST.run = function(msg) runs[#runs + 1] = msg end
    local b = SST.MinimapButton.create()
    assert.is_true(b.shown)
    b.OnClick(b, "LeftButton")
    b.OnClick(b, "RightButton")
    assert.are.same({ "", "optionen" }, runs)
    SST.MinimapButton.setShown(false)
    assert.is_false(b.shown)
    assert.is_true(SquirrelSquadAffiDB.minimap.hide)
    SST.Options.register()
    assert.are.equal("Squirrel Squad Affi Profile Loader", registered.title)
    SST.Options.open()
    assert.are.equal(7, registered.opened)
    _G.CreateFrame, _G.Minimap, _G.Settings, _G.SquirrelSquadAffiDB, _G.SquirrelSquadAffiMinimapButton, _G.IsShiftKeyDown = nil, nil, nil, nil, nil, nil
  end)
end)
