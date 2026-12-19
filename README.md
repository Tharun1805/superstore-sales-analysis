# Superstore Sales & Profitability Analysis

An end-to-end data analyst project using **Excel, MySQL, Python and Power BI** to find what drives sales and profit for a retail company, and where it loses money.

## Business questions

1. Which regions, categories and products earn the most profit?
2. Where is the business losing money, and why?
3. Do discounts affect profitability?
4. How do sales change across months and years?
5. Which customer segments and customers matter most?
6. What should management do to improve profit?

## Dataset

Tableau Sample Superstore (public practice data, values in USD): `Orders`, `Returns` and `People` tables.

| Metric | Value |
|---|---|
| Order lines | 10,194 |
| Unique orders | 5,111 |
| Period | 3 Jan 2023 to 30 Dec 2026 |
| Total sales | $2,326,534 |
| Total profit | $292,297 |
| Profit margin | 12.56% |
| Return rate | 5.79% (296 of 5,111 orders) |

## Tools and what I did

| Tool | Work done |
|---|---|
| **Excel 2016** | Data checks, PivotTables and charts, KPI calculations |
| **MySQL 8** | Cleaning, aggregations, joins, a CTE and a window function |
| **Python** (Pandas, NumPy, Matplotlib) | Exploratory analysis, charts and drilling into loss-makers |
| **Power BI** | Data model, DAX measures, 5-page interactive dashboard |

## Key findings

- **Discounts:** discount levels of 30% and above lose money overall (70% loses about $40K), while 20% is still profitable.
- **Loss-making locations:** 12 states and provinces lose about $98K in total. Texas (-$25.7K), Ohio (-$17.0K) and Pennsylvania (-$15.6K) lose the most, and they have much higher average discounts than California or New York.
- **Products:** Tables (-$17.7K), Bookcases (-$3.6K) and Supplies (-$1.2K) are loss-making. The Supplies loss comes mainly from one letter opener sold at a 20% discount.
- **Regions:** West has the highest profit and margin (14.98%) but also the highest return rate (11.56%, against about 3% elsewhere). Central has the lowest margin (7.92%) and the highest average discount (24.1%).
- **Seasonality:** sales peak from September to December, with November the highest month.
- **Years:** 2026 has the highest sales and profit, while 2025 has the highest margin (13.46%).
- **Customers:** the largest customer by sales, Sean Miller ($25.0K), is loss-making (-$1,981), almost entirely from one Cisco TelePresence order sold at a 50% discount.

## Recommendations

1. Require approval for discounts above 20%.
2. Review discounts and prices in Texas, Ohio and Pennsylvania first.
3. Review pricing, costs and discounts for Tables and Bookcases.
4. Investigate the reasons for returns in the West region.
5. Review discounting and product mix in the Central region.
6. Add stock and staff before September to prepare for the peak season.

## Dashboard

| Page | Preview |
|---|---|
| Executive Overview | ![Executive Overview](images/1_executive.png) |
| Product Analysis | ![Product Analysis](images/2_product.png) |
| Regional Analysis | ![Regional Analysis](images/3_regional.png) |
| Customer Analysis | ![Customer Analysis](images/4_customer.png) |
| Time Analysis | ![Time Analysis](images/5_time.png) |

## Data quality notes

- A CSV was imported twice into MySQL, giving 20,388 rows. I found it with `COUNT(DISTINCT row_id)` and removed the duplicates, leaving 10,194 rows.
- Sales and profit totals match across Excel, Python and Power BI. SQL totals differ by less than $1 because the table stores values rounded to 2 decimals.
- "Orders" are counted with `COUNT(DISTINCT order_id)`, since one order can have several product lines.

## Limitations

- The data shows associations, not proven causes. For example, high discounts go with losses, but product mix and costs also matter.
- The Returns table has no reason for each return.
- This is a sample dataset, not real company data.

## Project structure

```
superstore-sales-analysis/
├── data/      original and cleaned data files
├── excel/     Excel analysis workbook
├── sql/       superstore_analysis.sql (21 queries)
├── python/    Jupyter notebook
├── powerbi/   Power BI file and PDF export
└── images/    dashboard screenshots
```

## Author

[Tharun J] | [www.linkedin.com/in/j-tharun-23127b2ba]
