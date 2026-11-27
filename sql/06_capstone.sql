-- ============================================================
-- Step 6: Capstone. Five recruiter style interview questions.
--
-- Each question is answered in one well commented query.
-- Try each question yourself first, then read the answer.
-- Every number below comes from the tables in this project.
-- Sources are named in PROVENANCE.md. No figure is invented.
-- ============================================================

-- Capstone 1: Which 14th plan targets were missed, and by how much?
-- Answer: 2 of 20 were missed. Carbon intensity: target
-- minus 18 percent, actual about minus 12 percent, a gap of
-- 6 points. Childcare slots per 1,000 children under 3:
-- target 4.5, actual 4.1, a gap of 0.4 slots. One target is
-- not yet reported: working-age average education, target
-- 11.3 years. The other 17 were met. The Government Work
-- Report claim that all 20 were accomplished is shown in
-- PROVENANCE.md next to the 17 met, 2 missed, 1 not yet
-- reported count. This query lists only the missed rows,
-- so a reader sees the gap, not just the headline score.
SELECT indicator, type, target, actual, source, note
FROM plan_14th
WHERE status = 'missed'
ORDER BY indicator ASC;

-- Capstone 2: Which provinces lead and which lag?
-- Answer: by total GDP in 2024, Guangdong leads with
-- 14,148,890 million CNY, then Jiangsu, then Shandong.
-- Tibet is smallest, 278,910 million CNY. By GDP per person,
-- approximate, Beijing leads with 227,428 CNY, then Shanghai
-- with 217,210 CNY. Gansu is lowest, 52,249 CNY, then
-- Heilongjiang with 53,172 CNY. The two rankings differ:
-- Guangdong is biggest in total, but only 111,356 CNY per
-- person, because 127.06 million people lived there in 2022.
-- This query gives the top 5 and the bottom 5 by GDP per
-- person, with total GDP beside them, so both rankings are
-- visible at once.
SELECT province, region,
       gdp_per_capita_2024_approx_cny,
       gdp_2024_m_cny
FROM (
    SELECT province, region, gdp_per_capita_2024_approx_cny,
           gdp_2024_m_cny,
           ROW_NUMBER() OVER (
               ORDER BY gdp_per_capita_2024_approx_cny DESC
           ) AS rn_high,
           ROW_NUMBER() OVER (
               ORDER BY gdp_per_capita_2024_approx_cny ASC
           ) AS rn_low
    FROM provinces
)
WHERE rn_high <= 5 OR rn_low <= 5
ORDER BY gdp_per_capita_2024_approx_cny DESC;

-- Capstone 3: How did GDP per person change from 1978 to 2024?
-- Answer: from 156.66 dollars in 1978 to 13,293.12 dollars
-- in 2024, a multiple of 84.86 times, an increase of
-- 13,136.46 dollars. From 1960 the change is larger still:
-- 89.72 dollars in 1960 to 13,293.12 dollars in 2024, a
-- multiple of 148.15 times. Average real GDP growth from
-- 1979 to 2024 was 8.92 percent a year. The 2025 value,
-- 13,861.97 dollars, is also in the file, but this question
-- stops at 2024 because the task brief stops there and the
-- 2024 life expectancy value, 78.02 years, is the last
-- complete comparison year for the other indicators.
-- This query returns the two endpoint rows and the multiple,
-- computed in SQL, not typed in by hand.
SELECT
    (SELECT gdp_per_capita_usd FROM wb_longrun WHERE year = 1978) AS gdp_pc_1978_usd,
    (SELECT gdp_per_capita_usd FROM wb_longrun WHERE year = 2024) AS gdp_pc_2024_usd,
    ROUND(
        (SELECT gdp_per_capita_usd FROM wb_longrun WHERE year = 2024)
        / (SELECT gdp_per_capita_usd FROM wb_longrun WHERE year = 1978), 2
    ) AS multiple_1978_to_2024,
    ROUND(
        (SELECT gdp_per_capita_usd FROM wb_longrun WHERE year = 2024)
        - (SELECT gdp_per_capita_usd FROM wb_longrun WHERE year = 1978), 2
    ) AS increase_usd,
    (SELECT gdp_per_capita_usd FROM wb_longrun WHERE year = 1960) AS gdp_pc_1960_usd,
    ROUND(
        (SELECT gdp_per_capita_usd FROM wb_longrun WHERE year = 2024)
        / (SELECT gdp_per_capita_usd FROM wb_longrun WHERE year = 1960), 2
    ) AS multiple_1960_to_2024;

-- Capstone 4: What drove the poverty fall?
-- Answer: poverty at the 2.15 dollar line fell from 97.0
-- percent in 1981 to 0.0 percent in 2019, and stayed at
-- 0.0 percent through 2022, the last year with data. In
-- the same years, GDP per person rose from 197.43 dollars
-- in 1981 to 10,342.90 dollars in 2019. Urban share rose
-- from 20.16 percent to 62.71 percent. Life expectancy rose
-- from 64.78 years to 77.94 years. Fertility fell from 2.79
-- to 1.50. This query shows the two endpoint years side by
-- side. It does not prove what caused the fall. Growth,
-- urbanization, health, and policy all moved together, and
-- this file cannot separate them. Say that in an interview,
-- do not claim a single cause.
SELECT year,
       ROUND(gdp_per_capita_usd, 2) AS gdp_pc_usd,
       ROUND(urban_pct, 2) AS urban_pct,
       ROUND(life_expectancy, 2) AS life_expectancy,
       ROUND(fertility, 2) AS fertility,
       poverty_215_pct
FROM wb_longrun
WHERE year IN (1981, 2019)
ORDER BY year ASC;

-- Capstone 5: What do the 15th plan targets imply?
-- Answer: the 15th plan sets a harder bar than the 14th
-- plan achieved on the two hardest rows. Carbon intensity:
-- 14th plan target minus 18 percent, actual about minus 12
-- percent, missed. 15th plan target about minus 17 percent
-- over the plan, with one summary bracketing 17.7 percent.
-- Non-fossil share: 14th plan target about 20 percent,
-- actual 21.7 percent, met. 15th plan target 25 percent,
-- with one summary citing about 27 percent. Forest coverage:
-- 14th plan target 24.1 percent, actual past 25 percent, met.
-- 15th plan target 25.8 percent. Patents: 14th plan target
-- 12 per 10,000 people, actual 16. 15th plan target over 22.
-- Working-age education: 14th plan target 11.3 years, not
-- yet reported. 15th plan target 11.7 years, binding.
-- Life expectancy: latest verified figure 79.0 years in 2024,
-- UBP table, against a World Bank 78.0 years in 2024.
-- 15th plan target 80 years by 2030. The long-range goal is
-- to lay the foundation for doubling per capita GDP by 2035
-- from 2020, which needs about 4.17 percent average growth.
-- This query lists the binding 15th plan targets, so the
-- hardest commitments are visible first.
SELECT indicator, target_2030, type, source, note
FROM plan_15th
WHERE type = 'binding'
ORDER BY indicator ASC;
