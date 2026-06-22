-- =============================================================================
-- IPL Match History Database Schema
-- Project: Sports Analytics & Performance Metrics
-- Team Focus: Kolkata Knight Riders (KKR)
-- Tech Stack: PostgreSQL / MySQL Compatible
-- =============================================================================

-- Drop tables if they exist (for clean setup)
DROP TABLE IF EXISTS ball_by_ball;
DROP TABLE IF EXISTS match_innings;
DROP TABLE IF EXISTS matches;
DROP TABLE IF EXISTS stadiums;
DROP TABLE IF EXISTS teams;
DROP TABLE IF EXISTS seasons;
DROP TABLE IF EXISTS players;

-- -----------------------------------------------------------------------------
-- Table: seasons
-- Stores IPL season/year metadata
-- -----------------------------------------------------------------------------
CREATE TABLE seasons (
    season_id     SERIAL PRIMARY KEY,
    year          INT          NOT NULL UNIQUE,
    host_country  VARCHAR(50)  DEFAULT 'India',
    total_teams   INT,
    created_at    TIMESTAMP    DEFAULT CURRENT_TIMESTAMP
);

-- -----------------------------------------------------------------------------
-- Table: teams
-- Stores IPL franchise information
-- -----------------------------------------------------------------------------
CREATE TABLE teams (
    team_id       SERIAL PRIMARY KEY,
    team_name     VARCHAR(100) NOT NULL UNIQUE,
    short_code    VARCHAR(10)  NOT NULL,
    home_city     VARCHAR(100),
    home_stadium  VARCHAR(150),
    founded_year  INT,
    active        BOOLEAN      DEFAULT TRUE
);

-- -----------------------------------------------------------------------------
-- Table: stadiums
-- Stores venue/stadium information
-- -----------------------------------------------------------------------------
CREATE TABLE stadiums (
    stadium_id    SERIAL PRIMARY KEY,
    stadium_name  VARCHAR(200) NOT NULL,
    city          VARCHAR(100) NOT NULL,
    state         VARCHAR(100),
    country       VARCHAR(50)  DEFAULT 'India',
    capacity      INT,
    pitch_type    VARCHAR(50)  -- e.g., 'batting-friendly', 'spin-friendly'
);

-- -----------------------------------------------------------------------------
-- Table: matches
-- Core match-level data — one row per IPL match
-- -----------------------------------------------------------------------------
CREATE TABLE matches (
    match_id         SERIAL PRIMARY KEY,
    season_id        INT          NOT NULL REFERENCES seasons(season_id),
    match_date       DATE         NOT NULL,
    match_type       VARCHAR(50)  NOT NULL,  -- 'League', 'Qualifier', 'Eliminator', 'Final'
    stadium_id       INT          NOT NULL REFERENCES stadiums(stadium_id),
    team1_id         INT          NOT NULL REFERENCES teams(team_id),
    team2_id         INT          NOT NULL REFERENCES teams(team_id),
    toss_winner_id   INT          REFERENCES teams(team_id),
    toss_decision    VARCHAR(20),             -- 'bat' or 'field'
    winner_id        INT          REFERENCES teams(team_id),
    win_margin       INT,
    win_by           VARCHAR(20),             -- 'runs' or 'wickets'
    result           VARCHAR(50),             -- 'normal', 'tie', 'no result', 'DLS'
    player_of_match  VARCHAR(150),
    umpire1          VARCHAR(100),
    umpire2          VARCHAR(100),
    created_at       TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_different_teams CHECK (team1_id <> team2_id)
);

-- -----------------------------------------------------------------------------
-- Table: match_innings
-- Stores aggregated innings-level stats per match
-- -----------------------------------------------------------------------------
CREATE TABLE match_innings (
    innings_id       SERIAL PRIMARY KEY,
    match_id         INT          NOT NULL REFERENCES matches(match_id),
    innings_number   INT          NOT NULL CHECK (innings_number IN (1, 2)),
    batting_team_id  INT          NOT NULL REFERENCES teams(team_id),
    bowling_team_id  INT          NOT NULL REFERENCES teams(team_id),
    total_runs       INT          NOT NULL DEFAULT 0,
    total_wickets    INT          NOT NULL DEFAULT 0 CHECK (total_wickets BETWEEN 0 AND 10),
    total_overs      DECIMAL(5,1) NOT NULL DEFAULT 0.0,
    extras           INT          DEFAULT 0,
    run_rate         DECIMAL(6,2) GENERATED ALWAYS AS (
                         CASE WHEN total_overs > 0
                              THEN ROUND(total_runs::DECIMAL / total_overs, 2)
                              ELSE 0
                         END
                     ) STORED,
    UNIQUE (match_id, innings_number)
);

-- NOTE: For MySQL replace the GENERATED ALWAYS AS column with a regular column
-- and compute run_rate via application logic or a trigger.

-- -----------------------------------------------------------------------------
-- Table: players
-- Stores player profiles
-- -----------------------------------------------------------------------------
CREATE TABLE players (
    player_id     SERIAL PRIMARY KEY,
    player_name   VARCHAR(150) NOT NULL,
    nationality   VARCHAR(50),
    batting_style VARCHAR(50),  -- 'Right-hand bat', 'Left-hand bat'
    bowling_style VARCHAR(100), -- 'Right-arm fast', 'Left-arm spin', etc.
    role          VARCHAR(50),  -- 'Batsman', 'Bowler', 'All-rounder', 'WK-Batsman'
    dob           DATE
);

