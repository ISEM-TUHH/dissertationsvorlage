// ===========================================================================
//  Separate Anlagen zum Antrag auf Eroeffnung des Promotionsverfahrens,
//  DIN A4, je Anlage eine Datei (PromO § 6 Abs. 2, Eroeffnungshinweise).
//
//  Gebaut wird ueber gutachten.ps1 / gutachten.sh, das ruft
//  innenteil/tools/anlagen.py auf. Einzeln (aus dem Wurzelordner):
//
//      typst compile --root . --input anlage=kurzfassung template/anlagen.typ kurzfassung.pdf
//
//  anlage = kurzfassung | abstract | publikationen | studentische_arbeiten
//  leer=ja setzt statt der Liste die Nullmeldung.
//
//  Die eidesstattliche Erklaerung fehlt hier mit Absicht: Dafuer gilt das
//  Formblatt der TUHH mit der Belehrung.
// ===========================================================================

#let inhaltsordner = sys.inputs.at("inhalt", default: "inhalt")
#import "/" + inhaltsordner + "/angaben.typ": diss

#let anlage = sys.inputs.at("anlage", default: "kurzfassung")
#let leer = sys.inputs.at("leer", default: "nein") == "ja"
#let pfad(rest) = "/" + inhaltsordner + rest
#let verfasser = diss.vorname + " " + diss.nachname
#let deutsch = diss.sprache == "de"

#let titel = (
  kurzfassung: if deutsch [Kurzfassung der Dissertation] else [Abstract of the Dissertation],
  abstract: [Abstract für die Bibliothek],
  publikationen: [Eigene Publikationen],
  studentische_arbeiten: [In die Dissertation eingeflossene studentische Arbeiten],
).at(anlage)

#set document(title: titel, author: verfasser)
#set page(paper: "a4", margin: (left: 25mm, right: 20mm, y: 25mm))
#set text(font: "Cambria", size: 11pt, lang: diss.sprache, region: if deutsch { "DE" } else { "GB" })
#set par(justify: true, leading: 0.65em, spacing: 1em)
#show heading: set text(size: 11pt)
#show heading: set block(above: 1.6em, below: 0.8em)

#text(size: 14pt, weight: "bold", titel)

#block(below: 2em, {
  set par(justify: false)
  grid(columns: (auto, 1fr), column-gutter: 1em, row-gutter: 0.65em,
    if deutsch [Dissertation:] else [Dissertation:], diss.titel,
    if deutsch [Vorgelegt von:] else [Submitted by:], verfasser,
  )
})

#let liste(datei, nullmeldung) = if leer { nullmeldung } else {
  set par(justify: false, hanging-indent: 7mm)
  include pfad(datei)
}

#if anlage == "kurzfassung" {
  include pfad("/titelei/zusammenfassung.typ")
} else if anlage == "abstract" {
  set heading(numbering: none)
  // Das Skript zaehlt die Zeilen zwischen diesen Ueberschriften.
  [= Deutsch]
  text(lang: "de", region: "DE", include pfad("/anlagen/abstract_de.typ"))
  [= English]
  text(lang: "en", region: "GB", include pfad("/anlagen/abstract_en.typ"))
} else if anlage == "publikationen" {
  liste("/titelei/eigene_veroeffentlichungen.typ")[
    Nullmeldung: Es liegen keine eigenen Publikationen vor.
  ]
} else {
  liste("/anlagen/eingeflossene_arbeiten.typ")[
    Nullmeldung: In die Dissertation sind keine Inhalte aus studentischen
    Arbeiten eingeflossen.
  ]
}
