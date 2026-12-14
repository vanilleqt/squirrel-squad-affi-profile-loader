-- Lädt Addon Dateien wie der WoW Client: jede Datei bekommt (addonName, namespace).
return function(files, SST)
  SST = SST or {}
  for _, path in ipairs(files) do
    local chunk = assert(loadfile("SquirrelSquadAffiProfileLoader/" .. path))
    chunk("SquirrelSquadAffiProfileLoader", SST)
  end
  return SST
end
