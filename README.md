# Collision Centre Analytics & Tableau-to-Power BI Migration

This project simulates a collision-centre reporting workflow where operational data is validated, transformed, analyzed, and migrated from a legacy Tableau dashboard to Power BI.

The project started with repair-order data that required validation and standardization before it could be used for reporting. I used Excel for initial data-quality checks and baseline reporting, MySQL for structured transformation and reconciliation, Tableau to build the legacy dashboard, and Power BI to recreate the reporting logic using DAX.

A key part of the project was validating that the migrated Power BI report produced the same results as the original reporting workflow.

## Project Workflow

**Excel → MySQL → Tableau → Power BI → Migration Validation**

## 1. Data Validation and Preparation

The initial dataset contained collision-centre repair-order information including shop, vehicle, insurer, repair type, repair status, costs, revenue, labour hours, cycle time, and customer satisfaction.

I used Excel to validate the data before using it for reporting.

The validation included:

- Checking 750 repair orders for missing values
- Identifying and removing duplicate records
- Reviewing date and numeric fields
- Checking repair-status values
- Validating missing cycle-time and customer-satisfaction values
- Reviewing categorical fields for inconsistent values
- Creating PivotTables to establish reporting benchmarks

During dashboard development, I identified inconsistent capitalization in several shop names. These values were being treated as separate locations in Tableau and caused shop-level revenue totals to differ from the Excel baseline.

The shop names were standardized at the source before continuing with the reporting workflow.

## 2. MySQL Transformation and Validation

The cleaned CSV data was loaded into MySQL using a staging-table approach.

The staging table initially stored the imported fields as text. The data was then transformed into a reporting-ready analytics table with appropriate data types.

Transformations included:

- Converting text fields to dates
- Converting currency values to numeric fields
- Handling blank values as NULL
- Converting cycle time and customer satisfaction to numeric fields
- Standardizing reporting fields for analysis

SQL queries were then used to reconcile the database results against the Excel baseline.

Key validated totals:

| Metric | Result |
|---|---:|
| Repair Orders | 750 |
| Total Revenue | $3,920,473.54 |
| Avg Repair Cost | $4,529.55 |
| Avg Closed Cycle Time | 9.1 days |
| Avg CSAT | 4.4 |

Monthly revenue and repair-order totals were also validated using SQL.

## 3. Legacy Tableau Dashboard

I built a Tableau dashboard to represent the existing/legacy reporting environment.

The dashboard includes:

- Total Revenue
- Repair Orders
- Average Repair Cost
- Average Closed Cycle Time
- Average Customer Satisfaction
- Monthly Revenue Trend
- Revenue by Shop
- Cycle Time by Shop
- CSAT by Shop

Closed repair cycle time was implemented using Tableau business logic:

```text
IF [RepairStatus] = "Closed" THEN
    [CycleTimeDays]
END
```

This ensures that open and in-progress repair orders do not affect the closed-repair cycle-time KPI.

### Tableau Dashboard

![Tableau Legacy Dashboard](screenshots/Tableau_Legacy_Dashboard.png)

## 4. Power BI Migration

The Tableau dashboard was then rebuilt in Power BI.

Instead of simply reproducing the visual layout, the Tableau calculations and business rules were recreated using DAX measures.

### Total Revenue

```DAX
Total Revenue =
SUM('cleaned_collision_data'[Revenue])
```

### Repair Orders

```DAX
Repair Orders =
COUNT('cleaned_collision_data'[RepairOrderID])
```

### Average Repair Cost

```DAX
Avg Repair Cost =
AVERAGE('cleaned_collision_data'[FinalRepairCost])
```

### Average Closed Cycle Time

```DAX
Avg Closed Cycle Time =
CALCULATE(
    AVERAGE('cleaned_collision_data'[CycleTimeDays]),
    'cleaned_collision_data'[RepairStatus] = "Closed"
)
```

