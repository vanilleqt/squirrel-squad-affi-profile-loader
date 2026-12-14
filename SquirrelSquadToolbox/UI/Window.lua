local _, SST = ...

-- Fenster: Addonliste mit Häkchen, Suche, Profilknöpfe, Reload.
local Window = {}
SST.Window = Window

local WIDTH, HEIGHT, ROW_H = 460, 560, 22
local WHITE = "Interface\\Buttons\\WHITE8X8"
local frame

local function backdrop(f, alpha)
  if not f.SetBackdrop then return end
  f:SetBackdrop({ bgFile = WHITE, edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 12,
                  insets = { left = 3, right = 3, top = 3, bottom = 3 } })
  f:SetBackdropColor(0.06, 0.06, 0.07, alpha or 0.95)
  f:SetBackdropBorderColor(0.5, 0.45, 0.35, 1)
end

local function statusText(e)
  if e.pending then return "|cffffd100nach Reload|r" end
  if e.enabled and not e.loaded then
    if e.onDemand then return "|cff9090ffbei Bedarf|r" end
    return "|cffff6060" .. tostring(e.reason or "nicht geladen") .. "|r"
  end
  if e.isSelf then return "|cff808080immer an|r" end
  return ""
end

local function showTooltip(row)
  local e = row.entry
  if not e then return end
  GameTooltip:SetOwner(row, "ANCHOR_RIGHT")
  GameTooltip:AddLine(e.title, 1, 0.82, 0)
  if e.name ~= e.title then GameTooltip:AddLine(e.name, 0.6, 0.6, 0.6) end
  if e.notes and e.notes ~= "" then GameTooltip:AddLine(e.notes, 1, 1, 1, true) end
  local deps = SST.manager.api.deps(e.name) or {}
  if #deps > 0 then GameTooltip:AddLine("Braucht: " .. table.concat(deps, ", "), 0.7, 0.85, 1, true) end
  local users = SST.manager:dependents(e.name)
  if #users > 0 then GameTooltip:AddLine("Gebraucht von: " .. SST.Commands.joinNames(users), 0.7, 0.85, 1, true) end
  GameTooltip:Show()
end

local function onCheck(btn)
  local e = btn:GetParent().entry
  if not e then return end
  if e.isSelf then btn:SetChecked(true) return end
  local on = btn:GetChecked() and true or false
  local _, stuck = SST.manager:setEnabled(e.name, on)
  if stuck and #stuck > 0 then
    SST.print("|cffff6060Client hat nicht übernommen:|r " .. SST.Commands.joinNames(stuck) .. ". Details: |cffffd100/sqt status " .. e.name .. "|r")
  end
  if not on then
    local users = SST.manager:dependents(e.name)
    if #users > 0 then SST.print("Achtung, braucht " .. e.name .. ": " .. SST.Commands.joinNames(users)) end
  end
  Window.refresh()
end

local PLUS, MINUS = "Interface\\Buttons\\UI-PlusButton-Up", "Interface\\Buttons\\UI-MinusButton-Up"

local function uiState()
  SquirrelSquadToolboxDB.ui = SquirrelSquadToolboxDB.ui or {}
  local ui = SquirrelSquadToolboxDB.ui
  ui.collapsedCats = ui.collapsedCats or {}
  ui.expanded = ui.expanded or {}
  return ui
end

-- Auf und Zuklappen: Kategorien sind offen, Module unter einem Hauptaddon zu.
local function onToggle(r)
  local ui = uiState()
  if r.kind == "header" then ui.collapsedCats[r.key] = not ui.collapsedCats[r.key] or nil
  elseif r.kind == "addon" and r.hasChildren then ui.expanded[r.key] = not ui.expanded[r.key] or nil end
  Window.refresh()
end

local function row(i)
  frame.rows = frame.rows or {}
  local r = frame.rows[i]
  if r then return r end
  r = CreateFrame("Frame", nil, frame.content)
  r:SetSize(WIDTH - 60, ROW_H)
  r:SetPoint("TOPLEFT", 0, -(i - 1) * ROW_H)
  r:EnableMouse(true)
  r:SetScript("OnEnter", showTooltip)
  r:SetScript("OnLeave", function() GameTooltip:Hide() end)
  r:SetScript("OnMouseUp", function(self) if self.kind == "header" then onToggle(self) end end)
  r.bg = r:CreateTexture(nil, "BACKGROUND")
  r.bg:SetAllPoints()
  r.bg:SetColorTexture(0.35, 0.28, 0.15, 0.35)
  r.toggle = CreateFrame("Button", nil, r)
  r.toggle:SetSize(14, 14)
  r.toggle:SetScript("OnClick", function(self) onToggle(self:GetParent()) end)
  r.check = CreateFrame("CheckButton", nil, r, "UICheckButtonTemplate")
  r.check:SetSize(22, 22)
  r.check:SetScript("OnClick", onCheck)
  r.title = r:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  r.title:SetPoint("RIGHT", -96, 0)
  r.title:SetJustifyH("LEFT")
  r.title:SetWordWrap(false)
  r.status = r:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  r.status:SetPoint("RIGHT", -4, 0)
  r.status:SetJustifyH("RIGHT")
  frame.rows[i] = r
  return r
