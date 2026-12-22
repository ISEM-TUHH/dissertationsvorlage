// ===========================================================================
//  Satzspiegel und Auszeichnungen der ISEM-Dissertationsvorlage.
//
//  Die Masze sind aus der Referenzfassung
//  "Diss_Artur_Krause_ISEM-Vorlage.pdf" ausgemessen. Jene Datei ist aus Word
//  auf das Datenformat 154 x 216 mm exportiert; alle Angaben hier beziehen
//  sich auf das Endformat A5 (148 x 210 mm), also auf das Datenformat
//  abzueglich 3 mm Beschnitt ringsum. Den Beschnitt legt erst
//  tools/druckdatei.py an.
//
//  Schriftgrade, Satzbreite, Stege und Zeilenabstand sind aus der Referenz
//  uebernommen. Bei zwei Punkten geht die Vorlage bewusst darueber hinaus,
//  weil die Referenz dort Word-Berichtssatz ist und kein Buchsatz:
//
//    Absaetze  Erstzeileneinzug statt Absatzabstand
//    Register  der Flieszttext steht auf einem Raster von 12,9 pt; nur
//              Ueberschriften halten die Abstaende der Referenz
//
//  Grundwerte (Endformat 148 x 210 mm):
//    Satzspiegel    119 x 173 mm, 38 Zeilen, 74 Zeichen je Zeile
//    Bundsteg       18 mm, Auszensteg 11 mm (im Druck gespiegelt)
//    Kopfsteg       16 mm (bis Oberkante der ersten Textzeile)
//    Fuszsteg       20,95 mm
//    Grundschrift   Cambria 10 pt, Zeilenschritt 12,9 pt
//    Ueberschriften 18 / 12 / 11 / 10 pt fett
//    Kopfzeile      8 pt, Linie 0,45 pt schwarz
//    Fusznoten      9 pt, Trennlinie 2 Zoll in ISEM-Petrol
// ===========================================================================

// ── Schriften ─────────────────────────────────────────────────────────────
#let body-font = "Cambria"
#let display-font = "Cambria"
// Word setzt die Kommentar- und Beschriftungsschrift in Calibri; im Satz
// wird sie nicht gebraucht, bleibt aber als Ausweichname stehen.
#let sans-font = "Calibri"
#let mono-font = "Consolas"

// ── Ausgabe ───────────────────────────────────────────────────────────────
// `typst compile --input ausgabe=druck` setzt doppelseitig fuer den Druck.
#let ist-druck = sys.inputs.at("ausgabe", default: "online") == "druck"

// ── Gutachterfassung ──────────────────────────────────────────────────────
// `--input fassung=eingereicht` setzt die Gutachterfassung fuer DIN A4.
//
// Gesetzt wird sie nicht in A4, sondern auf einer Seite von 175 x 247,5 mm;
// tools/a4_datei.py vergroeszert die fertige Datei um den Faktor 1,2 auf
// 210 x 297 mm. Satzbreite, Schriftgrade und Raster sind damit im Satz
// dieselben wie im Buch: Zeilen brechen gleich um, und Abbildungen mit
// fester Breite passen in beide Fassungen. Auf dem Papier steht die
// Grundschrift in 12 pt, die Fusznoten in 10,8 pt. Gebaut wird mit
// template/gutachten.ps1 (oder .sh).
#let gutachten-satz = sys.inputs.at("fassung", default: "") == "eingereicht"

// ── Inhaltsordner ─────────────────────────────────────────────────────────
// Die Arbeit liegt in inhalt/; solange es den Ordner nicht gibt (im frisch
// geklonten Vorlagen-Repositorium), springt der Bau auf das Beispiel in
// inhalt-vorlage/. Die bauen-Skripte reichen den Namen per
// `--input inhalt=...` durch; wer von Hand baut, uebergibt ihn genauso.
#let inhaltsordner = sys.inputs.at("inhalt", default: "inhalt")
/// Wurzelbezogener Pfad in den Inhaltsordner: `inhaltspfad("/titelei/x.typ")`.
#let inhaltspfad(rest) = "/" + inhaltsordner + rest

// ── Farben ────────────────────────────────────────────────────────────────
// Wie beim Umschlag ist jede Farbe in BEIDEN Farbraeumen verbindlich
// hinterlegt und wird nicht umgerechnet. Fuer den Druck steht damit
//
//   Flieszttext  0/0/0/100  - reines Schwarz im K-Kanal. Eine nachtraegliche
//                Trennung ueber ein ICC-Profil macht daraus vierfarbiges
//                Schwarz; im Buchsatz ist das ein Fehler, weil schon eine
//                geringe Passerdifferenz die Schrift unscharf erscheinen
//                laeszt.
//   Petrol       100/18/0/49 - Hausfarbe der Reihe, identisch zum Umschlag
//                (Cover/src/farben.typ).
#let farbraum = sys.inputs.at(
  "farbraum",
  default: if ist-druck { "cmyk" } else { "rgb" },
)
#let prozessfarbe(c, m, y, k, r, g, b) = {
  if farbraum == "rgb" { rgb(r, g, b) } else { cmyk(c, m, y, k) }
}

#let accent = prozessfarbe(100%, 18%, 0%, 49%, 0, 106, 129)
#let schwarz = prozessfarbe(0%, 0%, 0%, 100%, 0, 0, 0)
#let weiss = prozessfarbe(0%, 0%, 0%, 0%, 255, 255, 255)
#let label-color = accent

/// Grauton im K-Kanal. `grau(30%)` statt `luma(70%)` - sonst entsteht im
/// Druck ein vierfarbiges Grau.
#let grau(anteil) = if farbraum == "rgb" {
  luma(100% - anteil)
} else {
  cmyk(0%, 0%, 0%, anteil)
}

// Farbe der Verweise. Im Buch stoert eingefaerbte Schrift den Grauwert der
// Seite - dort bleiben Verweise schwarz, aber anklickbar. Am Bildschirm
// zeigt Petrol, dass ein Verweis dahintersteckt.
#let link-color = if ist-druck { schwarz } else { accent }

// ── Satzspiegel ───────────────────────────────────────────────────────────
//
// Die Stege folgen der Referenz: der Bundsteg ist mit 18 mm breit, der
// Auszensteg mit 11 mm schmal. Der breite Bund gleicht aus, was das
// gebundene Buch am Falz verschluckt - das Datenblatt des Hardcovers nennt
// fuer die ersten und letzten Blaetter 7 mm Falzkante.
//
// Im Druck wechseln Bund- und Auszensteg mit der Seite. Am Bildschirm wird
// nicht geblaettert, sondern gescrollt - dort stehen die Raender gleich, sonst
// springt der Text von Seite zu Seite.
//
// Die Gutachterfassung hat dieselbe Satzbreite (119 mm), aber breitere Stege
// und 45 statt 38 Zeilen. In A4, also mal 1,2: Satz 143 mm, Bund 40 mm,
// auszen 28 mm, Kopf 24 mm, Fusz 27 mm. Der Bund ist deutlich breiter, weil
// eine Klebebindung sich nicht flach aufschlagen laeszt.
#let seiten-breite = if gutachten-satz { 175mm } else { 148mm }
#let seiten-hoehe = if gutachten-satz { 247.5mm } else { 210mm }
#let inner-margin = if gutachten-satz { 33mm } else { 18mm } // Bundsteg
#let outer-margin = if gutachten-satz { 23mm } else { 11mm } // Auszensteg
#let online-margin = (inner-margin + outer-margin) / 2 // 14,5 mm, mittig
// Kopf- und Fuszsteg sind so gewaehlt, dass die erste Grundlinie auf
// 19,35 mm liegt und 38 Zeilen auf die Seite gehen - beides wie gemessen.
#let page-top-margin = if gutachten-satz { 20mm } else { 16mm }
#let page-bottom-margin = if gutachten-satz { 22.5mm } else { 20.95mm }
#let satz-breite = seiten-breite - inner-margin - outer-margin // 119 mm
#let page-body-height = seiten-hoehe - page-top-margin - page-bottom-margin // 171 mm

// Abstand der Kopfzeilenlinie zum Satzspiegel.
#let header-ascent = 2.83mm

// ── Vertikales Raster ─────────────────────────────────────────────────────
// Word legt die Zeilenbox mit Cambrias Schriftmaszen an (Oberlaenge 0,95 em,
// Unterlaenge 0,222 em) und rueckt die Grundlinien auf 1,29 em. Damit die
// erste Zeile genau auf dem Kopfsteg sitzt, werden die Kanten fest in em
// angegeben statt aus der Schrift gelesen.
#let text-top-edge = 0.95em
#let text-bottom-edge = -0.228em
#let zeilenkasten = 1.178 // Oberlaenge + Unterlaenge, in em
#let zeilenabstand = 1.29 // Grundlinienabstand, in em
#let leading-em = (zeilenabstand - zeilenkasten) * 1em // 0,112 em

// ── Grundlinienraster ─────────────────────────────────────────────────────
//
// Der Satz ist registerhaltig: die Grundlinien liegen auf allen Seiten - und
// damit auch auf Vorder- und Rueckseite eines Blattes - genau uebereinander.
// Im Buchdruck ist das der Regelfall, weil sonst die Zeilen der Rueckseite
// zwischen den Zeilen der Vorderseite durchscheinen und die Seite unruhig
// wirkt.
//
// Dazu muss jeder senkrechte Abstand ein Vielfaches des Zeilenschritts sein.
// `raster` ist dieser Schritt, `raster-phase` der Rest, der nach einem
// vollen Schritt bis zur Oberkante des naechsten Zeilenkastens fehlt - er
// steht deshalb unter jedem Rasterblock.
#let raster = 12.9pt
#let raster-phase = (zeilenabstand - zeilenkasten) * 10pt // 1,12 pt

// Leerzeile vor dem Satz, der eine Liste einleitet: `#vor-liste` in einer
// eigenen Zeile vor diesen Satz setzen. Einleitungssatz und Liste stehen so
// als ein Block im Text.
#let vor-liste = v(raster, weak: true)

// Erstzeileneinzug statt Absatzabstand: der klassische deutsche Buchsatz.
// Nach Ueberschriften, Abbildungen und Aufzaehlungen entfaellt er, weil dort
// schon der Umbruch den neuen Absatz anzeigt.
#let absatz-einzug = 1em

// Einleitungssatz einer Liste, fest an die Liste gebunden: `#listensatz[Satz:]`
// statt `#vor-liste` plus Satz. Davor die Leerzeile wie bei `vor-liste`;
// der Satz bleibt mit der folgenden Liste auf einer Seite (sticky), sodass
// er nie allein als letzte Zeile unten auf der Seite steht. Er traegt den
// Erstzeileneinzug eines Folgeabsatzes; nach einer Ueberschrift
// `einzug: false` setzen.
#let listensatz(einzug: true, inhalt) = block(
  sticky: true,
  above: raster,
  below: raster-phase,
  par(first-line-indent: (amount: if einzug { absatz-einzug } else { 0pt }, all: true), inhalt),
)

// Bildunterschriften stehen einen Grad kleiner als der Flieszttext.
#let beschriftung-groesze = 9pt

