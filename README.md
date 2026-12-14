# Squirrel Squad Toolbox

Addon für **WoW Forever** zum Entwickeln von Addons: Addons an und aus schalten, Profile speichern und laden, Oberfläche neu laden. Umschaltungen gelten für alle Charaktere.

## Befehle

| Befehl | Wirkung |
|---|---|
| `/sqt` | Fenster öffnen oder schließen |
| `/sqt liste [Filter]` | Addons mit Status im Chat |
| `/sqt an <Addon>`, `/sqt aus <Addon>` | umschalten, wirkt nach `/rl`; An schaltet Abhängigkeiten mit an |
| `/sqt nur <Addon> [Addon …]` | nur diese plus Abhängigkeiten und Toolbox an, dann Reload |
| `/sqt speichern <Profil>` | aktuelle Auswahl als Profil (kontoweit) |
| `/sqt profil [Name]` | Profil laden und Reload; ohne Name: Liste |
| `/sqt löschen <Profil>` | Profil entfernen |
| `/rl` | Oberfläche neu laden (nicht im Kampf) |

Addonnamen dürfen abgekürzt werden, solange sie eindeutig sind (`/sqt nur nutgrinder`).

## Installation

Ordner `SquirrelSquadToolbox/` nach `World of Warcraft/_forever_/Interface/AddOns/` kopieren oder per Verknüpfung einbinden. Beim ersten Mal das Spiel neu starten.

## Entwicklung

- Mac: `busted && luacheck SquirrelSquadToolbox spec`
- Windows ohne Lua: `uv run --with lupa python scripts/run_tests.py`
- Prüfliste im Spiel: `docs/manual-test.md`

## Lizenz

GPLv3, siehe `LICENSE`.
