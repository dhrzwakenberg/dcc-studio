#!/bin/bash
# DCC Studio bijwerken vanaf de ingestelde origin en het paneel herstarten.
# Doe dit niet tijdens een vlucht: bij het herstarten landen de drones.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"

if ! remote=$(git remote get-url origin 2>/dev/null); then
    echo "Geen origin ingesteld. Gebruik een checkout van de goedgekeurde DCC Studio-repository." >&2
    exit 1
fi
case "${remote,,}" in
    *github.com[:/]basdijkstra1/crazyfliedronecoding*)
        echo "Origin verwijst naar de oorspronkelijke bron. Gebruik de DCC Studio-repository." >&2
        exit 1 ;;
esac
if [ "$(git branch --show-current)" != main ]; then
    echo "Wissel naar de DCC Studio-hoofdbranch (main) voor een update." >&2
    exit 1
fi
if [ -n "$(git status --porcelain --untracked-files=no)" ]; then
    echo "Er zijn lokale wijzigingen. Controleer deze met git status voordat je bijwerkt." >&2
    exit 1
fi
if [ ! -x .venv/bin/python ]; then
    echo "Geen .venv gevonden. Installeer eerst de Python-omgeving." >&2
    exit 1
fi

echo "==> Nieuwste versie ophalen"
git fetch origin main
git merge --ff-only FETCH_HEAD

echo "==> Python-pakketten bijwerken"
.venv/bin/python -m pip install -q -r requirements.txt

if ! command -v wmctrl >/dev/null 2>&1; then
    echo "==> wmctrl installeren (voor volledig scherm)"
    sudo apt-get install -y wmctrl || echo "wmctrl installeren mislukt; het paneel gaat dan in kioskmodus of op de eerste klik naar volledig scherm."
fi

if systemctl list-unit-files crazyflie-panel.service 2>/dev/null | grep -q crazyflie-panel; then
    echo "==> Paneel herstarten (vraagt om sudo)"
    sudo systemctl restart crazyflie-panel
    echo "Klaar. Versie: $(git log -1 --format='%h %s')"
else
    echo "Klaar. Start het paneel opnieuw met het icoon. Versie: $(git log -1 --format='%h %s')"
fi
