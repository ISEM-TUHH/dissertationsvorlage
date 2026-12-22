// ===========================================================================
//  TUHH-Formalia: Deckblatt, Deckblattrueckseite und die Regeln, die sich
//  zwischen der eingereichten und der genehmigten Fassung unterscheiden.
//
//  Grundlage
//    Promotionsordnung TUHH, §§ 6 Abs. 2 und 16
//    Deckblattvorlage 2a "Deckblatt beim Einreichen der Dissertation"
//    Deckblattvorlage 4b "Deckblatt der Endfassung"
//    "Guidelines for Formal Aspects of Ph.D. Theses", Stand Juli 2023
//    "Hinweise finale Version der Dissertation", Stand August 2026
//
//  Der Wortlaut der Deckblaetter folgt den Vorlagen 2a und 4b. Die dort
//  offen gelassenen Genderformen und die Wahl Monografie/kumulativ werden
//  aus angaben.typ konkret eingesetzt, wie es die TUHH verlangt.
//
//  Der Satz folgt der Referenzfassung: Titel 14 pt fett, alles Weitere
//  12 pt, mittig im Satzspiegel, die Bloecke im Abstand von 51 pt.
// ===========================================================================

#import "isem.typ": display-font, leading-em, page-top-margin

// --- Regelwerk je Fassung ------------------------------------------------
//
// erlaubt   = darf enthalten sein
// pflicht   = muss enthalten sein
// verboten  = darf nicht enthalten sein
#let regeln = (
  eingereicht: (
    deckblatt: "vorgelegte",
    deckblatt-rueckseite: false,
    betreuung-auf-deckblatt: true,
    jahr-bedeutung: "Jahr der Einreichung",
    widmung: "verboten",
    motto: "verboten",
    herausgebervorwort: "verboten",
    vorwort: "verboten",
    danksagung: "verboten",
    zusammenfassung: "pflicht",
    lebenslauf: "pflicht",
    schmutztitel: "verboten",
    impressum: "verboten",
    eidesstattliche-erklaerung: "verboten", // separate Anlage zum Antrag
  ),
  genehmigt: (
    deckblatt: "genehmigte",
    deckblatt-rueckseite: true,
    betreuung-auf-deckblatt: false,
    jahr-bedeutung: "Jahr der Veröffentlichung, nicht der mündlichen Prüfung",
    widmung: "erlaubt",
    motto: "erlaubt",
    herausgebervorwort: "erlaubt",
    vorwort: "erlaubt",
    danksagung: "erlaubt",
    zusammenfassung: "erlaubt",
    lebenslauf: "erlaubt",
    schmutztitel: "erlaubt",
    impressum: "erlaubt",
    eidesstattliche-erklaerung: "erlaubt",
  ),
)

// Schalter in angaben.typ, Regel in `regeln`, Name in der Meldung.
#let geregelte-teile = (
  ("mit_widmung", "widmung", "Widmung"),
  ("mit_motto", "motto", "Motto"),
  ("mit_herausgebervorwort", "herausgebervorwort", "Vorwort des Herausgebers"),
  ("mit_vorwort", "vorwort", "Vorwort"),
  ("mit_danksagung", "danksagung", "Danksagung"),
  ("mit_zusammenfassung", "zusammenfassung", "Kurzfassung"),
  ("mit_lebenslauf", "lebenslauf", "Lebenslauf"),
  ("mit_schmutztitel", "schmutztitel", "Schmutztitel"),
  ("mit_impressum", "impressum", "Impressum der Reihe"),
  ("mit_eidesstattliche_erklaerung", "eidesstattliche-erklaerung", "Eidesstattliche Erklärung"),
)

