# Case 03 — Are our customers coming back, or are we just acquiring new ones?

**Domain:** Customer analytics | **Tool:** PostgreSQL | **Focus:** Cohort retention, customer lifecycle and KPI validation

## Plain-English summary

A store attracts four new shoppers in January. Only two return in February and one buys in March. Meanwhile, the store acquires more customers. Overall activity alone could hide weak repeat purchasing.

This investigation groups customers by their first purchase month and measures how many return in subsequent calendar months. It also distinguishes months with no returning customers from months that have not happened yet.

## The ask

In this simulated business scenario, a retention manager wants to know whether newly acquired customers keep purchasing, which cohorts warrant investigation, and whether a dashboard could be hiding zero-activity months.

## Definitions

| Metric | Definition |
|---|---|
| Cohort month | Calendar month of a user's earliest recorded transaction |
| Cohort size | Distinct users whose first observed transaction is in that month |
| Month number | Calendar-month difference from cohort month; acquisition month is 0 |
| Active users | Distinct cohort members purchasing in the target month |
| Retention rate | Active users / original cohort size × 100 |
| Reactivation | A purchase after at least one inactive calendar month following previous activity |

Month 0 is 100% by construction. This is purchase-based, non-continuous retention, not subscription renewal or uninterrupted retention.

## Hypothesis

New customers may initially purchase but fail to return. A report showing only observed transactions may omit zero-retention months. Customers can also return after skipping a month, so inactivity is not proof of permanent churn.

## Dataset

A deliberately small synthetic dataset: 14 transactions, 9 users, 3 acquisition cohorts, January–March 2024. Assume complete observation through March 31, 2024. No real company or customer records are used.

[Sample CSV](data/transactions_sample.csv) · [PostgreSQL setup](queries/00_setup.sql) · [Expected completed output](results/expected_retention.csv)

## Investigation

| Step | Query | Why it matters |
|---|---|---|
| 1 | [Assign acquisition cohorts](queries/01_assign_cohorts.sql) | Use the first observed purchase instead of treating each transaction as a new customer |
| 2 | [Count monthly activity](queries/02_monthly_activity.sql) | Count distinct users, not repeat transactions |
| 3 | [Calculate cohort retention](queries/03_monthly_cohort_retention.sql) | Original supplied solution using CTEs and calendar-month offsets |
| 4 | [Complete the retention matrix](queries/04_complete_retention_matrix.sql) | Show observed zero-activity months, not future months |
| 5 | [Validate metrics and identify reactivation](queries/05_validate_retention.sql) | Check count bounds, month zero and gaps in customer activity |

## Results: cohort retention matrix

The expected results below were independently calculated from the synthetic rows.

| Acquisition cohort | Customers | Month 0 | Month 1 | Month 2 |
|---|---:|---:|---:|---:|
| Jan 2024 | 4 | 100% (4) | 50% (2) | 25% (1) |
| Feb 2024 | 3 | 100% (3) | 0% (0) | — |
| Mar 2024 | 2 | 100% (2) | — | — |

**0%** = observed month with no active cohort members. **—** = not yet observed at the reporting cutoff.

```text
January cohort
M0  ████████████████████  100%
M1  ██████████             50%
M2  █████                  25%

February cohort
M0  ████████████████████  100%
M1                          0%
```

## Findings and root cause investigation

**1. Acquisition does not equal retention.** Only 2 of the 4 January customers purchased in February. January month-two retention is 25%.

**2. Missing rows can hide business problems.** February has three acquired customers and no March purchases. The original query omits February month 1 because there is no activity row. A calendar spine and LEFT JOIN make the observed 0% explicit. This is a reporting design issue, not an established cause of customer attrition.

**3. Repeat orders are not repeat customers.** U01 makes two transactions in February but counts once in the January cohort's February numerator. DISTINCT prevents inflated retention.

**4. Customers can reactivate.** U03 purchases in January, skips February and returns in March. Month-two activity does not necessarily imply continuous retention.

**5. Compare cohorts at the same age.** January month 1 is 50%, while February month 1 is 0%. March month 1 is not observable. These tiny cohorts illustrate how to compare at equal maturity; they do not establish a statistically reliable trend.

## What I would recommend

| Signal | Proposed next step | KPI |
|---|---|---|
| Low early repeat purchasing | Investigate first-to-second purchase friction; test follow-up offers | Month-1 retention, time to second purchase |
| Different cohort performance | Segment by acquisition channel, product and campaign | Same-age cohort retention |
| Reactivation after inactivity | Test targeted win-back campaigns | Reactivation rate |
| Missing cohort-month rows | Publish a complete matrix with a reporting cutoff | Observed-month coverage |

These are proposed investigations, not proven interventions or realized impact.

## How to run

Use PostgreSQL in a fresh practice database/schema. Run query 00 once, then queries 01–05. Query 03 reproduces the supplied calculation. Query 04 produces the complete observed-month matrix. Query 05 should return U03 in the reactivation result and zero rows in its validation result. Compare query 04 against the expected CSV.

## Limitations

- First observed transaction is not necessarily true acquisition if earlier history is missing.
- Sample sizes are tiny and synthetic; no causal claims are supported.
- Only calendar-month purchase activity is measured; refunds, purchase value and user acquisition channel are not modeled.
- Complete monthly observation is assumed through the cutoff. Future or incomplete months must not be treated as zero retention.
- Expected outputs were independently calculated from the sample in Python; SQL has not been executed against a PostgreSQL server.

## SQL and analytical skills

CTEs · DATE_TRUNC · MIN · DISTINCT · EXTRACT · GROUP BY · GENERATE_SERIES · LEFT JOIN · LAG · NULLIF · cohort analysis · metric validation · customer lifecycle analysis.

## Source

Inspired by [DataVidhya — Monthly Cohort Retention Analysis](https://datavidhya.com/coding-problems/questionDetails/question/monthly-cohort-retention/#problem). The original supplied query is retained; the synthetic dataset, zero-filled matrix and reactivation checks are portfolio extensions. The full challenge page was unavailable at preparation time, so its exact schema and examples are not claimed to have been reproduced.

**Key takeaway:** A retention dashboard must distinguish zero activity, unobserved months and returning customers. A technically correct query is only the starting point of a reliable business metric.