-- -----------------------------------------------------------------------------
-- Table: ball_by_ball
-- Granular delivery-level data (optional — for advanced analytics)
-- -----------------------------------------------------------------------------
CREATE TABLE ball_by_ball (
    ball_id          BIGSERIAL    PRIMARY KEY,
    match_id         INT          NOT NULL REFERENCES matches(match_id),
    innings_number   INT          NOT NULL CHECK (innings_number IN (1, 2)),
    over_number      INT          NOT NULL CHECK (over_number BETWEEN 1 AND 20),
    ball_number      INT          NOT NULL CHECK (ball_number BETWEEN 1 AND 6),
    batsman_id       INT          REFERENCES players(player_id),
    bowler_id        INT          REFERENCES players(player_id),
    runs_batsman     INT          NOT NULL DEFAULT 0,
    runs_extras      INT          NOT NULL DEFAULT 0,
    runs_total       INT          NOT NULL DEFAULT 0,
    is_wicket        BOOLEAN      DEFAULT FALSE,
    dismissal_type   VARCHAR(50), -- 'bowled', 'caught', 'lbw', 'run out', etc.
    fielder_id       INT          REFERENCES players(player_id)
);

-- =============================================================================
-- Indexes for query performance
-- =============================================================================
CREATE INDEX idx_matches_season        ON matches(season_id);
CREATE INDEX idx_matches_stadium       ON matches(stadium_id);
CREATE INDEX idx_matches_winner        ON matches(winner_id);
CREATE INDEX idx_matches_team1         ON matches(team1_id);
CREATE INDEX idx_matches_team2         ON matches(team2_id);
CREATE INDEX idx_matches_date          ON matches(match_date);
CREATE INDEX idx_innings_match         ON match_innings(match_id);
CREATE INDEX idx_innings_batting_team  ON match_innings(batting_team_id);
CREATE INDEX idx_ball_match_innings    ON ball_by_ball(match_id, innings_number);
CREATE INDEX idx_ball_batsman          ON ball_by_ball(batsman_id);
CREATE INDEX idx_ball_bowler           ON ball_by_ball(bowler_id);
-- =============================================================================
-- IPL Sample Seed Data
-- Project: Sports Analytics & Performance Metrics
-- Team Focus: Kolkata Knight Riders (KKR)
-- =============================================================================

-- -----------------------------------------------------------------------------
-- Seasons
-- -----------------------------------------------------------------------------
INSERT INTO seasons (year, host_country, total_teams) VALUES
(2008, 'India', 8), (2009, 'South Africa', 8), (2010, 'India', 8),
(2011, 'India', 10), (2012, 'India', 9), (2013, 'India', 9),
(2014, 'UAE/India', 8), (2015, 'India', 8), (2016, 'India', 8),
(2017, 'India', 8), (2018, 'India', 8), (2019, 'India', 8),
(2020, 'UAE', 8), (2021, 'India/UAE', 8), (2022, 'India', 10),
(2023, 'India', 10), (2024, 'India', 10);

-- -----------------------------------------------------------------------------
-- Teams
-- -----------------------------------------------------------------------------
INSERT INTO teams (team_name, short_code, home_city, home_stadium, founded_year) VALUES
('Kolkata Knight Riders',   'KKR', 'Kolkata',   'Eden Gardens',                    2008),
('Mumbai Indians',          'MI',  'Mumbai',    'Wankhede Stadium',                2008),
('Chennai Super Kings',     'CSK', 'Chennai',   'MA Chidambaram Stadium',          2008),
('Royal Challengers Bangalore', 'RCB', 'Bangalore', 'M. Chinnaswamy Stadium',     2008),
('Sunrisers Hyderabad',     'SRH', 'Hyderabad', 'Rajiv Gandhi International Stadium', 2013),
('Delhi Capitals',          'DC',  'Delhi',     'Arun Jaitley Stadium',            2008),
('Rajasthan Royals',        'RR',  'Jaipur',    'Sawai Mansingh Stadium',          2008),
('Punjab Kings',            'PBKS','Mohali',    'IS Bindra Stadium',               2008),
('Lucknow Super Giants',    'LSG', 'Lucknow',   'BRSABV Ekana Cricket Stadium',    2022),
('Gujarat Titans',          'GT',  'Ahmedabad', 'Narendra Modi Stadium',           2022);

-- -----------------------------------------------------------------------------
-- Stadiums
-- -----------------------------------------------------------------------------
INSERT INTO stadiums (stadium_name, city, state, capacity, pitch_type) VALUES
('Eden Gardens',                          'Kolkata',   'West Bengal',      68000, 'batting-friendly'),
('Wankhede Stadium',                      'Mumbai',    'Maharashtra',      33108, 'batting-friendly'),
('MA Chidambaram Stadium',                'Chennai',   'Tamil Nadu',       38000, 'spin-friendly'),
('M. Chinnaswamy Stadium',                'Bangalore', 'Karnataka',        35000, 'batting-friendly'),
('Rajiv Gandhi International Stadium',    'Hyderabad', 'Telangana',        55000, 'batting-friendly'),
('Arun Jaitley Stadium',                  'Delhi',     'Delhi',            41842, 'batting-friendly'),
('Sawai Mansingh Stadium',                'Jaipur',    'Rajasthan',        30000, 'balanced'),
('IS Bindra Stadium',                     'Mohali',    'Punjab',           26000, 'pace-friendly'),
('Narendra Modi Stadium',                 'Ahmedabad', 'Gujarat',         132000, 'batting-friendly'),
('DY Patil Stadium',                      'Navi Mumbai','Maharashtra',     55000, 'balanced'),
('Brabourne Stadium',                     'Mumbai',    'Maharashtra',      20000, 'batting-friendly'),
('BRSABV Ekana Cricket Stadium',          'Lucknow',   'Uttar Pradesh',    50000, 'balanced'),
('Dubai International Cricket Stadium',   'Dubai',     'UAE',              25000, 'balanced'),
('Sheikh Zayed Stadium',                  'Abu Dhabi', 'UAE',              20000, 'pace-friendly');

