local _, SST = ...

-- Fenster: Addonliste mit Häkchen, Suche, Filter an und aus, Profile (Bearbeitungsmodus), Reload,
-- Größe über den Griff unten rechts.
local Window = {}
SST.Window = Window

local WIDTH, HEIGHT, ROW_H = 460, 560, 22
local MIN_W, MIN_H, MAX_W, MAX_H = 380, 360, 1000, 1200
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
  if frame.editing then
    frame.editing.set[e.name] = on or nil
    Window.refresh()
    return
  end
  local _, stuck = SST.manager:setEnabled(e.name, on)
  if stuck and #stuck > 0 then
    SST.print("|cffff6060Client hat nicht übernommen:|r " .. SST.Commands.joinNames(stuck) .. ". Details: |cffffd100/affi status " .. e.name .. "|r")
  end
  if not on then
    local users = SST.manager:dependents(e.name)
    if #users > 0 then SST.print("Achtung, braucht " .. e.name .. ": " .. SST.Commands.joinNames(users)) end
  end
  Window.refresh()
end

local PLUS, MINUS = "Interface\\Buttons\\UI-PlusButton-Up", "Interface\\Buttons\\UI-MinusButton-Up"

local function uiState()
  SquirrelSquadAffiDB.ui = SquirrelSquadAffiDB.ui or {}
  local ui = SquirrelSquadAffiDB.ui
  ui.collapsedCats = ui.collapsedCats or {}
  ui.expanded = ui.expanded or {}
  ui.show = ui.show or "all"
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
  r:SetHeight(ROW_H)
  r:SetPoint("TOPLEFT", 0, -(i - 1) * ROW_H)
  r:SetPoint("RIGHT", frame.content, "RIGHT", 0, 0)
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
  r.status:SetText(("|cffbbbbbb%d von %d %s|r"):format(cat.enabled, cat.total, frame.editing and "im Profil" or "an"))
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
  r.check:SetChecked(e.on)
  r.check:SetEnabled(not e.isSelf)
  r.title:ClearAllPoints()
  r.title:SetPoint("LEFT", r.check, "RIGHT", 4, 0)
  r.title:SetPoint("RIGHT", -96, 0)
  r.title:SetFontObject("GameFontHighlight")
  r.title:SetText(e.title)
  if e.on then r.title:SetTextColor(1, 1, 1) else r.title:SetTextColor(0.55, 0.55, 0.55) end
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
      if IsShiftKeyDown() then
        if frame.editing and frame.editing.key == self.profile then Window.stopEditing() end
        SST.run("löschen " .. self.profile)
      else SST.print("Profil löschen: Shift und Rechtsklick.") end
    elseif IsShiftKeyDown() then
      SST.run("profil " .. self.profile)
    else
      Window.edit(self.profile)
    end
  end)
  b:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_TOP")
    GameTooltip:AddLine(self.profile, 1, 0.82, 0)
    GameTooltip:AddLine(("%d Addons"):format(SST.profiles:count(self.profile)), 1, 1, 1)
    GameTooltip:AddLine("Klick: bearbeiten", 0.7, 0.85, 1)
    GameTooltip:AddLine("Shift und Klick: laden und neu laden", 0.7, 0.85, 1)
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
  local searching = frame.filter ~= nil and frame.filter ~= "" or ui.show ~= "all"
  local n, addons = 0, 0
  local function nextRow() n = n + 1; local r = row(n); r:Show(); return r end
  local opts = { show = ui.show }
  local editing = frame.editing
  if editing then opts.state = function(e) return e.isSelf or editing.set[e.name] end end
  for kind, btn in pairs(frame.filterButtons) do
    if kind == ui.show then btn:LockHighlight() else btn:UnlockHighlight() end
  end
  frame.edit:SetShown(editing ~= nil)
  frame.inset:ClearAllPoints()
  frame.inset:SetPoint("TOPLEFT", 14, editing and -98 or -68)
  frame.inset:SetPoint("BOTTOMRIGHT", -14, 104)
  if editing then
    local c = 0
    for _ in pairs(editing.set) do c = c + 1 end
    frame.edit.label:SetText(("Profil |cffffffff%s|r bearbeiten (%d Addons)"):format(editing.key, c))
  end
  for _, cat in ipairs(SST.manager:tree(frame.filter, opts)) do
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
  local x, maxX = 0, (frame:GetWidth() or WIDTH) - 40
  for i, n in ipairs(names) do
    local b = profileButton(i)
    b.profile = n
    b:SetText(n)
    if editing and editing.key == n then b:LockHighlight() else b:UnlockHighlight() end
    local w = math.max(60, math.min(140, (b:GetFontString() and b:GetFontString():GetStringWidth() or 60) + 24))
    b:SetWidth(w)
    b:ClearAllPoints()
    if x + w > maxX then b:Hide() else b:SetPoint("LEFT", x, 0); b:Show() end
    x = x + w + 4
  end
  for i = #names + 1, #(frame.profileButtons or {}) do frame.profileButtons[i]:Hide() end
  frame.noProfiles:SetShown(#names == 0)
end

-- Bearbeitungsmodus: Häkchen zeigen und ändern eine Kopie des Profils, erst Speichern schreibt.
function Window.edit(name)
  local set, key = SST.profiles:get(name)
  if not set then return end
  local copy = {}
  for k, v in pairs(set) do if v then copy[k] = true end end
  frame.editing = { key = key, set = copy }
  frame.nameBox:SetText(key)
  Window.refresh()
end

function Window.editing()
  return frame and frame.editing and frame.editing.key or nil
end

function Window.stopEditing()
  if not frame then return end
  frame.editing = nil
  frame.nameBox:SetText("")
  frame.nameBox:ClearFocus()
  Window.refresh()
end

-- Speichert das bearbeitete Profil, mit neuem Namen aus dem Namensfeld umbenannt. Rückgabe: Name oder nil.
function Window.saveEdit()
  local ed = frame.editing
  if not ed then return nil end
  local key = ed.key
  local text = (frame.nameBox:GetText() or ""):gsub("^%s+", ""):gsub("%s+$", "")
  if text ~= "" and text ~= key then
    local renamed = SST.profiles:rename(key, text)
    if not renamed then SST.print(("Profil „%s“ gibt es schon."):format(text)) return nil end
    key = renamed
  end
  key = SST.profiles:save(key, ed.set)
  SST.print(("Profil „%s“ gespeichert (%d Addons)."):format(key, SST.profiles:count(key)))
  Window.stopEditing()
  return key
end

local function savePos()
  local point, _, relPoint, x, y = frame:GetPoint()
  SquirrelSquadAffiDB.windowPos = { point, relPoint, x, y }
end

local function build()
  frame = CreateFrame("Frame", "SquirrelSquadAffiFrame", UIParent, "BackdropTemplate")
  frame.filter = ""
  local size = uiState().size
  frame:SetSize(size and size[1] or WIDTH, size and size[2] or HEIGHT)
  frame:SetResizable(true)
  if frame.SetResizeBounds then frame:SetResizeBounds(MIN_W, MIN_H, MAX_W, MAX_H)
  elseif frame.SetMinResize then frame:SetMinResize(MIN_W, MIN_H) end
  frame:SetFrameStrata("HIGH")
  frame:SetToplevel(true)
  frame:SetClampedToScreen(true)
  frame:SetMovable(true)
  frame:EnableMouse(true)
  frame:RegisterForDrag("LeftButton")
  frame:SetScript("OnDragStart", frame.StartMoving)
  frame:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    savePos()
  end)
  local pos = SquirrelSquadAffiDB.windowPos
  if pos then frame:SetPoint(pos[1], UIParent, pos[2], pos[3], pos[4]) else frame:SetPoint("CENTER") end
  backdrop(frame)
  tinsert(UISpecialFrames, "SquirrelSquadAffiFrame")
  frame:SetScript("OnShow", Window.refresh)

  local title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
  title:SetPoint("TOPLEFT", 16, -14)
  title:SetText("Squirrel Squad Affi Profile Loader")

  local close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
  close:SetPoint("TOPRIGHT", -4, -4)

  -- Filter Alle, An, Aus rechts neben der Suche
  frame.filterButtons = {}
  local prev
  local FILTER_HELP = {
    all = { "Alle zeigen", "Jedes installierte Addon." },
    on = { "Nur aktive zeigen", "Addons mit Häkchen, also an nach dem nächsten Reload. Beim Profil bearbeiten: Addons im Profil." },
    off = { "Nur abgeschaltete zeigen", "Addons ohne Häkchen. Beim Profil bearbeiten: Addons, die nicht im Profil sind." },
  }
  for _, def in ipairs({ { "off", "Aus" }, { "on", "An" }, { "all", "Alle" } }) do
    local fb = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    fb:SetSize(def[1] == "all" and 48 or 40, 20)
    if prev then fb:SetPoint("RIGHT", prev, "LEFT", -2, 0) else fb:SetPoint("TOPRIGHT", -18, -42) end
    fb:SetText(def[2])
    fb:SetScript("OnClick", function()
      uiState().show = def[1]
      Window.refresh()
    end)
    fb:SetScript("OnEnter", function(self)
      local help = FILTER_HELP[def[1]]
      GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
      GameTooltip:AddLine(help[1], 1, 0.82, 0)
      GameTooltip:AddLine(help[2], 1, 1, 1, true)
      GameTooltip:AddLine("Nur Anzeige, schaltet nichts um.", 0.7, 0.85, 1)
      GameTooltip:Show()
    end)
    fb:SetScript("OnLeave", function() GameTooltip:Hide() end)
    frame.filterButtons[def[1]] = fb
    prev = fb
  end

  local search = CreateFrame("EditBox", nil, frame, "SearchBoxTemplate")
  search:SetHeight(20)
  search:SetPoint("TOPLEFT", 22, -42)
  frame.filterLabel = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  frame.filterLabel:SetPoint("RIGHT", prev, "LEFT", -4, 0)
  frame.filterLabel:SetText("Zeige:")
  search:SetPoint("RIGHT", frame.filterLabel, "LEFT", -8, 0)
  search:SetAutoFocus(false)
  if type(search.Instructions) == "table" then search.Instructions:SetText("Addon suchen") end
  search:HookScript("OnTextChanged", function(self)
    frame.filter = self:GetText() or ""
    Window.refresh()
  end)

  -- Balken im Bearbeitungsmodus
  frame.edit = CreateFrame("Frame", nil, frame, "BackdropTemplate")
  frame.edit:SetPoint("TOPLEFT", 14, -66)
  frame.edit:SetPoint("TOPRIGHT", -14, -66)
  frame.edit:SetHeight(28)
  backdrop(frame.edit, 0.8)
  frame.edit.label = frame.edit:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  frame.edit.label:SetPoint("LEFT", 8, 0)
  frame.edit.label:SetJustifyH("LEFT")
  local function editButton(text, w, anchor, onClick)
    local eb = CreateFrame("Button", nil, frame.edit, "UIPanelButtonTemplate")
    eb:SetSize(w, 20)
    if anchor then eb:SetPoint("RIGHT", anchor, "LEFT", -2, 0) else eb:SetPoint("RIGHT", -4, 0) end
    eb:SetText(text)
    eb:SetScript("OnClick", onClick)
    return eb
  end
  frame.edit.cancel = editButton("Abbrechen", 78, nil, function() Window.stopEditing() end)
  frame.edit.load = editButton("Laden", 56, frame.edit.cancel, function()
    local key = Window.saveEdit()
    if key then SST.run("profil " .. key) end
  end)
  frame.edit.save = editButton("Speichern", 74, frame.edit.load, function() Window.saveEdit() end)
  frame.edit.label:SetPoint("RIGHT", frame.edit.save, "LEFT", -4, 0)
  frame.edit:Hide()

  local inset = CreateFrame("Frame", nil, frame, "BackdropTemplate")
  frame.inset = inset
  inset:SetPoint("TOPLEFT", 14, -68)
  inset:SetPoint("BOTTOMRIGHT", -14, 104)
  backdrop(inset, 0.6)

  local scroll = CreateFrame("ScrollFrame", nil, inset, "UIPanelScrollFrameTemplate")
  scroll:SetPoint("TOPLEFT", 6, -6)
  scroll:SetPoint("BOTTOMRIGHT", -28, 6)
  frame.content = CreateFrame("Frame", nil, scroll)
  frame.content:SetSize((size and size[1] or WIDTH) - 60, ROW_H)
  scroll:SetScrollChild(frame.content)
  scroll:SetScript("OnSizeChanged", function(_, w) if w and w > 0 then frame.content:SetWidth(w) end end)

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
  frame.nameBox = name
  name:SetSize(150, 20)
  name:SetPoint("BOTTOMLEFT", 22, 18)
  name:SetAutoFocus(false)
  name:SetMaxLetters(32)
  local function save()
    if frame.editing then Window.saveEdit() return end
    local text = (name:GetText() or ""):gsub("^%s+", ""):gsub("%s+$", "")
    if text == "" then SST.print("Erst einen Profilnamen eingeben.") return end
    SST.run("speichern " .. text)
    name:SetText("")
    name:ClearFocus()
  end
  name:SetScript("OnEnterPressed", save)
  name:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)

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

  -- Griff zum Größe ändern
  frame.grip = CreateFrame("Button", nil, frame)
  frame.grip:SetSize(16, 16)
  frame.grip:SetPoint("BOTTOMRIGHT", -3, 3)
  frame.grip:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
  frame.grip:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
  frame.grip:SetPushedTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down")
  frame.grip:SetScript("OnMouseDown", function(_, mouse)
    if mouse == "LeftButton" then frame:StartSizing("BOTTOMRIGHT") end
  end)
  frame.grip:SetScript("OnMouseUp", function()
    frame:StopMovingOrSizing()
    uiState().size = { math.floor(frame:GetWidth() + 0.5), math.floor(frame:GetHeight() + 0.5) }
    savePos()
    Window.refresh()
  end)
  frame:SetScript("OnSizeChanged", function() Window.refresh() end)

  frame:Hide()
end

function Window.toggle()
  if not frame then build() end
  frame:SetShown(not frame:IsShown())
  Window.refresh()
end

function Window.isShown()
  return frame ~= nil and frame:IsShown()
end

return Window
