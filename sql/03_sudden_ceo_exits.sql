-- Article: What happens to a company when its CEO leaves overnight?
-- Question: did naming a successor the same day go with a better three months?
-- Returns are percentage points against the S&P 500. CBS has no usable price history.
-- Eight cases: a pattern to look at, not a cause.
SELECT company, year, named_same_day, excess_day1_pts, excess_3m_pts
FROM ceo_exits
ORDER BY named_same_day, excess_3m_pts;
