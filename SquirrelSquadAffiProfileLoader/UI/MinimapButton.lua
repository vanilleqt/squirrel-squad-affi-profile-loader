local addonName, SST = ...

-- Runder Knopf am Minimaprand: Linksklick Fenster, Rechtsklick Optionen, Shift und Klick Reload.
-- Ziehen verschiebt ihn, /affi minimap blendet ihn aus.
local MinimapButton = {}
SST.MinimapButton = MinimapButton

MinimapButton.DEFAULT_ANGLE = 200
MinimapButton.ICON = "Interface\AddOns\\" .. addonName .. "\Media\Icon"
local button

function MinimapButton.position(angle, radius)
  local r = math.rad(angle)
  return math.cos(r) * radius, math.sin(r) * radius
end

function MinimapButton.angleFrom(cursorX, cursorY, centerX, centerY)
  return math.deg(math.atan2(cursorY - centerY, cursorX - centerX)) % 360
end

local function settings()
  SquirrelSquadAffiDB.minimap = SquirrelSquadAffiDB.minimap or {}
  local s = SquirrelSquadAffiDB.minimap
  s.angle = s.angle or MinimapButton.DEFAULT_ANGLE
  return s
end

local function radius()
  local w = Minimap:GetWidth()
  return (type(w) == "number" and w > 0 and w / 2 or 70) + 10
end

local function place()
  local x, y = MinimapButton.position(settings().angle, radius())
  button:ClearAllPoints()
  button:SetPoint("CENTER", Minimap, "CENTER", x, y)
end

local function onDragUpdate()
  local mx, my = Minimap:GetCenter()
  if not mx then return end
  local cx, cy = GetCursorPosition()
  local scale = Minimap:GetEffectiveScale()
  settings().angle = MinimapButton.angleFrom(cx / scale, cy / scale, mx, my)
  place()
end

function MinimapButton.onClick(mouse)
  if IsShiftKeyDown() then SST.run("rl")
  elseif mouse == "RightButton" then SST.run("optionen")
  else SST.run("") end
end

function MinimapButton.create()
  if button then return button end
  button = CreateFrame("Button", "SquirrelSquadAffiMinimapButton", Minimap)
  button:SetSize(31, 31)
  button:SetFrameStrata("MEDIUM")
  button:SetFrameLevel(8)
  button:RegisterForClicks("AnyUp")
  button:RegisterForDrag("LeftButton")
  button:SetHighlightTexture("Interface\Minimap\UI-Minimap-ZoomButton-Highlight")

  local bg = button:CreateTexture(nil, "BACKGROUND")
  bg:SetTexture("Interface\Minimap\UI-Minimap-Background")
  bg:SetSize(20, 20)
  bg:SetPoint("TOPLEFT", 7, -5)
  local icon = button:CreateTexture(nil, "ARTWORK")
  icon:SetTexture(MinimapButton.ICON)
  icon:SetSize(18, 18)
  icon:SetPoint("TOPLEFT", 7, -6)
  local border = button:CreateTexture(nil, "OVERLAY")
  border:SetTexture("Interface\Minimap\MiniMap-TrackingBorder")
  border:SetSize(53, 53)
  border:SetPoint("TOPLEFT")

  button:SetScript("OnClick", function(_, mouse) MinimapButton.onClick(mouse) end)
  button:SetScript("OnDragStart", function(self) self:SetScript("OnUpdate", onDragUpdate) end)
  button:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)
  button:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:AddLine("Squirrel Squad Affi Profile Loader")
    local pending = SST.manager and SST.manager:pendingCount() or 0
    if pending > 0 then GameTooltip:AddLine(("%d Änderungen warten auf Reload"):format(pending), 1, 0.82, 0) end
    GameTooltip:AddLine("Linksklick: Fenster", 0.8, 0.8, 0.8)
    GameTooltip:AddLine("Rechtsklick: Optionen", 0.8, 0.8, 0.8)
    GameTooltip:AddLine("Shift und Klick: neu laden", 0.8, 0.8, 0.8)
    GameTooltip:AddLine("Ziehen: verschieben", 0.6, 0.6, 0.6)
    GameTooltip:Show()
  end)
  button:SetScript("OnLeave", function() GameTooltip:Hide() end)

  place()
  button:SetShown(not settings().hide)
  return button
end

function MinimapButton.isShown()
  return not settings().hide
end

function MinimapButton.setShown(show)
  settings().hide = not show or nil
  if button then button:SetShown(show and true or false) end
end