// Nachspann ab dem Literaturverzeichnis: Verzeichnisse (Abbildungen, Tabellen, Glossar, Formelzeichen,
// Abkuerzungen, Literatur, eigene Veroeffentlichungen, betreute Arbeiten),
// KI-Erklaerung und Lebenslauf
// stehen ebenfalls einen Grad kleiner: Sie sind Nachschlageteile, keine
// Lesetexte. Das Inhaltsverzeichnis und der Anhang bleiben in der
// Grundschrift, das TUHH-Formular behaelt seinen eigenen Satz.
//
// Damit das Register haelt, behaelt der kleinere Grad den Zeilenkasten der
// Grundschrift: Oberkante 9,5 pt ueber, Unterkante 2,28 pt unter der
// Grundlinie. So stehen die Grundlinien auf dem Raster, und alle
// Abstaende des Rasters (raster, raster-phase) gelten unveraendert.
#let verzeichnis-groesze = 9pt
#let verzeichnis-satz(body) = {
  set text(
    size: verzeichnis-groesze,
    top-edge: 0.95 * 10pt,
    bottom-edge: -0.228 * 10pt,
  )
  set par(leading: raster-phase, spacing: raster-phase)
  body
}

// Abstand der Kapitelueberschrift zum Kopfsteg: fuenf Rasterzeilen. Die
// Abstaende der Ueberschriften folgen dem Raster, nicht den Word-Werten -
// Word liegt hier einige Punkt daneben (Kapitel 4,5 pt hoeher, unter
// Ueberschriften 3,6 bis 4,4 pt knapper), verliert damit aber das Register.
#let kapitel-abstand-oben = 5 * raster

// ── Ueberschriften: Einzuege ──────────────────────────────────────────────
// Nummer steht am Bundsteg, der Titel an einem festen Tabulator; laeuft der
// Titel um, beginnt die Folgezeile bei 16 mm.
#let heading-hang = 16mm
#let heading-tab = ("1": 8mm, "2": 8mm, "3": 10mm, "4": 10mm)
#let heading-size = ("1": 18pt, "2": 12pt, "3": 11pt, "4": 10pt)
// Abstaende der Ueberschriften in Rasterzeilen. Eine Ueberschrift gehoert
// zum Text darunter, nicht zu dem darueber: oben steht mehr Luft als unten.
// Ebene 2 und 3 haben zwei Leerzeilen davor und eine danach, Ebene 4 (wie
// der Zwischentitel) eine davor und keine danach. `luft` ist der
// Mindestabstand unter der Schrift, bevor auf volle Zeilen aufgerundet
// wird - 0 pt laesst eine 10-pt-Zeile in genau eine Rasterzeile fallen.
#let heading-vor = ("2": 2, "3": 2, "4": 1)
#let heading-luft = ("2": 6pt, "3": 6pt, "4": 0pt)

// ── Sprachabhaengige Bezeichner ───────────────────────────────────────────
#let bezeichner-state = state("isem-bezeichner", (
  abbildung: "Abbildung",
  tabelle: "Tabelle",
))
#let benenne(abbildung: "Abbildung", tabelle: "Tabelle") = {
  bezeichner-state.update((abbildung: abbildung, tabelle: tabelle))
}
#let wort-abbildung() = bezeichner-state.get().abbildung
#let wort-tabelle() = bezeichner-state.get().tabelle

// ═══ Hilfsmittel ═══════════════════════════════════════════════════════════

/// Legt `inhalt` in einen Block, dessen Hoehe so bemessen ist, dass der
/// folgende Text wieder auf dem Grundlinienraster steht - gleich wie hoch der
/// Inhalt selbst ausfaellt.
///
/// Die Hoehe ist ein Vielfaches des Zeilenschritts abzueglich der
/// Rasterphase: den fehlenden Rest steuert Typst selbst bei, denn zwischen
/// zwei Bloecken steht immer mindestens der Absatzabstand (= die Phase).
/// Dadurch stimmt das Raster sowohl mitten im Text als auch dann, wenn der
/// Block oben auf einer Seite steht und sein Vorlauf entfaellt.
///
/// `luft` ist der Mindestabstand, der unter dem Inhalt frei bleiben soll,
/// bevor auf die naechste Rasterzeile aufgerundet wird.
#let auf-raster(inhalt, luft: 0pt) = layout(groesze => context {
  let hoehe = measure(inhalt, width: groesze.width).height
  let zeilen = calc.max(1, calc.ceil((hoehe + luft + raster-phase - 0.05pt) / raster))
  block(width: 100%, height: zeilen * raster - raster-phase, spacing: 0pt, inhalt)
})

/// Ein Rasterblock beginnt an der Oberkante eines Zeilenkastens. Ein anderer
/// Schriftgrad hat eine andere Oberlaenge, seine erste Grundlinie laege
/// darum neben dem Raster; `auf-grundlinie` rueckt sie zurecht. Die
/// Oberlaenge von 0,95 em ist an Ueberschriften und Beschriftungen gemessen.
#let auf-grundlinie(groesze, inhalt) = move(dy: (10pt - groesze) * 0.95, inhalt)

/// Rasterblock mit Vorlauf: `vor` leere Rasterzeilen ueber dem Inhalt.
#let raster-block(inhalt, vor: 1, nach: 0, luft: 0pt, sticky: false) = block(
  above: vor * raster + raster-phase,
  below: nach * raster + raster-phase,
  breakable: false,
  sticky: sticky,
  auf-raster(inhalt, luft: luft),
)

/// Nummer an einem Tabulator, Fortsetzungszeilen haengend eingezogen.
/// Ist die Nummer breiter als der Tabulator, rueckt der Titel nach - so
/// verhaelt sich auch der Tabulator in Word.
#let nummeriert(nummer, titel, tab: 8mm, hang: heading-hang) = context {
  let breite = measure(nummer).width
  set par(hanging-indent: hang, justify: false)
  if breite >= tab {
    [#nummer#h(0.5em)#titel]
  } else {
    [#box(width: tab, nummer)#titel]
  }
}

// Im Anhang werden die Ebene-1-Ueberschriften wie Vorspannteile gesetzt
// (12 pt), aber nummeriert - so zeigt es die Referenz.
#let anhang-modus = state("isem-anhang", false)

// Kapitelweise Nummer einer Abbildung, Tabelle oder Gleichung: "2.3" im
// Hauptteil, "A.3" im Anhang. Das Muster der Ueberschriften taugt dafuer
// nicht - es gilt fuer alle Ebenen und wuerde den Zaehler im Anhang wieder
// als Ziffer setzen. `ort` nimmt die Stelle eines Eintrags (Verzeichnisse),
// ohne ihn gilt die aktuelle Stelle; der Aufruf braucht dann `context`.
#let kapitelweise(n, ort: none, klammern: false) = {
  let im-anhang = if ort == none { anhang-modus.get() } else { anhang-modus.at(ort) }
  let kap = if ort == none { counter(heading).get() } else { counter(heading).at(ort) }
  let muster = if im-anhang { "A.1" } else { "1.1" }
  if klammern { muster = "(" + muster + ")" }
  numbering(muster, kap.first(), n)
}

// Nummernmuster fuer Abbildungen, Tabellen und Gleichungen. Typst bildet
// damit auch die Nummer im Verweis - aber an der Stelle des Verweises, so
// dass ein Verweis aus dem Anhang auf Abbildung 2.1 "A.1" zeigte. Die
// Regel fuer `ref` erkennt Ziele mit diesen Mustern und bildet die Nummer
// am Ort des Ziels neu.
#let figur-nummer = n => context kapitelweise(n)
#let gleichungs-nummer = n => context kapitelweise(n, klammern: true)

// ═══ Mikrotypografie ═══════════════════════════════════════════════════════
//
// Im deutschen Satz steht zwischen den Gliedern einer Abkuerzung, zwischen
// Zahl und Einheit und hinter dem Paragrafenzeichen ein schmales geschuetztes
// Leerzeichen (U+202F). Es haelt "z. B." zusammen, damit die beiden Teile
// nicht auf zwei Zeilen fallen, und ist schmaler als ein Wortzwischenraum.
// Cambria enthaelt das Zeichen.
#let schmalraum = "\u{202F}"

/// Setzt eine mehrgliedrige Abkuerzung neu: "z.B." und "z. B." werden beide
/// zu "z. B." mit schmalem geschuetztem Leerzeichen.
#let mit-schmalraum(t) = {
  let teile = t.replace(regex("[\s\u{00A0}\u{202F}]+"), "").split(".")
  teile.filter(x => x != "").map(x => x + ".").join(schmalraum)
}

/// Ersetzt `it` durch `ersatz`, aber nur im Fliesztext: Quelltext (`raw`)
/// und Formeln stehen in eigener Schrift und bleiben, wie sie sind - dort
/// ist " - " ein Minus und "50%" eine Breitenangabe. Mit `nur-de` greift
/// die Regel nur in deutschem Text; im Englischen gelten andere Gewohnheiten
/// (Gedankenstrich, Prozentzeichen ohne Zwischenraum).
#let im-fliesztext(it, ersatz, nur-de: true) = context {
  let schrift = lower(repr(text.font))
  let fliesztext = schrift.contains(lower(body-font)) and not schrift.contains("math")
  if fliesztext and (not nur-de or text.lang == "de") { ersatz } else { it }
}

// Verschachtelungstiefe von `emph`. Typst schaltet in `emph` den Schnitt
// nur um und meldet ihn in `text.style` nicht; die Einheitenregel braucht
// die Tiefe, um Einheiten auch in hervorgehobenem Text aufrecht zu setzen.
#let kursiv-tiefe = state("isem-kursiv", 0)

/// Name einer zitierten Person in Kapitaelchen.
///
///     #autor[Albers] beschreibt das Modell der SGE.
///
/// Cambria bringt echte Kapitaelchen mit (OpenType `smcp`); die Vorlage
/// nutzt sie dort, wo Word in der Referenz Versalien setzt.
/// Quellenangabe innerhalb einer Fusznote.
///
/// Der Zitierstil ist ein Notenstil: ein gewoehnliches Zitat erzeugt selbst
/// eine Fusznote und wuerde in einer Fusznote eine zweite verschachteln.
/// Die Prosaform vermeidet das, setzt das Jahr aber in Klammern - im
/// Flieszttext steht es dagegen mit Komma abgetrennt. Autor und Jahr
/// einzeln abgerufen ergeben genau die Form des Flieszttextes.
#let quelle(schluessel) = [#cite(schluessel, form: "author"), #cite(schluessel, form: "year")]

/// Wahr, solange gerade ein Verzeichnis (Abbildungen, Tabellen) gesetzt wird.
/// Die Verzeichnisse setzen die Beschriftungen erneut - ein Zitat in einer
/// Beschriftung wuerde dort ein zweites Mal ausgeloest und erzeugte eine
/// Fusznote im Verzeichnis.
#let im-verzeichnis = state("isem-im-verzeichnis", false)

/// Quellenangabe fuer eine Abbildung oder Tabelle, innerhalb der
/// Beschriftung:
///
///     caption: [Systemmodell nach #autor[Weilkiens].#bildquelle(<weilkiens2014>)]
///
/// Auf der Seite der Abbildung entsteht daraus die gewohnte Fusznote des
/// Zitierstils - die Quelle steht also dort, wo die Abbildung steht. Im
/// Abbildungsverzeichnis hinten wird sie unterdrueckt: dort gehoeren keine
/// Quellen und keine Fusznoten hin.
#let bildquelle(schluessel) = context if not im-verzeichnis.get() {
  cite(schluessel)
}

// Kapitaelchen leicht gesperrt (0,05 em), aus demselben Grund wie die
// Versalakronyme.
#let autor(name) = text(tracking: 0.05em, smallcaps(name))

// ═══ Kopfzeile ═════════════════════════════════════════════════════════════

/// Wahr, wenn die laufende Seite eine rechte (ungerade) Seite ist. Auch die
/// Onlinefassung wird doppelseitig gesetzt - die Referenz ist es ebenfalls.
#let page-is-odd() = calc.odd(here().page())

