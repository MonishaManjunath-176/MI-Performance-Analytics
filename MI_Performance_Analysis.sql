-- =====================================================
-- MUMBAI INDIANS PERFORMANCE & IPL BENCHMARKING PROJECT
-- MySQL Analysis
-- =====================================================

USE mi_analytics;


-- =====================================================
-- SECTION 1: MATCHES DATA TRANSFORMATION
-- =====================================================

-- Clear previous transformed records before reloading.
DELETE FROM matches;

INSERT INTO matches
SELECT
    CAST(id AS UNSIGNED),
    season,
    city,
    STR_TO_DATE(date, '%Y-%m-%d'),
    match_type,
    player_of_match,
    venue,
    team1,
    team2,
    toss_winner,
    toss_decision,
    winner,
    result,
    CAST(NULLIF(NULLIF(result_margin, ''), 'NA') AS SIGNED),
    CAST(NULLIF(NULLIF(target_runs, ''), 'NA') AS SIGNED),
    CAST(NULLIF(NULLIF(target_overs, ''), 'NA') AS DECIMAL(5,2)),
    super_over,
    method,
    umpire1,
    umpire2
FROM matches_raw;

SELECT COUNT(*) AS total_matches
FROM matches;


-- =====================================================
-- SECTION 2: DELIVERIES DATA TRANSFORMATION
-- =====================================================

-- Recreate the cleaned table when this script is rerun.
DROP VIEW IF EXISTS deliveries_standardized;
DROP TABLE IF EXISTS deliveries_clean;

CREATE TABLE deliveries_clean AS
SELECT
    CAST(NULLIF(TRIM(match_id), '') AS UNSIGNED) AS match_id,
    CAST(NULLIF(TRIM(inning), '') AS UNSIGNED) AS inning,
    batting_team,
    bowling_team,
    CAST(NULLIF(TRIM(`over`), '') AS UNSIGNED) AS `over`,
    CAST(NULLIF(TRIM(ball), '') AS UNSIGNED) AS ball,
    batter,
    bowler,
    non_striker,
    CAST(NULLIF(TRIM(batsman_runs), '') AS SIGNED) AS batsman_runs,
    CAST(NULLIF(TRIM(extra_runs), '') AS SIGNED) AS extra_runs,
    CAST(NULLIF(TRIM(total_runs), '') AS SIGNED) AS total_runs,
    NULLIF(extras_type, 'NA') AS extras_type,
    CAST(NULLIF(TRIM(is_wicket), '') AS UNSIGNED) AS is_wicket,
    NULLIF(player_dismissed, 'NA') AS player_dismissed,
    NULLIF(dismissal_kind, 'NA') AS dismissal_kind,
    NULLIF(fielder, 'NA') AS fielder
FROM deliveries;


-- =====================================================
-- SECTION 3: MI OVERALL PERFORMANCE ANALYSIS
-- =====================================================

-- 3.1 Overall MI Performance KPIs

SELECT
    COUNT(*) AS total_matches,
    SUM(CASE WHEN winner = 'Mumbai Indians' THEN 1 ELSE 0 END) AS total_wins,
    SUM(
        CASE
            WHEN winner IS NOT NULL AND winner <> 'Mumbai Indians'
            THEN 1 ELSE 0
        END
    ) AS total_losses,
    ROUND(
        SUM(CASE WHEN winner = 'Mumbai Indians' THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*),
        2
    ) AS win_percentage
FROM matches
WHERE team1 = 'Mumbai Indians'
   OR team2 = 'Mumbai Indians';


-- 3.2 Season-wise MI Performance

SELECT
    season,
    COUNT(*) AS matches_played,
    SUM(CASE WHEN winner = 'Mumbai Indians' THEN 1 ELSE 0 END) AS wins,
    SUM(
        CASE
            WHEN winner IS NOT NULL AND winner <> 'Mumbai Indians'
            THEN 1 ELSE 0
        END
    ) AS losses,
    ROUND(
        SUM(CASE WHEN winner = 'Mumbai Indians' THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*),
        2
    ) AS win_percentage
