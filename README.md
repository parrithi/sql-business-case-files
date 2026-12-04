# SQL Business Case Files

**Real business questions, investigated step by step with SQL, and explained so that anyone can follow along.**

Most SQL repositories are collections of answers. This one is a collection of investigations. Every case starts the way work really starts, with a vague worry from a stakeholder, and ends the way work should end, with a finding, a root cause and a recommendation. The SQL is the evidence, not the headline.

If you are not technical, read only the first section of each case, called the plain-English summary. It uses everyday comparisons and no code. If you are technical, the queries are numbered and runnable in PostgreSQL.

## How every case is built

| Step | The question I answer | Why it matters |
|------|-----------------------|----------------|
| The ask | What is the business really worried about? | Analysts who start with the data answer the wrong question. |
| Definitions | What exactly do we mean by the words in the question? | Every number depends on a definition someone chose. |
| Hypothesis | What do I expect to find, and why? | It turns exploring into investigating. |
| Investigation | What does the data say, one layer at a time? | Small numbered steps are easy to check and easy to trust. |
| Root cause | What is actually going on underneath? | Symptoms get reported, causes get fixed. |
| Recommendation | What should the team do on Monday morning? | Analysis that changes nothing is a hobby. |
| Limits | What am I not claiming? | Honesty about the data builds more trust than confidence does. |

## Case index

| Case | Business tension | Domain | Status |
|------|------------------|--------|--------|
| [01](cases/case-01-why-activity-is-not-engagement) | Activity is high but purchases are flat. What does a real visit look like? | Product analytics | Complete |
| [02](cases/case-02-product-usage-funnel-analysis) | Are our users really converting, or are funnel metrics misleading us? | Product analytics | Complete |
| [03](cases/case-03-monthly-cohort-retention) | Are our customers coming back, or are we just acquiring new ones? | Customer analytics | Complete (expected outputs) |
| [04](cases/case-04-regional-product-revenue-ranking) | What happens when three top revenue levels include four products? | Sales analytics | Complete (sample checked) |

New cases are added only as I complete them, so the index grows from real work.

## Repository map

```
sql-business-case-files/
├── README.md
└── cases/
    ├── case-01-why-activity-is-not-engagement/
    │   ├── README.md
    │   ├── queries/
    │   └── data/
    ├── case-02-product-usage-funnel-analysis/
    │   ├── README.md
    │   ├── queries/
    │   └── data/
    ├── case-03-monthly-cohort-retention/
    │   ├── README.md
    │   ├── queries/
    │   ├── data/
    │   └── results/
    └── case-04-regional-product-revenue-ranking/
        ├── README.md
        ├── queries/
        ├── data/
        └── results/
```

## About me

I am Parrithi Ela, an MBA graduate in Business Analytics and Finance, building a career as a data analyst. I work in PostgreSQL, Power BI, DAX, Power Query and Excel, and I come from an equity research and capital markets background. I built this repository to practise the part of analytics that tools cannot teach: asking a better question, and explaining the answer to someone who has never seen a line of SQL.

Connect with me on [LinkedIn](https://www.linkedin.com/in/parrithi-ela-7033312b9/).

## A note on data

Case data is either a small public practice dataset or fully anonymised. No real company records are published here.

Which business question would you like to see investigated next? Open an issue and tell me.