/// Wendet `--input fassung=...` auf die Angaben an. So entsteht die
/// Gutachterfassung aus denselben Angaben wie das Buch, ohne dass in
/// angaben.typ etwas umgestellt wird: Was die Fassung verbietet, entfaellt,
/// was sie verlangt, kommt hinzu. Ohne die Eingabe bleiben die Angaben, wie
/// sie sind, und `pruefe` meldet, was nicht zusammenpasst.
#let angaben-fuer-fassung(d) = {
  let fassung = sys.inputs.at("fassung", default: none)
  if fassung == none { return d }
  if fassung not in regeln {
    panic("--input fassung muss \"eingereicht\" oder \"genehmigt\" sein, ist aber \"" + fassung + "\".")
  }
  let neu = (fassung: fassung)
  for (feld, regel, _) in geregelte-teile {
    let zustand = regeln.at(fassung).at(regel)
    if zustand == "verboten" { neu.insert(feld, false) }
    if zustand == "pflicht" { neu.insert(feld, true) }
  }
  if fassung == "eingereicht" {
    // Die eigenen Publikationen sind eine separate Anlage zum Antrag.
    neu.insert("mit_eigene_veroeffentlichungen", false)
    let jahr = d.at("jahr_einreichung", default: none)
    if jahr != none { neu.insert("jahr", jahr) }
  }
  d + neu
}

/// Prueft die Angaben gegen die Regeln der gewaehlten Fassung und bricht
/// mit einer erklaerenden Meldung ab, wenn etwas nicht zusammenpasst.
#let pruefe(d) = {
  if d.fassung not in ("eingereicht", "genehmigt") {
    panic("angaben.typ: fassung muss \"eingereicht\" oder \"genehmigt\" sein, ist aber \"" + d.fassung + "\".")
  }
  let r = regeln.at(d.fassung)

  for (feld, regel, name) in geregelte-teile {
    let an = d.at(feld, default: false)
    let zustand = r.at(regel)
    if an and zustand == "verboten" {
      panic(
        "angaben.typ: " + name + " ist in der eingereichten Fassung nicht zulässig "
          + "(docs/ANLEITUNG.md, Abschnitt 4.1). "
          + feld + " auf false setzen oder fassung auf \"genehmigt\" ändern.",
      )
    }
    if not an and zustand == "pflicht" {
      panic(
        "angaben.typ: " + name + " ist in der " + d.fassung + "en Fassung Pflicht. "
          + feld + " auf true setzen.",
      )
    }
  }

  if d.fassung == "genehmigt" and d.gutachten.len() == 0 {
    panic("angaben.typ: Die Rückseite des Deckblatts muss die Gutachtenden nennen (PromO § 16 Abs. 3).")
  }
  if d.art not in ("Monografie", "kumulativ") {
    panic(
      "angaben.typ: art muss \"Monografie\" oder \"kumulativ\" sein. "
        + "Die Deckblattvorlagen 2a und 4b geben die Angabe in Klammern vor; "
        + "sie ist auszuwählen, nicht wegzulassen.",
    )
  }
  if d.sprache not in ("de", "en") {
    panic("angaben.typ: Die TUHH lässt nur \"de\" oder \"en\" zu.")
  }
}

// Abstaende auf dem Deckblatt, aus der Referenz gemessen:
//   Titel beginnt 22,46 pt unter dem Kopfsteg,
//   Titel -> erster Block  54,27 pt von Grundlinie zu Grundlinie,
//   Block -> Block         51,00 pt von Grundlinie zu Grundlinie.
#let deckblatt-oben = 22.46pt
#let deckblatt-titelluecke = 39.68pt
#let deckblatt-luecke = 36.86pt