#let kopf-linie() = line(length: 100%, stroke: 0.45pt + schwarz)

/// Beginnt auf dieser Seite ein Kapitel? Dann bleibt der Seitenkopf leer.
#let oeffnet-kapitel() = {
  let cur = here().page()
  query(<isem-kapitelanfang>).any(m => m.location().page() == cur)
}

/// Beginnt auf dieser Seite ein Vorspann- oder Nachspannteil? Dann steht
/// im Kopf nur die Seitenzahl - so wie in der Referenz bei Kurzfassung,
/// Anhang, Literaturverzeichnis und den Verzeichnissen.
#let oeffnet-abschnitt() = {
  let cur = here().page()
  query(<isem-abschnittsanfang>).any(m => m.location().page() == cur)
}

/// Kopfzeile des Hauptteils.
///
/// Im Druck gespiegelt wie im Buch:
///   linke Seite:   Seitenzahl auszen, Kapitelnummer und -titel innen
///   rechte Seite:  Abschnittsnummer und -titel innen, Seitenzahl auszen
///
/// Am Bildschirm wird gescrollt, nicht geblaettert - dort steht auf jeder
/// Seite dasselbe: links das Kapitel (oberste Ebene), rechts die Seitenzahl.
#let laufender-kopf() = context {
  if oeffnet-kapitel() { return [] }
  if page.numbering == none { return [] }

  // Online verhaelt sich jede Seite wie eine rechte Seite.
  let odd = if ist-druck { page-is-odd() } else { true }
  if oeffnet-abschnitt() {
    let zahl = counter(page).display()
    return block(width: 100%, {
      set text(size: 8pt, number-width: "tabular")
      set block(spacing: 0pt)
      set par(spacing: 0pt)
      if odd { align(right, zahl) } else { align(left, zahl) }
      v(0.42mm, weak: false)
      kopf-linie()
    })
  }
  // Druck: links das Kapitel, rechts der Abschnitt. Online: immer das
  // Kapitel.
  let ebenen = if ist-druck and odd {
    heading.where(level: 1).or(heading.where(level: 2))
  } else {
    heading.where(level: 1)
  }
  // Beginnt auf der Seite ein neuer Abschnitt, nennt der Kopf ihn - so
  // haelt es der Buchsatz (LaTeX: \rightmark). Sonst gilt der zuletzt
  // begonnene. Der Kopf steht oberhalb des Textes; eine Abfrage nur nach
  // `before(here())` saehe den neuen Abschnitt erst auf der Folgeseite.
  let seite = here().page()
  let auf-seite = query(ebenen).filter(u => u.location().page() == seite)
  let vorher = query(ebenen.before(here()))
  let u = if auf-seite.len() > 0 {
    auf-seite.first()
  } else if vorher.len() > 0 {
    vorher.last()
  } else { none }
  let titel = if u == none {
    []
  } else {
    let nummer = if u.numbering != none {
      numbering(u.numbering, ..counter(heading).at(u.location())) + h(0.7em)
    } else { [] }
    [#nummer#u.body]
  }
  let zahl = counter(page).display()

  block(width: 100%, {
    set text(size: 8pt, number-width: "tabular")
    set block(spacing: 0pt)
    set par(spacing: 0pt, leading: leading-em)
    if odd {
      grid(columns: (1fr, auto), column-gutter: 1em, titel, zahl)
    } else {
      grid(columns: (auto, 1fr), column-gutter: 1em, zahl, align(right, titel))
    }
    v(0.42mm, weak: false)
    kopf-linie()
  })
}

/// Kopfzeile der Titelei und der Verzeichnisse: nur die Seitenzahl -
/// im Druck auszen, am Bildschirm immer rechts.
#let titelei-kopf() = context {
  if page.numbering == none { return [] }
  let zahl = counter(page).display()
  let rechts = if ist-druck { page-is-odd() } else { true }
  block(width: 100%, {
    set text(size: 8pt, number-width: "tabular")
    set block(spacing: 0pt)
    set par(spacing: 0pt)
    if rechts { align(right, zahl) } else { align(left, zahl) }
    v(0.42mm, weak: false)
    kopf-linie()
  })
}

// ═══ Tabellen ══════════════════════════════════════════════════════════════
//
// Die Standardtabelle folgt den Regeln von booktabs, wie sie M. Pueschels
// "Small Guide to Making Nice Tables" zusammenfasst: keine senkrechten
// Linien, keine Kaesten, keine Doppellinien, nur drei waagerechte - ueber
// dem Kopf, unter dem Kopf und unter der letzten Zeile, die aeuszeren
// kraeftiger als die mittlere. Genug Luft um die Linien, kein Leerraum an
// den Auszenkanten. Die erste Zeile gilt als Kopfzeile.
//
// Wer eigene Linien angibt (`stroke: ...`), bekommt genau diese und sonst
// nichts - die Regeln unten greifen nur bei der Standardtabelle.
#let tabellen-linie-stark = 0.8pt
#let tabellen-linie-fein = 0.5pt
/// Linien der Standardtabelle. Die Funktion zeichnet nur die Linie unter
/// dem Kopf; die obere und die untere setzt die show-Regel in `configure`,
/// weil Typst der Funktion nicht verraet, welche Zeile die letzte ist.
/// Die Regel erkennt die Standardtabelle an genau dieser Funktion.
#let tabellen-linien = (x, y) => (top: if y == 1 { tabellen-linie-fein + schwarz })
// Tabellenzeilen sind eine Rasterzeile hoch: der Zeilenkasten plus je
// eine halbe Phase oben und unten. Mehrzeilige Zellen laufen im
// Zeilenschritt des Flieszttextes weiter.
#let tabellen-innenabstand = (x: 5pt, y: raster-phase / 2)
// Abstand zwischen den Spalten der Standardtabelle.
#let tabellen-spaltenabstand = 1em

// ═══ Grundeinrichtung ══════════════════════════════════════════════════════

