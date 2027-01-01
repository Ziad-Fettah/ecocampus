#!/usr/bin/env bash
# rapport.sh : rapport Markdown de consommation du campus
# Usage : ./rapport.sh DOSSIER [SEUIL_KWH]
set -euo pipefail

DOSSIER="${1:-}"
SEUIL="${2:-600}"

# 1. Vérifications : un dossier contenant au moins un .csv
shopt -s nullglob
FICHIERS=("$DOSSIER"/*.csv)
if [ -z "$DOSSIER" ] || [ ${#FICHIERS[@]} -eq 0 ]; then
    echo "Usage : $0 DOSSIER [SEUIL_KWH]" >&2
    echo "Erreur : aucun fichier .csv dans « $DOSSIER »." >&2
    exit 2
fi

# Toutes les lignes de données, sans les en-têtes
donnees() {
    tail -q -n +2 "${FICHIERS[@]}"
}

# 2. Rapport Markdown
echo "# Rapport ÉcoCampus"
echo
echo "Données : ${#FICHIERS[@]} fichier(s) dans \`$DOSSIER\` – seuil d'alerte : $SEUIL kWh."
echo

echo "## Totaux par mois"
echo
echo "| Mois | Électricité (kWh) | Eau (m³) |"
echo "|---|---|---|"
donnees | awk -F';' '{m = substr($1, 1, 7); kwh[m] += $3; eau[m] += $4}
    END {for (m in kwh) printf "| %s | %d | %d |\n", m, kwh[m], eau[m]}' | sort
echo

echo "## Électricité par bâtiment"
echo
echo "| Bâtiment | Électricité (kWh) |"
echo "|---|---|"
donnees | awk -F';' '{kwh[$2] += $3}
    END {for (b in kwh) printf "| %s | %d |\n", b, kwh[b]}' | sort -t'|' -k3 -rn
echo

echo "## Relevés au-dessus de $SEUIL kWh"
echo
ALERTES=$(donnees | awk -F';' -v s="$SEUIL" '$3 > s {printf "| %s | %s | %d |\n", $1, $2, $3}' | sort)
if [ -z "$ALERTES" ]; then
    echo "Aucun relevé ne dépasse le seuil."
else
    echo "| Date | Bâtiment | Électricité (kWh) |"
    echo "|---|---|---|"
    echo "$ALERTES"
fi
