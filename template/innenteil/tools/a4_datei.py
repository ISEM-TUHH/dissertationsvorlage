# -*- coding: utf-8 -*-
"""Vergroeszert die gesetzte Gutachterfassung auf DIN A4.

    python tools/a4_datei.py build/_satz-gutachten.pdf ../build/Gutachterversion/dissertation.pdf

Gesetzt wird die Gutachterfassung auf 175 x 247,5 mm, mit derselben Satzbreite
und denselben Schriftgraden wie das Buch (siehe isem.typ, "Gutachterfassung").
Dieses Skript bringt die fertige Datei mit dem Faktor 1,2 auf 210 x 297 mm.

Die Seiten werden nicht neu aufgebaut. Vor jeden Seiteninhalt tritt eine
Skalierung, und alles, was auszerhalb des Seiteninhalts Koordinaten traegt,
wird mitgerechnet: Seitenboxen, Verweisflaechen, Sprungziele, Lesezeichen,
Muster (Farbverlaeufe) und die Angaben der Dokumentstruktur. Schrift und
Vektorgrafik bleiben scharf, Verweise und Lesezeichen erhalten.
"""
import os
import re
import sys

import fitz

MM = 72.0 / 25.4
A4 = (210 * MM, 297 * MM)
FAKTOR = 1.2

ZAHL = r"[-+]?(?:\d+\.?\d*|\.\d+)"


def mal(text):
    """Alle Zahlen in `text` mal FAKTOR."""
    return re.sub(ZAHL, lambda m: ("%.4f" % (float(m.group()) * FAKTOR)).rstrip("0").rstrip("."), text)


def koordinaten(objekt):
    """Koordinaten in einem PDF-Objekt ohne Datenstrom umrechnen."""
    # Boxen der Seite, Verweisflaechen, /BBox der Dokumentstruktur
    objekt = re.sub(
        r"(/(?:MediaBox|CropBox|TrimBox|BleedBox|ArtBox|Rect|QuadPoints|BBox)\s*\[)([^\[\]]*)(\])",
        lambda m: m.group(1) + mal(m.group(2)) + m.group(3), objekt)
    # Sprungziele: /XYZ links oben Zoom - der Zoom ist keine Koordinate
    return re.sub(
        r"(/XYZ\s+)(%s|null)(\s+)(%s|null)" % (ZAHL, ZAHL),
        lambda m: m.group(1) + mal(m.group(2)) + m.group(3) + mal(m.group(4)), objekt)


def muster_der_seiten(d):
    """Objektnummern der Muster, die eine Seite unmittelbar benutzt.

    Ein Muster richtet sich nach dem Koordinatensystem der Seite, nicht nach
    der Skalierung davor. Muster in eingebetteten Formen skalieren mit.
    """
    gefunden = set()
    for seite in d:
        art, wert = d.xref_get_key(seite.xref, "Resources/Pattern")
        if art == "xref":
            wert = d.xref_object(int(wert.split()[0]), compressed=True)
        elif art != "dict":
            continue
        gefunden.update(int(n) for n in re.findall(r"(\d+) 0 R", wert))
    return gefunden


def main():
    if len(sys.argv) != 3:
        sys.exit("Aufruf: python a4_datei.py <satz.pdf> <ziel.pdf>")
    quelle, ziel = sys.argv[1:]
    d = fitz.open(quelle)

    for seite in d:
        for ist, soll in zip((seite.rect.width, seite.rect.height), A4):
            if abs(ist * FAKTOR - soll) > 0.5:
                sys.exit("%s, Seite %d: %.1f x %.1f mm statt 175 x 247,5 mm - mit "
                         "--input fassung=eingereicht gesetzt?"
                         % (quelle, seite.number + 1, seite.rect.width / MM, seite.rect.height / MM))

    muster = muster_der_seiten(d)

    for xref in range(1, d.xref_length()):
        if d.xref_is_stream(xref):
            continue
        alt = d.xref_object(xref, compressed=True)
        neu = koordinaten(alt)
        if neu != alt:
            d.update_object(xref, neu)

    for xref in muster:
        art, wert = d.xref_get_key(xref, "Matrix")
        werte = wert if art == "array" else "[1 0 0 1 0 0]"
        d.xref_set_key(xref, "Matrix", mal(werte))

    def strom(inhalt):
        x = d.get_new_xref()
        d.update_object(x, "<<>>")
        d.update_stream(x, inhalt)
        return x

    davor = strom(b"q %g 0 0 %g 0 0 cm\n" % (FAKTOR, FAKTOR))
    danach = strom(b"\nQ")
    for seite in d:
        teile = [davor] + seite.get_contents() + [danach]
        d.xref_set_key(seite.xref, "Contents", "[%s]" % " ".join("%d 0 R" % x for x in teile))

    os.makedirs(os.path.dirname(os.path.abspath(ziel)), exist_ok=True)
    d.save(ziel, garbage=3, deflate=True)
    print("geschrieben: %s (%d Seiten, 210 x 297 mm)" % (ziel, d.page_count))


main()
