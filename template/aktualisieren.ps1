# Holt eine neuere Fassung der Vorlage in deine Dissertation.
# Aufruf aus dem Wurzelordner:
#     .\template\aktualisieren.ps1                  # neueste Release-Version
#     .\template\aktualisieren.ps1 -Stand v1.2.0    # eine bestimmte Version
#     .\template\aktualisieren.ps1 -Stand main      # aktueller Entwicklungsstand
#
# Ersetzt nur die Teile, die der Vorlage gehoeren (siehe $vorlagenpfade):
# template/, inhalt-vorlage/, docs/ und einige Dateien im Wurzelordner.
# Deinen Ordner inhalt/ fasst das Skript nie an.
#
# Das Skript braucht keine gemeinsame Git-Geschichte mit der Vorlage. Es
# funktioniert also gleich, ob dein Repositorium ueber "Use this template",
# als Kopie oder als Klon entstanden ist. Am Ende steht ein Commit, den du
# mit "git revert HEAD" wieder zuruecknehmen kannst.

param(
    [string]$Stand = "",
    [switch]$Erzwingen
)

$ErrorActionPreference = "Stop"
$url = if ($env:VORLAGE_URL) { $env:VORLAGE_URL } else { "https://github.com/ISEM-TUHH/dissertationsvorlage.git" }
$vorlagenpfade = @("template", "inhalt-vorlage", "docs",
                   "README.md", "LICENSE", "NOTICE",
                   ".editorconfig", ".gitattributes", ".gitignore")
$standdatei = ".vorlage-stand"

function Abbruch($text) { Write-Host "`n$text" -ForegroundColor Red; exit 1 }
function Invoke-Git { & git @args; if ($LASTEXITCODE -ne 0) { Abbruch "git $args ist fehlgeschlagen." } }

Set-Location (Split-Path $PSScriptRoot -Parent)

# --- Vorbedingungen -------------------------------------------------------
if (git remote get-url origin 2>$null | Select-String -Quiet "ISEM-TUHH/dissertationsvorlage") {
    Abbruch "Das hier ist die Vorlage selbst. Das Skript ist fuer dein Dissertations-Repositorium."
}
if (git status --porcelain) {
    Abbruch "Es gibt ungesicherte Aenderungen. Erst committen (oder 'git stash'), dann erneut aufrufen."
}

# Die Dissertation gehoert in ein privates Repositorium. Pruefen, sofern gh da ist.
if (Get-Command gh -ErrorAction SilentlyContinue) {
    $sicht = gh repo view --json visibility --jq .visibility 2>$null
    if ($sicht -eq "PUBLIC") {
        Write-Host "`nACHTUNG: Dein Repositorium ist OEFFENTLICH. Jeder kann deine Dissertation lesen." -ForegroundColor Red
        Write-Host "Auf GitHub umstellen: Settings > General > Danger Zone > Change visibility > Private" -ForegroundColor Red
    }
}

# --- Vorlage holen ----------------------------------------------------------
if (-not (git remote | Select-String -Quiet "^vorlage$")) {
    Invoke-Git remote add vorlage $url
}
Write-Host "Hole die Vorlage ..." -ForegroundColor Cyan
# Tags der Vorlage landen unter vorlage/..., damit sie deine eigenen nicht stoeren.
Invoke-Git fetch -q --no-tags vorlage "+refs/heads/*:refs/remotes/vorlage/*" "+refs/tags/*:refs/tags/vorlage/*"

if (-not $Stand) {
    $Stand = git tag --list "vorlage/v*" --sort=-v:refname | Select-Object -First 1
    if ($Stand) { $Stand = $Stand -replace "^vorlage/", "" } else { $Stand = "main" }
}
$ref = if (git rev-parse -q --verify "refs/tags/vorlage/$Stand") { "refs/tags/vorlage/$Stand" }
       elseif (git rev-parse -q --verify "refs/remotes/vorlage/$Stand") { "refs/remotes/vorlage/$Stand" }
       else { Abbruch "Stand '$Stand' gibt es in der Vorlage nicht. Versionen: git tag --list 'vorlage/*'" }
