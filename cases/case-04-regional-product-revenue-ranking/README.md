# Case 04 — What happens when three top revenue levels include four products?

**Domain:** Sales and commercial analytics | **Tool:** PostgreSQL | **Focus:** Top-N per group, tie-aware rankings and revenue coverage

## Plain-English summary

Imagine a regional manager asking for the three highest revenue levels in each territory. In North, a laptop generates 1,500 in revenue, a monitor and a tablet each generate 800, and a mouse generates 200. The manager needs all products at each of the top three distinct levels, so four products qualify. Returning exactly three products would silently change the business requirement.

This case investigates how ranking definitions change the commercial shortlist, and how much revenue the selected products represent.

## The ask

In this simulated regional sales scenario, management wants the three highest distinct revenue levels within each region, including all products tied at those levels. The required output is region, product_name, total_revenue and region_rank, ordered by region and rank. Product name is used only as a deterministic display tie-breaker.

## Definitions

| Metric | Definition |
|---|---|
| Source grain | One sales record per sale_id |
| Analytical grain | One row per region and product_name |
| Total revenue | Sum of recorded revenue across a product's sales within a region |
| Region rank | Dense rank of total revenue descending within the region; equal totals share rank |
| Top three | All products in distinct revenue levels 1, 2 and 3 |
| Revenue coverage | Selected product revenue / all revenue in the same region × 100 |

Revenue is expressed in unspecified sample currency units. This is a revenue-based ranking, not a profitability or unit-sales ranking.

## Hypothesis

Aggregating before ranking will prevent split transaction records from distorting the leaderboard. Tie handling may change the number of selected products and the resulting revenue coverage.

## Dataset

The case uses 14 synthetic sales records across three regions, representing 12 region-product combinations. It is inspired by the visible challenge screenshot, with additional invented rows to demonstrate a third-place tie, a fourth revenue level and a region with fewer than three distinct levels. It is not a verified reproduction of the complete DataVidhya example.

[Sample CSV](data/sales_sample.csv) · [Setup script](queries/00_setup.sql)

## Investigation

| Step | SQL | Purpose |
|---|---|---|
| 1 | [Aggregate product revenue](queries/01_aggregate_product_revenue.sql) | Set the correct grain before ranking |
| 2 | [Top three revenue levels](queries/02_top_three_revenue_levels.sql) | Preserve ties with DENSE_RANK and return the required columns |
| 3 | [Compare ranking methods](queries/03_compare_ranking_methods.sql) | Quantify the effect of alternative ranking definitions |
| 4 | [Regional revenue coverage](queries/04_regional_revenue_coverage.sql) | Measure coverage against all regional sales |
| 5 | [Validate rankings](queries/05_validate_rankings.sql) | Independently validate rank logic and revenue reconciliation |

The original submitted logic uses two CTEs, SUM, GROUP BY and DENSE_RANK. I retained that logic, renamed the ranking CTE for readability and added the final ORDER BY required by the challenge.

## Results

### Top three distinct revenue levels

| Region | Product | Total revenue | Rank |
|---|---|---:|---:|
| East | Camera | 300 | 1 |
| East | Speaker | 300 | 1 |
| North | Laptop | 1,500 | 1 |
| North | Monitor | 800 | 2 |
| North | Tablet | 800 | 2 |
| North | Mouse | 200 | 3 |
| South | Phone | 1,200 | 1 |
| South | Laptop | 700 | 2 |
| South | Monitor | 400 | 3 |
| South | Tablet | 400 | 3 |

[Expected result CSV](results/expected_top_products.csv)

### North: revenue leaderboard

```text
Rank 1  Laptop    ███████████████  1,500
Rank 2  Monitor   ████████           800
Rank 2  Tablet    ████████           800
Rank 3  Mouse     ██                 200
Rank 4  Keyboard  █                  100  (excluded)
```

### Why the choice of window function matters

| Region | ROW_NUMBER ≤ 3 | RANK ≤ 3 | DENSE_RANK ≤ 3 |
|---|---:|---:|---:|
| East | 2 | 2 | 2 |
| North | 3 | 3 | 4 |
| South | 3 | 4 | 4 |

