# Analyse statistique des ventes avec R

Projet d’analyse exploratoire de données commerciales : préparation des données, statistiques descriptives, visualisations et tests statistiques pour étudier les ventes par région, produit et vendeur.

## Données

Le fichier `donnees_ventes.csv` contient **1 000 observations** et sept colonnes, séparées par des points-virgules :

| Colonne | Description |
| --- | --- |
| `Vendeur` | Vendeur associé à la vente |
| `Region` | Région de vente |
| `Produit` | Produit vendu |
| `Quantite` | Nombre d’unités vendues |
| `PrixUnitaire` | Prix d’une unité |
| `MontantVente` | Montant de la vente enregistré |
| `DateVente` | Date de la vente |

Le script calcule également `Chiffre_affaires = PrixUnitaire × Quantite`. La provenance et la devise du jeu de données ne sont pas précisées dans les fichiers fournis.

## Analyses réalisées

- Détection des valeurs aberrantes par boxplots et méthode de l’écart interquartile, puis imputation médiane du montant des ventes.
- Vérification des valeurs manquantes et des doublons.
- Statistiques univariées : moyenne, médiane, variance, écart-type, quartiles, étendue, asymétrie et aplatissement.
- Visualisations : histogrammes, diagrammes en barres, camembert, nuage de points, boxplots et mosaïque.
- Analyse bivariée : test de Shapiro-Wilk, corrélation de Spearman, comparaison du chiffre d’affaires entre régions avec Wilcoxon ou Kruskal-Wallis, et test du khi-deux entre produit et région.
- Synthèse des ventes par région et produit.

Les tests de comparaison utilisent la variable `Chiffre_affaires`, calculée à partir de la quantité et du prix. L’imputation de `MontantVente` ne modifie pas cette variable calculée.

## Installation et exécution

Installer **R** et, pour l’exécution interactive, **RStudio** ou une autre interface R disposant d’un visualiseur de données.

```r
install.packages(c("Hmisc", "VIM", "digest", "zoo", "e1071"))
```

1. Télécharger ou cloner le dépôt.
2. Ouvrir `Projet-ventes.R` dans RStudio.
3. Exécuter le script, ou utiliser :

```r
source("Projet-ventes.R", encoding = "UTF-8")
```

4. Dans la fenêtre de sélection ouverte par `file.choose()`, choisir `donnees_ventes.csv`.
5. Consulter les résultats dans la console, le visualiseur et le panneau des graphiques.

Le script contient des appels à `install.packages()` et requiert donc une connexion Internet lors de cette étape. Il utilise aussi `file.choose()` et `View()` : son exécution est prévue dans une session interactive.

## Fichiers

| Fichier | Contenu |
| --- | --- |
| `Projet-ventes.R` | Script R de préparation et d’analyse |
| `donnees_ventes.csv` | Jeu de données |
| `Analyse_Statistiques_Rapport.pdf` | Rapport d’analyse fourni |
| `projet-analyse-statistiques-ventes.pdf` | Document de présentation du projet fourni |

## Notes de reproductibilité

Les versions des dépendances ne sont pas verrouillées. Les interprétations commentées dans le script et le rapport sont celles du projet fourni ; elles n’ont pas été validées par une nouvelle exécution lors de la préparation du dépôt.

Deux corrections de préparation sont intégrées : installation du package `e1071` utilisé par le script et correction du nom de variable de l’histogramme du chiffre d’affaires (`Chiffre_affaires`).