$neu = git rev-parse "$ref^{commit}"

# --- Wo stehst du gerade? -------------------------------------------------
$alt = if (Test-Path $standdatei) { (Get-Content $standdatei -TotalCount 1).Trim() } else { "" }
if ($alt) { git cat-file -e "$alt^{commit}" 2>$null; if ($LASTEXITCODE -ne 0) { $alt = "" } }

if (-not $alt) {
    # Kein Stand vermerkt, etwa direkt nach "Use this template": den Commit der
    # Vorlage suchen, dessen Vorlagenteile genau deinen entsprechen.
    $meins = (git ls-tree -r HEAD -- $vorlagenpfade) -join "`n"
    foreach ($c in git rev-list --remotes=vorlage) {
        if (((git ls-tree -r $c -- $vorlagenpfade) -join "`n") -eq $meins) { $alt = $c; break }
    }
    if ($alt) { Write-Host "Dein Repositorium entspricht der Vorlage im Stand $(git log -1 --format='%h vom %as' $alt)." }
}

if ($alt -eq $neu) {
    Write-Host "`nDu bist schon auf dem Stand $Stand." -ForegroundColor Green
    exit 0
}

if ($alt -and -not $Erzwingen) {
    git merge-base --is-ancestor $neu $alt
    if ($LASTEXITCODE -eq 0) {
        Abbruch ("Stand $Stand ist aelter als der, auf dem du bist. Ein Update ginge zurueck. " +
                 "Neuere Staende: -Stand main. Wenn du wirklich zurueck willst: -Erzwingen.")
    }
}

if ($alt) {
    # Hast du selbst in den Vorlagenteilen etwas geaendert? Das ginge sonst verloren.
    $eigene = git diff --name-only $alt HEAD -- $vorlagenpfade
    if ($eigene -and -not $Erzwingen) {
        Write-Host "`nDu hast Dateien geaendert, die der Vorlage gehoeren:" -ForegroundColor Yellow
        $eigene | ForEach-Object { Write-Host "  $_" }
        Abbruch ("Ein Update wuerde diese Aenderungen ueberschreiben. Sichere sie (am besten als Issue " +
                 "an die Vorlage) und rufe dann mit -Erzwingen auf.")
    }
    Write-Host "`nNeu in der Vorlage seit deinem letzten Update:" -ForegroundColor Cyan
    git --no-pager log --oneline --no-merges "$alt..$neu" -- $vorlagenpfade
} else {
    Write-Host "`nErstes Update: Die Vorlagenteile werden auf $Stand gesetzt." -ForegroundColor Cyan
}

# --- Ersetzen -----------------------------------------------------------------
# Erst alles entfernen, dann neu auschecken: So verschwinden auch Dateien,
# die die Vorlage inzwischen geloescht hat.
Invoke-Git rm -r -q --ignore-unmatch -- $vorlagenpfade
$vorhanden = git ls-tree --name-only $neu -- $vorlagenpfade
if ($vorhanden) { Invoke-Git checkout $neu -- $vorhanden }
Set-Content -NoNewline -Encoding ascii $standdatei "$neu`n"
Invoke-Git add -- $standdatei

Write-Host ""
git --no-pager diff --cached --stat
if (-not (git diff --cached --name-only)) {
    Write-Host "`nKeine Aenderungen." -ForegroundColor Green
    exit 0
}
Invoke-Git commit -q -m "Vorlage aktualisiert auf $Stand" -m "dissertationsvorlage $neu"

Write-Host "`nFertig: Vorlage auf $Stand." -ForegroundColor Green
Write-Host "Jetzt einmal bauen und durchsehen:  .\template\bauen.ps1"
Write-Host "Was sich am Beispiel geaendert hat, steht in inhalt-vorlage/."
Write-Host "Zuruecknehmen:                      git revert HEAD"
