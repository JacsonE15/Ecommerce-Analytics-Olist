# Ecommerce-Analytics-Olist
Data analytics portfolio project on Olist Brazilian e-commerce dataset :SQL Prophet, K-Means, Tableau
# 🌐 CrossBorder Insight
**End-to-end data analytics portfolio project | E-Commerce · SQL · Python · Tableau · AI Agent**

---

## 📌 Project Overview

CrossBorder Insight is a full-stack data analytics project built on the [Olist Brazilian E-Commerce Dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (~100K orders, 2016–2018). The project simulates a real-world analytics workflow for a cross-border e-commerce business, covering everything from raw data ingestion to AI-powered automated reporting.

This project was designed to demonstrate skills relevant to data analyst roles in cross-border e-commerce — including SQL analysis, predictive modeling, customer segmentation, dashboard storytelling, and AI agent development.

---

## 🗂️ Project Structure

```
crossborder-insight/
│
├── data/
│   └── raw/                        # 9 raw CSV files from Olist dataset
│
├── output/
│   ├── forecast.csv                # Prophet 6-month GMV forecast
│   └── rfm_segments.csv            # K-Means RFM segmentation results
│
├── CrossBorder.ipynb               # Main analysis notebook (EDA → Modeling)
├── xrossborder.sql                 # SQL queries (GMV, trends, retention)
├── agent.py                        # AI Agent: Text-to-SQL + auto weekly report
├── crossborder.db                  # SQLite database
├── visualization.twb               # Tableau Story workbook
└── README.md
```

---

## 🔧 Tech Stack

| Layer | Tools |
|---|---|
| Data Processing | Python, pandas, SQLite, sqlite3 |
| SQL Analysis | SQLite, DBeaver |
| Predictive Modeling | Prophet (forecasting), scikit-learn (K-Means) |
| Visualization | Tableau Public |
| AI Agent | Anthropic Claude API, `schedule` library |
| IDE | VS Code |

---

## Analysis Pipeline

### Step 1 — Data Ingestion & Cleaning
- Loaded 9 CSV files into a `dfs` dictionary using pandas
- Performed EDA: schema inspection, missing value detection, type validation
- Exported all tables to a local SQLite database (`crossborder.db`)

### Step 2 — SQL Analysis

**GMV by State** — Identified regional revenue concentration using `ROW_NUMBER()` window function
```sql
SELECT customer_state, ROUND(SUM(oi.price), 2) AS gmv,
       RANK() OVER (ORDER BY SUM(oi.price) DESC) AS gmv_rank
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_state
```

**Weekly GMV Trend** — Computed week-over-week growth using `LAG()` in a two-layer subquery

**User Retention Rate** — Calculated M+1 retention cohorts using CTEs and `julianday()` date arithmetic

### Step 3 — Predictive Modeling

**Prophet Time-Series Forecast**
- Trained on monthly GMV from 2017-01 onwards (excluded early sparse data)
- Generated 6-month forward forecast with confidence intervals
- Output: `output/forecast.csv`

**K-Means RFM Segmentation**
- Computed Recency, Frequency, Monetary for each unique customer
- Applied `StandardScaler` + K-Means (k=4) clustering
- Labelled segments: `High-Value`, `Loyal`, `Dormant`, `New`
- Output: `output/rfm_segments.csv`

### Step 4 — AI Agent *(Coming Soon)*

A lightweight Python agent (`agent.py`) is currently in development, built on the Anthropic Claude API. Planned capabilities:

- **Text-to-SQL** — Natural language questions → auto-generated SQL → executed against the SQLite database
- **Automated Weekly Report** — Scheduled every Monday at 9AM to generate a GMV summary without manual intervention
- **Anomaly Detection** *(stretch goal)* — Auto-alert when week-over-week GMV drops beyond a set threshold

### Step 5 — Tableau Story

A 7-page Tableau Story presenting the full analytical narrative:

1. Cover & Project Overview
2. Business Context & Key Questions
3. GMV by State *(SP dominates; top 3 states account for >65% of total GMV)*
4. Weekly GMV Trend *(Black Friday 2017 peak; Christmas trough)*
5. Prophet 6-Month Forecast
6. RFM Segmentation *(High-Value customers spend 5× more than Loyal, 10× more than New)*
7. Key Findings & Recommendations
8. AI Agent Overview

---

## Key Findings

- **São Paulo (SP)** generates the most GMV by far, followed by RJ and MG — top 3 states contribute over 65% of total revenue
- **Black Friday 2017** produced the single largest weekly GMV spike in the dataset
- **High-Value customers** (top RFM segment) spend approximately **5× more** than Loyal customers and **10× more** than New customers — indicating strong upside in retention-focused marketing
- **M+1 retention rate** is consistently low, suggesting that most customers are one-time buyers — a key challenge for cross-border growth

---

## Dataset

[Olist Brazilian E-Commerce Public Dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) — 9 CSV files, ~100K orders from 2016 to 2018.

| Table | Rows |
|---|---|
| orders | 99,441 |
| customers | 99,441 |
| order_items | 112,650 |
| products | 32,951 |
| reviews | 99,224 |
| sellers | 3,095 |
| payments | 103,886 |

---

##  Getting Started

```bash
# 1. Clone the repo
git clone https://github.com/your-username/crossborder-insight.git
cd crossborder-insight

# 2. Install dependencies
pip install pandas prophet scikit-learn anthropic schedule

# 3. Download the Olist dataset from Kaggle and place CSVs in data/raw/

# 4. Run the notebook
jupyter notebook CrossBorder.ipynb

```

---

