-- Article: Does it matter if everyone stops playing your game?
-- Question: of every 100 players in the first full month, how many are left in month 11?
-- Compare within a type: a single-player game and a live game lose players for different reasons.
-- No type average here: one game (Escape from Tarkov) would pull the live figure far off the rest.
SELECT type, game, kept_month_11_pct
FROM games_players_kept
WHERE kept_month_11_pct IS NOT NULL
ORDER BY type, kept_month_11_pct DESC;
