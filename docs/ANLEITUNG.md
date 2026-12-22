---
titel: ISEM-Dissertationsvorlage (Typst)
zweck: Dissertation nach TUHH-Vorgaben setzen, als Buch drucken lassen und online bereitstellen
zielgruppe: Promovierende am ISEM, auch ohne Typst-Vorkenntnisse
stand: 2026-08-31
---

# ISEM-Dissertationsvorlage

Diese Vorlage setzt eine Dissertation nach den Formalia der TUHH und erzeugt
daraus drei Dinge:

| Was | Datei | wofür |
|---|---|---|
| Umschlag | `build/Druckversion/umschlag.pdf` | an die Druckerei |
| Innenteil | `build/Druckversion/innenteil.pdf` | an die Druckerei |
| Gesamtdatei | `build/Onlineversion/dissertation.pdf` | zum Lesen, Verschicken, Hochladen |

Wenn du noch nie mit Typst gearbeitet hast: Arbeite Kapitel 1 bis 4 einmal
durch. Danach brauchst du im Alltag nur noch zwei Dateien und einen Befehl.

---

## 1. Was Typst ist — und was das für dich heißt

Typst ist ein Satzprogramm. Du schreibst Text in einfachen Textdateien, und
Typst macht daraus ein PDF. Anders als in Word siehst du beim Schreiben kein
Layout, sondern nur deinen Text plus ein paar Markierungen. Das Layout steckt
in der Vorlage und ist überall gleich — genau das ist der Vorteil: Es kann
nicht passieren, dass eine Überschrift plötzlich anders aussieht als die
anderen.

Was du dir merken musst:

```typst
== Eine Überschrift der Ebene 2        // = wäre Ebene 1, === wäre Ebene 3
*fett*  _kursiv_
@quelle2024                            // ein Literaturverweis
@abb-schema                            // ein Verweis auf eine Abbildung
```

Mehr braucht es für den Anfang nicht.

---

## 2. Installation

### 2.1 Typst

Windows, in PowerShell:

```powershell
winget install --id Typst.Typst
```

Danach **PowerShell neu öffnen** und prüfen:

```powershell
typst --version
```

> **Fallstrick:** Wenn `typst` nicht gefunden wird, hat das neue Fenster den
> aktualisierten Suchpfad noch nicht. Fenster schließen, neu öffnen.

### 2.2 Python (für die Prüfskripte und die Druckdateien)

```powershell
winget install --id Python.Python.3.12
pip install pymupdf
```

### 2.3 Ghostscript (nur für die Druckdatei des Innenteils)

Wandelt die Farben nach CMYK. Ohne Ghostscript entsteht die Druckdatei
trotzdem, bleibt aber in RGB — das reicht zum Anschauen, nicht für die
Druckerei.

Ghostscript gibt es nicht über winget. Installer von der offiziellen Seite
holen und ausführen:

<https://ghostscript.com/releases/gsdnld.html> → *Ghostscript AGPL Release*,
64-bit-Installer für Windows.

Prüfen (neues PowerShell-Fenster):

```powershell
gswin64c --version
```

Findet PowerShell den Befehl nicht, liegt Ghostscript trotzdem meist unter
`C:\Program Files\gs\gs<version>\bin\` — die Vorlage sucht dort auch
selbst nach. Fehlt es ganz, sagt das Skript beim Bauen Bescheid und erzeugt
die Druckdatei in RGB statt CMYK.

### 2.4 Schriften

Die Vorlage setzt in **Cambria** — der Schrift, in der auch die
Referenzfassung der Reihe gesetzt ist. Cambria gehört zu Microsoft Office
und ist auf den meisten Arbeitsplätzen vorhanden. Prüfen:

```powershell
typst fonts | Select-String Cambria
```

Erwartet werden zwei Einträge: `Cambria` und `Cambria Math`.

> **Fallstrick:** Findet Typst die Schrift nicht, setzt es stillschweigend
> eine Ersatzschrift — das PDF sieht dann falsch aus, ohne dass eine
> Fehlermeldung kommt. Deshalb: einmal `typst fonts` prüfen. Fehlt Cambria,
> hilft eine Office-Installation oder das Nachinstallieren der
> „ClearType-Schriftartensammlung".

Zusätzlich verwendet die Vorlage **Bahnschrift** (bei Windows dabei) für den
Umschlag und **Cambria Math** für Formeln.

### 2.5 Farbprofil

`template/ISOcoated_v2_300_eci.icc` liegt bei und gehört dazu. Es ist die
Ausgabebedingung, für die WirMachenDruck produziert: Ghostscript trennt damit
nach CMYK, und die Druckdateien tragen es als *OutputIntent* eingebettet.
Ohne diese Datei bauen die Skripte trotzdem durch, rechnen die Farben dann
aber mit dem Ghostscript-Standard und sagen es in der Ausgabe.

### 2.6 Editor

Empfehlung: **Visual Studio Code** mit der Erweiterung **Tinymist Typst**.
Die zeigt das PDF live neben dem Text an.

```powershell
winget install --id Microsoft.VisualStudioCode
code --install-extension myriad-dreamin.tinymist
```

---

## 3. Der erste Durchlauf

Alles bauen:

```powershell
cd "C:\Arbeitsordner\ISEM Dissertationsvorlage Typst"
.\template\bauen.ps1          # unter macOS/Linux: ./template/bauen.sh
```

Das dauert ein paar Sekunden und erzeugt alle PDF. Am Ende siehst du
Prüfberichte — die solltest du lesen, dazu Kapitel 7.

Nur den Innenteil bauen, während du schreibst:

```powershell
cd inhalt
typst watch --root .. main.typ ../build/Onlineversion/innenteil.pdf
```

`watch` baut bei jedem Speichern neu. Mit Strg+C beenden.

> **Fallstrick:** Das `--root ..` ist Pflicht. Deine Hauptdatei liegt in
> `inhalt/`, die Vorlage in `template/` — Typst darf standardmäßig aber nur
> auf den Ordner der Hauptdatei zugreifen. `--root ..` macht das ganze
> Repositorium zur Wurzel. Wer in VS Code den Repositoriumsordner öffnet,
> braucht nichts weiter: Tinymist nimmt den Arbeitsbereich als Wurzel.

### 3.1 Eigenes Repositorium und Vorlagen-Updates

Die Trennung in `inhalt/` (deine Arbeit), `inhalt-vorlage/` (das Beispiel)
und `template/` (die Vorlage) ist dafür gemacht, dass du die Vorlage
während der ganzen Schreibzeit aktuell halten kannst, auch über Jahre.

**Anlegen.** Auf der GitHub-Seite der Vorlage **„Use this template“ →
„Create a new repository“** wählen, als Besitzer dich selbst eintragen und
**Private** einstellen. Bitte keinen Fork: Ein Fork dieses öffentlichen
Repositoriums ist selbst öffentlich, lässt sich nicht auf privat umstellen
und schlägt Pull Requests standardmäßig gegen die Vorlage vor. Dein Text
wäre dann für alle lesbar.

Danach klonen und den Arbeitsordner einmalig als Kopie des Beispiels
anlegen:

```powershell
git clone https://github.com/<dein-name>/<dein-repositorium>.git
cd <dein-repositorium>
Copy-Item -Recurse inhalt-vorlage inhalt     # macOS/Linux: cp -r inhalt-vorlage inhalt
git add inhalt
git commit -m "Eigener Arbeitsordner"
git push
```

Alle Bau- und Prüfskripte nehmen automatisch `inhalt/`, sobald es existiert;
vorher bauen sie das Beispiel.

**Aktualisieren.** Wenn die Vorlage eine neue Version hat:

```powershell
.\template\aktualisieren.ps1                 # neueste Release-Version
.\template\aktualisieren.ps1 -Stand v1.3.0   # eine bestimmte Version
.\template\aktualisieren.ps1 -Stand main     # aktueller Entwicklungsstand
```

Unter macOS/Linux heißt es `./template/aktualisieren.sh`, die Version steht
dort ohne `-Stand` dahinter.

Das Skript holt die Vorlage, zeigt, was sich seit deinem letzten Update
getan hat, und ersetzt dann genau die Teile, die der Vorlage gehören:
`template/`, `inhalt-vorlage/`, `docs/` sowie `README.md`, `LICENSE`,
`NOTICE`, `.editorconfig`, `.gitattributes` und `.gitignore`. Deinen Ordner
`inhalt/` fasst es nie an. Am Ende steht ein Commit „Vorlage aktualisiert
auf …“; welcher Stand das war, merkt sich die Datei `.vorlage-stand`.
Danach einmal bauen und durchsehen. Gefällt dir das Ergebnis nicht, nimmt
`git revert HEAD` das Update zurück.

Das Skript braucht keine gemeinsame Git-Geschichte mit der Vorlage. Es
arbeitet deshalb mit „Use this template“ genauso wie mit einer Kopie. Es
bricht ab, statt etwas kaputt zu machen,

- wenn du ungesicherte Änderungen hast (erst committen),
- wenn der gewünschte Stand älter ist als deiner,
- wenn du selbst Dateien in `template/` oder den anderen Vorlagenteilen
  geändert hast. Diese Änderungen gingen beim Update verloren. Mit
  `-Erzwingen` (bzw. `--erzwingen`) läuft es trotzdem.

Ist dein Repositorium versehentlich öffentlich, weist das Skript darauf hin,
sofern die GitHub-CLI `gh` installiert ist.

Darum gilt: In `template/` wird nichts angepasst. Fehlt dir dort etwas, mach
ein Issue daraus. Dann bekommt es jede zukünftige Arbeit, und dein nächstes
Update bringt es dir mit.

**Kurz vor der Abgabe** lohnt es sich, auf einer Release-Version zu stehen
und danach nicht mehr zu aktualisieren. Dann ändert sich der Satz nicht mehr
unter deinen Händen.

---

## 4. Wo du was einträgst

Alles, was zu deiner Arbeit gehört, liegt in **`inhalt/`** — die Vorlage
selbst in `template/`, und dort änderst du nichts. Im Alltag brauchst du
**zwei Dateien**:

| Datei | Inhalt |
|---|---|
| `inhalt/angaben.typ` | alles über die Arbeit: Titel, Name, Gutachter, Fassung, Schlagworte, welche Verzeichnisse |
| `inhalt/buchdaten.typ` | alles über das Buch: Bandnummer, Seitenzahl, Rückentext |

Titel, Name und Schlagworte aus `angaben.typ` landen zugleich in den
**PDF-Metadaten** aller erzeugten Dateien — Repositorien und Suchmaschinen
lesen sie aus.

Der Text selbst steht in:

```
inhalt/kapitel/01_einleitung.typ      ein Kapitel je Datei
inhalt/anhang/A_ergaenzungen.typ
inhalt/titelei/vorwort.typ            Vorwort, Danksagung, Zusammenfassung …
inhalt/literatur.bib                  die Quellen
inhalt/abbildungen/                   Bilddateien
inhalt/main.typ                       Reihenfolge deiner Kapitel und Anhänge
```

Ein neues Kapitel: Datei in `inhalt/kapitel/` anlegen (erste Zeile
`#import "/template/innenteil/isem.typ": *`) und in `inhalt/main.typ` eine
Zeile in die Kapitelliste eintragen — Titel, Kennung, Datei.

