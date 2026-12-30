
-- 1. SPEND ANALYSIS BY CATEGORY

SELECT
    c.category_name,
    COUNT(*) AS total_po_lines,
    SUM(pol.line_value) AS total_spend_mxn
FROM fact_po_line pol
INNER JOIN dim_category c
    ON pol.category_id = c.category_id
GROUP BY c.category_name
ORDER BY total_spend_mxn DESC;


-- 2. SPEND ANALYSIS BY SUPPLIER

SELECT
    s.supplier_id,
    s.supplier_name,
    COUNT(DISTINCT poh.po_id) AS total_pos,
    COUNT(pol.po_line_id) AS total_po_lines,
    SUM(pol.line_value) AS total_spend_mxn
FROM fact_po_header poh
INNER JOIN fact_po_line pol
    ON poh.po_id = pol.po_id
INNER JOIN dim_supplier s
    ON poh.supplier_id = s.supplier_id
GROUP BY
    s.supplier_id,
    s.supplier_name
ORDER BY total_spend_mxn DESC;


-- 3. SPEND ANALYSIS BY SITE

SELECT
    si.site_id,
    si.site_name,
    COUNT(DISTINCT poh.po_id) AS total_pos,
    COUNT(pol.po_line_id) AS total_po_lines,
    SUM(pol.line_value) AS total_spend_mxn
FROM fact_po_header poh
INNER JOIN fact_po_line pol
    ON poh.po_id = pol.po_id
INNER JOIN dim_site si
    ON poh.site_id = si.site_id
GROUP BY
    si.site_id,
    si.site_name
ORDER BY total_spend_mxn DESC;


-- 4. SPEND ANALYSIS BY COST CENTER

SELECT
    cc.cost_center_id,
    cc.cost_center_name,
    COUNT(pol.po_line_id) AS total_po_lines,
    SUM(pol.line_value) AS total_spend_mxn
FROM fact_po_header poh
INNER JOIN fact_po_line pol
    ON poh.po_id = pol.po_id
INNER JOIN dim_cost_center cc
    ON pol.cost_center_id = cc.cost_center_id
GROUP BY
    cc.cost_center_id,
    cc.cost_center_name
ORDER BY total_spend_mxn DESC;


-- 5. SPEND ANALYSIS BY FINANCIAL CLASS

SELECT
    financial_class,
    COUNT(*) AS total_po_lines,
    SUM(line_value) AS total_spend_mxn,
    ROUND(
        SUM(line_value) * 100.0 /
        (SELECT SUM(line_value) FROM fact_po_line),
        2
    ) AS spend_percentage
FROM fact_po_line
GROUP BY financial_class
ORDER BY total_spend_mxn DESC;

-- =====================================================
-- NOVA AUTOMOTIVE SYSTEMS
-- PROCUREMENT INTELLIGENCE 360
-- SQL ANALYTICS - CONTINUATION
-- Simulated project | Synthetic data
-- =====================================================


-- =====================================================
-- 6. SUPPLIER PERFORMANCE - LEAD TIME
-- =====================================================

-- 6.1 Overall Lead Time

SELECT
    COUNT(*) AS total_receipts,
    ROUND(
        AVG(DATEDIFF(gr.receipt_date, poh.po_date)), 2
    ) AS avg_lead_time_days,
    MIN(DATEDIFF(gr.receipt_date, poh.po_date))
        AS min_lead_time_days,
    MAX(DATEDIFF(gr.receipt_date, poh.po_date))
        AS max_lead_time_days
FROM fact_goods_receipt gr
INNER JOIN fact_po_line pol
    ON gr.po_line_id = pol.po_line_id
INNER JOIN fact_po_header poh
    ON pol.po_id = poh.po_id;


-- 6.2 Lead Time by Supplier
-- Minimum sample: 5 receipts

SELECT
    s.supplier_id,
    s.supplier_name,
    COUNT(*) AS total_receipts,
    ROUND(
        AVG(DATEDIFF(gr.receipt_date, poh.po_date)), 2
    ) AS avg_lead_time_days,
    MIN(DATEDIFF(gr.receipt_date, poh.po_date))
        AS min_lead_time_days,
    MAX(DATEDIFF(gr.receipt_date, poh.po_date))
        AS max_lead_time_days
FROM fact_goods_receipt gr
INNER JOIN fact_po_line pol
    ON gr.po_line_id = pol.po_line_id
INNER JOIN fact_po_header poh
    ON pol.po_id = poh.po_id
INNER JOIN dim_supplier s
    ON poh.supplier_id = s.supplier_id
GROUP BY
    s.supplier_id,
    s.supplier_name
HAVING COUNT(*) >= 5
ORDER BY avg_lead_time_days DESC;


-- 6.3 OTD - Promised Delivery Date Availability
-- OTD cannot be calculated because promised dates are missing.

SELECT
    COUNT(*) AS total_po_lines,
    SUM(
        CASE WHEN promised_delivery_date IS NULL
        THEN 1 ELSE 0 END
    ) AS missing_promised_dates,
    SUM(
        CASE WHEN promised_delivery_date IS NOT NULL
        THEN 1 ELSE 0 END
    ) AS available_promised_dates
FROM fact_po_line;


-- =====================================================
-- 7. POTENTIAL SAVINGS ANALYSIS
-- Price gap vs. alternative supplier quotation
-- This is NOT realized or validated savings.
-- =====================================================

-- 7.1 Potential Savings - Overall

