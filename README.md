# ISEM-Dissertationsvorlage

Satzvorlage für die Reihe **Forschungsberichte des ISEM** — Institut für Smarte
Entwicklung und Maschinenelemente, Technische Universität Hamburg.

Aus einer Quelle entstehen vier Fassungen:

| Was | Datei | wofür |
|---|---|---|
| Druckfassung | `build/Druckversion/innenteil.pdf` + `umschlag.pdf` | an die Druckerei |
| Onlinefassung | `build/Onlineversion/dissertation.pdf` | zum Lesen und Verschicken |
| Archivfassung | `build/Archivversion/innenteil.pdf` | für TORE und die DNB |
| Gutachterfassung | `build/Gutachterversion/dissertation.pdf` + `Anlagen/` | DIN A4, für den Promotionsausschuss |

| Kapitelanfang und Folgeseite | Umschlag |
|---|---|
| ![Zwei Seiten aus dem Satz](docs/vorschau-satz.png) | ![Titelseite des Umschlags](docs/vorschau-umschlag.png) |

Die ersten drei baut `.\template\bauen.ps1`, die Gutachterfassung
`.\template\gutachten.ps1`.

Beide Bilder stammen aus dem Demoband, den `bauen.ps1` erzeugt. Er liegt auch
fertig bei den [Releases](../../releases) — ein Klick statt einer
Installation.