### 4.1 Die wichtigste Variable: `fassung`

Die TUHH kennt genau zwei Fassungen, und sie unterscheiden sich nicht im
Inhalt, sondern im Vorspann:

| | `"eingereicht"` (Gutachterfassung) | `"genehmigt"` (Veröffentlichung) |
|---|---|---|
| Deckblatt | „**Dem** Promotionsausschuss … **vorgelegte** Dissertation" | „**Vom** Promotionsausschuss … **genehmigte** Dissertation" |
| Deckblattrückseite | nicht vorgesehen | **Pflicht**: Gutachtende + Tag der mündlichen Prüfung |
| Jahreszahl | Jahr der Einreichung | Jahr der **Veröffentlichung**, nicht der Prüfung |
| Betreuung auf dem Deckblatt | ja | nein |
| Vorwort, Danksagung, Widmung, Motto | **verboten** | erlaubt |
| Schmutztitel, Impressum, Vorwort des Herausgebers | entfallen | Teil der Reihe |
| Zusammenfassung | **Pflicht** | erlaubt |
| Lebenslauf | **Pflicht**, letzte bedruckte Seite, lückenlos ab der Grundschule | optional |
| Eidesstattliche Erklärung | separate Anlage zum Antrag, nicht eingebunden | nicht verlangt |
| Eigene Veröffentlichungen | separate Anlage zum Antrag | nach Leitfaden nicht als eigene Liste |
| Format | DIN A4, ohne Umschlag (Vorgabe des Instituts) | DIN A5 mit Umschlag der Reihe |

**Die Gutachterfassung baust du mit einem eigenen Befehl:**

```powershell
.\template\gutachten.ps1          # unter macOS/Linux: ./template/gutachten.sh
```

In `inhalt/` stellst du dafür nichts um. `fassung` bleibt auf `"genehmigt"`;
das Skript lässt weg, was nicht hineingehört, und ergänzt, was Pflicht ist.
Weicht das Jahr der Einreichung vom Jahr der Veröffentlichung ab, trägst du es
als `jahr_einreichung` ein. Das Ergebnis ist
`build/Gutachterversion/dissertation.pdf`: doppelseitig, zum Drucken und zum
Verschicken, damit die Seitenzahlen auf Papier und im PDF übereinstimmen.

Der Satz ist derselbe wie im Buch, nur um den Faktor 1,2 größer: Die
Grundschrift steht in 12 pt, die Fußnoten in 10,8 pt. Zeilen brechen wie im
Buch um, und Abbildungen mit fester Breite passen ohne Änderung. Auf die Seite
gehen aber 45 statt 38 Zeilen – die **Seitenzahlen der Gutachterfassung gelten
also nicht für das Buch**. Bilder verlieren durch die Vergrößerung ein
Sechstel ihrer Auflösung, aus 300 dpi werden 250 dpi.

Beim Schreiben zeigt `typst watch` dieselbe Fassung noch unvergrößert, wenn du
`--input fassung=eingereicht --input ausgabe=druck --input farbraum=rgb`
anhängst.

**Separat zum Antrag, nicht in die Arbeit:** Diese Anlagen baut das Skript
gleich mit, je eine Datei in `build/Gutachterversion/Anlagen/`:

| Anlage | Text aus `inhalt/` | Umfang |
|---|---|---|
| Kurzfassung | `titelei/zusammenfassung.typ` | höchstens eine Seite DIN A4 |
| Abstract für die Bibliothek | `anlagen/abstract_de.typ`, `anlagen/abstract_en.typ` | je etwa fünf Zeilen |
| Eigene Publikationen | `titelei/eigene_veroeffentlichungen.typ` | alle aus der Promotionszeit |
| Eingeflossene studentische Arbeiten | `anlagen/eingeflossene_arbeiten.typ` | nur Arbeiten, deren Inhalte in die Dissertation **eingeflossen** sind, nicht alle betreuten |

Hast du nichts zu melden, lässt du die Datei der jeweiligen Liste leer. Daraus
wird die verlangte Nullmeldung. Fehlt eine Datei, meldet das Skript es; kopiere
sie dann aus `inhalt-vorlage/`. Verweise und Zitate (`@…`) funktionieren in
diesen Texten nicht, weil die Anlagen ohne die Arbeit gesetzt werden.

Selbst beilegen musst du die eidesstattliche Erklärung auf dem Formblatt der
TUHH (zwei Seiten mit Belehrung).

