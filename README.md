# Sales Statistical Analysis with R

A reproducible analysis of **1,000 sales transactions**, with data quality checks, three charts, statistical tests, and a report generated from the executed results.

![Mean transaction revenue by region](results/figures/revenue_by_region.png)

## Verified findings

| Question | Result from the included CSV |
| --- | --- |
| Total calculated revenue | **1,333,163.76**; currency unspecified |
| Highest mean transaction revenue by region | **North: 1,397.12** |
| Highest product revenue | **Product B: 462,300.24** |
| Most units sold | **Product B: 8,989 units** |
| Highest mean transaction revenue by product | **Product C: 1,410.61** |
| Quantity-revenue association | Pearson **r = 0.6976**; Spearman **rho = 0.7219** |
| Regional comparison | Kruskal-Wallis **p = 0.3232** |
| Product-region association | Chi-squared **p = 0.3739** |

Neither group comparison rejects at 0.05. This does not prove that regions are equal or that product and region are independent. Revenue is not profit, and correlation is not causality.

## Run it

Install R, then run from the repository root:

```bash
git clone https://github.com/Mortadhan/analyse-statistique-ventes.git
cd analyse-statistique-ventes
Rscript Projet-ventes.R
```

**No RStudio, file picker, Internet connection, or third-party R packages are needed to run the analysis.** The script writes tables, charts, a cleaned-data copy, and a summary under `results/`. It never overwrites the input CSV.

Optional arguments:

```bash
Rscript Projet-ventes.R donnees_ventes.csv results
```

The tracked results were produced with R 4.5.0. The exact runtime and input checksum are recorded in [results/summary.txt](results/summary.txt). Grouped totals and correlation coefficients were independently cross-checked using Python.

## Explore the results

![Total revenue by product](results/figures/revenue_by_product.png)

![Quantity and calculated revenue](results/figures/quantity_vs_revenue.png)

- [Verified report](Analyse_Statistiques_Rapport.pdf)
- [Saved statistical tests](results/statistical_tests.csv)
- [Descriptive statistics](results/descriptive_statistics.csv)
- [Data quality checks](results/data_quality.csv)
- [Validation and corrections](VALIDATION.md)
- [Original project brief, in English](projet-analyse-statistiques-ventes.pdf)

## Dataset and method

The semicolon-separated dataset contains `Seller`, `Region`, `Product`, `Quantity`, `UnitPrice`, `SalesAmount`, and `SaleDate`. Dates span **2023-01-01 to 2025-09-26**. Its provenance and currency are unspecified.

The workflow checks missing values, duplicate records, and 1.5 x IQR outliers. Six sales-amount outliers are median-imputed into `CleanedSalesAmount`, retaining the recorded `SalesAmount`. Revenue is independently derived as `Quantity * UnitPrice`, so that imputation does not alter the revenue analysis.

Statistical methods: descriptive measures, Shapiro-Wilk normality testing, Pearson and Spearman correlation, Kruskal-Wallis regional comparison, and chi-squared product-region association. Spearman uses the asymptotic test because quantities contain ties.

## Rebuild the PDF

The statistical analysis itself uses only R. PDF rebuilding is an optional Python step:

```bash
python -m pip install reportlab
python build_report.py
```

## Attribution and scope

Original project materials credit **Rami Chatti**. That credit is retained; this repository presentation and validation do not reassign authorship. Historical report figures have been replaced with results calculated from the tracked CSV. Individual contributor roles should be added only when confirmed.

The project is exploratory. Forecasting, causal inference, cost-based profitability analysis, and multivariate modeling are possible extensions, not implemented features.

## My contribution

Data preparation, statistical analysis, visualization, interpretation, and reporting. This describes my end-to-end role; source, dataset, and collaborator credits remain in the project materials.
