local addonName, SST = ...

-- Verdrahtung: SavedVariables, Chatbefehle /sqt und /rl, Addon Menü an der Minimap.
local PREFIX = "|cffc08040Toolbox|r "

function SST.print(msg)
  print(PREFIX .. tostring(msg))
end

local function refresh()
  if SST.Window and SST.Window.refresh then SST.Window.refresh() end
end

function SST.context()
  return {
    manager = SST.manager, profiles = SST.profiles, print = SST.print,
    toggleWindow = SST.Window and SST.Window.toggle, refresh = refresh,
  }
end

function SST.run(msg)
  if not SST.manager then SST.print("Noch nicht bereit.") return end
  SST.Commands.run(SST.context(), msg)
end

function SST.init(db, api)
  SST.db = db
  SST.profiles = SST.Profiles.new(db)
  SST.manager = SST.Manager.new(api or SST.Manager.wowApi(), addonName)
end

SLASH_SQUIRRELTOOLBOX1 = "/sqt"
SLASH_SQUIRRELTOOLBOX2 = "/toolbox"
SlashCmdList.SQUIRRELTOOLBOX = function(msg) SST.run(msg) end

SLASH_SQUIRRELTOOLBOXRL1 = "/rl"
SlashCmdList.SQUIRRELTOOLBOXRL = function() SST.run("rl") end

function SquirrelSquadToolbox_OnCompartmentClick()
  SST.run("")
end

local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:SetScript("OnEvent", function(self, _, name)
  if name ~= addonName then return end
  self:UnregisterEvent("ADDON_LOADED")
  SquirrelSquadToolboxDB = SquirrelSquadToolboxDB or {}
  SST.init(SquirrelSquadToolboxDB)
end)
