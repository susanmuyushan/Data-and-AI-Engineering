USE ROLE SYSADMIN;
USE WAREHOUSE YUSHAN_WH;
USE SCHEMA CRICKET.CONSUMPTION;

-- v1
SELECT
    m.match_type_number AS match_id,
    dd.date_id,
    0 AS referee_id
FROM
    cricket.clean.match_detail_clean m
    JOIN date_dim dd
        ON m.event_date = dd.full_dt
WHERE m.match_type_number = 4683;

-- v2 with team
SELECT
    m.match_type_number AS match_id,
    dd.date_id,
    0 AS referee_id,
    ftd.team_id,
    std.team_id
FROM
    cricket.clean.match_detail_clean m
    JOIN date_dim dd
        ON m.event_date = dd.full_dt
    JOIN team_dim ftd
        ON m.first_team = ftd.team_name
    JOIN team_dim std
        ON m.second_team = std.team_name
WHERE m.match_type_number = 4683; 

-- v3 with match type
SELECT
    m.match_type_number AS match_id,
    dd.date_id,
    0 AS referee_id,
    ftd.team_id,
    std.team_id,
    mtd.match_type_id
FROM
    cricket.clean.match_detail_clean m
    JOIN date_dim dd
        ON m.event_date = dd.full_dt
    JOIN team_dim ftd
        ON m.first_team = ftd.team_name
    JOIN team_dim std
        ON m.second_team = std.team_name
    JOIN match_type_dim mtd
        ON m.match_type = mtd.match_type
WHERE m.match_type_number = 4683;

-- v4 venue
SELECT
    m.match_type_number AS match_id,
    dd.date_id,
    0 AS referee_id,
    ftd.team_id,
    std.team_id,
    mtd.match_type_id,
    vd.venue_id
FROM
    cricket.clean.match_detail_clean m
    JOIN date_dim dd
        ON m.event_date = dd.full_dt
    JOIN team_dim ftd
        ON m.first_team = ftd.team_name
    JOIN team_dim std
        ON m.second_team = std.team_name
    JOIN match_type_dim mtd
        ON m.match_type = mtd.match_type
    JOIN venue_dim vd
        ON m.venue = vd.venue_name
WHERE m.match_type_number = 4683;

INSERT INTO cricket.consumption.match_fact
SELECT
    m.match_type_number AS match_id,
    dd.date_id AS date_id,
    0 AS referee_id,
    ftd.team_id AS first_team_id,
    std.team_id AS second_team_id,
    mtd.match_type_id AS match_type_id,
    vd.venue_id AS venue_id,
    m.city AS city,
    50 AS total_overs,
    6 AS balls_per_over,

    MAX(
        CASE
            WHEN d.team_name = m.first_team THEN d.over
            ELSE 0
        END
    ) AS overs_played_by_team_a,

    SUM(
        CASE
            WHEN d.team_name = m.first_team THEN 1
            ELSE 0
        END
    ) AS bowls_played_by_team_a,

    SUM(
        CASE
            WHEN d.team_name = m.first_team THEN d.extras
            ELSE 0
        END
    ) AS extra_bowls_played_by_team_a,

    SUM(
        CASE
            WHEN d.team_name = m.first_team THEN d.extra_runs
            ELSE 0
        END
    ) AS extra_runs_scored_by_team_a,

    0 AS fours_by_team_a,
    0 AS sixes_by_team_a,

    (
        SUM(
            CASE
                WHEN d.team_name = m.first_team THEN d.runs
                ELSE 0
            END
        )
        +
        SUM(
            CASE
                WHEN d.team_name = m.first_team THEN d.extra_runs
                ELSE 0
            END
        )
    ) AS total_score_by_team_a,

    SUM(
        CASE
            WHEN d.team_name = m.first_team
                 AND player_out IS NOT NULL
            THEN 1
            ELSE 0
        END
    ) AS wicket_lost_by_team_a,

    MAX(
        CASE
            WHEN d.team_name = m.second_team THEN d.over
            ELSE 0
        END
    ) AS overs_played_by_team_b,

    SUM(
        CASE
            WHEN d.team_name = m.second_team THEN 1
            ELSE 0
        END
    ) AS bowls_played_by_team_b,

    SUM(
        CASE
            WHEN d.team_name = m.second_team THEN d.extras
            ELSE 0
        END
    ) AS extra_bowls_played_by_team_b,

    SUM(
        CASE
            WHEN d.team_name = m.second_team THEN d.extra_runs
            ELSE 0
        END
    ) AS extra_runs_scored_by_team_b,

    0 AS fours_by_team_b,
    0 AS sixes_by_team_b,

    (
        SUM(
            CASE
                WHEN d.team_name = m.second_team THEN d.runs
                ELSE 0
            END
        )
        +
        SUM(
            CASE
                WHEN d.team_name = m.second_team THEN d.extra_runs
                ELSE 0
            END
        )
    ) AS total_score_by_team_b,

    SUM(
        CASE
            WHEN d.team_name = m.second_team
                 AND player_out IS NOT NULL
            THEN 1
            ELSE 0
        END
    ) AS wicket_lost_by_team_b,

    tw.team_id AS toss_winner_team_id,
    m.toss_decision AS toss_decision,
    m.matach_result AS match_result,
    mw.team_id AS winner_team_id

FROM cricket.clean.match_detail_clean m

JOIN date_dim dd
    ON m.event_date = dd.full_dt

JOIN team_dim ftd
    ON m.first_team = ftd.team_name

JOIN team_dim std
    ON m.second_team = std.team_name

JOIN match_type_dim mtd
    ON m.match_type = mtd.match_type

JOIN venue_dim vd
    ON m.venue = vd.venue_name
    AND m.city = vd.city

JOIN cricket.clean.delivery_clean_tbl d
    ON d.match_type_number = m.match_type_number

JOIN team_dim tw
    ON m.toss_winner = tw.team_name

JOIN team_dim mw
    ON m.winner = mw.team_name

-- WHERE m.match_type_number = 4683

GROUP BY
    m.match_type_number,
    date_id,
    referee_id,
    first_team_id,
    second_team_id,
    match_type_id,
    venue_id,
    m.city,
    total_overs,
    toss_winner_team_id,
    toss_decision,
    match_result,
    winner_team_id;

SELECT *
FROM match_fact
WHERE match_id = 4683;

DESC TABLE cricket.consumption.match_fact;