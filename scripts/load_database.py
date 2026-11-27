"""Build china.db from the verified China project CSVs.

Run from the project root:
    python3 scripts/load_database.py

Source files, copied from the published Python project:
    ~/workspace/china-plan-vs-reality/data/processed/
    plan_14th_scorecard.csv, plan_history.csv, provinces.csv,
    plan_15th_targets.csv, wb_longrun.csv, births.csv,
    ethnic_2020.csv, religion_estimates.csv
    Copies live in data/processed/ inside this project, so the
    loader works without the Python project folder. If a local
    copy is missing, the loader copies it from the source folder.

Output:
    china.db (gitignored, rebuild it any time with this script)

Tables built:
    wb_longrun: 66 rows, one per year, 1960 to 2025. World Bank
        World Development Indicators, fetched by the Python
        project in Nov 2026. Columns are the WDI series listed
        in PROVENANCE.md. Empty cells stay NULL in SQLite.
    provinces: 31 rows, one per province level division.
        GDP in million CNY for 2024, 2025 preliminary, and 2000,
        2025 real growth, 2024 share of national GDP, mid-2022
        population and urban split, approximate 2024 GDP per
        person, and the 2000 to 2024 GDP multiple.
    plan_14th: 20 rows, one per 14th Five-Year Plan target.
        Status is met, missed, or not yet reported.
    plan_history: 14 rows, one per five-year plan, 1st to 14th.
    plan_15th: 14 rows, 15th plan targets and notes.
    ethnic_2020: 7 rows, 2020 census groups.
    religion_estimates: 18 rows, 3 sources times 6 groups.
        These are survey or administrative estimates, not
        census counts. The census does not ask about religion.
    births: 10 rows, births in millions, 2016 to 2025.

Honest notes, handled here and documented, not hidden:
    - The famine toll for the Great Leap Forward is NOT a
      column in any table. It is shown only as an attributed
      scholarly range of 15 million to 46 million in the
      README, the story site, and PROVENANCE.md. Never
      quote it as a settled single number.
    - China holds no competitive presidential elections.
      There is no elections table, and none is faked.
    - The 14th plan life expectancy row disagrees across
      sources: the UBP table says 79.0 years in 2024, the
      World Bank series says 78.0 years in 2024. Both
      figures are kept, in plan_14th and in wb_longrun.
    - Provincial GDP sums do not match the national total
      exactly: the 31 provinces sum to 133,760.58 billion
      CNY in 2024, and to 139,376.75 billion CNY in 2025
      preliminary, against the NBS national total of
      140,187.92 billion CNY in 2025. Use provincial
      shares from the source column, not from a recomputed
      sum, and do not present the provincial sum as the
      national total.
    - Ethnic shares sum to 100.02 percent because of
      rounding in the source. The population total is
      1,411,780,000, which matches the 2020 census.
    - Religion shares are not comparable across sources
      without reading the base: Pew is self-identified
      affiliation, CIA is among people claiming a belief,
      China Social Survey is 2010. Compare them only
      with that base stated.
    - No language model was trained or used here.
"""

import os
import shutil
import sqlite3

import pandas as pd

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
DATA_DIR = os.path.join(ROOT, "data", "processed")
SOURCE_DIR = os.path.expanduser(
    "~/workspace/china-plan-vs-reality/data/processed")
DB_PATH = os.path.join(ROOT, "china.db")

FILES = {
    "wb_longrun": "wb_longrun.csv",
    "provinces": "provinces.csv",
    "plan_14th": "plan_14th_scorecard.csv",
    "plan_history": "plan_history.csv",
    "plan_15th": "plan_15th_targets.csv",
    "ethnic_2020": "ethnic_2020.csv",
    "religion_estimates": "religion_estimates.csv",
    "births": "births.csv",
}


def ensure_data():
    os.makedirs(DATA_DIR, exist_ok=True)
    for name, fname in FILES.items():
        local = os.path.join(DATA_DIR, fname)
        if not os.path.exists(local):
            src = os.path.join(SOURCE_DIR, fname)
            print("Copying", fname, "from the China project folder")
            shutil.copyfile(src, local)


def main():
    ensure_data()
    if os.path.exists(DB_PATH):
        os.remove(DB_PATH)
    con = sqlite3.connect(DB_PATH)
    for table, fname in FILES.items():
        path = os.path.join(DATA_DIR, fname)
        df = pd.read_csv(path)
        if "group" in df.columns:
            df = df.rename(columns={"group": "group_name"})
        df.to_sql(table, con, index=False)
        n = con.execute(f"SELECT COUNT(*) FROM {table}").fetchone()[0]
        print(table, "=", n, "rows, columns:", list(df.columns))
    checks = {
        "wb years": "SELECT MIN(year), MAX(year) FROM wb_longrun",
        "gdp per capita 1978": "SELECT ROUND(gdp_per_capita_usd, 2) FROM wb_longrun WHERE year = 1978",
        "gdp per capita 2024": "SELECT ROUND(gdp_per_capita_usd, 2) FROM wb_longrun WHERE year = 2024",
        "plan 14th met": "SELECT COUNT(*) FROM plan_14th WHERE status = 'met'",
        "plan 14th missed": "SELECT COUNT(*) FROM plan_14th WHERE status = 'missed'",
        "plan 14th not yet reported": "SELECT COUNT(*) FROM plan_14th WHERE status = 'not yet reported'",
        "provinces total gdp 2024m": "SELECT ROUND(SUM(gdp_2024_m_cny), 2) FROM provinces",
    }
    for name, sql in checks.items():
        print(name, "=", con.execute(sql).fetchone())
    con.close()
    print("Wrote", DB_PATH)


if __name__ == "__main__":
    main()