FROM matches
WHERE team1 = 'Mumbai Indians'
   OR team2 = 'Mumbai Indians'
GROUP BY season
ORDER BY MIN(date);


-- 3.3 Season-wise Wins and Losses

SELECT
    season,
    SUM(CASE WHEN winner = 'Mumbai Indians' THEN 1 ELSE 0 END) AS wins,
    SUM(
        CASE
            WHEN winner IS NOT NULL AND winner <> 'Mumbai Indians'
            THEN 1 ELSE 0
        END
    ) AS losses
FROM matches
WHERE team1 = 'Mumbai Indians'
   OR team2 = 'Mumbai Indians'
GROUP BY season
ORDER BY MIN(date);


-- =====================================================
-- SECTION 4: MI BATTING PERFORMANCE ANALYSIS
-- =====================================================

-- 4.1 Top 10 MI Run Scorers

SELECT
    batter,
    SUM(batsman_runs) AS total_runs,
    COUNT(CASE WHEN batsman_runs = 4 THEN 1 END) AS fours,
    COUNT(CASE WHEN batsman_runs = 6 THEN 1 END) AS sixes
FROM deliveries_clean
WHERE batting_team = 'Mumbai Indians'
GROUP BY batter
ORDER BY total_runs DESC
LIMIT 10;


-- 4.2 Top 10 MI Batters by Strike Rate
-- Minimum qualification: 100 balls faced

SELECT
    batter,
    SUM(batsman_runs) AS total_runs,
    COUNT(
        CASE
            WHEN extras_type <> 'wides' OR extras_type IS NULL
            THEN 1
        END
    ) AS balls_faced,
    ROUND(
        SUM(batsman_runs) * 100.0 /
        NULLIF(
            COUNT(
                CASE
                    WHEN extras_type <> 'wides' OR extras_type IS NULL
                    THEN 1
                END
            ), 0
        ),
        2
    ) AS strike_rate
FROM deliveries_clean
WHERE batting_team = 'Mumbai Indians'
GROUP BY batter
HAVING balls_faced >= 100
ORDER BY strike_rate DESC
LIMIT 10;


-- 4.3 Top 10 MI Batters by Batting Average
-- Minimum qualification: 100 runs

SELECT
    r.batter,
    r.total_runs,
    COALESCE(d.dismissals, 0) AS dismissals,
    ROUND(r.total_runs / NULLIF(d.dismissals, 0), 2) AS batting_average
FROM
(
    SELECT
        batter,
        SUM(batsman_runs) AS total_runs
    FROM deliveries_clean
    WHERE batting_team = 'Mumbai Indians'
    GROUP BY batter
    HAVING SUM(batsman_runs) >= 100
) r
LEFT JOIN
(
    SELECT
        player_dismissed AS batter,
        COUNT(*) AS dismissals
    FROM deliveries_clean
    WHERE batting_team = 'Mumbai Indians'
      AND player_dismissed IS NOT NULL
      AND COALESCE(dismissal_kind, '') <> 'retired hurt'
    GROUP BY player_dismissed
) d
    ON r.batter = d.batter
ORDER BY batting_average DESC
LIMIT 10;


-- 4.4 MI Boundaries by Season

SELECT
    m.season,
    SUM(CASE WHEN d.batsman_runs = 4 THEN 1 ELSE 0 END) AS fours,
    SUM(CASE WHEN d.batsman_runs = 6 THEN 1 ELSE 0 END) AS sixes,
    SUM(CASE WHEN d.batsman_runs IN (4, 6) THEN 1 ELSE 0 END)
        AS total_boundaries
FROM deliveries_clean d
JOIN matches m ON d.match_id = m.id
WHERE d.batting_team = 'Mumbai Indians'
GROUP BY m.season
ORDER BY MIN(m.date);


-- 4.5 Top 10 MI Six-Hitters

