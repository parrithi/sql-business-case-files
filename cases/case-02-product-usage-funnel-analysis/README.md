# Case 02 — Are our users really converting?

**Product analytics | PostgreSQL | Funnel analysis and metric validation**

## Plain-English summary

Imagine four people registering for an online store. Three interact, two reach an activity threshold and two buy. A dashboard reports a 100% engagement-to-purchase ratio. But only one of the two engaged users actually buys. The other buyer purchases with fewer interactions.

The lesson: equal stage counts do not mean the same customers progressed through those stages.

## The ask

A product team wants to measure adoption, engagement and purchase conversion, identify gaps and validate whether the reported funnel reflects actual user journeys.

## Definitions

| Stage | Definition |
|---|---|
| Signup | All registered users |
| Activate | At least one event |
| Engage | At least five events |
| Convert | At least one purchase event |

Previous-stage ratio = current stage count / previous stage count × 100. Cumulative conversion = stage count / registered users × 100. The signup previous-stage value is zero by challenge convention. A zero denominator returns NULL.

## Hypothesis

Some users never activate; others fail to reach the engagement threshold. Independent stage counts may conceal differences in individual behaviour.

## Investigation

Run [setup.sql](data/setup.sql) in a fresh PostgreSQL schema, then run the numbered queries in order. The dataset is an illustrative synthetic four-user, eleven-event sample, not company data or a verified reproduction of the source example.

| Step | SQL | Purpose |
|---|---|---|
| 1 | [User activity](queries/01_user_activity.sql) | Preserve inactive users using LEFT JOIN |
| 2 | [Stage counts](queries/02_funnel_stage_counts.sql) | Classify users using conditional aggregation |
| 3 | [Conversion metrics](queries/03_conversion_metrics.sql) | Calculate ratios using UNION ALL, LAG and NULLIF |
| 4 | [Validate funnel](queries/04_validate_funnel.sql) | Test overlap between engagement and purchase |

### Expected results (derived from sample rows)

| Stage | Users | Previous-stage ratio | Cumulative conversion |
|---|---:|---:|---:|
| Signup | 4 | 0.00% | 100.00% |
| Activate | 3 | 75.00% | 75.00% |
| Engage | 2 | 66.67% | 50.00% |
| Convert | 2 | 100.00% | 50.00% |

```text
Signup    ████████████████████  4 / 4
Activate  ███████████████       3 / 4
Engage    ██████████            2 / 4
Convert   ██████████            2 / 4
```

These are independent populations, not a chronological funnel.

| User | Events | Purchases | Engaged? |
|---|---:|---:|---|
| U001 | 5 | 1 | Yes |
| U002 | 5 | 0 | Yes |
| U003 | 1 | 1 | No |
| U004 | 0 | 0 | No |

## Findings and root cause

- 25% of registered users have no recorded activity.
- 66.67% of activated users reach the engagement threshold.
- The aggregate convert/engage ratio is 100%, but the purchase rate among engaged users is only 50% (1 of 2).
- One purchaser never reaches the engagement threshold.

The reporting issue is a mismatch between independently counted populations and the interpretation of sequential progression. This establishes a metric-definition issue, not a behavioural root cause.

## Recommendations

| Observation | Next action | KPI |
|---|---|---|
| Inactive signups | Investigate onboarding friction | Activation rate |
| Low engagement | Test feature discovery prompts | Engagement rate |
| Engaged non-buyers | Investigate checkout and pricing friction | Engaged-user purchase rate |
| Low-activity buyers | Study short purchase journeys | Time to first purchase |
| Misleading ratios | Define a timestamp-based sequential funnel | Sequential conversion rate |

## Limits

The sample is small and synthetic. Five events are a simplified proxy for engagement. There is no fixed observation window or chronological stage enforcement. No causal or commercial impact is claimed. Expected outputs are calculated from the sample; PostgreSQL execution has not been independently verified.

## Skills demonstrated

CTEs, LEFT JOIN, FILTER, UNION ALL, LAG, window aggregation, NULLIF, KPI design, user-level validation and business communication.

## Source

Inspired by [DataVidhya — Product Usage Funnel Analysis](https://datavidhya.com/coding-problems/questionDetails/question/product-usage-funnel-analysis/). The original solution is extended with an illustrative dataset, population-overlap validation and business recommendations.

**Takeaway:** Validate the meaning of a metric, not just its SQL calculation.
