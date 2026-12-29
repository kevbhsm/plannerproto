# Planner

Spielerischer Planner für zwei: Ziele abhaken, Level sammeln, Katze großziehen.
Die App liegt hier und läuft über GitHub Pages. Der gemeinsame Stand liegt in einem zweiten, **privaten** Repository.

## Einrichten

1. **GitHub Pages:** Settings, Pages, „Deploy from a branch“, dann `main` und `/ (root)`.
2. **Privates Repository** `planner-daten` anlegen. Der Name steht in `config.js`.
3. **Zugangsschlüssel** (Fine-grained personal access token) anlegen: nur für `planner-daten`, Recht „Contents: Read and write“.
4. **iPhone 1:** Seite in Safari öffnen, Teilen, „Zum Home-Bildschirm“. Die App über das Symbol öffnen, Schlüssel einfügen, Namen eintragen.
5. **iPhone 2:** Ebenso, denselben Schlüssel einfügen und den eigenen Namen wählen.

Wichtig: Erst das Symbol anlegen, dann einrichten. Die App auf dem Home-Bildschirm hat einen eigenen Speicher.

## Gut zu wissen

- Den Schlüssel nie in dieses Repository schreiben. Er steht nur auf euren iPhones.
- Jede Änderung wird als Commit in `planner-daten` gespeichert. Alte Stände lassen sich dort wiederfinden.
- Ein Tag endet um 4 Uhr nachts, eine Woche am Sonntag.
- Ohne Netz funktioniert die App weiter und gleicht später ab.
