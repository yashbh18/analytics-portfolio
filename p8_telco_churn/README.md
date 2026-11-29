# Who should get the retention offer? Telecom churn, scored in SQL

**Question.** Churn is 26.5%. Which customers are leaving, and if retention can only reach some of them, who should it contact first?

**Data.** Public [IBM Telco Customer Churn sample](https://github.com/IBM/telco-customer-churn-on-icp4d/blob/master/data/Telco-Customer-Churn.csv): 7,043 customers, one row each. Loaded as-is into SQLite; all queries are in [`sql/telco_churn.sql`](sql/telco_churn.sql).

## How I did it
1. Clean view: churn flag, numeric charges, tenure bands and a fixed train/test split (alternate rows).
2. Churn by contract, tenure, internet type, payment method and tech support; sized the riskiest combined segment.
3. Scorecard built on the **train half only**: smoothed log-odds points (20 pseudo-customers at the base rate) for 8 attributes, summed per customer.
4. Scored the untouched test half, cut it into `NTILE(10)` deciles and measured AUC (rank-sum) and churner capture.
5. Break-even offer cost per contact by decile.

## What I found
| Metric | Result |
|---|---|
| Churn rate | 26.5% (1,869 of 7,043) |
| Monthly revenue from churners | $139K of $456K (30.5%) |
| Churn in first 6 months vs after 4 years | 52.9% vs 9.5% |
| Month-to-month vs two-year contract | 42.7% vs 2.8% |
| Electronic-check payers | 45.3% |
| Month-to-month + fibre + first year | 13% of customers, 34% of churners, 70% churn |
| Scorecard on held-out half | AUC 0.83 |
| Top decile churn | 73.1% (2.7× the 27.1% test average) |
| Top 30% by score | 67% of churners |

## Offer economics (stated assumptions)
If an offer saves 1 in 5 targeted churners and a saved customer is worth 12 months of their bill, the most you can spend per contact is about **$145 in decile 1**, $105 in decile 2, $90 in decile 3, and under $4 in deciles 9–10.

## What I'd do
- Target deciles 1–3 first; skip the bottom half.
- Offer month-to-month fibre customers a discounted move to a 1-year contract in months 1–6.
- Move electronic-check payers to autopay; A/B test the offer before scaling.

![Churn by tenure and contract](charts/churn_by_tenure_contract.png)
![Churn by score decile](charts/decile_capture.png)