-- -----------------------------------------------------------------------------
-- Sample Matches (KKR-focused subset — 30 matches across stadiums)
-- Real IPL match data approximation for demonstration
-- -----------------------------------------------------------------------------
INSERT INTO matches (
    season_id, match_date, match_type, stadium_id,
    team1_id, team2_id, toss_winner_id, toss_decision,
    winner_id, win_margin, win_by, result, player_of_match
) VALUES
-- 2012 Season (KKR won the title)
(5,  '2012-04-05', 'League',    1, 1, 2, 1, 'bat',   1, 12,  'wickets', 'normal', 'Gautam Gambhir'),
(5,  '2012-04-15', 'League',    6, 6, 1, 1, 'field', 1, 48,  'runs',    'normal', 'Sunil Narine'),
(5,  '2012-04-22', 'League',    1, 1, 3, 3, 'bat',   1, 5,   'wickets', 'normal', 'Jacques Kallis'),
(5,  '2012-05-10', 'League',    1, 1, 8, 1, 'bat',   1, 98,  'runs',    'normal', 'Sunil Narine'),
(5,  '2012-05-27', 'Final',     2, 1, 3, 1, 'field', 1, 5,   'wickets', 'normal', 'Manvinder Bisla'),

-- 2014 Season (KKR won the title again)
(7,  '2014-04-16', 'League',    1, 1, 5, 5, 'bat',   1, 7,   'wickets', 'normal', 'Sunil Narine'),
(7,  '2014-04-25', 'League',    6, 6, 1, 6, 'field', 1, 13,  'runs',    'normal', 'Robin Uthappa'),
(7,  '2014-05-08', 'League',    1, 1, 7, 1, 'bat',   7, 10,  'wickets', 'normal', 'Ajinkya Rahane'),
(7,  '2014-05-15', 'League',    8, 8, 1, 1, 'field', 2, 73,  'runs',    'normal', 'Virender Sehwag'),
(7,  '2014-05-28', 'Final',     3, 1, 6, 1, 'bat',   1, 3,   'wickets', 'normal', 'Manish Pandey'),

-- 2016 Season
(9,  '2016-04-09', 'League',    1, 1, 3, 1, 'bat',   1, 6,   'wickets', 'normal', 'Sunil Narine'),
(9,  '2016-04-20', 'League',    4, 4, 1, 4, 'bat',   4, 13,  'runs',    'normal', 'AB de Villiers'),
(9,  '2016-05-02', 'League',    1, 1, 5, 1, 'field', 5, 8,   'runs',    'normal', 'David Warner'),
(9,  '2016-05-11', 'League',    1, 1, 2, 2, 'bat',   1, 9,   'wickets', 'normal', 'Gautam Gambhir'),

-- 2017 Season
(10, '2017-04-06', 'League',    1, 1, 4, 1, 'bat',   1, 17,  'runs',    'normal', 'Colin de Grandhomme'),
(10, '2017-04-14', 'League',    5, 5, 1, 5, 'bat',   5, 35,  'runs',    'normal', 'Shikhar Dhawan'),
(10, '2017-04-23', 'League',    1, 1, 8, 8, 'field', 1, 5,   'wickets', 'normal', 'Nathan Coulter-Nile'),
(10, '2017-05-05', 'League',    6, 1, 6, 1, 'field', 6, 7,   'wickets', 'normal', 'Rishabh Pant'),

-- 2018 Season
(11, '2018-04-08', 'League',    1, 1, 3, 3, 'bat',   3, 5,   'wickets', 'normal', 'Suresh Raina'),
(11, '2018-04-22', 'League',    1, 1, 2, 1, 'bat',   1, 5,   'wickets', 'normal', 'Andre Russell'),
(11, '2018-04-30', 'League',    4, 4, 1, 4, 'bat',   1, 4,   'wickets', 'normal', 'Andre Russell'),
(11, '2018-05-13', 'League',    1, 1, 7, 7, 'field', 1, 25,  'runs',    'normal', 'Andre Russell'),

-- 2019 Season
(12, '2019-04-05', 'League',    1, 1, 5, 1, 'bat',   1, 6,   'wickets', 'normal', 'Andre Russell'),
(12, '2019-04-10', 'League',    2, 2, 1, 2, 'bat',   2, 37,  'runs',    'normal', 'Hardik Pandya'),
(12, '2019-04-21', 'League',    1, 1, 8, 1, 'field', 1, 28,  'runs',    'normal', 'Sunil Narine'),
(12, '2019-05-01', 'League',    5, 5, 1, 5, 'bat',   5, 9,   'wickets', 'normal', 'Jonny Bairstow'),

-- 2021 Season
(14, '2021-04-18', 'League',    9, 9, 1, 9, 'bat',   9, 6,   'wickets', 'normal', 'David Miller'),
(14, '2021-04-26', 'League',    1, 1, 6, 1, 'bat',   1, 9,   'wickets', 'normal', 'Shubman Gill'),
(14, '2021-10-07', 'League',   13, 1, 2, 2, 'bat',   1, 82,  'runs',    'normal', 'Venkatesh Iyer'),
(14, '2021-10-15', 'League',   14, 1, 3, 3, 'bat',   3, 8,   'wickets', 'normal', 'Ruturaj Gaikwad');

