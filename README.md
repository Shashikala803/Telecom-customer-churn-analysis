# Telecom Customer Churn Analysis

Why do telecom customers leave, who is likely to leave next, and what can be done about it?
This project answers those questions on the [Telco Customer Churn dataset](https://www.kaggle.com/datasets/blastchar/telco-customer-churn) (7,043 customers, 21 attributes) using **SQL (SQLite)**, **statistical testing** and **machine learning** in Python.

**Topics:** Database Management Systems (DBMS) · Data Analysis

📄 **Full report:** [`report/Telecom_Customer_Churn_Analysis_Report.pdf`](report/Telecom_Customer_Churn_Analysis_Report.pdf) (editable Word version in the same folder)

---

## Key results

| KPI | Value |
|---|---|
| Overall churn rate | **26.54%** (1,869 of 7,043 customers) |
| Monthly revenue lost to churn | **$139,130.85** (30.50% of MRR) |
| Churners who left within 12 months | 55.5% |
| Churners on month-to-month contracts | 88.6% |
| Selected model (logistic regression) test ROC-AUC | **0.845** |
| Critical risk tier | 22.1% of customers → 54.1% of churners |

### Why customers leave

| Driver | Churn rate | Comparison |
|---|---|---|
| Month-to-month contract | 42.7% | vs. 2.8% on two-year contracts |
| Tenure 0–6 months | 52.9% | vs. 6.6% after 5+ years |
| Fibre-optic internet | 41.9% | vs. 19.0% DSL |
| Electronic-cheque payment | 45.3% | vs. 16.0% automatic payment |
| No online security (internet users) | 41.8% | vs. 14.6% with it |
| No tech support (internet users) | 41.6% | vs. 15.2% with it |

Gender (p = 0.487) and phone service (p = 0.339) have **no** significant association with churn.

<p align="center">
  <img src="outputs/figures/f02_contract.png" width="48%">
  <img src="outputs/figures/f04_tenure_rate.png" width="48%">
</p>
<p align="center">
  <img src="outputs/figures/f12_heatmap.png" width="48%">
  <img src="outputs/figures/f09_addons.png" width="48%">
</p>

### Churn-risk segments (out-of-fold logistic regression scores)

| Tier | Score | Customers | Actual churn rate | Share of all churners |
|---|---|---|---|---|
| Low | < 0.10 | 2,620 | 3.9% | 5.5% |
| Moderate | 0.10–0.30 | 1,789 | 19.4% | 18.6% |
| High | 0.30–0.50 | 1,081 | 37.6% | 21.8% |
| Critical | ≥ 0.50 | 1,553 | 65.2% | 54.1% |

<p align="center"><img src="outputs/figures/f18_tiers.png" width="70%"></p>

### Model performance (hold-out test set, n = 1,761)

| Model | Accuracy | Precision | Recall | F1 | ROC-AUC |
|---|---|---|---|---|---|
| Logistic Regression | 0.801 | 0.646 | 0.548 | 0.593 | 0.845 |
| Decision Tree (depth 4) | 0.779 | 0.605 | 0.480 | 0.535 | 0.819 |
| Random Forest | 0.797 | 0.673 | 0.458 | 0.545 | 0.846 |

## Recommendations

1. **Migrate month-to-month customers** to 12/24-month contracts with a price lock or loyalty discount.
2. **First-year onboarding programme** with check-ins at months 3, 6 and 11.
3. **Auto-pay incentive** for electronic-cheque payers.
4. **Bundle online security and tech support** into fibre plans.
5. **Investigate the fibre-optic offer** (price, quality, competition) through exit surveys.
6. **Score customers monthly** and target the High/Critical tiers through the CRM.
7. **Capture complaint and satisfaction data**, which the current dataset lacks.

## Repository structure

```
telecom-customer-churn-analysis/
├── data/
│   ├── raw/Telco-Customer-Churn.csv        # original Kaggle file
│   └── processed/
│       ├── telco_clean.csv                 # cleaned data + engineered features
│       └── risk_scores.csv                 # churn probability and risk tier per customer
├── sql/
│   ├── 01_schema.sql                       # analytical table + proposed 3NF schema
│   └── 02_analysis_queries.sql             # 8 analytical queries (GROUP BY, CASE, CTE, window function)
├── src/
│   ├── analysis.py                         # full pipeline: cleaning, SQL, statistics, models, charts
│   └── diagrams.py                         # conceptual framework and ER diagrams
├── outputs/
│   ├── figures/                            # all charts (PNG, 220 dpi)
│   └── results.json                        # every number cited in the report
├── report/
│   ├── Telecom_Customer_Churn_Analysis_Report.docx
│   └── Telecom_Customer_Churn_Analysis_Report.pdf
├── requirements.txt
└── README.md
```

## How to run

```bash
git clone https://github.com/<your-username>/telecom-customer-churn-analysis.git
cd telecom-customer-churn-analysis
pip install -r requirements.txt
python src/analysis.py      # writes data/processed/, outputs/figures/, outputs/results.json, outputs/telco.db
python src/diagrams.py      # framework and ER diagrams
```

To run the SQL directly, open `outputs/telco.db` (created by the script) in any SQLite client (e.g. DB Browser for SQLite) and execute `sql/02_analysis_queries.sql`.

All random seeds are fixed (42), so the run reproduces every figure in the report.

## Methodology

- **Data cleaning:** no nulls or duplicate IDs; `TotalCharges` had 11 blanks, all for customers with 0 months' tenure who had not churned (not yet billed) → set to 0.
- **SQL:** churn KPIs and segment rates in SQLite using `GROUP BY`, `CASE`, a scalar subquery, a CTE-based risk-flag score and `RANK()`.
- **Statistics:** chi-square tests with Cramér's V for categorical attributes; Mann–Whitney U tests for tenure and charges.
- **Models:** logistic regression, decision tree (depth 4) and random forest (400 trees) on a stratified 75/25 split; risk tiers from 5-fold out-of-fold probabilities.

## Limitations

- The dataset describes a **fictional** company (IBM sample data) at a single point in time, so results are associations, not causal effects.
- There is **no complaints or satisfaction field**; Online Security and Tech Support are used as proxies for service experience.
- Retention-offer costs are not available, so financial impacts in the report are illustrative.

## Data source and credits

- Dataset: BlastChar, *Telco Customer Churn*, Kaggle — originally from IBM sample data sets. Check the dataset page for its licence terms before redistributing the CSV.
- Code in this repository is released under the MIT Licence (see `LICENSE`).