#let configure(meta, body) = {
  // PDF-Metadaten. Titel, Name und Schlagworte kommen aus inhalt/angaben.typ -
  // sie stehen damit auszerhalb der Vorlage und ueberleben jede Aktualisierung
  // des template-Ordners.
  set document(
    title: meta.title,
    author: meta.name,
    keywords: meta.at("keywords", default: ()),
  )

  set text(
    font: body-font,
    size: 10pt,
    fill: schwarz,
    top-edge: text-top-edge,
    bottom-edge: text-bottom-edge,
    // Proportionalziffern im Flieszttext: Cambria setzt von Haus aus
    // Tabellenziffern, deren gleiche Breite bei "1111" Luecken reiszt.
    // Wo Ziffern untereinander stehen - Tabellen, Verzeichnisse,
    // Kolumnentitel -, schalten die Regeln dort auf "tabular" zurueck.
    // Mediaevalziffern bleiben aus: sie passen nicht zu den Versalziffern
    // der Formeln und Einheiten.
    number-width: "proportional",
  )
  set par(
    justify: true,
    leading: leading-em,
    // Zwischen zwei Absaetzen steht nur die Rasterphase: die Grundlinien
    // ruecken damit um genau einen Zeilenschritt weiter.
    spacing: raster-phase,
    first-line-indent: (amount: absatz-einzug, all: false),
    // Grenzen des Blocksatzes. Wortzwischenraeume duerfen nur maszvoll
    // schrumpfen und wachsen; den Rest gleicht eine kaum sichtbare
    // Aenderung der Laufweite aus. Das verteilt den Ausgleich auf mehr
    // Stellen und vermeidet Loecher in kurzen Zeilen. Braucht Typst 0.14.
    justification-limits: (
      spacing: (min: 85%, max: 125%),
      tracking: (min: -0.01em, max: 0.015em),
    ),
  )
  // Alle Linien und Flaechen erben die Prozessfarbe. Ohne das setzte Typst
  // sie als DeviceGray, und die Trennung ueber das ICC-Profil machte daraus
  // vierfarbiges Schwarz - im Buch ein Fehler. Wer im Text nur eine Staerke
  // angibt (`stroke: 0.5pt`), bekommt die Farbe von hier.
  // Nur dort, wo Typst ohnehin eine schwarze Linie zeichnet, wird die
  // Prozessfarbe gesetzt - sonst entstuenden Rahmen, wo keine sein sollen.
  // Alles andere (`rect`, `grid`, eigene Striche) braucht die Farbe
  // ausdruecklich: `stroke: 0.5pt + schwarz`. tools/pruefen.py meldet, wo
  // sie fehlt.
  set line(stroke: 1pt + schwarz)
  // Tabellen: siehe "Tabellen" oben. Eigene Linien brauchen die Farbe
  // ausdruecklich (`stroke: 0.5pt + schwarz`).
  set table(stroke: tabellen-linien, inset: tabellen-innenabstand)
  // In Tabellen stehen Zahlen untereinander - dort gleich breite Ziffern.
  show table: set text(number-width: "tabular")
  // Standardtabelle: Linien und Abstaende nach booktabs. Erkannt wird sie
  // an der Linienfunktion `tabellen-linien`; was eine Tabelle selbst
  // angibt (Innenabstand, Ausrichtung), hat Vorrang vor diesen Regeln.
  //
  // Unter der Kopfzeile und ueber der ersten Datenzeile steht je eine
  // halbe Rasterzeile mehr; zusammen ist das eine volle, die Datenzeilen
  // bleiben also im Raster. Ohne die Zugabe stiessen die Unterlaengen des
  // Kopfes an die Linie. Seitlich steht der Spaltenabstand nur zwischen
  // den Spalten, nicht an den Auszenkanten - die Linien enden buendig mit
  // dem Text. Ohne eigene Ausrichtung stehen die Zellen linksbuendig ("im
  // Zweifel links"); sonst erbten sie die Mitte der umgebenden `figure`.
  // Zahlen gehoeren rechtsbuendig - das legt die Tabelle selbst fest, etwa
  // mit `align: (left, right, right)`.
  show table.where(stroke: tabellen-linien): set table(
    align: left,
    inset: (x, y) => (
      left: if x == 0 { 0pt } else { tabellen-spaltenabstand },
      right: 0pt,
      top: raster-phase / 2 + if y == 1 { raster / 2 } else { 0pt },
      bottom: raster-phase / 2 + if y == 0 { raster / 2 } else { 0pt },
    ),
  )
  // Die obere und die untere Linie zeichnet ein Rahmen um die Tabelle,
  // um 2 bzw. 3 pt nach auszen versetzt, in die freie Rasterzeile ueber
  // und unter der Tabelle. Das gibt ihnen Luft, ohne die Hoehe zu aendern.
  // Die Tabelle selbst bleibt unangetastet - fuer PDF/UA darf keine
  // zweite Tabelle in ihr entstehen.
  show table.where(stroke: tabellen-linien): it => layout(groesze => {
    let breite = measure(it, width: groesze.width).width
    let linie = line(length: breite, stroke: tabellen-linie-stark + schwarz)
    block(width: breite, {
      it
      place(top + left, dy: -2pt, linie)
      place(bottom + left, dy: 3pt, linie)
    })
  })

  // Hervorhebungen zaehlen ihre Tiefe mit (siehe `kursiv-tiefe`).
  show emph: it => {
    kursiv-tiefe.update(n => n + 1)
    it
    kursiv-tiefe.update(n => n - 1)
  }

  // ── Zwischenraeume nach DIN 5008 ────────────────────────────────────────
  // Die folgenden Regeln setzen die Zwischenraum- und Strichregeln der
  // DIN 5008 (Abschnitte 6 bis 12) um, soweit sie sich am Text erkennen
  // lassen. Was sich nicht sicher erkennen laesst, meldet
  // tools/din_pruefen.py; docs/ANLEITUNG.md beschreibt beides.
  //
  // Bewusst abweichend von der Norm, die fuer die Textverarbeitung
  // geschrieben ist: Wo sie ein geschuetztes Leerzeichen verlangt, steht
  // zwischen Zahl und Einheit, in Abkuerzungen und in gegliederten Zahlen
  // ein schmales geschuetztes Leerzeichen - wie im Buchsatz ueblich.
  // Geschuetzt ist es so wie das der Norm.
  //
  // Ueberschneiden sich die Treffer mehrerer Regeln, wendet Typst die an,
  // deren Treffer weiter links beginnt; bei gleichem Anfang gewinnt die
  // spaeter stehende. Was eine Regel ausgibt, bearbeiten die uebrigen
  // weiter. Daher die Reihenfolge unten, und daher beginnen die
  // Zahlenregeln mit der ganzen (gegliederten) Zahl.

  // Rechen- und Vergleichszeichen mit Zwischenraum (DIN 5008, 10.1 bis
  // 10.6 und 10.9): "3 + 6 = 9", "25 × 35 cm", "Maszstab 1 : 100",
  // "< 10 000". Beide Zwischenraeume werden geschuetzt, damit kein Zeichen
  // allein am Zeilenanfang oder -ende steht. Formeln in `$...$` sind davon
  // nicht betroffen.
  show regex("[ \u{00A0}][+−×⋅·=≠≈≤≥<>:][ \u{00A0}]"): it => {
    let z = it.text.clusters()
    im-fliesztext(it, "\u{00A0}" + z.at(1) + "\u{00A0}", nur-de: false)
  }

  // Auslassungspunkte (6.4) stehen hinter einem geschuetzten Leerzeichen,
  // damit sie nicht allein am Zeilenanfang stehen: "Der Horcher an der
  // Wand …", "Forschung […] erfordern".
  show regex("[ \u{00A0}](?:…|\[…\])"): it => (
    im-fliesztext(it, "\u{00A0}" + it.text.clusters().slice(1).join(), nur-de: false)
  )

  // Mehrgliedrige Abkuerzungen (6.5, 7.2). Die laengste Form steht zuerst,
  // damit "i. d. R." nicht als "d. h." missverstanden wird.
  show regex(
    "\b(?:i\.\s?d\.\s?R|u\.\s?s\.\s?w|d\.\s?h|z\.\s?B|z\.\s?T"
      + "|u\.\s?a|u\.\s?U|u\.\s?Ä|o\.\s?Ä|v\.\s?a|s\.\s?o|s\.\s?u"
      + "|n\.\s?Chr|v\.\s?Chr|i\.\s?A|m\.\s?E)\.",
  ): it => mit-schmalraum(it.text)

  // Einzelne Abkuerzung vor einer Zahl: "S. 12", "Abb. 2.1", "Bd. II",
  // "Anh. A" (7.2). Zahl und Abkuerzung bilden eine Einheit wie Zahl und
  // Einheit und stehen darum mit Schmalraum. Die Zahl (oder roemische
  // Ziffer, oder der Anhangbuchstabe) gehoert zum Muster, weil Typsts regex
  // keinen Blick nach vorn kennt; sie wird unveraendert wieder ausgegeben.
  show regex(
    "\b(?:S|Nr|Bd|Abb|Tab|Kap|Gl|Anh|Abs|Art|Aufl|Fn|Anm|Jh)\.[ \u{00A0}]"
      + "(?:[0-9]|[IVXLC]+\b|[A-Z]\b)",
  ): it => it.text.replace(regex("[ \u{00A0}]"), schmalraum)
  // "19. Jh." - die Zahl steht hier vor der Abkuerzung.
  show regex("[0-9]\.[ \u{00A0}]Jh\."): it => (
    it.text.replace(regex("[ \u{00A0}]"), schmalraum)
  )

  // Einzelne Abkuerzung vor einem Wort: "vgl. Abschnitt", "Prof. Dr.",
  // "ca. 15 %". Hier steht ein voller, aber geschuetzter Wortzwischenraum -
  // ein Schmalraum liesze "Prof.Dr." zusammenkleben. Der geschuetzte
  // Zwischenraum dehnt sich im Blocksatz wie jeder andere. Abkuerzungen wie
  // "ggf.", "evtl." oder "z. Zt." duerfen am Zeilenende stehen und bleiben
  // darum ungeschuetzt.
  show regex("\b(?:vgl|Vgl|ca|Prof|Dipl|Dr|Hrsg)\.[ \u{00A0}]"): it => (
    it.text.trim() + "\u{00A0}"
  )
  // "St." und "Hl." vor einem Namen: "St. Pauli", "Hl. Geist" (7.2). Nur
  // vor einem Groszbuchstaben - "3 St." (Stueck) bleibt, wie es ist.
  show regex("\b(?:St|Hl)\.[ \u{00A0}][A-ZÄÖÜ]"): it => (
    it.text.replace(regex("[ \u{00A0}]"), "\u{00A0}")
  )

  // Gegliederte Zahlen (11.2): "12 300", "1 250 000". Der Zwischenraum
  // zwischen den Dreiergruppen wird schmal und geschuetzt, damit die Zahl
  // nicht auf zwei Zeilen faellt. Als gegliedert gilt eine Zahl ab fuenf
  // Stellen - vierstellige Zahlen gliedert die Norm nicht, "Tabelle 3 100
  // Proben" bleibt darum unberuehrt.
  let zahl = "(?:[0-9]{1,3}(?:[ \u{00A0}\u{202F}][0-9]{3})+|[0-9])"
  show regex(
    "\b(?:[0-9]{2,3}(?:[ \u{00A0}\u{202F}][0-9]{3})+"
      + "|[0-9](?:[ \u{00A0}\u{202F}][0-9]{3}){2,})\b",
  ): it => im-fliesztext(it, it.text.replace(regex("[ \u{00A0}]"), schmalraum), nur-de: false)

  // Prozent und Promille (10.7): "15 %", "2 ‰". Steht das Zeichen im
  // deutschen Text ohne Zwischenraum an der Zahl, wird der Schmalraum
  // eingefuegt - im Englischen ist "15%" ueblich und bleibt.
  show regex(zahl + "[ \u{00A0}\u{202F}]?[%‰]"): it => {
    let t = it.text.replace(regex("[ \u{00A0}]"), schmalraum)
    if t.ends-with(regex("[0-9][%‰]")) {
      im-fliesztext(it, t.replace(
        regex("([0-9])([%‰])$"),
        m => m.captures.at(0) + schmalraum + m.captures.at(1),
      ))
    } else { t }
  }

  // ── Einheiten nach DIN 1301 ─────────────────────────────────────────────
  // Einheitenzeichen stehen nach dem Zahlenwert mit Abstand (DIN 1301-1,
  // 9.2; DIN 5008, 12.2) - hier ein schmales geschuetztes Leerzeichen -,
  // und sie stehen aufrecht, auch in kursivem Text. Erkannt werden die
  // Zeichen der Tabellen 1 bis 4 der DIN 1301-1 mit den gebraeuchlichen
  // Vorsaetzen aus Tabelle 5 (T bis f) und die einheitenaehnlichen Zeichen
  // aus Beiblatt 1 (dB, Np, bit, phon, sone). Bewusst nicht erkannt werden
  // Zeichen, die auch Woerter oder Gliederungsbuchstaben sein koennen:
  // "a" (Jahr, Ar), "d" (Tag), "b" (Barn), "u" - und die Einheiten C, F,
  // S, T, H und B, wenn sie ohne Vorsatz stehen ("Teil 2 C"). Mit Vorsatz
  // ("4,7 µF", "3 dB") werden sie erkannt.

  // Grad, Minute und Sekunde fuer Winkel stehen ohne Zwischenraum an der
  // Zahl (DIN 1301-1, 9.2; DIN 5008, 12.3): "90 °" wird "90°". Grad Celsius
  // und das Euro-Zeichen stehen mit Schmalraum: "20 °C", "12 €".
  show regex(zahl + "[ \u{00A0}](?:°C|°F|°|′|″|€)"): it => {
    let z = it.text.replace(regex("[ \u{00A0}]"), schmalraum)
    if z.ends-with(regex("[°′″]")) and not z.ends-with(regex("°[CF]")) {
      z.replace(regex(schmalraum + "([°′″])$"), m => m.captures.at(0))
    } else { z }
  }

  // Einheiten, die einen Vorsatz tragen koennen, und solche, die (auch)
  // allein erkannt werden. Mehrbuchstabige Zeichen stehen vorn, damit "Pa"
  // nicht als "P" und "a" gelesen wird.
  let vorsatz = "[TGMkhdcmµμnpf]"
  let mit-vorsatz = (
    "(?:mol|cd|Hz|Pa|Wb|lm|lx|Bq|Gy|Sv|kat|bar|eV|rad|sr|var|tex|bit"
      + "|m|g|s|A|K|N|J|W|V|C|F|S|T|H|Ω|Ω|l|L|t|B)"
  )
  let allein = (
    "(?:EUR|USD|CHF|GBP|JPY|dpi|min|ha|mmHg|dpt|Np|phon|sone"
      + "|mol|cd|Hz|Pa|Wb|lm|lx|Bq|Gy|Sv|kat|bar|eV|rad|sr|var|tex|bit"
      + "|Ω|Ω|m|g|s|h|t|l|L|A|K|N|J|W|V)"
  )
  let hoch = "(?:[²³]|⁻[¹²³])"

  // Ein Produkt von Einheiten steht mit Malpunkt oder Zwischenraum
  // ("N·m", "N m"; DIN 1301-1, 9.3). DIN 1301-1 (9.4) liesze auch die
  // enge Schreibung zu ("Nm", "kWh"); die Vorlage trennt jedes Produkt
  // trotzdem mit einem Schmalraum, damit es sich wie ein Produkt liest:
  // "Nm" wird "N m", "kWh" wird "kW h", "VA" wird "V A".
  //
  // Eng geschrieben erkannt werden Produkte aus zwei Einheiten, deren erste
  // nach einer Person benannt ist (N, W, V, A, J, Pa, Ω ...) und deren
  // zweite m (mit Vorsatz), s oder h ist, dazu "VA" und "kgm". Laengere
  // Ketten wie "Nms" sind mehrdeutig (N·ms oder N·m·s?) und bleiben, wie
  // sie sind, ebenso Woerter wie "St" oder "sm" (Seemeile), "Km" und "Kg"
  // (falsch geschriebene Einheiten, die das Pruefskript meldet) und "Nm³"
  // (Normkubikmeter).
  let faktor-eins = (
    "(?:" + vorsatz + "?(?:Hz|Pa|Wb|Bq|Gy|Sv|N|J|W|V|A|Ω|Ω)|" + vorsatz + "(?:C|F|S|T|H))"
  )
  let produkt = "(?:" + faktor-eins + "(?:" + vorsatz + "?m|s|h)|" + vorsatz + "?VA|kgm)"
  let produkt-trennen(t) = t.replace(regex("\b" + produkt + "\b" + hoch + "?"), m => {
    if m.text.match(regex("^" + vorsatz + "?Nm[²³]$")) != none { m.text } else {
      let teile = m.text.match(regex("^(" + faktor-eins + "|" + vorsatz + "?V|kg)(.*)$"))
      teile.captures.at(0) + schmalraum + teile.captures.at(1)
    }
  })

  // Hochgestellte Exponenten stehen hinter der Wortgrenze, weil "²" kein
  // Buchstabe ist: "m²", "s⁻¹".
  let einheit = (
    "(?:" + produkt + "|" + vorsatz + mit-vorsatz + "|" + allein + ")\b" + hoch + "?"
  )
  // Produkte stehen mit Malpunkt oder Zwischenraum ("N·m", "N m",
  // DIN 1301-1, 9.3), Quotienten mit Schraegstrich ("km/h", 9.5).
  let mal = "(?:[ \u{00A0}\u{202F}]?[·⋅][ \u{00A0}\u{202F}]?|[ \u{00A0}\u{202F}]|/)"

  /// Setzt eine Einheit aufrecht, auch in kursivem Text (DIN 1301-1, 9.2).
  /// `emph` schaltet den Schriftschnitt nur um; ob der Text gerade kursiv
  /// steht, ergibt sich darum aus dem eingestellten Schnitt und der
  /// Verschachtelungstiefe von `emph` zusammen.
  let aufrecht(e) = context {
    let gesetzt = text.style != "normal"
    let hervorgehoben = calc.odd(kursiv-tiefe.get())
    if gesetzt == hervorgehoben { e } else if gesetzt { text(style: "normal", e) } else { emph(e) }
  }

  // Quelltext und Formeln bleiben unberuehrt - in `raw` braucht jedes
  // Zeichen seine feste Breite.
  show regex(zahl + "[ \u{00A0}]" + einheit + "(?:" + mal + einheit + ")*"): it => {
    let m = it.text.match(regex("^(" + zahl + ")[ \u{00A0}](.*)$"))
    let wert = m.captures.at(0).replace(regex("[ \u{00A0}]"), schmalraum)
    let zeichen = produkt-trennen(m.captures.at(1).replace(regex("[ \u{00A0}]"), schmalraum))
    im-fliesztext(it, [#wert#schmalraum#aufrecht(zeichen)], nur-de: false)
  }
  // Eindeutige Produkte auch ohne Zahl davor, etwa im Tabellenkopf
  // ("Drehmoment in Nm", "Energie in kWh"). Ohne Zahl nur diese, weil
  // "Ah" oder "As" sonst auch als Wort getroffen wuerden.
  show regex(
    "\b(?:" + vorsatz + "?N(?:m|mm|cm)|" + vorsatz + "?Wh|[kMG]VA|[mk]Ah|mPas)\b" + hoch + "?",
  ): it => im-fliesztext(it, produkt-trennen(it.text), nur-de: false)

  // Versalakronyme ab drei Buchstaben ("ISEM", "MBSE", "PDF/UA") stehen
  // leicht gesperrt. Versalien sind fuer das Zusammenspiel mit Gemeinen
  // gezeichnet und stehen untereinander zu eng; 0,05 em gleicht das aus,
  // ohne dass die Sperrung auffaellt. Ausgenommen ist, was schon eine
  // eigene Laufweite hat (der Schmutztitel sperrt weiter), und Text in
  // anderer Schrift - Quelltext in `raw` behaelt seine festen Breiten.
  show regex("\b[A-ZÄÖÜ]{3,}\b"): it => context {
    let schrift = lower(repr(text.font))
    if text.tracking == 0pt and schrift.contains(lower(body-font)) and not schrift.contains("math") {
      text(tracking: 0.05em, it)
    } else { it }
  }

  // Waehrung vor dem Betrag: "EUR 270,00", "€ 12" (6.6). Steht hinter der
  // Akronymregel, damit sie bei gleichem Anfang gewinnt; "EUR" wird danach
  // trotzdem gesperrt.
  show regex("(?:\b(?:EUR|USD|CHF|GBP|JPY)|€)[ \u{00A0}]" + zahl): it => (
    im-fliesztext(it, it.text.replace(regex("[ \u{00A0}]"), schmalraum), nur-de: false)
  )

  // Paragrafenzeichen (9.1): "§ 25", "§§ 13 – 23".
  show regex("§§?[ \u{00A0}]"): it => it.text.trim() + schmalraum

  // Datum (7.2, 11.4.2): "1. Mai 2019", "3. Aug. 2019", "im Mai 2019".
  // Tag und Monat stehen mit Schmalraum, Monat und Jahr mit geschuetztem
  // Wortzwischenraum - kein Teil soll allein in die naechste Zeile.
  let monat = (
    "(?:(?:Januar|Februar|März|April|Mai|Juni|Juli|August|September"
      + "|Oktober|November|Dezember)\b"
      + "|(?:Jan|Feb|Febr|Mär|Apr|Jun|Jul|Aug|Sep|Sept|Okt|Nov|Dez)\.)"
  )
  show regex(
    "(?:\b[0-9]{1,2}\.[ \u{00A0}]" + monat + "(?:[ \u{00A0}][0-9]{4}\b)?)"
      + "|(?:\b" + monat + "[ \u{00A0}][0-9]{4}\b)",
  ): it => (
    it
      .text
      .replace(regex("^([0-9]{1,2}\.)[ \u{00A0}]"), m => m.captures.at(0) + schmalraum)
      .replace(regex("[ \u{00A0}]([0-9]{4})$"), m => "\u{00A0}" + m.captures.at(0))
  )

  // Bereiche zwischen Zahlen (9.3): "S. 12--14", "S. 12 - 14" und
  // "1990--2000" werden "S. 12 – 14" und "1990 – 2000", der Strich auf
  // beiden Seiten geschuetzt. Das gilt auch in Fusznoten und im
  // Literaturverzeichnis, falls ein Zitierstil Seitenbereiche eng setzt
  // ("45–67"; der ISEM-Zitationsstil setzt sie schon nach DIN 5008).
  // Ein Bindestrich ohne Zwischenraum zaehlt nur nach "S." als
  // Bis-Strich - "Abb. 2-4" kann eine Nummer sein, "ISO 9001-2" und eine
  // ISBN bleiben ohnehin, wie sie sind. Die Abkuerzung gehoert zum Muster,
  // damit diese Regel bei gleichem Anfang gegen die Abkuerzungsregel gewinnt.
  let bereich-zahl = "[0-9]+(?:,[0-9]+)?"
  let abk-vor-zahl = "\b(?:S|Nr|Bd|Abb|Tab|Kap|Gl|Anh|Abs|Art|Fn|Anm)\.[ \u{00A0}\u{202F}]"
  show regex(
    abk-vor-zahl + bereich-zahl + "(?:[ \u{00A0}]?–[ \u{00A0}]?|[ \u{00A0}]-[ \u{00A0}])" + bereich-zahl
      + "|\bS\.[ \u{00A0}\u{202F}]" + bereich-zahl + "-" + bereich-zahl
      + "|\b" + bereich-zahl + "(?:[ \u{00A0}][-–][ \u{00A0}]|–)" + bereich-zahl,
  ): it => {
    let t = it.text.replace(regex("\.[ \u{00A0}]"), "." + schmalraum)
    let t = t.replace(regex("[ \u{00A0}]?[-–][ \u{00A0}]?"), "\u{00A0}–\u{00A0}")
    im-fliesztext(it, t)
  }

  // Gedankenstrich, Bis-Strich, Streckenstrich und Schraegstrich mit
  // Zwischenraum (8.2, 9.3 bis 9.6). Im deutschen Text werden der
  // Bindestrich " - " und der englische Geviertstrich " — " zum
  // Halbgeviertstrich " – ". Davor steht ein geschuetztes Leerzeichen,
  // damit der Strich nicht am Zeilenanfang steht; dahinter bleibt der
  // Zwischenraum oder Satzzeichen, wie es getippt ist ("zu Unrecht –,").
  // Folgt der Strich auf eine Zahl ("10 – 20", "§§ 13 – 23"), ist er ein
  // Bis-Strich: dann wird auch der Zwischenraum dahinter geschuetzt. Diese
  // Regel steht zuletzt, damit sie bei gleichem Anfang gewinnt.
  show regex("[0-9]?[ \u{00A0}][-–—/][ \u{00A0},;.:!?)]"): it => {
    let z = it.text.clusters()
    let ziffer = z.first().match(regex("[0-9]")) != none
    let strich = z.at(if ziffer { 2 } else { 1 })
    let zeichen = if strich == "/" { "/" } else { "–" }
    let bis = ziffer and strich in ("-", "–") and z.last() in (" ", "\u{00A0}")
    let ersatz = (
      (if ziffer { z.first() } else { "" })
        + "\u{00A0}"
        + zeichen
        + (if bis { "\u{00A0}" } else { z.last() })
    )
    im-fliesztext(it, ersatz, nur-de: strich != "/")
  }

  // Umbruchqualitaet. Typst bricht den ganzen Absatz auf einmal um; mit
  // erhoehten Kosten fuer Schusterjungen, Hurenkinder und einzelne Woerter
  // in der letzten Zeile wird der Satz ruhiger, als Word ihn liefert.
  set text(costs: (
    hyphenation: 120%, // Trennungen sparsamer setzen
    runt: 400%, // keine Restzeile mit einem einzelnen Wort
    widow: 400%, // keine Anfangszeile allein am Seitenfusz
    orphan: 400%, // keine Schluszzeile allein am Seitenkopf
  ))

  set page(
    width: seiten-breite,
    height: seiten-hoehe,
    margin: if ist-druck {
      (
        inside: inner-margin,
        outside: outer-margin,
        top: page-top-margin,
        bottom: page-bottom-margin,
      )
    } else {
      (
        left: online-margin,
        right: online-margin,
        top: page-top-margin,
        bottom: page-bottom-margin,
      )
    },
    numbering: none,
    header: laufender-kopf(),
    header-ascent: header-ascent,
    footer: none,
  )

  // ── Listen ──────────────────────────────────────────────────────────────
  // Aufzaehlungszeichen und Nummern tragen die Hausfarbe - wie die
  // Bezeichner der Abbildungen und die Fusznotenlinie.
  set list(
    indent: absatz-einzug,
    body-indent: 0.55em,
    spacing: raster-phase,
    marker: (
      text(fill: accent, sym.bullet),
      text(fill: accent, sym.dash.en),
      text(fill: accent, sym.ast.basic),
    ),
  )
  set enum(
    indent: absatz-einzug,
    body-indent: 0.55em,
    spacing: raster-phase,
    numbering: (..n) => text(fill: accent, numbering("1.", ..n.pos())),
  )
  // Eine Liste haengt an ihrem Einleitungssatz: davor kein Abstand, danach
  // eine Leerzeile. Die Leerzeile vor dem Einleitungssatz setzt
  // `vor-liste` (bei `raster`), denn der Satz selbst ist ein gewoehnlicher
  // Absatz. `listensatz` setzt dieselbe Leerzeile und bindet den Satz
  // zusaetzlich an die Liste. raster-phase haelt alles auf dem Grundlinienraster.
  show list: set block(above: raster-phase, below: raster + raster-phase)
  show enum: set block(above: raster-phase, below: raster + raster-phase)

  // ── Ueberschriften ──────────────────────────────────────────────────────
  // Ebene 1 wird von `kapitel()` gesetzt und ist hier nur verborgen
  // vorhanden; die Ebenen 2 bis 4 folgen dem Muster der Referenz.
  // Ebene 1 traegt drei Gestalten: Kapitel (18 pt, tief auf der Seite),
  // Anhangteil und Vorspannteil (beide 12 pt am Kopfsteg). Alle drei sind
  // echte Ueberschriften - fuer die Gliederung im PDF, fuer den laufenden
  // Kolumnentitel und fuer PDF/UA, das eine lueckenlose Hierarchie verlangt.
  show heading.where(level: 1): it => context {
    let nummer = if it.numbering != none {
      counter(heading).display(it.numbering)
    } else { none }
    let im-anhang = anhang-modus.get()
    let groesze = if nummer != none and not im-anhang { 18pt } else { 12pt }
    // Ueberschriften werden nicht getrennt (DIN 5008, 17.2).
    let koerper = text(font: display-font, size: groesze, weight: "bold", hyphenate: false, {
      if nummer == none {
        set par(justify: false, hanging-indent: heading-hang, first-line-indent: 0pt)
        it.body
      } else {
        nummeriert(
          nummer,
          it.body,
          tab: if groesze == 18pt { heading-tab.at("1") } else { heading-tab.at("2") },
        )
      }
    })
    if groesze == 18pt { v(kapitel-abstand-oben, weak: false) }
    // Unter dem Kapiteltitel stehen zwei Leerzeilen: eine im Block, eine als
    // Abstand `nach`. Folgt gleich eine Ueberschrift der Ebene 2, fallen
    // dieser Abstand und ihr Vorlauf zusammen (der groeszere gewinnt) - sie
    // steht dann genau eine Zeile tiefer als ein Absatz an derselben Stelle.
    let ist-kapitel = groesze == 18pt
    raster-block(
      vor: 0,
      nach: if ist-kapitel { 1 } else { 0 },
      luft: if ist-kapitel { 0pt } else { 6pt },
      sticky: true,
      auf-grundlinie(groesze, koerper),
    )
  }

  show heading.where(level: 2).or(heading.where(level: 3)).or(heading.where(level: 4)): it => {
    let stufe = calc.min(it.level, 4)
    let groesze = heading-size.at(str(stufe), default: 10pt)
    // Vorlauf und Luft nach `heading-vor` und `heading-luft`, der Rest wird
    // auf volle Zeilen aufgerundet; `sticky` haelt die Ueberschrift beim
    // folgenden Text. Getrennt wird nicht (DIN 5008, 17.2).
    raster-block(
      vor: heading-vor.at(str(stufe)),
      luft: heading-luft.at(str(stufe)),
      sticky: true,
      auf-grundlinie(groesze,
      text(font: display-font, size: groesze, weight: "bold", hyphenate: false, {
        if it.numbering != none {
          nummeriert(
            counter(heading).display(it.numbering),
            it.body,
            tab: heading-tab.at(str(stufe), default: 8mm),
          )
        } else {
          set par(justify: false, hanging-indent: heading-hang, first-line-indent: 0pt)
          it.body
        }
      })),
    )
  }

  // ── Abbildungen und Tabellen ────────────────────────────────────────────
  set figure(numbering: figur-nummer)
  // Abbildung samt Beschriftung belegt volle Rasterzeilen, damit der Text
  // darunter wieder auf dem Raster steht.
  set figure(gap: raster - raster-phase)
  // Die letzte Tabellenzeile ragt um ihren halben Zellenrand unter den
  // Zeilenkasten; das zaehlt beim Aufrunden nicht mit.
  show figure: it => raster-block(vor: 1, nach: 1, it,
    luft: if it.kind == table { -raster-phase / 2 } else { 0pt })
  show figure.where(kind: table): set figure.caption(position: top)
  // Ueber einer Tabelle belegt die Beschriftung volle Rasterzeilen, danach
  // bleibt eine Zeile frei; die halbe Phase gleicht den Zellenrand aus, so
  // dass die Tabellenzeilen im Raster stehen.
  show figure.where(kind: table): set figure(gap: raster + raster-phase / 2)

  // Die Beschriftung ist kein Flieszttext: sie steht einen Grad kleiner,
  // ohne Blocksatz und mit haengendem Einzug, damit sie sich auch bei
  // mehreren Zeilen klar vom Text daneben absetzt.
  show figure.caption: it => context {
    set align(left)
    set text(size: beschriftung-groesze)
    // Zeilenschritt des Rasters, auch beim kleineren Grad.
    set par(
      justify: false,
      leading: raster - zeilenkasten * beschriftung-groesze,
      hanging-indent: 0pt,
      first-line-indent: 0pt,
    )
    let inhalt = block(width: 100%, {
      text(fill: label-color, weight: "bold", [#it.supplement #it.counter.display(it.numbering)])
      h(0.45em)
      it.body
    })
    // Oben belegt die Beschriftung volle Rasterzeilen, ihre Grundlinien
    // stehen auf denen des Flieszttextes.
    if it.position == top { auf-raster(auf-grundlinie(beschriftung-groesze, inhalt)) } else { inhalt }
  }

  // Verweise auf Abbildungen und Tabellen erscheinen am Bildschirm in
  // Petrol, im Druck schwarz (link-color) - nie fett: ein fetter Verweis
  // zieht das Auge aus dem Satz und macht die Seite fleckig. Verweise auf
  // Kapitel und Abschnitte bleiben schwarz.
  //
  // Die kapitelweise Nummer gilt am Ort des Ziels: Ein Verweis aus dem
  // Anhang auf eine Abbildung in Kapitel 2 lautet "2.1", einer aus Kapitel 2
  // in den Anhang "A.1" (siehe `figur-nummer`).
  show ref: it => {
    let el = it.element
    if el == none { return it }
    let ist-figur = el.func() == figure
    let kapitelweise-gezaehlt = it.form == "normal" and (
      (ist-figur and el.numbering == figur-nummer)
        or (el.func() == math.equation and el.numbering == gleichungs-nummer)
    )
    let verweis = if kapitelweise-gezaehlt {
      context {
        let ort = el.location()
        let zaehler = if ist-figur { counter(figure.where(kind: el.kind)) } else { counter(math.equation) }
        let nummer = kapitelweise(zaehler.at(ort).first(), ort: ort, klammern: not ist-figur)
        let zusatz = if it.supplement == auto { el.supplement }
          else if type(it.supplement) == function { (it.supplement)(el) }
          else { it.supplement }
        link(ort, if zusatz in (none, []) { nummer } else { [#zusatz~#nummer] })
      }
    } else { it }
    if ist-figur { text(fill: link-color, verweis) } else { verweis }
  }

  // ── Fusznoten ───────────────────────────────────────────────────────────
  set footnote.entry(
    // Die Trennlinie bekommt etwas Luft nach unten, sonst klebt der erste
    // Eintrag daran.
    separator: pad(bottom: 3.5pt, line(length: 2in, stroke: 0.5pt + accent)),
    clearance: 16pt,
    // Von Note zu Note derselbe Zeilenschritt wie innerhalb einer Note:
    // der Durchschuss der Notenschrift. Mit `gap: 0pt` rueckten zwei Noten
    // enger zusammen als die Zeilen einer Note - die Grenze zwischen ihnen
    // erschiene als Stauchung. Eine eigene Leerzeile braucht es nicht, der
    // haengende Einzug setzt jede Note ab.
    gap: (zeilenabstand - zeilenkasten) * 9pt,
    // Die Ziffer steht im Einzug, siehe unten.
    indent: 0pt,
  )
  // Haengender Einzug: die Ziffer steht rechtsbuendig im Einzug, der Text
  // der Note beginnt in allen Zeilen an derselben Kante. So hebt sich jede
  // Note vom Rand ab, und mehrzeilige Noten lesen sich als Block. (Die
  // Referenz setzt die Folgezeilen an den Rand.) 1,2 em fassen auch
  // dreistellige Ziffern, die bei einem Notenstil schnell erreicht sind.
  //
  // Die Ziffer selbst setzt Typst; sie traegt das Sprungziel des Verweises
  // im Text und bleibt darum unangetastet. Davor steht nur so viel
  // Leerraum, wie bis zur Kante fehlt. Der Einzug muss unmittelbar am
  // Absatz stehen - eine set-Regel erreicht den Eintrag nicht.
  // In absoluter Groesze, weil `context` den Grad des Flieszttextes sieht.
  let noten-einzug = 1.2 * 9pt // 1,2 em der Notenschrift
  //
  // Mehrere Belege in einer Note: Bricht die Note ohnehin um, ist sie also
  // laenger als eine Zeile, beginnt jeder weitere Beleg auf einer neuen Zeile, umbrochen
  // nach dem Semikolon. Die Belege lassen sich so auf einen Blick
  // auseinanderhalten; eine kurze Note bleibt dagegen geschlossen.
  // Eine Belegfolge erkennt man an ihrer Note: Typst setzt sie als Folge
  // von Verweisen ins Literaturverzeichnis ("direct-link"), getrennt durch
  // das "; " des Zitierstils. Ein Semikolon innerhalb eines Belegs (etwa
  // "S. 3; 5") bleibt stehen: Dort steht zwischen Semikolon und Leerzeichen
  // ein Abstand der Breite null, so dass die aeuszere Regel nicht greift.
  let belege-der-note(note) = {
    let b = note.body
    if not b.has("children") { return () }
    b.children.filter(c => repr(c.func()) == "direct-link")
  }
  let noten-absatz(einzug, inhalt) = par(
    justify: false,
    leading: leading-em,
    spacing: 0pt,
    first-line-indent: 0pt,
    hanging-indent: noten-einzug,
    [#h(einzug)#inhalt],
  )
  show footnote.entry: it => context {
    set text(size: 9pt)
    let ziffer = numbering(it.note.numbering, ..counter(footnote).at(it.note.location()))
    let breite = measure(text(size: 9pt, super(ziffer))).width
    let einzug = calc.max(0pt, noten-einzug - breite)
    let belege = belege-der-note(it.note)
    if belege.len() < 2 { return noten-absatz(einzug, it) }
    layout(groesze => {
      let hoehe(x) = measure(block(width: groesze.width, x)).height
      let eine-zeile = hoehe(noten-absatz(0pt, [x]))
      if hoehe(noten-absatz(einzug, it)) <= eine-zeile + 0.1pt {
        return noten-absatz(einzug, it)
      }
      let verweis = belege.first().func()
      show "; ": [;#linebreak()]
      show verweis: v => {
        show "; ": [;#h(0pt) ]
        v
      }
      noten-absatz(einzug, it)
    })
  }

  // ── Ebd. ────────────────────────────────────────────────────────────────
  // Folgt ein Beleg unmittelbar auf denselben, steht in der Note "Ebd."
  // (englisch "Ibid."), bei anderer Seitenangabe "Ebd., S. 14". Wie bei
  // position="ibid" in CSL gilt das nur, wenn die vorige Note genau diesen
  // einen Beleg enthielt. Ohne Seitenangabe nach einer mit Seitenangabe
  // steht der volle Beleg, denn "Ebd." hiesze dieselbe Seite.
  //
  // Steht der vorige Beleg auf einer anderen Seite, steht ebenfalls der
  // volle Beleg: Die erste Note einer Seite ist nie "Ebd.", denn der Leser
  // saehe den Bezug nicht. Das haengt am Umbruch, den die Note selbst
  // mitbestimmt, laeuft aber nicht im Kreis: Der volle Beleg ist laenger
  // und haelt die Note auf der neuen Seite, "Ebd." ist kuerzer und haelt
  // sie auf der alten. Beide Zustaende tragen sich selbst.
  //
  // Der Zitierstil setzt "Ebd." nur, wo der Prozessor Notennummern fuehrt
  // (first-reference-note-number: Zotero, LaTeX). Hayagriva fuehrt sie nicht
  // und bekommt den vollen Beleg, denn es hielte gleich lautende "Ebd."
  // verschiedener Werke fuer mehrdeutig und haengte jeder Jahreszahl einen
  // Buchstaben an ("2024a"; typst/hayagriva#250). Darum setzt es hier die
  // Vorlage.
  //
  // Erkennen laesst sich ein allein stehender Beleg an seiner Note: Sie
  // folgt ihm in der Dokumentreihenfolge, und ihr Inhalt ist ein einzelner
  // Verweis ins Literaturverzeichnis ("direct-link") - mehrere Belege in
  // einer Note ergeben eine Folge. Eine schon ersetzte Note traegt das
  // Label <isem-ebd>.
  let einzelbeleg(c) = {
    let noten = query(selector(footnote).after(c.location(), inclusive: false))
    if noten.len() == 0 { return false }
    let note = noten.first()
    let aus-beleg = (
      repr(note.body.func()) == "direct-link" or note.at("label", default: none) == <isem-ebd>
    )
    if not aus-beleg { return false }
    let davor = query(selector(cite).before(note.location(), inclusive: false))
    let davor = davor.filter(x => x.form == "normal")
    davor.len() > 0 and davor.last().location() == c.location()
  }
  // Die Seite zaehlt, auf der eine Note unten gedruckt steht, nicht die
  // ihres Belegs im Text: Steht ein Beleg in der letzten Zeile einer Seite
  // und passt seine Note dort nicht mehr hin, wandert die Note auf die
  // Folgeseite, der Beleg bleibt. Dafuer traegt jeder Noteneintrag eine
  // Marke mit der Stelle seiner Note.
  show footnote.entry: it => [#metadata(it.note.location())<isem-notenseite>#it]
  let notenseite(note) = {
    let marke = query(<isem-notenseite>).filter(m => m.value == note.location())
    if marke.len() > 0 { marke.first().location().page() } else { note.location().page() }
  }
  show cite: it => context {
    let ersatz = none
    if it.form == "normal" and einzelbeleg(it) {
      let davor = query(selector(cite).before(it.location(), inclusive: false))
      let davor = davor.filter(x => x.form == "normal")
      if davor.len() > 0 {
        let vor = davor.last()
        // Genau eine Note dazwischen: die des vorigen Belegs.
        let noten = query(
          selector(footnote).after(vor.location(), inclusive: false).before(it.location(), inclusive: false),
        )
        // Und dieselbe Seite: am Seitenanfang nie "Ebd.". Verglichen werden
        // die Seiten, auf denen beide Noten gedruckt stehen.
        let eigene = query(selector(footnote).after(it.location(), inclusive: false))
        let gleiche-seite = (
          noten.len() == 1 and eigene.len() > 0 and notenseite(noten.first()) == notenseite(eigene.first())
        )
        if vor.key == it.key and noten.len() == 1 and gleiche-seite and einzelbeleg(vor) {
          let wort = if text.lang == "de" { "Ebd." } else { "Ibid." }
          if it.supplement == vor.supplement { ersatz = [#wort] } else if it.supplement != none {
            ersatz = [#wort, #it.supplement]
          }
        }
      }
    }
    if ersatz == none { it } else [#footnote(ersatz)<isem-ebd>]
  }

  // ── Formeln ─────────────────────────────────────────────────────────────
  // Nummeriert wird nur, was ausdruecklich mit `numbered-equation` gesetzt
  // wird - abgesetzte Formeln ohne Nummer bleiben ohne.
  // Eine abgesetzte Gleichung bekommt oben und unten je eine Rasterzeile.
  // Ohne den Abstand nach unten klebt der Folgesatz an der Formel.
  show math.equation.where(block: true): it => raster-block(vor: 1, nach: 1, it)

  body
}

// ═══ Bausteine ═════════════════════════════════════════════════════════════

/// Seitenzahl an einer Stelle des Dokuments, in der Zaehlweise, die dort
/// gilt - roemisch in Titelei und Nachspann, arabisch im Hauptteil.
#let seitenzahl-bei(ort) = {
  let muster = ort.page-numbering()
  let n = counter(page).at(ort)
  if muster == none { str(n.first()) } else { numbering(muster, ..n) }
}

/// Seitenwechsel vor einem neuen Teil. Im Druck beginnen Kapitel und Teile
/// auf einer rechten Seite - davor entsteht, wenn noetig, eine Vakatseite.
/// Am Bildschirm wird gescrollt, nicht geblaettert: Online- und
/// Archivfassung kommen deshalb ohne Leerseiten aus, auch wenn ihre
/// Seitenzahl dadurch von der Druckfassung abweicht.
#let neue-seite() = pagebreak(weak: true, to: if ist-druck { "odd" } else { none })

/// Ueberschrift eines Vorspann- oder Nachspannteils: 12 pt fett, direkt am
/// Kopfsteg. `verzeichnet: true` nimmt den Teil ins Inhaltsverzeichnis auf -
/// so wie es die Referenz fuer Anhang, Literatur- und Verzeichnisteile tut,
/// nicht aber fuer Kurzfassung, Abstract, Vorwort und Danksagung.
///
/// `anschluss: true` setzt den Teil unter den vorigen, statt eine neue Seite
/// zu beginnen - fuer die kurzen Verzeichnisse. Davor stehen drei
/// Rasterzeilen; am Seitenanfang fallen sie weg (`weak`).
#let front-heading(title, verzeichnet: false, anschluss: false) = [
  #if anschluss { v(3 * raster + raster-phase, weak: true) } else { neue-seite() }
  #metadata("abschnittsanfang")<isem-abschnittsanfang>
  #heading(level: 1, outlined: verzeichnet, numbering: none, bookmarked: true)[#title]
]

/// Kapitelanfang: rechte Seite, kein Seitenkopf, 18 pt fett, fuenf
/// Rasterzeilen unter dem Kopfsteg.
///
///     #kapitel("Einleitung", "1", kennung: "kap-einleitung")[..]
#let kapitel(title, number: none, body, kennung: none) = [
  // Jedes Kapitel beginnt im Druck auf einer rechten Seite. `weak`
  // verhindert einen zweiten Umbruch, wenn die Seite ohnehin frisch ist.
  #neue-seite()
  #metadata("kapitelanfang")<isem-kapitelanfang>
  #counter(math.equation).update(0)
  #counter(figure.where(kind: image)).update(0)
  #counter(figure.where(kind: table)).update(0)
  #[#heading(level: 1)[#title]#if kennung != none { label(kennung) }]
  #body
]
// Alter Name, damit bestehende Dateien weiter uebersetzen.
#let chapter = kapitel

/// Punktfuehrer zwischen Eintrag und Seitenzahl in den Verzeichnissen.
///
/// Die Punkte stehen mit Abstand (`gap`), damit die Linie hell bleibt und
/// nicht als graue Kette wirkt, und immer in normaler Staerke - auch in
/// fetten Zeilen. Sie schlieszen rechtsbuendig ab; weil die Seitenzahl
/// rechts in einem Kasten fester Mindestbreite steht (`seitenzahl-kasten`),
/// enden alle Punktreihen an derselben Stelle und stehen damit in Spalten
/// untereinander - wie die Fuehrungspunkte eines Tabulators.
#let punktfuehrer() = box(width: 1fr, inset: (x: 0.4em), {
  set align(right)
  text(weight: "regular", repeat(gap: 0.4em, justify: false, [.]))
})

/// Seitenzahl im Verzeichnis: rechtsbuendig in einem Kasten, der mindestens
/// drei (fette) Tabellenziffern breit ist, oder `breite`, wenn das mehr
/// ist. Das Inhaltsverzeichnis gibt dort die breiteste roemische Zahl
/// einer Gruppe an, damit auch deren Punktreihen untereinander stehen.
#let seitenzahl-kasten(seite, breite: 0pt) = context {
  let mindest = measure(text(weight: "bold", number-width: "tabular", "000")).width
  box(width: calc.max(mindest, breite, measure(seite).width), align(right, seite))
}

/// Inhaltsverzeichnis im Zuschnitt der Referenz: Ebene 1 fett, Punktlinie,
/// Seitenzahl rechtsbuendig. Es fuehrt sich nicht selbst auf
/// (verzeichnet: false), bleibt aber als PDF-Lesezeichen erhalten.
#let contents-page(titel: "Inhaltsverzeichnis") = [
  #front-heading(titel, verzeichnet: false)
  #context {
    let eintraege = query(selector(heading)).filter(it => it.outlined and it.level <= 3)
    // Auch das Verzeichnis steht auf dem Raster: jede Zeile ein Schritt.
    // Eine leere Zeile steht nur vor einer neuen Gruppe - vor jedem
    // Kapitel, vor dem Nachspann und vor dem Anhang. Literatur- und
    // Verzeichnisteile ohne Unterpunkte bilden zusammen eine Gruppe und
    // stehen ohne Leerzeilen untereinander; erst eine Leerzeile vor jedem
    // einzelnen risse die Liste in lauter Inseln.
    set par(leading: leading-em, first-line-indent: 0pt)
    set text(number-width: "tabular")
    let einzug = (
      "1": (nummer: 0mm, text: 5mm),
      "2": (nummer: 5mm, text: 12mm),
      "3": (nummer: 12mm, text: 21mm),
    )
    let gruppe(e) = if anhang-modus.at(e.location()) {
      "anhang"
    } else if e.numbering != none {
      "kapitel"
    } else { "nachspann" }
    // Breiteste Seitenzahl je Gruppe, fett gemessen wie in Ebene 1.
    let breiten = (:)
    for e in eintraege {
      let g = gruppe(e)
      let b = measure(strong(seitenzahl-bei(e.location()))).width
      breiten.insert(g, calc.max(breiten.at(g, default: 0pt), b))
    }
    for (i, e) in eintraege.enumerate() {
      let s = einzug.at(str(e.level))
      let vorige = if i > 0 { eintraege.at(i - 1) } else { none }
      let leerzeile = e.level == 1 and (
        vorige == none
          or vorige.level > 1
          or gruppe(e) == "kapitel"
          or gruppe(e) != gruppe(vorige)
      )
      let nummer = if e.numbering != none {
        numbering(e.numbering, ..counter(heading).at(e.location()))
      } else { none }
      let seite = seitenzahl-bei(e.location())
      // Der haengende Einzug wird unmittelbar am Absatz gesetzt, nicht
      // ueber eine set-Regel: sonst greift er innerhalb von `pad` nicht,
      // und die zweite Zeile eines langen Titels rutscht unter die Nummer
      // statt unter den Titel.
      let zeile = pad(left: s.nummer, par(
        justify: false,
        leading: leading-em,
        first-line-indent: 0pt,
        hanging-indent: s.text - s.nummer,
        {
          if nummer != none {
            box(width: s.text - s.nummer, nummer)
          }
          e.body
          punktfuehrer()
          seitenzahl-kasten(seite, breite: breiten.at(gruppe(e)))
        },
      ))
      block(
        above: if leerzeile { raster + raster-phase } else { raster-phase },
        below: 0pt,
        width: 100%,
        link(e.location(), if e.level == 1 { strong(zeile) } else { zeile }),
      )
    }
  }
]

/// Abbildungs- oder Tabellenverzeichnis. `art` ist `image` oder `table`.
#let list-page(title, art, kind-name, anschluss: false) = [
  #front-heading(title, verzeichnet: true, anschluss: anschluss)
  // Solange das Verzeichnis gesetzt wird, unterdrueckt `bildquelle()` die
  // Zitate in den Beschriftungen - Quellen stehen bei der Abbildung, nicht
  // hier.
  #im-verzeichnis.update(true)
  #verzeichnis-satz(context {
    // Sicherheitsnetz fuer Beschriftungen mit rohen Zitaten oder eigenen
    // Fusznoten: beim erneuten Setzen im Verzeichnis wuerde der Notenstil
    // daraus wieder Fusznoten erzeugen. Hier werden alle unterdrueckt -
    // die Quelle steht auf der Seite der Abbildung, nicht im Verzeichnis.
    // Das Zitat selbst muss verschwinden: Blendet man nur die Fusznote
    // aus, bleiben ihr Eintrag am Seitenfusz und ihre Nummer stehen.
    show cite: it => none
    show footnote: it => none
    let eintraege = query(figure.where(kind: art)).filter(f => f.caption != none)
    if eintraege.len() == 0 [
      #emph[Noch keine Einträge.]
    ] else {
      for e in eintraege {
        let ort = e.location()
        let nummer = kapitelweise(
          counter(figure.where(kind: art)).at(ort).first(),
          ort: ort,
        )
        block(above: raster-phase, below: 0pt, width: 100%, {
          set par(justify: false, hanging-indent: 21mm, leading: raster-phase,
                  first-line-indent: 0pt)
          set text(number-width: "tabular")
          link(ort, {
            text(fill: label-color, weight: "bold")[#kind-name #nummer]
            h(0.45em)
            e.caption.body
            punktfuehrer()
            seitenzahl-kasten(seitenzahl-bei(ort))
          })
        })
      }
    }
  })
  #im-verzeichnis.update(false)
]

/// Glossar: Verzeichnis der nummerierten Definitionen.
///
/// Gebaut wie die uebrigen Verzeichnisse, nur dass die Eintraege nicht aus
/// Abbildungen stammen, sondern aus den Marken der Definitionskaesten.
#let definitionen-page(titel: "Glossar", anschluss: false) = [
  #front-heading(titel, verzeichnet: true, anschluss: anschluss)
  #verzeichnis-satz(context {
    let eintraege = query(<isem-definition>)
    if eintraege.len() == 0 [
      #emph[Noch keine Definitionen.]
    ] else {
      for e in eintraege {
        let ort = e.location()
        block(above: raster-phase, below: 0pt, width: 100%, {
          set par(justify: false, hanging-indent: 21mm, leading: raster-phase,
                  first-line-indent: 0pt)
          set text(number-width: "tabular")
          link(ort, {
            text(fill: label-color, weight: "bold")[Definition #e.value.nummer]
            h(0.45em)
            e.value.titel
            punktfuehrer()
            seitenzahl-kasten(seitenzahl-bei(ort))
          })
        })
      }
    }
  })
]

/// Abkuerzungs- oder Formelzeichenverzeichnis.
#let acronym-page(items, titel: "Abkürzungsverzeichnis", anschluss: false) = [
  #front-heading(titel, verzeichnet: true, anschluss: anschluss)
  #verzeichnis-satz(table(
    columns: (28mm, 1fr),
    inset: (x: 0pt, y: 0pt),
    row-gutter: raster-phase,
    stroke: none,
    ..items.flatten(),
  ))
]

