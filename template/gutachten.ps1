# Baut die Gutachterfassung: DIN A4, Deckblatt "vorgelegte Dissertation",
# ohne Umschlag. Aufruf aus dem Wurzelordner:
#     .\template\gutachten.ps1
#
# In inhalt\ muss dafuer nichts umgestellt werden - weggelassen und ergaenzt
# wird automatisch (docs\ANLEITUNG.md, Abschnitt 4.1).
#
# Ergebnis
#   build\Gutachterversion\dissertation.pdf   doppelseitig, zum Drucken und
#                                             als PDF fuer das Pruefungsamt
#   build\Gutachterversion\Anlagen\          die separaten Anlagen zum Antrag
#
# Die Arbeit selbst ist bewusst nur eine Datei: So stimmen die Seitenzahlen im gedruckten
# Exemplar und im PDF ueberein.

$ErrorActionPreference = "Stop"
function Invoke-Schritt($befehl) {
  & $befehl
  if ($LASTEXITCODE -ne 0) { Write-Host "`nAbgebrochen." -ForegroundColor Red; exit 1 }
}

$wurzel = Split-Path $PSScriptRoot -Parent
$inhalt = if (Test-Path "$wurzel\inhalt") { "inhalt" } else { "inhalt-vorlage" }
Push-Location "$wurzel\$inhalt"
try {
  foreach ($o in "build", "..\build\Gutachterversion") {
    if (-not (Test-Path $o)) { New-Item -ItemType Directory $o | Out-Null }
  }
  $ziel = "../build/Gutachterversion/dissertation.pdf"
  $werkzeuge = "../template/innenteil/tools"

  Write-Host "Satz der Gutachterfassung (doppelseitig, RGB) ..."
  Invoke-Schritt { typst compile --root .. --input inhalt=$inhalt --input fassung=eingereicht --input ausgabe=druck --input farbraum=rgb main.typ build/_satz-gutachten.pdf }

  Write-Host "Auf DIN A4 bringen ..."
  Invoke-Schritt { python "$werkzeuge/a4_datei.py" build/_satz-gutachten.pdf $ziel }

  Write-Host ""
  python "$werkzeuge/umbruch_pruefen.py" build/_satz-gutachten.pdf 1.2
  Write-Host ""
  python "$werkzeuge/tuhh_pruefen.py" $ziel eingereicht
  $beanstandet = $LASTEXITCODE -ne 0
  Write-Host ""
  python "$werkzeuge/abgabe_pruefen.py" $ziel eingereicht
  $beanstandet = $beanstandet -or $LASTEXITCODE -ne 0
  Write-Host ""
  python "$werkzeuge/anlagen.py" ../build/Gutachterversion/Anlagen
  $beanstandet = $beanstandet -or $LASTEXITCODE -ne 0
} finally { Pop-Location }

if ($beanstandet) {
  Write-Host "`nGebaut, aber noch nicht abgabereif - siehe [!!] oben: build\Gutachterversion\dissertation.pdf" -ForegroundColor Yellow
  exit 1
}
Write-Host "`nFertig: build\Gutachterversion\dissertation.pdf" -ForegroundColor Green
