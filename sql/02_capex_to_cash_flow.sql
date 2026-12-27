-- Article: Who's paying for the AI build-out?
-- Question: what share of operating cash flow went into capex, over 12 months?
-- Expected: 64% to September 2025 and 95% to September 2026.
-- The article's 54% for March 2023 needs 2022 quarters, which this file doesn't include.
-- Oracle's quarters end a month earlier and are filed under the matching calendar quarter.
WITH by_quarter AS (
  SELECT calendar_quarter, SUM(capex) AS capex, SUM(ocf) AS ocf
  FROM capex_quarterly
  GROUP BY calendar_quarter
),
trailing AS (
  SELECT
    calendar_quarter,
    SUM(capex) OVER w AS capex_12m,
    SUM(ocf)   OVER w AS ocf_12m,
    COUNT(*)   OVER w AS quarters
  FROM by_quarter
  WINDOW w AS (ORDER BY calendar_quarter ROWS BETWEEN 3 PRECEDING AND CURRENT ROW)
)
SELECT calendar_quarter, ROUND(100.0 * capex_12m / ocf_12m, 1) AS capex_pct_of_ocf
FROM trailing
WHERE quarters = 4
ORDER BY calendar_quarter;

-- The press figure is one quarter for four companies. Expected: 61.2% then 115.1%.
SELECT calendar_quarter, ROUND(100.0 * SUM(capex) / SUM(ocf), 1) AS capex_pct_of_ocf
FROM capex_quarterly
WHERE ticker <> 'ORCL' AND calendar_quarter IN ('2025 Q3', '2026 Q3')
GROUP BY calendar_quarter
ORDER BY calendar_quarter;

-- How the gap was filled, latest 12 months, $ billion.
SELECT
  ticker,
  ROUND(ocf / 1000.0, 1)           AS operating_cash_flow,
  ROUND(capex / 1000.0, 1)         AS capex,
  ROUND(payouts / 1000.0, 1)       AS buybacks_and_dividends,
  ROUND(net_borrowing / 1000.0, 1) AS net_borrowing,
  ROUND(new_shares / 1000.0, 1)    AS new_shares
FROM capex_funding_12m;
