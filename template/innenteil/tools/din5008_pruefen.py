# -*- coding: utf-8 -*-
"""Prueft die Typst-Quelltexte auf Schreibweisen, die DIN 5008 anders regelt.

    python tools/din5008_pruefen.py [--streng] [Datei oder Ordner ...]

Ohne Angabe werden alle .typ-Dateien in inhalt/ geprueft (oder in
inhalt-vorlage/, solange es inhalt/ noch nicht gibt).

Vieles aus DIN 5008 erledigt die Vorlage beim Setzen selbst (siehe
template/innenteil/isem.typ, "Zwischenraeume nach DIN 5008"): geschuetzte
und schmale Leerzeichen, der Halbgeviertstrich statt " - " und " — ",
der Zwischenraum vor dem Prozentzeichen. Dieses Skript meldet, was sich
nicht sicher automatisch richten laesst - es muss im Text geaendert
werden:

  6.5    Abkuerzung fuer mehrere Woerter am Satzanfang ("Z. B. ...")
  6.5    doppelter Punkt nach einer Abkuerzung am Satzende ("usw..")
  8.1    Leerzeichen vor einem Satzzeichen ("Wort ,")
  8.2    Geviertstrich ohne Zwischenraum ("Wort—Wort")
  8.3    englische Anfuehrungszeichen im deutschen Text (“...”)
  8.6    Leerzeichen innen an einer Klammer ("( Text )")
  9.4    Bindestrich als Bis-Strich ("10-20" statt "10 – 20")
  9.7    Raute als Nummernzeichen ("\\#5" statt "Nr. 5")
  10.3   Sternchen oder Malzeichen ohne Zwischenraum ("3*4", "3x4")
  10.9   Verhaeltnis ohne Zwischenraum ("1:100" statt "1 : 100")
  11.1   Dezimalpunkt vor einer Einheit ("2.5 mm" statt "2,5 mm")
  11.2   Zahl ab fuenf Stellen ohne Gliederung ("12300" statt "12 300")
  11.4   Datum mit zweistelliger Jahreszahl, beide Datumsformen gemischt
  11.5   Uhrzeit mit Punkt oder einstelliger Stunde ("9.30 Uhr")
  12.2   Einheit ohne Zwischenraum an der Zahl ("12kg", "20°C")
  12.3   Gradzeichen fuer Winkel mit Zwischenraum ("90 °")
  17.2   Punkt am Ende einer Ueberschrift
  DIN 1301  "Nm" fuer Newtonmeter (verwechselbar mit nm): "N m" oder "N·m"

Gelesen wird nur Fliesstext. Code (#let, #set, Funktionsaufrufe), Formeln,
Quelltext in `...`, Kommentare, Labels, Verweise und URLs bleiben
aussen vor; Inhaltsbloecke [...] in Funktionsaufrufen (Beschriftungen,
Fussnoten) werden mitgeprueft.

Ist eine Meldung unbegruendet (eine Postleitzahl, ein Produktname), schaltet
ein Kommentar am Zeilenende sie ab:

    Die Proben kamen aus 21073 Hamburg.  // din5008: aus

Nichts davon ist ein Abbruchgrund. Mit --streng endet das Skript mit
Fehlercode 1, sobald es etwas findet - fuer eine automatische Pruefung.
"""
import os
import re
import sys

HIER = os.path.dirname(os.path.abspath(__file__))
WURZEL = os.path.dirname(os.path.dirname(os.path.dirname(HIER)))

# Platzhalter fuer alles, was kein Fliesstext ist. Er ist weder Buchstabe
# noch Leerzeichen, damit Muster an der Grenze nichts Falsches finden.
X = "\x01"

SCHLUESSELWORTE = {"let", "set", "show", "import", "include", "if", "else",
                   "for", "while", "context", "return", "break", "continue"}