-- -----------------------------------------------------------------------------
-- Match Innings Data (batting stats per innings)
-- -----------------------------------------------------------------------------
INSERT INTO match_innings (match_id, innings_number, batting_team_id, bowling_team_id, total_runs, total_wickets, total_overs, extras) VALUES
-- Match 1 (KKR vs MI at Eden Gardens)
(1, 1, 1, 2, 187, 3, 20.0, 12),
(1, 2, 2, 1, 171, 8, 20.0, 8),
-- Match 2 (DC vs KKR at Arun Jaitley)
(2, 1, 6, 1, 155, 9, 20.0, 10),
(2, 2, 1, 6, 159, 3, 17.4, 6),
-- Match 3 (KKR vs CSK at Eden Gardens)
(3, 1, 1, 3, 192, 4, 20.0, 14),
(3, 2, 3, 1, 183, 5, 20.0, 9),
-- Match 4 (KKR vs PBKS at Eden Gardens)
(4, 1, 1, 8, 202, 6, 20.0, 18),
(4, 2, 8, 1, 104, 10, 14.2, 5),
-- Match 5 (KKR vs CSK Final at Wankhede)
(5, 1, 3, 1, 190, 3, 20.0, 11),
(5, 2, 1, 3, 191, 4, 19.4, 7),
-- Match 6 (KKR vs SRH at Eden Gardens 2014)
(6, 1, 5, 1, 138, 8, 20.0, 9),
(6, 2, 1, 5, 141, 3, 18.2, 5),
-- Match 7 (DC vs KKR at Arun Jaitley 2014)
(7, 1, 6, 1, 152, 7, 20.0, 8),
(7, 2, 1, 6, 165, 5, 20.0, 12),
-- Match 8 (KKR vs RR at Eden Gardens 2014)
(8, 1, 1, 7, 175, 5, 20.0, 13),
(8, 2, 7, 1, 176, 2, 18.4, 7),
-- Match 9 (PBKS vs KKR at Mohali 2014)
(9, 1, 1, 8, 136, 8, 20.0, 6),
(9, 2, 8, 1, 137, 0, 14.4, 4),
-- Match 10 (KKR vs SRH Final 2014 at CSK)
(10, 1, 1, 6, 200, 7, 20.0, 15),
(10, 2, 6, 1, 198, 7, 20.0, 10),
-- Match 11 (KKR vs CSK 2016 at Eden)
(11, 1, 1, 3, 188, 4, 20.0, 11),
(11, 2, 3, 1, 172, 6, 20.0, 8),
-- Match 12 (RCB vs KKR 2016 at Chinnaswamy)
(12, 1, 4, 1, 199, 5, 20.0, 14),
(12, 2, 1, 4, 186, 7, 20.0, 9),
-- Match 13 (KKR vs SRH 2016 at Eden — loss)
(13, 1, 5, 1, 162, 5, 20.0, 9),
(13, 2, 1, 5, 154, 8, 20.0, 7),
-- Match 14 (KKR vs MI 2016 at Eden)
(14, 1, 1, 2, 187, 4, 20.0, 12),
(14, 2, 2, 1, 175, 5, 20.0, 8),
-- Match 15 (KKR vs RCB 2017 at Eden)
(15, 1, 1, 4, 197, 5, 20.0, 13),
(15, 2, 4, 1, 180, 7, 20.0, 11),
-- Match 16 (SRH vs KKR 2017 at Hyderabad — loss)
(16, 1, 5, 1, 185, 4, 20.0, 10),
(16, 2, 1, 5, 150, 8, 20.0, 6),
-- Match 17 (KKR vs PBKS 2017 at Eden)
(17, 1, 1, 8, 178, 6, 20.0, 14),
(17, 2, 8, 1, 173, 7, 20.0, 9),
-- Match 18 (KKR vs DC 2017 at Arun Jaitley — loss)
(18, 1, 1, 6, 159, 7, 20.0, 8),
(18, 2, 6, 1, 160, 3, 18.1, 5),
-- Match 19 (KKR vs CSK 2018 at Eden — loss)
(19, 1, 3, 1, 202, 5, 20.0, 12),
(19, 2, 1, 3, 169, 5, 20.0, 9),
-- Match 20 (KKR vs MI 2018 at Eden — win)
(20, 1, 1, 2, 178, 5, 20.0, 11),
(20, 2, 2, 1, 160, 6, 20.0, 8),
-- Match 21 (RCB vs KKR 2018 — win for KKR)
(21, 1, 4, 1, 176, 7, 20.0, 10),
(21, 2, 1, 4, 180, 6, 20.0, 9),
-- Match 22 (KKR vs RR 2018 at Eden — win)
(22, 1, 1, 7, 218, 4, 20.0, 16),
(22, 2, 7, 1, 193, 6, 20.0, 12),
-- Match 23 (KKR vs SRH 2019 at Eden — win)
(23, 1, 1, 5, 183, 5, 20.0, 14),
(23, 2, 5, 1, 177, 9, 20.0, 8),
-- Match 24 (MI vs KKR 2019 at Wankhede — loss)
(24, 1, 2, 1, 187, 5, 20.0, 11),
(24, 2, 1, 2, 150, 9, 20.0, 7),
-- Match 25 (KKR vs PBKS 2019 at Eden — win)
(25, 1, 1, 8, 218, 5, 20.0, 17),
(25, 2, 8, 1, 190, 7, 20.0, 13),
-- Match 26 (SRH vs KKR 2019 — loss)
(26, 1, 5, 1, 175, 4, 20.0, 9),
(26, 2, 1, 5, 158, 6, 20.0, 7),
-- Match 27 (GT vs KKR 2021 at Ahmedabad — loss)
(27, 1, 9, 1, 167, 6, 20.0, 10),
(27, 2, 1, 9, 161, 8, 20.0, 9),
-- Match 28 (KKR vs DC 2021 at Eden — win)
(28, 1, 1, 6, 194, 6, 20.0, 13),
(28, 2, 6, 1, 185, 5, 20.0, 10),
-- Match 29 (KKR vs MI in UAE 2021 — win)
(29, 1, 1, 2, 232, 2, 20.0, 18),
(29, 2, 2, 1, 150, 10, 17.0, 5),
-- Match 30 (KKR vs CSK in UAE 2021 — loss)
(30, 1, 3, 1, 190, 3, 20.0, 11),
(30, 2, 1, 3, 165, 7, 20.0, 8);
-- =============================================================================
-- KKR IPL Analytics: Core Queries
-- Project: Sports Analytics & Performance Metrics
-- Tech Stack: PostgreSQL (Window Functions, CTEs, Aggregations)
-- =============================================================================
-- Description: Complex SQL queries using JOIN, GROUP BY, and Window Functions
--              to extract KKR's historical win rates and average run rates
--              across different IPL stadiums.
-- =============================================================================

-- Get KKR's team_id for reference (should be 1 based on seed data)
-- SELECT team_id FROM teams WHERE short_code = 'KKR';