### Average CSAT

```DAX
Avg CSAT =
CALCULATE(
    AVERAGE('cleaned_collision_data'[CustomerSatisfaction]),
    'cleaned_collision_data'[RepairStatus] = "Closed"
)
```

### Power BI Dashboard

![Power BI Migrated Dashboard](screenshots/PowerBI_Migrated_Dashboard.png)

## 5. Migration Validation

After rebuilding the dashboard in Power BI, I validated the results against the Tableau dashboard and the Excel/SQL benchmarks.

Validation was performed at three levels:

1. Overall KPI level
2. Monthly reporting level
3. Shop level

### KPI Reconciliation

| Metric | Legacy Result | Power BI Result | Status |
|---|---:|---:|:---:|
| Total Revenue | $3,920,473.54 | $3,920,473.54 | PASS |
| Repair Orders | 750 | 750 | PASS |
| Avg Repair Cost | $4,529.55 | $4,529.55 | PASS |
| Avg Closed Cycle Time | 9.1 days | 9.1 days | PASS |
| Avg CSAT | 4.4 | 4.4 | PASS |

### Monthly Revenue Validation

| Month | Repair Orders | Revenue |
|---|---:|---:|
| Jan | 110 | $579,797.74 |
| Feb | 91 | $476,985.58 |
| Mar | 89 | $446,677.63 |
| Apr | 116 | $607,664.72 |
| May | 111 | $598,775.30 |
| Jun | 124 | $638,925.50 |
| Jul | 109 | $571,647.07 |
| **Total** | **750** | **$3,920,473.54** |

Shop-level revenue, closed cycle time, and customer satisfaction were also compared between the Tableau and Power BI reports to confirm that the migrated calculations produced consistent results.

## 6. Data Quality Issue Identified During Reporting

One useful finding occurred while building the Tableau shop-revenue visualization.

Several shop names appeared twice because some records contained lowercase versions of existing locations, such as:

```text
acx mississauga
ACX Mississauga
```

This caused Tableau to treat them as different shops and resulted in a discrepancy between the dashboard and the previously validated Excel/SQL totals.

Rather than correcting the issue only inside Tableau, I standardized the shop names in the source data and refreshed the downstream reporting.

After the correction, the Excel, SQL, Tableau, and Power BI results reconciled.

This reinforced the importance of investigating reporting discrepancies at the data level instead of assuming that the visualization itself is incorrect.

## Tools Used

| Tool | Purpose |
|---|---|
| Excel | Data validation, cleaning checks, PivotTables and baseline reporting |
| MySQL | Staging, transformation, SQL analysis and reconciliation |
| Tableau | Legacy dashboard and calculated-field logic |
| Power BI | Dashboard migration and reporting |
| DAX | Recreating KPI and business calculation logic |

## Repository Structure

```text
ACX_Collision_Centre_Analytics/
│
├── data/
│   └── cleaned_collision_data.csv
│
├── excel/
│   └── ACX_Collision_Centre_Analytics_Project.xlsx
│
├── sql/
│   └── ACX_Collision_Centre_Analytics.sql
│
├── tableau/
│   └── ACX_Collision_Centre_Performance_Dashboard.twbx
│
├── powerbi/
│   └── ACX_Collision_Centre_Performance_Dashboard.pbix
│
├── screenshots/
│   ├── Tableau_Legacy_Dashboard.png
│   └── PowerBI_Migrated_Dashboard.png
│
└── README.md
```

## Key Takeaway

The goal of this project was not simply to create the same dashboard in Tableau and Power BI.

The focus was on building a reliable reporting workflow, identifying data-quality issues, recreating existing business logic in DAX, and validating that the migrated Power BI report produced the same results as the legacy reporting environment.

The final reporting workflow was validated across:

**Excel → MySQL → Tableau → Power BI**

with reconciliation performed at the overall KPI, monthly, and shop levels.
