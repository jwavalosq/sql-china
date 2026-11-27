# Build Report: China in SQL

## What was built

A SQL only portfolio project on the verified China data from the published Python project, in the same story driven style as the Executive Orders in SQL and Retail in SQL projects, but on China: five-year plans, provinces, long run World Bank indicators, people, and births. Local build only at `~/workspace/sql-china/`. Nothing was published, no GitHub repo was created, nothing was posted, per the brief. Jesus will give a separate explicit go before any publish.

## Sources

See `PROVENANCE.md` for full source notes. In short: 8 processed CSVs copied from ~/workspace/china-plan-vs-reality/data/processed/, themselves built Nov 2, 2026 from World Bank World Development Indicators, NBS, the Government Work Report, the Ministry of Ecology and Environment, the iGDP tracker, NDRC, UBP, CNIPA, Wikipedia plan and provincial tables citing NBS, the 2020 census, and Pew, CIA, and China Social Survey religion estimates.

## Build steps

1. Read all 8 processed CSVs and counted rows and columns myself, instead of trusting the task brief alone. The brief headline numbers all check out: 14th plan 17 met, 2 missed, 1 not yet reported; GDP per person 156.66 dollars in 1978, 13,293.12 dollars in 2024; poverty 97.0 percent in 1981, 0.0 percent in 2019; GDP 59.85 billion dollars in 1960, 149.79 billion in 1978, 18,729.67 billion in 2024; life expectancy 33.42 years in 1960, 63.10 in 1978, 78.02 in 2024.
2. Wrote `scripts/load_database.py`, which loads the 8 CSVs into china.db with 8 tables, 180 rows in total, and renames the reserved word group to group_name in ethnic_2020 and religion_estimates.
3. Wrote the six ladder files in `sql/`, each with plain language header comments: the question, what you will learn, and how each query works line by line.
4. Ran every SQL file against the built database. Zero errors allowed, zero errors found.
5. Wrote `scripts/export_results.py` (11 results CSVs) and `scripts/make_charts.py` (8 charts, saved to both `charts/` and `docs/charts/`).
6. Wrote `docs/index.html` (one chapter per ladder step), `README.md`, this report, and `PROVENANCE.md`.
7. Grepped the whole folder for the em-dash character. Result: zero matches in text files.

## Verification log

Table counts, measured:
- wb_longrun: 66 rows, 1960 to 2025.
- provinces: 31 rows.
- plan_14th: 20 rows.
- plan_history: 14 rows.
- plan_15th: 14 rows.
- ethnic_2020: 7 rows.
- religion_estimates: 18 rows.
- births: 10 rows.
- Total: 180 rows. Database file: china.db, about 48 KB, gitignored by design.

SQL execution (all statements run with Python sqlite3, executescript):
- sql/01_foundations.sql: 10 statements, 0 errors
- sql/02_aggregations.sql: 12 statements, 0 errors
- sql/03_joins.sql: 6 statements, 0 errors
- sql/04_window_functions.sql: 7 statements, 0 errors
- sql/05_ctes_and_case.sql: 6 statements, 0 errors
- sql/06_capstone.sql: 5 statements, 0 errors
- Total: 46 statements, 0 errors.