-- =============================================================================
-- QUERY 1: KKR Win Rate per Stadium
-- Technique: JOIN + GROUP BY + CASE aggregation
-- Description: For every stadium KKR has played in, calculates total matches,
--              wins, losses, and win percentage.
-- =============================================================================

SELECT
    s.stadium_name,
    s.city,
    s.pitch_type,

    COUNT(m.match_id)                                       AS total_matches,

    -- Count wins: match where KKR was team1 OR team2 and they won
    SUM(CASE WHEN m.winner_id = t.team_id THEN 1 ELSE 0 END) AS wins,

    -- Count losses: KKR played but did NOT win (excludes no-result)
    SUM(CASE
            WHEN m.result = 'normal'
             AND m.winner_id <> t.team_id
            THEN 1 ELSE 0
        END)                                                AS losses,

    -- No-result or tie
    SUM(CASE WHEN m.result IN ('no result', 'tie', 'DLS') THEN 1 ELSE 0 END)
                                                            AS no_results,

    -- Win percentage (among matches with a definitive result)
    ROUND(
        100.0 * SUM(CASE WHEN m.winner_id = t.team_id THEN 1 ELSE 0 END)
        / NULLIF(
            SUM(CASE WHEN m.result = 'normal' THEN 1 ELSE 0 END),
            0
          ),
        2
    )                                                       AS win_percentage

FROM teams t
JOIN matches m
    ON (m.team1_id = t.team_id OR m.team2_id = t.team_id)
JOIN stadiums s
    ON m.stadium_id = s.stadium_id
WHERE
    t.short_code = 'KKR'

GROUP BY
    s.stadium_id,
    s.stadium_name,
    s.city,
    s.pitch_type

ORDER BY
    total_matches DESC,
    win_percentage DESC;


-- =============================================================================
-- QUERY 2: KKR Average Run Rate per Stadium
-- Technique: JOIN + GROUP BY + AVG aggregation on innings data
-- Description: Calculates KKR's average runs scored, wickets lost, overs used,
--              and run rate when batting at each stadium.
-- =============================================================================

SELECT
    s.stadium_name,
    s.city,
    s.pitch_type,

    COUNT(mi.innings_id)                        AS innings_played,
    ROUND(AVG(mi.total_runs), 2)                AS avg_runs_scored,
    ROUND(AVG(mi.total_wickets), 2)             AS avg_wickets_lost,
    ROUND(AVG(mi.total_overs), 2)               AS avg_overs_used,
    ROUND(AVG(mi.run_rate), 2)                  AS avg_run_rate,
    MAX(mi.total_runs)                          AS highest_score,
    MIN(mi.total_runs)                          AS lowest_score

FROM teams t
JOIN match_innings mi
    ON mi.batting_team_id = t.team_id
JOIN matches m
    ON mi.match_id = m.match_id
JOIN stadiums s
    ON m.stadium_id = s.stadium_id
WHERE
    t.short_code = 'KKR'

GROUP BY
    s.stadium_id,
    s.stadium_name,
    s.city,
    s.pitch_type

ORDER BY
    avg_run_rate DESC;


-- =============================================================================
-- QUERY 3: Combined Win Rate + Run Rate Dashboard per Stadium
-- Technique: CTE + JOIN + GROUP BY + CASE
-- Description: Single-query dashboard combining both win rate and run rate
--              metrics per stadium — ideal for BI tools or reporting.
-- =============================================================================

WITH kkr_match_stats AS (
    -- All matches KKR played, tagged with stadium and result
    SELECT
        m.match_id,
        m.stadium_id,
        m.result,
        CASE WHEN m.winner_id = t.team_id THEN 1 ELSE 0 END AS is_win
    FROM teams t
    JOIN matches m
        ON (m.team1_id = t.team_id OR m.team2_id = t.team_id)
    WHERE t.short_code = 'KKR'
),
kkr_batting_stats AS (
    -- KKR's batting innings per stadium
    SELECT
        m.stadium_id,
        AVG(mi.total_runs)    AS avg_runs,
        AVG(mi.run_rate)      AS avg_rr,
        MAX(mi.total_runs)    AS highest_score,
        COUNT(mi.innings_id)  AS innings_count
    FROM teams t
    JOIN match_innings mi ON mi.batting_team_id = t.team_id
    JOIN matches m         ON mi.match_id = m.match_id
    WHERE t.short_code = 'KKR'
    GROUP BY m.stadium_id
)
SELECT
    s.stadium_name,
    s.city,
    s.state,
    s.pitch_type,

    -- Match counts
    COUNT(kms.match_id)                         AS total_matches,
    SUM(kms.is_win)                             AS wins,
    COUNT(kms.match_id) - SUM(kms.is_win)       AS losses_or_nr,

    -- Win rate
    ROUND(
        100.0 * SUM(kms.is_win)
        / NULLIF(COUNT(CASE WHEN kms.result = 'normal' THEN 1 END), 0),
        2
    )                                           AS win_percentage,

    -- Batting stats
    ROUND(kbs.avg_runs, 2)                      AS avg_runs_per_innings,
    ROUND(kbs.avg_rr, 2)                        AS avg_run_rate,
    kbs.highest_score,
    kbs.innings_count

FROM kkr_match_stats kms
JOIN stadiums s         ON kms.stadium_id = s.stadium_id
LEFT JOIN kkr_batting_stats kbs ON kbs.stadium_id = kms.stadium_id

GROUP BY
    s.stadium_id,
    s.stadium_name,
    s.city,
    s.state,
    s.pitch_type,
    kbs.avg_runs,
    kbs.avg_rr,
    kbs.highest_score,
    kbs.innings_count

ORDER BY
    total_matches DESC,
    win_percentage DESC;


-- =============================================================================
-- QUERY 4: KKR Season-by-Season Performance per Stadium (Window Function)
-- Technique: Window Function (ROW_NUMBER, SUM OVER, AVG OVER)
-- Description: Adds running totals and rolling averages of KKR's run rate
--              across seasons at each stadium using window functions.
-- =============================================================================

