-- ============================================================================
-- PesaPap Growth Analytics — Data Validation & Business Queries (a - h)
-- ============================================================================

-- Data Validation: Find and count transactions where txn_date occurs before the user's signup_date
SELECT
    COUNT(*) AS pre_signup_txn_count,
    COUNT(DISTINCT t.user_id) AS affected_users,
    ROUND(COALESCE(SUM(t.amount), 0), 2) AS pre_signup_amount_total,
    MIN(t.txn_date) AS earliest_pre_signup_txn,
    MAX(u.signup_date) AS latest_affected_signup
FROM transactions AS t
INNER JOIN users AS u
    ON t.user_id = u.user_id
WHERE DATE(t.txn_date) < DATE(u.signup_date);

-- Question a: What are the total transactions, transacting users, total amount, and average transaction amount by product?
SELECT
    t.product,
    COUNT(*) AS txn_count,
    COUNT(DISTINCT t.user_id) AS transacting_users,
    ROUND(SUM(t.amount), 2) AS total_amount,
    ROUND(AVG(t.amount), 2) AS avg_amount
FROM transactions AS t
GROUP BY t.product
ORDER BY total_amount DESC;

-- Question b: How do total users, transacting users, and transaction volume compare across counties?
SELECT
    u.county,
    COUNT(DISTINCT u.user_id) AS total_users,
    COUNT(DISTINCT t.user_id) AS transacting_users,
    COUNT(t.txn_id) AS txn_count,
    ROUND(COALESCE(SUM(t.amount), 0), 2) AS total_amount,
    ROUND(COALESCE(AVG(t.amount), 0), 2) AS avg_txn_amount
FROM users AS u
LEFT JOIN transactions AS t
    ON u.user_id = t.user_id
GROUP BY u.county
ORDER BY total_amount DESC;

-- Question c: Which acquisition channels bring the most users and highest total transaction value?
SELECT
    u.acquisition_channel,
    COUNT(DISTINCT u.user_id) AS total_users,
    COUNT(DISTINCT t.user_id) AS active_users,
    ROUND(100.0 * COUNT(DISTINCT t.user_id) / NULLIF(COUNT(DISTINCT u.user_id), 0), 2) AS activation_rate_pct,
    ROUND(COALESCE(SUM(t.amount), 0), 2) AS total_amount
FROM users AS u
LEFT JOIN transactions AS t
    ON u.user_id = t.user_id
GROUP BY u.acquisition_channel
ORDER BY total_amount DESC;

-- Question d: What is the transaction frequency and total spend per active user?
SELECT
    t.user_id,
    u.county,
    u.acquisition_channel,
    COUNT(t.txn_id) AS total_txns,
    ROUND(SUM(t.amount), 2) AS total_spend,
    ROUND(AVG(t.amount), 2) AS avg_spend,
    MIN(t.txn_date) AS first_txn_date,
    MAX(t.txn_date) AS last_txn_date
FROM transactions AS t
INNER JOIN users AS u
    ON t.user_id = u.user_id
GROUP BY t.user_id, u.county, u.acquisition_channel
ORDER BY total_spend DESC;

-- Question e: How many users sign up each month and what percentage complete at least one transaction?
SELECT
    STRFTIME('%Y-%m', u.signup_date) AS signup_month,
    COUNT(DISTINCT u.user_id) AS signups,
    COUNT(DISTINCT t.user_id) AS users_with_txns,
    ROUND(100.0 * COUNT(DISTINCT t.user_id) / NULLIF(COUNT(DISTINCT u.user_id), 0), 2) AS pct_with_txns
FROM users AS u
LEFT JOIN transactions AS t
    ON u.user_id = t.user_id
GROUP BY STRFTIME('%Y-%m', u.signup_date)
ORDER BY signup_month;

-- Question f: What is the sample size and conversion rate for Group A vs. Group B in the onboarding experiment?
SELECT
    e."group" AS experiment_group,
    COUNT(*) AS n_users,
    SUM(e.converted) AS conversions,
    ROUND(100.0 * AVG(e.converted), 2) AS conversion_rate_pct
FROM experiment AS e
GROUP BY e."group"
ORDER BY e."group";

-- Question g: How does monthly transaction volume change month-over-month, and how is each month classified?
WITH monthly_txns AS (
    SELECT
        STRFTIME('%Y-%m', txn_date) AS txn_month,
        COUNT(*) AS txn_count,
        ROUND(SUM(amount), 2) AS total_amount
    FROM transactions
    GROUP BY STRFTIME('%Y-%m', txn_date)
),
monthly_with_lag AS (
    SELECT
        txn_month,
        txn_count,
        total_amount,
        LAG(total_amount) OVER (ORDER BY txn_month) AS prev_month_amount,
        LAG(txn_count) OVER (ORDER BY txn_month) AS prev_month_txns
    FROM monthly_txns
)
SELECT
    txn_month,
    txn_count,
    prev_month_txns,
    total_amount,
    prev_month_amount,
    ROUND(total_amount - prev_month_amount, 2) AS mom_amount_diff,
    ROUND(
        100.0 * (total_amount - prev_month_amount) / NULLIF(prev_month_amount, 0),
        2
    ) AS mom_growth_pct,
    CASE
        WHEN prev_month_amount IS NULL THEN 'Baseline Month'
        WHEN total_amount > prev_month_amount THEN 'Growing'
        WHEN total_amount < prev_month_amount THEN 'Declining'
        ELSE 'Flat'
    END AS mom_status
FROM monthly_with_lag
ORDER BY txn_month;

-- Question h: How does each product's monthly revenue compare against its prior month and classify growth momentum?
WITH product_monthly AS (
    SELECT
        product,
        STRFTIME('%Y-%m', txn_date) AS txn_month,
        ROUND(SUM(amount), 2) AS monthly_amount
    FROM transactions
    GROUP BY product, STRFTIME('%Y-%m', txn_date)
),
product_lagged AS (
    SELECT
        product,
        txn_month,
        monthly_amount,
        LAG(monthly_amount) OVER (PARTITION BY product ORDER BY txn_month) AS prev_monthly_amount
    FROM product_monthly
)
SELECT
    product,
    txn_month,
    monthly_amount,
    prev_monthly_amount,
    ROUND(monthly_amount - prev_monthly_amount, 2) AS diff_vs_prev_month,
    ROUND(
        100.0 * (monthly_amount - prev_monthly_amount) / NULLIF(prev_monthly_amount, 0),
        2
    ) AS pct_change_vs_prev_month,
    CASE
        WHEN prev_monthly_amount IS NULL THEN 'Initial Period'
        WHEN (monthly_amount - prev_monthly_amount) / NULLIF(prev_monthly_amount, 0) >= 0.05 THEN 'Accelerating'
        WHEN (monthly_amount - prev_monthly_amount) / NULLIF(prev_monthly_amount, 0) <= -0.05 THEN 'Contracting'
        ELSE 'Steady'
    END AS momentum_tier
FROM product_lagged
ORDER BY product, txn_month;