end

local function setToggle(r, x, open)
  r.toggle:ClearAllPoints()
  r.toggle:SetPoint("LEFT", x, 0)
  r.toggle:SetNormalTexture(open and MINUS or PLUS)
  r.toggle:Show()
end

local function fillHeader(r, cat, open)
  r.kind, r.key, r.entry, r.hasChildren = "header", cat.name, nil, false
  r.bg:Show()
  r.check:Hide()
  setToggle(r, 2, open)
  r.title:ClearAllPoints()
  r.title:SetPoint("LEFT", 22, 0)
  r.title:SetPoint("RIGHT", -96, 0)
  r.title:SetFontObject("GameFontNormal")
  r.title:SetText(cat.name)
  r.title:SetTextColor(1, 0.82, 0)
  r.status:SetText(("|cffbbbbbb%d von %d an|r"):format(cat.enabled, cat.total))
end

local function fillAddon(r, e, indent, node, open)
  r.kind, r.key, r.entry = "addon", e.name, e
  r.hasChildren = node ~= nil and node.total > 0
  r.bg:Hide()
  local x = 18 + indent * 18
  if r.hasChildren then setToggle(r, x, open) else r.toggle:Hide() end
  r.check:ClearAllPoints()
  r.check:SetPoint("LEFT", x + 16, 0)
  r.check:Show()
  r.check:SetChecked(e.enabled)
  r.check:SetEnabled(not e.isSelf)
  r.title:ClearAllPoints()
  r.title:SetPoint("LEFT", r.check, "RIGHT", 4, 0)
  r.title:SetPoint("RIGHT", -96, 0)
  r.title:SetFontObject("GameFontHighlight")
  r.title:SetText(e.title)
  if e.enabled then r.title:SetTextColor(1, 1, 1) else r.title:SetTextColor(0.55, 0.55, 0.55) end
  local status = statusText(e)
  if r.hasChildren then
    local mods = ("|cff9a9a9a%d/%d Module|r"):format(node.enabled, node.total)
    status = status ~= "" and (status .. "  " .. mods) or mods
  end
  r.status:SetText(status)
end

local function profileButton(i)
  frame.profileButtons = frame.profileButtons or {}
  local b = frame.profileButtons[i]
  if b then return b end
  b = CreateFrame("Button", nil, frame.profiles, "UIPanelButtonTemplate")
  b:SetHeight(22)
  b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  b:SetScript("OnClick", function(self, mouse)
    if mouse == "RightButton" then
      if IsShiftKeyDown() then SST.run("löschen " .. self.profile)
      else SST.print("Profil löschen: Shift und Rechtsklick.") end
    else
      SST.run("profil " .. self.profile)
    end
  end)
  b:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_TOP")
    GameTooltip:AddLine(self.profile, 1, 0.82, 0)
    GameTooltip:AddLine(("%d Addons"):format(SST.profiles:count(self.profile)), 1, 1, 1)
    GameTooltip:AddLine("Klick: laden und neu laden", 0.7, 0.85, 1)
    GameTooltip:AddLine("Shift und Rechtsklick: löschen", 0.7, 0.85, 1)
    GameTooltip:Show()
  end)
  b:SetScript("OnLeave", function() GameTooltip:Hide() end)
  frame.profileButtons[i] = b
  return b
end

