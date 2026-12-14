# Prüfliste im Spiel (Squirrel Squad Affi Profile Loader)

1. Nach dem ersten Einbinden des Ordners das Spiel **neu starten** (neue Addon Ordner erkennt der Client nicht per `/reload`). Prüfen, ob das in WoW Forever auch nach `/reload` reicht, und hier festhalten.
2. `/affi` öffnet das Fenster, Esc schließt es. Eintrag im Addon Menü an der Minimap öffnet es ebenfalls.
3. Häkchen bei einem Addon entfernen: Status „nach Reload“, Knopf zeigt „Neu laden (1)“. Knopf drücken, Addon ist danach aus.
4. Nut Grinder anhaken, während QuestieDB aus ist: QuestieDB wird mit angehakt.
5. QuestieDB abhaken, während Questie an ist: Chatwarnung „Achtung, braucht QuestieDB: Questie“.
6. Affi Loader selbst lässt sich nicht abhaken.
7. Namen „Spielen“ eingeben, Speichern. Profilknopf erscheint. `/affi nur nutgrinder`: nur Affi Loader, Nut Grinder, QuestieDB aktiv. Profilknopf „Spielen“ stellt den alten Stand wieder her und lädt neu.
8. Shift und Rechtsklick auf den Profilknopf löscht es.
9. Im Kampf `/rl`: Hinweis statt Reload.
10. `/affi liste`, `/affi an <Name>`, `/affi aus <Name>`, `/affi hilfe` im Chat prüfen.
11. Befund 14-12-2026: Häkchen blieb nach dem Abhaken gesetzt. Seit 0.1.1 wird für alle Charaktere und für den aktuellen Charakter umgeschaltet. Prüfen: Häkchen geht weg, Status „nach Reload“. Bleibt es hängen, erscheint eine rote Chatmeldung; dann `/affi status <Addon>` ausführen und die Werte notieren.
12. Seit 0.2.0 Gruppen wie in der Addon Übersicht: Kategorien aus `## Category` (deutsche Variante bevorzugt) als Überschriften mit „x von y an“, Klick klappt zu. Hauptaddons mit Modulen (`## Group` oder Name beginnt mit einer Pflichtabhängigkeit, z. B. Details_*, AtlasLootClassic_*, Auc-Advanced-*) haben ein Plus; Module sind eingerückt. Beim Suchen ist alles aufgeklappt. Zustand bleibt nach Reload erhalten.
13. Seit 0.3.0 heißt das Addon „Squirrel Squad Affi Profile Loader“ (Ordner `SquirrelSquadAffiProfileLoader`, Befehl `/affi`, SavedVariables `SquirrelSquadAffiDB`, alte Profile übernommen). Spiel neu starten. Minimap Knopf mit Eichhörnchen: Linksklick Fenster, Rechtsklick öffnet Optionen > AddOns > Squirrel Squad Affi Profile Loader, Shift und Klick lädt neu, Ziehen verschiebt. Im Optionseintrag: Fenster öffnen, Minimap Knopf an und aus, Befehlsliste. `/affi minimap` blendet den Knopf aus und wieder ein.
14. Seit 0.3.1: Im Fenster ein aktives Addon (z. B. GlowingBars) abhaken. Das Häkchen geht sofort weg, der Status zeigt „nach Reload“, keine Meldung „Client hat nicht übernommen“. Erneut anhaken stellt es zurück. Nach `/rl` ist das Addon wirklich aus. `/affi status GlowingBars` zeigt Client Werte und „nach Reload aus“.
15. Seit 0.4.0 Profil bearbeiten: Klick auf einen Profilknopf. Oben erscheint der Balken „Profil X bearbeiten (n Addons)“, der Knopf bleibt hervorgehoben, das Namensfeld zeigt den Namen. Häkchen zeigen das Profil; Anhaken und Abhaken ändert nur das Profil (nach Abbrechen ist der Client unverändert, kein „nach Reload“). Namen ändern und Speichern benennt um. Laden speichert und lädt mit Reload. Shift und Klick lädt ein Profil direkt.
16. Seit 0.4.0 Filter: Knöpfe „Zeige: Alle, An, Aus“ rechts neben der Suche, Tooltip erklärt jeden Knopf (0.4.1). An zeigt nur aktive Addons, Aus nur abgeschaltete; Hauptaddons erscheinen als Rahmen, wenn nur ein Modul passt. Auswahl bleibt nach Reload.
17. Seit 0.4.0 Größe: Griff unten rechts ziehen. Liste, Suche und Profilknöpfe passen sich an; Mindestgröße 380 x 360. Nach `/rl` bleibt Größe und Position.
