local _, SST = ...

-- Eintrag in Optionen > AddOns: Fenster öffnen, Minimap Knopf an oder aus, Befehle.
local Options = {}
SST.Options = Options

local TITLE = "Squirrel Squad Affi Profile Loader"
local category, panel

local HELP = {
  "|cffffd100/affi|r Fenster öffnen oder schließen",
  "|cffffd100/affi liste [Filter]|r Addons mit Status",
  "|cffffd100/affi an <Addon>|r, |cffffd100/affi aus <Addon>|r umschalten, wirkt nach /rl",
  "|cffffd100/affi nur <Addon> …|r nur diese plus Abhängigkeiten, dann Reload",
  "|cffffd100/affi speichern <Profil>|r, |cffffd100/affi profil <Name>|r, |cffffd100/affi löschen <Profil>|r",
  "|cffffd100/affi minimap|r Minimap Knopf ein oder aus",
  "|cffffd100/rl|r Oberfläche neu laden",
}

local function build()
  panel = CreateFrame("Frame")
  panel.name = TITLE

  local title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
  title:SetPoint("TOPLEFT", 16, -16)
  title:SetText(TITLE)

  local sub = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
  sub:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -8)
  sub:SetText("Addons an und aus schalten, Profile laden, neu laden. Gilt für alle Charaktere.")

  local open = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
  open:SetSize(160, 24)
  open:SetPoint("TOPLEFT", sub, "BOTTOMLEFT", 0, -16)
  open:SetText("Fenster öffnen")
  open:SetScript("OnClick", function()
    if SettingsPanel and SettingsPanel.IsShown and SettingsPanel:IsShown() then HideUIPanel(SettingsPanel) end
    if SST.Window and not SST.Window.isShown() then SST.Window.toggle() end
  end)

  local mm = CreateFrame("CheckButton", nil, panel, "UICheckButtonTemplate")
  mm:SetPoint("TOPLEFT", open, "BOTTOMLEFT", -2, -12)
  mm:SetScript("OnClick", function(self) SST.MinimapButton.setShown(self:GetChecked() and true or false) end)
  mm:SetScript("OnShow", function(self) self:SetChecked(SST.MinimapButton.isShown()) end)
  local mmText = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
  mmText:SetPoint("LEFT", mm, "RIGHT", 4, 0)
  mmText:SetText("Minimap Knopf anzeigen")
  panel.minimapCheck = mm

  local head = panel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
  head:SetPoint("TOPLEFT", mm, "BOTTOMLEFT", 2, -16)
  head:SetText("Befehle")
  local prev = head
  for _, line in ipairs(HELP) do
    local fs = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    fs:SetPoint("TOPLEFT", prev, "BOTTOMLEFT", 0, -6)
    fs:SetText(line)
    prev = fs
  end
end

function Options.register()
  if panel then return end
  build()
  if Settings and Settings.RegisterCanvasLayoutCategory then
    category = Settings.RegisterCanvasLayoutCategory(panel, TITLE)
    Settings.RegisterAddOnCategory(category)
  elseif InterfaceOptions_AddCategory then
    InterfaceOptions_AddCategory(panel)
  end
end

function Options.open()
  if category and Settings and Settings.OpenToCategory then
    Settings.OpenToCategory(category:GetID())
  elseif InterfaceOptionsFrame_OpenToCategory then
    InterfaceOptionsFrame_OpenToCategory(panel)
  end
end

return Options