function Window.refresh()
  if not frame or not frame:IsShown() then return end
  local ui = uiState()
  local searching = frame.filter ~= nil and frame.filter ~= ""
  local n, addons = 0, 0
  local function nextRow() n = n + 1; local r = row(n); r:Show(); return r end
  for _, cat in ipairs(SST.manager:tree(frame.filter)) do
    local catOpen = searching or not ui.collapsedCats[cat.name]
    fillHeader(nextRow(), cat, catOpen)
    for _, node in ipairs(cat.nodes) do
      addons = addons + 1 + #node.children
      if catOpen then
        local open = searching or ui.expanded[node.entry.name] and true or false
        fillAddon(nextRow(), node.entry, 0, node, open)
        if open then
          for _, child in ipairs(node.children) do fillAddon(nextRow(), child, 1, nil, false) end
        end
      end
    end
  end
  for i = n + 1, #(frame.rows or {}) do frame.rows[i]:Hide(); frame.rows[i].entry = nil end
  frame.content:SetHeight(math.max(ROW_H, n * ROW_H))

  local pending = SST.manager:pendingCount()
  frame.reload:SetText(pending > 0 and ("Neu laden (%d)"):format(pending) or "Neu laden")
  frame.count:SetText(("%d Addons"):format(addons))

  local names = SST.profiles:names()
  local x = 0
  for i, n in ipairs(names) do
    local b = profileButton(i)
    b.profile = n
    b:SetText(n)
    local w = math.max(60, math.min(140, (b:GetFontString() and b:GetFontString():GetStringWidth() or 60) + 24))
    b:SetWidth(w)
    b:ClearAllPoints()
    if x + w > WIDTH - 40 then b:Hide() else b:SetPoint("LEFT", x, 0); b:Show() end
    x = x + w + 4
  end
  for i = #names + 1, #(frame.profileButtons or {}) do frame.profileButtons[i]:Hide() end
  frame.noProfiles:SetShown(#names == 0)
end

local function build()
  frame = CreateFrame("Frame", "SquirrelSquadToolboxFrame", UIParent, "BackdropTemplate")
  frame.filter = ""
  frame:SetSize(WIDTH, HEIGHT)
  frame:SetFrameStrata("HIGH")
  frame:SetToplevel(true)
  frame:SetClampedToScreen(true)
  frame:SetMovable(true)
  frame:EnableMouse(true)
  frame:RegisterForDrag("LeftButton")
  frame:SetScript("OnDragStart", frame.StartMoving)
  frame:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    local point, _, relPoint, x, y = self:GetPoint()
    SquirrelSquadToolboxDB.windowPos = { point, relPoint, x, y }
  end)
  local pos = SquirrelSquadToolboxDB.windowPos
  if pos then frame:SetPoint(pos[1], UIParent, pos[2], pos[3], pos[4]) else frame:SetPoint("CENTER") end
  backdrop(frame)
  tinsert(UISpecialFrames, "SquirrelSquadToolboxFrame")
  frame:SetScript("OnShow", Window.refresh)

  local title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
  title:SetPoint("TOPLEFT", 16, -14)
  title:SetText("Squirrel Squad Toolbox")

  local close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
  close:SetPoint("TOPRIGHT", -4, -4)

  local search = CreateFrame("EditBox", nil, frame, "SearchBoxTemplate")
  search:SetSize(WIDTH - 40, 20)
  search:SetPoint("TOPLEFT", 22, -42)
  search:SetAutoFocus(false)
  if type(search.Instructions) == "table" then search.Instructions:SetText("Addon suchen") end
  search:HookScript("OnTextChanged", function(self)
    frame.filter = self:GetText() or ""
    Window.refresh()
  end)

  local inset = CreateFrame("Frame", nil, frame, "BackdropTemplate")
  inset:SetPoint("TOPLEFT", 14, -68)
  inset:SetPoint("BOTTOMRIGHT", -14, 104)
  backdrop(inset, 0.6)

  local scroll = CreateFrame("ScrollFrame", nil, inset, "UIPanelScrollFrameTemplate")
  scroll:SetPoint("TOPLEFT", 6, -6)
  scroll:SetPoint("BOTTOMRIGHT", -28, 6)
  frame.content = CreateFrame("Frame", nil, scroll)
  frame.content:SetSize(WIDTH - 60, ROW_H)
  scroll:SetScrollChild(frame.content)

  frame.count = frame:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
  frame.count:SetPoint("TOPRIGHT", inset, "BOTTOMRIGHT", -4, -4)

  local plabel = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  plabel:SetPoint("TOPLEFT", inset, "BOTTOMLEFT", 2, -6)
  plabel:SetText("Profile")

  frame.profiles = CreateFrame("Frame", nil, frame)
  frame.profiles:SetPoint("TOPLEFT", inset, "BOTTOMLEFT", 0, -22)
  frame.profiles:SetSize(WIDTH - 28, 24)
  frame.noProfiles = frame.profiles:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
  frame.noProfiles:SetPoint("LEFT", 2, 0)
  frame.noProfiles:SetText("Noch keine. Auswahl treffen, Namen eingeben, Speichern.")

  local name = CreateFrame("EditBox", nil, frame, "InputBoxTemplate")
  name:SetSize(150, 20)
  name:SetPoint("BOTTOMLEFT", 22, 18)
  name:SetAutoFocus(false)
  name:SetMaxLetters(32)
  local function save()
    local text = (name:GetText() or ""):gsub("^%s+", ""):gsub("%s+$", "")
    if text == "" then SST.print("Erst einen Profilnamen eingeben.") return end
    SST.run("speichern " .. text)
    name:SetText("")
    name:ClearFocus()
  end
  name:SetScript("OnEnterPressed", save)
  name:SetScript("OnEscapePressed", name.ClearFocus)

  local saveBtn = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
  saveBtn:SetSize(90, 22)
  saveBtn:SetPoint("LEFT", name, "RIGHT", 6, 0)
  saveBtn:SetText("Speichern")
  saveBtn:SetScript("OnClick", save)

  frame.reload = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
  frame.reload:SetSize(130, 24)
  frame.reload:SetPoint("BOTTOMRIGHT", -18, 16)
  frame.reload:SetText("Neu laden")
  frame.reload:SetScript("OnClick", function() SST.run("rl") end)

  frame:Hide()
end

function Window.toggle()
  if not frame then build() end
  frame:SetShown(not frame:IsShown())
end

function Window.isShown()
  return frame ~= nil and frame:IsShown()
end

return Window
