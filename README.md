# Favorita Sales: Promotions, Product Family & Daily Sales

**Name / Roll No:** Poornam Jaiswal, 26PGDM146

## Business question
How do promotional activity, product family, store characteristics and transaction volume influence daily sales at Corporación Favorita, and does the relationship between promotion and sales vary across product families?

## Dataset
Kaggle competition data: [Store Sales - Time Series Forecasting](https://www.kaggle.com/competitions/store-sales-time-series-forecasting) (Corporación Favorita, Ecuador). Tables used: train (daily sales by store and product family), stores, transactions, oil prices and holidays.

## Approach
- **Period:** Jan 2016 to Jul 2017. Promotion data is empty in 2013 and sparse in 2014-15.
- **Unit of analysis:** store × product family × month (average daily values), to avoid 3 million autocorrelated daily rows.
- **Families:** GROCERY I, BEVERAGES, DAIRY, BREAD/BAKERY, CLEANING, POULTRY.
- **Cleaning:** 114 store-family-months dropped (no sales and no transaction record), leaving 6,042 rows.
- **Outcome:** log of average daily sales.

## Python analysis
Notebook: `Python_DAP.ipynb`. Includes descriptive statistics, EDA (missing values, outliers), visualisations, Model 1 (no interaction), Model 2 (promotion × family interaction) and model comparison.

| Measure | Model 1 | Model 2 |
|---|---|---|
| Adj. R² | 0.9097 | 0.9197 |
| AIC | 4491.70 | 3784.84 |
| BIC | 4585.59 | 3912.26 |
| Hold-out RMSE (units) | 997.99 | 869.95 |

The F-test favours Model 2 (F = 151.75, p < 0.001).

## SQL analysis
Files are in `sql/`. Run `setup_tables_sqliteonline.sql` first (creates 5 tables), then run the 14 queries in `run_queries_sqliteonline.sql` in sqliteonline.com. Query outputs and interpretations are in the SQL document in the same folder.

## Key findings
- [Write 3 to 5 findings in your own words with your numbers, e.g. transactions and promotion are positively linked with sales.]
- [Promotion effect differs by family: largest for POULTRY, smallest for GROCERY I.]
- [Model 2 fits better than Model 1 on all measures.]

## Limitations
Findings show association, not causation. Only 6 families are covered, monthly averages hide daily patterns, and promotions may be placed on products that already sell well.

## Repository structure
```
├── Python_DAP.ipynb
├── sql/        (setup script, queries, output document)
├── data/csv/   (aggregated monthly CSV files)
└── outputs/    (charts and model output tables)
```

## Links
- Kaggle notebook: [add link here]

## AI use declaration
[Write which tasks AI helped with, e.g. generating starter code and explanations, and that sir permitted AI use.]