For North's ordered revenue values of 1,500, 800, 800, 200 and 100, ROW_NUMBER assigns 1,2,3,4,5 (with a deterministic tie-breaker), RANK assigns 1,2,2,4,5 and DENSE_RANK assigns 1,2,2,3,4.

ROW_NUMBER is appropriate when exactly N rows are required, provided enough rows exist. RANK preserves ties but leaves gaps. DENSE_RANK preserves ties without gaps and meets this challenge's top-N revenue-level requirement.

### Regional revenue coverage

| Region | Selected products / all | Selected revenue | All revenue | Coverage |
|---|---:|---:|---:|---:|
| East | 2/2 | 600 | 600 | 100.00% |
| North | 4/5 | 3,300 | 3,400 | 97.06% |
| South | 4/5 | 2,700 | 2,800 | 96.43% |
| Overall | 10/12 | 6,600 | 6,800 | 97.06% |

The overall percentage is calculated from total selected and total source revenue, not by averaging regional percentages. [Regional expected output](results/expected_regional_coverage.csv).

## Findings and root cause investigation

- **Aggregation matters:** North Laptop has two source sales (1,000 and 500). Ranking individual rows would not reflect its 1,500 total.
- **A tie at the cutoff matters:** South Monitor and Tablet both generate 400 and share rank 3. A fixed three-row limit would arbitrarily omit one unless a separate business tie-break rule was defined.
- **Skipped ranks matter:** RANK assigns North Mouse position 4, whereas its revenue is the third distinct level. Filtering RANK <= 3 would wrongly exclude it for this specification.
- **Small regions can return fewer than three products:** East contains two products at one revenue level, both included.
- **High revenue coverage is not evidence of profitability:** The selected products represent 97.06% of this constructed sample's revenue, but margin, costs and supply constraints are unknown.

The reporting problem is a mismatch between the stakeholder's definition of a top revenue level and the query's ranking policy. The sample does not establish underlying commercial causes.

## Business recommendations

| Observation | Proposed action | Follow-up metric |
|---|---|---|
| Multiple products share a leading rank | Preserve ties in regional reporting | Tie-aware top-level coverage |
| High revenue concentration | Investigate stock availability and dependence on leading products | Revenue share, stockout rate |
| Products tie at the allocation cutoff | Agree on a separate margin or inventory-based allocation rule if resources are constrained | Gross margin, service level |
| Regional performance differs | Compare the same reporting periods and check data completeness | Regional revenue, period-over-period growth |

These are suggested next steps, not claims of implemented business impact.

## How to reproduce and validate

Run 00 once in a fresh PostgreSQL schema and then 01–05 in order. Query 02 should return 10 rows; query 03 should match the comparison table; query 04 should match the regional CSV; both checks in query 05 should return zero rows.

The core ranking, coverage, ranking-method counts and independent rank check were executed against the synthetic rows using Python's SQLite engine (shared SQL syntax) and checked against expected results. Source row count (14) and total revenue (6,800) were also checked. PostgreSQL-native execution has not been performed. The CSVs are labeled expected results.

## Limits

The dataset is small, synthetic and covers a short illustrative period. Currency, costs, returns, discounts and units sold are not modeled separately. Product name is assumed to identify a product within a region; production reporting should use stable product identifiers. The revenue concentration is constructed, not a market finding. A real leaderboard needs an explicit reporting window and consistent revenue definition.

## Skills demonstrated

CTEs · GROUP BY · SUM · DENSE_RANK · RANK · ROW_NUMBER · PARTITION BY · conditional aggregation · NULLIF · deterministic ordering · revenue reconciliation · KPI validation · commercial analytics.

## Source

Inspired by [DataVidhya — Get Top N Records per Group](https://datavidhya.com/coding-problems/questionDetails/question/top-n-records-per-group/) and the supplied problem/solution screenshot. The full source page could not be accessed during preparation. The additional data, comparison, coverage and validation are portfolio extensions.

**Key takeaway:** Define what “top N” means before writing a query. The correct ranking function is a business decision as much as a technical one.
