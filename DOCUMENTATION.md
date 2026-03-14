# Technical Documentation — Customer Churn Analysis

## 1. Project Overview

End-to-end data analysis project for a telecom company's customer churn problem. The pipeline covers raw data ingestion into SQL Server, multi-stage cleaning, production table creation, SQL views for segmentation, Power BI modeling with Power Query transformations, DAX measure development, and a fully interactive summary dashboard.

**Business Problem**: Identify which customers are churning, why, and which segments are at highest risk — broken down by demographics, account info, and service subscriptions.

---

## 2. Data Ingestion & Database Setup

**Tool**: SQL Server Management Studio (SSMS)
**Method**: SSMS Import Wizard (CSV → SQL Server table)

### Base Table: `stgchurndata`
Raw staging table. Data loaded as-is from the source CSV with no modifications.

| Category | Columns |
|---|---|
| Customer Identity | `customer_id` (unique key) |
| Demographics | `gender`, `age`, `marital_status` |
| Service Subscriptions | `phone`, `internet_type`, `security`, and other service flags |
| Financials | `monthly_charges`, `total_revenue`, `refunds` |
| Status | `customer_status` (Churned / Stayed / Joined) |

---

## 3. Data Cleaning & Transformation (SQL Server)

### Step 1 — Null Identification
Queried `stgchurndata` to identify all columns containing null values before any transformation.

### Step 2 — Production Table: `prodchurndata`
Created a new production table from `stgchurndata` with all nulls replaced:
- Categorical nulls → `'None'` (for service columns with no subscription)
- Unclassified nulls → `'Other'`
- No rows deleted — all records preserved with meaningful defaults

### Step 3 — SQL Views

| View Name | Filter Logic | Purpose |
|---|---|---|
| `VWchurndata` | `customer_status IN ('Churned', 'Stayed')` | Core churn analysis — excludes new joiners to avoid skewing churn rate |
| `VWjoindata` | `customer_status = 'Joined'` | New customer acquisition tracking — separate from churn pipeline |

**Why separate views?** New joiners have incomplete service history and would distort churn rate calculations if included. Keeping them in a separate view allows clean dual-track analysis.

---

## 4. Power BI — Power Query Transformations

Data source connected directly to `prodchurndata` from SQL Server. The following transformations were applied in Power Query (M language):

### 4.1 Churn Status Column
- **Type**: Conditional Column
- **Source Column**: `Customer Status`
- **Logic**: If `Customer Status = "Churned"` → `1`, else → `0`
- **Purpose**: Converts text status into a numeric binary flag for DAX aggregation

### 4.2 Data Type Adjustment
- **Column**: `Churn Status`
- **Change**: Text → Whole Number
- **Reason**: Required for `SUM()` and `DIVIDE()` DAX measures to work correctly

### 4.3 Monthly Charge Status Column
- **Type**: Conditional Column
- **Source Column**: `Monthly Charges` (numeric)
- **Logic**:
  - ≤ 20 → `'20 or below'`
  - 21–50 → `'20 to 50'`
  - 51–100 → `'51 to 100'`
  - > 100 → `'Greater than 100'`
- **Purpose**: Converts continuous charges into categorical buckets for slicer/bar chart use

### 4.4 Age Group Mapping
- **Method**: A separate mapping table was created with `Age` as the key column, mapping each age to a defined age group bucket (e.g., '20–35', '36–50', '51+')
- **Relationship**: Established in Power BI Modeling View — mapping table joined to `prodchurndata` on `Age`
- **Purpose**: Enables age group breakdown in visuals without hardcoding age buckets into every measure

### 4.5 Unpivoted Services Table — `prodservices`
- **Source Columns**: All service subscription columns (phone, internet, security, etc.)
- **Transformation**: Unpivot Columns → converts wide format into long format
- **Output Schema**:

| Column | Description |
|---|---|
| `customer_id` | Foreign key back to prodchurndata |
| `Services` | Service name (e.g., "Phone", "Internet", "Security") |
| `Status` | Subscription status (Yes / No / None) |

- **Purpose**: Enables a single Matrix visual to show churn % across all services without needing separate measures per service column

---

## 5. DAX Measures

All three measures are **explicit measures** — not implicit drag-drop aggregates. This ensures consistent calculation across all slicer and filter states.

### Total Customers
```dax
Total Customers = COUNTROWS(prodchurndata)
```
Counts all rows in the production table. Base denominator for churn rate.