// --- Deckblatt -----------------------------------------------------------
/// Deckblatt nach Vorlage 2a (eingereicht) bzw. 4b (genehmigt).
#let deckblatt(d) = {
  let r = regeln.at(d.fassung)
  // Die Vorlagen 2a und 4b sehen die Art in Klammern zwingend vor.
  let zusatz = " (" + d.art + ")"
  let vorgelegt-oder-genehmigt = if r.deckblatt == "vorgelegte" {
    "vorgelegte Dissertation" + zusatz
  } else {
    "genehmigte Dissertation" + zusatz
  }
  // Die Hochschulzeile steht in angaben.typ, weil sie gebeugt wird:
  // "der Technischen Universität Hamburg", aber "des Karlsruher Instituts
  // für Technologie".
  let einleitung = if r.deckblatt == "vorgelegte" {
    "Dem Promotionsausschuss"
  } else {
    "Vom Promotionsausschuss"
  }

  set page(header: none, footer: none, numbering: none)
  set par(justify: false, first-line-indent: 0pt, leading: leading-em, spacing: 0pt)

  v(deckblatt-oben)
  align(center, text(font: display-font, size: 14pt, weight: "bold", d.titel))
  v(deckblatt-titelluecke)

  set text(size: 12pt)
  align(center)[
    #einleitung \
    #d.hochschule
  ]
  v(deckblatt-luecke)
  align(center)[
    zur Erlangung des akademischen Grades \
    #d.grad
  ]
  v(deckblatt-luecke)
  align(center, vorgelegt-oder-genehmigt)
  v(deckblatt-luecke)
  align(center)[
    von \
    #d.vorname #d.nachname
  ]
  v(deckblatt-luecke)
  align(center)[
    aus \
    #d.geburtsort
  ]
  v(deckblatt-luecke)
  align(center, str(d.jahr))
  // Die Betreuung steht wie in der Referenz auf der untersten Zeile, deren
  // Grundlinie 8,6 pt unter dem Satzspiegel liegt (Word: 544,5 pt). Als
  // place nimmt sie keinen Platz ein - sie kann das Deckblatt also nicht
  // auf eine zweite Seite schieben.
  if r.betreuung-auf-deckblatt {
    place(bottom + left, dy: 8.6pt, text(bottom-edge: "baseline", d.betreuung))
  }
  pagebreak()
}

// --- Rueckseite des Deckblatts -------------------------------------------
/// Pflicht in der genehmigten Fassung: Gutachtende und Tag der mündlichen
/// Prüfung, im unteren Drittel der linken Seite. In der eingereichten
/// Fassung nicht vorgesehen - dann bleibt die Seite leer, damit der
/// Vorspann wieder rechts beginnt.
#let deckblatt-rueckseite(d) = {
  set page(header: none, footer: none, numbering: none)
  set par(justify: false, first-line-indent: 0pt, leading: leading-em, spacing: 0pt)
  if regeln.at(d.fassung).deckblatt-rueckseite {
    v(1fr)
    set text(size: 10pt)
    // Zweispaltig mit Tabulator bei 25 mm, wie in der Referenz. Ist die
    // Bezeichnung laenger, laeuft der Name unmittelbar dahinter weiter.
    for zeile in d.gutachten {
      let teile = zeile.split(": ")
      if teile.len() >= 2 {
        let kopf = teile.at(0) + ":"
        let rest = teile.slice(1).join(": ")
        block(above: 0pt, below: 11.14pt)[
          #box(width: 25mm, kopf)#h(0pt)#rest
        ]
      } else {
        block(above: 0pt, below: 11.14pt, zeile)
      }
    }
    if d.pruefungsvorsitz != none and d.pruefungsvorsitz != "" {
      block(above: 0pt, below: 11.14pt, d.pruefungsvorsitz)
    }
    v(11.14pt)
    block(above: 0pt, below: 0pt, d.pruefungstag)
    v(15.57mm)
  }
  pagebreak()
}

// --- Eidesstattliche Erklaerung -------------------------------------------
// Formular der Geschaeftsstelle des Promotionsausschusses, Wortlaut und
// Satz wie das Word-Formular der TUHH: Logo und Anschrift im Kopf, Text in
// Trebuchet MS 9 pt, darunter die Felder fuer Ort, Datum, Unterschrift und
// den Namen in Blockbuchstaben. Die Positionen sind aus der Referenz
// gemessen und beziehen sich auf die linke obere Ecke des Satzspiegels.
#let formular-schrift = ("Trebuchet MS", "Arial")
#let formular-logo = "/template/innenteil/assets/tuhh-logo-formular.jpg"

