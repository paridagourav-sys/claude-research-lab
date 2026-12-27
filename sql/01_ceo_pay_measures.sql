-- Article: What one disclosure measure can't tell you about CEO pay
-- Question: how often is each measure type listed as important,
-- and how often is it the one the company designates?
-- Expected: cash flow listed by 78 of 197, designated by 10.
WITH types(measure) AS (
  VALUES ('Profit / income'), ('TSR / stock price'), ('EPS'),
         ('Revenue / sales'), ('Cash flow'), ('Return on capital')
)
SELECT
  measure,
  SUM(CASE WHEN measure_bucket = measure THEN 1 ELSE 0 END) AS designated,
  SUM(CASE WHEN '; ' || listed_buckets || '; ' LIKE '%; ' || measure || '; %' THEN 1 ELSE 0 END) AS listed,
  COUNT(*) AS companies
FROM types CROSS JOIN ceo_pay_measures
GROUP BY measure
ORDER BY listed DESC;
