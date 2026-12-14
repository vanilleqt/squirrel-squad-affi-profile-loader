local load = require("spec.helpers.load")

-- Client Nachbau wie im Spieltest 14-12-2026 beobachtet: Umschalten ohne Charakter
-- ändert nur den Eintrag „alle“, die Abfrage mit Charakter liest den Charaktereintrag.
local function fakeClient()
  local all, char = { Details = true }, { Details = true }
  local C = {}
  C.GetNumAddOns = function() return 1 end
  C.GetAddOnInfo = function() return "Details", "Details!", "", true, nil end
  C.GetAddOnEnableState = function(name, who)
    if who then return char[name] and 2 or 0 end
    return all[name] and 2 or 0
  end
  C.EnableAddOn = function(name, who) if who then char[name] = true else all[name] = true end end
  C.DisableAddOn = function(name, who) if who then char[name] = nil else all[name] = nil end end
  C.IsAddOnLoaded = function() return true end
  C.IsAddOnLoadOnDemand = function() return false end
  C.GetAddOnDependencies = function() end
  C.SaveAddOns = function() end
  C.GetAddOnMetadata = function() return nil end
  return C
end

describe("Manager.wowApi", function()
  it("Abschalten wirkt auch für den aktuellen Charakter", function()
    local SST = load({ "Core/Manager.lua" })
    local m = SST.Manager.new(SST.Manager.wowApi(fakeClient(), "Vanillebacon"), "SquirrelSquadAffiProfileLoader")
    local changed, stuck = m:setEnabled("Details", false)
    assert.are.same({ "Details" }, changed)
    assert.are.same({}, stuck)
    assert.are.equal(0, m.api.enableState("Details"))
    assert.are.equal(0, m.api.enableStateAll("Details"))
    assert.is_true(m:list()[1].pending)
    m:setEnabled("Details", true)
    assert.are.equal(2, m.api.enableState("Details"))
  end)
end)