/// Literaturverzeichnis. Der Koerper wird uebergeben, damit der
/// `bibliography()`-Aufruf in main.typ stehen bleibt - Typst loest den Pfad
/// relativ zur aufrufenden Datei auf.
/// Satz einer Literaturliste: Flattersatz im Raster des Flieszttextes, ohne
/// Abstand zwischen den Eintraegen - sie trennt der haengende Einzug von
/// 7 mm (Word: 11,7 pt Zeilenschritt und 3 pt Abstand). Autor und
/// Jahr stehen fett - im Literaturverzeichnis setzt das der Zitierstil, in
/// den Listen der eigenen Veroeffentlichungen und betreuten Arbeiten der
/// Eintrag selbst (`*Mustermann, M. (2025).*`).
///
/// Flattersatz, weil Literaturangaben aus Namen, Titeln, Nummern und
/// Adressen bestehen, die sich kaum trennen lassen. Im Blocksatz zoege ein
/// langer DOI die Zeile davor weit auseinander.
#let literatur-einzug = 7mm
#let literaturliste(body) = verzeichnis-satz({
  set par(
    justify: false,
    leading: raster-phase,
    spacing: raster-phase,
    first-line-indent: 0pt,
    hanging-indent: literatur-einzug,
  )
  body
})

#let bibliography-page(body, titel: "Literaturverzeichnis") = [
  #front-heading(titel, verzeichnet: true)
  // Typst setzt den haengenden Einzug des Zitierstils fest: jeder Eintrag
  // ist ein Block mit 1,5 em Einzug, der mit einem negativen Abstand
  // beginnt. Die Eintraege werden darum zu Absaetzen mit dem Einzug der
  // Referenz umgebaut.
  #show bibliography: it => {
    show block: b => {
      let teile = if b.body != none and b.body.has("children") { b.body.children } else { () }
      if teile.len() > 1 and teile.first().func() == h {
        block(above: b.above, below: b.below, width: 100%, par(teile.slice(1).join()))
      } else { b }
    }
    it
  }
  #literaturliste(body)
]

