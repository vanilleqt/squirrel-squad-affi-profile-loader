# Squirrel Squad Affi Profile Loader

Privates Hobbyprojekt von Dennis: WoW Forever Addon (Interface 16001, Lua 5.1) zum An und Abschalten von Addons, Profilen und Reload, als Werkzeug für die Addon Entwicklung. Kein Bezug zu den vD Ventures.

- Logik ohne Clientzugriff in `Core/Manager.lua` (Client nur über `Manager.wowApi`), Profile in `Core/Profiles.lua`, Chatbefehle in `Core/Commands.lua`, Fenster in `UI/Window.lua`.
- Tests: Windows `uv run --with lupa python scripts/run_tests.py`, Mac `busted && luacheck SquirrelSquadAffiProfileLoader spec`. Befunde aus dem Spiel zuerst als fehlschlagenden Test nachstellen.
- Spielrechner: `D:\World of Warcraft\_forever_\Interface\AddOns\SquirrelSquadAffiProfileLoader` ist eine Verknüpfung auf den Addon Ordner dieses Repos.
- Vault: Trading und Gaming Vault, Projektnotizen `30_Projekte/squirrel-squad/affi-profile-loader.md`. GitHub erst auf Anforderung.
- Antworten an Dennis auf Deutsch.