WITH kkr_season_batting AS (
    SELECT
        se.year                 AS season,
        s.stadium_name,
        s.city,
        mi.total_runs,
        mi.run_rate,
        mi.total_wickets
    FROM teams t
    JOIN match_innings mi ON mi.batting_team_id = t.team_id
    JOIN matches m         ON mi.match_id = m.match_id
    JOIN stadiums s        ON m.stadium_id = s.stadium_id
    JOIN seasons se        ON m.season_id = se.season_id
    WHERE t.short_code = 'KKR'
)
SELECT
    season,
    stadium_name,
    city,
    total_runs,
    total_wickets,
    ROUND(run_rate, 2)                              AS run_rate,

    -- Running total of runs at this stadium across seasons (ordered by year)
    SUM(total_runs) OVER (
        PARTITION BY stadium_name
        ORDER BY season
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    )                                               AS cumulative_runs_at_stadium,

    -- Rolling average run rate at this stadium (all seasons up to current)
    ROUND(
        AVG(run_rate) OVER (
            PARTITION BY stadium_name
            ORDER BY season
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ), 2
    )                                               AS rolling_avg_run_rate,

    -- Rank of KKR's performance at this stadium by run rate (best = 1)
    RANK() OVER (
        PARTITION BY stadium_name
        ORDER BY run_rate DESC
    )                                               AS performance_rank_at_stadium,

    -- Overall rank across all stadiums in this season by run rate
    DENSE_RANK() OVER (
        ORDER BY run_rate DESC
    )                                               AS overall_season_rank

FROM kkr_season_batting
ORDER BY
    stadium_name,
    season;


-- =============================================================================
-- QUERY 5: KKR Home vs Away Performance Breakdown
-- Technique: CASE + GROUP BY + Window Function (PERCENT_RANK)
-- Description: Compares KKR's performance metrics at their home ground
--              (Eden Gardens) vs all away venues.
-- =============================================================================

WITH kkr_all_matches AS (
    SELECT
        m.match_id,
        m.match_date,
        s.stadium_name,
        s.city,
        CASE
            WHEN s.stadium_name = 'Eden Gardens' THEN 'Home'
            ELSE 'Away'
        END                                         AS venue_type,
        m.result,
        CASE WHEN m.winner_id = t.team_id THEN 1 ELSE 0 END AS is_win,
        mi.total_runs                               AS kkr_runs,
        mi.run_rate                                 AS kkr_run_rate,
        mi.total_wickets                            AS kkr_wickets_lost
    FROM teams t
    JOIN matches m
        ON (m.team1_id = t.team_id OR m.team2_id = t.team_id)
    JOIN stadiums s
        ON m.stadium_id = s.stadium_id
    LEFT JOIN match_innings mi
        ON mi.match_id = m.match_id
       AND mi.batting_team_id = t.team_id
    WHERE t.short_code = 'KKR'
)
SELECT
    venue_type,
    COUNT(DISTINCT match_id)                        AS total_matches,
    SUM(is_win)                                     AS wins,

    ROUND(
        100.0 * SUM(is_win)
        / NULLIF(SUM(CASE WHEN result = 'normal' THEN 1 END), 0),
        2
    )                                               AS win_percentage,

    ROUND(AVG(kkr_runs), 2)                         AS avg_runs,
    ROUND(AVG(kkr_run_rate), 2)                     AS avg_run_rate,
    ROUND(AVG(kkr_wickets_lost), 2)                 AS avg_wickets_lost,
    MAX(kkr_runs)                                   AS highest_score,
    MIN(kkr_runs)                                   AS lowest_score

FROM kkr_all_matches
GROUP BY
    venue_type
ORDER BY
    venue_type;


-- =============================================================================
-- QUERY 6: Top-5 KKR Performances at Each Stadium (Window Function — NTILE)
-- Technique: CTE + ROW_NUMBER + NTILE window function
-- Description: Identifies KKR's best scoring innings at each stadium and
--              buckets them into performance quartiles.
-- =============================================================================

WITH kkr_innings AS (
    SELECT
        s.stadium_name,
        s.city,
        se.year AS season,
        mi.total_runs,
        mi.run_rate,
        mi.total_wickets,
        m.result,
        CASE WHEN m.winner_id = t.team_id THEN 'Win' ELSE 'Loss/NR' END AS match_result,

        -- Rank innings within each stadium by runs scored
        ROW_NUMBER() OVER (
            PARTITION BY s.stadium_id
            ORDER BY mi.total_runs DESC
        )                                           AS innings_rank_at_stadium,

        -- Quartile bucket across all KKR innings
        NTILE(4) OVER (
            ORDER BY mi.total_runs DESC
        )                                           AS performance_quartile

    FROM teams t
    JOIN match_innings mi ON mi.batting_team_id = t.team_id
    JOIN matches m         ON mi.match_id = m.match_id
    JOIN stadiums s        ON m.stadium_id = s.stadium_id
    JOIN seasons se        ON m.season_id = se.season_id
    WHERE t.short_code = 'KKR'
)
SELECT
    stadium_name,
    city,
    season,
    total_runs,
    total_wickets,
    ROUND(run_rate, 2)          AS run_rate,
    match_result,
    innings_rank_at_stadium,
    CASE performance_quartile
        WHEN 1 THEN 'Top 25% (Elite)'
        WHEN 2 THEN 'Upper Mid (Good)'
        WHEN 3 THEN 'Lower Mid (Below Avg)'
        WHEN 4 THEN 'Bottom 25% (Poor)'
    END                         AS performance_tier

FROM kkr_innings
WHERE innings_rank_at_stadium <= 5      -- Top 5 innings per stadium
ORDER BY
    stadium_name,
    innings_rank_at_stadium;


-- =============================================================================
-- QUERY 7: KKR Toss Impact on Win Rate per Stadium
-- Technique: JOIN + GROUP BY + CASE WHEN multi-condition aggregation
-- Description: Analyses whether winning the toss improves KKR's win rate
--              and which toss decision (bat/field) works best per venue.
-- =============================================================================