### Total Churn
```dax
Total Churn = SUM(prodchurndata[Churn Status])
```
Sums the binary `Churn Status` column (1 = churned, 0 = stayed). Equivalent to a count of churned customers.

### Churn Rate
```dax
Churn Rate = DIVIDE([Total Churn], [Total Customers], 0)
```
Percentage of customers who churned. `DIVIDE()` used instead of `/` to handle zero-denominator edge cases gracefully.

---

## 6. Dashboard — Summary Page

### 6.1 KPI Cards
| Card | Measure | Description |
|---|---|---|
| Total Customers | `Total Customers` | Full customer base size |
| New Joiners | Count from `VWjoindata` | Recently acquired customers |
| Total Churn | `Total Churn` | Absolute churned customer count |
| Churn Rate | `Churn Rate` | Churn as % of total base |

### 6.2 Demographic Analysis
| Chart Type | X-Axis / Dimension | Values | Insight Goal |
|---|---|---|---|
| Line & Stacked Column Chart | Age Group | Columns = Churn Count, Line = Churn Rate % | See both volume and rate together per age bucket without two separate charts |
| Donut Chart | Gender | Churn count per category | Binary split — donut is cleanest for 2-category proportional view |
| Donut Chart | Marital Status | Churn count per category | Whether being married/single correlates with churn behavior |

### 6.3 Account Info Analysis
| Chart Type | Dimension | Insight Goal |
|---|---|---|
| Clustered Bar Chart | Payment Method | Identify if certain payment methods (e.g., mailed check vs auto-pay) correlate with higher churn |
| Clustered Bar Chart | Contract Type | Compare monthly vs annual vs 2-year contract churn rates |
| Clustered Bar Chart | Tenure Buckets | Understand if newer customers churn more than long-tenure ones |

### 6.4 Service Analysis
| Chart Type | Rows | Values | Insight Goal |
|---|---|---|---|
| Matrix | Service Name (from `prodservices`) | Churn % per service | Identify which services (or absence of services) are associated with higher churn — e.g., customers without security add-ons churning more |

### 6.5 Slicers
- Region
- Product / Plan Type
- Contract Type

---

## 7. Chart Selection Rationale

| Chart | Why This Chart |
|---|---|
| Cards | Single-number KPIs — no chart needed, cards give instant readability |
| Line + Stacked Column | Dual-axis allows volume (columns) and rate (line) on same visual — avoids needing two charts for age group analysis |
| Donut | Best for low-cardinality proportional splits (gender, marital status) — cleaner than pie, better than bar for 2-3 categories |
| Clustered Bar | Ideal for comparing a rate/count across multiple unordered categories (payment methods, contract types) |
| Matrix | Necessary for service breakdown — the unpivoted `prodservices` table has variable service rows; matrix handles row-level granularity and conditional formatting better than any other chart type here |

---

## 8. Full Data Architecture

```
Raw CSV File
     │
     ▼ SSMS Import Wizard
┌─────────────────────┐
│    stgchurndata      │  ← Staging: raw data, no changes
└─────────────────────┘
     │
     ▼ SQL Cleaning (NULL handling)
┌─────────────────────┐
│    prodchurndata     │  ← Production: clean, complete data
└─────────────────────┘
     │              │
     ▼              ▼
VWchurndata     VWjoindata
(Churned/Stayed) (New Joiners)
     │
     ▼ Power BI Connection
┌──────────────────────────────────────────────┐
│              Power Query                      │
│  • Churn Status column (binary 0/1)           │
│  • Monthly Charge Status (bucketed ranges)    │
│  • Data type: Churn Status → Whole Number     │
│  • Age mapping table + relationship           │
│  • Unpivot → prodservices (long format)       │
└──────────────────────────────────────────────┘
     │
     ▼ DAX Layer
Total Customers | Total Churn | Churn Rate %
     │
     ▼
Summary Dashboard
Cards → Demographics → Account Info → Services
```

---

## 9. Files Reference

| File | Description |
|---|---|
| `sql/churn_analysis.sql` | All SQL — staging load, cleaning, prodchurndata creation, VWchurndata and VWjoindata views |
| `powerbi/churn_analysis.pbix` | Power BI file — all Power Query transforms, DAX measures, and dashboard visuals |
| `assets/dashboard.png` | Screenshot of the final dashboard summary page |

---

## Tools & Versions
| Tool | Version |
|---|---|
| SQL Server | 2019 / 2022 |
| SSMS | 19.x |
| Power BI Desktop | Latest as of project date |