SELECT
    batter,
    COUNT(*) AS total_sixes,
    SUM(batsman_runs) AS runs_from_sixes
FROM deliveries_clean
WHERE batting_team = 'Mumbai Indians'
  AND batsman_runs = 6
GROUP BY batter
ORDER BY total_sixes DESC
LIMIT 10;


-- 4.6 Top 10 MI Four-Hitters

SELECT
    batter,
    COUNT(*) AS total_fours,
    SUM(batsman_runs) AS runs_from_fours
FROM deliveries_clean
WHERE batting_team = 'Mumbai Indians'
  AND batsman_runs = 4
GROUP BY batter
ORDER BY total_fours DESC
LIMIT 10;


-- 4.7 MI Runs Scored by Season

SELECT
    m.season,
    SUM(d.total_runs) AS total_runs,
    COUNT(DISTINCT d.match_id) AS matches_involved,
    ROUND(
        SUM(d.total_runs) / COUNT(DISTINCT d.match_id),
        2
    ) AS average_runs_per_match
FROM deliveries_clean d
JOIN matches m ON d.match_id = m.id
WHERE d.batting_team = 'Mumbai Indians'
GROUP BY m.season
ORDER BY MIN(m.date);


-- 4.8 MI Runs by Innings

SELECT
    inning,
    COUNT(DISTINCT match_id) AS matches,
    SUM(total_runs) AS total_runs,
    ROUND(
        SUM(total_runs) / COUNT(DISTINCT match_id),
        2
    ) AS average_runs
FROM deliveries_clean
WHERE batting_team = 'Mumbai Indians'
  AND inning IN (1, 2)
GROUP BY inning
ORDER BY inning;


-- =====================================================
-- SECTION 5: MI BOWLING PERFORMANCE ANALYSIS
-- =====================================================

-- 5.1 Top 10 MI Wicket-Takers

SELECT
    bowler,
    COUNT(*) AS wickets
FROM deliveries_clean
WHERE bowling_team = 'Mumbai Indians'
  AND dismissal_kind IN (
      'bowled',
      'caught',
      'caught and bowled',
      'lbw',
      'stumped',
      'hit wicket'
  )
GROUP BY bowler
ORDER BY wickets DESC
LIMIT 10;


-- 5.2 Top 10 MI Bowlers by Economy Rate
-- Minimum qualification: 120 legal balls

SELECT
    bowler,
    SUM(
        CASE
            WHEN extras_type IN ('byes', 'legbyes', 'penalty')
            THEN 0
            ELSE total_runs
        END
    ) AS runs_conceded,
    SUM(
        CASE
            WHEN extras_type IN ('wides', 'noballs')
            THEN 0
            ELSE 1
        END
    ) AS legal_balls,
    ROUND(
        SUM(
            CASE
                WHEN extras_type IN ('byes', 'legbyes', 'penalty')
                THEN 0
                ELSE total_runs
            END
        ) * 6.0 /
        NULLIF(
            SUM(
                CASE
                    WHEN extras_type IN ('wides', 'noballs')
                    THEN 0
                    ELSE 1
                END
            ), 0
        ),
        2
    ) AS economy_rate
FROM deliveries_clean
WHERE bowling_team = 'Mumbai Indians'
GROUP BY bowler
HAVING legal_balls >= 120
ORDER BY economy_rate ASC
LIMIT 10;


-- 5.3 Top 10 MI Bowlers by Bowling Average
-- Minimum qualification: 120 legal balls

