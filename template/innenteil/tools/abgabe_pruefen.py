# -*- coding: utf-8 -*-
"""Sucht, was vor der Abgabe noch offen ist: Platzhalter und offene Stellen,
Luecken im Lebenslauf, unvollstaendige Literaturangaben.

    python ../template/innenteil/tools/abgabe_pruefen.py
    python ../template/innenteil/tools/abgabe_pruefen.py ../build/Gutachterversion/dissertation.pdf eingereicht

Aufruf aus inhalt/. Geprueft wird die fertige Datei, also nur, was in der
jeweiligen Fassung wirklich gedruckt wird.

Offene Stellen markierst du beim Schreiben mit `#todo[...]` aus isem.typ. Jede
eigene Markierung wird ebenfalls gefunden, wenn sie `#metadata(...) <todo>`
setzt.

[!!] muss vor der Abgabe weg, [ ?] ist ein Hinweis zum Nachsehen.
"""
import datetime
import json
import os
import re
import subprocess
import sys

import fitz

# Monate ohne Eintrag, ab denen eine Luecke gemeldet wird. Das Muster 1d_b
# laesst "2-3 Monate" unbenannt durchgehen.
LUECKE = 3

# Text, der nur aus der Vorlage stammen kann oder als offen erkennbar ist.
PLATZHALTER = [
    ("TODO", r"\b(?:TODO|FIXME|TBD)\b"),
    ("Platzhalter", r"\b(?:Platzhalter(?:text)? für|Placeholder (?:for|text))\b"),
    ("Blindtext", r"\bLorem ipsum\b"),
    ("Musterangabe", r"\b(?:Mustermann|Musterfrau|Musterstadt|Musteruniversität|Musterfirma)\b"),
    ("N. N.", r"\bN\.\s?N\.(?!\w)"),
    ("Datum fehlt", r"\b(?:TT\.MM\.JJJJ|MM\.JJJJ)\b"),
    ("Bandnummer fehlt", r"\bBand XXX\b"),
    ("Beispielwerkzeug", r"\bWerkzeug A, Werkzeug B\b"),
    ("Kennnummer fehlt", r"\b0000-000[01](?:-0000-0000)?\b|\b10\.15480/000\.0000\b"),
    ("leeres Verzeichnis", r"\bNoch keine (?:Einträge|Definitionen)\b"),
]

FRAGE = """{
  let klartext(x) = {
    if type(x) == str { x }
    else if type(x) != content { repr(x) }
    else if x.has("text") { klartext(x.text) }
    else if x.has("children") { x.children.map(klartext).join("") }
    else if x.has("body") { klartext(x.body) }
    else { " " }
  }
  (
    todo: query(<todo>).map(e => (e.location().page(), klartext(e.value))),
    zitate: query(cite).map(c => str(c.key)).dedup(),
  )
}"""


def platzhalter(seiten):
    """[(Art, Seite, Umgebung)] fuer eine Liste von Seitentexten."""
    funde = []
    for nr, text in enumerate(seiten, start=1):
        glatt = re.sub(r"\s+", " ", text)
        for art, muster in PLATZHALTER:
            for m in re.finditer(muster, glatt):
                stelle = glatt[max(0, m.start() - 15):m.end() + 45].strip()
                funde.append((art, nr, stelle))
    return funde


# ── Lebenslauf ────────────────────────────────────────────────────────────
MONAT = r"(0[1-9]|1[0-2])[./](\d{4})"
HEUTE = r"heute|jetzt|laufend|present|today|now"


def zeitraeume(text):
    """Zeitraeume als (Beginn, Ende, Text dahinter), in Monaten seit Jahr 0."""
    jetzt = datetime.date.today()
    jetzt = jetzt.year * 12 + jetzt.month - 1
    muster = re.compile(
        r"(?P<seit>\b(?:seit|since)\s+)?" + MONAT
        + r"(?:\s*(?:[–—-]|bis|to)\s*(?:" + MONAT + r"|(?P<heute>" + HEUTE + r")))?", re.I)
    treffer = list(muster.finditer(text))
    ergebnis = []
    for i, m in enumerate(treffer):
        # Der Tag davor macht daraus ein Datum: 29.12.1999.
        if re.search(r"\d\.\s?$", text[:m.start()]):
            continue
        beginn = int(m.group(3)) * 12 + int(m.group(2)) - 1
        if m.group(4):
            ende = int(m.group(5)) * 12 + int(m.group(4)) - 1
        elif m.group("heute") or m.group("seit"):
            ende = jetzt
        else:
            ende = beginn
        bis = treffer[i + 1].start() if i + 1 < len(treffer) else len(text)
        ergebnis.append((beginn, ende, re.sub(r"\s+", " ", text[m.end():bis]).strip()))
    return ergebnis, jetzt


