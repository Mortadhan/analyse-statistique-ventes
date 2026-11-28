# Sales Statistical Analysis with R

An exploratory analysis of **1,000 sales records**, covering data preparation, descriptive statistics, visualizations, and statistical tests to understand sales across regions, products, and sellers.

## What the project does

- Detects outliers using boxplots and the interquartile range (IQR).
- Replaces flagged sales amounts with missing values and imputes the median.
- Checks missing values and duplicate rows.
- Calculates revenue as `UnitPrice * Quantity`.
- Summarizes numeric distributions using mean, median, variance, standard deviation, quartiles, range, skewness, and kurtosis.
- Visualizes sellers, regions, products, unit prices, quantities, and revenue.
- Applies Shapiro-Wilk, Spearman correlation, Wilcoxon or Kruskal-Wallis, and chi-squared tests.
- Produces grouped revenue summaries for business interpretation.

## Dataset

`donnees_ventes.csv` contains 1,000 rows and seven columns. Fields are separated by semicolons.

| Column | Meaning |
| --- | --- |
| `Seller` | Seller associated with the transaction |
| `Region` | North, South, East, or West |
| `Product` | Product_A, Product_B, or Product_C |
| `Quantity` | Number of units sold |
| `UnitPrice` | Price per unit |
| `SalesAmount` | Recorded transaction amount |
| `SaleDate` | Transaction date |

The script also creates `Revenue = UnitPrice * Quantity`. Imputing `SalesAmount` does not change this separately derived revenue variable. The source files do not specify the dataset's provenance or currency.

The dataset headers and category labels have been translated to English. Numeric values, dates, seller names, and row order are unchanged. Original filenames are retained so existing file links remain useful.

## Requirements

Install R and an interactive development environment such as RStudio. Install the project packages:

```r
install.packages(c("Hmisc", "VIM", "digest", "zoo", "e1071"))
```

Dependency versions are not locked. The script includes package installation commands and requires Internet access for that step.

## Run the analysis

1. Download or clone the repository.
2. Open `Projet-ventes.R` in RStudio.
3. Run the script, or execute:

```r
source("Projet-ventes.R", encoding = "UTF-8")
```

4. When the file picker opens, select the English version of `donnees_ventes.csv` included in this repository.
5. Read the console results and inspect the data viewer and plots.

The script uses `file.choose()` and `View()`, so it is intended for an interactive session.

## Repository files

| File | Contents |
| --- | --- |
| `Projet-ventes.R` | R analysis with English comments, variable names, console labels, and chart titles |
| `donnees_ventes.csv` | Dataset with English headers and category labels |
| `Analyse_Statistiques_Rapport.pdf` | Reformatted English edition of the supplied analysis report |
| `projet-analyse-statistiques-ventes.pdf` | English edition of the supplied project brief |
| `.gitignore` | Local R session files and generated-file exclusions |

## Interpretation and reproducibility

The report is an English adaptation of the supplied document. It preserves source authorship and reported numerical tables; these figures have not been validated by rerunning R and may differ from the included dataset. Original screenshots are replaced by English explanations and reproducible code references.

Use current script outputs for conclusions. Revenue is not profit, a non-significant test does not prove equality or independence, and the association between quantity and calculated revenue does not establish causality. Multivariate analysis and forecasting are possible extensions, not implemented features.

Preparation corrections include installing `e1071` and fixing the revenue histogram's variable name. The English conversion keeps the analysis methods and the underlying numeric dataset unchanged.
