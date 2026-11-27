-- ============================================================
-- Step 2: Aggregations. COUNT, SUM, AVG, MIN, MAX, GROUP BY, HAVING.
--
-- The question: how much did China change, who is biggest, and
-- which groups dominate?
--
-- What you will learn:
--   COUNT counts rows. SUM, AVG, MIN, and MAX summarize numbers.
--   GROUP BY splits rows into groups, one result row per group.
--   HAVING filters groups, the way WHERE filters single rows.
--   NULL values are skipped by these functions, so a series
--   with gaps, like poverty, counts only the years that exist.
--
-- How to run this file: build the database first with
--   python3 scripts/load_database.py
-- then run this file against china.db with any SQLite tool.
-- ============================================================

-- Query 2.1: GDP per person, summarized over 1960 to 2025.
-- MIN is 71.06 dollars in 1962, MAX is 13,861.97 dollars
-- in 2025. AVG over the whole period is 2,800.61 dollars,
-- which is not a useful number on its own, because the
-- series grows so much. The endpoints in query 6.3 matter more.
SELECT COUNT(*) AS years,
       ROUND(MIN(gdp_per_capita_usd), 2) AS min_gdp_pc_usd,
       ROUND(MAX(gdp_per_capita_usd), 2) AS max_gdp_pc_usd,
       ROUND(AVG(gdp_per_capita_usd), 2) AS avg_gdp_pc_usd
FROM wb_longrun;

-- Query 2.2: Average GDP growth by decade.
-- GROUP BY decade groups the 66 years into 7 decades.
-- 1960s: 3.37 percent. 1970s: 7.39 percent. 1980s: 9.74 percent.
-- 1990s: 10.06 percent. 2000s: 10.37 percent. 2010s: 7.66 percent.
-- 2020s so far, 2020 to 2025: 4.90 percent. The 1960s average
-- is pulled down by 1961, minus 27.27 percent, the worst year
-- in the file. The best year is 1970, plus 19.30 percent.
SELECT (year / 10) * 10 AS decade,
       COUNT(*) AS years,
       ROUND(AVG(gdp_growth_pct), 2) AS avg_growth_pct
FROM wb_longrun
WHERE gdp_growth_pct IS NOT NULL
GROUP BY decade
ORDER BY decade ASC;

-- Query 2.3: The worst and best growth years.
-- MIN and MAX on gdp_growth_pct, with the year attached by
-- ordering. Worst: 1961, minus 27.27 percent. Best: 1970,
-- plus 19.30 percent. Second best: 1964, plus 18.18 percent.
SELECT year, ROUND(gdp_growth_pct, 2) AS growth_pct
FROM wb_longrun
WHERE gdp_growth_pct IS NOT NULL
ORDER BY gdp_growth_pct ASC
LIMIT 3;

-- Query 2.4: Provinces summarized: total, average, biggest, smallest.
-- Total 2024 GDP across the 31 provinces is 133,760.58
-- billion CNY, from the sum of gdp_2024_m_cny divided by
-- 1,000. That is NOT the national total: the NBS national
-- figure is higher, and provincial sums do not match it
-- exactly. Use the source share column for shares.
-- Average province GDP is 4,314.86 billion CNY in 2024.
-- Biggest: Guangdong, 14,148,890 million CNY. Smallest:
-- Tibet, 278,910 million CNY.
SELECT COUNT(*) AS provinces,
       ROUND(SUM(gdp_2024_m_cny) / 1000.0, 2) AS total_gdp_2024_bn_cny,
       ROUND(AVG(gdp_2024_m_cny) / 1000.0, 2) AS avg_gdp_2024_bn_cny,
       ROUND(MAX(gdp_2024_m_cny) / 1000.0, 2) AS max_gdp_2024_bn_cny,
       ROUND(MIN(gdp_2024_m_cny) / 1000.0, 2) AS min_gdp_2024_bn_cny
FROM provinces;

-- Query 2.5: GDP by region, biggest first, only regions over
-- 10,000,000 million CNY.
-- GROUP BY region, then HAVING keeps only groups whose total
-- passes the threshold. East leads with 52,122,150 million
-- CNY, then South Central with 35,444,180, then North with
-- 16,674,010, then Southwest with 15,344,280. Northwest and
-- Northeast fall below the threshold and are filtered out.
SELECT region,
       COUNT(*) AS provinces,
       ROUND(SUM(gdp_2024_m_cny), 2) AS total_gdp_2024_m_cny
