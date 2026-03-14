# 📊 Customer Churn Analysis — SQL Server + Power BI

## Overview
End-to-end churn analysis project for a telecom company. Built a full data pipeline from raw CSV ingestion in SQL Server through to an interactive Power BI dashboard. Covers staging, data cleaning, SQL views, Power Query transformations, DAX measures, and multi-page visualizations.

---

## Tech Stack
| Tool | Purpose |
|---|---|
| SQL Server | Database, staging & production tables, views |
| SSMS (SQL Server Management Studio) | Query execution, Import Wizard |
| Power BI Desktop | Data modeling, DAX measures, dashboard |
| Power Query (M) | Conditional columns, unpivoting, type casting |

---

## Repository Structure
```
customer-churn-analysis/
├── README.md
├── DOCUMENTATION.md          ← Full technical breakdown
├── sql/
│   └── churn_analysis.sql    ← Cleaning, views, churn rate queries
├── powerbi/
│   └── churn_analysis.pbix   ← Power BI dashboard file
└── assets/
    └── dashboard.png         ← Dashboard screenshot
```

---

## Project Pipeline

```
Raw CSV
   ↓ SSMS Import Wizard
stgchurndata          (staging table — raw data as-is)
   ↓ SQL cleaning
prodchurndata         (production table — nulls handled)
   ↓ SQL views
VWchurndata           (churned + stayed customers)
VWjoindata            (new joiners)
   ↓ Power BI
Power Query transforms → Churn Status, Monthly Charge Range, Age Groups, prodservices (unpivoted)
DAX Measures → Total Customers | Total Churn | Churn Rate %
   ↓
Summary Dashboard
```

---

## SQL Layer

### Tables
- **`stgchurndata`** — Raw staging table loaded via Import Wizard from CSV
- **`prodchurndata`** — Cleaned production table; nulls replaced with `'None'` or `'Other'`

### Views
- **`VWchurndata`** — Filtered to churned and stayed customers for churn rate analysis
- **`VWjoindata`** — Filtered to new joiners for acquisition tracking

---

## Power BI Layer

### Power Query Transformations
| Transformation | Column Created | Logic |
|---|---|---|
| Conditional Column | `Churn Status` | 1 if churned, 0 if stayed (based on `Customer Status`) |
| Data Type Change | `Churn Status` | Cast to Whole Number for aggregate DAX |
| Conditional Column | `Monthly Charge Status` | Groups charges into ranges: '20 to 50', '51 to 100', 'Greater than 100' |
| Mapping Table + Relationship | Age Groups | Age column joined to a mapping table to create age group buckets |
| Unpivot Columns | `prodservices` table | Service columns (phone, internet, security, etc.) converted from wide to long format |

### DAX Measures
| Measure | Formula Logic |
|---|---|
| `Total Customers` | COUNTROWS of prodchurndata |
| `Total Churn` | Count where Customer Status = Churned |
| `Churn Rate` | Total Churn ÷ Total Customers (%) |

---

## Dashboard — Summary Page

### KPI Cards
- Total Customers | New Joiners | Total Churn | Churn Rate %

### Visualizations
| Chart | Dimension | Insight |
|---|---|---|
| Line & Stacked Column | Age Group | Churn rate + volume by age bucket |
| Donut Chart | Gender | Churn split by gender |
| Donut Chart | Marital Status | Churn split by marital status |
| Clustered Bar | Payment Method | Which payment methods correlate with higher churn |
| Clustered Bar | Contract Type | Monthly vs annual plan churn behavior |
| Matrix | Services (unpivoted) | % churn by service subscription (internet, phone, security, etc.) |

### Slicers / Filters
- Monthly Charge Range, Married status, and more

![Dashboard](assets/dashboard.png)

---

## Key Insights
- **Overall churn rate is 27%** — 1,732 out of 6,418 customers churned
- **Month-to-Month contracts drive the most churn at 46.5%**, compared to just 11% for One Year and 2.7% for Two Year contracts
- **Mailed Check payment method has the highest churn at 37.8%**, vs Credit Card at just 14.8%
- **Jammu & Kashmir leads churn by state at 57.2%**, nearly double the rate of Delhi (29.9%)
- **Fiber Optic internet users churn the most at 41.1%** across all internet types
- **Competitor poaching is the #1 churn reason** (761 customers), followed by Attitude (301) and Dissatisfaction (300)
- **Customers with >=24 months tenure have the highest churn volume** but the 6-month tenure group shows the highest churn rate — new customers are at high risk early
- **Males churn more (64.15%)** than females (35.85%) in absolute numbers
- **Phone Service has 90.6% churn among subscribers** — highest of all services

---

## How to Run

**SQL:**
1. Open SSMS and connect to your SQL Server instance
2. Run `sql/churn_analysis.sql` — scripts are modular and commented by section
3. Views (`VWchurndata`, `VWjoindata`) will be created automatically

**Power BI:**
1. Open `powerbi/churn_analysis.pbix` in Power BI Desktop
2. Go to **Transform Data → Data Source Settings** and point to your SQL Server
3. Hit **Refresh** — all measures and visuals will populate

---

## Author
**Abhinav**
B.E. CSE (Data Science) — MVSR Engineering College, Hyderabad
[GitHub](https://github.com/YOUR_USERNAME) | [LinkedIn](https://linkedin.com/in/YOUR_PROFILE)
