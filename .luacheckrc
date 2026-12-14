std = "lua51"
max_line_length = 140
globals = { "SquirrelSquadAffi_OnCompartmentClick", "SquirrelSquadAffiDB", "SLASH_SQUIRRELAFFI1",
            "SLASH_SQUIRRELAFFIRL1", "SlashCmdList", "UISpecialFrames" }
read_globals = {
  "C_AddOns", "CreateFrame", "UIParent", "GameTooltip", "InCombatLockdown", "ReloadUI", "UnitName", "IsShiftKeyDown", "tinsert",
  "Minimap", "GetCursorPosition", "Settings", "SettingsPanel", "HideUIPanel", "InterfaceOptions_AddCategory",
  "InterfaceOptionsFrame_OpenToCategory", "GetLocale",
}
files["spec/"] = { std = "+busted" }
self = false