SELECT
    s.stadium_name,
    s.city,
    s.pitch_type,

    -- Toss won: bat first
    COUNT(CASE
        WHEN m.toss_winner_id = t.team_id
         AND m.toss_decision = 'bat'
        THEN 1 END)                                 AS toss_won_chose_bat,

    SUM(CASE
        WHEN m.toss_winner_id = t.team_id
         AND m.toss_decision = 'bat'
         AND m.winner_id = t.team_id
        THEN 1 ELSE 0 END)                          AS wins_after_bat,

    -- Toss won: field first
    COUNT(CASE
        WHEN m.toss_winner_id = t.team_id
         AND m.toss_decision = 'field'
        THEN 1 END)                                 AS toss_won_chose_field,

    SUM(CASE
        WHEN m.toss_winner_id = t.team_id
         AND m.toss_decision = 'field'
         AND m.winner_id = t.team_id
        THEN 1 ELSE 0 END)                          AS wins_after_field,

    -- Toss lost
    COUNT(CASE
        WHEN m.toss_winner_id <> t.team_id
        THEN 1 END)                                 AS toss_lost,

    SUM(CASE
        WHEN m.toss_winner_id <> t.team_id
         AND m.winner_id = t.team_id
        THEN 1 ELSE 0 END)                          AS wins_after_toss_lost,

    -- Overall toss-win win rate vs toss-loss win rate
    ROUND(
        100.0 * SUM(CASE
            WHEN m.toss_winner_id = t.team_id
             AND m.winner_id = t.team_id
            THEN 1 ELSE 0 END)
        / NULLIF(COUNT(CASE WHEN m.toss_winner_id = t.team_id THEN 1 END), 0),
        2
    )                                               AS win_pct_when_toss_won,

    ROUND(
        100.0 * SUM(CASE
            WHEN m.toss_winner_id <> t.team_id
             AND m.winner_id = t.team_id
            THEN 1 ELSE 0 END)
        / NULLIF(COUNT(CASE WHEN m.toss_winner_id <> t.team_id THEN 1 END), 0),
        2
    )                                               AS win_pct_when_toss_lost

FROM teams t
JOIN matches m
    ON (m.team1_id = t.team_id OR m.team2_id = t.team_id)
JOIN stadiums s
    ON m.stadium_id = s.stadium_id
WHERE
    t.short_code = 'KKR'
  AND m.result = 'normal'

GROUP BY
    s.stadium_id,
    s.stadium_name,
    s.city,
    s.pitch_type

HAVING
    COUNT(m.match_id) >= 2          -- Only stadiums with enough sample size

ORDER BY
    toss_won_chose_bat + toss_won_chose_field DESC;
-- =============================================================================
-- KKR IPL Analytics: Bonus Advanced Queries
-- Project: Sports Analytics & Performance Metrics
-- Tech Stack: PostgreSQL
-- =============================================================================

-- =============================================================================
-- BONUS QUERY 1: KKR vs Each Opponent — Head-to-Head at Each Stadium
-- Technique: Self-join pattern + GROUP BY + CASE
-- =============================================================================

SELECT
    opp.team_name                                   AS opponent,
    s.stadium_name,
    s.city,

    COUNT(m.match_id)                               AS matches_played,
    SUM(CASE WHEN m.winner_id = kkr.team_id THEN 1 ELSE 0 END) AS kkr_wins,
    SUM(CASE WHEN m.winner_id = opp.team_id THEN 1 ELSE 0 END) AS opponent_wins,

    ROUND(
        100.0 * SUM(CASE WHEN m.winner_id = kkr.team_id THEN 1 ELSE 0 END)
        / NULLIF(COUNT(m.match_id), 0),
        2
    )                                               AS kkr_win_pct

FROM teams kkr
-- Self-join to get opponent
JOIN matches m
    ON (m.team1_id = kkr.team_id OR m.team2_id = kkr.team_id)
JOIN teams opp
    ON opp.team_id = CASE
        WHEN m.team1_id = kkr.team_id THEN m.team2_id
        ELSE m.team1_id
    END
JOIN stadiums s
    ON m.stadium_id = s.stadium_id
WHERE
    kkr.short_code = 'KKR'
  AND m.result = 'normal'

GROUP BY
    opp.team_id,
    opp.team_name,
    s.stadium_id,
    s.stadium_name,
    s.city

HAVING
    COUNT(m.match_id) >= 1

ORDER BY
    matches_played DESC,
    kkr_win_pct DESC;


-- =============================================================================
-- BONUS QUERY 2: KKR's Match Outcome Trend Over Seasons (Sliding Window)
-- Technique: LAG window function to detect win/loss streaks
-- =============================================================================

WITH kkr_results AS (
    SELECT
        m.match_id,
        se.year                                     AS season,
        m.match_date,
        s.stadium_name,
        CASE WHEN m.winner_id = t.team_id THEN 'W' ELSE 'L' END AS result_flag,
        CASE WHEN m.winner_id = t.team_id THEN 1 ELSE 0 END AS is_win
    FROM teams t
    JOIN matches m
        ON (m.team1_id = t.team_id OR m.team2_id = t.team_id)
    JOIN seasons se ON m.season_id = se.season_id
    JOIN stadiums s ON m.stadium_id = s.stadium_id
    WHERE t.short_code = 'KKR' AND m.result = 'normal'
),
kkr_with_lag AS (
    SELECT
        *,
        -- Previous match result
        LAG(result_flag, 1) OVER (ORDER BY match_date)  AS prev_result,
        LAG(result_flag, 2) OVER (ORDER BY match_date)  AS prev2_result,

        -- 5-match rolling win rate
        ROUND(
            AVG(is_win::FLOAT) OVER (
                ORDER BY match_date
                ROWS BETWEEN 4 PRECEDING AND CURRENT ROW
            ) * 100, 2
        )                                               AS rolling_5_match_win_pct,

        -- Season win rate up to this match
        ROUND(
            AVG(is_win::FLOAT) OVER (
                PARTITION BY season
                ORDER BY match_date
                ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
            ) * 100, 2
        )                                               AS season_win_pct_so_far
    FROM kkr_results
)
SELECT
    season,
    match_date,
    stadium_name,
    result_flag                                     AS match_result,
    prev_result                                     AS prev_match_result,
    prev2_result                                    AS two_matches_ago,
    rolling_5_match_win_pct,
    season_win_pct_so_far,

    -- Flag potential momentum (W-W-W streak)
    CASE
        WHEN result_flag = 'W'
         AND prev_result = 'W'
         AND prev2_result = 'W'
        THEN 'On 3-match win streak'
        WHEN result_flag = 'L'
         AND prev_result = 'L'
         AND prev2_result = 'L'
        THEN 'On 3-match losing streak'
        ELSE 'Normal'
    END                                             AS momentum_status