/// Anhangteil: wie eine Vorspann-Ueberschrift gesetzt (12 pt fett), aber
/// nummeriert und im Inhaltsverzeichnis gefuehrt - so zeigt es die Referenz.
#let anhang-teil(title, number: none, body, kennung: none) = [
  #neue-seite()
  #metadata("abschnittsanfang")<isem-abschnittsanfang>
  #counter(math.equation).update(0)
  #counter(figure.where(kind: image)).update(0)
  #counter(figure.where(kind: table)).update(0)
  #[#heading(level: 1)[#title]#if kennung != none { label(kennung) }]
  #body
]

/// Schaltet auf Anhangsatz um: ab hier werden Ebene-1-Ueberschriften wie
/// Vorspannteile gesetzt, aber weiter nummeriert.
#let anhang-beginn() = anhang-modus.update(true)

/// Freier Vorspann-/Nachspannteil ohne Verzeichniseintrag.
#let textseite(titel, body, verzeichnet: false) = [
  #front-heading(titel, verzeichnet: verzeichnet)
  #body
]

// ═══ Offene Stellen ════════════════════════════════════════════════════════

/// Markiert eine offene Stelle: rot hinterlegt und im PDF nicht zu
/// uebersehen. Vor der Abgabe listet tools/abgabe_pruefen.py alle auf.
///
///     Die Studie umfasste #todo[Anzahl] Personen.
#let todo(body) = {
  [#metadata(body) <todo>]
  highlight(fill: rgb("#fde2e2"), extent: 1pt, text(fill: rgb("#b00020"))[TODO: #body])
}

// ═══ Auszeichnungen im Text ════════════════════════════════════════════════

/// Bilddateien liegen in inhalt/abbildungen/. Ein bloszer Dateiname wird
/// dorthin aufgeloest; wer ein Bild von anderswo braucht, gibt einen
/// wurzelbezogenen Pfad an ("/inhalt/sonstwo/bild.png"). Gebaut wird immer
/// mit dem Repositorium als Wurzel (--root), siehe bauen.ps1.
#let bildpfad(pfad) = if pfad.starts-with("/") { pfad } else { inhaltspfad("/abbildungen/" + pfad) }

/// Abbildung, die sicher auf die Seite passt: skaliert auf Satzbreite und
/// begrenzt die Hoehe, falls das Bild sonst ueber den Satzspiegel liefe.
///
///     #abbildung("aufbau.png", alt: "Versuchsstand mit ...")
#let max-abbildungshoehe = page-body-height - 40mm
#let abbildung(rohpfad, hoehe: max-abbildungshoehe, alt: none) = layout(verfuegbar => {
  let pfad = bildpfad(rohpfad)
  let bild = image(pfad, width: verfuegbar.width, alt: alt)
  let gemessen = measure(bild)
  if gemessen.height > hoehe {
    image(pfad, height: hoehe, alt: alt)
  } else {
    bild
  }
})