SELECT
    bowler,
    SUM(
        CASE
            WHEN extras_type IN ('byes', 'legbyes', 'penalty')
            THEN 0
            ELSE total_runs
        END
    ) AS runs_conceded,
    SUM(
        CASE
            WHEN dismissal_kind IN (
                'bowled', 'caught', 'caught and bowled',
                'lbw', 'stumped', 'hit wicket'
            )
            THEN 1
            ELSE 0
        END
    ) AS wickets,
    ROUND(
        SUM(
            CASE
                WHEN extras_type IN ('byes', 'legbyes', 'penalty')
                THEN 0
                ELSE total_runs
            END
        ) /
        NULLIF(
            SUM(
                CASE
                    WHEN dismissal_kind IN (
                        'bowled', 'caught', 'caught and bowled',
                        'lbw', 'stumped', 'hit wicket'
                    )
                    THEN 1
                    ELSE 0
                END
            ), 0
        ),
        2
    ) AS bowling_average
FROM deliveries_clean
WHERE bowling_team = 'Mumbai Indians'
GROUP BY bowler
HAVING SUM(
    CASE
        WHEN extras_type IN ('wides', 'noballs')
        THEN 0
        ELSE 1
    END
) >= 120
AND wickets > 0
ORDER BY bowling_average ASC
LIMIT 10;


-- 5.4 MI Wickets by Season

SELECT
    m.season,
    COUNT(*) AS wickets_taken
FROM deliveries_clean d
JOIN matches m ON d.match_id = m.id
WHERE d.bowling_team = 'Mumbai Indians'
  AND d.dismissal_kind IN (
      'bowled', 'caught', 'caught and bowled',
      'lbw', 'stumped', 'hit wicket'
  )
GROUP BY m.season
ORDER BY MIN(m.date);


-- 5.5 MI Bowling Economy by Season

SELECT
    m.season,
    SUM(
        CASE
            WHEN d.extras_type IN ('byes', 'legbyes', 'penalty')
            THEN 0
            ELSE d.total_runs
        END
    ) AS runs_conceded,
    SUM(
        CASE
            WHEN d.extras_type IN ('wides', 'noballs')
            THEN 0
            ELSE 1
        END
    ) AS legal_balls,
    ROUND(
        SUM(
            CASE
                WHEN d.extras_type IN ('byes', 'legbyes', 'penalty')
                THEN 0
                ELSE d.total_runs
            END
        ) * 6.0 /
        NULLIF(
            SUM(
                CASE
                    WHEN d.extras_type IN ('wides', 'noballs')
                    THEN 0
                    ELSE 1
                END
            ), 0
        ),
        2
    ) AS economy_rate
FROM deliveries_clean d
JOIN matches m ON d.match_id = m.id
WHERE d.bowling_team = 'Mumbai Indians'
GROUP BY m.season
ORDER BY MIN(m.date);


-- =====================================================
-- SECTION 6: MI MATCH PHASE ANALYSIS
-- =====================================================

-- Assumes Kaggle IPL delivery data uses 1-based over numbering:
-- Powerplay: 1-6 | Middle Overs: 7-15 | Death Overs: 16-20


-- 6.1 Bowling Performance by Match Phase

SELECT
    CASE
        WHEN `over` BETWEEN 1 AND 6 THEN 'Powerplay'
        WHEN `over` BETWEEN 7 AND 15 THEN 'Middle Overs'
        ELSE 'Death Overs'
    END AS match_phase,
    COUNT(*) AS legal_balls,
    SUM(
        CASE
            WHEN extras_type IN ('byes', 'legbyes', 'penalty')
            THEN 0
            ELSE total_runs
        END
    ) AS runs_conceded,
    ROUND(
        SUM(
            CASE
                WHEN extras_type IN ('byes', 'legbyes', 'penalty')
                THEN 0
                ELSE total_runs
            END
        ) * 6.0 / COUNT(*),
        2
    ) AS economy_rate,
    SUM(
        CASE
            WHEN dismissal_kind IN (
                'bowled', 'caught', 'caught and bowled',
                'lbw', 'stumped', 'hit wicket'
            )
            THEN 1
            ELSE 0
        END
    ) AS wickets
FROM deliveries_clean
WHERE bowling_team = 'Mumbai Indians'
  AND `over` BETWEEN 1 AND 20
  AND (extras_type NOT IN ('wides', 'noballs') OR extras_type IS NULL)