Headline figures, all matched between SQL and an independent Python check, no adjustments:
- GDP per person: 89.72 dollars in 1960, 156.66 in 1978, 13,293.12 in 2024, 13,861.97 in 2025. Multiple 1978 to 2024: 84.86 times. Multiple 1960 to 2024: 148.15 times. Average GDP per person 1960 to 2025: 2,800.61 dollars.
- Average real GDP growth by decade: 1960s 3.37 percent, 1970s 7.39 percent, 1980s 9.74 percent, 1990s 10.06 percent, 2000s 10.37 percent, 2010s 7.66 percent, 2020s so far 4.90 percent. Average growth 1979 to 2024: 8.92 percent. Best year: 1970, 19.30 percent. Second: 1964, 18.18 percent. Worst: 1961, minus 27.27 percent.
- Decade average GDP per person: 1960s 88.88 dollars, 1970s 155.30, 1980s 249.85, 1990s 570.41, 2000s 2,009.94, 2010s 7,750.46, 2020s so far 12,765.29.
- Poverty at 2.15 dollars a day: 23 years with data, 1981 to 2022. 97.0 percent in 1981, 0.0 percent in 2019 through 2022. Bands: over 50 percent, 7 years with data, 1981 to 1999; 10 to 50 percent, 6 years, 2002 to 2012; under 10 percent above zero, 6 years, 2013 to 2018; zero, 4 years, 2019 to 2022.
- Life expectancy: 65 years with data, minimum 33.42 in 1960, maximum 78.20 in 2022, 78.02 in 2024. Rise 1960 to 2022: 44.78 years. 2025 is NULL.
- Provinces: total 2024 GDP 133,760.58 billion CNY, average province 4,314.86 billion CNY. Top 5 total GDP: Guangdong 14,148,890 million CNY, Jiangsu 13,669,690, Shandong 9,840,690, Zhejiang 9,000,700, Sichuan 6,453,790. Smallest: Tibet 278,910. Regions: East 52,122,150 million CNY, South Central 35,444,180, North 16,674,010, Southwest 15,344,280, Northwest 7,843,570, Northeast 6,332,390. Source shares sum to 99.22 percent.
- GDP per person by province, approximate: Beijing 227,428 CNY, Shanghai 217,210, Jiangsu 160,537, Fujian 137,241, Zhejiang 136,851. Lowest: Gansu 52,249, Heilongjiang 53,172, Guangxi 56,854, Guizhou 58,728, Jilin 60,924. Bands: High 125,000 CNY or more, 6 provinces, average 168,471 CNY; Middle 75,000 to 124,999, 15 provinces, average 87,453 CNY; Low under 75,000, 10 provinces, average 61,517 CNY.
- Growth multiples 2000 to 2024: 20 times or more, 2 provinces, Tibet 23.5, Guizhou 21.8; 15 to 19.9 times, 12 provinces; 10 to 14.9 times, 14 provinces; under 10 times, 3 provinces, Heilongjiang 5.7, Liaoning 6.9.
- 14th plan: met 17, missed 2, not yet reported 1. Binding 8: 6 met, 1 missed, 1 not yet reported. Indicative 12: 11 met, 1 missed. Missed: carbon intensity, target minus 18 percent, actual about minus 12 percent; childcare slots, target 4.5, actual 4.1. Not yet reported: working-age average education, target 11.3 years.
- 15th plan: 14 rows, binding 6, indicative 6, blank type 2. Binding targets include carbon about 17 percent, non-fossil 25 percent, forest 25.8 percent, grain 725 million tons, PM2.5 under 27, working-age education 11.7 years.
- Ethnic groups: total 1,411,780,000 people, shares sum 100.02 percent. Han 1,286,310,000, 91.11 percent.
- Religion: 3 sources, 6 groups each. Pew 2023: No religion 93.0 percent, Buddhism 3.7, Christianity 1.4, Islam 1.3, Folk beliefs 0.2, Other 0.3. CIA 2021, among people claiming a belief: Unaffiliated 52.1, Folk beliefs 21.9, Buddhism 18.2, Christianity 5.1, Islam 1.8, Other 0.9.
- Births: total 123.63 million, average 12.36 million a year, maximum 17.86 in 2016, minimum 7.92 in 2025, fall 55.66 percent from 2016 to 2025. Only rise: 2024, 9.54 million after 9.02 in 2023.
- Join checks: wb joined to births on year gives 10 rows, 2016 to 2025. Provinces joined to region totals gives 31 rows. Religion self-join on group gives 4 rows for groups present in both Pew and CIA: Buddhism, Christianity, Folk beliefs, Islam. Plan history left joined to the scorecard counts gives 14 rows, with the scorecard only on the 14th plan. The 14th to 15th theme mapping gives 7 rows.

Corrections made during verification (caught before delivery, not glossed over):
- The first draft of the aggregations comments gave the wrong decade average GDP per person figures, the wrong births total, and the wrong second best growth year. All were corrected to the measured SQL values: decade averages 88.88, 155.30, 249.85, 570.41, 2,009.94, 7,750.46, 12,765.29; births total 123.63 million, average 12.36; second best growth 1964, 18.18 percent; average GDP per person 2,800.61 dollars; life expectancy maximum 78.20 in 2022, not 78.02 in 2024.
- The first draft of the CTE comments gave the wrong provincial band counts and poverty band counts. Corrected to the measured values: bands High 6, Middle 15, Low 10; poverty bands Over 50 percent 7 years, 10 to 50 percent 6 years, Under 10 percent 6 years, Zero 4 years; growth multiples 20 or more 2, 15 to 19.9 12, 10 to 14.9 14, Under 10 3.
- The first draft used integer division in three SQL queries, SUM(gdp_2024_m_cny) / 1000, which truncates in SQLite. Fixed to / 1000.0 in all three places, and the totals now read 133,760.58 billion CNY, not 133,760.00.
- The first draft of the joins comment said the source shares sum to 99.25 percent. The measured sum is 99.22 percent, gap 0.78 points. Fixed.
- The first draft of the window functions comment said the computed 1961 growth was minus 16.15 percent. The measured computed growth is minus 16.18 percent, against the reported real growth of minus 27.27 percent. Fixed, and the comment now explains the difference: computed growth is from current dollar GDP, reported growth is real growth.
- A stray semicolon in a comment in 01_foundations.sql made the semicolon count 47 instead of 46. Removed, so the count matches the 46 statements.

Charts: 8 PNG files, all validated as readable images, in both `charts/` and `docs/charts/`:
01_gdp_per_capita, 02_growth_by_decade, 03_top_provinces, 04_gdp_by_region, 05_plan_scorecard, 06_poverty, 07_births, 08_life_expectancy.

Results: 11 CSV files in `results/`, all generated by scripts/export_results.py from the built database.

Em-dash check: grep for the em-dash character across the text files in the project returned zero matches.

## Cuts and limits

- The database file is gitignored and must be rebuilt with the load script. That is intentional: the repo ships code and small CSVs, not a binary database.
- The 8 source CSVs are small, about 44 KB in total, and are shipped in data/processed/ with provenance noted. No large raw file is shipped.
- The famine toll is not a table column. It is quoted only as the attributed range 15 million to 46 million.
- There is no elections table. China holds no competitive presidential elections, and none is faked.
- Religion figures are estimates from 3 sources with different bases. They are not averaged.
- Provincial GDP per person is approximate, using mid-2022 population.
- The 15th plan figures are proposals and plan summaries, with disagreements flagged, not settled final figures.
- Charts are matplotlib only, plain styled, built from query result CSVs. No interactive dashboard was built for this project, because the brief asked for SQL mastery, not a dashboard.
