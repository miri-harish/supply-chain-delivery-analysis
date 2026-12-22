# Supply Chain Delivery Performance & ABC Category Analysis (SQL)

End-to-end SQL analysis of **~100K real e-commerce orders** from Olist, a Brazilian marketplace. The project answers three operations questions:

1. **How reliable is delivery?** Which orders arrived later than promised?
2. **Where does delivery break down?** Which customer states see the slowest and most delayed deliveries?
3. **Which product categories matter most?** Which few categories drive most of the revenue, using ABC (Pareto) classification?

**Tools:** MySQL 8.0 (CTEs, window functions, JOINs, CASE, DATEDIFF, aggregations) · MySQL Workbench

---

## Key findings

| Metric | Value |
|---|---|
| Delivered orders analysed | **96,470** (of 99,441 orders; Sep 2016 – Oct 2018) |
| Order items analysed | **112,650** |
| Late deliveries (delivered after the promised date) | **7,826 orders = 8.1%** |
| Average delivery time | **12.5 days** (purchase → customer) |
| Average promised delivery time | **24.4 days** |
| Average arrival vs promise | **11.9 days early** |
| Item revenue (price, excl. freight) | **BRL 13.59M** |
| Class A categories | **17 of 74 (23%) → 79.6% of revenue** |

### 1. Delivery delays are concentrated in the North-East

```mermaid
---
config:
  xyChart:
    width: 900
    height: 400
---
xychart-beta
    title "Late-delivery rate by customer state (%) — line = national average 8.1%"
    x-axis ["AL", "MA", "PI", "CE", "SE", "BA", "RJ", "TO", "PA", "ES", "RR", "MS", "PB", "PE", "RN", "SC", "GO", "RS", "DF", "MT", "SP", "MG", "PR", "AP", "AM", "AC", "RO"]
    y-axis "Late deliveries (%)" 0 --> 26
    bar [23.9, 19.7, 16.0, 15.3, 15.2, 14.0, 13.5, 12.8, 12.4, 12.2, 12.2, 11.6, 11.0, 10.8, 10.8, 9.8, 8.2, 7.2, 7.1, 6.8, 5.9, 5.6, 5.0, 4.5, 4.1, 3.8, 2.9]
    line [8.1, 8.1, 8.1, 8.1, 8.1, 8.1, 8.1, 8.1, 8.1, 8.1, 8.1, 8.1, 8.1, 8.1, 8.1, 8.1, 8.1, 8.1, 8.1, 8.1, 8.1, 8.1, 8.1, 8.1, 8.1, 8.1, 8.1]
```

- **AL (23.9%)**, **MA (19.7%)**, **PI (16.0%)**, **CE (15.3%)** and **SE (15.2%)** have late rates around **2–3× the national average** of 8.1%.
- **SP** has a low late rate (5.9%) but the **highest number of late orders (2,387)** because of its volume (40,494 orders, 42% of deliveries). **RJ** is next with 1,664 late orders at a 13.5% rate.
- Delivery time ranges from **8.7 days in SP** to **29.3 days in RR**.

### 2. Promised dates are heavily padded

On average, orders arrive **~12 days before** the estimated date. Every state's average is ahead of its estimate. The promise is conservative, so the late orders are real outliers rather than a general slowdown.

### 3. A small set of categories drives most revenue (ABC analysis)

```mermaid
xychart-beta
    title "ABC classification — share of item revenue (%)"
    x-axis ["A (17 categories)", "B (16 categories)", "C (41 categories)"]
    y-axis "Revenue share (%)" 0 --> 100
    bar [79.6, 15.2, 5.2]
```

| Class | Categories | Share of categories | Revenue share |
|---|---|---|---|
| A | 17 | 23% | 79.6% |
| B | 16 | 22% | 15.2% |
| C | 41 | 55% | 5.2% |

The top 5 categories are `beleza_saude` (health & beauty), `relogios_presentes` (watches & gifts), `cama_mesa_banho` (bed & bath), `esporte_lazer` (sports & leisure) and `informatica_acessorios` (computer accessories). Together they make up **~40% of revenue**.

Full outputs are in [`results/`](results). `results/state_delivery_performance.csv` also includes `late_orders` and `late_rate_pct` from script 04.

---

## Recommendations (based on the analysis)

