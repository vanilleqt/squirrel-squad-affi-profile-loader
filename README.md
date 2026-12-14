# Squirrel Squad Affi Profile Loader

Addon für **WoW Forever** zum Entwickeln von Addons: Addons an und aus schalten, Profile speichern und laden, Oberfläche neu laden. Umschaltungen gelten für alle Charaktere.

## Befehle

| Befehl | Wirkung |
|---|---|
| `/affi` | Fenster öffnen oder schließen |
| `/affi liste [Filter]` | Addons mit Status im Chat |
| `/affi an <Addon>`, `/affi aus <Addon>` | umschalten, wirkt nach `/rl`; An schaltet Abhängigkeiten mit an |
| `/affi nur <Addon> [Addon …]` | nur diese plus Abhängigkeiten und Affi Loader an, dann Reload |
| `/affi speichern <Profil>` | aktuelle Auswahl als Profil (kontoweit) |
| `/affi profil [Name]` | Profil laden und Reload; ohne Name: Liste |
| `/affi löschen <Profil>` | Profil entfernen |
| `/affi optionen` | Eintrag in Optionen > AddOns öffnen |
| `/affi minimap` | Minimap Knopf ein oder aus |
| `/rl` | Oberfläche neu laden (nicht im Kampf) |

Fenster (`/affi`): Filter Alle, An, Aus neben der Suche; Größe über den Griff unten rechts (bleibt gespeichert). Klick auf ein Profil öffnet es zum Bearbeiten: Häkchen ändern dann nur das Profil, Namensfeld unten benennt um, Balken oben mit Speichern, Laden (speichert und lädt mit Reload) und Abbrechen. Shift und Klick lädt ein Profil sofort, Shift und Rechtsklick löscht.

Minimap Knopf: Linksklick Fenster, Rechtsklick Optionen, Shift und Klick neu laden, Ziehen verschiebt.

Addonnamen dürfen abgekürzt werden, solange sie eindeutig sind (`/affi nur nutgrinder`).

## Installation

Ordner `SquirrelSquadAffiProfileLoader/` nach `World of Warcraft/_forever_/Interface/AddOns/` kopieren oder per Verknüpfung einbinden. Beim ersten Mal das Spiel neu starten.

## Entwicklung

- Mac: `busted && luacheck SquirrelSquadAffiProfileLoader spec`
- Windows ohne Lua: `uv run --with lupa python scripts/run_tests.py`
- Prüfliste im Spiel: `docs/manual-test.md`

## Lizenz

GPLv3, siehe `LICENSE`.
