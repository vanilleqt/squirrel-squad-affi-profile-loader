local load = require("spec.helpers.load")
local fakeapi = require("spec.helpers.fakeapi")

local function setup()
  local SST = load({ "Core/Manager.lua" })
  local api = fakeapi.new({
    { name = "SquirrelSquadAffiProfileLoader", state = 2, loaded = true, meta = { Category = "Development Tools" } },
    { name = "QuestieDB", state = 2, loaded = true, meta = { Category = "Quests", ["Category-deDE"] = "Quests (de)" } },
    { name = "SquirrelSquadNutGrinder", deps = { "QuestieDB" }, state = 0, meta = { Category = "Quests" } },
    { name = "Details", state = 2, loaded = true },
    { name = "Details_Streamer", deps = { "Details" }, state = 0 },
    { name = "Details_TinyThreat", deps = { "Details" }, state = 2, loaded = true },
    { name = "AtlasLootClassic", state = 2, loaded = true },
    { name = "AtlasBIStooltips", deps = { "AtlasLootClassic" }, state = 0, meta = { Group = "AtlasLootClassic" } },
    { name = "Auc-Advanced", deps = { "Stubby" }, state = 2, loaded = true },
    { name = "Auc-Advanced-SourceIndex", deps = { "Auc-Advanced" }, state = 2, loaded = true,
      meta = { Category = "Auctioneer Revisited Data" } },
    { name = "Stubby", state = 2, loaded = true },
  })
  return SST.Manager.new(api, "SquirrelSquadAffiProfileLoader")
end

local function shape(tree)
  local out = {}
  for _, c in ipairs(tree) do
    local nodes = {}
    for _, n in ipairs(c.nodes) do
      local kids = {}
      for _, k in ipairs(n.children) do kids[#kids + 1] = k.name end
      nodes[#nodes + 1] = { n.entry.name, kids }
    end
    out[#out + 1] = { c.name, nodes }
  end
  return out
end

describe("Manager:tree", function()
  it("gruppiert nach Kategorie, Gruppe und Namensmuster, Sonstige zuletzt", function()
    local m = setup()
    assert.are.same({
      { "Development Tools", { { "SquirrelSquadAffiProfileLoader", {} } } },
      { "Quests", { { "SquirrelSquadNutGrinder", {} } } },
      { "Quests (de)", { { "QuestieDB", {} } } },
      { "Sonstige", {
        { "AtlasLootClassic", { "AtlasBIStooltips" } },
        { "Auc-Advanced", { "Auc-Advanced-SourceIndex" } },
        { "Details", { "Details_Streamer", "Details_TinyThreat" } },
        { "Stubby", {} },
      } },
    }, shape(m:tree()))
  end)

  it("zählt aktive Module und filtert bis in die Module", function()
    local m = setup()
    local tree = m:tree("streamer")
    assert.are.same({ { "Sonstige", { { "Details", { "Details_Streamer" } } } } }, shape(tree))
    local details = tree[1].nodes[1]
    assert.are.equal(1, details.enabled)
    assert.are.equal(2, details.total)
  end)
  it("filtert nach an und aus, Module eingeschlossen", function()
    local m = setup()
    assert.are.same({
      { "Quests", { { "SquirrelSquadNutGrinder", {} } } },
      { "Sonstige", {
        { "AtlasLootClassic", { "AtlasBIStooltips" } },
        { "Details", { "Details_Streamer" } },
      } },
    }, shape(m:tree(nil, { show = "off" })))
    local on = shape(m:tree(nil, { show = "on" }))
    assert.are.same({ "Details", { "Details_TinyThreat" } }, on[#on][2][3])
  end)

  it("zeigt im Bearbeitungsmodus den Profilzustand statt des Clientzustands", function()
    local m = setup()
    local inProfile = { SquirrelSquadNutGrinder = true, Details_Streamer = true }
    local tree = m:tree(nil, { state = function(e) return inProfile[e.name] or false end, show = "on" })
    assert.are.same({
      { "Quests", { { "SquirrelSquadNutGrinder", {} } } },
      { "Sonstige", { { "Details", { "Details_Streamer" } } } },
    }, shape(tree))
    assert.is_true(tree[1].nodes[1].entry.on)
    assert.is_false(tree[2].nodes[1].entry.on)
    assert.are.equal(1, tree[2].nodes[1].enabled)
    assert.are.equal(1, tree[1].enabled)
  end)
end)