class Maske:
    """Ersetzt in einem Typst-Quelltext alles, was kein Fliesstext ist,
    durch den Platzhalter X. Zeilenumbrueche bleiben, damit Zeilen- und
    Spaltennummern stimmen. Das ist kein vollstaendiger Typst-Parser, aber
    er kennt die Formen, die in Kapiteln vorkommen."""

    def __init__(self, text):
        self.t = text
        self.n = len(text)
        self.aus = list(text)
        self.stumm = set()  # Zeilen mit "din5008: aus"

    def weg(self, a, b):
        for k in range(a, min(b, self.n)):
            if self.aus[k] != "\n":
                self.aus[k] = X

    def zeile(self, i):
        return self.t.count("\n", 0, i) + 1

    # ── Kommentare, Zeichenketten ──────────────────────────────────────────
    def kommentar(self, i):
        """Ueberspringt einen Kommentar ab i; gibt das Ende zurueck oder None."""
        t = self.t
        if t.startswith("//", i):
            e = t.find("\n", i)
            e = self.n if e < 0 else e
            if "din5008: aus" in t[i:e]:
                self.stumm.add(self.zeile(i))
            self.weg(i, e)
            return e
        if t.startswith("/*", i):
            e = t.find("*/", i + 2)
            e = self.n if e < 0 else e + 2
            self.weg(i, e)
            return e
        return None

    def zeichenkette(self, i):
        k = i + 1
        while k < self.n and self.t[k] != '"':
            k += 2 if self.t[k] == "\\" else 1
        self.weg(i, k + 1)
        return k + 1

    # ── Code ───────────────────────────────────────────────────────────────
    def code_klammer(self, i):
        """Klammerausdruck ( ... ) oder { ... } ab i; Inhaltsbloecke darin
        sind wieder Fliesstext."""
        tiefe = 0
        k = i
        while k < self.n:
            c = self.t[k]
            e = self.kommentar(k)
            if e is not None:
                k = e
                continue
            if c == '"':
                k = self.zeichenkette(k)
                continue
            if c == "[":
                k = self.inhalt(k)
                continue
            if c in "({":
                tiefe += 1
            elif c in ")}":
                tiefe -= 1
            if self.aus[k] != "\n":
                self.aus[k] = X
            k += 1
            if tiefe == 0:
                return k
        return k

    def code_anweisung(self, i):
        """#let, #set, #show ... bis zum Zeilenende, Klammern ausbalanciert."""
        k = i
        while k < self.n and self.t[k] != "\n":
            c = self.t[k]
            e = self.kommentar(k)
            if e is not None:
                return e
            if c == '"':
                k = self.zeichenkette(k)
            elif c in "({":
                k = self.code_klammer(k)
            elif c == "[":
                k = self.inhalt(k)
            else:
                self.aus[k] = X
                k += 1
        return k

    def code_ausdruck(self, i):
        """#name.feld(args)[inhalt] ab i (i zeigt auf das Zeichen nach #)."""
        t = self.t
        k = i
        if k < self.n and t[k] in "({":
            k = self.code_klammer(k)
        elif k < self.n and t[k] == "[":
            return self.inhalt(k, maskiere_klammern=True)
        elif k < self.n and t[k] == '"':
            k = self.zeichenkette(k)
        else:
            m = re.compile(r"[A-Za-z_][A-Za-z0-9_-]*").match(t, k)
            if not m:
                return k
            if m.group(0) in SCHLUESSELWORTE:
                return self.code_anweisung(k)
            self.weg(k, m.end())
            k = m.end()
        # Feldzugriffe, Argumente und nachgestellte Inhaltsbloecke
        while k < self.n:
            if t[k] == "(":
                k = self.code_klammer(k)
            elif t[k] == "[":
                k = self.inhalt(k, maskiere_klammern=True)
            elif t[k] == "." and k + 1 < self.n and re.match(r"[A-Za-z_]", t[k + 1]):
                m = re.compile(r"\.[A-Za-z_][A-Za-z0-9_-]*").match(t, k)
                self.weg(k, m.end())
                k = m.end()
            else:
                break
        return k

    # ── Fliesstext ─────────────────────────────────────────────────────────
    def inhalt(self, i, maskiere_klammern=True):
        """Inhaltsblock [ ... ] ab i."""
        if maskiere_klammern:
            self.aus[i] = X
        k = self.fliesstext(i + 1, bis_klammer=True)
        if k < self.n and self.t[k] == "]":
            if maskiere_klammern:
                self.aus[k] = X
            k += 1
        return k

    def fliesstext(self, i, bis_klammer=False):
        t = self.t
        tiefe = 0
        k = i
        zeilenanfang = True
        while k < self.n:
            c = t[k]
            if c == "\n":
                zeilenanfang = True
                k += 1
                continue
            if zeilenanfang and c in " \t":
                k += 1
                continue
            anfang, zeilenanfang = zeilenanfang, False
            # Listen- und Aufzaehlungszeichen am Zeilenanfang
            if anfang and re.match(r"(?:[-+]|[0-9]+\.|/)\s", t[k:k + 4]):
                e = t.index(" ", k) if " " in t[k:k + 4] else k + 1
                self.weg(k, e)
                k = e
                continue
            e = self.kommentar(k) if not (k > 0 and t[k - 1] == ":") else None
            if e is not None:
                k = e
                continue
            if c == "\\":
                self.aus[k] = X
                k += 2
                continue
            if c == "`":
                m = re.compile(r"`+").match(t, k)
                zaun = m.group(0)
                if len(zaun) == 2:
                    e = k + 2
                else:
                    e = t.find(zaun, m.end())
                    e = self.n if e < 0 else e + len(zaun)
                self.weg(k, e)
                k = e
                continue
            if c == "$":
                e = k + 1
                while e < self.n and t[e] != "$":
                    e += 2 if t[e] == "\\" else 1
                self.weg(k, e + 1)
                k = e + 1
                continue
            if c == "#":
                self.aus[k] = X
                k = self.code_ausdruck(k + 1)
                continue
            if c == "<":
                m = re.compile(r"<[A-Za-z0-9_:.\-äöüÄÖÜß]+>").match(t, k)
                if m:
                    self.weg(k, m.end())
                    k = m.end()
                    continue
            if c == "@":
                m = re.compile(r"@[A-Za-z0-9_:\-äöüÄÖÜß]+(?:\.[A-Za-z0-9_\-]+)*").match(t, k)
                if m:
                    self.weg(k, m.end())
                    k = m.end()
                    continue
            if c == "h" and t.startswith(("http://", "https://"), k):
                m = re.compile(r"https?://[^\s\])>]+").match(t, k)
                self.weg(k, m.end())
                k = m.end()
                continue
            if bis_klammer:
                if c == "[":
                    tiefe += 1
                elif c == "]":
                    if tiefe == 0:
                        return k
                    tiefe -= 1
            k += 1
        return k

    def ergebnis(self):
        self.fliesstext(0)
        return "".join(self.aus)


