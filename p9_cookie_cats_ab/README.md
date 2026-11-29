# Mobile-game A/B test: should the first gate move from level 30 to 40?

**Question.** New Cookie Cats players were randomly given the first gate at level 30 (control) or level 40 (variant). Which version keeps more players coming back after 1 and 7 days?

**Data.** Public Cookie Cats A/B test ([mirror](https://github.com/ryanschaub/Mobile-Games-A-B-Testing-with-Cookie-Cats)): 90,189 players with test arm, game rounds in the first 14 days, and day-1 / day-7 retention. Loaded as-is into SQLite; queries in [`sql/cookie_cats_ab.sql`](sql/cookie_cats_ab.sql).

## How I did it
1. **Split check first:** chi-square sample-ratio-mismatch test on 44,700 vs 45,489 players.
2. Data quality in SQL: one player logged 49,854 rounds (dropped); 3,994 players (4.4%) never played.
3. Two-proportion z-tests and 95% confidence intervals for day-1 and day-7 retention.
4. Day-7 retention by engagement band (rounds played).

## What I found
| Metric | gate_30 | gate_40 | Difference |
|---|---|---|---|
| Players | 44,699 | 45,489 | SRM χ² = 6.9, p = 0.009 |
| Day-1 retention | 44.82% | 44.23% | −0.59 pp, 95% CI −1.24 to +0.06, p = 0.07 |
| Day-7 retention | 19.02% | 18.20% | −0.82 pp (−4.3% rel.), 95% CI −1.33 to −0.31, p = 0.002 |
| Day-7, players on 40–99 rounds | 32.90% | 29.39% | −3.5 pp |

Light players (<40 rounds) and heavy players (100+) barely differ. Rounds played can itself be affected by the gate, so the band view is descriptive, not causal.

## Decision
**Keep the gate at level 30.** On 100,000 new installs the later gate means ~820 fewer players still active after a week. The uneven split (SRM) is a caveat: fix the assignment, then re-run before testing a new gate position, with revenue per player added as a primary metric.

![Retention by arm](charts/retention_by_arm.png)
![Day-7 by engagement](charts/d7_by_engagement.png)