GROUP BY match_phase
ORDER BY FIELD(
    match_phase,
    'Powerplay', 'Middle Overs', 'Death Overs'
);


-- 6.2 MI Wickets by Phase and Season

SELECT
    m.season,
    CASE
        WHEN d.`over` BETWEEN 1 AND 6 THEN 'Powerplay'
        WHEN d.`over` BETWEEN 7 AND 15 THEN 'Middle Overs'
        ELSE 'Death Overs'
    END AS match_phase,
    COUNT(*) AS wickets
FROM deliveries_clean d
JOIN matches m ON d.match_id = m.id
WHERE d.bowling_team = 'Mumbai Indians'
  AND d.`over` BETWEEN 1 AND 20
  AND d.dismissal_kind IN (
      'bowled', 'caught', 'caught and bowled',
      'lbw', 'stumped', 'hit wicket'
  )
GROUP BY m.season, match_phase
ORDER BY MIN(m.date),
    FIELD(match_phase, 'Powerplay', 'Middle Overs', 'Death Overs');


-- =====================================================
-- SECTION 7: BATTING FIRST VS CHASING
-- =====================================================

WITH first_innings AS (
    SELECT
        match_id,
        MAX(
            CASE
                WHEN inning = 1 THEN batting_team
            END
        ) AS first_batting_team
    FROM deliveries_clean
    GROUP BY match_id
)

SELECT
    CASE
        WHEN f.first_batting_team = 'Mumbai Indians'
        THEN 'Batting First'
        ELSE 'Chasing'
    END AS batting_order,
    COUNT(*) AS matches,
    SUM(
        CASE
            WHEN m.winner = 'Mumbai Indians'
            THEN 1 ELSE 0
        END
    ) AS wins,
    SUM(
        CASE
            WHEN m.winner IS NOT NULL
             AND m.winner <> 'Mumbai Indians'
            THEN 1 ELSE 0
        END
    ) AS losses,
    ROUND(
        SUM(
            CASE
                WHEN m.winner = 'Mumbai Indians'
                THEN 1 ELSE 0
            END
        ) * 100.0 / COUNT(*),
        2
    ) AS win_percentage
FROM matches m
JOIN first_innings f ON m.id = f.match_id
WHERE m.team1 = 'Mumbai Indians'
   OR m.team2 = 'Mumbai Indians'
GROUP BY batting_order;


-- =====================================================
-- SECTION 8: MI TOSS IMPACT ANALYSIS
-- =====================================================

SELECT
    CASE
        WHEN toss_winner = 'Mumbai Indians'
        THEN 'Won Toss'
        ELSE 'Lost Toss'
    END AS toss_result,
    COUNT(*) AS matches,
    SUM(
        CASE
            WHEN winner = 'Mumbai Indians'
            THEN 1 ELSE 0
        END
    ) AS wins,
    SUM(
        CASE
            WHEN winner IS NOT NULL
             AND winner <> 'Mumbai Indians'
            THEN 1 ELSE 0
        END
    ) AS losses,
    ROUND(
        SUM(
            CASE
                WHEN winner = 'Mumbai Indians'
                THEN 1 ELSE 0
            END
        ) * 100.0 / COUNT(*),
        2
    ) AS win_percentage
FROM matches
WHERE team1 = 'Mumbai Indians'
   OR team2 = 'Mumbai Indians'
GROUP BY toss_result;


-- =====================================================
-- SECTION 9: MI OPPONENT-WISE PERFORMANCE
-- =====================================================