# ── Regeln ──────────────────────────────────────────────────────────────────
# (Abschnitt, Muster, Meldung). Die Muster laufen ueber jede maskierte Zeile.
EINHEIT = (r"(?:mm|cm|dm|km|µm|nm|kg|mg|kN|kW|kWh|MW|MWh|Wh|Hz|kHz|MHz|GHz"
           r"|Pa|kPa|MPa|GPa|bar|ml|min|ms|kB|MB|GB|TB|m|g|h|°C|K)")
BUCHSTABE = r"A-Za-zÄÖÜäöüß"

REGELN = [
    ("6.5", re.compile(r"(?:^|[.!?:]\s+)((?:Z\.\s?B|D\.\s?h|U\.\s?a|I\.\s?d\.\s?R|U\.\s?U"
                       r"|S\.\s?o|S\.\s?u|V\.\s?a|O\.\s?Ä|U\.\s?Ä)\.)"),
     "Abkuerzung fuer mehrere Woerter am Satzanfang ausschreiben"),
    ("6.5", re.compile(r"[" + BUCHSTABE + r"]\.\.(?!\.)"),
     "nach einer Abkuerzung am Satzende kein zweiter Punkt"),
    ("8.1", re.compile(r"[" + BUCHSTABE + r"0-9)\]] [,;.!?](?=\s|$)"),
     "vor einem Satzzeichen steht kein Leerzeichen"),
    ("8.2", re.compile(r"[" + BUCHSTABE + r"0-9]—[" + BUCHSTABE + r"0-9]"),
     "Gedankenstrich ist der Halbgeviertstrich mit Zwischenraum: \"Wort – Wort\""),
    ("8.3", re.compile(r"(?:^|[\s(" + X + r"])“[" + BUCHSTABE + r"0-9]|”"),
     "deutsche Anfuehrungszeichen „…“ (oder gerade \"…\" tippen, Typst setzt sie)"),
    ("8.6", re.compile(r"[(\[] [" + BUCHSTABE + r"0-9]|[" + BUCHSTABE + r"0-9.] [)\]]"),
     "innen an einer Klammer steht kein Leerzeichen"),
    ("9.4", re.compile(r"(?<![-0-9.,/])[0-9]{1,4}-[0-9]{1,4}(?![-0-9])"),
     "Bis-Strich ist der Halbgeviertstrich: \"10 – 20\" (Typst: 10 -- 20)"),
    # Jede sichtbare Raute stammt aus "\#" - die uebrigen sind Code.
    ("9.7", re.compile(r"#\s?[0-9]"),
     "fuer \"Nummer\" im deutschen Text \"Nr.\" schreiben"),
    ("10.3", re.compile(r"[0-9]\s*" + X + r"?\*\s*[0-9]|[0-9][x×·⋅][0-9]"),
     "Malzeichen × oder Malpunkt · mit Zwischenraum, nie * (\"3 × 4\", \"3 · 4\")"),
    ("10.9", re.compile(r"(?<![0-9:])(?![0-9]{2}:[0-9]{2}(?![0-9]))[0-9]+:[0-9]+(?![0-9:])(?!\s?Uhr)"),
     "Verhaeltniszeichen mit Zwischenraum: \"1 : 100\""),
    ("11.1", re.compile(r"(?<![0-9.])[0-9]+\.[0-9]+\s?" + EINHEIT + r"(?![" + BUCHSTABE + r"])"),
     "Dezimalzeichen ist im Deutschen das Komma: \"2,5 mm\""),
    ("11.2", re.compile(r"(?<![0-9.,/\-])[0-9]{5,}(?:,[0-9]+)?(?![0-9\-/])"),
     "Zahlen ab fuenf Stellen in Dreiergruppen gliedern: \"12 300\" "
     "(Postleitzahlen, Nummern und Jahreszahlen ausgenommen)"),
    ("11.4", re.compile(r"(?<![0-9.])(?:0?[1-9]|[12][0-9]|3[01])\.(?:0?[1-9]|1[0-2])\.[0-9]{2}(?![0-9.])"),
     "Jahreszahl im Datum vierstellig: \"04.12.2020\" oder \"2020-12-04\""),
    ("11.5", re.compile(r"(?<![0-9.])(?:[0-9]{1,2}\.[0-9]{2}|[0-9]:[0-9]{2})\s?Uhr"),
     "Uhrzeit mit Doppelpunkt und zweistelliger Stunde: \"09:30 Uhr\""),
    ("12.2", re.compile(r"(?<![" + BUCHSTABE + r"0-9.,])[0-9]+(?:,[0-9]+)?" + EINHEIT
                        + r"(?![" + BUCHSTABE + r"0-9])"),
     "zwischen Zahl und Einheit steht ein Leerzeichen: \"12 kg\", \"20 °C\""),
    ("12.3", re.compile(r"[0-9] °(?!C)"),
     "Gradzeichen fuer Winkel ohne Leerzeichen an der Zahl: \"90°\""),
    ("DIN 1301", re.compile(r"[0-9][\s~]?Nm\b"),
     "\"Nm\" ist verwechselbar mit nm (Nanometer): \"12 N m\" oder \"12 N·m\""),
]

