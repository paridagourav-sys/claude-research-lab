-- Article: Does a big launch mean a game will last?
-- Question: which early number says more about how a game is doing a year after launch?
-- Split the games in half by each number, inside each type of game. Then count, out of 100 in each half,
-- how many were ahead of the typical game of their type at month 12.
-- Article figures, higher half against lower half: kept to month 3 = 73 and 27, reviews = 54 and 46, launch peak = 38 and 62.
-- The peak is stored as a rank within its type, which is all a split in half needs.
WITH long AS (
  SELECT type, steam_id, 'year_on' AS measure, month_12_vs_month_1_pct AS value FROM game_launches
  UNION ALL SELECT type, steam_id, '1 players kept to month 3', kept_month_3_pct FROM game_launches
  UNION ALL SELECT type, steam_id, '2 launch reviews', positive_reviews_pct FROM game_launches
  UNION ALL SELECT type, steam_id, '3 launch peak', peak_rank_in_type FROM game_launches
),
ranked AS (
  SELECT type, measure, value,
         ROW_NUMBER() OVER (PARTITION BY type, measure ORDER BY value) AS n,
         COUNT(*) OVER (PARTITION BY type, measure) AS total
  FROM long
),
typical AS (
  SELECT type, measure, AVG(value) AS middle FROM ranked WHERE n IN ((total + 1) / 2, (total + 2) / 2) GROUP BY type, measure
),
above AS (
  SELECT l.type, l.steam_id, l.measure, l.value > t.middle AS higher FROM long l JOIN typical t USING (type, measure)
)
SELECT SUBSTR(a.measure, 3) AS split_by,
       CASE WHEN a.higher THEN 'higher half' ELSE 'lower half' END AS half,
       COUNT(*) AS games,
       ROUND(100.0 * AVG(y.higher)) AS ahead_of_their_type_out_of_100
FROM above a JOIN above y ON y.steam_id = a.steam_id AND y.measure = 'year_on'
WHERE a.measure <> 'year_on'
GROUP BY a.measure, a.higher
ORDER BY a.measure, a.higher DESC;

-- The same test for big jumps in players: how many still left the game with more players a year later?
-- Article figures: gain kept after three months = 84 and 64, size of the jump = 78 and 70.
WITH long AS (
  SELECT rowid AS jump, '1 gain kept after three months' AS measure, gain_kept_after_3_months_pct AS value, more_players_a_year_later AS up FROM game_jumps
  UNION ALL SELECT rowid, '2 size of the jump', times_bigger_at_top, more_players_a_year_later FROM game_jumps
),
ranked AS (
  SELECT measure, value,
         ROW_NUMBER() OVER (PARTITION BY measure ORDER BY value) AS n,
         COUNT(*) OVER (PARTITION BY measure) AS total
  FROM long
),
typical AS (
  SELECT measure, AVG(value) AS middle FROM ranked WHERE n IN ((total + 1) / 2, (total + 2) / 2) GROUP BY measure
)
SELECT SUBSTR(l.measure, 3) AS split_by,
       CASE WHEN l.value > t.middle THEN 'higher half' ELSE 'lower half' END AS half,
       COUNT(*) AS jumps,
       ROUND(100.0 * AVG(l.up)) AS more_players_a_year_later_out_of_100
FROM long l JOIN typical t USING (measure)
GROUP BY l.measure, l.value > t.middle
ORDER BY l.measure, half;