Gesetzt wird mit [Typst](https://typst.app). Wenn du noch nie damit gearbeitet
hast: Das ist kein Hindernis. Du schreibst in gewöhnlichen Textdateien, und
ein Befehl baut daraus das fertige Buch.

---

## Zwei Ordner, klare Rollen

Das Repositorium ist so geschnitten, dass sich deine Arbeit und die Vorlage
nicht in die Quere kommen:

```
inhalt/           ← DEINE Dissertation: Kapitel, Bilder, Literatur, Angaben.
                   Nur hier schreibst du. (Legst du selbst an, siehe unten.)
inhalt-vorlage/   ← das Beispiel der Vorlage: dein Startpunkt und später
                   deine Referenz. Wird mit der Vorlage aktualisiert.
template/         ← die Vorlage: Satz, Umschlag, Prüfskripte.
                   Hier änderst du nichts - dieser Ordner wird aktualisiert.
```

**Loslegen:** Oben auf GitHub **„Use this template“ → „Create a new
repository“** wählen und dort unbedingt **Private** einstellen. Deine
Dissertation gehört nicht ins Netz, bevor sie erscheint. Einen Fork legst du
bitte nicht an: Ein Fork dieses öffentlichen Repositoriums wäre selbst
öffentlich und ließe sich nicht auf privat umstellen.

Dann dein neues Repositorium klonen und das Beispiel einmal als deinen
Arbeitsordner kopieren:

```powershell
Copy-Item -Recurse inhalt-vorlage inhalt     # macOS/Linux: cp -r inhalt-vorlage inhalt
```

Ab jetzt baut alles automatisch aus `inhalt/`; solange es den Ordner nicht
gibt, wird das Beispiel gebaut.

**So bleibst du während der Schreibzeit aktuell:** Die Vorlage ändert nur
`template/`, `inhalt-vorlage/` und die Doku, niemals `inhalt/`. Ein Befehl
holt die neueste Version:

```powershell
.\template\aktualisieren.ps1                 # macOS/Linux: ./template/aktualisieren.sh
```

Das Skript ersetzt die Vorlagenteile, lässt deine Kapitel in Ruhe und legt
einen Commit an, den `git revert HEAD` wieder zurücknimmt. Es bricht ab,
wenn du selbst in `template/` etwas geändert hast. Mehr dazu in
[docs/ANLEITUNG.md](docs/ANLEITUNG.md#31-eigenes-repositorium-und-vorlagen-updates).

---

## In fünf Minuten zum ersten PDF

Nur ausprobieren, ohne eigenes Repositorium:

```powershell
git clone https://github.com/ISEM-TUHH/dissertationsvorlage.git
cd dissertationsvorlage
.\template\bauen.ps1          # unter macOS/Linux: ./template/bauen.sh
```

Danach liegt alles in `build/`. Wenn etwas fehlt, sagt dir das Skript, was.

Für den Alltag reicht:

```powershell
cd inhalt
typst watch --root .. main.typ ../build/Onlineversion/innenteil.pdf
```

Typst baut dann bei jedem Speichern neu — meist in unter einer Sekunde.
Das `--root ..` gehört dazu: Es erlaubt der Hauptdatei den Zugriff auf die
Vorlage unter `template/`.

---

## Zum Einreichen

```powershell
.\template\gutachten.ps1      # unter macOS/Linux: ./template/gutachten.sh
```

In `inhalt/` stellst du dafür nichts um. Das Skript lässt weg, was beim
Einreichen nicht zulässig ist (Vorworte, Danksagung, Impressum …), und setzt
Deckblatt, Kurzfassung und Lebenslauf nach den Vorgaben der TUHH. Dazu baut es
die separaten Anlagen zum Antrag: Kurzfassung, Abstract für die Bibliothek,
eigene Publikationen und eingeflossene studentische Arbeiten. Die
eidesstattliche Erklärung legst du auf dem Formblatt der TUHH selbst bei.

Offene Stellen markierst du beim Schreiben mit `#todo[...]`. Jeder Bau listet
auf, was davon noch übrig ist, zusammen mit vergessenen Platzhaltern, Lücken im
Lebenslauf und unvollständigen Literaturangaben.

Welche Teile in welche Fassung gehören, zeigt die Tabelle in der
[Anleitung](docs/ANLEITUNG.md#41-die-wichtigste-variable-fassung).

---

## Was du brauchst

| | wofür | woher |
|---|---|---|
| **Typst** ab 0.14, besser 0.15 | der Satz selbst; ab 0.15 findet die Abgabeprüfung auch `#todo[...]` | `winget install Typst.Typst` |
| **Python** ab 3.10 | Prüfskripte und Druckdateien | [python.org](https://www.python.org) |
| **Ghostscript** | CMYK-Wandlung des Innenteils | [ghostscript.com](https://www.ghostscript.com) |
| **Cambria** | die Schrift der Reihe | liegt jedem Windows und jedem Office bei |
| PyMuPDF, Pillow | für die Skripte | `pip install -r template/requirements.txt` |

Das Farbprofil `template/ISOcoated_v2_300_eci.icc` liegt bei. Es stammt vom
[European Color Initiative](https://www.eci.org) und darf frei verwendet
werden.

---

## Wo du was einträgst

Im Alltag brauchst du zwei Dateien, beide in `inhalt/`:

- **`inhalt/angaben.typ`** — Titel, Name, Gutachter, Datum, Schlagworte für
  die PDF-Metadaten, welche Teile mitkommen sollen. Ganz oben steht die
  wichtigste Zeile:

  ```typst
  fassung: "genehmigt",
  ```

  So entsteht das Buch der Reihe. Die Fassung für den Promotionsausschuss baut
  `.\template\gutachten.ps1` aus denselben Angaben — mit allem, was daran
  hängt: DIN A4, Deckblatt, Erklärungen, Lebenslauf.

- **`inhalt/buchdaten.typ`** — Angaben für den Umschlag, vor allem die
  Seitenzahl des Buchblocks. Aus ihr rechnet die Vorlage die Rückenstärke.

Deine Kapitel liegen als einzelne Dateien in `inhalt/kapitel/`, deine
Bilder in `inhalt/abbildungen/`. Ein neues Kapitel ist eine neue Datei plus
eine Zeile in `inhalt/main.typ`.

Alles Weitere steht ausführlich in **[docs/ANLEITUNG.md](docs/ANLEITUNG.md)** — von der
Installation über Zotero bis zur Übergabe an die Druckerei.

---

## Was die Vorlage von selbst tut

- **Registerhaltiger Satz.** Alle Zeilen liegen auf einem Raster von 12,9 pt,
  Vorder- und Rückseite eines Blattes stehen auf gleicher Höhe.
- **Gespiegelte Stege im Druck** (Bund 18 mm, außen 11 mm), symmetrisch am
  Bildschirm.
- **Druckfertige Dateien**: Beschnittzugabe, TrimBox, CMYK, Schwarz nur im
  K-Kanal, eingebettete Ausgabebedingung, Seitenzahl durch vier teilbar.
- **Verzeichnisse** für Abbildungen, Tabellen, Formelzeichen, Abkürzungen und
  Definitionen — alle aus dem Text erzeugt, keines von Hand gepflegt.
- **Bildquellen am richtigen Ort**: `#bildquelle(<schlüssel>)` in der
  Beschriftung setzt die Quelle als Fußnote auf die Seite der Abbildung —
  im Abbildungsverzeichnis hinten erscheint sie nicht.
- **PDF-Metadaten**: Titel, Verfasser und Schlagworte aus `inhalt/angaben.typ`
  stehen in jeder erzeugten PDF.
- **Mikrotypografie**: schmale geschützte Leerzeichen, echte Kapitälchen,
  Cambria Math für Formeln, Aufzählungszeichen in der Hausfarbe.

Warum das so eingerichtet ist, steht in
**[docs/AENDERUNGEN-GEGENUEBER-WORD.md](docs/AENDERUNGEN-GEGENUEBER-WORD.md)** — dort
ist auch beschrieben, welche dieser Punkte sich in Word nachbauen lassen und
wie.

---

## Prüfskripte

Nach jedem `.\template\bauen.ps1` laufen die Prüfungen automatisch mit. Einzeln
aufrufen lassen sie sich auch — Arbeitsverzeichnis ist `inhalt/`:

```powershell
cd inhalt
python ../template/innenteil/tools/pruefen.py           # Druckvorgaben: Format, Beschnitt, Farbe, Schriften
python ../template/innenteil/tools/tuhh_pruefen.py      # Formalia der TUHH
python ../template/innenteil/tools/umbruch_pruefen.py   # Hurenkinder, Schusterjungen, Trennungen
python ../template/innenteil/tools/abgabe_pruefen.py    # offene Stellen, Lebenslauf, Literaturangaben
python ../template/innenteil/tools/din_pruefen.py       # Schreibweisen nach DIN 5008 und DIN 1301 im Quelltext
```

### Übernahme einer bereits gesetzten Arbeit

Die Werkzeuge, mit denen eine bereits gedruckte Arbeit in die Reihe
übernommen wird (Textabdeckung, Fußnotenabgleich, Zitatkontrolle …), liegen
nicht in der Vorlage, sondern beim Belegexemplar: im Repository von Band 000.
Für eine neu geschriebene Dissertation braucht es sie nicht.

### Umbruch beheben, ohne den Text zu ändern

Zwei Werkzeuge beheben Umbruchprobleme selbst, **ohne den Text zu ändern** —
über eine unsichtbare Klammer um das umbrechende Wort oder über lokal
erhöhte Satzkosten:

```powershell
python ../template/innenteil/tools/umbruch_heilen.py --auch-verso
python ../template/innenteil/tools/absatzumbruch_heilen.py
```

Der Wortlaut der Autorin oder des Autors bleibt dabei unangetastet.

---

## Ordner

```
inhalt/          ← deine Arbeit (deine Kopie von inhalt-vorlage/)
  angaben.typ      alle Angaben zur Arbeit (auch PDF-Metadaten)
  buchdaten.typ    Angaben für den Umschlag
  main.typ         Reihenfolge deiner Kapitel und Anhänge
  literatur.bib    Quellen (aus Zotero)
  kapitel/         deine Kapitel, eine Datei je Kapitel
  anhang/          deine Anhänge
  titelei/         Vorwort, Danksagung, Kurzfassung, Abstract …
  abbildungen/     deine Bilddateien
  anlagen/         Texte für die separaten Anlagen zum Antrag
inhalt-vorlage/  ← das Beispiel der Vorlage. Wird per git merge aktualisiert.
template/        ← die Vorlage. Wird per git merge aktualisiert.
  innenteil/       der Satz: Satzspiegel, Raster, Verzeichnisse, Deckblätter
    tools/         Druckdatei, Verkleinerung, Umbruch- und Formatprüfung
  cover/           der Umschlag: Layout, Farben, Logos, Prüfskripte
  tools/           Gesamtdatei, Umfangsabgleich, Farbprofil
  ISEM-Zitationsstil.csl   Zitierstil des Instituts
  ISOcoated_v2_300_eci.icc Ausgabebedingung für den Druck
  requirements.txt Python-Pakete der Skripte
  bauen.ps1  bauen.sh  baut alles und prüft alles (Windows / macOS+Linux)
  gutachten.ps1  gutachten.sh  baut die Gutachterfassung in DIN A4 und die Anlagen
docs/            Anleitung, Hintergründe, Vorschaubilder
build/           die fertigen Dateien
```

---

## Ein vollständiges Beispiel

Band 000 der Reihe — die Dissertation von Nikola Bursać — ist mit dieser
Vorlage gesetzt und dient als Belegexemplar: alles, was dort läuft, läuft
auch in einer neuen Arbeit. Der Band liegt in einem eigenen, nicht
öffentlichen Repository; wer hineinsehen möchte, meldet sich beim Institut.

---

## Fassungen

Was sich von Fassung zu Fassung ändert, steht in den Notizen der
[Releases](../../releases). Notiere dir, mit welcher Fassung du begonnen
hast — dann ist später nachvollziehbar, warum ein älterer Band anders
aussieht als ein neuer.

---

## Lizenz

**[CC0 1.0](LICENSE)** — gemeinfrei, so weit das Recht es zulässt. Nimm sie,
ändere sie, gib sie weiter, auch gewerblich. Du musst uns nicht nennen und
nicht fragen. Wenn du magst, sag uns trotzdem Bescheid — wir freuen uns.

Vier Bestandteile sind davon ausgenommen, weil sie uns nicht gehören oder
eine eigene Lizenz tragen: der Zitierstil (CC BY-SA 3.0, abgeleitet vom
APA-Stil), die Logos von TUHH und ISEM, das Farbprofil der ECI und die
Schrift Cambria. Die Einzelheiten stehen in **[NOTICE](NOTICE)**.

---

## Mitmachen

Fehler und Wünsche gern als Issue. Wenn dir beim Schreiben etwas auffällt,
das die Vorlage übernehmen sollte, ist das die richtige Stelle dafür — jede
Arbeit macht die Vorlage für die nächste besser.
