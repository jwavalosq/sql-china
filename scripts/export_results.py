"""Run the key queries and write their outputs to results/ as CSVs.

Run from the project root, after scripts/load_database.py:
    python3 scripts/export_results.py

The CSVs feed the charts in scripts/make_charts.py and let a reader
check every headline number without running SQL by hand.
"""

import csv
import os
import sqlite3

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
DB_PATH = os.path.join(ROOT, "china.db")
RESULTS = os.path.join(ROOT, "results")

QUERIES = {
    "gdp_per_capita_by_year.csv": """
        SELECT year, ROUND(gdp_per_capita_usd, 2) AS gdp_pc_usd,
               ROUND(gdp_usd / 1000000000, 2) AS gdp_bn_usd,
               ROUND(gdp_growth_pct, 2) AS growth_pct,
               population
        FROM wb_longrun ORDER BY year ASC
    """,
    "gdp_growth_by_decade.csv": """
        SELECT (year / 10) * 10 AS decade, COUNT(*) AS years,
               ROUND(AVG(gdp_growth_pct), 2) AS avg_growth_pct,
               ROUND(AVG(gdp_per_capita_usd), 2) AS avg_gdp_pc_usd
        FROM wb_longrun WHERE gdp_growth_pct IS NOT NULL
        GROUP BY decade ORDER BY decade ASC
    """,
    "poverty_by_year.csv": """
        SELECT year, poverty_215_pct, ROUND(urban_pct, 2) AS urban_pct,
               ROUND(life_expectancy, 2) AS life_expectancy
        FROM wb_longrun WHERE poverty_215_pct IS NOT NULL
        ORDER BY year ASC
    """,
    "provinces_top10.csv": """
        SELECT province, region, gdp_2024_m_cny,
               share_of_national_2024_pct,
               gdp_per_capita_2024_approx_cny
        FROM provinces ORDER BY gdp_2024_m_cny DESC LIMIT 10
    """,
    "provinces_by_region.csv": """
        SELECT region, COUNT(*) AS provinces,
               ROUND(SUM(gdp_2024_m_cny), 2) AS total_gdp_2024_m_cny
        FROM provinces GROUP BY region
        ORDER BY total_gdp_2024_m_cny DESC
    """,
    "plan_14th_status.csv": """
        SELECT status, COUNT(*) AS targets
        FROM plan_14th GROUP BY status ORDER BY targets DESC
    """,
    "plan_14th_missed.csv": """
        SELECT indicator, target, actual, source
        FROM plan_14th WHERE status = 'missed' ORDER BY indicator ASC
    """,
    "provincial_gdp_per_capita_bands.csv": """
        SELECT
            CASE
                WHEN gdp_per_capita_2024_approx_cny >= 125000 THEN 'High: 125,000 CNY or more'
                WHEN gdp_per_capita_2024_approx_cny >= 75000 THEN 'Middle: 75,000 to 124,999 CNY'
                ELSE 'Low: under 75,000 CNY'
            END AS pc_band,
            COUNT(*) AS provinces,
            ROUND(AVG(gdp_per_capita_2024_approx_cny), 0) AS avg_pc_cny
        FROM provinces GROUP BY pc_band ORDER BY avg_pc_cny DESC
    """,
    "births_by_year.csv": """
        SELECT year, births_million FROM births ORDER BY year ASC
    """,
    "ethnic_2020.csv": """
        SELECT group_name, population, share_pct
        FROM ethnic_2020 ORDER BY share_pct DESC
    """,
    "life_expectancy_by_year.csv": """
        SELECT year, life_expectancy, fertility,
               ROUND(urban_pct, 2) AS urban_pct
        FROM wb_longrun WHERE life_expectancy IS NOT NULL
        ORDER BY year ASC
    """,
}


def main():
    os.makedirs(RESULTS, exist_ok=True)
    con = sqlite3.connect(DB_PATH)
    for fname, sql in QUERIES.items():
        cur = con.execute(sql)
        cols = [d[0] for d in cur.description]
        rows = cur.fetchall()
        path = os.path.join(RESULTS, fname)
        with open(path, "w", newline="", encoding="utf-8") as f:
            w = csv.writer(f)
            w.writerow(cols)
            w.writerows(rows)
        print(fname, len(rows), "rows")
    con.close()


if __name__ == "__main__":
    main()
