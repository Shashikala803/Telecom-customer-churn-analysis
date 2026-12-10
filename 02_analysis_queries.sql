-- Telecom Customer Churn Analysis: analytical queries (SQLite 3)
-- Run against the `customers` table created by src/analysis.py (outputs/telco.db)
-- ChurnFlag = 1 if the customer churned, so AVG(ChurnFlag) = churn rate.

-- Q1. Overall churn rate
SELECT COUNT(*) AS customers,
       SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) AS churned,
       ROUND(100.0 * AVG(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END), 2) AS churn_rate_pct
FROM customers;

-- Q2. Churn by contract type
SELECT Contract,
       COUNT(*) AS customers,
       SUM(ChurnFlag) AS churned,
       ROUND(100.0 * AVG(ChurnFlag), 2) AS churn_rate_pct,
       ROUND(AVG(MonthlyCharges), 2) AS avg_monthly
FROM customers
GROUP BY Contract
ORDER BY churn_rate_pct DESC;

-- Q3. Churn by tenure group (CASE)
SELECT CASE
         WHEN tenure <= 12 THEN '0-12 months'
         WHEN tenure <= 24 THEN '13-24 months'
         WHEN tenure <= 48 THEN '25-48 months'
         ELSE '49-72 months' END AS tenure_group,
       COUNT(*) AS customers,
       ROUND(100.0 * AVG(ChurnFlag), 2) AS churn_rate_pct
FROM customers
GROUP BY tenure_group
ORDER BY MIN(tenure);

-- Q4. Churn by payment method
SELECT PaymentMethod,
       COUNT(*) AS customers,
       ROUND(100.0 * AVG(ChurnFlag), 2) AS churn_rate_pct
FROM customers
GROUP BY PaymentMethod
ORDER BY churn_rate_pct DESC;

-- Q5. Revenue exposure (scalar subquery)
SELECT Churn,
       COUNT(*) AS customers,
       ROUND(SUM(MonthlyCharges), 2) AS monthly_revenue,
       ROUND(100.0 * SUM(MonthlyCharges) /
             (SELECT SUM(MonthlyCharges) FROM customers), 2) AS revenue_share_pct
FROM customers
GROUP BY Churn;

-- Q6. Internet service x tech support
SELECT InternetService, TechSupport,
       COUNT(*) AS customers,
       ROUND(100.0 * AVG(ChurnFlag), 2) AS churn_rate_pct
FROM customers
WHERE InternetService <> 'No'
GROUP BY InternetService, TechSupport
ORDER BY InternetService, TechSupport;

-- Q7. Rule-based risk flags (CTE)
WITH flagged AS (
  SELECT customerID, ChurnFlag, MonthlyCharges,
         (CASE WHEN Contract = 'Month-to-month' THEN 1 ELSE 0 END
        + CASE WHEN tenure <= 12 THEN 1 ELSE 0 END
        + CASE WHEN InternetService = 'Fiber optic' THEN 1 ELSE 0 END
        + CASE WHEN PaymentMethod = 'Electronic check' THEN 1 ELSE 0 END
        + CASE WHEN TechSupport = 'No' THEN 1 ELSE 0 END) AS risk_flags
  FROM customers)
SELECT risk_flags,
       COUNT(*) AS customers,
       ROUND(100.0 * AVG(ChurnFlag), 2) AS churn_rate_pct,
       ROUND(SUM(MonthlyCharges), 2) AS monthly_revenue
FROM flagged
GROUP BY risk_flags
ORDER BY risk_flags;

-- Q8. Ranking segments (window function)
SELECT Contract, InternetService,
       ROUND(100.0 * AVG(ChurnFlag), 2) AS churn_rate_pct,
       RANK() OVER (ORDER BY AVG(ChurnFlag) DESC) AS risk_rank
FROM customers
GROUP BY Contract, InternetService
ORDER BY risk_rank
LIMIT 5;