Stellst du `fassung` in `angaben.typ` von Hand auf `"eingereicht"`, bleibt es
bei DIN A5. Dann schaltest du die Teile selbst, und Typst bricht mit einer
Meldung ab, wenn etwas nicht zulässig ist. Beispiel:

```
error: angaben.typ: Vorwort ist in der eingereichten Fassung nicht zulässig
       (docs/ANLEITUNG.md, Abschnitt 4.1).
       mit_vorwort auf false setzen oder fassung auf "genehmigt" ändern.
```

### 4.2 Die übrigen Variablen

Alle Variablen stehen kommentiert in den beiden Dateien. Die, bei denen
erfahrungsgemäß etwas schiefgeht:

| Variable | Achtung |
|---|---|
| `hochschule` | Die Zeile hinter „Vom Promotionsausschuss". Sie wird **gebeugt**: „*der* Technischen Universität Hamburg", aber „*des* Karlsruher Instituts für Technologie". Nur bei Fremdbänden der Reihe zu ändern. |
| `grad` | Genderform **konkret** ausschreiben: „Doktor-Ingenieur" oder „Doktor-Ingenieurin", nie „Doktor-Ingenieur(in)". Die TUHH verlangt das ausdrücklich. |
| `art` | „Monografie" oder „kumulativ" — die Angabe gehört auf das Deckblatt und ist nicht weglassbar. |
| `geburtsort` | Bei Geburt außerhalb Deutschlands **mit Land**: „Baltimore, USA". |
| `jahr` | In der genehmigten Fassung das Jahr der **Veröffentlichung**. Nicht das Jahr der mündlichen Prüfung — ein klassischer Fehler. |
| `seiten` (in `buchdaten.typ`) | Muss der tatsächlichen Seitenzahl des Innenteils entsprechen, sonst stimmt die Rückenstärke nicht. `.\template\bauen.ps1` prüft das und sagt dir die richtige Zahl. |

---

## 5. Aufbau der Arbeit

Die Reihenfolge ist bewusst so gewählt, dass der Text früh beginnt:

```
Schmutztitel (Reihe, Band, Kurztitel)      ┐  ungezählt
Deckblatt                                  │
Deckblattrückseite (Gutachtende)           │
Impressum der Reihe mit Kolophon           │
Vorwort des Herausgebers                   │  römisch nummeriert
Vorwort zum Band                           │  (I, II, III, …)
Danksagung                                 │
Kurzfassung / Abstract                     │
Motto / Widmung                            │
Inhaltsverzeichnis                         ┘  das einzige Verzeichnis vorn

1  Einleitung                              ┐
2  Stand der Forschung                     │  arabisch, beginnt neu bei 1
3  Zusammenfassung und Ausblick            ┘

Literaturverzeichnis                       ┐  römisch, setzt die Zählung
Eigene Veröffentlichungen                  │  der Titelei fort (XVII …)
Betreute Abschlussarbeiten                 │
Abbildungs-, Tabellenverzeichnis           │
Formelzeichen, Abkürzungen, Glossar        │
KI-Erklärung                               │
Eidesstattliche Erklärung (abgeschaltet)   │
Anhang (Trennseite mit Einführung)         │
  A  Erster Anhang                         │
  B  Zweiter Anhang                        │
Lebenslauf                                 ┘
```

Alles Nachschlagbare steht hinten. Vorn steht nur, was man vor dem Lesen
braucht. Die PDF-Seitenlabels bilden dieselbe Zählung ab: Was im PDF-Reader
als Seitenzahl steht, steht auch gedruckt auf der Seite.

Ein Bestandteil lässt sich in `angaben.typ` an- und abschalten:

```typst
mit_motto: false,
mit_formelzeichen: true,
```

Die Verzeichnisse von den Abbildungen bis zum Glossar stehen untereinander,
weil sie selten eine Seite füllen. Mit `verzeichnisse_fortlaufend: false`
beginnt jedes auf einer eigenen Seite. Beides ändert den Umfang, also danach
`seiten` in `buchdaten.typ` prüfen.

Eigene Veröffentlichungen (`titelei/eigene_veroeffentlichungen.typ`) und
betreute Abschlussarbeiten (`titelei/studentische_arbeiten.typ`) werden wie
das Literaturverzeichnis gesetzt: je Eintrag ein Absatz, Autor und Jahr fett.

```typst
*Mustermann, M., & Bursac, N. (2026).* Titel des Artikels. _Zeitschrift_, …
```

Die eidesstattliche Erklärung ist abgeschaltet, weil sie im Buch nicht
verlangt wird. Mit `mit_eidesstattliche_erklaerung: true` erscheint das
Formular der Geschäftsstelle des Promotionsausschusses mit Logo und festem
Wortlaut, aber ohne die Belehrung. Es ersetzt also nicht das Formblatt zum
Antrag. Das Formular steht in der Vorlage
(`template/innenteil/tuhh.typ`), nicht im Inhaltsordner — es gibt dort nichts
auszufüllen außer der Unterschrift auf dem Ausdruck.

### 5.1 Wie der Satz aufgebaut ist

Der Innenteil ist als Buch gesetzt, nicht als Bericht:

| | Wert | warum |
|---|---|---|
| Format | 148 × 210 mm (A5) | Endformat laut Datenblatt |
| Satzspiegel | 119 × 173 mm, 38 Zeilen | 74 Zeichen je Zeile — im Optimum für Blocksatz |
| Bundsteg / Außensteg | 18 / 11 mm, gespiegelt | wie in der Word-Referenz: der breite Bund gleicht aus, was das gebundene Buch am Falz verschluckt (7 mm Falzkante beim Hardcover) |
| Kopfsteg / Fußsteg | 16 / 20,95 mm | erste Grundlinie auf 19,35 mm, wie in der Referenz |
| Grundschrift | Cambria 10 pt | |
| Zeilenschritt | 12,9 pt | Grundlinienraster |
| Absätze | 1 em Einzug, kein Abstand | klassischer deutscher Buchsatz; nach Überschriften und Abbildungen entfällt der Einzug |

**Registerhaltigkeit.** Der Fließtext steht auf einem Raster von 12,9 pt, auch
Abbildungen, Formeln, Kästen und Überschriften belegen volle Rasterzeilen.
Die Kapitelüberschrift steht fünf Rasterzeilen unter dem Kopfsteg. Vor einer
Abschnittsüberschrift der Ebenen 2 und 3 bleiben zwei Rasterzeilen frei,
danach eine; vor Ebene 4 und dem Zwischentitel bleibt eine frei, danach
keine. Eine Überschrift gehört so sichtbar zum Text darunter. Die erste
Grundlinie jeder Überschrift liegt auf dem Raster. Tabellenzeilen sind eine
Rasterzeile hoch, zwischen Kopf und erster Datenzeile steht eine Zeile mehr;
die Beschriftung über einer Tabelle steht ebenfalls im Raster.
Literaturverzeichnis und die Listen danach laufen im Zeilenschritt des
Fließtextes, ohne Abstand zwischen den Einträgen. Gegenüber der
Word-Referenz liegen die Abstände damit einige Punkt anders; dafür stehen
Vorder- und Rückseite eines Blattes deckungsgleich. Außerhalb des Rasters
bleiben nur Fußnoten, Beschriftungen unter Abbildungen sowie Deckblatt,
Impressum und das TUHH-Formular.

Wer eigene Bausteine baut, setzt sie in `raster-block(...)`; der rundet die
Höhe auf volle Zeilen auf, damit der Text darunter wieder im Raster steht:

```typst
#raster-block(vor: 1, luft: 6pt)[ ... ]
```

**Farben.** Im Druck wird direkt in CMYK gesetzt, nicht nachträglich
umgerechnet. Deshalb gibt es `schwarz`, `weiss`, `grau(30%)` und `accent`
statt `black`, `white` und `luma(...)`:

```typst
#table(stroke: 0.5pt + schwarz, ...)   // richtig
#table(stroke: 0.5pt, ...)             // wird im Druck vierfarbiges Schwarz
```

Der Grund: `black` ist DeviceGray, und die Trennung über das ICC-Profil macht
daraus C 78 / M 68 / Y 58 / K 94. Feine Linien und Schrift werden damit bei
der kleinsten Passerdifferenz unscharf. `template/innenteil/tools/pruefen.py` meldet
so etwas mit Seitenzahl.

### 5.2 Mikrotypografie

Zwei Dinge nimmt die Vorlage dem Schreiben ab; was sie darüber hinaus nach
DIN 5008 richtet, steht in 5.3.

**Schmale geschützte Leerzeichen.** „z.B." und „z. B." werden beide zu
„z. B." mit einem schmalen geschützten Leerzeichen (U+202F). Dasselbe gilt
für „u. a.", „d. h.", „i. d. R.", für Abkürzungen vor einer Zahl („S. 12",
„Abb. 3", „Kap. 2", „Nr. 5", „Bd. II", „Anh. A"), für „§ 6", für Zahl und
Einheit („15 %", „230 V", „12,5 kg") und für Datumsangaben
(„1. Januar 2026"). Die Teile fallen damit nie auf zwei Zeilen, und der
Abstand ist schmaler als ein Wortzwischenraum. Vor einem Wort („vgl. Kapitel
2", „Prof. Dr.", „ca. 15 %") steht dagegen ein voller geschützter
Wortzwischenraum: zusammengehalten, aber nicht zusammengedrängt.

**Kapitälchen für zitierte Personen.** Die Referenz setzt Autornamen im
Fließtext in Versalien. Typografisch richtig sind Kapitälchen, und Cambria
bringt echte mit:

```typst
#autor[Albers] beschreibt das Modell der SGE.
```

### 5.3 Schreibregeln nach DIN 5008 und DIN 1301

DIN 5008 legt die Schreib- und Gestaltungsregeln für die Textverarbeitung
fest, DIN 1301 die Einheiten und ihre Zeichen. Für eine Dissertation zählen
aus DIN 5008 vor allem die Abschnitte über Zwischenräume, Striche,
Rechenzeichen und Zahlen, aus DIN 1301 Teil 1 die Schreibweise der
Einheiten. Die Vorlage folgt dabei dem Entwurf DIN 1301-1:2025-03, der dem
aktuellen SI entspricht, und für Pegel und Verhältnisse dem Beiblatt 1. Was
sich am Text sicher erkennen lässt, setzt die Vorlage beim Setzen selbst um
(`template/innenteil/isem.typ`, Abschnitte „Zwischenräume nach DIN 5008“
und „Einheiten nach DIN 1301“). Du schreibst so, wie es dir aus der Feder
fließt:

| DIN 5008 | du schreibst | die Vorlage setzt |
|---|---|---|
| 6.5, 7.2 | `z.B.`, `S. 12`, `Prof. Dr. Neumann`, `St. Pauli` | Abkürzungen zusammengehalten (siehe 5.2) |
| 6.4 | `an der Wand ...` | geschütztes Leerzeichen vor „…“ |
| 8.2 | `Text - Einschub - Text`, `Text — Einschub` | Halbgeviertstrich „–“, davor geschützt |
| 9.3 bis 9.5 | `10 - 20`, `S. 12--14`, `Hamburg -- Hannover` | Bis- und Streckenstrich „–“; zwischen Zahlen beidseitig geschützt („S. 12 – 14“) |
| 9.1 | `§ 6`, `§§ 13 -- 23` | Paragrafzeichen an der Zahl |
| 10.1 bis 10.6, 10.9 | `3 + 6 = 9`, `Maßstab 1 : 100`, `< 10` | Rechenzeichen beidseitig geschützt |
| 10.7 | `15%` oder `15 %` | „15 %“ mit schmalem Zwischenraum |
| 11.2 | `12 300` | Dreiergruppen zusammengehalten |
| 6.6, 12.2 | `12,5 kg`, `EUR 270` | Zahl und Einheit zusammengehalten (Einzelheiten unten) |
| 7.2, 11.4.2 | `1. Mai 2019`, `im Mai 2019` | Tag, Monat und Jahr zusammengehalten |
| 17.2 | – | Überschriften ohne Silbentrennung |

Das gilt nur im Fließtext: Quelltext in `` `...` `` und Formeln in `$...$`
bleiben, wie sie sind. Strich- und Prozentregel greifen nur in deutschem
Text; im Englischen sind „15%“ und der Geviertstrich üblich.

Eine Regel bleibt beim Schreiben: **Zahlen ab fünf Stellen gliederst du
selbst** in Dreiergruppen („12 300“, nicht „12300“). Die Vorlage hält die
Gruppen zusammen, kann aber nicht wissen, ob „21073“ eine Menge oder eine
Postleitzahl ist. Vierstellige Zahlen bleiben ungegliedert.

**Einheiten nach DIN 1301.** Steht hinter einer Zahl ein Einheitenzeichen,
setzt die Vorlage es so, wie DIN 1301-1 es verlangt:

| DIN 1301-1 | du schreibst | die Vorlage setzt |
|---|---|---|
| 9.2 | `12,5 kg`, `230 kV`, `4,7 µF`, `3 dB` | schmaler geschützter Zwischenraum zwischen Zahl und Einheit |
| 9.2 | `90 °`, `45 ′`, `20 °C` | „90°“ und „45′“ ohne Zwischenraum, „20 °C“ mit |
| 9.2 | `_bei 12 kg Last_` | die Einheit aufrecht, auch in kursivem Text |
| 9.3, 9.5 | `12 N · m`, `50 km/h`, `3 W/m²` | die zusammengesetzte Einheit als Ganzes zusammengehalten |
| 9.4 (Hausregel) | `12 Nm`, `5 kWh`, `2 VA`, `3 mAh`, `5 mPas` | „12 N m“, „5 kW h“, „2 V A“, „3 mA h“, „5 mPa s“ |

Erkannt werden die Einheiten des SI mit ihren Vorsätzen von f bis T, die
neben dem SI zugelassenen wie min, h, l, t, bar, eV und ha sowie die
Zeichen aus Beiblatt 1 (Np, dB, phon, sone, bit). Zeichen, die ebenso gut
ein Wort oder eine Abkürzung sein können, lässt die Vorlage aus: a (Jahr),
d (Tag), b und u sowie C, F, S, T, H und B ohne Vorsatz – sonst würde aus
„Teil 2 C“ eine Ladung. Hinter diesen Zeichen setzt du den schmalen
Zwischenraum selbst: `5#schmalraum;d`.

**Produkte von Einheiten.** DIN 1301-1 erlaubt für ein Produkt den
Malpunkt („N·m“), den Zwischenraum („N m“) und auch die enge Schreibung
(„Nm“, „kWh“; 9.4). Die Vorlage weicht hier bewusst ab und trennt jedes
Produkt: Aus `12 Nm` wird „12 N m“, aus `5 kWh` „5 kW h“, jeweils mit
schmalem Zwischenraum; `12 N·m` bleibt stehen. Eng geschrieben erkennt sie
Produkte aus zwei Einheiten, deren erste nach einer Person benannt ist
(N, W, V, A, J, Pa, Ω …) und deren zweite m, s oder h ist, dazu „VA“ und
„kgm²“. Längere Ketten wie „Nms“ sind mehrdeutig (N·ms oder N·m·s?) und
bleiben stehen, ebenso „Nm³“, das meist den Normkubikmeter meint. Dort
schreibst du das Produkt selbst getrennt: `N m s`.

**Eingabe.** Die Hochzahlen ² und ³ tippst du mit AltGr+2 und AltGr+3, das µ
mit AltGr+M. Für einen negativen Exponenten ist der Schrägstrich meist
einfacher: `km/h` statt „km · h⁻¹“. In Formeln greift keine dieser Regeln;
dort stehen Einheiten als Text in Anführungszeichen, dann aufrecht, und mit
einem schmalen Zwischenraum hinter der Zahl: `$F = 12 thin "kN"$`.

**Was die Vorlage ohnehin erfüllt.** Fußnoten mit hochgestellten arabischen
Ziffern, kleiner gesetzt und durch einen Strich vom Text getrennt (17.7);
die Seitenzahl außen im Kopf (18.5); Abschnittsnummern und Titel im
Inhaltsverzeichnis an je einer Fluchtlinie (17.6); ein Tabellenkopf, der
auf der Folgeseite wiederholt wird, wenn du ihn mit `table.header(...)`
auszeichnest (14.2).

**Bewusste Abweichungen.** Die Norm ist für Briefe und Berichte aus der
Textverarbeitung geschrieben, nicht für den Buchsatz. An zwei Stellen folgt
die Vorlage deshalb dem Buchsatz:

- Zwischen Zahl und Einheit, in mehrgliedrigen Abkürzungen und in
  gegliederten Zahlen steht ein *schmales* geschütztes Leerzeichen statt
  eines vollen. Es hält genauso zusammen, ist aber so breit, wie es im
  Buchsatz üblich ist.
- Tabellen stehen ohne senkrechte Linien, mit linksbündigen Spaltenköpfen
  und in der Grundschrift (siehe 5.5, „Tabellen“). Die Norm sieht
  senkrechte Linien im Tabellenkopf, zentrierte Spaltenköpfe und für
  Zahlentabellen eine serifenlose Schrift vor.

**Grenzen.** Einen Absatz, der über die Seite läuft, verlangt die Norm mit
mindestens drei Zeilen unten und zwei oben (17.3). Typst verhindert nur die
einzelne Zeile; `umbruch_pruefen.py` meldet Hurenkinder und Schusterjungen.
Dezimalzahlen in einer Tabellenspalte richtet die Vorlage nicht am Komma
aus (11.6): Gib allen Werten einer Spalte gleich viele Nachkommastellen,
dann stehen die Kommas rechtsbündig untereinander. „mN“ ist immer
Millinewton; für Meter mal Newton schreibst du `N m` (DIN 1301-1, 9.4).

**Automatische Prüfung.** Was sich nicht sicher automatisch richten lässt,
meldet `template/innenteil/tools/din_pruefen.py`. Es liest die
Quelltexte in `inhalt/` (Fließtext, Beschriftungen und Fußnoten; Code,
Formeln, Labels und URLs nicht) und läuft bei jedem Bau mit:

| DIN 5008 | Meldung |
|---|---|
| 6.5 | Abkürzung für mehrere Wörter am Satzanfang („Z. B. …“), doppelter Punkt am Satzende („usw..“) |
| 8.1, 8.6 | Leerzeichen vor einem Satzzeichen oder innen an einer Klammer |
| 8.2 | Geviertstrich ohne Zwischenraum („Wort—Wort“) |
| 8.3 | englische Anführungszeichen “…” im deutschen Text |
| 9.4 | Bindestrich als Bis-Strich („10-20“) |
| 9.7 | Raute als Nummernzeichen („\#5“ statt „Nr. 5“) |
| 10.3 | Sternchen als Malzeichen, Malzeichen ohne Zwischenraum („3x4“) |
| 10.9 | Verhältnis ohne Zwischenraum („1:100“) |
| 11.1 | Dezimalpunkt vor einer Einheit („2.5 mm“) |
| 11.2 | ungegliederte Zahl ab fünf Stellen |
| 11.4 | zweistellige Jahreszahl im Datum; „2020-12-04“ und „04.12.2020“ gemischt |
| 11.5 | Uhrzeit mit Punkt oder einstelliger Stunde („9.30 Uhr“ statt „09:30 Uhr“) |
| 12.2 | Einheit ohne Zwischenraum („12kg“, „20°C“) |
| 17.2 | Punkt am Ende einer Überschrift |

| DIN 1301-1 | Meldung |
|---|---|
| 9.1 | falsche Groß- oder Kleinschreibung („KG“, „Khz“, „kw“, „°c“, „°K“) |
| 9.1 | Zwischenraum in „° C“ |
| Tabelle 3 | Abkürzung statt Einheitenzeichen („Std.“, „sec“, „qm“, „ccm“, „kmh“, „U/min“) |
| – | Einheit außerhalb des SI („PS“, „kcal“, „Torr“, „atm“, „Å“), mit der SI-Einheit, in der man sie angibt |
| 7.2 | Hochzahl als Ziffer oder mit Dach („m2“, „m^3“) |
| 7.3, 7.4 | doppelter Vorsatz („mµm“), Vorsatz am Kilogramm („µkg“ statt „mg“) |
| 9.5 | mehrere Schrägstriche („W/K/m“ statt „W/(K·m)“) |
| DIN 1313 | Einheit in eckigen Klammern („Masse [kg]“ statt „Masse in kg“) |

Die Einheiten prüft es auch in einer englischen Arbeit, die Regeln der
DIN 5008 nur in einer deutschen. Normnummern („ISO 14001“), Abschnitts- und Versionsnummern meldet es nicht.
Eine unbegründete Meldung – eine Postleitzahl, ein Produktname – schaltest
du mit einem Kommentar am Zeilenende ab:

```typst
Die Proben kamen aus 21073 Hamburg. // din: aus
```

Keine Meldung ist ein Abbruchgrund. Mit `--streng` endet das Skript mit
Fehlercode 1, sobald es etwas findet – etwa für eine automatische Prüfung
vor dem Einreichen.

### 5.4 Unterschied Druck- und Onlinefassung

Beide entstehen aus derselben Quelle; `--input ausgabe=druck` schaltet um.

Es entstehen **drei** Dateien aus derselben Quelle:

| | `Druckversion/innenteil.pdf` | `Onlineversion/innenteil.pdf` | `Archivversion/innenteil.pdf` |
|---|---|---|---|
| wofür | die Druckerei | lesen und verschicken | TORE und DNB |
| Farbraum | CMYK, ISO Coated v2 300 % (ECI) | RGB | RGB, PDF/A-OutputIntent |
| Schwarz | reines K | Schwarz | Schwarz |
| Seitenformat | 154 × 216 mm mit 3 mm Beschnitt | 148 × 210 mm | 148 × 210 mm |
| Seitenränder | gespiegelt (innen 14, außen 15 mm) | mittig, je 14,5 mm | mittig |
| Umfang | auf ein Vielfaches von 4 aufgefüllt | ohne Vakatseiten | ohne Vakatseiten |
| Verweise | schwarz, aber klickbar | Petrol | Petrol |
| Bildauflösung | 300 dpi | verkleinert | wie gesetzt |
| Standard | — | — | PDF/A-2b + PDF/UA-1 |

Die **Archivfassung** kommt unbearbeitet aus Typst. Jede Nachbearbeitung —
auch ein bloßes Neuspeichern — kann die Konformität brechen, ohne dass die
Datei es noch anzeigt. Deshalb wird sie weder verkleinert noch mit dem
Umschlag zusammengefügt.

Damit PDF/UA gelingt, braucht **jede Abbildung und jede Formel einen
Alternativtext** — auch einzelne Größen im Fließtext (`#mathe($m$, alt: "m")`).
Fehlt er, bricht der Bau mit einer Meldung ab, die die Stelle nennt:

```typst
#figure(abbildung("aufbau.png", alt: "Versuchsstand mit …"),
        caption: [Aufbau des Versuchsstands.])

#numbered-equation($ E = m dot c^2 $, alt: "E ist gleich m mal c hoch zwei")
```

### 5.5 Abbildungen, Tabellen und Formeln

Abbildungen und Tabellen sind gewöhnliche Typst-`figure`. Die Vorlage
beschriftet sie im Zuschnitt der Reihe: der Bezeichner fett in ISEM-Petrol,
die Nummer kapitelweise gezählt, Abbildungen **unterhalb**, Tabellen
**oberhalb**.

```typst
#figure(
  abbildung("aufbau.png", alt: "Versuchsstand mit …"),
  caption: [Aufbau des Versuchsstands.],
) <abb-aufbau>

#figure(
  table(
    columns: 2,
    align: (left, right),
    table.header([Merkmal], [Wert]),
    [Masse in kg], [12,4],
    [Länge in mm], [240],
  ),
  caption: [Kenngrößen des Prüflings.],
) <tab-kenngroessen>

#numbered-equation($ E = m dot c^2 $) <gl-energie>
```

**Tabellen** setzt die Vorlage nach den Regeln des Buchsatzes (booktabs):
eine kräftige Linie über dem Kopf, eine feine darunter und eine kräftige
unter der letzten Zeile — keine senkrechten Linien, keine Kästen. Die erste
Zeile ist der Kopf. Text steht links, Zahlen stehen rechts
(`align: (left, right)`), die Einheit gehört in den Kopf oder an die
Zeilenbezeichnung, nicht in jede Zelle. Wer eigene Linien braucht, gibt
`stroke:` an und bekommt dann genau diese; für einen gestuften Kopf zieht
`table.hline(start: 1, end: 3, stroke: 0.5pt + schwarz)` eine Teillinie.

Verwiesen wird mit `@abb-aufbau`; Typst schreibt „Abbildung 2.1" und hält die
Nummer beim Verschieben aktuell. `abbildung(name)` sucht die Datei in
`inhalt/abbildungen/`, skaliert das Bild auf Satzbreite und begrenzt die
Höhe, damit es nicht über den Satzspiegel läuft. Abgesetzte Formeln ohne
`numbered-equation` bleiben ohne Nummer.

Im **Anhang** zählen Abbildungen, Tabellen und Formeln je Anhangteil und
tragen dessen Buchstaben: die erste Tabelle in Anhang A ist „Tabelle A.1“,
die erste Formel in Anhang B „(B.1)“. Das gilt auch in den Verzeichnissen.
Eine eigene `set figure(numbering: …)`-Regel ist dafür nicht nötig.

**Malzeichen.** Typst setzt nebeneinanderstehende Größen in einer Formel eng
(`$m c^2$` ergibt „mc²“) — das Leerzeichen im Quelltext trennt nur die
Buchstaben. Ein Produkt bekommt einen Malpunkt (`$m dot c^2$`, „m · c²“) oder
einen schmalen Zwischenraum (`$m thin c^2$`); die Vorlage nutzt durchgehend
den Malpunkt. Dasselbe gilt für Einheiten im Fließtext: „12 N m“ oder
„12 N·m“; aus `12 Nm` macht die Vorlage „12 N m“, aus `5 kWh` „5 kW h“
(siehe 5.3).

**Übernommene Abbildungen brauchen eine Quellenangabe** (das verlangt auch
der TUHH-Leitfaden). Sie gehört mit `#bildquelle(<schlüssel>)` in die
Beschriftung:

```typst
#figure(
  abbildung("systemmodell.png", alt: "…"),
  caption: [Systemmodell nach #autor[Weilkiens].#bildquelle(<weilkiens2014>)],
) <abb-systemmodell>
```

Auf der Seite der Abbildung entsteht daraus die gewohnte Fußnote des
Zitierstils — die Quelle steht also dort, wo die Abbildung steht. Im
Abbildungsverzeichnis hinten wird sie automatisch unterdrückt: dort steht
nur die Beschriftung, keine Quelle und keine Fußnote.

Fachbegriffe lassen sich mit `definitionsbox[Begriff][Ein Begriff ist …]`
hervorheben: kräftige Petrol-Linie links, keine Titelzeile, der Begriff
erscheint im Satz fett in Petrol, wo immer er im Kasten vorkommt. Der erste
Teil (`[Begriff]`) wird nicht gedruckt, sondern füllt das Glossar. Für eine fette
Gliederungszeile, die weder ins Inhaltsverzeichnis noch in die Gliederung
gehört, gibt es `zwischentitel[…]` — eine echte Überschrift wäre dort falsch,
weil sie eine Lücke in die Ebenenfolge risse und PDF/UA abbräche. Formeln, die
nur als Bild vorliegen, setzt `formelbild("pfad", alt: "…")`.

---

## 6. Literatur und Zotero

Die Vorlage zitiert nach dem **ISEM-Zitationsstil**
(`template/ISEM-Zitationsstil.csl`). Es ist dieselbe Datei wie der
Zotero-Stil „TUHH-ISEM“ für Word und LaTeX
([Dokumentation](https://isem-tuhh.de/abschlussarbeiten/infoseite/zitationsstil/)).
„Ebd.“ setzt in Typst die Vorlage selbst (siehe unten). Die Quellen stehen in
`inhalt/literatur.bib`.

Normen und Richtlinien stehen unter ihrer Nummer: „VDI 2221 Blatt 1, 2019,
S. 5“, im Literaturverzeichnis „**VDI 2221 Blatt 1 (2019).** *Titel*.
Beuth.“ Lege sie in Zotero als Eintragstyp *Norm* an und trage ins Feld
*Nummer* die vollständige Nummer mit Kürzel und ohne Ausgabejahr ein, etwa
„VDI 2221 Blatt 1“ oder „DIN EN ISO 9001“. Steht dort nur „2221 Blatt 1“,
erscheint auch nur das.

### 6.1 Zotero mit der Vorlage verbinden

Der bequeme Weg ist ein Add-on, das die `.bib`-Datei automatisch aktuell hält:

1. **Better BibTeX installieren**
   [Download](https://retorque.re/zotero-better-bibtex/installation/) →
   in Zotero: *Werkzeuge → Add-ons → Zahnrad → Add-on aus Datei installieren*
   → Zotero neu starten.

2. **Zitierschlüssel festlegen.** In Zotero unter
   *Bearbeiten → Einstellungen → Better BibTeX → Citation keys* das Format
   `auth.lower + year` eintragen. Dann heißt ein Eintrag von Bursac aus 2023
   schlicht `bursac2023` — und genau so zitierst du ihn im Text.

3. **Sammlung exportieren.** Rechtsklick auf deine Sammlung →
   *Export Collection…* → Format **Better BibTeX**, Haken bei
   **Keep updated** → speichern als `inhalt/literatur.bib`.

   Der Haken ist der entscheidende Teil: Zotero schreibt die Datei ab jetzt
   bei jeder Änderung neu. Du musst nie wieder exportieren.

4. **Zitieren.** Im Text:

   ```typst
   Das zeigt sich in mehreren Arbeiten @bursac2023 @mustermann2024.
   Die Seite steht in eckigen Klammern @bursac2023[S. 12--14].
   ```

**Ebd. und Seitenbereiche.** Jeder Beleg wird zur Fußnote. Folgt
ein Beleg unmittelbar auf denselben, steht in der Note nur „Ebd.“ (in einer
englischen Arbeit „Ibid.“), bei einer anderen Seite „Ebd., S. 14“. Das gilt
nur, wenn die vorige Note genau diesen einen Beleg enthält: Nach einer
eigenen Anmerkung oder nach einer Note mit mehreren Belegen steht wieder der
volle Beleg, ebenso ohne Seitenangabe nach einer Note mit Seitenangabe. Die
erste Note einer Seite ist nie „Ebd.“: Steht der vorige Beleg auf einer
früheren Seite, wiederholt die Note den vollen Beleg, damit der Bezug auf
derselben Seite zu sehen ist. Seitenbereiche
setzt die Vorlage nach DIN 5008 mit Halbgeviertstrich und geschützten
Zwischenräumen, im Text wie im Literaturverzeichnis („S. 12 – 14“,
„45 – 67“).

**Mehrere Belege in einer Note.** Stehen mehrere Belege nebeneinander
(`@bursac2023 @mustermann2024`), fasst der Zitierstil sie in einer Fußnote
zusammen, getrennt durch Semikolon. Bleibt die Note bei zwei Zeilen oder
weniger, läuft sie durch. Wird sie länger, beginnt jeder weitere Beleg auf
einer neuen Zeile, damit die Quellen auseinanderzuhalten sind. Ein Semikolon
innerhalb eines Belegs, etwa in der Seitenangabe `[S. 101; 233]`, bricht
nicht um.

### 6.2 Fallstricke bei der Literatur

- **Umlaute:** Better BibTeX schreibt sie korrekt als UTF-8. Wenn du eine
  `.bib` aus einer anderen Quelle nutzt und im PDF `M\"uller` erscheint,
  fehlt die richtige Kodierung.
- **Autorenlisten nicht kürzen.** Die TUHH verbietet „et al." im
  Literaturverzeichnis ausdrücklich. Trage in Zotero alle Autoren ein.
- **DOI entweder überall oder nirgends.** Auch das steht so im TUHH-Leitfaden.
- **Online-Quellen brauchen ein Abrufdatum** (Zotero-Feld *Zugriff*).
- **Keine Insider-Kürzel** für Zeitschriften oder Konferenzen — der volle
  Name muss erkennbar sein.

---

## 7. Was die Prüfskripte machen

`.\template\bauen.ps1` baut nicht nur, sondern prüft auch. Die Berichte:

| Skript | prüft |
|---|---|
| `template/cover/tools/pruefen.py` | Umschlagformat, Beschnitt, CMYK, Schrifteinbettung |
| `template/innenteil/tools/pruefen.py` | Innenteilformat, Beschnitt, Sicherheitsabstand, 7 mm Falzkante, Bogenteilung, Bildauflösung, CMYK, reines K, OutputIntent, Lesezeichen |
| `template/innenteil/tools/tuhh_pruefen.py` | die TUHH-Formalia am fertigen PDF |
| `template/innenteil/tools/umbruch_pruefen.py` | Hurenkinder, Schusterjungen, Trennungen über den Seitenumbruch, Trennungsleitern, kurze Schlusszeilen, Bildauflösung |
| `template/innenteil/tools/abgabe_pruefen.py` | was vor der Abgabe noch offen ist: markierte Stellen und Platzhalter, Lücken ab drei Monaten im Lebenslauf, gekürzte Autorenlisten, fehlende Abrufdaten und DOI |
| `template/innenteil/tools/din_pruefen.py` | Schreibweisen nach DIN 5008 und Einheiten nach DIN 1301 in den Quelltexten, die der Satz nicht selbst richten kann (siehe 5.3) |

Offene Stellen markierst du beim Schreiben mit `#todo[...]`. Sie stehen dann
rot im PDF, und `abgabe_pruefen.py` listet sie mit Seitenzahl auf:

```typst
Die Studie umfasste #todo[Anzahl] Personen.
```

Geprüft wird die fertige Datei. Eine offene Stelle in der Danksagung zählt also
nur beim Buch, nicht in der Gutachterfassung. Die Abfrage der markierten
Stellen braucht Typst ab 0.15.

Dazu kommen `template/tools/umfang_pruefen.py` (gleicht die Seitenzahl im
Cover gegen den Innenteil ab), die beiden Umbruch-Helfer
(`umbruch_heilen.py`, `absatzumbruch_heilen.py`) und
`template/innenteil/tools/verkleinern.py`: Es fasst gleiche Bilder zusammen
und begrenzt die Auflösung auf die von der Druckerei geforderten 300 dpi.
Bei einer Arbeit mit vielen Abbildungen macht das den Unterschied zwischen
einer handlichen und einer unverschickbaren Datei — im Testband von
21,5 MB auf 7,4 MB. `.\template\bauen.ps1` ruft es selbst auf.

Die Werkzeuge für die **Übernahme einer bereits gedruckten Arbeit**
(Wort-für-Wort-Abgleich, Fußnotenkontrolle, Zitatprüfung gegen das
Original-PDF …) liegen nicht in der Vorlage, sondern beim Belegexemplar im
Repository von Band 000. Wer neu schreibt, braucht sie nicht.
Ein `[!!]` bedeutet: So kann das nicht in den Druck. Ein `[ ?]` ist ein
Hinweis, den du selbst beurteilen musst.

**Wichtig:** Die Skripte prüfen, was maschinell prüfbar ist. Was sie nicht
können, listen sie am Ende ihrer Ausgabe auf — etwa die Lesbarkeit der
Schrift *in* deinen Abbildungen oder die Aktualität des Lebenslaufs.
Diese Punkte bleiben deine Aufgabe.

---

## 8. Warum Umschlag und Innenteil getrennte Dateien sind

Das ist die Frage, die am häufigsten kommt. Der Grund liegt in der
Buchherstellung:

**Es sind zwei verschiedene Druckerzeugnisse.** Der Innenteil wird auf
115 g/m² Bilderdruck gedruckt, gefalzt und fadengeheftet. Der Umschlag wird
auf 135 g/m² Papier gedruckt, folienkaschiert und auf 2,2 mm Graupappe
aufgezogen. Zwei Maschinen, zwei Papiere, zwei Dateien — die Druckerei
verlangt sie getrennt.

**Die Formate sind verschieden:**

| | Endformat | Datenformat (mit Beschnitt) |
|---|---|---|
| Innenteil | 148 × 210 mm | 154 × 216 mm (3 mm) |
| Umschlag | (306 mm + Rücken) × 215 mm | (336 mm + Rücken) × 245 mm (15 mm) |

Der Umschlag ist eine einzige breite Seite: Rückseite, Buchrücken und
Titelseite nebeneinander. Der Buchdeckel ist zudem etwas größer als der
Buchblock (153 × 215 statt 148 × 210 mm) — deshalb steht der Umschlag beim
fertigen Buch leicht über.

**Der Umschlag hängt vom Innenteil ab.** Die Rückenstärke ergibt sich aus der
Seitenzahl:

```
Rücken = Seiten / 2 × Blattdicke + 2 × Graupappe
```

Deshalb trägst du die Seitenzahl in `inhalt/buchdaten.typ` ein, und deshalb
prüft `template/tools/umfang_pruefen.py`, ob sie noch stimmt. Solange du schreibst,
wird sie nicht stimmen — das ist normal. Vor dem Druck muss sie stimmen.

**Für online ist es umgekehrt.** Da will niemand zwei Dateien. Deshalb baut
`template/tools/gesamt.py` eine Datei: Titelseite, Innenteil, Rückseite — mit den
Lesezeichen des Innenteils und den richtigen Seitenlabels. Der Buchrücken
entfällt dabei, denn ein PDF hat keinen.

---

## 9. Zum Drucken

Was WirMachenDruck bekommt:

1. `build/Druckversion/umschlag.pdf` — **nicht** `umschlag-kontrolle.pdf`, die hat
   Hilfslinien drin.
2. `build/Druckversion/innenteil.pdf`

Grundlage ist das Datenblatt `buecher_mit_hardcover_dina5_hoch_44_1.pdf`
(Seite 2 beschreibt die Inhaltsseiten). Was dort steht, prüft
`template/innenteil/tools/pruefen.py` Punkt für Punkt: Datenformat 154 × 216 mm,
Endformat 148 × 210 mm, 3 mm Beschnitt, 5 mm Sicherheitsabstand, 7 mm
Falzkante am Bund der ersten und letzten Blätter, CMYK, mindestens 300 dpi,
eingebettete Schriften.

Vorher prüfen:

- [ ] `seiten` in `inhalt/buchdaten.typ` stimmt mit dem Innenteil überein
- [ ] Seitenzahl ist durch 4 teilbar — die Druckdatei füllt selbst auf, im
      Cover muss die aufgefüllte Zahl stehen
- [ ] Alle Prüfskripte laufen ohne `[!!]` durch
- [ ] Die von der Druckerei genannte Bundstärke stimmt mit der berechneten
      überein (sonst in `bund:` direkt eintragen)
- [ ] **Digitale Vorprüfung beim Prüfungsamt** — seit August 2026 verpflichtend
      **vor** dem Druck, verhindert Fehldrucke
- [ ] **Nutzungsrechtserklärung unterschrieben** — siehe 9.1

### 9.1 Rechte und Nutzungsrechtserklärung

Das Urheberrecht an der Dissertation liegt beim Verfasser und ist nicht
übertragbar (§ 29 UrhG) — deshalb steht im Impressum `© <Name>`, nie
`© ISEM`. Damit das Institut den Band drucken, vertreiben und online
stellen darf, räumt der Verfasser ihm ein einfaches Nutzungsrecht ein
(§ 31 UrhG). Die Vorlage bringt dafür ein Informationsblatt samt
unterschreibbarer Erklärung mit, nach dem Vorbild des TUHH-Blatts
„Abschlussarbeiten und Schutzrechte":

```powershell
typst compile --root . template/recht/nutzungsrechte.typ build/nutzungsrechte.pdf
```

Name, Titel, Band und Betreuung kommen automatisch aus
`inhalt/angaben.typ`. Ausdrucken, unterschreiben, im Institut ablegen.
Das Dokument ist eine Arbeitshilfe, keine Rechtsberatung — verbindliche
Auskünfte gibt das Justiziariat der TUHH.

> **Fallstrick Rückenstärke:** Die Blattdicke 0,104 mm ist aus der
> Herstellerangabe zurückgerechnet (204 Seiten → 15 mm). Ob WirMachenDruck
> wirklich linear rechnet, ist nicht bestätigt. Nimm die Zahl, die der
> Konfigurator für deine Seitenzahl nennt, und trage sie in `bund:` ein.

---

## 10. Häufige Fehler

| Symptom | Ursache | Lösung |
|---|---|---|
| `typst: command not found` | PowerShell kennt den neuen Pfad nicht | Fenster neu öffnen |
| PDF sieht nach der falschen Schrift aus | Cambria fehlt, Typst nimmt still einen Ersatz | `typst fonts \| Select-String Cambria` |
| `error: unknown variable: definitionsbox` | Kapiteldatei ohne Import-Zeile | erste Zeile `#import "/template/innenteil/isem.typ": *` |
| Literaturverweis erscheint als `@bursac2023` | Schlüssel steht nicht in `literatur.bib` | Zotero-Export prüfen |
| Umschlag passt nicht ums Buch | `seiten` veraltet | `.\template\bauen.ps1`, Umfangsbericht lesen |
| Änderung wirkt nicht | `typst watch` läuft noch mit alter Datei | Strg+C, neu starten |
| `file access denied` oder Vorlage nicht gefunden | `typst` ohne `--root ..` gestartet | `typst watch --root .. main.typ …` aus `inhalt/` |
| Abbildung wird nicht gefunden | Datei liegt nicht in `inhalt/abbildungen/` | `abbildung("bild.png", alt: "…")` sucht dort; anderer Ort: `"/inhalt/…/bild.png"` |

---

## 11. Der Beispielband

`Band000-Bursac/` ist ein vollständiger Band der Reihe, aus dem gedruckten
Original zurückgelesen: 217 Seiten, 90 Abbildungen, 9 Tabellen, rund 1000
Fußnoten. Er ist das Belegexemplar der Vorlage — was dort durchläuft, läuft
auch in einer neuen Arbeit. Er trägt seine eigene Kopie der Bau- und
Prüfskripte (noch in der älteren Ordnerstruktur mit `Innenteil/` und
`Cover/`) und baut mit seinem eigenen `.\bauen.ps1`.

Er ist zugleich der beste Ort, um zu sehen, wie die Prüfskripte an echtem
Text arbeiten: `umbruch_pruefen.py` meldet dort 143 Stellen — Hurenkinder,
Trennungen am Seitenende und Abbildungen mit 274 statt 300 dpi.

## 12. Ordnerübersicht

```
docs/ANLEITUNG.md             dieses Dokument
docs/AENDERUNGEN-GEGENUEBER-WORD.md  was anders ist als in Word, und warum
bauen.ps1                     baut alles und prüft alles (Windows)
bauen.sh                      dasselbe für macOS und Linux
build/                        die fertigen Dateien

inhalt/                       ← DEINE Arbeit (Kopie von inhalt-vorlage/)
  angaben.typ                 ← hier trägst du ein (auch PDF-Metadaten)
  buchdaten.typ               ← Angaben für den Umschlag
  main.typ                    Reihenfolge deiner Kapitel und Anhänge
  literatur.bib               Quellen (aus Zotero)
  kapitel/                    ← hier schreibst du
  anhang/  titelei/  abbildungen/
  anlagen/                    Texte für die separaten Anlagen zum Antrag

inhalt-vorlage/               ← das Beispiel. Wird per git merge aktualisiert;
                                Startpunkt und Referenz, nichts hineinschreiben.

template/                     ← die Vorlage. Wird per git merge aktualisiert.
  bauen.ps1  bauen.sh         baut alles und prüft alles (Windows / macOS+Linux)
  gutachten.ps1  gutachten.sh baut die Gutachterfassung in DIN A4 und die Anlagen
  anlagen.typ                 Satz der separaten Anlagen zum Antrag
  ISEM-Zitationsstil.csl      Zitierstil des Instituts
  ISOcoated_v2_300_eci.icc    Ausgabebedingung für den Druck
  buecher_mit_hardcover_...pdf  Datenblatt der Druckerei
  requirements.txt            Python-Pakete der Skripte
  innenteil/
    isem.typ                  das Layout: Satzspiegel, Raster, Farben, Verzeichnisse
    tuhh.typ                  Deckblätter und Fassungsregeln
    buch.typ                  Zusammenbau: Titelei, Hauptteil, Verzeichnisse
    bezeichner.typ            deutsche und englische Bezeichnungen
    impressum.typ             Schmutztitel und Impressum der Reihe
    tools/                    Druckdatei, Verkleinerung, Umbruch-, Format- und DIN-5008-Prüfung
  cover/
    COVER.md                  Details zum Umschlag
    umschlag.typ  bildschirm.typ
    src/                      Layout, Farben, Logos
    assets/                   Designvorlage, Datenblatt, ISEM-Logo
    tools/
  tools/
    farbprofil.py             trägt die Ausgabebedingung in die Druckdateien ein
    gesamt.py                 Umschlag + Innenteil → eine Online-Datei
    umfang_pruefen.py         gleicht Seitenzahl gegen Cover ab
```

---

## 13. Lizenz

Die Vorlage steht unter **CC0 1.0** — gemeinfrei, so weit das Recht es
zulässt. Du darfst sie kopieren, ändern und weitergeben, auch gewerblich,
ohne uns zu nennen und ohne zu fragen. Der Text deiner Arbeit gehört
selbstverständlich dir; CC0 betrifft nur die Vorlage.

Ausgenommen sind vier Bestandteile, die uns nicht gehören oder eine eigene
Lizenz tragen: der Zitierstil, die Logos von TUHH und ISEM, das Farbprofil
der ECI und die Schrift Cambria. Die Einzelheiten stehen in `NOTICE`.

Das Layout in `template/innenteil/isem.typ` ist für diese Reihe geschrieben. Es
bildet eine ältere, in Word gesetzte Referenzfassung nach: Satzspiegel,
Schriftgrade, Abstände, Kopfzeilen und Beschriftungen sind aus jener Datei
ausgemessen und im Kopf des Moduls dokumentiert.
