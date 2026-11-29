# Stopping "delivered but not received": a geofenced delivery check for quick commerce

> **Simulated data.** A quick-commerce case modelled on 10-minute grocery apps. The method is real; the numbers are illustrative.

**Question:** If riders can mark an order "delivered" only within a set distance of the customer's pin (with an OTP/photo fallback), how far do "order not delivered" (OND) complaints fall? What radius is right, and does delivery slow down?

**Data:** 1.37M simulated orders over 22 weeks from 14 dark stores and 840 riders. Each order has the rider's GPS distance from the pin at "delivered", building type, OND complaint and delivery minutes. The geofence went live in 7 stores in week 11 and the other 7 in week 15.

## Method
1. Compared where OND orders were marked delivered (distance from the pin) with normal deliveries.
2. Tuned the radius by weighing honest deliveries sent to the fallback against fraud marks blocked, from 50 m to 500 m.
3. Used the staggered rollout as a natural experiment: difference-in-differences on weeks 1–10 vs 11–14, with a store-week bootstrap 95% CI.
4. Guardrails: delivery minutes and how often the fallback was used.

## Results
| Metric | Value |
|---|---|
| OND rate | 1.08% → 0.44% (−59%) |
| Difference-in-differences | −0.43 pp (95% CI −0.62 to −0.24) |
| OND orders marked 250 m+ away | 47% (vs 0.8% of normal deliveries beyond 150 m) |
| Riders causing 47% of OND | worst 3% |
| 150 m radius | blocks 99.5% of far fraud marks · 0.8% of honest deliveries need the fallback |
| Delivery time | 11.5 → 11.5 min |
| Avoided refunds | ≈ ₹9 lakh / month across 14 stores |

**Full study with 8 interactive charts:** https://yashbh18.github.io/analytics-portfolio/p10_geofence_ond/
