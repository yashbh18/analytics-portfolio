-- p8_telco_churn: who to target with retention offers
-- Data: IBM Telco Customer Churn sample (7,043 customers, one row each)
-- Engine: SQLite (run in-browser with sql.js); table telco loaded from the CSV as-is.

-- 1. Clean view: churn flag, numeric charges, tenure bands, train/test split
DROP VIEW IF EXISTS c;
CREATE VIEW c AS
SELECT customerID,
       CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END                 AS churned,
       CAST(tenure AS INT)                                        AS tenure,
       CAST(MonthlyCharges AS REAL)                               AS monthly,
       Contract, InternetService, PaymentMethod, TechSupport, OnlineSecurity,
       PaperlessBilling, SeniorCitizen,
       CASE WHEN CAST(tenure AS INT) <= 6  THEN '0-6 m'
            WHEN CAST(tenure AS INT) <= 12 THEN '7-12 m'
            WHEN CAST(tenure AS INT) <= 24 THEN '13-24 m'
            WHEN CAST(tenure AS INT) <= 48 THEN '25-48 m'
            ELSE '49-72 m' END                                    AS tenure_band,
       CASE WHEN rowid % 2 = 0 THEN 'train' ELSE 'test' END       AS split
FROM telco;

-- 2. Headline: churn rate and monthly revenue walking out
SELECT COUNT(*)                                   AS customers,
       SUM(churned)                               AS churners,
       ROUND(100.0 * AVG(churned), 1)             AS churn_pct,
       ROUND(SUM(monthly * churned), 0)           AS monthly_rev_lost,
       ROUND(100.0 * SUM(monthly * churned) / SUM(monthly), 1) AS pct_of_monthly_rev
FROM c;

-- 3. Churn by contract, tenure band, internet, payment, tech support
SELECT 'contract' AS dim, Contract AS level, COUNT(*) AS n, ROUND(100.0*AVG(churned),1) AS churn_pct FROM c GROUP BY Contract
UNION ALL SELECT 'tenure', tenure_band, COUNT(*), ROUND(100.0*AVG(churned),1) FROM c GROUP BY tenure_band
UNION ALL SELECT 'internet', InternetService, COUNT(*), ROUND(100.0*AVG(churned),1) FROM c GROUP BY InternetService
UNION ALL SELECT 'payment', PaymentMethod, COUNT(*), ROUND(100.0*AVG(churned),1) FROM c GROUP BY PaymentMethod
UNION ALL SELECT 'techsupport', TechSupport, COUNT(*), ROUND(100.0*AVG(churned),1) FROM c GROUP BY TechSupport;

-- 4. The riskiest combined segment vs the rest
SELECT CASE WHEN Contract = 'Month-to-month' AND InternetService = 'Fiber optic' AND tenure <= 12
            THEN 'M2M + fibre + first year' ELSE 'everyone else' END AS segment,
       COUNT(*) AS n, ROUND(100.0*COUNT(*)/(SELECT COUNT(*) FROM c),1) AS pct_customers,
       SUM(churned) AS churners,
       ROUND(100.0*SUM(churned)/(SELECT SUM(churned) FROM c),1) AS pct_of_churners,
       ROUND(100.0*AVG(churned),1) AS churn_pct
FROM c GROUP BY 1;

-- 5. Scorecard trained on the train half only (naive-Bayes style log-odds points)
DROP TABLE IF EXISTS pts;
CREATE TABLE pts AS
WITH base AS (SELECT AVG(churned) AS p FROM c WHERE split = 'train'),
lv AS (
  SELECT 'contract' AS dim, Contract AS level, SUM(churned) AS k, COUNT(*) AS n FROM c WHERE split='train' GROUP BY 2
  UNION ALL SELECT 'internet', InternetService, SUM(churned), COUNT(*) FROM c WHERE split='train' GROUP BY 2
  UNION ALL SELECT 'payment', PaymentMethod, SUM(churned), COUNT(*) FROM c WHERE split='train' GROUP BY 2
  UNION ALL SELECT 'techsupport', TechSupport, SUM(churned), COUNT(*) FROM c WHERE split='train' GROUP BY 2
  UNION ALL SELECT 'security', OnlineSecurity, SUM(churned), COUNT(*) FROM c WHERE split='train' GROUP BY 2
  UNION ALL SELECT 'tenure', tenure_band, SUM(churned), COUNT(*) FROM c WHERE split='train' GROUP BY 2
  UNION ALL SELECT 'paperless', PaperlessBilling, SUM(churned), COUNT(*) FROM c WHERE split='train' GROUP BY 2
  UNION ALL SELECT 'senior', SeniorCitizen, SUM(churned), COUNT(*) FROM c WHERE split='train' GROUP BY 2)
SELECT dim, level,
       -- smoothed rate (add 20 pseudo-customers at the base rate), then log-odds vs base
       LN(((k + 20*b.p)/(n + 20)) / (1 - (k + 20*b.p)/(n + 20))) - LN(b.p/(1-b.p)) AS pts
FROM lv, base b;

-- 6. Score the test half and cut into deciles (1 = highest risk)
DROP TABLE IF EXISTS scored;
CREATE TABLE scored AS
SELECT t.customerID, t.churned, t.monthly,
       (SELECT pts FROM pts WHERE dim='contract'    AND level=t.Contract)
     + (SELECT pts FROM pts WHERE dim='internet'    AND level=t.InternetService)
     + (SELECT pts FROM pts WHERE dim='payment'     AND level=t.PaymentMethod)
     + (SELECT pts FROM pts WHERE dim='techsupport' AND level=t.TechSupport)
     + (SELECT pts FROM pts WHERE dim='security'    AND level=t.OnlineSecurity)
     + (SELECT pts FROM pts WHERE dim='tenure'      AND level=t.tenure_band)
     + (SELECT pts FROM pts WHERE dim='paperless'   AND level=t.PaperlessBilling)
     + (SELECT pts FROM pts WHERE dim='senior'      AND level=t.SeniorCitizen) AS score
FROM c t WHERE t.split = 'test';

SELECT decile, COUNT(*) AS n, SUM(churned) AS churners,
       ROUND(100.0*AVG(churned),1) AS churn_pct,
       ROUND(SUM(monthly),0) AS monthly_rev
FROM (SELECT *, NTILE(10) OVER (ORDER BY score DESC) AS decile FROM scored)
GROUP BY decile ORDER BY decile;
-- AUC on the test half is computed from the scored table (rank-sum), see README.
