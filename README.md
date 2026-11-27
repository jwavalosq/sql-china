# China in SQL

I started with a simple question. What happens when a country plans its economy in five-year plans for decades, and can I score those plans, honestly, with SQL alone?

China planned its economy in five-year plans, grew from 89.72 dollars of GDP per person in 1960 to 13,293.12 dollars in 2024, and cut extreme poverty from 97.0 percent in 1981 to 0.0 percent in 2019. I wanted to see that change in the numbers, target by target, province by province, year by year, and to say plainly where the data is strong and where it is not.

Published at github.com/jwavalosq/sql-china, story site jwavalosq.github.io/sql-china.

## The question I started with

I wanted to learn SQL on a country, not on toy data. So I asked: if I put 65 years of World Bank indicators, 31 provinces, and the 14th Five-Year Plan into one small database, what would SQL let me see that a headline would not?

A five-year plan is a set of targets for the next five years. Some targets are binding, which means the government must hit them. Others are indicative, which means they are goals, not hard rules. The 14th plan, 2021 to 2025, had 20 targets. This project scores them: 17 met, 2 missed, 1 not yet reported. GDP per person is GDP divided by population, in current US dollars, from the World Bank. Extreme poverty here means living on less than 2.15 dollars a day.

## Why it matters

China's rise is one of the biggest economic stories of our lifetime, and it is also one of the most argued about. Headlines pick one number and run with it. A plan scorecard, a provincial table, and a 65 year series let you check the claim instead of repeating it. That is what SQL is for here: not to settle every debate, but to make the evidence checkable.

This project helps anyone who wants to learn SQL on real, small, clean tables, and anyone who wants a clear, sourced answer to how China changed, and where its own targets were met or missed.

## What I did, step by step

First, I took the 8 verified processed CSVs from my published China Python project, built Nov 2, 2026 from World Bank World Development Indicators, NBS, the Government Work Report, the Ministry of Ecology and Environment, the iGDP tracker, NDRC, UBP, CNIPA, Wikipedia plan and provincial tables citing NBS, the 2020 census, and Pew, CIA, and China Social Survey religion estimates. I counted every file myself instead of trusting the brief alone. The headline numbers all check out.

Next, I built a loader, `scripts/load_database.py`, that loads the 8 CSVs into a SQLite database with 8 tables and 180 rows in total. It renames the reserved word `group` to `group_name` in the ethnic and religion tables. No values change.

Then I wrote six SQL files, one step at a time, in `sql/`. Each file is self contained and heavily commented, with the question in plain words, what you will learn, and how each query works line by line:

1. `sql/01_foundations.sql`: SELECT, WHERE, ORDER BY, LIMIT, DISTINCT, LIKE. Look at rows.
2. `sql/02_aggregations.sql`: COUNT, SUM, AVG, MIN, MAX, GROUP BY, HAVING. Count and group.
3. `sql/03_joins.sql`: INNER JOIN, LEFT JOIN, self-join. Combine tables and check they agree.
4. `sql/04_window_functions.sql`: ROW_NUMBER, RANK, running totals, LAG. Rank and compare without collapsing rows.
5. `sql/05_ctes_and_case.sql`: WITH clauses, CASE WHEN buckets, plan scores and provincial bands. Break hard questions into steps.
6. `sql/06_capstone.sql`: five recruiter style interview questions, each answered in one well commented query.

I ran all 46 SQL statements against the database. Zero errors. I exported the key results to 11 CSVs in `results/`, and I built 8 charts from those results, in `charts/` and in `docs/charts/`. The story site is `docs/index.html`, with one chapter per ladder step.

## What I found

Every number below comes from the queries in this repo, checked against an independent Python check. Nothing here is guessed.

- GDP per person: 89.72 dollars in 1960, 156.66 dollars in 1978, 13,293.12 dollars in 2024. That is 84.86 times the 1978 figure, and 148.15 times the 1960 figure. Average real GDP growth from 1979 to 2024 was 8.92 percent a year.
- Extreme poverty at the 2.15 dollar line: 97.0 percent in 1981, 0.0 percent in 2019, and 0.0 percent through 2022, the last year with data.
- Life expectancy: 33.42 years in 1960, 63.10 years in 1978, 78.20 years in 2022, the highest year in the file. The 2024 value is 78.02 years.
- 14th plan: 17 met, 2 missed, 1 not yet reported. Missed: carbon intensity, target minus 18 percent, actual about minus 12 percent; childcare slots, target 4.5 per 1,000 children under 3, actual 4.1. Not yet reported: working-age average education, target 11.3 years.
- Provinces: Guangdong leads total GDP in 2024, 14,148,890 million CNY, 10.5 percent of the national total in the source column. Jiangsu is second, Shandong third. By GDP per person, approximate, Beijing leads, 227,428 CNY, then Shanghai, 217,210 CNY. Gansu is lowest, 52,249 CNY.
- Regions: East leads total 2024 GDP, 52,122,150 million CNY, then South Central, North, and Southwest.
- Births: 17.86 million in 2016, 7.92 million in 2025, a fall of 55.66 percent. Total births 2016 to 2025: 123.63 million.
- Ethnic groups, 2020 census: Han 91.11 percent, 1,286,310,000 people. All minorities together are 8.89 percent.
- The provincial shares in the source sum to 99.22 percent, not 100.00, because of rounding. The 31 provinces sum to 133,760.58 billion CNY in 2024, below the NBS national total. Use the source share column, not a recomputed sum.