WITH awarded AS (
    SELECT
        pol.po_line_id,
        pol.awarded_quote_line_id,
        pol.quantity_ordered,
        pol.category_id,
        sq.rfq_id,
        sq.quoted_unit_price AS awarded_unit_price
    FROM fact_po_line pol
    INNER JOIN fact_supplier_quote sq
        ON pol.awarded_quote_line_id = sq.quote_line_id
),
alternatives AS (
    SELECT
        a.po_line_id,
        a.quantity_ordered,
        a.category_id,
        a.awarded_unit_price,
        MIN(sq.quoted_unit_price) AS alternative_unit_price
    FROM awarded a
    INNER JOIN fact_supplier_quote sq
        ON a.rfq_id = sq.rfq_id
    WHERE
        sq.quote_line_id <> a.awarded_quote_line_id
        AND sq.quoted_unit_price >= a.awarded_unit_price
    GROUP BY
        a.po_line_id,
        a.quantity_ordered,
        a.category_id,
        a.awarded_unit_price
)
SELECT
    COUNT(*) AS comparable_po_lines,
    ROUND(
        SUM(quantity_ordered * awarded_unit_price), 2
    ) AS awarded_value_mxn,
    ROUND(
        SUM(quantity_ordered * alternative_unit_price), 2
    ) AS alternative_value_mxn,
    ROUND(
        SUM(
            quantity_ordered *
            (alternative_unit_price - awarded_unit_price)
        ), 2
    ) AS potential_savings_mxn,
    ROUND(
        SUM(
            quantity_ordered *
            (alternative_unit_price - awarded_unit_price)
        ) * 100.0 /
        SUM(quantity_ordered * alternative_unit_price), 2
    ) AS potential_savings_percentage
FROM alternatives;


-- 7.2 Potential Savings by Category

WITH awarded AS (
    SELECT
        pol.po_line_id,
        pol.awarded_quote_line_id,
        pol.quantity_ordered,
        pol.category_id,
        sq.rfq_id,
        sq.quoted_unit_price AS awarded_unit_price
    FROM fact_po_line pol
    INNER JOIN fact_supplier_quote sq
        ON pol.awarded_quote_line_id = sq.quote_line_id
),
alternatives AS (
    SELECT
        a.po_line_id,
        a.quantity_ordered,
        a.category_id,
        a.awarded_unit_price,
        MIN(sq.quoted_unit_price) AS alternative_unit_price
    FROM awarded a
    INNER JOIN fact_supplier_quote sq
        ON a.rfq_id = sq.rfq_id
    WHERE
        sq.quote_line_id <> a.awarded_quote_line_id
        AND sq.quoted_unit_price >= a.awarded_unit_price
    GROUP BY
        a.po_line_id,
        a.quantity_ordered,
        a.category_id,
        a.awarded_unit_price
)
SELECT
    c.category_name,
    COUNT(*) AS comparable_po_lines,
    ROUND(
        SUM(
            quantity_ordered *
            (alternative_unit_price - awarded_unit_price)
        ), 2
    ) AS potential_savings_mxn
FROM alternatives a
INNER JOIN dim_category c
    ON a.category_id = c.category_id
GROUP BY c.category_name
ORDER BY potential_savings_mxn DESC;


-- =====================================================
-- 8. BUDGET ANALYSIS
-- =====================================================

-- 8.1 Annual Budget Validation

SELECT
    fiscal_year,
    COUNT(*) AS annual_budget_lines,
    ROUND(SUM(annual_budget_mxn), 2) AS annual_budget_mxn
FROM dim_budget_line
GROUP BY fiscal_year
ORDER BY fiscal_year;


-- 8.2 Monthly Budget Validation

SELECT
    fiscal_year,
    COUNT(*) AS monthly_budget_records,
    ROUND(SUM(monthly_budget_mxn), 2) AS monthly_budget_mxn
FROM fact_budget_monthly
GROUP BY fiscal_year
ORDER BY fiscal_year;


-- 8.3 Annual vs. Monthly Budget Reconciliation

SELECT
    b.fiscal_year,
    ROUND(SUM(b.annual_budget_mxn), 2)
        AS annual_budget_mxn,
    ROUND(m.monthly_budget_mxn, 2)
        AS monthly_budget_mxn,
    ROUND(
        SUM(b.annual_budget_mxn) - m.monthly_budget_mxn, 2
    ) AS budget_difference_mxn
FROM dim_budget_line b
INNER JOIN (
    SELECT
        fiscal_year,
        SUM(monthly_budget_mxn) AS monthly_budget_mxn
    FROM fact_budget_monthly
    GROUP BY fiscal_year
) m
    ON b.fiscal_year = m.fiscal_year
GROUP BY
    b.fiscal_year,
    m.monthly_budget_mxn
ORDER BY b.fiscal_year;


-- 8.4 Monthly Budget Distribution

SELECT
    month_number,
    ROUND(SUM(monthly_budget_mxn), 2)
        AS monthly_budget_mxn
FROM fact_budget_monthly
WHERE fiscal_year = 2027
GROUP BY month_number
ORDER BY month_number;


-- 8.5 Historical Spend by Year

SELECT
    YEAR(po_date) AS fiscal_year,
    COUNT(DISTINCT po_id) AS total_pos,
    ROUND(SUM(total_spend), 2) AS total_spend_mxn
FROM (
    SELECT
        poh.po_id,
        poh.po_date,
        SUM(pol.line_value) AS total_spend
    FROM fact_po_header poh
    INNER JOIN fact_po_line pol
        ON poh.po_id = pol.po_id
    GROUP BY poh.po_id, poh.po_date
) historical_spend
GROUP BY YEAR(po_date)
ORDER BY fiscal_year;


-- =====================================================
-- END OF SQL ANALYTICS
-- =====================================================
