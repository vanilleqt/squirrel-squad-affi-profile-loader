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
