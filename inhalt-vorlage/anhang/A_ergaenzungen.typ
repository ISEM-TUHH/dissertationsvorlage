#import "/template/innenteil/isem.typ": *


Platzhaltertext für den ersten Anhang.

Abbildungen, Tabellen und Gleichungen im Anhang werden nach dem Anhang
gezählt, in dem sie stehen – @tab-anhang-beispiel ist die erste Tabelle in
Anhang A.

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