SELECT
    CASE
        WHEN opponent_raw = 'Delhi Daredevils'
            THEN 'Delhi Capitals'
        WHEN opponent_raw = 'Royal Challengers Bangalore'
            THEN 'Royal Challengers Bengaluru'
        WHEN opponent_raw = 'Rising Pune Supergiants'
            THEN 'Rising Pune Supergiant'
        WHEN opponent_raw = 'Kings XI Punjab'
            THEN 'Punjab Kings'
        ELSE opponent_raw
    END AS opponent,
    COUNT(*) AS matches,
    SUM(
        CASE
            WHEN winner = 'Mumbai Indians'
            THEN 1 ELSE 0
        END
    ) AS wins,
    SUM(
        CASE
            WHEN winner IS NOT NULL
             AND winner <> 'Mumbai Indians'
            THEN 1 ELSE 0
        END
    ) AS losses,
    ROUND(
        SUM(
            CASE
                WHEN winner = 'Mumbai Indians'
                THEN 1 ELSE 0
            END
        ) * 100.0 / COUNT(*),
        2
    ) AS win_percentage
FROM (
    SELECT
        CASE
            WHEN team1 = 'Mumbai Indians'
            THEN team2
            ELSE team1
        END AS opponent_raw,
        winner
    FROM matches
    WHERE team1 = 'Mumbai Indians'
       OR team2 = 'Mumbai Indians'
) AS mi_opponents
GROUP BY opponent
ORDER BY win_percentage DESC, matches DESC;


-- =====================================================
-- SECTION 10: MI VENUE-WISE PERFORMANCE
-- =====================================================

SELECT
    CASE
        WHEN venue IN (
            'Punjab Cricket Association IS Bindra Stadium, Mohali',
            'Punjab Cricket Association IS Bindra Stadium, Mohali, Chandigarh',
            'Punjab Cricket Association Stadium, Mohali'
        ) THEN 'Punjab Cricket Association IS Bindra Stadium'

        WHEN venue IN (
            'Feroz Shah Kotla',
            'Arun Jaitley Stadium, Delhi'
        ) THEN 'Arun Jaitley Stadium'

        WHEN venue = 'Wankhede Stadium, Mumbai'
            THEN 'Wankhede Stadium'

        WHEN venue = 'Eden Gardens, Kolkata'
            THEN 'Eden Gardens'

        WHEN venue IN (
            'M Chinnaswamy Stadium, Bengaluru',
            'M.Chinnaswamy Stadium'
        ) THEN 'M Chinnaswamy Stadium'

        WHEN venue =
            'Himachal Pradesh Cricket Association Stadium, Dharamsala'
            THEN 'Himachal Pradesh Cricket Association Stadium'

        WHEN venue IN (
            'Rajiv Gandhi International Stadium, Uppal, Hyderabad',
            'Rajiv Gandhi International Stadium'
        ) THEN 'Rajiv Gandhi International Stadium, Uppal'

        WHEN venue IN (
            'MA Chidambaram Stadium, Chepauk, Chennai',
            'MA Chidambaram Stadium'
        ) THEN 'MA Chidambaram Stadium, Chepauk'

        WHEN venue = 'Sardar Patel Stadium, Motera'
            THEN 'Narendra Modi Stadium, Ahmedabad'

        WHEN venue = 'Brabourne Stadium, Mumbai'
            THEN 'Brabourne Stadium'

        WHEN venue = 'Zayed Cricket Stadium, Abu Dhabi'
            THEN 'Sheikh Zayed Stadium'

        WHEN venue = 'Dr DY Patil Sports Academy, Mumbai'
            THEN 'Dr DY Patil Sports Academy'

        WHEN venue = 'Maharashtra Cricket Association Stadium, Pune'
            THEN 'Maharashtra Cricket Association Stadium'

        WHEN venue = 'Sawai Mansingh Stadium, Jaipur'
            THEN 'Sawai Mansingh Stadium'

        ELSE venue
    END AS standardized_venue,

    COUNT(*) AS matches,

    SUM(
        CASE
            WHEN winner = 'Mumbai Indians'
            THEN 1 ELSE 0
        END
    ) AS wins,

    SUM(
        CASE
            WHEN winner IS NOT NULL
             AND winner <> 'Mumbai Indians'
            THEN 1 ELSE 0
        END
    ) AS losses,

    ROUND(
        SUM(
            CASE
                WHEN winner = 'Mumbai Indians'
                THEN 1 ELSE 0
            END
        ) * 100.0 / COUNT(*),
        2
    ) AS win_percentage