## What it means

The scale of the change is hard to overstate, and the scorecard keeps it honest at the same time. GDP per person rose almost 85 times from 1978 to 2024, and extreme poverty went from nearly everyone to zero in the measured years. But the plan did not hit everything: carbon intensity and childcare slots both missed, and one target is still not yet reported. A plan that meets 17 of 20 targets is a strong result, not a perfect one, and saying so is the point.

The provincial picture is just as uneven. Guangdong alone is larger than most countries, while Gansu's GDP per person, 52,249 CNY, is less than a quarter of Beijing's 227,428 CNY. Growth lifted the whole country, but it did not lift every place equally. And the births series points the other way: 17.86 million births in 2016, 7.92 million in 2025. The next chapter of this story will be written by demography, not just by growth.

## How to run it yourself

### In Colab first

Open a new Google Colab notebook, clone or upload this project folder, install the requirements, and run the loader to rebuild the database. Then run each SQL file in order with Python sqlite3, or open the database and run the queries step by step. The loader rebuilds the database from the 8 CSVs, so you do not need a database file to start.

### On your laptop second

You need only Python and SQLite. The loader needs pandas to read the CSVs. Charts need matplotlib.

```bash
pip install -r requirements.txt
python3 scripts/load_database.py
sqlite3 china.db < sql/01_foundations.sql
```

Repeat the last command for files 02 through 06, in order.

The database file is gitignored on purpose. You rebuild it any time with the load script, which loads the 8 processed CSVs in data/processed/. Those CSVs are copies of the verified files from the China Python project. Query outputs live in `results/`. Charts live in `charts/` and in `docs/charts/`. The story site is `docs/index.html`, with one chapter per ladder step.

## The data model

- `wb_longrun`: one row per year, 66 rows, 1960 to 2025. World Bank World Development Indicators.
- `provinces`: one row per province level division, 31 rows. GDP in million CNY, population in mid-2022, GDP per person approximate.
- `plan_14th`: one row per 14th plan target, 20 rows. Status is met, missed, or not yet reported.
- `plan_history`: one row per five-year plan, 14 rows, 1st to 14th.
- `plan_15th`: one row per 15th plan target or note, 14 rows.
- `ethnic_2020`: one row per census group, 7 rows, 2020 census.
- `religion_estimates`: one row per source and group, 18 rows, 3 sources times 6 groups.
- `births`: one row per year, 10 rows, 2016 to 2025, births in millions.

Total across all 8 tables: 180 rows. This is a small, clean dataset, which is the point: the SQL is the work here, not wrestling with a huge file.

## The honest limits, read this before you quote a total

The Great Leap Forward famine toll is shown ONLY as an attributed scholarly range of 15 million to 46 million, never as a settled single number. The sources behind that range are in PROVENANCE.md: government statistics about 15 million, Ashton, Hill, Piazza, and Zeitz about 30 million, Cao Shuji 32.5 million, Yang Jisheng 36 million, Frank Dikotter at least 45 million, a figure other scholars have questioned.

China holds no competitive presidential elections, so there is no elections chapter in this project, and none is faked. Do not invent election results.

14th plan outcomes are official NBS and NDRC figures, cross-checked against World Bank and IMF where the Python project did so. The source is stated with each number in the scorecard. The life expectancy row disagrees across sources: the UBP table says 79.0 years in 2024, the World Bank series says 78.02 years in 2024. Both figures are kept.

Religion figures are estimates, label them as such. Pew 2023 is self-identified affiliation. CIA 2021 is among people claiming a belief. China Social Survey is 2010. The census does not ask about religion. Do not average the three sources.

GDP per person by province is approximate: it divides 2024 GDP by the mid-2022 population, because no 2024 provincial population was in the source file.

The 15th plan figures are proposals and plan summaries, not final settled figures. Carbon is about 17 percent in one summary and 17.7 percent in another. Non-fossil share is 25 percent in one summary and about 27 percent in another. Both figures are kept and flagged.

No language model was trained or used here. This project is SQL only, by design: the point is to master SQL.

## Files

- `scripts/load_database.py`: loads the 8 CSVs in data/processed/ and builds china.db.
- `scripts/export_results.py`: runs the key queries and writes `results/` CSVs.
- `scripts/make_charts.py`: builds the 8 charts from `results/` CSVs.
- `sql/`: the six ladder files, in order.
- `results/`: 11 CSV outputs of the key queries.
- `charts/` and `docs/charts/`: 8 charts.
- `docs/index.html`: the story site, one chapter per ladder step.
- `data/processed/`: the 8 source CSVs, copied from the verified China Python project.
- `BUILD_REPORT.md`, `PROVENANCE.md`: sources, build steps, verification log.

Published at github.com/jwavalosq/sql-china, story site jwavalosq.github.io/sql-china.
