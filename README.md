# HDB Resale Price Regression Analysis

**How does the relationship between flat size and resale price vary across Singapore?** I used July 2020 HDB resale transactions to build a multiple regression model in R and used residual diagnostics to decide how to improve it.

## What changed after checking the residuals?

The baseline model's errors spread out at higher fitted prices. I tested weighted least squares, then modelled log resale prices and added a floor area × region interaction. The final model's residuals showed more even spread and less curvature.

| Baseline model · resale price | Final model · log resale price |
| --- | --- |
| ![Baseline regression diagnostic plots](figures/baseline-diagnostics.png) | ![Final regression diagnostic plots](figures/final-diagnostics.png) |

## What I found

- **The relationship between floor area and price varied by region.** The floor area × region interaction had an ANOVA F-statistic of **24.08**.
- **The final model had an adjusted R² of 0.8674** on log resale prices. This is an in-sample fit statistic for the July 2020 data. The report gives no out-of-sample performance estimate.

## Explore the analysis

- [Full statistical report (PDF)](report.pdf) · Exploratory analysis, model selection, and interpretation
- [R analysis script](analysis.R) · Exploratory plots, regression models, and diagnostics

To rerun the original analysis, place the course dataset at `Data/hdb-resale-July-2020.csv` in the repository root, install the R package `stringr`, and run `Rscript analysis.R` from that directory. The exact course CSV is needed to reproduce the reported results.
