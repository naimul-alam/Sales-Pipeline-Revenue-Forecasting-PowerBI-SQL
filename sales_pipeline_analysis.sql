-- ============================================================================
-- Project: Sales Pipeline & Revenue Forecasting Analysis
-- Database: PostgreSQL
-- Author: Naimul Alam
-- ============================================================================

-- 1. Clean and standardize raw deals joined with account and rep metadata
CREATE OR REPLACE VIEW vw_clean_sales_pipeline AS
SELECT
    d.deal_id,
    COALESCE(TRIM(a.company_name), 'Unknown Account') AS company_name,
    COALESCE(a.industry, 'Other') AS industry,
    a.region,
    r.rep_name,
    d.deal_stage,
    d.deal_amount,
    CASE
        WHEN d.deal_stage = 'Closed Won' THEN 1.00
        WHEN d.deal_stage = 'Negotiation' THEN 0.70
        WHEN d.deal_stage = 'Proposal Sent' THEN 0.45
        WHEN d.deal_stage = 'Qualified' THEN 0.25
        WHEN d.deal_stage = 'Closed Lost' THEN 0.00
        ELSE 0.10
    END AS win_probability,
    d.created_date,
    d.expected_close_date,
    d.actual_close_date,
    CASE
        WHEN d.actual_close_date IS NOT NULL
        THEN (d.actual_close_date - d.created_date)
        ELSE NULL
    END AS sales_cycle_days
FROM sales_deals d
LEFT JOIN accounts a ON d.account_id = a.account_id
LEFT JOIN sales_reps r ON d.rep_id = r.rep_id
WHERE d.deal_amount > 0;

-- 2. Monthly Pipeline & Weighted Revenue Forecast View
CREATE OR REPLACE VIEW vw_monthly_revenue_forecast AS
SELECT
    DATE_TRUNC('month', expected_close_date)::DATE AS forecast_month,
    COUNT(deal_id) AS total_deals,
    SUM(deal_amount) AS gross_pipeline_value,
    ROUND(SUM(deal_amount * win_probability), 2) AS weighted_forecast_revenue,
    SUM(CASE WHEN deal_stage = 'Closed Won' THEN deal_amount ELSE 0 END) AS closed_won_revenue
FROM vw_clean_sales_pipeline
GROUP BY 1
ORDER BY 1;

-- 3. Stage-by-Stage Conversion & Cycle Time Breakdown
SELECT
    deal_stage,
    COUNT(deal_id) AS deal_count,
    SUM(deal_amount) AS stage_value,
    ROUND(AVG(deal_amount), 2) AS avg_deal_size,
    ROUND(AVG(sales_cycle_days), 1) AS avg_days_to_close
FROM vw_clean_sales_pipeline
GROUP BY deal_stage
ORDER BY stage_value DESC;

-- 4. Sales Rep Performance & Win Rate Summary
SELECT
    rep_name,
    COUNT(deal_id) AS assigned_deals,
    COUNT(CASE WHEN deal_stage = 'Closed Won' THEN 1 END) AS won_deals,
    ROUND(
        100.0 * COUNT(CASE WHEN deal_stage = 'Closed Won' THEN 1 END) / NULLIF(COUNT(deal_id), 0),
        2
    ) AS win_rate_pct,
    SUM(CASE WHEN deal_stage = 'Closed Won' THEN deal_amount ELSE 0 END) AS total_won_revenue
FROM vw_clean_sales_pipeline
GROUP BY rep_name
HAVING COUNT(deal_id) >= 5
ORDER BY total_won_revenue DESC;
