#!/usr/bin/env bash
# Holt eine neuere Fassung der Vorlage in deine Dissertation (macOS/Linux).
# Aufruf aus dem Wurzelordner:
#     ./template/aktualisieren.sh                   # neueste Release-Version
#     ./template/aktualisieren.sh v1.2.0            # eine bestimmte Version
#     ./template/aktualisieren.sh main              # aktueller Entwicklungsstand
#     ./template/aktualisieren.sh v1.2.0 --erzwingen
#
# Erklaerung: siehe aktualisieren.ps1 - beide Skripte tun dasselbe.

set -euo pipefail

# Alles steckt in main(): Bash liest das Skript sonst zeilenweise nach, und das
# Update ersetzt unterwegs auch diese Datei.
main() {
url="${VORLAGE_URL:-https://github.com/ISEM-TUHH/dissertationsvorlage.git}"
vorlagenpfade=(template inhalt-vorlage docs README.md LICENSE NOTICE
               .editorconfig .gitattributes .gitignore)
standdatei=".vorlage-stand"

stand=""; erzwingen=0
for a in "$@"; do
    case "$a" in
        --erzwingen) erzwingen=1 ;;
        *) stand="$a" ;;
    esac
done

abbruch() { printf '\n%s\n' "$1" >&2; exit 1; }
cd "$(dirname "$0")/.."

# --- Vorbedingungen -------------------------------------------------------
if git remote get-url origin 2>/dev/null | grep -qi "ISEM-TUHH/dissertationsvorlage"; then
    abbruch "Das hier ist die Vorlage selbst. Das Skript ist fuer dein Dissertations-Repositorium."
fi
if [ -n "$(git status --porcelain)" ]; then
    abbruch "Es gibt ungesicherte Aenderungen. Erst committen (oder 'git stash'), dann erneut aufrufen."
fi

# Die Dissertation gehoert in ein privates Repositorium. Pruefen, sofern gh da ist.
if command -v gh >/dev/null 2>&1; then
    if [ "$(gh repo view --json visibility --jq .visibility 2>/dev/null || true)" = "PUBLIC" ]; then
        echo ""
        echo "ACHTUNG: Dein Repositorium ist OEFFENTLICH. Jeder kann deine Dissertation lesen."
        echo "Auf GitHub umstellen: Settings > General > Danger Zone > Change visibility > Private"
    fi
fi

# --- Vorlage holen ----------------------------------------------------------
git remote | grep -qx vorlage || git remote add vorlage "$url"
echo "Hole die Vorlage ..."
# Tags der Vorlage landen unter vorlage/..., damit sie deine eigenen nicht stoeren.
git fetch -q --no-tags vorlage "+refs/heads/*:refs/remotes/vorlage/*" "+refs/tags/*:refs/tags/vorlage/*"

if [ -z "$stand" ]; then
    stand="$(git tag --list 'vorlage/v*' --sort=-v:refname | head -n 1)"
    stand="${stand#vorlage/}"
    [ -n "$stand" ] || stand="main"
fi
if git rev-parse -q --verify "refs/tags/vorlage/$stand" >/dev/null; then
    ref="refs/tags/vorlage/$stand"
elif git rev-parse -q --verify "refs/remotes/vorlage/$stand" >/dev/null; then
    ref="refs/remotes/vorlage/$stand"
else
    abbruch "Stand '$stand' gibt es in der Vorlage nicht. Versionen: git tag --list 'vorlage/*'"
fi
neu="$(git rev-parse "$ref^{commit}")"

# --- Wo stehst du gerade? -------------------------------------------------
alt=""
[ -f "$standdatei" ] && alt="$(head -n 1 "$standdatei" | tr -d '[:space:]')"
if [ -n "$alt" ] && ! git cat-file -e "$alt^{commit}" 2>/dev/null; then alt=""; fi

if [ -z "$alt" ]; then
    # Kein Stand vermerkt, etwa direkt nach "Use this template": den Commit der
    # Vorlage suchen, dessen Vorlagenteile genau deinen entsprechen.
    meins="$(git ls-tree -r HEAD -- "${vorlagenpfade[@]}")"
    for c in $(git rev-list --remotes=vorlage); do
        if [ "$(git ls-tree -r "$c" -- "${vorlagenpfade[@]}")" = "$meins" ]; then alt="$c"; break; fi
    done
    [ -z "$alt" ] || echo "Dein Repositorium entspricht der Vorlage im Stand $(git log -1 --format='%h vom %as' "$alt")."
fi

if [ "$alt" = "$neu" ]; then
    printf '\nDu bist schon auf dem Stand %s.\n' "$stand"
    exit 0
fi

if [ -n "$alt" ] && [ "$erzwingen" -eq 0 ] && git merge-base --is-ancestor "$neu" "$alt"; then
    abbruch "Stand $stand ist aelter als der, auf dem du bist. Ein Update ginge zurueck. Neuere Staende: main. Wenn du wirklich zurueck willst: --erzwingen."
fi

if [ -n "$alt" ]; then
    # Hast du selbst in den Vorlagenteilen etwas geaendert? Das ginge sonst verloren.
    eigene="$(git diff --name-only "$alt" HEAD -- "${vorlagenpfade[@]}")"
    if [ -n "$eigene" ] && [ "$erzwingen" -eq 0 ]; then
        echo ""
        echo "Du hast Dateien geaendert, die der Vorlage gehoeren:"
        printf '  %s\n' $eigene
        abbruch "Ein Update wuerde diese Aenderungen ueberschreiben. Sichere sie (am besten als Issue an die Vorlage) und rufe dann mit --erzwingen auf."
    fi
    printf '\nNeu in der Vorlage seit deinem letzten Update:\n'
    git --no-pager log --oneline --no-merges "$alt..$neu" -- "${vorlagenpfade[@]}"
else
    printf '\nErstes Update: Die Vorlagenteile werden auf %s gesetzt.\n' "$stand"
fi

# --- Ersetzen -----------------------------------------------------------------
# Erst alles entfernen, dann neu auschecken: So verschwinden auch Dateien,
# die die Vorlage inzwischen geloescht hat.
git rm -r -q --ignore-unmatch -- "${vorlagenpfade[@]}"
vorhanden=()   # ohne mapfile: macOS liefert noch Bash 3.2
while IFS= read -r p; do vorhanden+=("$p"); done < <(git ls-tree --name-only "$neu" -- "${vorlagenpfade[@]}")
[ "${#vorhanden[@]}" -eq 0 ] || git checkout "$neu" -- "${vorhanden[@]}"
printf '%s\n' "$neu" > "$standdatei"
git add -- "$standdatei"

echo ""
git --no-pager diff --cached --stat
if [ -z "$(git diff --cached --name-only)" ]; then
    printf '\nKeine Aenderungen.\n'
    exit 0
fi
git commit -q -m "Vorlage aktualisiert auf $stand" -m "dissertationsvorlage $neu"

printf '\nFertig: Vorlage auf %s.\n' "$stand"
echo "Jetzt einmal bauen und durchsehen:  ./template/bauen.sh"
echo "Was sich am Beispiel geaendert hat, steht in inhalt-vorlage/."
echo "Zuruecknehmen:                      git revert HEAD"
}

main "$@"
