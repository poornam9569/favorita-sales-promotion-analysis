# Favorita Sales: Promotions, Product Family & Daily Sales

**Name / Roll No:** Poornam Jaiswal, 26PGDM146

## Business question
How do promotional activity, product family, store characteristics and transaction volume influence daily sales at Corporación Favorita, and does the relationship between promotion and sales vary across product families?

## Dataset
Kaggle competition data: [Store Sales - Time Series Forecasting](https://www.kaggle.com/competitions/store-sales-time-series-forecasting) (Corporación Favorita, Ecuador).
Tables used: train (daily sales by store and product family, with number of items on promotion), stores (city, state, type, cluster), transactions, oil prices and holidays.

## Approach
- **Period:** Jan 2016 to Jul 2017. Promotion data is empty in 2013 and sparse in 2014-15, so earlier years were not used.
- **Unit of analysis:** store × product family × month (average daily values), to avoid 3 million autocorrelated daily rows.
- **Families:** GROCERY I, BEVERAGES, DAIRY, BREAD/BAKERY, CLEANING, POULTRY.
- **Cleaning:** 114 store-family-months with no sales and no transaction record were dropped, leaving 6,042 rows.
- **Outcome variable:** log of average daily sales (sales are right-skewed).
- **Predictors:** average promoted items, average daily transactions (in thousands), oil price, number of national holiday days, product family and store type.

## Python analysis
Notebook: `Python_DAP.ipynb` (also on Kaggle, see Links). It covers descriptive statistics, EDA (missing values, outliers), visualisations, Model 1 (no interaction), Model 2 (promotion × family interaction), model comparison and diagnostics.

| Measure | Model 1 (no interaction) | Model 2 (with interaction) |
|---|---|---|
| R² | 0.9099 | 0.9200 |
| Adj. R² | 0.9097 | 0.9197 |
| AIC | 4491.70 | 3784.84 |
| BIC | 4585.59 | 3912.26 |
| Hold-out RMSE (log) | 0.3582 | 0.3387 |
| Hold-out RMSE (units) | 997.99 | 869.95 |

A nested-model F-test also favours Model 2 (F = 151.75, p < 0.001).

## SQL analysis
Files are in the `sql/` folder (run in [sqliteonline.com](https://sqliteonline.com)):
1. `setup_tables_sqliteonline.sql` creates and loads 5 tables: stores, sales_monthly, transactions_monthly, oil_monthly, holidays_monthly.
2. `run_queries_sqliteonline.sql` holds 14 queries (joins, GROUP BY, HAVING, CASE WHEN, CTEs, window functions LAG and RANK).
3. The SQL output document contains the query outputs, business interpretations and a query register.

## Key findings
- **Transactions have the strongest link with sales.** In Model 1, each extra 1,000 daily transactions goes with about 66% higher average daily sales (b = 0.5093, p < 0.001). Transactions are partly an outcome of sales, so this link is partly mechanical.
- **Promotion is positively associated with sales.** Each extra promoted item per day goes with about 0.2% higher sales (Model 1, b = 0.0020, p < 0.001). In the SQL analysis, average daily sales rise from 526.2 (under 5 promoted items per day) to 5,158.0 (50+ items), but large families receive the most promotion, so this is not proof of cause.
- **The promotion effect differs by family (Model 2).** Per extra promoted item: POULTRY about 16.0%, BREAD/BAKERY 0.80%, DAIRY 0.34%, CLEANING 0.34%, BEVERAGES 0.25% and GROCERY I 0.12%. The POULTRY figure rests on very low promotion levels (only 2 high-promotion rows in SQL), so it should be read with caution.
- **Store type matters.** Type C stores sell about 32% less than type A after controlling for other variables (b = -0.3887), which matches the SQL result (type A 3,698.8 vs type C 1,057.3 average daily sales).
- **Model 2 is preferred.** It has higher adjusted R² (0.9197 vs 0.9097), lower AIC (3784.84 vs 4491.70) and BIC, lower hold-out RMSE (869.95 vs 997.99 units) and a significant F-test (p < 0.001).
- **Managerial implication.** Promotion budgets should be set family by family, not as one rule for all products, and type C stores need separate attention.

## Limitations
- Findings show association, not causation.
- Promotions may be placed on products that already sell well.
- Transactions are partly an outcome of sales.
- Only 6 families are covered, and monthly averages hide daily patterns.
- Oil and holiday results rest on only 19 months of data.

## Repository structure
```
├── README.md
├── Python_DAP.ipynb
├── sql/        (setup script, queries, SQL output document)
├── data/csv/   (aggregated monthly CSV files)
└── outputs/    (charts and model output tables)
```

## Links
- Kaggle notebook: https://www.kaggle.com/code/poornam004/favorita-sales-promotions-product-family

## AI use declaration
I used an AI assistant (Claude by Anthropic) during this assignment, with my instructor's permission. AI helped with the following:
- Suggesting the business question and the analysis design (period, unit of analysis, product families).
- Generating the starter Python code (data preparation, EDA, charts, Model 1, Model 2 and model comparison) and the SQL setup script and queries.
- Preparing the aggregated CSV files used in the SQL part.
- Drafting the wording of the interpretations, query register and README.
- Step-by-step guidance on using Google Colab, sqliteonline.com, GitHub and Kaggle.

I ran all the code myself in Google Colab, Kaggle and sqliteonline.com, and the outputs, charts and screenshots in this repository come from my own runs. I reviewed the results and I am able to explain the code and the findings.
