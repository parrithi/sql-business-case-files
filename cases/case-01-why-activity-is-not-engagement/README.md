# Case 01: Why "Lots of Activity" Does Not Mean "Engaged Customers"

**Domain:** Product analytics | **Tool:** PostgreSQL | **Time to read:** 4 minutes

## The plain-English summary (for anyone, no SQL needed)

Imagine a shop owner who counts every footstep on the shop floor and proudly says, "We had 9 footsteps today, business is great." That number says nothing about how many customers actually came in, how long each one stayed, or who walked out with a purchase.

Apps have the same problem. A raw count of clicks and page views looks impressive but hides the real story. In this case I took a flat list of 9 clicks, rebuilt it into real customer visits, and found something the raw count could never show: half of the visits were a single click, and the only purchase came from a longer visit where the shopper kept exploring.

## The ask

> "Our dashboard says users are very active, but purchases are not rising with it. Can you tell us what a typical visit actually looks like?"

This is how requests really arrive: vague, slightly worried, and without a table name in sight. My first job was to turn it into something measurable.

## What I did before touching data

I agreed on one definition with the team, because every number depends on it: **a visit ends when a user is silent for more than 30 minutes. The next action starts a new visit.** This is a business decision, not a technical one, so I tested how much it matters later in this case.

## My hypothesis

If I group raw clicks into real visits, I expect to see two kinds of behaviour: quick one-touch visits that go nowhere, and longer exploring visits that end in a purchase. If that is true, the problem is not "too little activity", it is "too many visits that die early".

## The investigation

**Step 1. Rebuild visits from clicks.** For every click I looked back at the same user's previous click. If there was none, or the pause was more than 30 minutes, that click opens a new visit. Counting those openers gives every click a visit number. ([query 01](queries/01_group_events_into_visits.sql))

**Step 2. Summarise each visit.** When it started, when it ended, how many actions it held. ([query 02](queries/02_visit_summary.sql))

| Shopper | Visit | Started | Ended | Actions | Bought? |
|---------|-------|---------|-------|---------|---------|
| 2001 | 1 | 10:00 | 10:00 | 1 | No |
| 2001 | 2 | 10:31 | 11:12 | 4 | No |
| 2001 | 3 | 11:44 | 11:44 | 1 | No |
| 2004 | 1 | 10:00 | 10:43 | 3 | Yes |

**Step 3. Compare one-touch visits with multi-touch visits.** ([query 03](queries/03_which_visits_lead_to_purchase.sql))

| Visit type | Visits | Purchases | Purchase rate |
|------------|--------|-----------|---------------|
| One-touch | 2 | 0 | 0% |
| Multi-touch | 2 | 1 | 50% |

**Step 4. Stress-test my own assumption.** What if "silence" meant 15, 30, 45 or 60 minutes? ([query 04](queries/04_how_sensitive_is_the_30_minute_rule.sql))

| Silence rule | Visits counted |
|--------------|----------------|
| 15 minutes | 6 |
| 30 minutes | 4 |
| 45 minutes | 2 |
| 60 minutes | 2 |

## What I found

Nine clicks from two users looks like "4.5 actions per user". In reality there were four visits, and two of them were a single click. Shopper 2001 came back three times in under two hours without buying, and two of those returns happened just 31 and 32 minutes after the previous action, barely over the line. Shopper 2004 stayed for 43 minutes, clicked, and bought.

The sensitivity test matters just as much: changing the silence rule from 30 to 45 minutes cuts the visit count in half. So the headline "number of visits" is only as trustworthy as the definition behind it.

## Root cause (what this sample suggests)

The activity numbers were hiding a drop-off problem. Counting clicks made engagement look healthy, while visits that stall after one touch, and customers who drift away and return without buying, stayed invisible.

## What I would recommend

If this pattern holds on the full dataset, I would do three things. First, replace "total clicks" on the dashboard with "visits" and "purchase rate per visit". Second, track the share of one-touch visits as the early warning metric. Third, write the 30-minute definition into the metric documentation so that nobody quietly changes it and breaks the trend line.

## Limits (what I am not claiming)

This is a practice dataset of 9 events and 2 users. It demonstrates the method, not a market truth. With real data I would segment by device and traffic source, and test the silence rule against how long real customers actually take between actions before locking it in.

## Technique note (for the technical reader)

LAG fetches the previous event per user. A CASE expression flags visit starters. A running SUM of those flags creates a visit number, a pattern that also solves streaks, login gaps and churn windows. Ties on identical timestamps are broken with event_id so the output is deterministic.

## How to run it

Open PostgreSQL, run `queries/00_setup.sql`, then queries 01 to 04 in order. The same data is in `data/events_sample.csv`.

## Next question

If a shopper keeps coming back without buying, at which visit number would you step in, and what would you offer?
