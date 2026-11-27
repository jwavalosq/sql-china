-- ============================================================
-- Step 4: Window functions. RANK, ROW_NUMBER, running totals, LAG.
--
-- The question: how do I rank things, track a running total,
-- and compare each year with the year before, without
-- collapsing rows?
--
-- What you will learn:
--   A window function computes across rows related to the
--   current row, but keeps every row in the result. GROUP BY
--   collapses groups. Window functions do not. RANK gives
--   tied rows the same number. ROW_NUMBER never ties. LAG
--   pulls the previous row's value, so you can compute change.
--   A running total sums every row up to the current row.
--
-- How to run this file: build the database first with
--   python3 scripts/load_database.py
-- then run this file against china.db with any SQLite tool.
-- ============================================================

-- Query 4.1: Provinces ranked by 2024 GDP.
-- RANK() OVER (ORDER BY gdp_2024_m_cny DESC) ranks every
-- province without collapsing rows. Guangdong is rank 1,
-- Jiangsu rank 2, Shandong rank 3, Zhejiang rank 4,
-- Sichuan rank 5. Tibet is rank 31, the smallest.
SELECT province, region,
       gdp_2024_m_cny,
       RANK() OVER (ORDER BY gdp_2024_m_cny DESC) AS gdp_rank
FROM provinces
ORDER BY gdp_rank ASC;

-- Query 4.2: The top province in each region.
-- PARTITION BY region restarts the numbering inside each
-- region, so every region gets its own rank 1. East: Jiangsu.
-- South Central: Guangdong. North: Beijing. Southwest:
-- Sichuan. Northwest: Shaanxi. Northeast: Liaoning.
-- The outer query keeps only rank 1 rows.
SELECT province, region, gdp_2024_m_cny
FROM (
    SELECT province, region, gdp_2024_m_cny,
           ROW_NUMBER() OVER (
               PARTITION BY region
               ORDER BY gdp_2024_m_cny DESC
           ) AS rn
    FROM provinces
)
WHERE rn = 1
ORDER BY gdp_2024_m_cny DESC;

-- Query 4.3: Running total of GDP per person, year by year.
-- This is a teaching running total, not an economic total:
-- summing GDP per person across years has no economic
-- meaning, so read it only as a window function exercise.
-- The useful running figure is in query 4.4, the running
-- count of years. The point here is the syntax: SUM() OVER
-- (ORDER BY year) adds each row to all the rows before it.
SELECT year,
       ROUND(gdp_per_capita_usd, 2) AS gdp_pc_usd,
       ROUND(SUM(gdp_per_capita_usd) OVER (
           ORDER BY year ASC
           ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ), 2) AS running_sum_gdp_pc_usd
FROM wb_longrun
ORDER BY year ASC
LIMIT 10;

-- Query 4.4: Year over year GDP growth, from the GDP column.
-- LAG(gdp_usd) pulls the previous year's GDP, so the
-- computed growth is (this year minus last year) divided
-- by last year, times 100. Compare it with the source
-- gdp_growth_pct column: they are close but not identical,
-- because the source growth is real growth, while this
-- computed growth is from current dollar GDP, which also
-- moves with prices and the exchange rate. For 1961 the
-- computed growth is minus 16.18 percent, while the source
-- real growth is minus 27.27 percent. Do not present the
-- computed figure as the real growth rate.
SELECT year,
       ROUND(gdp_growth_pct, 2) AS reported_growth_pct,
       ROUND(
           (gdp_usd - LAG(gdp_usd) OVER (ORDER BY year ASC))
           / LAG(gdp_usd) OVER (ORDER BY year ASC) * 100, 2
       ) AS computed_growth_pct
FROM wb_longrun
WHERE year BETWEEN 1960 AND 1970
ORDER BY year ASC;

-- Query 4.5: Years ranked by GDP growth, best first.
-- RANK() OVER (ORDER BY gdp_growth_pct DESC) ranks the 65
-- years that have a growth value. 1960 has NULL growth and
-- is ranked last by default in SQLite, so the WHERE clause
-- removes it. Best: 1970, 19.30 percent. Second: 1964,
-- 18.18 percent. Third: 1965, 16.95 percent.
SELECT year,
       ROUND(gdp_growth_pct, 2) AS growth_pct,
       RANK() OVER (ORDER BY gdp_growth_pct DESC) AS growth_rank
FROM wb_longrun
WHERE gdp_growth_pct IS NOT NULL
ORDER BY growth_rank ASC
LIMIT 10;

-- Query 4.6: Running total of births, 2016 to 2025.
-- SUM(births_million) OVER (ORDER BY year) adds each year
-- to the years before it. After 2016 the running total is
-- 17.86 million. After 2020 it is 76.97 million. After 2025
-- it is 123.63 million. This running total is meaningful:
-- it is the total number of babies born in the decade.
SELECT year, births_million,
       ROUND(SUM(births_million) OVER (
           ORDER BY year ASC
           ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ), 2) AS running_births_million
FROM births
ORDER BY year ASC;

-- Query 4.7: Provinces ranked by GDP per person, with the
-- gap to the top province.
-- Beijing leads on GDP per person in 2024, 227,428 CNY.
-- Shanghai is second, 217,210 CNY. Gansu is last, 52,249 CNY.
-- The gap column is Beijing minus each province, so Gansu
-- sits 175,179 CNY below Beijing. GDP per person here is
-- approximate: it divides 2024 GDP by the mid-2022
-- population, because no 2024 provincial population was
-- in the source file. Read it as approximate, as labeled.
SELECT province, region,
       gdp_per_capita_2024_approx_cny,
       RANK() OVER (
           ORDER BY gdp_per_capita_2024_approx_cny DESC
       ) AS pc_rank,
       227428 - gdp_per_capita_2024_approx_cny AS gap_to_beijing_cny
FROM provinces
ORDER BY pc_rank ASC;