FROM matches
WHERE team1 = 'Mumbai Indians'
   OR team2 = 'Mumbai Indians'
GROUP BY standardized_venue
ORDER BY matches DESC;


-- =====================================================
-- SECTION 11: FRANCHISE NAME STANDARDIZATION
-- =====================================================

CREATE OR REPLACE VIEW matches_standardized AS
SELECT
    m.*,

    CASE
        WHEN team1 = 'Kings XI Punjab' THEN 'Punjab Kings'
        WHEN team1 = 'Delhi Daredevils' THEN 'Delhi Capitals'
        WHEN team1 = 'Royal Challengers Bangalore'
            THEN 'Royal Challengers Bengaluru'
        WHEN team1 = 'Rising Pune Supergiants'
            THEN 'Rising Pune Supergiant'
        ELSE team1
    END AS team1_standardized,

    CASE
        WHEN team2 = 'Kings XI Punjab' THEN 'Punjab Kings'
        WHEN team2 = 'Delhi Daredevils' THEN 'Delhi Capitals'
        WHEN team2 = 'Royal Challengers Bangalore'
            THEN 'Royal Challengers Bengaluru'
        WHEN team2 = 'Rising Pune Supergiants'
            THEN 'Rising Pune Supergiant'
        ELSE team2
    END AS team2_standardized,

    CASE
        WHEN winner = 'Kings XI Punjab' THEN 'Punjab Kings'
        WHEN winner = 'Delhi Daredevils' THEN 'Delhi Capitals'
        WHEN winner = 'Royal Challengers Bangalore'
            THEN 'Royal Challengers Bengaluru'
        WHEN winner = 'Rising Pune Supergiants'
            THEN 'Rising Pune Supergiant'
        ELSE winner
    END AS winner_standardized,

    CASE
        WHEN toss_winner = 'Kings XI Punjab' THEN 'Punjab Kings'
        WHEN toss_winner = 'Delhi Daredevils' THEN 'Delhi Capitals'
        WHEN toss_winner = 'Royal Challengers Bangalore'
            THEN 'Royal Challengers Bengaluru'
        WHEN toss_winner = 'Rising Pune Supergiants'
            THEN 'Rising Pune Supergiant'
        ELSE toss_winner
    END AS toss_winner_standardized

FROM matches m;


CREATE OR REPLACE VIEW deliveries_standardized AS
SELECT
    d.*,

    CASE
        WHEN batting_team = 'Kings XI Punjab' THEN 'Punjab Kings'
        WHEN batting_team = 'Delhi Daredevils' THEN 'Delhi Capitals'
        WHEN batting_team = 'Royal Challengers Bangalore'
            THEN 'Royal Challengers Bengaluru'
        WHEN batting_team = 'Rising Pune Supergiants'
            THEN 'Rising Pune Supergiant'
        ELSE batting_team
    END AS batting_team_standardized,

    CASE
        WHEN bowling_team = 'Kings XI Punjab' THEN 'Punjab Kings'
        WHEN bowling_team = 'Delhi Daredevils' THEN 'Delhi Capitals'
        WHEN bowling_team = 'Royal Challengers Bangalore'
            THEN 'Royal Challengers Bengaluru'
        WHEN bowling_team = 'Rising Pune Supergiants'
            THEN 'Rising Pune Supergiant'
        ELSE bowling_team
    END AS bowling_team_standardized

FROM deliveries_clean d;


-- =====================================================
-- SECTION 12: DATA VALIDATION
-- =====================================================

-- Check matches row count

SELECT COUNT(*) AS total_matches
FROM matches;


-- Check deliveries row count

SELECT COUNT(*) AS total_deliveries
FROM deliveries_clean;


-- Check duplicate match IDs

