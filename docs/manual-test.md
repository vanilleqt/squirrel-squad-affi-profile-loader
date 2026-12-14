# Prüfliste im Spiel (Squirrel Squad Toolbox)

1. Nach dem ersten Einbinden des Ordners das Spiel **neu starten** (neue Addon Ordner erkennt der Client nicht per `/reload`). Prüfen, ob das in WoW Forever auch nach `/reload` reicht, und hier festhalten.
2. `/sqt` öffnet das Fenster, Esc schließt es. Eintrag im Addon Menü an der Minimap öffnet es ebenfalls.
3. Häkchen bei einem Addon entfernen: Status „nach Reload“, Knopf zeigt „Neu laden (1)“. Knopf drücken, Addon ist danach aus.
4. Nut Grinder anhaken, während QuestieDB aus ist: QuestieDB wird mit angehakt.
5. QuestieDB abhaken, während Questie an ist: Chatwarnung „Achtung, braucht QuestieDB: Questie“.
6. Toolbox selbst lässt sich nicht abhaken.
7. Namen „Spielen“ eingeben, Speichern. Profilknopf erscheint. `/sqt nur nutgrinder`: nur Toolbox, Nut Grinder, QuestieDB aktiv. Profilknopf „Spielen“ stellt den alten Stand wieder her und lädt neu.
8. Shift und Rechtsklick auf den Profilknopf löscht es.
9. Im Kampf `/rl`: Hinweis statt Reload.
10. `/sqt liste`, `/sqt an <Name>`, `/sqt aus <Name>`, `/sqt hilfe` im Chat prüfen.
11. Befund 14-12-2026: Häkchen blieb nach dem Abhaken gesetzt. Seit 0.1.1 wird für alle Charaktere und für den aktuellen Charakter umgeschaltet. Prüfen: Häkchen geht weg, Status „nach Reload“. Bleibt es hängen, erscheint eine rote Chatmeldung; dann `/sqt status <Addon>` ausführen und die Werte notieren.
12. Seit 0.2.0 Gruppen wie in der Addon Übersicht: Kategorien aus `## Category` (deutsche Variante bevorzugt) als Überschriften mit „x von y an“, Klick klappt zu. Hauptaddons mit Modulen (`## Group` oder Name beginnt mit einer Pflichtabhängigkeit, z. B. Details_*, AtlasLootClassic_*, Auc-Advanced-*) haben ein Plus; Module sind eingerückt. Beim Suchen ist alles aufgeklappt. Zustand bleibt nach Reload erhalten.
