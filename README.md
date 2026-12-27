# Retail Sales and Revenue Analysis | SQL & Power BI

An end-to-end Data Analytics portfolio project by Madhurika Jakka using SQL and Power BI.

## Objective
Analyze retail order data to validate data quality, measure sales performance, identify leading categories and products, and examine customer spending and monthly trends.

## Dataset
This is a **synthetic, reproducible practice dataset**, not actual company transactions. It includes 1,000 orders, 150 customers, 20 products, five categories and four regions from January through December 2025. Each row represents one order containing a single product. Prices and order values represent USD. Discounts are dollar amounts per order; missing discounts are assumed to be zero for this exercise. Revenue excludes cancelled orders.

## Reproduce the analysis
1. Open MySQL 8+ in an empty database, or use a new MySQL online editor.
2. Run `database_setup.sql` to create and populate `retail_sales`.
3. Run `analysis.sql` to see 25 queries, organized across exploration, validation, sales KPIs, customer/time-series analysis and business analysis. Online editors may reset on each run; if so, append individual analysis queries to the setup script.
4. `dataset.csv` contains the same synthetic records for further analysis. Empty discounts represent SQL NULL.

## Key results

| KPI | Value |
| --- | ---: |
| Total orders | 1,000 |
| Unique customers (all orders) | 150 |
| Completed orders | 873 |
| Cancelled orders | 127 |
| Cancellation rate | 12.70% |
| Gross revenue (completed) | $361,915.00 |
| Net revenue (completed) | $345,230.00 |
| Total discounts (completed) | $16,685.00 |
| Average net order value | $395.45 |
| Records with missing discounts | 97 |
| Duplicate order IDs | 0 |
| Invalid quantity, price or negative discount | 0 |

### Category contribution

| Category | Net revenue | Share |
| --- | ---: | ---: |
| Electronics | $139,937.50 | 40.53% |
| Furniture | $117,254.50 | 33.96% |
| Home and Kitchen | $38,757.75 | 11.23% |
| Clothing | $28,234.50 | 8.18% |
| Sports and Outdoors | $21,045.75 | 6.10% |

### Regional performance

| Region | Net revenue | Completed orders | Average net order value |
| --- | ---: | ---: | ---: |
| North | $97,604.50 | 216 | $451.87 |
| South | $95,167.00 | 220 | $432.58 |
| West | $80,474.50 | 220 | $365.79 |
| East | $71,984.00 | 217 | $331.72 |

### Top three products

| Product | Net revenue |
| --- | ---: |
| Laptop | $93,560.00 |
| Bed Frame | $43,750.00 |
| Monitor | $36,993.00 |

### Monthly revenue

| Month | Net revenue |
| --- | ---: |
| 2025-01 | $26,979.75 |
| 2025-02 | $22,481.00 |
| 2025-03 | $29,260.50 |
| 2025-04 | $33,279.75 |
| 2025-05 | $25,804.25 |
| 2025-06 | $31,697.50 |
| 2025-07 | $28,625.00 |
| 2025-08 | $32,393.25 |
| 2025-09 | $25,221.25 |
| 2025-10 | $29,889.50 |
| 2025-11 | $28,890.75 |
| 2025-12 | $30,707.50 |

## Findings and potential actions
- Electronics generated 40.53% of simulated net revenue. In a real business, examine product demand and margin before making assortment or inventory decisions.
- North had the highest simulated regional net revenue. In a real dataset, compare order mix and customer counts to understand the difference.
- 2025-04 recorded the highest simulated monthly net revenue ($33,279.75). Actual business data would be needed to investigate seasonality.
- The cancellation rate was 12.70%. In a real environment, investigate cancellation reasons and fulfillment data before recommending operational changes.
- There were 97 missing discounts. In a real dataset, confirm the meaning of missing values with the data owner rather than automatically assuming zero.

## SQL skills
Aggregation, conditional aggregation, filtering, date functions, NULL handling, CTEs, scalar subqueries, window functions (DENSE_RANK, LAG, SUM OVER), month-over-month changes, data quality checks.

## Limitations
The generated dataset is for practice. Its patterns are not evidence of actual retail performance, customer behavior, profitability, or business impact. No cost or profit data are included. The source table's primary key prevents duplicate order IDs, so the duplicate query demonstrates a validation technique rather than repairing observed duplicates.

## Power BI Dashboard

Developed an interactive Power BI report using a
synthetic retail sales dataset containing 1,000 orders.

### Tools and Skills
- SQL
- Power BI Desktop
- Power Query (ETL and data cleaning)
- DAX calculations
- Data modeling and time intelligence
- Interactive data visualization
- Business analysis and reporting

### Dashboard Features
- Six KPI cards
- Monthly revenue trend analysis
- Revenue analysis by region and category
- Top 5 products by net revenue
- Order status distribution
- Interactive region, category and date slicers
- Business insights and recommendations

### Key Findings
- Total Net Revenue: $345,230
- Total Orders: 1,000
- Unique Customers: 150
- Completed Orders: 873
- Cancellation Rate: 12.7%
- Average Order Value: $395.45
- Total Units Sold: 2,673
- Highest-performing Category: Electronics
- Highest-performing Region: North

### Dashboard Preview

![Retail Sales Dashboard](Retail_Sales_Dashboard.png)
