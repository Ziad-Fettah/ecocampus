# ÉcoCampus – le rapport qui se publie tout seul

Projet du module **Initiation à DevOps** (Licence BDIA, EST Salé, 2026–2027).

Le campus relève chaque jour l'électricité (kWh) et l'eau (m³) de cinq bâtiments.
Quand un nouveau fichier de données arrive, **une seule commande** calcule le rapport
mensuel, l'enregistre dans Git et le publie sur GitHub : [RAPPORT.md](RAPPORT.md).

## Structure du dépôt

| Chemin | Rôle |
|---|---|
| `donnees/` | Un fichier CSV par mois (`AAAA-MM.csv`, séparateur `;`) |
| `scripts/rapport.sh` | Calcule le rapport Markdown à partir des CSV |
| `scripts/publier.sh` | Génère `RAPPORT.md`, fait un commit daté et le pousse |
| `seuil.conf` | Seuil d'alerte en kWh (`seuil_kwh=600`) |
| `RAPPORT.md` | Dernier rapport publié (généré, ne pas modifier à la main) |

Format des données : `date;batiment;kwh;eau_m3`

## Utilisation

```bash
# Afficher le rapport (seuil facultatif, 600 kWh par défaut)
./scripts/rapport.sh donnees 600

# Générer et publier le rapport
./scripts/publier.sh
```

Pour ajouter un mois, il suffit de déposer son fichier CSV dans `donnees/`
puis de lancer `publier.sh`. Aucun script n'est à modifier.

| Code de retour | `rapport.sh` | `publier.sh` |
|---|---|---|
| 0 | Rapport produit | Rapport publié, ou rien à publier |
| 1 | – | Échec de l'envoi vers GitHub |
| 2 | Aucun fichier `.csv` dans le dossier | Seuil absent de `seuil.conf` |

## Publication automatique

Ligne crontab pour publier tous les lundis à 7 h :

    0 7 * * 1 /home/sscar/devops/ecocampus/scripts/publier.sh >> /home/sscar/publier.log 2>&1

## Équipe

- Ziad Fettah
- Adil Jeddi
- Mostafa Otky
