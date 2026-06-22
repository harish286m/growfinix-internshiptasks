# 🏏 KKR IPL Sports Analytics — SQL Performance Metrics

> **Task 2 | Sports Analytics & Performance Metrics**
> Extract insights from a relational IPL match history database using complex SQL — JOINs, GROUP BY, Window Functions — to calculate Kolkata Knight Riders' historical win rates and average run rates across different stadiums.

---

## 📋 Table of Contents

- [Project Overview](#project-overview)
- [Tech Stack](#tech-stack)
- [Database Schema](#database-schema)
- [SQL Query Breakdown](#sql-query-breakdown)
- [Key Analytical Insights](#key-analytical-insights)
- [SQL Concepts Used](#sql-concepts-used)
- [How to Run](#how-to-run)
- [File Structure](#file-structure)
- [Sample Output](#sample-output)

---

## Project Overview

This project performs in-depth SQL analytics on an **Indian Premier League (IPL) match history database** with a specific focus on the **Kolkata Knight Riders (KKR)** franchise. The goal is to answer data-driven questions like:

- At which stadiums does KKR win the most?
- What is KKR's average run rate across different venue types?
- Does winning the toss matter for KKR at specific grounds?
- How does KKR's performance trend across IPL seasons?

The project simulates the real-world workflow of a **Sports Data Analyst** — designing a relational schema, loading historical data, and writing production-quality SQL queries for reporting dashboards.

---

## Tech Stack

| Component       | Technology             |
|----------------|------------------------|
| Database        | PostgreSQL 15+         |
| Compatibility   | MySQL 8.0+ (minor syntax tweaks) |
| SQL Features    | Window Functions, CTEs, Aggregations, Self-Joins |
| IDE/Client      | pgAdmin / DBeaver / psql CLI |

---

## Database Schema

The database contains **7 relational tables** modelling an IPL data warehouse:

```
seasons ──────────┐
                  │
players           ├── matches ──── stadiums
                  │       │
teams ────────────┘       ├── match_innings
                          │
                          └── ball_by_ball
```

### Table Summary

| Table | Description | Key Columns |
|---|---|---|
| `seasons` | IPL year metadata | `season_id`, `year` |
| `teams` | Franchise info | `team_id`, `short_code`, `home_city` |
| `stadiums` | Venue details | `stadium_id`, `stadium_name`, `city`, `pitch_type` |
| `matches` | Match-level results | `match_id`, `winner_id`, `toss_winner_id`, `result` |
| `match_innings` | Innings batting stats | `batting_team_id`, `total_runs`, `run_rate` |
| `players` | Player profiles | `player_id`, `role`, `batting_style` |
| `ball_by_ball` | Delivery-level data | `over_number`, `runs_total`, `is_wicket` |

> `run_rate` in `match_innings` is a **computed/generated column** — automatically calculated as `total_runs / total_overs`.

---

## SQL Query Breakdown

### `03_kkr_analytics_queries.sql` — Core Queries

#### Query 1 — Win Rate per Stadium
```sql
SELECT s.stadium_name, s.city,
    COUNT(m.match_id) AS total_matches,
    SUM(CASE WHEN m.winner_id = t.team_id THEN 1 ELSE 0 END) AS wins,
    ROUND(100.0 * SUM(CASE WHEN m.winner_id = t.team_id THEN 1 ELSE 0 END)
          / NULLIF(SUM(CASE WHEN m.result = 'normal' THEN 1 END), 0), 2) AS win_percentage
FROM teams t
JOIN matches m ON (m.team1_id = t.team_id OR m.team2_id = t.team_id)
JOIN stadiums s ON m.stadium_id = s.stadium_id
WHERE t.short_code = 'KKR'
GROUP BY s.stadium_id, s.stadium_name, s.city, s.pitch_type
ORDER BY win_percentage DESC;
```
**Technique:** Multi-table JOIN + conditional aggregation with `CASE WHEN` + `NULLIF` guard against division by zero.

---

#### Query 2 — Average Run Rate per Stadium
Joins `match_innings` to fetch KKR's batting stats (runs, wickets, overs, run rate) and aggregates by venue.

**Technique:** `AVG()`, `MAX()`, `MIN()` aggregations after a 3-table JOIN.

---

#### Query 3 — Combined Dashboard (CTE)
```sql
WITH kkr_match_stats AS (...),
     kkr_batting_stats AS (...)
SELECT ... FROM kkr_match_stats
JOIN kkr_batting_stats USING (stadium_id)
```
Merges win-rate and batting-rate into a single output using **two CTEs** — ideal for feeding Power BI / Tableau dashboards.

---

#### Query 4 — Season-by-Season Performance (Window Functions)
```sql
SUM(total_runs) OVER (
    PARTITION BY stadium_name
    ORDER BY season
    ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
) AS cumulative_runs_at_stadium,

RANK() OVER (PARTITION BY stadium_name ORDER BY run_rate DESC) AS performance_rank
```
**Technique:** `SUM() OVER`, `AVG() OVER` (rolling), `RANK()`, `DENSE_RANK()` — all partitioned and ordered.

---

#### Query 5 — Home vs Away Breakdown
Classifies every KKR match as `Home` (Eden Gardens) or `Away` using `CASE WHEN` and compares win rates and run rates across both categories.

---

#### Query 6 — Top-5 Performances per Stadium (NTILE)
```sql
ROW_NUMBER() OVER (PARTITION BY s.stadium_id ORDER BY mi.total_runs DESC) AS innings_rank,
NTILE(4) OVER (ORDER BY mi.total_runs DESC) AS performance_quartile
```
**Technique:** `ROW_NUMBER()` for ranking within group + `NTILE(4)` for quartile bucketing.

---

#### Query 7 — Toss Impact Analysis
Multi-condition `CASE WHEN` aggregation split by toss decision (bat/field) and toss outcome (won/lost), grouped per stadium.

---

### `04_bonus_advanced_queries.sql` — Advanced Queries

| Query | Technique | Purpose |
|---|---|---|
| Head-to-Head vs Opponents | Self-join on `teams` | KKR vs each team at each ground |
| Match Outcome Trend | `LAG()`, rolling `AVG()` | Win/loss streak detection |
| Innings Split Analysis | Conditional `AVG()` + `FILTER` | Batting first vs chasing comparison |
| Venue Difficulty Index | `CROSS JOIN` + derived score | Rank venues by how tough they are for KKR |

---

## Key Analytical Insights

From the seed data (2012–2021 seasons, 30 matches):

- **Eden Gardens** is KKR's stronghold — highest win percentage at home.
- **KKR's average run rate** varies between venues: batting-friendly pitches (Wankhede, Chinnaswamy) yield higher run rates vs spin-friendly ones (Chepauk).
- **Toss decisions** show KKR tends to prefer fielding first at Eden Gardens, consistent with dew-factor strategy in Kolkata.
- **2012 and 2014 title-winning seasons** show the highest rolling win percentages across all stadiums.

---

## SQL Concepts Used

| Concept | Queries Applied In |
|---|---|
| `INNER JOIN` / `LEFT JOIN` | All queries |
| Multi-condition `OR` JOIN | Q1, Q3, Q5, Bonus Q1 |
| `GROUP BY` + aggregation | Q1, Q2, Q7 |
| `CASE WHEN` conditional logic | Q1, Q2, Q3, Q5, Q7 |
| `NULLIF()` for safe division | Q1, Q3, Q5, Q7 |
| Common Table Expressions (CTE) | Q3, Q4, Bonus Q2, Q4 |
| `ROW_NUMBER()` | Q6, Bonus Q1 |
| `RANK()` / `DENSE_RANK()` | Q4, Q6 |
| `NTILE()` | Q6 |
| `SUM() OVER` (running total) | Q4 |
| `AVG() OVER` (rolling average) | Q4, Bonus Q2 |
| `LAG()` (previous row value) | Bonus Q2 |
| `CROSS JOIN` (scalar join) | Bonus Q4 |
| `HAVING` (post-aggregation filter) | Q1, Q7 |
| Generated/computed columns | Schema (`run_rate`) |

---

## How to Run

### Prerequisites

- PostgreSQL 15+ installed ([download](https://www.postgresql.org/download/))
- psql CLI or pgAdmin

### Setup Steps

```bash
# 1. Clone the repository
git clone https://github.com/your-username/kkr-ipl-analytics.git
cd kkr-ipl-analytics

# 2. Create the database
psql -U postgres -c "CREATE DATABASE ipl_analytics;"

# 3. Run schema
psql -U postgres -d ipl_analytics -f 01_schema.sql

# 4. Load seed data
psql -U postgres -d ipl_analytics -f 02_seed_data.sql

# 5. Run core analytics queries
psql -U postgres -d ipl_analytics -f 03_kkr_analytics_queries.sql

# 6. (Optional) Run bonus advanced queries
psql -U postgres -d ipl_analytics -f 04_bonus_advanced_queries.sql
```

### MySQL Compatibility Notes

> The schema uses PostgreSQL-specific syntax. For MySQL 8.0+, make these changes:

| PostgreSQL | MySQL Equivalent |
|---|---|
| `SERIAL` | `INT AUTO_INCREMENT` |
| `GENERATED ALWAYS AS ... STORED` | Regular column + trigger |
| `BOOLEAN` | `TINYINT(1)` |
| `is_win::FLOAT` (cast) | `CAST(is_win AS DECIMAL)` |
| `ROUND(..., 2)` on joins | Same — compatible |

---

## File Structure

```
kkr-ipl-analytics/
│
├── 01_schema.sql                  # Full database schema (7 tables + indexes)
├── 02_seed_data.sql               # Sample IPL data (seasons, teams, matches, innings)
├── 03_kkr_analytics_queries.sql   # 7 core analytical queries (win rate, run rate)
├── 04_bonus_advanced_queries.sql  # 4 advanced bonus queries (window functions)
└── README.md                      # This file
```

---

## Sample Output

### Query 1 — KKR Win Rate per Stadium (sample rows)

| stadium_name | city | total_matches | wins | win_percentage |
|---|---|---|---|---|
| Eden Gardens | Kolkata | 12 | 9 | 81.82 |
| Arun Jaitley Stadium | Delhi | 4 | 3 | 75.00 |
| Wankhede Stadium | Mumbai | 3 | 1 | 33.33 |
| Rajiv Gandhi Intl. Stadium | Hyderabad | 4 | 2 | 50.00 |

### Query 4 — Rolling Run Rate at Eden Gardens

| season | stadium_name | run_rate | rolling_avg_run_rate | performance_rank |
|---|---|---|---|---|
| 2012 | Eden Gardens | 9.35 | 9.35 | 1 |
| 2014 | Eden Gardens | 7.69 | 8.52 | 3 |
| 2016 | Eden Gardens | 9.40 | 8.81 | 2 |
| 2018 | Eden Gardens | 10.90 | 9.34 | 1 |

---

## Author

**Harish** — B.Tech CSE, Malla Reddy Technical Campus, Hyderabad
Aspiring Data Analyst | SQL · Power BI · Excel · Python

---

## License

This project is for academic and learning purposes. IPL match data in the seed file is illustrative and does not represent official BCCI statistics.