#let eidesstattliche-erklaerung(titel: "Eidesstattliche Erklärung") = {
  // Grundlinie -> Oberkante des Zeilenkastens (0,95 em, siehe isem.typ),
  // gemessen ab dem Kopfsteg.
  let zeile(grundlinie, groesze) = grundlinie - groesze * 0.95
  let punkte(breite) = box(width: breite, repeat(justify: false, […]))

  set text(font: formular-schrift, size: 9pt)
  set par(first-line-indent: 0pt, hanging-indent: 0pt)

  place(top + left, dx: 0.15pt, dy: -9.65pt, image(formular-logo, width: 80.1pt, alt: "Logo der Technischen Universität Hamburg"))
  place(top + left, dx: 163.1pt, dy: zeile(9.35pt, 10pt), {
    set text(size: 10pt)
    set par(justify: false, leading: 11.6pt - 11.78pt, spacing: 11.6pt - 11.78pt)
    strong[Geschäftsstelle des]
    linebreak()
    strong[Promotionsausschusses]
    linebreak()
    [Am Schwarzenberg-Campus 3]
    linebreak()
    [21073 Hamburg]
  })

  // Die Ueberschrift ist zugleich der Eintrag fuer PDF-Gliederung und
  // Barrierefreiheit; gesetzt wird sie wie im Formular.
  place(top + left, dy: zeile(94.25pt, 12pt), block(width: 100%, {
    show heading: it => align(center, text(size: 12pt, weight: "regular", upper(it.body)))
    heading(level: 1, outlined: false, numbering: none, bookmarked: true, titel)
  }))

  place(top + left, dx: 2.9pt, dy: zeile(133.85pt, 9pt), block(width: 329.5pt, {
    set par(justify: true, leading: 10.65pt - 9pt * 1.178, spacing: 21.6pt - 9pt * 1.178)
    [Ich erkläre hiermit an Eides Statt, dass ich die vorliegende Arbeit
    selbständig sowie ohne unzulässige Hilfe Dritter und ohne Benutzung
    anderer als der angegebenen Hilfsmittel angefertigt habe. Die aus anderen
    Quellen direkt oder indirekt übernommenen Daten und Konzepte sind unter
    Angabe der Quelle gekennzeichnet.]
    parbreak()
    [Insbesondere habe ich hierfür nicht die entgeltliche Hilfe von
    Vermittlungs- bzw. Beratungsdiensten (Promotionsberater oder anderer
    Personen) in Anspruch genommen. Niemand hat von mir unmittelbar oder
    mittelbar geldwerte Leistungen für Arbeiten erhalten, die im Zusammenhang
    mit dem Inhalt der vorgelegten Dissertation stehen.]
    parbreak()
    [Die Arbeit wurde bisher weder im In- noch im Ausland in gleicher oder
    ähnlicher Form einer anderen Prüfungsbehörde vorgelegt.]
    parbreak()
    [Ich versichere an Eides Statt, dass ich nach bestem Wissen die reine
    Wahrheit gesagt und nichts verschwiegen habe.]
    parbreak()
    [Vor Aufnahme der obigen Versicherung an Eides Statt wurde ich über die
    Bedeutung der eidesstattlichen Versicherung und die strafrechtlichen
    Folgen einer unrichtigen oder unvollständigen eidesstattlichen
    Versicherung auf der ersten Seite belehrt.]
  }))

  place(top + left, dx: 2.9pt, dy: zeile(368.25pt, 10pt), text(size: 10pt, punkte(137.5pt)))
  place(top + left, dx: 202.4pt, dy: zeile(368.25pt, 10pt), text(size: 10pt, punkte(110pt)))
  place(top + left, dx: 2.9pt, dy: zeile(377.95pt, 9pt), strong[(Ort, Datum)])
  place(top + left, dx: 202.4pt, dy: zeile(377.95pt, 9pt), strong[(Unterschrift)])
  place(top + left, dx: 2.9pt, dy: zeile(422.65pt, 10pt), text(size: 10pt, punkte(309.5pt)))
  place(top + left, dx: 2.9pt, dy: zeile(432.45pt, 9pt), strong[(Vollständiger Name in Blockbuchstaben)])
}