/// Zwischentitel: eine fette Zeile, die einen Abschnitt gliedert, ohne
/// eine Ueberschrift zu sein.
///
/// Fuer Zwischenstufen, die weder ins Inhaltsverzeichnis noch in die
/// Gliederung gehoeren. Eine echte Ueberschrift waere hier falsch: sie
/// risse eine Luecke in die Ebenenfolge, und PDF/UA verlangt eine
/// lueckenlose Hierarchie ("skipped from heading level 2 to 4").
///
/// Eine Leerzeile davor, keine danach: der Zwischentitel steht unmittelbar
/// ueber dem Absatz, den er einleitet.
#let zwischentitel(body) = raster-block(vor: 1, luft: 0pt, sticky: true, {
  set par(justify: false, first-line-indent: 0pt)
  text(font: display-font, size: 10pt, weight: "bold", body)
})

/// Formel, die als Bild vorliegt - etwa aus einem zurueckgelesenen Altband.
///
/// Sie wird auf 300 dpi skaliert, mittig gestellt und belegt volle
/// Rasterzeilen. `alt` ist Pflicht, sobald die Archivfassung (PDF/UA)
/// gebaut wird.
#let formelbild(rohpfad, alt: none) = raster-block(vor: 1, luft: 0pt, context {
  let pfad = bildpfad(rohpfad)
  let bild = image(pfad, alt: alt)
  let masz = measure(bild)
  // Die Bilder liegen in 300 dpi vor; 1 Bildpunkt entspricht 72/300 pt.
  align(center, image(pfad, alt: alt, height: masz.height * 72 / 300))
})

