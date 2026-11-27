# Provenance: China in SQL

## Source, with what was taken from it

All 8 CSVs in data/processed/ are copies of the verified processed files from the published Python project, ~/workspace/china-plan-vs-reality/data/processed/. No new data was collected for this SQL project, and no number was invented. The Python project fetched and checked the data on Nov 2, 2026. Its full provenance is in ~/workspace/china-plan-vs-reality/data/raw/PROVENANCE.md. Read that file for the complete source notes. The summary below is what this SQL project uses.

- World Bank, World Development Indicators, API, no key. Fetched by the Python project into data/raw/wb_*.json, 20 series, then merged into wb_longrun.csv, 66 rows, 1960 to 2025. Series: GDP current USD (NY.GDP.MKTP.CD), GDP per capita USD (NY.GDP.PCAP.CD), GDP growth percent (NY.GDP.MKTP.KD.ZG), population (SP.POP.TOTL), urban population share (SP.URB.TOTL.IN.ZS), life expectancy (SP.DYN.LE00.IN), fertility (SP.DYN.TFRT.IN), poverty at 2.15 dollars a day (SI.POV.DDAY), exports and imports as percent of GDP (NE.EXP.GNFS.ZS, NE.IMP.GNFS.ZS), energy use per capita (EG.USE.PCAP.KG.OE), forest area share (AG.LND.FRST.ZS), research spending share (GB.XPD.RSDV.GD.ZS), age dependency (SP.POP.DPND), population 65 and over (SP.POP.65UP.TO.ZS), population 0 to 14 (SP.POP.0014.TO.ZS), rural population share (SP.RUR.TOTL.ZS). Coverage: most series 1960 to 2025, poverty 1981 to 2022, research spending 1996 to 2023. The CO2 per capita series returned zero points from the API and was dropped in the Python project.
- National Bureau of Statistics, 2025 Statistical Communique, Feb 28, 2026. Used in the Python project for the 14th plan scorecard and the 2025 figures: GDP 140,187.9 billion yuan, up 5.0 percent; per capita GDP 99,665 yuan (13,953 dollars); urbanization 67.89 percent; births 7.92 million; total population 1,404.89 million.
- Government Work Report, delivered March 5, 2026. Used for the statement that all 20 major 14th plan targets were accomplished, average growth of 5.4 percent over the plan period, and forest coverage past 25 percent in 2025. That claim is shown next to the scorecard count in this project, 17 met, 2 missed, 1 not yet reported, so the two are not confused.
- Ministry of Ecology and Environment, via Xinhua, Jan and Mar 2026. Good air quality days 89.3 percent in 2025, PM2.5 average 28 micrograms per cubic meter, surface water good quality 91.4 percent.
- iGDP China Carbon Neutrality Tracker newsletter, Jan-Feb 2026 issue. Full-period 14th plan energy intensity reduction of 15 percent against a 13.5 percent target, carbon intensity reduction of about 12 percent against an 18 percent target, non-fossil energy share 21.7 percent in 2025 against about 20 percent. These are tracker figures, not official releases, and are labeled that way in the scorecard.
- NDRC, State Council Information Office, Aug 12, 2025. Energy intensity reduction of 11.6 percent for 2021 to 2024 only, shown next to the full-period tracker figure so the two are not confused.
- UBP macroeconomics table, Nov 2025. Life expectancy 79.0 years, physicians 3.4 per 1,000, pension coverage 95.0 percent, childcare slots 4.1 per 1,000. This table appears to use 2024 actuals, published before final 2025 data, so every figure from it is labeled with the year 2024 in the scorecard.
- CNIPA via Xinhua. High-value invention patents per 10,000 people, 16 at end-2025, against a target of 12.
- Wikipedia, Five-year plans of China, and List of Chinese administrative divisions by GDP and by population. Used for plan history narrative and for provincial GDP in million CNY for 2025 preliminary, 2024 revised, and 2000, plus 2025 real growth rates and mid-2022 populations, citing NBS data. The national 2025 total on the provincial table, 140,187,920 million CNY, matches the NBS communique exactly, which cross-checks the table.
- Seventh National Population Census, 2020, released May 11, 2021. Mainland population 1,411.78 million; Han 1,286,310,000, 91.11 percent; ethnic minorities 125.47 million, 8.89 percent.
- Religion sources: Pew Research Center, 2023, self-identified affiliation; CIA World Factbook, 2021 estimates among people claiming a belief; China Social Survey, 2010. Official Christian count of about 44 million, 38 million Protestant plus 6 million Catholic, as of 2018, from secondary summaries of official figures. Independent estimates of 70 to 100 million or higher by 2024, from secondary summaries. The census does not ask about religion, so all religion figures are survey or administrative estimates.