- **Prioritise logistics fixes in AL, MA, PI, CE, SE and BA**, where the late rate is high. Fix **SP and RJ** for the largest absolute reduction in late orders.
- **Tighten delivery estimates** in states that are reliably early. A promise padded by ~12 days can hurt conversion at checkout.
- **Focus stock availability, seller onboarding and delivery SLAs on Class A categories**, since 17 categories carry ~80% of revenue. Manage Class C (55% of categories, ~5% of revenue) at lower priority.

---

## Dataset

[Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) on Kaggle (CC BY-NC-SA 4.0). This project uses 4 of its tables:

| Table | Rows | Used for |
|---|---|---|
| `olist_orders_dataset` | 99,441 | purchase, delivered and estimated dates, status |
| `olist_order_items_dataset` | 112,650 | price per item, product link |
| `olist_customers_dataset` | 99,441 | customer state |
| `olist_products_dataset` | 32,951 | product category (610 products have no category) |

```
customers ──< orders ──< order_items >── products
(customer_id)        (order_id)      (product_id)
```

The raw CSVs are **not committed** because of their size and the dataset's licence. See [`data/README.md`](data/README.md) to download them.

---

## SQL scripts

| File | What it does | SQL concepts |
|---|---|---|
| [`00_setup_schema_and_load.sql`](sql/00_setup_schema_and_load.sql) | Creates `supply_chain_db`, the 4 tables, loads the CSVs (empty dates → NULL) and checks row counts | DDL, `LOAD DATA`, `NULLIF` |
| [`01_order_delivery_flag.sql`](sql/01_order_delivery_flag.sql) | Per order: actual vs promised delivery days and a **Delayed / On-Time** flag | `DATEDIFF`, `CASE` |
| [`02_state_delivery_performance.sql`](sql/02_state_delivery_performance.sql) | Per state: order count, average delivery days, average days vs estimate | `JOIN`, `GROUP BY`, `AVG`, `ROUND` |
| [`03_abc_category_classification.sql`](sql/03_abc_category_classification.sql) | Revenue per category → running total → **A / B / C** class | 2 CTEs, `SUM() OVER (ORDER BY …)`, `SUM() OVER ()`, `CASE` |
| [`04_kpi_summary.sql`](sql/04_kpi_summary.sql) | Overall late rate and late rate by state (headline numbers above) | conditional aggregation |

### ABC logic (script 03)

```sql
SUM(total_revenue) OVER (ORDER BY total_revenue DESC) AS running_total,  -- cumulative revenue
SUM(total_revenue) OVER ()                            AS global_total    -- grand total
...
CASE WHEN running_total / global_total <= 0.80 THEN 'A'
     WHEN running_total / global_total <= 0.95 THEN 'B'
     ELSE 'C' END
```

---

## How to run

1. Install **MySQL 8.0** and MySQL Workbench.
2. Download the 4 CSVs into `data/` (see [`data/README.md`](data/README.md)).
3. Run `sql/00_setup_schema_and_load.sql`. Enable `local_infile` first, or use Workbench's *Table Data Import Wizard*.
4. Run scripts `01` to `04` in order.

---

## Assumptions & limitations

- **Late** means `order_delivered_customer_date > order_estimated_delivery_date`. Only `delivered` orders with a delivery date are counted (96,470).
- `DATEDIFF` counts calendar days and ignores the time of day.
- Revenue = item `price` only; `freight_value` is excluded.
- Products without a category (610) form one group in the ABC analysis, counted in the 74 groups.
- Delivery time is measured end to end (purchase → customer). The seller-handling and carrier legs are not split out.
- The dataset has **no inventory or stock levels**, so the ABC classification is by revenue, not stock.

---

## Repository structure

```
supply-chain-delivery-analysis/
├── README.md
├── sql/
│   ├── 00_setup_schema_and_load.sql
│   ├── 01_order_delivery_flag.sql
│   ├── 02_state_delivery_performance.sql
│   ├── 03_abc_category_classification.sql
│   └── 04_kpi_summary.sql
├── results/
│   ├── state_delivery_performance.csv
│   └── abc_category_classification.csv
└── data/
    └── README.md   (download instructions; CSVs are git-ignored)
```

---

**Author:** Harish Miri · B.Tech Chemical Engineering, BIT Mesra · [LinkedIn](https://www.linkedin.com/in/miri-harish23/)