FROM provinces
GROUP BY region
HAVING SUM(gdp_2024_m_cny) > 10000000
ORDER BY total_gdp_2024_m_cny DESC;

-- Query 2.6: The 14th plan scorecard, counted by status.
-- GROUP BY status gives the headline score: met 17, missed 2,
-- not yet reported 1, out of 20 targets. The Government Work
-- Report claim that all 20 were accomplished is shown in
-- PROVENANCE.md next to this count, so the two are not confused.
SELECT status, COUNT(*) AS targets
FROM plan_14th
GROUP BY status
ORDER BY targets DESC;

-- Query 2.7: The 14th plan scorecard, counted by type and status.
-- Binding targets: 8 in total, 6 met, 1 missed, 1 not yet
-- reported. Indicative targets: 12 in total, 11 met, 1 missed.
-- The missed binding target is carbon intensity. The missed
-- indicative target is childcare slots.
SELECT type, status, COUNT(*) AS targets
FROM plan_14th
GROUP BY type, status
ORDER BY type ASC, status ASC;

-- Query 2.8: Ethnic groups in 2020, total population and share.
-- SUM(population) is 1,411,780,000, which matches the 2020
-- census total of 1,411.78 million. SUM(share_pct) is 100.02,
-- not 100.00, because of rounding in the source. Han alone
-- is 1,286,310,000 people, 91.11 percent.
SELECT COUNT(*) AS groups,
       SUM(population) AS total_population,
       ROUND(SUM(share_pct), 2) AS total_share_pct,
       MAX(population) AS largest_group_population
FROM ethnic_2020;

-- Query 2.9: Religion estimates, counted by source.
-- GROUP BY source: each of the 3 sources has 6 groups.
-- The sources do NOT agree, and they should not be averaged.
-- Pew 2023, self-identified, puts No religion at 93.0 percent.
-- CIA 2021, among people claiming a belief, puts Unaffiliated
-- at 52.1 percent. China Social Survey 2010 puts Ancestor and
-- god cults at 56.2 percent. Different bases, different answers.
SELECT source, COUNT(*) AS groups
FROM religion_estimates
GROUP BY source
ORDER BY source ASC;

-- Query 2.10: Births, 2016 to 2025, summarized.
-- Total births over the 10 years: 123.63 million. Average:
-- 12.36 million a year. Maximum: 17.86 million in 2016.
-- Minimum: 7.92 million in 2025. Births fell 55.66 percent
-- from 2016 to 2025. There was a small rise in 2024, 9.54
-- million, up from 9.02 million in 2023, then a fall again.
SELECT COUNT(*) AS years,
       ROUND(SUM(births_million), 2) AS total_births_million,
       ROUND(AVG(births_million), 2) AS avg_births_million,
       MAX(births_million) AS max_births_million,
       MIN(births_million) AS min_births_million
FROM births;

-- Query 2.11: Poverty at the 2.15 dollar line, years with data.
-- COUNT(poverty_215_pct) counts only non-NULL rows: 23 years,
-- 1981 to 2022. In 1981 poverty was 97.0 percent. By 2019 it
-- was 0.0 percent, and it stayed at 0.0 percent through 2022,
-- the last year with data. No poverty value exists after 2022
-- in this file, so do not claim a 2024 or 2025 poverty figure.
SELECT COUNT(poverty_215_pct) AS years_with_data,
       MIN(year) AS first_year,
       MAX(year) AS last_year,
       MAX(poverty_215_pct) AS max_poverty_pct,
       MIN(poverty_215_pct) AS min_poverty_pct
FROM wb_longrun;

-- Query 2.12: Life expectancy, summarized.
-- MIN is 33.42 years in 1960, MAX is 78.20 years in 2022.
-- The 2025 value is NULL, so it is skipped. The rise from
-- 1960 to 2022 is 44.78 years. Read the 1960 figure with
-- care: it reflects the famine years, and the toll for those
-- years is an attributed range of 15 million to 46 million,
-- never a settled single number.
SELECT COUNT(life_expectancy) AS years_with_data,
       ROUND(MIN(life_expectancy), 2) AS min_life_expectancy,
       ROUND(MAX(life_expectancy), 2) AS max_life_expectancy,
       ROUND(MAX(life_expectancy) - MIN(life_expectancy), 2) AS rise_years
FROM wb_longrun;