SELECT
    id,
    COUNT(*) AS occurrences
FROM matches
GROUP BY id
HAVING COUNT(*) > 1;


-- Check missing match winners

SELECT COUNT(*) AS matches_without_winner
FROM matches
WHERE winner IS NULL OR winner = '';


-- Check standardized franchise names

SELECT DISTINCT team1_standardized
FROM matches_standardized
ORDER BY team1_standardized;


-- Check standardized batting teams

SELECT DISTINCT batting_team_standardized
FROM deliveries_standardized
ORDER BY batting_team_standardized;


-- Check MI match count

SELECT COUNT(*) AS mi_matches
FROM matches_standardized
WHERE team1_standardized = 'Mumbai Indians'
   OR team2_standardized = 'Mumbai Indians';


-- Check MI wins

SELECT COUNT(*) AS mi_wins
FROM matches_standardized
WHERE winner_standardized = 'Mumbai Indians';


-- =====================================================
-- SECTION 13: REUSABLE ANALYTICAL VIEWS
-- =====================================================

-- Overall MI performance

CREATE OR REPLACE VIEW vw_mi_overall_performance AS
SELECT
    COUNT(*) AS total_matches,

    SUM(
        CASE
            WHEN winner_standardized = 'Mumbai Indians'
            THEN 1
            ELSE 0
        END
    ) AS wins,

    SUM(
        CASE
            WHEN winner_standardized IS NOT NULL
             AND winner_standardized <> 'Mumbai Indians'
            THEN 1
            ELSE 0
        END
    ) AS losses,

    ROUND(
        100.0 * SUM(
            CASE
                WHEN winner_standardized = 'Mumbai Indians'
                THEN 1
                ELSE 0
            END
        ) / NULLIF(COUNT(*), 0),
        2
    ) AS win_percentage

FROM matches_standardized
WHERE team1_standardized = 'Mumbai Indians'
   OR team2_standardized = 'Mumbai Indians';


-- Season-wise MI performance

CREATE OR REPLACE VIEW vw_mi_season_performance AS
SELECT
    season,
    COUNT(*) AS total_matches,

    SUM(
        CASE
            WHEN winner_standardized = 'Mumbai Indians'
            THEN 1
            ELSE 0
        END
    ) AS wins,

    SUM(
        CASE
            WHEN winner_standardized IS NOT NULL
             AND winner_standardized <> 'Mumbai Indians'
            THEN 1
            ELSE 0
        END
    ) AS losses,

    ROUND(
        100.0 * SUM(
            CASE
                WHEN winner_standardized = 'Mumbai Indians'
                THEN 1
                ELSE 0
            END
        ) / NULLIF(COUNT(*), 0),
        2
    ) AS win_percentage

FROM matches_standardized
WHERE team1_standardized = 'Mumbai Indians'
   OR team2_standardized = 'Mumbai Indians'
GROUP BY season;


-- =====================================================
-- SECTION 14: FINAL PROJECT VERIFICATION
-- =====================================================

-- Verify overall MI performance view

SELECT *
FROM vw_mi_overall_performance;


-- Verify season-wise MI performance view

SELECT *
FROM vw_mi_season_performance
ORDER BY season;


-- Verify all analytical tables

SHOW TABLES;


-- Verify total records in cleaned datasets

SELECT
    (SELECT COUNT(*) FROM matches) AS matches_count,
    (SELECT COUNT(*) FROM deliveries_clean) AS deliveries_count;


-- Verify MI batting records

SELECT
    batting_team,
    COUNT(*) AS delivery_records
FROM deliveries_clean
WHERE batting_team = 'Mumbai Indians'
GROUP BY batting_team;


-- Verify MI bowling records

SELECT
    bowling_team,
    COUNT(*) AS delivery_records
FROM deliveries_clean
WHERE bowling_team = 'Mumbai Indians'
GROUP BY bowling_team;


-- =====================================================
-- END OF MI PERFORMANCE ANALYSIS
-- =====================================================
