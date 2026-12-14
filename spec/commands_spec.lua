local load = require("spec.helpers.load")
local fakeapi = require("spec.helpers.fakeapi")

local FILES = { "Core/Manager.lua", "Core/Profiles.lua", "Core/Commands.lua" }

local function setup()
  local SST = load(FILES)
  local api = fakeapi.standard()
  local out = {}
  local ctx = {
    manager = SST.Manager.new(api, "SquirrelSquadAffiProfileLoader"),
    profiles = SST.Profiles.new({}),
    print = function(s) out[#out + 1] = s end,
  }
  return function(msg) SST.Commands.run(ctx, msg) end, api, ctx, out
end

local function has(out, needle)
  for _, s in ipairs(out) do if s:find(needle, 1, true) then return true end end
  return false
end

describe("Commands", function()
  it("an und aus schalten ohne Reload", function()
    local run, api, _, out = setup()
    run("an nut grinder")
    assert.are.equal(2, api.enableState("SquirrelSquadNutGrinder"))
    run("aus QuestieDB")
    assert.are.equal(0, api.enableState("QuestieDB"))
    assert.is_true(has(out, "braucht QuestieDB: Questie"))
    assert.are.equal(0, api.reloads)
  end)

  it("nur: Auswahl plus Abhängigkeiten, dann Reload", function()
    local run, api = setup()
    run("nur nutgrinder")
    assert.are.equal(2, api.enableState("SquirrelSquadNutGrinder"))
    assert.are.equal(2, api.enableState("QuestieDB"))
    assert.are.equal(0, api.enableState("Details"))
    assert.are.equal(1, api.reloads)
  end)

  it("Profil speichern, laden, löschen", function()
    local run, api, ctx, out = setup()
    run("speichern Spielen")
    run("nur herb")
    assert.are.equal(0, api.enableState("Questie"))
    run("profil spielen")
    assert.are.equal(2, api.enableState("Questie"))
    assert.are.equal(0, api.enableState("SquirrelSquadHerbRunner"))
    assert.are.equal(2, api.reloads)
    run("löschen Spielen")
    assert.are.same({}, ctx.profiles:names())
    assert.is_true(has(out, "gelöscht"))
  end)

  it("meldet Mehrdeutigkeit und unbekannte Befehle", function()
    local run, api, _, out = setup()
    run("an squirrel")
    assert.is_true(has(out, "mehrdeutig"))
    run("quatsch")
    assert.is_true(has(out, "Unbekannter Befehl"))
    assert.are.equal(0, #api.calls)
  end)

  it("minimap schaltet den Knopf um", function()
    local run, _, ctx, out = setup()
    local shown = true
    ctx.toggleMinimap = function() shown = not shown return shown end
    run("minimap")
    assert.is_false(shown)
    assert.is_true(has(out, "Minimap Knopf aus"))
  end)

  it("rl im Kampf gibt Hinweis statt Reload", function()
    local run, api, _, out = setup()
    api.combat = true
    run("rl")
    assert.are.equal(0, api.reloads)
    assert.is_true(has(out, "Im Kampf"))
  end)
end)

describe("Profiles", function()
  it("benennt um, auch nur in Groß und Klein, und lehnt belegte Namen ab", function()
    local SST = load({ "Core/Profiles.lua" })
    local p = SST.Profiles.new({})
    p:save("dev", { A = true })
    p:save("raid", { B = true })
    assert.are.equal("Dev Nut", p:rename("DEV", "Dev Nut"))
    assert.are.same({ "Dev Nut", "raid" }, p:names())
    assert.are.same({ A = true }, (p:get("dev nut")))
    assert.is_nil(p:rename("dev nut", "RAID"))
    assert.are.equal("DEV NUT", p:rename("dev nut", "DEV NUT"))
    assert.is_nil(p:rename("fehlt", "x"))
  end)
end)
