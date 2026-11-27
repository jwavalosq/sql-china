-- ============================================================
-- Step 1: Foundations. SELECT, WHERE, ORDER BY, LIMIT, DISTINCT.
--
-- The question: what is in these tables, and how do I look at
-- just the rows I care about?
--
-- What you will learn:
--   SELECT picks columns. FROM picks the table. WHERE filters rows.
--   ORDER BY sorts rows. LIMIT keeps only the first few rows.
--   DISTINCT removes duplicates, so you see each value once.
--   LIKE lets you search inside text. The percent sign means
--   "any characters can go here".
--
-- How to run this file: build the database first with
--   python3 scripts/load_database.py
-- then run this file against china.db with any SQLite tool.
-- Every query below is independent. Run them in order.
--
-- The tables: wb_longrun, 66 rows, one per year, 1960 to 2025,
-- World Bank indicators. provinces, 31 rows, one per province
-- level division. plan_14th, 20 rows, one per 14th plan target.
-- plan_history, 14 rows, one per five-year plan. plan_15th,
-- 14 rows. ethnic_2020, 7 rows. religion_estimates, 18 rows.
-- births, 10 rows, 2016 to 2025. All figures come from the
-- verified China project CSVs. See PROVENANCE.md for sources.
-- ============================================================

-- Query 1.1: The first 10 years in the World Bank long run.
-- SELECT * means "give me every column". ORDER BY year ASC
-- sorts oldest first, because ASC means ascending, smallest first.
-- LIMIT 10 stops after 10 rows, so the result stays small.
-- The first year is 1960: GDP per person 89.72 dollars,
-- life expectancy 33.4 years, population 667,070,000.
SELECT *
FROM wb_longrun
ORDER BY year ASC
LIMIT 10;

-- Query 1.2: The 10 most recent years.
-- Same query, but DESC means descending, largest first, so the
-- newest years come first. The newest year is 2025: GDP per
-- person 13,861.97 dollars. Life expectancy and fertility are
-- NULL for 2025 in this file, because the World Bank series
-- had no value for that year when the data was fetched.
SELECT *
FROM wb_longrun
ORDER BY year DESC
LIMIT 10;

-- Query 1.3: The 10 biggest provinces by 2024 GDP.
-- ORDER BY gdp_2024_m_cny DESC puts the largest GDP first.
-- GDP is in million CNY. Guangdong leads with 14,148,890,
-- then Jiangsu with 13,669,690, then Shandong with 9,840,690.
SELECT province, region, gdp_2024_m_cny,
       share_of_national_2024_pct
FROM provinces
ORDER BY gdp_2024_m_cny DESC
LIMIT 10;

-- Query 1.4: Every region in the provinces table, listed once.
-- DISTINCT collapses repeats. There are 6 regions: East,
-- South Central, North, Southwest, Northwest, Northeast.
-- East has 7 provinces, Northeast has only 3.
SELECT DISTINCT region
FROM provinces
ORDER BY region ASC;

-- Query 1.5: How many provinces, and how many regions?
-- COUNT(*) counts rows. COUNT(DISTINCT region) counts each
-- region once. There are 31 provinces and 6 regions.
SELECT COUNT(*) AS provinces,
       COUNT(DISTINCT region) AS regions
FROM provinces;

-- Query 1.6: The 14th plan targets with the word intensity
-- in the indicator name.
-- LIKE '%intensity%' means "the indicator contains the
-- letters intensity anywhere". The percent signs stand for
-- any characters before and after. There are 2: energy
-- intensity, met, and carbon intensity, missed.
SELECT indicator, type, target, actual, status
FROM plan_14th
WHERE indicator LIKE '%intensity%'
ORDER BY indicator ASC;

-- Query 1.7: The 14th plan targets that were missed.
-- WHERE keeps only rows where status matches exactly.
-- There are 2 missed: carbon intensity, target minus 18
-- percent, actual about minus 12 percent, and childcare
-- slots, target 4.5 per 1,000 children under 3, actual 4.1.
SELECT indicator, type, target, actual, source
FROM plan_14th
WHERE status = 'missed'
ORDER BY indicator ASC;

-- Query 1.8: Births in the most recent year in the file.
-- The births table has 10 rows, 2016 to 2025. In 2025
-- births were 7.92 million, down from 17.86 million in 2016.
SELECT *
FROM births
ORDER BY year DESC
LIMIT 1;

-- Query 1.9: Ethnic groups in 2020, biggest share first.
-- The 2020 census groups are Han 91.11 percent, Zhuang
-- 1.39 percent, Uyghur 0.84 percent, Hui 0.81 percent,
-- Miao 0.79 percent, Manchu 0.74 percent, and all other
-- minorities combined 4.34 percent. Shares sum to 100.02
-- percent because of rounding in the source.
SELECT group_name, population, share_pct
FROM ethnic_2020
ORDER BY share_pct DESC;

-- Query 1.10: What Pew found on religion in 2023.
-- WHERE filters to one source, so you compare within one
-- survey, not across different bases. Pew, self-identified:
-- No religion 93.0 percent, Buddhism 3.7 percent,
-- Christianity 1.4 percent, Islam 1.3 percent, Folk beliefs
-- 0.2 percent, Other 0.3 percent. These are estimates.
-- The census does not ask about religion.
SELECT group_name, share_pct
FROM religion_estimates
WHERE source LIKE 'Pew%'
ORDER BY share_pct DESC;
