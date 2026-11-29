# Forecasting fruit, veg and dairy demand for a 10-minute delivery app

> **Simulated data.** A quick-commerce case. The method is real; the numbers are illustrative.

**Question:** Can a forecast that knows the calendar, prices, weather and SKU traits beat the dark-store planner's 4-week same-weekday average? What does the difference mean for waste and stock-outs?

**Data:** Daily demand for 20 fruit & veg and 12 dairy & eggs SKUs in 10 dark stores, Nov 2024 – Oct 2026 (~223K store-SKU-days). It includes growth, weekday and seasonal patterns, festivals, rain, discounts, a competitor price index and shelf life.

## Method
1. Built a daily feature table: lags (7/14/28 days), rolling averages, calendar, festival windows, price and discount, rain, competitor price index, shelf life and SKU.
2. Trained a gradient-boosted model (Poisson loss) on everything before 5 Sep 2026. The last 8 weeks are held out.
3. Compared it with "same day last week" and the 4-week weekday average, using accuracy = 1 − WAPE by category.
4. Replayed the holdout as an ordering policy (forecast + 15% buffer for F&V, 10% for dairy) to measure waste and stock-outs.

## Results
| Metric | 4-week average | Model |
|---|---|---|
| Fruit & veg accuracy | 70.1% | 75.7% (+5.6 pts) |
| Dairy & eggs accuracy | 80.0% | 83.7% (+3.8 pts) |
| F&V waste (% of stock) | 9.0% | 7.3% |
| F&V stock-outs (% of demand) | 7.7% | 6.5% |

**Full study with 9 interactive charts:** https://yashbh18.github.io/analytics-portfolio/p11_demand_forecast/
