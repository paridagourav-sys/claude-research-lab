-- Note: case-notes/two-ceos-one-name.md
-- Question: when a proxy lists two or more CEOs, does the tool pair each name with its own pay?
-- Expected: 7 filings; 4 show one CEO's pay under another's name, 3 show zero.
SELECT company, tool_name, tool_total, total_belongs_to, named_ceo_total
FROM two_ceo_checks
ORDER BY tool_total DESC;

SELECT
  SUM(CASE WHEN tool_total > 0 AND tool_name <> total_belongs_to THEN 1 ELSE 0 END) AS wrong_person,
  SUM(CASE WHEN tool_total = 0 THEN 1 ELSE 0 END) AS showed_zero,
  COUNT(*) AS filings
FROM two_ceo_checks;