def monat(n):
    return "%02d.%d" % (n % 12 + 1, n // 12)


def lebenslauf(text):
    """[(hart, Meldung)]; leer = nichts zu beanstanden."""
    zeiten, jetzt = zeitraeume(text)
    if not zeiten:
        return [(True, "Lebenslauf: keine Zeiträume mit Monat und Jahr gefunden (MM.JJJJ – MM.JJJJ)")]
    funde = []
    for a, b, wer in zeiten:
        if b < a:
            funde.append((True, "Lebenslauf: Ende vor Beginn, %s – %s %s" % (monat(a), monat(b), wer[:40])))
    zeiten = sorted(z for z in zeiten if z[1] >= z[0])
    if not zeiten:
        return funde
    if not re.search(r"Grundschul|Primarschul|Volksschul|Primary|Elementary", zeiten[0][2], re.I):
        funde.append((False, "Lebenslauf: beginnt %s mit „%s“, nicht mit der Grundschule"
                      % (monat(zeiten[0][0]), zeiten[0][2][:40])))
    gedeckt = zeiten[0][1]
    for a, b, _ in zeiten[1:] + [(jetzt, jetzt, "")]:
        frei = a - gedeckt - 1
        if frei >= LUECKE:
            funde.append((True, "Lebenslauf: %d Monate ohne Eintrag zwischen %s und %s"
                          % (frei, monat(gedeckt), monat(a))))
        gedeckt = max(gedeckt, b)
    return funde


# ── Literatur ─────────────────────────────────────────────────────────────
def bib_eintraege(text):
    """{Schluessel: (Typ, {Feld: Wert})} aus einer .bib-Datei."""
    ergebnis = {}
    for m in re.finditer(r"(?m)^\s*@(\w+)\s*\{\s*([^,\s]+)\s*,", text):
        if m.group(1).lower() in ("comment", "string", "preamble"):
            continue
        i, felder = m.end(), {}
        while True:
            f = re.compile(r"[\s,]*([\w-]+)\s*=\s*").match(text, i)
            if not f:
                break
            i = f.end()
            if i < len(text) and text[i] in "{\"":
                zu = "}" if text[i] == "{" else "\""
                tiefe, start = 0, i + 1
                i += 1
                while i < len(text) and not (text[i] == zu and tiefe == 0):
                    if text[i] == "\\":
                        i += 1
                    elif text[i] == "{":
                        tiefe += 1
                    elif text[i] == "}":
                        tiefe -= 1
                    i += 1
                wert = text[start:i]
                i += 1
            else:
                w = re.compile(r"[^,}\s]*").match(text, i)
                wert, i = w.group(0), w.end()
            felder[f.group(1).lower()] = re.sub(r"\s+", " ", wert).strip()
        ergebnis[m.group(2)] = (m.group(1).lower(), felder)
    return ergebnis


def literatur(eintraege, zitiert):
    """[(hart, Meldung)] fuer die zitierten Eintraege."""
    funde = []
    # Ohne Zitatliste (aelteres Typst) zaehlt der ganze Bestand.
    benutzt = {k: v for k, v in eintraege.items() if zitiert is None or k in zitiert}

    def sammle(hart, text, schluessel):
        if schluessel:
            funde.append((hart, "Literatur: %s (%d): %s"
                          % (text, len(schluessel), ", ".join(sorted(schluessel)))))

    def hat(f, *namen):
        return any(f.get(n) for n in namen)

    sammle(True, "Autorenliste gekürzt",
           [k for k, (_, f) in benutzt.items()
            if re.search(r"\band others\b|\bet\s+al\b|\bu\.\s?a\.", f.get("author", "") + " " + f.get("editor", ""))])
    # Mit DOI setzt der Zitierstil die DOI statt der Adresse, dann braucht es
    # kein Abrufdatum.
    sammle(True, "Online-Quelle ohne Abrufdatum (urldate)",
           [k for k, (_, f) in benutzt.items() if hat(f, "url") and not hat(f, "doi", "urldate")])
    sammle(True, "Verfasser fehlt",
           [k for k, (_, f) in benutzt.items() if not hat(f, "author", "editor", "organization", "institution")])
    sammle(True, "Jahr fehlt", [k for k, (_, f) in benutzt.items() if not hat(f, "year", "date")])
    aufsaetze = {k: f for k, (t, f) in benutzt.items() if t in ("article", "inproceedings", "conference")}
    ohne = [k for k, f in aufsaetze.items() if not hat(f, "doi")]
    if len(ohne) < len(aufsaetze):
        sammle(False, "DOI uneinheitlich, bei %d von %d Aufsätzen und Tagungsbeiträgen fehlt sie"
               % (len(ohne), len(aufsaetze)), ohne)
    return funde


def frage_typst(ordner, fassung):
    befehl = ["typst", "eval", "--root", "..", "--input", "inhalt=" + os.path.basename(ordner)]
    if fassung == "eingereicht":
        # Dieselben Eingaben wie gutachten.ps1, sonst stimmen die Seiten nicht.
        befehl += ["--input", "fassung=eingereicht", "--input", "ausgabe=druck", "--input", "farbraum=rgb"]
    r = subprocess.run(befehl + ["--in", "main.typ", FRAGE], cwd=ordner,
                       capture_output=True, text=True, encoding="utf-8")
    return json.loads(r.stdout) if r.returncode == 0 else None


def main():
    try:
        sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    except AttributeError:
        pass
    pfad = sys.argv[1] if len(sys.argv) > 1 else "../build/Onlineversion/innenteil.pdf"
    fassung = sys.argv[2] if len(sys.argv) > 2 else None
    ordner = os.path.abspath(".")
    if not os.path.isfile(os.path.join(ordner, "main.typ")):
        sys.exit("Bitte aus dem Ordner inhalt/ aufrufen.")
    if not os.path.isfile(pfad):
        sys.exit("fehlt: %s - zuerst bauen." % pfad)

    print("Abgabeprüfung: %s" % pfad)
    if os.path.basename(ordner) == "inhalt-vorlage":
        print("\n  Beispielband - Platzhalter gehören hier dazu, nichts zu prüfen.")
        return 0

    d = fitz.open(pfad)
    seiten = [s.get_text() for s in d]
    antwort = frage_typst(ordner, fassung)
    befunde = []

    offen = [] if antwort is None else [("offene Stelle", s, t) for s, t in antwort["todo"]]
    markiert = {s for _, s, _ in offen}
    for art, seite, stelle in platzhalter(seiten):
        # Eine markierte Stelle druckt meist selbst "TODO" - nicht doppelt.
        if not (art == "TODO" and seite in markiert):
            offen.append((art, seite, stelle))
    offen.sort(key=lambda f: f[1])

    # Der Lebenslauf reicht von seinem Lesezeichen bis zum naechsten Teil.
    teile = [(t.strip().lower(), s) for e, t, s in d.get_toc() if e == 1]
    for i, (titel, start) in enumerate(teile):
        if titel in ("lebenslauf", "curriculum vitae"):
            ende = teile[i + 1][1] - 1 if i + 1 < len(teile) else d.page_count
            befunde += lebenslauf("\n".join(seiten[start - 1:ende]))

    bib = os.path.join(ordner, "literatur.bib")
    if os.path.isfile(bib):
        with open(bib, encoding="utf-8") as f:
            eintraege = bib_eintraege(f.read())
        befunde += literatur(eintraege, None if antwort is None else set(antwort["zitate"]))

    print()
    # Eine Zeile je Seite, damit die Liste auch bei vielen Stellen
    # vollstaendig und lesbar bleibt.
    for nr in sorted({s for _, s, _ in offen}):
        hier = [(a, t) for a, s, t in offen if s == nr]
        print("  [!!] Seite %3d (%s)  %s: %s%s"
              % (nr, d[nr - 1].get_label() or "–", hier[0][0], hier[0][1][:70],
                 "" if len(hier) == 1 else "  (+%d weitere)" % (len(hier) - 1)))
    for hart, text in befunde:
        print("  [%s] %s" % ("!!" if hart else " ?", text))
    if antwort is None:
        print("  [ ?] Markierte Stellen (<todo>) nicht abgefragt - dafür braucht es Typst ab 0.15.")
    fehler = len(offen) + sum(1 for hart, _ in befunde if hart)
    if not offen and not befunde and antwort is not None:
        print("  Keine Auffälligkeiten.")
    print("\nErgebnis: %s" % ("nichts Offenes gefunden" if fehler == 0
                              else "%d Punkt(e) vor der Abgabe zu erledigen" % fehler))
    return 1 if fehler else 0


if __name__ == "__main__":
    sys.exit(main())
