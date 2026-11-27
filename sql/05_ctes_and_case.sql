-- ============================================================
-- Step 5: CTEs and CASE. WITH clauses, CASE WHEN buckets.
--
-- The question: how do I break a hard question into steps,
-- and sort rows into labeled buckets?
--
-- What you will learn:
--   WITH names a step, so a long query reads top to bottom.
--   CASE WHEN sorts each row into a bucket by a rule you
--   state. The buckets are yours: change the thresholds and
--   the counts change, so always state the thresholds.
--
-- How to run this file: build the database first with
--   python3 scripts/load_database.py
-- then run this file against china.db with any SQLite tool.
-- ============================================================

-- Query 5.1: The 14th plan score, built in two steps.
-- The CTE counts targets by status. The outer query turns
-- those counts into shares. Met: 17 of 20, 85.0 percent.
-- Missed: 2 of 20, 10.0 percent. Not yet reported: 1 of 20,
-- 5.0 percent. The Government Work Report claim that all
-- 20 were accomplished is shown in PROVENANCE.md next to
-- this count. The two missed targets are carbon intensity
-- and childcare slots. The unreported target is working-age
-- average education.
WITH counts AS (
    SELECT status, COUNT(*) AS targets
    FROM plan_14th
    GROUP BY status
)
SELECT status, targets,
       ROUND(targets * 100.0 / (SELECT COUNT(*) FROM plan_14th), 1) AS share_pct
FROM counts
ORDER BY targets DESC;

-- Query 5.2: Provinces sorted into GDP per person bands.
-- CASE WHEN puts each province in one band. The thresholds
-- are stated here: under 75,000 CNY, 75,000 to 124,999 CNY,
-- and 125,000 CNY or more. The bands are descriptive, not
-- official categories. High band: 6 provinces, including
-- Beijing, Shanghai, and Jiangsu. Middle band: 15 provinces.
-- Low band: 10 provinces, including Gansu, Heilongjiang,
-- and Guizhou. The low band holds the poorest provinces by
-- this approximate measure, but GDP per person is not income.
SELECT
    CASE
        WHEN gdp_per_capita_2024_approx_cny >= 125000 THEN 'High: 125,000 CNY or more'
        WHEN gdp_per_capita_2024_approx_cny >= 75000 THEN 'Middle: 75,000 to 124,999 CNY'
        ELSE 'Low: under 75,000 CNY'
    END AS pc_band,
    COUNT(*) AS provinces,
    ROUND(AVG(gdp_per_capita_2024_approx_cny), 0) AS avg_pc_cny,
    ROUND(SUM(gdp_2024_m_cny) / 1000.0, 2) AS total_gdp_bn_cny
FROM provinces
GROUP BY pc_band
ORDER BY avg_pc_cny DESC;

-- Query 5.3: GDP per person by decade, built in steps.
-- The CTE first averages GDP per person inside each decade.
-- The outer query then labels each decade. 1960s: 88.88 dollars.
-- 1970s: 155.30 dollars. 1980s: 249.85 dollars. 1990s: 570.41
-- dollars. 2000s: 2,009.94 dollars. 2010s: 7,750.46 dollars.
-- 2020s so far: 12,765.29 dollars. The jump from the 2000s
-- to the 2010s is the largest, in dollars and in percentage
-- terms. These are decade averages, not endpoints. Endpoints
-- are in query 6.3.
WITH decade_avg AS (
    SELECT (year / 10) * 10 AS decade,
           ROUND(AVG(gdp_per_capita_usd), 2) AS avg_gdp_pc_usd
    FROM wb_longrun
    GROUP BY decade
)
SELECT decade, avg_gdp_pc_usd,
    CASE
        WHEN avg_gdp_pc_usd < 200 THEN 'Under 200 dollars'
        WHEN avg_gdp_pc_usd < 1000 THEN '200 to 999 dollars'
        WHEN avg_gdp_pc_usd < 5000 THEN '1,000 to 4,999 dollars'
        ELSE '5,000 dollars or more'
    END AS level_label
FROM decade_avg
ORDER BY decade ASC;

-- Query 5.4: Poverty sorted into bands, by year.
-- CASE WHEN puts each year with poverty data into a band.
-- Over 50 percent: 7 years with data, 1981 to 1999. 10 to
-- 50 percent: 6 years with data, 2002 to 2012. Under 10
-- percent, above zero: 6 years with data, 2013 to 2018.
-- Zero: 2019 to 2022, 4 years. Poverty data exists for 23
-- years in total, 1981 to 2022, with gaps. Years with no
-- poverty value are excluded by the WHERE clause, not
-- counted as zero.
SELECT
    CASE
        WHEN poverty_215_pct > 50 THEN 'Over 50 percent'
        WHEN poverty_215_pct >= 10 THEN '10 to 50 percent'
        WHEN poverty_215_pct > 0 THEN 'Under 10 percent, above zero'
        ELSE 'Zero'
    END AS poverty_band,
    COUNT(*) AS years,
    MIN(year) AS first_year,
    MAX(year) AS last_year
FROM wb_longrun
WHERE poverty_215_pct IS NOT NULL
GROUP BY poverty_band
ORDER BY MIN(poverty_215_pct) DESC;

-- Query 5.5: Births sorted into bands, and the fall labeled.
-- CASE WHEN puts each year in a band. 15 million or more:
-- 2016, 2017, 2018, 3 years. 10 to 14.99 million: 2019,
-- 2020, 2021, 3 years. Under 10 million: 2022, 2023, 2024,
-- 2025, 4 years. The 2024 rise, 9.54 million after 9.02
-- million in 2023, is the only rise in the file. The next
-- year, 2025, fell again to 7.92 million, the lowest value.
SELECT year, births_million,
    CASE
        WHEN births_million >= 15 THEN '15 million or more'
        WHEN births_million >= 10 THEN '10 to 14.99 million'
        ELSE 'Under 10 million'
    END AS births_band
FROM births
ORDER BY year ASC;

-- Query 5.6: Provincial growth, 2000 to 2024, in multiples.
-- The CTE carries the multiple and the region. The outer
-- query labels each province. 20 times or more: Tibet 23.5,
-- Guizhou 21.8. 15 to 19.9 times: 12 provinces, including
-- Jiangsu, Shaanxi, and Chongqing. 10 to 14.9 times: 14
-- provinces. Under 10 times: 3 provinces, including
-- Heilongjiang 5.7, the lowest, and Liaoning 6.9. A high
-- multiple can mean fast growth from a small 2000 base:
-- Tibet had the smallest 2000 GDP, 11,890 million CNY.
WITH multiples AS (
    SELECT province, region, gdp_multiple_2000_to_2024
    FROM provinces
)
SELECT
    CASE
        WHEN gdp_multiple_2000_to_2024 >= 20 THEN '20 times or more'
        WHEN gdp_multiple_2000_to_2024 >= 15 THEN '15 to 19.9 times'
        WHEN gdp_multiple_2000_to_2024 >= 10 THEN '10 to 14.9 times'
        ELSE 'Under 10 times'
    END AS growth_band,
    COUNT(*) AS provinces
FROM multiples
GROUP BY growth_band
ORDER BY MIN(gdp_multiple_2000_to_2024) DESC;
