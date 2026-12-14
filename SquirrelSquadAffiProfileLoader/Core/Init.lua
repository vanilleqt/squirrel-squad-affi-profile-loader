local addonName, SST = ...

-- Verdrahtung: SavedVariables, Chatbefehle /affi und /rl, Addon Menü an der Minimap.
local PREFIX = "|cffc08040Affi|r "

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
    openOptions = SST.Options and SST.Options.open,
    toggleMinimap = SST.MinimapButton and function()
      local show = not SST.MinimapButton.isShown()
      SST.MinimapButton.setShown(show)
      return show
    end,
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

SLASH_SQUIRRELAFFI1 = "/affi"
SlashCmdList.SQUIRRELAFFI = function(msg) SST.run(msg) end

SLASH_SQUIRRELAFFIRL1 = "/rl"
SlashCmdList.SQUIRRELAFFIRL = function() SST.run("rl") end

function SquirrelSquadAffi_OnCompartmentClick()
  SST.run("")
end

local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:SetScript("OnEvent", function(self, _, name)
  if name ~= addonName then return end
  self:UnregisterEvent("ADDON_LOADED")
  SquirrelSquadAffiDB = SquirrelSquadAffiDB or {}
  SST.init(SquirrelSquadAffiDB)
  if SST.MinimapButton then SST.MinimapButton.create() end
  if SST.Options then SST.Options.register() end
end)
