// ===========================================================================
//  Zusammenbau des Innenteils.
//
//  Diese Datei gehoert zur Vorlage und wird nicht angepasst. Was in den Band
//  kommt, steht in inhalt/angaben.typ; die Kapitel- und Anhangliste steht in
//  inhalt/main.typ. Aufgerufen wird sie von dort:
//
//      #show: buch.with(diss, kapitel: (...), ...)
//
//  Die Reihenfolge der Bestandteile folgt der Referenzfassung
//  "Diss_Artur_Krause_ISEM-Vorlage.pdf", der Nachspann der Fassung
//  "Dissertation V0 - Artur_Krause" vom September 2026.
// ===========================================================================

#import "isem.typ": *
#import "tuhh.typ": deckblatt, deckblatt-rueckseite, angaben-fuer-fassung, eidesstattliche-erklaerung, pruefe, regeln
#import "impressum.typ": impressumsseite, schmutztitel
#import "bezeichner.typ": bezeichner

// Der Parameter der Buchfunktion heiszt ebenfalls `kapitel` - die
// Satzfunktion aus isem.typ bekommt darum vorab einen zweiten Namen.
#let kapitel-setzen = kapitel
#let anhang-setzen = anhang-teil

#let buch(
  diss,
  abkuerzungen: (),
  formelzeichen: (),
  literatur: none,
  kapitel: (),
  anhaenge: (),
  body,
) = {
  // `--input fassung=eingereicht` macht aus denselben Angaben die
  // Gutachterfassung.
  let diss = angaben-fuer-fassung(diss)

  // Bricht ab, wenn Bestandteile und Fassung nicht zusammenpassen.
  pruefe(diss)

  let t = bezeichner(diss.sprache)

  show: configure.with((
    title: diss.titel,
    name: diss.vorname + " " + diss.nachname,
    keywords: diss.at("schlagworte", default: ()),
  ))

  // Abbildungs- und Tabellenbezeichner der eingestellten Sprache
  benenne(abbildung: t.abbildung, tabelle: t.tabelle)

  set text(lang: diss.sprache, region: if diss.sprache == "de" { "DE" } else { "GB" })
  set heading(numbering: "1.1")
  // Ein Verweis auf eine Ebene-1-Ueberschrift heiszt sonst "Abschnitt 1".
  show heading.where(level: 1): set heading(supplement: [Kapitel])
  show heading.where(level: 2): set heading(supplement: [Abschnitt])
  // Formelsatz: eigene Mathe-Schrift, damit Variablen kursiv stehen.
  show math.equation: set text(font: diss.schrift_mathe)
  set cite(form: "normal")
  // Nur Weblinks werden eingefaerbt; Verweise innerhalb des Dokuments
  // (Inhaltsverzeichnis, Querverweise) bleiben schwarz wie in der Referenz.
  // Im Druck bleibt auch der Weblink schwarz - siehe link-color.
  show link: it => if type(it.dest) == str { text(fill: link-color, it) } else { it }

  // PDF-Lesezeichen bis zur dritten Gliederungsebene
  show heading.where(level: 4): set heading(bookmarked: false)
  show heading.where(level: 5): set heading(bookmarked: false)
  show heading.where(level: 6): set heading(bookmarked: false)

  // Auf Vakatseiten steht nichts - auch keine Kopfzeile.
  show pagebreak.where(to: "odd"): set page(header: none, footer: none)
  show pagebreak.where(to: "even"): set page(header: none, footer: none)

  // ═══ Titelei ═══════════════════════════════════════════════════════════
  // Im Vorspann steht im Kopf nur die roemische Seitenzahl.
  set page(header: titelei-kopf(), numbering: "I")

  // Das Impressum steht auf der Rueckseite des Schmutztitels - einer linken
  // Seite, wie es in Buchreihen ueblich ist. Ohne Schmutztitel bekommt es
  // eine eigene Seite hinter dem Deckblatt.
  let impressum-inhalt(seitenwechsel) = impressumsseite(
    reihe: diss.reihe,
    herausgeber: diss.reihenherausgeber,
    verfasser: diss.verfasser_impressum,
    issn-druck: diss.issn_druck,
    issn-online: diss.issn_online,
    isbn-druck: diss.isbn_druck,
    isbn-online: diss.isbn_online,
    doi: diss.doi,
    herstellung: diss.herstellung,
    papier: diss.papier,
    rechte: diss.rechte,
    mit-seitenwechsel: seitenwechsel,
  )

  if diss.mit_schmutztitel {
    schmutztitel(
      reihe: diss.reihe,
      band: diss.band,
      herausgeber: diss.herausgeber,
      titel: if diss.kurztitel != none { diss.kurztitel } else { diss.titel },
      verfasser: diss.vorname + " " + diss.nachname,
      rueckseite: if diss.mit_impressum { impressum-inhalt(false) },
    )
  }

  deckblatt(diss)
  deckblatt-rueckseite(diss)

  if diss.mit_impressum and not diss.mit_schmutztitel {
    impressum-inhalt(true)
  }

  if diss.mit_herausgebervorwort [
    #front-heading(t.herausgebervorwort)
    #include inhaltspfad("/titelei/herausgebervorwort.typ")
  ]
  if diss.mit_vorwort [
    #front-heading(t.vorwort)
    #include inhaltspfad("/titelei/vorwort.typ")
  ]
  if diss.mit_danksagung [
    #front-heading(t.danksagung)
    #include inhaltspfad("/titelei/danksagung.typ")
  ]
  if diss.mit_zusammenfassung [
    #front-heading(t.zusammenfassung)
    #include inhaltspfad("/titelei/zusammenfassung.typ")
  ]
  if diss.mit_abstract [
    #front-heading(t.abstract)
    #include inhaltspfad("/titelei/abstract.typ")
  ]
  // Motto und Widmung stehen jeweils allein auf einer rechten Seite, ohne
  // Kolumnentitel und ohne Seitenzahl - gezaehlt werden die Seiten
  // trotzdem. Aeltere Fassungen von titelei/motto.typ und widmung.typ
  // bringen eigene Seitenwechsel mit; sie werden hier unterdrueckt, sonst
  // entstuende hinter dem Motto eine leere Seite.
  let freistehend(datei) = {
    neue-seite()
    page(header: none, footer: none, {
      show pagebreak: none
      include datei
    })
  }
  if diss.mit_motto { freistehend(inhaltspfad("/titelei/motto.typ")) }
  if diss.mit_widmung { freistehend(inhaltspfad("/titelei/widmung.typ")) }

  // Das Inhaltsverzeichnis ist das einzige Verzeichnis vor dem Text.
  contents-page(titel: t.inhalt)

  // ═══ Hauptteil ═════════════════════════════════════════════════════════
  set page(header: laufender-kopf(), numbering: "1")
  // Erst umbrechen, dann die arabische Zaehlung starten: so traegt die erste
  // Kapitelseite wirklich die 1 und nicht eine vorangehende Vakatseite. Die
  // Marke haelt fest, bis wohin die roemische Zaehlung der Titelei lief -
  // der Nachspann zaehlt dort weiter.
  neue-seite()
  [#metadata("hauptteil")<isem-hauptteil>]
  counter(page).update(1)

  for k in kapitel {
    kapitel-setzen(k.titel, kennung: k.at("kennung", default: none))[#k.inhalt]
  }

  // ═══ Nachspann ═════════════════════════════════════════════════════════
  // Wie in der Referenz: roemisch nummeriert, in der Zaehlung der Titelei
  // fortgesetzt (die Vakatseite vor Kapitel 1 zaehlt mit).
  set page(numbering: "I")
  neue-seite()
  context counter(page).update(counter(page).at(<isem-hauptteil>).first())
  set heading(numbering: none)

  // ═══ Literaturverzeichnis ══════════════════════════════════════════════
  // Zitierstil des ISEM, ein Fusznotenstil: die Belege erscheinen am Fusz
  // der Seite. Der bibliography()-Aufruf steht in inhalt/main.typ, damit der
  // Pfad zur literatur.bib dort aufgeloest wird.
  bibliography-page(titel: t.literatur, literatur)

  // Eigene Veroeffentlichungen und betreute Arbeiten sind Listen im Satz des
  // Literaturverzeichnisses. Der Schalter fuer die eigenen Veroeffentlichungen
  // kam spaeter hinzu - aeltere angaben.typ kennen ihn nicht.
  if diss.at("mit_eigene_veroeffentlichungen", default: false) [
    #front-heading(t.eigene_veroeffentlichungen)
    #literaturliste(include inhaltspfad("/titelei/eigene_veroeffentlichungen.typ"))
  ]
  if diss.mit_studentische_arbeiten [
    #front-heading(t.studentische_arbeiten)
    #literaturliste(include inhaltspfad("/titelei/studentische_arbeiten.typ"))
  ]

  // ═══ Verzeichnisse ═════════════════════════════════════════════════════
  // Nur das erste beginnt auf einer neuen Seite, die uebrigen schlieszen an:
  // Sie fuellen selten eine Seite, und jedes auf eine eigene rechte Seite zu
  // setzen kostet im Druck fuer jedes zwei.
  let anschliessen = diss.at("verzeichnisse_fortlaufend", default: true)
  let verzeichnisse = (
    ("mit_abbildungsverzeichnis", a => list-page(t.abbildungen, image, t.abbildung, anschluss: a)),
    ("mit_tabellenverzeichnis", a => list-page(t.tabellen, table, t.tabelle, anschluss: a)),
    ("mit_formelzeichen", a => acronym-page(titel: t.formelzeichen, formelzeichen, anschluss: a)),
    ("mit_abkuerzungen", a => acronym-page(titel: t.abkuerzungen, abkuerzungen, anschluss: a)),
    ("mit_glossar", a => definitionen-page(titel: t.glossar, anschluss: a)),
  ).filter(v => diss.at(v.first()))
  for (i, (_, setze)) in verzeichnisse.enumerate() { setze(anschliessen and i > 0) }

  // ═══ Erklaerungen ══════════════════════════════════════════════════════
  if diss.mit_ki_erklaerung [
    #front-heading(t.ki_erklaerung)
    #verzeichnis-satz(include inhaltspfad("/titelei/ki_erklaerung.typ"))
  ]
  // Das Formular der TUHH steht fest in der Vorlage, ohne Seitenkopf.
  if diss.mit_eidesstattliche_erklaerung {
    neue-seite()
    page(header: none, eidesstattliche-erklaerung(titel: t.eidesstattlich))
  }

  // ═══ Anhang ════════════════════════════════════════════════════════════
  // Zuerst die Trennseite mit einer kurzen Einfuehrung, dann die einzelnen
  // Anhaenge - im Satz wie die uebrigen Nachspannteile, aber nummeriert.
  if anhaenge.len() > 0 {
    counter(heading).update(0)
    set heading(numbering: "A.1")
    anhang-beginn()
    front-heading(t.anhang, verzeichnet: true)
    include inhaltspfad("/anhang/00_einfuehrung.typ")

    for a in anhaenge {
      anhang-setzen(a.titel, kennung: a.at("kennung", default: none))[#a.inhalt]
    }
  }

  // ═══ Lebenslauf ════════════════════════════════════════════════════════
  // In der eingereichten Fassung Pflicht und ausdruecklich die letzte
  // bedruckte Seite; in der genehmigten Fassung optional.
  if diss.mit_lebenslauf [
    #front-heading(t.lebenslauf)
    #verzeichnis-satz(include inhaltspfad("/titelei/lebenslauf.typ"))
  ]

  // Was in main.typ hinter dem show-Aufruf steht, landet hier - im
  // Regelfall nichts.
  body
}
