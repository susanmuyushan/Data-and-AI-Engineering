-- lets quickly validate the data set.
-- India vs England (2023-Oct-29)

SELECT *
FROM cricket.clean.match_detail_clean
WHERE match_type_number = 4686;


-- by batsman
SELECT
    team_name,
    batter,
    SUM(runs)
FROM delivery_clean_tbl
WHERE match_type_number = 4686
GROUP BY team_name, batter
ORDER BY 1, 2, 3 DESC;


-- by team
SELECT
    team_name,
    SUM(runs) + SUM(extra_runs)
FROM delivery_clean_tbl
WHERE match_type_number = 4686
GROUP BY team_name
ORDER BY 1, 2 DESC;