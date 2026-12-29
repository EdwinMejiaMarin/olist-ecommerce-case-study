# Olist E-Commerce Case Study

**English** | [Español](README.es.md)

![PostgreSQL](https://img.shields.io/badge/PostgreSQL-4169E1?logo=postgresql&logoColor=white)
![Python](https://img.shields.io/badge/Python-3.12-3776AB?logo=python&logoColor=white)
![pandas](https://img.shields.io/badge/pandas-Analysis-150458?logo=pandas&logoColor=white)
![SQL](https://img.shields.io/badge/SQL-Views%20%26%20KPI%20Queries-336791?logo=postgresql&logoColor=white)
![Jupyter](https://img.shields.io/badge/Jupyter-Notebook-F37626?logo=jupyter&logoColor=white)

**Live demo:** [Open the interactive Olist dashboard](https://edwinmejiamarin.github.io/olist-ecommerce-case-study/) — revenue growth, delivery-delay satisfaction, category/state mix and payments (static GitHub Pages demo, no install required).

![Olist monthly revenue, AOV and MoM growth](images/monthly_revenue_aov.png)

A **growth, retention and customer-experience case study** on the public Olist Brazilian marketplace dataset (99,441 orders, 2016–2018). The project loads raw CSVs into **PostgreSQL**, builds SQL analytical views, then uses Python (pandas, matplotlib, seaborn, scipy) for executive KPIs, RFM segmentation and a chi-square test linking delivery delays to customer satisfaction.

---

## Business problem & KPIs

Olist scaled orders quickly, but management needed clarity on five structural concerns: one-time buyers, category/region concentration, late deliveries hurting satisfaction, opaque promotion/payment economics and unclear customer lifetime value.

| KPI | Definition |
|---|---|
| Delivered revenue | `SUM(price)` on `delivered` orders (freight analysed separately) |
| AOV | Delivered product revenue / delivered orders |
| Late rate | Delivered after the estimated delivery date |
| Repeat rate | Customers with 2+ delivered orders / delivered customers |
| Satisfaction | Average order review score (1–5) |

Business rules: revenue, AOV and satisfaction use **delivered orders only**; `is_late` = actual delivery date > estimated date; RFM uses delivered customers with a reference date of last purchase + 1 day.

---

## Results at a glance

| Metric | Value |
|---|---:|
| Orders placed / delivered | 99,441 / **96,478 (97.02%)** |
| Delivered product revenue | **R$13,221,498.11** |
| Delivered freight | R$2,198,275.64 (**16.63%** of product revenue) |
| AOV (product only) | **R$137.04** |
| Delivered customers | 93,358 |
| Repeat customers | 2,801 (**3.00%**) |
| Average review score | **4.16 / 5** |
| Revenue growth in 2017 | ~**9x** (Jan R$111.8K → Nov R$987.8K) |
| Top 5 / top 10 category revenue share | **39.83% / 62.43%** |
| SP share of revenue | **38.33%** (SP + RJ + MG = 63.4%) |
| High-value one-time buyers | **37.7% of customers, 71.2% of revenue** |
| Delay vs satisfaction test | χ² = **13,249.82**, p < 0.0001 |

```text
data/*.csv (Olist, Kaggle)
      │  Database_Creation.ipynb  (pandas → PostgreSQL)
      ▼
PostgreSQL ecommerce_db  (9 raw tables)
      │  Querys.sql  (quality checks + 2 analytical views)
      ▼
vw_order_summary / vw_product_summary
      │  Analysis.ipynb  (SQLAlchemy → pandas → KPIs, RFM, chi-square)
      ▼
Insights → recommendations
```

---

## Key findings & recommendations

### 1. Growth came from order volume, not basket size

- Jan 2017 **R$111.8K** → Nov 2017 **R$987.8K** (+52.4% MoM), nearly **9x** in one year.
- Dec 2017 fell **-26.5%**; 2018 plateaued at **R$0.83M–R$0.98M** per month.
- AOV stayed flat at **R$124–R$149** (average R$137), and revenue tracked order volume almost 1:1. **Growth was volume-led.**
- *Action:* reactivate dormant buyers instead of relying only on new acquisition; investigate the 2018 plateau with cohort and marketing-channel data.

### 2. Revenue is concentrated by category, state and customer

- Top 5 categories = **39.83%** of revenue; top 10 = **62.43%**.
- **SP + RJ + MG = 63.4%** of revenue; SP alone = **38.33%**.
- Top 20% of customers generate **56.6%** of revenue.

**High-revenue categories with below-average satisfaction (4.16):**

| Category | Revenue | Orders | Avg review | Late % | Freight / price |
|---|---:|---:|---:|---:|---:|
| `bed_bath_table` | R$1,023,434.76 | 9,272 | 3.92 | 8.40% | 19.72% |
| `furniture_decor` | R$711,927.69 | 6,307 | 3.95 | 8.43% | 23.65% |
| `computers_accessories` | R$888,724.61 | 6,530 | 3.99 | 7.77% | 16.20% |
| `watches_gifts` | R$1,166,176.98 | 5,495 | 4.07 | 8.28% | 8.42% |
| `housewares` | R$615,628.69 | 5,743 | 4.11 | 6.49% | 23.19% |
| `auto` | R$578,966.65 | 3,810 | 4.12 | 8.29% | 15.63% |

- *Action:* prioritise logistics/supplier reviews for bulky home categories (`bed_bath_table`, `furniture_decor`, `housewares`), where high freight-to-price ratios coincide with delays and lower scores.

**Geography (top states):**

| State | Revenue | Share | Avg freight | Late % | Avg review |
|---|---:|---:|---:|---:|---:|
| SP | R$5,067,633.16 | 38.33% | R$17.33 | 5.89% | 4.25 |
| RJ | R$1,759,651.13 | 13.31% | R$23.95 | 13.47% | 3.97 |
| MG | R$1,552,481.83 | 11.74% | R$23.46 | 5.61% | 4.19 |
| RS | R$728,897.47 | 5.51% | R$24.80 | 7.15% | 4.19 |
| PR | R$666,063.51 | 5.04% | R$23.49 | 5.00% | 4.24 |
| SC | R$507,012.13 | 3.83% | R$24.85 | 9.76% | 4.13 |
| BA | R$493,584.14 | 3.73% | R$29.96 | 14.04% | 3.93 |

- *Action:* target **RJ and BA** (late rates 13.5% and 14.0%, reviews below 4.0), and review freight subsidies/partner selection outside the South-Southeast axis. PE had the highest average freight in the top 10 (R$35.83, 22.66% of AOV).

**Payments (delivered orders):** credit card **78.46%** of value (3.50 installments on average), boleto 17.96%, voucher 2.22%, debit card 1.35%. Voucher tickets are much smaller (R$62.45 vs R$162.24 on credit card).

### 3. Retention is the biggest untapped lever

- **97.00%** of delivered customers bought only once; repeat buyers generate just **5.51%** of product revenue.

| RFM segment | Customers | % customers | Revenue | % revenue |
|---|---:|---:|---:|---:|
| Dormant High-Spenders | 20,687 | 22.16% | R$5,537,802.53 | **41.88%** |
| High-Value Recent (1x) | 14,520 | 15.55% | R$3,877,788.42 | **29.33%** |
| Hibernating / Lost (1x) | 33,646 | 36.04% | R$1,872,321.53 | 14.16% |
| Recent One-Time Buyers | 21,704 | 23.25% | R$1,205,176.88 | 9.12% |
| At-Risk Repeat | 1,592 | 1.71% | R$401,757.89 | 3.04% |
| Champions / Loyal Repeat | 1,209 | 1.30% | R$326,650.86 | 2.47% |

- *Action:* run **reactivation campaigns for Dormant High-Spenders** and **second-purchase offers for High-Value Recent (1x)** — together 37.7% of customers and 71.2% of revenue.

### 4. Late delivery is strongly associated with lower satisfaction

![Satisfaction by delay bucket](images/delivery_delay_satisfaction.png)

- Chi-square test of independence: **χ² = 13,249.82, p < 0.0001** → reject H₀ (delivery status and satisfaction are associated).
- Average review drops from **4.32** (early) / **4.20** (on time) to **3.77** (1–3 days late), **2.32** (4–7 days late) and **1.71** (>14 days late).
- *Action:* treat the estimated delivery date as a service-level commitment; alert on orders approaching the promised date and prioritise seller/carrier performance management for RJ, BA and bulky categories.
- *Caveat:* observational association, not proof of causation; the large sample makes small differences statistically significant.

---

## Dataset

**Source:** [Brazilian E-Commerce Public Dataset by Olist — Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce). Raw CSVs (~113 MB) are **not versioned**; see [`data/README.md`](data/README.md) to download them into `data/`.

| File | Rows | Description |
|---|---:|---|
| `olist_orders_dataset.csv` | 99,441 | Order status and purchase/approval/delivery dates |
| `olist_customers_dataset.csv` | 99,441 | Customer and state |
| `olist_order_items_dataset.csv` | 112,650 | Order lines: product, seller, price, freight |
| `olist_order_payments_dataset.csv` | 103,886 | Payment method, installments, value |
| `olist_order_reviews_dataset.csv` | 99,224 | Review score and comments |
| `olist_products_dataset.csv` | 32,951 | Product category and attributes |
| `olist_sellers_dataset.csv` | 3,095 | Seller location |
| `olist_geolocation_dataset.csv` | 1,000,163 | Coordinates (loaded, not used in final analysis) |
| `product_category_name_translation.csv` | 71 | Category translation |

---

## SQL model & views

`Querys.sql` contains:

1. **Data-quality audit** — column types, row counts, null checks, order-status distribution, inconsistent delivery dates and seller key duplicates.
2. **`vw_order_summary`** — one row per order: items, products, sellers, product revenue, freight, payments, reviews, `delivery_status` (`Not Delivered`, `Delivery Date Missing`, `On Time`, `Late`) and `delivery_days`.
3. **`vw_product_summary`** — one row per order item with order, customer, product, translated category (fallback `Unknown`), seller, price and freight.
4. **Business KPIs** on delivered orders (unique customers, revenue, AOV, average freight, average review).

---

## Repository structure

```text
.
├── Analysis.ipynb           # KPIs, growth, categories, RFM, chi-square
├── Database_Creation.ipynb  # Loads data/*.csv into PostgreSQL
├── Querys.sql               # Quality checks, KPI queries, analytical views
├── requirements.txt
├── .env.example             # Local PostgreSQL credentials template
├── .gitignore
├── data/
│   └── README.md            # Dataset download instructions
├── images/
│   ├── monthly_revenue_aov.png
│   └── delivery_delay_satisfaction.png
└── README.md
```

---

## How to reproduce

**Requirements:** Python 3.12+ and a running PostgreSQL instance with an empty database (e.g. `ecommerce_db`).

```powershell
git clone https://github.com/EdwinMejiaMarin/olist-ecommerce-case-study.git
cd olist-ecommerce-case-study
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
```

1. **Download the data** — follow [`data/README.md`](data/README.md) and place the 9 CSVs in `data/`.
2. **Configure credentials:**

   ```powershell
   Copy-Item .env.example .env
   ```

   ```dotenv
   PGHOST=localhost
   PGPORT=5432
   PGDATABASE=ecommerce_db
   PGUSER=postgres
   PGPASSWORD=your-local-password
   ```

3. **Load the data:** open Jupyter from the repo root, run `Database_Creation.ipynb` (creates/replaces the 9 tables).
4. **Create the views:** run `Querys.sql` in pgAdmin, DBeaver or `psql -U postgres -d ecommerce_db -f Querys.sql`. At minimum execute the two `CREATE OR REPLACE VIEW` blocks; the rest are audits and KPI checks.
5. **Run the analysis:** open `Analysis.ipynb` and run all cells. Results and charts are stored in the notebook, so it can also be read directly on GitHub.

> Both notebooks load `.env` with `load_dotenv()` and use relative `data/` paths, so start Jupyter from the repository root.

### Security

- Credentials are read from environment variables (`PGHOST`, `PGPORT`, `PGDATABASE`, `PGUSER`, `PGPASSWORD`) via `.env`; no passwords are written in notebooks.
- `.env` and raw `data/*.csv` are git-ignored; only `.env.example` and `data/README.md` are versioned.

---

## Limitations & next steps

- Analysis covers **delivered orders**; `shipped`, `canceled` and `unavailable` orders are audited but not modelled as revenue.
- Product revenue **excludes freight**, and AOV is product-only, not the total amount paid.
- Geolocation is loaded but unused; integrating it would enable distance-based delivery-time analysis.
- Only **3.0%** of customers repeat, which limits RFM frequency granularity.
- No promotion/campaign data, so promotion economics cannot be measured directly.
- The dataset ends in 2018 and has no COGS, marketing spend or profit data; results describe this marketplace snapshot.
- **Next steps:** churn/second-purchase propensity model, delivery-delay prediction, geolocation-based freight analysis, cohort retention tracking and campaign ROI measurement.

## Author

**Edwin Mejía** — [@EdwinMejiaMarin](https://github.com/EdwinMejiaMarin)
