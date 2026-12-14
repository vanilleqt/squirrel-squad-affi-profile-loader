std = "lua51"
max_line_length = 140
globals = { "SquirrelSquadToolbox_OnCompartmentClick", "SquirrelSquadToolboxDB", "SLASH_SQUIRRELTOOLBOX1", "SLASH_SQUIRRELTOOLBOX2",
            "SLASH_SQUIRRELTOOLBOXRL1", "SlashCmdList", "UISpecialFrames" }
read_globals = {
  "C_AddOns", "CreateFrame", "UIParent", "GameTooltip", "InCombatLockdown", "ReloadUI", "UnitName", "IsShiftKeyDown", "tinsert",
}
files["spec/"] = { std = "+busted" }
self = false
