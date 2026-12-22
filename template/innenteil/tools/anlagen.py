# -*- coding: utf-8 -*-
"""Baut die separaten Anlagen zum Antrag und prueft ihren Umfang.

    python ../template/innenteil/tools/anlagen.py ../build/Gutachterversion/Anlagen

Aufruf aus inhalt/. Eine Anlage, deren Datei fehlt, wird uebersprungen und
gemeldet - sie faellt nicht still weg. Eine leere Datei (nur Kommentare) ergibt
bei den beiden Listen die Nullmeldung, die die Promotionsordnung verlangt.
"""
import os
import re
import subprocess
import sys

import fitz

from abgabe_pruefen import platzhalter

HOECHSTZEILEN = 7  # "ca. 5 Zeilen" je Sprache

# Name, Quelldateien, erlaubt leer?
ANLAGEN = [
    ("kurzfassung", ["titelei/zusammenfassung.typ"], False),
    ("abstract", ["anlagen/abstract_de.typ", "anlagen/abstract_en.typ"], False),
    ("publikationen", ["titelei/eigene_veroeffentlichungen.typ"], True),
    ("studentische_arbeiten", ["anlagen/eingeflossene_arbeiten.typ"], True),
]


def ist_leer(pfad):
    with open(pfad, encoding="utf-8") as f:
        text = re.sub(r"/\*.*?\*/", "", f.read(), flags=re.S)
    zeilen = [z.strip() for z in text.splitlines()]
    return not any(z and not z.startswith("//") and not z.startswith("#import") for z in zeilen)


def zeilen_je_sprache(d):
    """Textzeilen unter "Deutsch" und unter "English"."""
    zahl, sprache = {"Deutsch": 0, "English": 0}, None
    for seite in d:
        hoehen = {}
        for b in seite.get_text("dict")["blocks"]:
            for z in b.get("lines", []):
                text = "".join(s["text"] for s in z["spans"]).strip()
                if text:
                    hoehen.setdefault(round(z["spans"][0]["origin"][1]), []).append(text)
        for y in sorted(hoehen):
            text = " ".join(hoehen[y])
            if text in zahl:
                sprache = text
            elif sprache:
                zahl[sprache] += 1
    return zahl


def main():
    try:
        sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    except AttributeError:
        pass
    ziel = os.path.abspath(sys.argv[1])
    ordner = os.path.basename(os.path.abspath("."))
    beispiel = ordner == "inhalt-vorlage"
    os.makedirs(ziel, exist_ok=True)
    print("Separate Anlagen zum Antrag (DIN A4)")
    fehler = 0

    def melde(ok, text):
        nonlocal fehler
        fehler += not ok
        print("  [%s] %s" % ("OK" if ok else "!!", text))

    for name, quellen, darf_leer in ANLAGEN:
        pdf = os.path.join(ziel, name + ".pdf")
        # Eine alte Datei darf nicht als aktuelle Anlage liegen bleiben.
        if os.path.exists(pdf):
            os.remove(pdf)
        fehlend = [q for q in quellen if not os.path.isfile(q)]
        if fehlend:
            melde(False, "%s: nicht gebaut, es fehlt %s/%s (Beispiel in inhalt-vorlage/)"
                  % (name, ordner, (", %s/" % ordner).join(fehlend)))
            continue
        leer = [ist_leer(q) for q in quellen]
        if any(leer) and not darf_leer:
            melde(False, "%s: nicht gebaut, %s ist leer" % (name, quellen[leer.index(True)]))
            continue
        r = subprocess.run(
            ["typst", "compile", "--root", "..", "--input", "inhalt=" + ordner,
             "--input", "anlage=" + name, "--input", "leer=" + ("ja" if all(leer) else "nein"),
             "../template/anlagen.typ", pdf],
            capture_output=True, text=True, encoding="utf-8")
        if r.returncode:
            melde(False, "%s: Typst bricht ab" % name)
            print("       " + r.stderr.strip().replace("\n", "\n       "))
            continue
        with fitz.open(pdf) as d:
            text = "%s: %d Seite(n)" % (name, d.page_count) + (", Nullmeldung" if all(leer) else "")
            if name == "kurzfassung" and d.page_count > 1:
                melde(False, text + " - erlaubt ist höchstens eine Seite DIN A4")
            elif name == "abstract" and max(zeilen_je_sprache(d).values()) > HOECHSTZEILEN:
                z = zeilen_je_sprache(d)
                melde(False, text + " - Deutsch %d, English %d Zeilen, verlangt sind etwa fünf"
                      % (z["Deutsch"], z["English"]))
            else:
                melde(True, text)
            if not beispiel:
                for art, seite, stelle in platzhalter([s.get_text() for s in d])[:5]:
                    melde(False, "%s, Seite %d  %s: %s" % (name, seite, art, stelle[:70]))

    print("  Selbst beizulegen: eidesstattliche Erklärung auf dem Formblatt der TUHH")
    return 1 if fehler else 0


if __name__ == "__main__":
    sys.exit(main())