FROM kkr_with_lag
ORDER BY match_date;


-- =============================================================================
-- BONUS QUERY 3: KKR Batting Comparison — First Innings vs Second Innings
-- Technique: FILTER clause + GROUP BY + subquery
-- =============================================================================

SELECT
    s.stadium_name,
    s.city,

    -- First innings batting
    COUNT(CASE WHEN mi.innings_number = 1 THEN 1 END)          AS first_innings_count,
    ROUND(AVG(CASE WHEN mi.innings_number = 1 THEN mi.total_runs END), 2)
                                                                AS avg_first_innings_runs,
    ROUND(AVG(CASE WHEN mi.innings_number = 1 THEN mi.run_rate END), 2)
                                                                AS avg_first_innings_rr,

    -- Second innings batting (chasing)
    COUNT(CASE WHEN mi.innings_number = 2 THEN 1 END)          AS second_innings_count,
    ROUND(AVG(CASE WHEN mi.innings_number = 2 THEN mi.total_runs END), 2)
                                                                AS avg_second_innings_runs,
    ROUND(AVG(CASE WHEN mi.innings_number = 2 THEN mi.run_rate END), 2)
                                                                AS avg_second_innings_rr,

    -- Chase success rate
    ROUND(
        100.0 * SUM(CASE
            WHEN mi.innings_number = 2
             AND m.winner_id = t.team_id
            THEN 1 ELSE 0 END)
        / NULLIF(COUNT(CASE WHEN mi.innings_number = 2 THEN 1 END), 0),
        2
    )                                                           AS chase_success_rate_pct,

    -- Set total defence rate (KKR bats first, wins)
    ROUND(
        100.0 * SUM(CASE
            WHEN mi.innings_number = 1
             AND m.winner_id = t.team_id
            THEN 1 ELSE 0 END)
        / NULLIF(COUNT(CASE WHEN mi.innings_number = 1 THEN 1 END), 0),
        2
    )                                                           AS set_total_win_rate_pct

FROM teams t
JOIN match_innings mi ON mi.batting_team_id = t.team_id
JOIN matches m         ON mi.match_id = m.match_id
JOIN stadiums s        ON m.stadium_id = s.stadium_id
WHERE
    t.short_code = 'KKR'
  AND m.result = 'normal'

GROUP BY
    s.stadium_id,
    s.stadium_name,
    s.city

ORDER BY
    (COUNT(CASE WHEN mi.innings_number = 1 THEN 1 END)
   + COUNT(CASE WHEN mi.innings_number = 2 THEN 1 END)) DESC;


-- =============================================================================
-- BONUS QUERY 4: Stadium Difficulty Index for KKR
-- Technique: Derived column + CASE bucketing
-- Description: Scores each stadium on how challenging it has been for KKR
--              based on win rate and average run rate deviation.
-- =============================================================================

WITH kkr_stadium_summary AS (
    SELECT
        s.stadium_id,
        s.stadium_name,
        s.city,
        s.pitch_type,
        COUNT(DISTINCT m.match_id)                  AS matches,
        ROUND(
            100.0 * SUM(CASE WHEN m.winner_id = t.team_id THEN 1 ELSE 0 END)
            / NULLIF(SUM(CASE WHEN m.result = 'normal' THEN 1 END), 0),
            2
        )                                           AS win_pct,
        ROUND(AVG(mi.run_rate), 2)                  AS avg_rr
    FROM teams t
    JOIN matches m
        ON (m.team1_id = t.team_id OR m.team2_id = t.team_id)
    JOIN stadiums s ON m.stadium_id = s.stadium_id
    LEFT JOIN match_innings mi
        ON mi.match_id = m.match_id
       AND mi.batting_team_id = t.team_id
    WHERE t.short_code = 'KKR' AND m.result = 'normal'
    GROUP BY s.stadium_id, s.stadium_name, s.city, s.pitch_type
    HAVING COUNT(DISTINCT m.match_id) >= 2
),
overall_avg AS (
    SELECT
        AVG(win_pct) AS overall_win_pct,
        AVG(avg_rr)  AS overall_avg_rr
    FROM kkr_stadium_summary
)
SELECT
    kss.stadium_name,
    kss.city,
    kss.pitch_type,
    kss.matches,
    kss.win_pct,
    kss.avg_rr,

    -- Difficulty: low win_pct + low run_rate = hard venue
    ROUND(
        (100 - kss.win_pct) * 0.6
        + (oa.overall_avg_rr - kss.avg_rr) * 10 * 0.4,
        2
    )                                               AS difficulty_index,

    CASE
        WHEN kss.win_pct >= oa.overall_win_pct + 10 THEN 'Fortress'
        WHEN kss.win_pct >= oa.overall_win_pct      THEN 'Favourable'
        WHEN kss.win_pct >= oa.overall_win_pct - 15 THEN 'Neutral'
        ELSE 'Challenging'
    END                                             AS venue_category

FROM kkr_stadium_summary kss
CROSS JOIN overall_avg oa
ORDER BY difficulty_index DESC;