/// Kasten fuer Definitionen: kraeftige Petrol-Linie links.
/// Zaehler der Definitionen. Sie laufen durch das ganze Buch, nicht
/// kapitelweise - so fuehrt es auch das Glossar.
#let definitionszaehler = counter("isem-definition")

/// Definitionskasten wie in der Referenz: kraeftige Petrol-Linie links,
/// keine Titelzeile. Der definierte Begriff wird im Satz selbst
/// hervorgehoben - fett in Petrol, ueberall, wo er im Kasten vorkommt.
///
///     #definitionsbox[Zielsystem][Ein *Zielsystem* ist ...]
///
/// Der Titel erscheint nicht im Kasten, aber im Glossar. Die Nummer zaehlt
/// der Kasten selbst und legt dazu eine Marke ab, aus der das Glossar
/// Nummer, Titel und Seite liest.
#let definitionsbox(titel, body) = {
  let begriff = if type(titel) == str { titel } else if titel.has("text") { titel.text } else { none }
  // Die Linie sitzt mittig auf der Blockkante; der Versatz um ihre halbe
  // Staerke laesst sie wie in der Referenz am Satzspiegelrand beginnen.
  raster-block(vor: 1, nach: 1, luft: 0pt, pad(left: 1.1pt, block(
    width: 100%,
    spacing: 0pt,
    inset: (left: 6.5pt - 1.1pt, right: 7.6pt),
    stroke: (left: 2.2pt + accent),
    {
      set par(first-line-indent: 0pt)
      show strong: set text(fill: accent)
      show: it => if begriff != none {
        show begriff: b => text(fill: accent, weight: "bold", b)
        it
      } else { it }
      definitionszaehler.step()
      context [#metadata((
        nummer: definitionszaehler.get().first(),
        titel: titel,
      )) <isem-definition>]
      body
    },
  )))
}

/// Nummerierte Gleichung, kapitelweise gezaehlt (`gleichungs-nummer`).
#let numbered-equation(body, alt: none) = math.equation(
  block: true,
  numbering: gleichungs-nummer,
  alt: alt,
  body,
)

/// Formelzeichen oder eingebettete Formel mit Textalternative.
/// Fuer PDF/UA muss jede Formel beschrieben sein - Screenreader lesen sonst
/// nichts vor.
///
///     #mathe($E$, alt: "E")
#let mathe(inhalt, alt: none) = math.equation(alt: alt, inhalt)

/// Unterschriftenzeile.
#let unterschrift(links, rechts) = block(width: 100%, above: 20pt)[
  #grid(columns: (1fr, 1fr), column-gutter: 8mm, links, rechts)
]
