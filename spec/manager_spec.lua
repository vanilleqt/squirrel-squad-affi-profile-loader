local load = require("spec.helpers.load")
local fakeapi = require("spec.helpers.fakeapi")

local FILES = { "Core/Manager.lua" }

local function setup(api)
  local SST = load(FILES)
  api = api or fakeapi.standard()
  return SST.Manager.new(api, "SquirrelSquadAffiProfileLoader"), api
end

local function names(list)
  local out = {}
  for _, e in ipairs(list) do out[#out + 1] = e.name end
  return out
end

describe("Manager:list", function()
  it("sortiert nach Titel ohne Farbcodes", function()
    local m = setup()
    assert.are.same({ "Details", "Details_Streamer", "Questie", "QuestieDB", "SquirrelSquadAffiProfileLoader",
                      "SquirrelSquadHerbRunner", "SquirrelSquadNutGrinder" }, names(m:list()))
    local nut
    for _, e in ipairs(m:list()) do if e.name == "SquirrelSquadNutGrinder" then nut = e end end
    assert.are.equal("Squirrel Squad Nut Grinder", nut.title)
  end)

  it("filtert über Name und Titel", function()
    local m = setup()
    assert.are.same({ "SquirrelSquadAffiProfileLoader", "SquirrelSquadHerbRunner", "SquirrelSquadNutGrinder" }, names(m:list("squad")))
    assert.are.same({ "Details" }, names(m:list("damage")))
  end)

  it("markiert offenen Reload, aber nicht bei Bedarf geladene Addons", function()
    local m, api = setup()
    api.enable("SquirrelSquadNutGrinder")
    api.enable("Details_Streamer")
    local byName = {}
    for _, e in ipairs(m:list()) do byName[e.name] = e end
    assert.is_true(byName.SquirrelSquadNutGrinder.pending)
    assert.is_false(byName.Details_Streamer.pending)
    assert.is_false(byName.Questie.pending)
    assert.are.equal(1, m:pendingCount())
  end)
end)

describe("Manager:find", function()
  it("findet exakt, per Anfang und per eindeutigem Teilwort", function()
    local m = setup()
    assert.are.equal("Questie", (m:find("questie")))
    assert.are.equal("SquirrelSquadNutGrinder", (m:find("nut grinder")))
    assert.are.equal("SquirrelSquadHerbRunner", (m:find("herb")))
  end)

  it("meldet Mehrdeutigkeit mit Kandidaten", function()
    local m = setup()
    local name, candidates = m:find("squirrel")
    assert.is_nil(name)
    assert.are.equal(3, #candidates)
  end)
end)

describe("Manager:setEnabled", function()
  it("schaltet Abhängigkeiten mit an und speichert", function()
    local api = fakeapi.standard()
    api.disable("QuestieDB")
    local m = setup(api)
    api.calls = {}
    local changed = m:setEnabled("SquirrelSquadNutGrinder", true)
    assert.are.same({ "QuestieDB", "SquirrelSquadNutGrinder" }, changed)
    assert.are.equal(1, api.saves)
  end)

  it("lässt die Affi Loader selbst an", function()
    local m, api = setup()
    assert.are.same({}, m:setEnabled("SquirrelSquadAffiProfileLoader", false))
    assert.are.equal(2, api.enableState("SquirrelSquadAffiProfileLoader"))
  end)

  -- Befund Spieltest 14-12-2026 (GlowingBars): Der Client speichert das Abschalten (AddOns.txt sagt
  -- disabled), meldet über GetAddOnEnableState aber bis zum Reload noch den alten Zustand.
  it("zeigt eigene Änderungen, auch wenn der Client bis zum Reload den alten Zustand meldet", function()
    local api = fakeapi.standard()
    local m = setup(api)
    local real = {}
    for _, e in ipairs(m:list()) do real[e.name] = api.enableState(e.name) end
    api.enableState = function(name) return real[name] or 0 end
    local changed, stuck = m:setEnabled("Details", false)
    assert.are.same({ "Details" }, changed)
    assert.are.same({}, stuck)
    assert.are.same({ "-Details" }, api.calls)
    local byName = {}
    for _, e in ipairs(m:list()) do byName[e.name] = e end
    assert.is_false(byName.Details.enabled)
    assert.is_true(byName.Details.pending)
    -- zweiter Klick schaltet wieder an, obwohl der Client weiter 2 meldet
    assert.are.same({ "Details" }, (m:setEnabled("Details", true)))
    assert.are.same({ "-Details", "+Details" }, api.calls)
    assert.are.same({}, (m:setEnabled("Details", true)))
  end)

  it("nennt aktive Addons, die ein Addon brauchen", function()
    local m = setup()
    assert.are.same({ "Questie" }, m:dependents("QuestieDB"))
  end)
end)

describe("Manager:plan und apply", function()
  it("schaltet genau Profil, Abhängigkeiten und Affi Loader an, den Rest aus", function()
    local m, api = setup()
    local plan = m:plan({ SquirrelSquadNutGrinder = true, Fehlt = true })
    assert.are.same({ "SquirrelSquadNutGrinder" }, plan.enable)
    assert.are.same({ "Details", "Questie" }, plan.disable)
    assert.are.same({ "Fehlt" }, plan.missing)
    m:apply(plan)
    assert.are.equal(2, api.enableState("QuestieDB"))
    assert.are.equal(2, api.enableState("SquirrelSquadAffiProfileLoader"))
    assert.are.equal(0, api.enableState("Questie"))
  end)

  it("reloadet nicht im Kampf", function()
    local m, api = setup()
    api.combat = true
    local ok, why = m:reload()
    assert.is_false(ok)
    assert.are.equal("combat", why)
    api.combat = false
    assert.is_true(m:reload())
    assert.are.equal(1, api.reloads)
  end)
end)