## File structure, measured, not assumed

- wb_longrun.csv: 66 rows plus header, 17 columns, years 1960 to 2025. GDP per capita 1978 is 156.66 dollars, 2024 is 13,293.12 dollars. GDP 1960 is 59.85 billion dollars, 1978 is 149.79 billion dollars, 2024 is 18,729.67 billion dollars. Life expectancy 1960 is 33.42 years, 1978 is 63.10 years, 2022 is 78.20 years, the highest year, 2024 is 78.02 years. Poverty has values for 23 years, 1981 to 2022, and is NULL elsewhere. Life expectancy and fertility are NULL for 2025.
- provinces.csv: 31 rows plus header, 12 columns. Total 2024 GDP across the 31 provinces is 133,760.58 billion CNY. Total 2025 preliminary GDP is 139,376.75 billion CNY, below the NBS national total of 140,187.92 billion CNY. Source shares sum to 99.22 percent, not 100.00, because of rounding.
- plan_14th_scorecard.csv: 20 rows plus header, 8 columns. Status: met 17, missed 2, not yet reported 1. Binding: 8 targets, 6 met, 1 missed, 1 not yet reported. Indicative: 12 targets, 11 met, 1 missed.
- plan_history.csv: 14 rows plus header, 7 columns, plans 1st to 14th.
- plan_15th_targets.csv: 14 rows plus header, 5 columns. Type: binding 6, indicative 6, blank 2.
- ethnic_2020.csv: 7 rows plus header, 3 columns. Total population 1,411,780,000. Shares sum to 100.02 percent because of rounding.
- religion_estimates.csv: 18 rows plus header, 3 columns, 3 sources times 6 groups.
- births.csv: 10 rows plus header, 2 columns, 2016 to 2025. Total 123.63 million, average 12.36 million a year.

## Data quirks, handled honestly in the loader

- The column named group in ethnic_2020.csv and religion_estimates.csv is renamed to group_name in the database, because group is a reserved word in SQLite. No values change.
- The 14th plan life expectancy row disagrees across sources: UBP says 79.0 years in 2024, World Bank says 78.02 years in 2024. Both figures are kept, in plan_14th and in wb_longrun, and the disagreement is stated in the README and in the scorecard note.
- The 15th plan carbon and non-fossil figures disagree across summaries: carbon about 17 percent in one summary and 17.7 percent in another; non-fossil 25 percent in one summary and about 27 percent in another. Both figures are kept in plan_15th and flagged.
- Provincial GDP per person is approximate: 2024 GDP divided by mid-2022 population. No 2024 provincial population was in the source file.
- The famine toll is not a column in any table. It is shown only as an attributed range in the README and in this file.

## Great Leap Forward famine estimates

Government statistics: about 15 million excess deaths. Ashton, Hill, Piazza, and Zeitz, 1984: about 30 million premature deaths. Cao Shuji: 32.5 million. Yang Jisheng, Tombstone: 36 million. Frank Dikotter, Mao's Great Famine, 2010: at least 45 million, from provincial archives, a figure other scholars have questioned. Current Wikipedia summary of the range: 15 to 46 million, with newer estimates concentrated between 30 million and 46 million. Hardest hit provinces by share dead: Anhui 18 percent, Chongqing 15 percent, Sichuan 13 percent, Guizhou 11 percent, Hunan 8 percent. This project quotes only the range, 15 million to 46 million, never a single settled number.

## What was not done

- No rows were invented. No election results were invented: China holds no competitive presidential elections, and this project has no elections table.
- No churn classifier or forecast was built. No language model was trained or used.
- Published at github.com/jwavalosq/sql-china on Nov 27, 2026. Nothing was posted anywhere else, and nothing was signed into anywhere.