# Ausnahmen je Abschnitt: Steht davor (bis 16 Zeichen) eine Norm, ein
# Abschnitt oder eine Version, ist die Zahl eine Nummer und keine Menge.
NUMMER_DAVOR = re.compile(
    r"(?:ISO|DIN|EN|IEC|VDI|VDE|ASTM|SAE|IEEE|Nr\.|Nummer|PLZ|Postfach|Tel\.|Fax"
    r"|Abschnitt|Kapitel|Kap\.|Abb\.|Tab\.|Gl\.|Anhang|Version|Vers\.)"
    r"[\s~/:A-Z0-9-]*$")
AUSNAHMEN = {
    "9.4": lambda vorher: NUMMER_DAVOR.search(vorher) is not None,
    "11.2": lambda vorher: NUMMER_DAVOR.search(vorher) is not None,
    "11.4": lambda vorher: NUMMER_DAVOR.search(vorher) is not None,
}

UEBERSCHRIFT = re.compile(r"^\s*=+\s+(.*?)\s*$")
DATUM_ISO = re.compile(r"\b[12][0-9]{3}-[01][0-9]-[0-3][0-9]\b")
DATUM_DE = re.compile(r"\b[0-3]?[0-9]\.[01]?[0-9]\.[12][0-9]{3}\b")


