# Superstore Sales Analytics & Profit Prediction

An end-to-end Data Analytics and Machine Learning project that explores retail sales performance, identifies profit and loss patterns, and predicts transaction-level profit using Python and Scikit-learn.

## Project Overview

Retail businesses need to understand which products, discounts, and regions contribute to profitability. This project analyzes a Superstore retail dataset and develops a machine learning model to predict profit for individual order-line transactions.

## Objectives

- Analyze sales, profit, discounts, products, categories, and regional performance.
- Identify loss-making transactions and patterns associated with low profitability.
- Clean and prepare data for machine learning.
- Compare regression models and evaluate their performance on unseen orders.
- Prepare and visualize insights in an interactive Power BI dashboard.

## Technology Stack

- **Python** — data analysis and model development
- **Pandas, NumPy** — data manipulation
- **Matplotlib, Seaborn** — exploratory data visualization
- **Scikit-learn** — preprocessing, model training, and evaluation
- **Joblib** — saving the trained model
- **Power BI** — interactive business intelligence dashboard (`dashboard/Superstore_Dashboard.pbix`)
- **SQL** — PostgreSQL / ANSI SQL schema and analytical business queries (`sql/`)

## Project Structure

```text
superstore-sales-analytics/
├── data/
│   ├── Sample - Superstore.csv
│   └── superstore_cleaned.csv
├── models/
│   ├── random_forest_profit_model.joblib
│   └── evaluation_metrics.json
├── notebooks/
│   └── 01_dataset_inspection.ipynb
|   └── 02_regression_model.ipynb
├── dashboard/
│   └── Superstore_Dashboard.pbix
├── sql/
│   ├── 01_schema_and_load.sql
│   └── 02_business_analysis.sql
├── app/
├── README.md
├── requirements.txt
└── .gitignore
```

## Data Preparation and Analysis

The original dataset contains 9,994 order-line records. Data preparation included:

- Checking missing values and duplicate records.
- Converting order and shipping dates to datetime.
- Calculating shipping duration.
- Creating year, month, quarter, and profit-margin features.
- Examining sales, discounts, profit, regional, customer-segment, seasonal/quarterly, and product-level performance.
- Preserving negative-profit transactions because they represent genuine business losses.

## Machine Learning

**Problem type:** Supervised regression.

**Target variable:** `Profit`

The model uses features available at the intended prediction time, including sales, quantity, discount, shipping mode, customer segment, region, product category, sub-category, and order date features.

The initial experiments compared a mean baseline, linear regression, and Random Forest variants. A final Random Forest pipeline was evaluated using an order-grouped train/test split so that records belonging to the same order did not appear in both sets.

### Final test results

| Metric | Random Forest | Mean baseline |
| --- | --- | --- |
| MAE | 18.56 | 66.33 |
| RMSE | 82.84 | 232.27 |
| R² | 0.873 | -0.001 |

The Random Forest reduced test MAE by approximately 72% and RMSE by approximately 64% compared with the mean baseline.

*These metrics describe the current held-out test set; performance on other datasets may differ.*

### Loss Detection Diagnostic

A transaction was flagged as a potential loss when its predicted profit was negative.

| Metric | Result |
| --- | --- |
| Accuracy | 94.84% |
| Loss precision | 87.61% |
| Loss recall | 83.06% |
| Loss F1-score | 84.99% |

These classification metrics are derived from the regression model's predictions. They do not represent a separately trained classification model.

## Key Business Insights

- Technology had the highest total profit among the three product categories in the analyzed dataset.
- The Central region had a lower aggregate profit margin than the other regions.
- Tables and Bookcases showed negative aggregate profit.
- High discounts were associated with substantial losses for several product groups, particularly Machines.
- Sales and discount were important predictive features in the fitted models.

These are observed dataset patterns, not proof that a factor independently causes a change in profit.

## Power BI Dashboard

An interactive Power BI report is included at `dashboard/Superstore_Dashboard.pbix` for business reporting and exploration.

## SQL Analysis

Analytical SQL scripts are provided in `sql/`:

- `sql/01_schema_and_load.sql` — creates the `superstore_sales` table, analytical indexes, and data import commands for `data/superstore_cleaned.csv`.
- `sql/02_business_analysis.sql` — 12 analytical queries covering executive KPIs, yearly/quarterly/monthly seasonality, MoM growth with window functions, regional and state profitability, category/sub-category margins, discount loss risk, customer segment performance, top customers, and shipping modes.

## Future Enhancements

- Add exported Power BI dashboard screenshots for quick GitHub preview.
- Connect the Power BI dashboard directly to the SQL database for automated refreshes.
- Develop a user-facing profit prediction application.
- Improve model evaluation and analyze prediction errors across product groups.
- Add automated tests and reproducible training scripts.

## How to Run

1. Clone or download the project.
2. Create and activate a Python virtual environment.
3. Install dependencies from `requirements.txt`.
4. Open the analysis notebook in Jupyter.
5. Confirm the dataset paths and run the notebook cells in order.

The saved model can be loaded for inference using Joblib once the required dependencies and feature schema are available.

## Limitations

This project uses a historical retail dataset. The learned patterns may not generalize to other businesses, periods, pricing policies, or product mixes. The model should be validated on relevant operational data before being used for real pricing or business decisions.
