#import "/template/innenteil/isem.typ": *


Platzhaltertext für den ersten Anhang.

Abbildungen, Tabellen und Gleichungen im Anhang werden nach dem Anhang
gezählt, in dem sie stehen – @tab-anhang-beispiel ist die erste Tabelle in
Anhang A.
Verweise über die Grenze hinweg behalten die Nummer, die am Ort des Ziels
gilt: @abb-beispiel, @tab-beispiel und @gl-beispiel stehen in Kapitel 2.

#figure(
  table(
    columns: 2,
    align: (left, right),
    table.header([Merkmal], [Wert]),
    [Masse in kg], [3,2],
    [Länge in mm], [410],
  ),
  caption: [Platzhalter für eine Tabelle im Anhang.],
) <tab-anhang-beispiel>

#numbered-equation($ F = m dot a $, alt: "F ist gleich m mal a") <gl-anhang-beispiel>