def sprache():
    """Sprache der Arbeit aus angaben.typ; DIN 5008 gilt fuer deutschen Text."""
    for ordner in ("inhalt", "inhalt-vorlage"):
        pfad = os.path.join(WURZEL, ordner, "angaben.typ")
        if os.path.isfile(pfad):
            m = re.search(r'sprache:\s*"([a-z]+)"', open(pfad, encoding="utf-8").read())
            return m.group(1) if m else "de"
    return "de"


def dateien(argumente):
    if not argumente:
        ordner = "inhalt" if os.path.isdir(os.path.join(WURZEL, "inhalt")) else "inhalt-vorlage"
        argumente = [os.path.join(WURZEL, ordner)]
    for a in argumente:
        if os.path.isfile(a):
            yield a
            continue
        for wurzel, unter, namen in os.walk(a):
            unter[:] = sorted(u for u in unter if u not in ("build", ".git"))
            for n in sorted(namen):
                if n.endswith(".typ"):
                    yield os.path.join(wurzel, n)


def pruefe(pfad):
    text = open(pfad, encoding="utf-8").read()
    maske = Maske(text)
    sichtbar = maske.ergebnis()
    befunde = []
    for nr, zeile in enumerate(sichtbar.split("\n"), start=1):
        if nr in maske.stumm or not zeile.strip(X + " \t"):
            continue
        for abschnitt, muster, meldung in REGELN:
            for m in muster.finditer(zeile):
                ausnahme = AUSNAHMEN.get(abschnitt)
                vorher = zeile[max(0, m.start() - 16):m.start()].replace(X, "")
                if ausnahme and ausnahme(vorher):
                    continue
                befunde.append((nr, m.start() + 1, abschnitt, meldung,
                                zeile[max(0, m.start() - 12):m.end() + 12]))
        u = UEBERSCHRIFT.match(zeile)
        if u and u.group(1).rstrip(X + " ").endswith(".") \
                and not re.search(r"\b(?:usw|etc|bzw|Co|Nr|vs)\.$", u.group(1).rstrip(X + " ")):
            befunde.append((nr, 1, "17.2", "am Ende einer Ueberschrift steht kein Punkt",
                            u.group(1)[-30:]))
    iso = DATUM_ISO.search(sichtbar) is not None
    de = DATUM_DE.search(sichtbar) is not None
    return befunde, iso, de


def main():
    try:
        sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    except AttributeError:
        pass
    argumente = [a for a in sys.argv[1:] if not a.startswith("--")]
    streng = "--streng" in sys.argv

    print("DIN-5008-Pruefung der Quelltexte")
    if sprache() != "de":
        print("  Die Arbeit ist nicht deutsch (sprache in angaben.typ) - uebersprungen.")
        return 0

    gesamt = 0
    iso_dateien, de_dateien = [], []
    for pfad in dateien(argumente):
        befunde, iso, de = pruefe(pfad)
        try:
            name = os.path.relpath(pfad, WURZEL).replace("\\", "/")
        except ValueError:  # anderes Laufwerk unter Windows
            name = pfad
        if iso:
            iso_dateien.append(name)
        if de:
            de_dateien.append(name)
        if not befunde:
            continue
        print("\n  %s" % name)
        for nr, sp, abschnitt, meldung, stelle in befunde:
            stelle = re.sub(X + "+", " ", stelle).strip()
            print("    %4d:%-3d [%s] %s\n             %s" % (nr, sp, abschnitt, meldung, stelle))
        gesamt += len(befunde)
    if iso_dateien and de_dateien:
        gesamt += 1
        print("\n  [11.4] Datum teils als 2020-12-04 (%s), teils als 04.12.2020 (%s) -"
              " eine Form fuer die ganze Arbeit waehlen."
              % (", ".join(iso_dateien[:3]), ", ".join(de_dateien[:3])))

    if gesamt == 0:
        print("\n  Keine Auffaelligkeiten.")
    else:
        print("\n%d Hinweis(e). Keiner davon ist ein Abbruchgrund; eine unbegruendete "
              "Meldung schaltet\n\"// din5008: aus\" am Zeilenende ab." % gesamt)
    return 1 if (streng and gesamt) else 0


if __name__ == "__main__":
    sys.exit(main())
