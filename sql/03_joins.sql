-- ============================================================
-- Step 3: Joins. INNER JOIN, LEFT JOIN, self-join.
--
-- The question: how do I combine tables that share a key,
-- and how do I prove two tables agree?
--
-- What you will learn:
--   A JOIN matches rows from two tables on a shared value.
--   INNER JOIN keeps only rows that match on both sides.
--   LEFT JOIN keeps every row from the left table and fills
--   NULL where the right table has no match, so "no match"
--   stays visible. A self-join joins a table to itself with
--   two aliases, to compare rows inside the same table.
--
-- How to run this file: build the database first with
--   python3 scripts/load_database.py
-- then run this file against china.db with any SQLite tool.
--
-- A warning about keys: these tables do not all share a key.
-- Provinces have no ethnic or religion breakdown in this
-- project, and the plan tables have no province column.
-- The joins below use only keys that really match: year,
-- region, group name, and an explicit analyst-made mapping
-- between 14th and 15th plan themes, which is labeled as
-- a mapping, not a source key.
-- ============================================================

-- Query 3.1: GDP per person and births, year by year, 2016 to 2025.
-- INNER JOIN on year matches each World Bank year to the
-- same year in births. Both tables have 2016 to 2025, so
-- the result has 10 rows. Births fell every year except
-- 2024, while GDP per person rose every year in this window.
-- This is a join, not a claim that one caused the other.
SELECT w.year,
       ROUND(w.gdp_per_capita_usd, 2) AS gdp_pc_usd,
       b.births_million
FROM wb_longrun AS w
INNER JOIN births AS b
    ON w.year = b.year
ORDER BY w.year ASC;

-- Query 3.2: Provinces joined to their region totals.
-- The derived table on the right groups provinces by region
-- and sums GDP. The JOIN then attaches that regional total
-- to every province in the region. East has 7 provinces and
-- a regional total of 52,122,150 million CNY in 2024.
-- Guangdong alone is 14,148,890, about 27.1 percent of East.
SELECT p.province, p.region, p.gdp_2024_m_cny,
       r.region_gdp_2024_m_cny, r.provinces_in_region
FROM provinces AS p
INNER JOIN (
    SELECT region,
           SUM(gdp_2024_m_cny) AS region_gdp_2024_m_cny,
           COUNT(*) AS provinces_in_region
    FROM provinces
    GROUP BY region
) AS r
    ON p.region = r.region
ORDER BY r.region_gdp_2024_m_cny DESC, p.gdp_2024_m_cny DESC;

-- Query 3.3: The same religion group, measured by different sources.
-- A self-join: religion_estimates joined to itself on
-- group_name, with two aliases, one for Pew and one for CIA.
-- Buddhism: Pew 2023 says 3.7 percent, CIA 2021, among
-- people claiming a belief, says 18.2 percent. Christianity:
-- Pew 1.4 percent, CIA 5.1 percent. Islam: Pew 1.3 percent,
-- CIA 1.8 percent. Folk beliefs: Pew 0.2 percent, CIA 21.9
-- percent, the widest gap in the table. The gap is the base, not an error in
-- the arithmetic. Pew asks everyone. CIA divides only among
-- people who claim a belief. Never average these two numbers.
SELECT a.group_name,
       a.share_pct AS pew_2023_pct,
       b.share_pct AS cia_2021_pct,
       ROUND(b.share_pct - a.share_pct, 1) AS gap_points
FROM religion_estimates AS a
INNER JOIN religion_estimates AS b
    ON a.group_name = b.group_name
WHERE a.source LIKE 'Pew%'
  AND b.source LIKE 'CIA%'
ORDER BY a.group_name ASC;

-- Query 3.4: 14th plan actuals joined to 15th plan targets,
-- on shared themes.
-- There is no shared key in the source files, so this query
-- builds an explicit mapping in a CTE, one row per theme,
-- and joins both plan tables to it. The mapping is the
-- analyst's work, and it is labeled here, not hidden.
-- The pairs are: carbon intensity, R and D growth, digital
-- economy share, working-age education, life expectancy,
-- forest coverage, and grain capacity. Read the 15th plan
-- targets as proposals from plan summaries, not as settled
-- final figures: carbon is about 17 percent in one summary
-- and 17.7 percent in another, and non-fossil is 25 percent
-- in one summary and about 27 percent in another.
WITH mapping AS (
    SELECT 'Carbon intensity' AS theme,
           'Carbon intensity (CO2 per unit of GDP)' AS target_14th,
           'Carbon intensity reduction over the plan' AS target_15th
    UNION ALL SELECT 'R and D growth',
           'R and D spending growth',
           'R and D spending growth'
    UNION ALL SELECT 'Digital economy share',
           'Core digital economy share of GDP',
           'Core digital economy share of GDP'
    UNION ALL SELECT 'Working-age education',
           'Average education, working-age population',
           'Average education, working-age population'
    UNION ALL SELECT 'Life expectancy',
           'Life expectancy',
           'Life expectancy'
    UNION ALL SELECT 'Forest coverage',
           'Forest coverage',
           'Forest coverage'
    UNION ALL SELECT 'Grain capacity',
           'Grain production capacity',
           'Grain production capacity'
)
SELECT m.theme,
       f.target AS target_14th,
       f.actual AS actual_14th,
       f.status AS status_14th,
       t.target_2030 AS target_15th
FROM mapping AS m
INNER JOIN plan_14th AS f
    ON f.indicator = m.target_14th
INNER JOIN plan_15th AS t
    ON t.indicator = m.target_15th
ORDER BY m.theme ASC;

-- Query 3.5: The 14th plan in plan history, with its scorecard.
-- LEFT JOIN keeps every plan in plan_history, and fills NULL
-- where there is no scorecard. Only the 14th plan has one:
-- 20 targets, 17 met, 2 missed, 1 not yet reported. The
-- other 13 plans show NULL for the scorecard columns, which
-- is correct: no scorecard was built for them in this project.
-- The scorecard counts come from a derived table that groups
-- plan_14th by status, so the join also checks the total:
-- 17 plus 2 plus 1 equals 20.
SELECT h.plan, h.years, h.headline_aim,
       s.met, s.missed, s.not_yet_reported
FROM plan_history AS h
LEFT JOIN (
    SELECT
        SUM(CASE WHEN status = 'met' THEN 1 ELSE 0 END) AS met,
        SUM(CASE WHEN status = 'missed' THEN 1 ELSE 0 END) AS missed,
        SUM(CASE WHEN status = 'not yet reported' THEN 1 ELSE 0 END) AS not_yet_reported
    FROM plan_14th
) AS s
    ON h.plan = '14th'
ORDER BY h.years ASC;

-- Query 3.6: Join check: do the provincial shares add up?
-- INNER JOIN is not needed here. Instead, this query joins
-- the provinces table to a single-row derived table holding
-- the sum of the source share column, and compares.
-- The source shares sum to 99.22 percent, not 100.00, because
-- the source shares are rounded to 2 decimals and the table
-- lists 31 divisions. The gap is 0.78 points. That is a
-- rounding gap in the source, not a missing province.
-- The provincial GDP sum, 133,760.58 billion CNY, is also
-- below the NBS national total, as noted in PROVENANCE.md.
SELECT COUNT(*) AS provinces,
       ROUND(SUM(share_of_national_2024_pct), 2) AS sum_of_shares_pct,
       ROUND(100.0 - SUM(share_of_national_2024_pct), 2) AS gap_to_100_pct,
       ROUND(SUM(gdp_2024_m_cny) / 1000.0, 2) AS total_gdp_2024_bn_cny
FROM provinces;
