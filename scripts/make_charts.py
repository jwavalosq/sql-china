"""Build 8 charts from results/ CSVs, saving copies to charts/ and docs/charts/.

Run from the project root, after scripts/export_results.py:
    python3 scripts/make_charts.py

Only matplotlib is used. Titles are plain words, no em-dash anywhere.
"""

import csv
import os

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
RESULTS = os.path.join(ROOT, "results")
CHARTS = os.path.join(ROOT, "charts")
DOC_CHARTS = os.path.join(ROOT, "docs", "charts")


def read_csv(name):
    with open(os.path.join(RESULTS, name), newline="", encoding="utf-8") as f:
        return list(csv.DictReader(f))


def save(fig, name):
    fig.tight_layout()
    fig.savefig(os.path.join(CHARTS, name), dpi=150)
    fig.savefig(os.path.join(DOC_CHARTS, name), dpi=150)
    plt.close(fig)
    print(name)


def barh_chart(rows, label_key, value_key, title, xlabel, filename):
    rows = list(rows)
    fig, ax = plt.subplots(figsize=(10, 6))
    ax.barh([str(r[label_key]) for r in rows][::-1],
            [float(r[value_key]) for r in rows][::-1])
    ax.set_title(title)
    ax.set_xlabel(xlabel)
    ax.grid(axis="x", alpha=0.3)
    save(fig, filename)


def bar_chart(rows, label_key, value_key, title, ylabel, filename, rotate=45):
    fig, ax = plt.subplots(figsize=(10, 6))
    ax.bar([str(r[label_key]) for r in rows],
           [float(r[value_key]) for r in rows])
    ax.set_title(title)
    ax.set_ylabel(ylabel)
    ax.tick_params(axis="x", rotation=rotate)
    ax.grid(axis="y", alpha=0.3)
    save(fig, filename)


def line_chart(rows, label_key, value_key, title, ylabel, filename):
    fig, ax = plt.subplots(figsize=(12, 6))
    vals = [(r[label_key], r[value_key]) for r in rows if r[value_key] not in ("", None)]
    fig2, ax2 = plt.subplots(figsize=(12, 6))
    ax2.plot([str(v[0]) for v in vals], [float(v[1]) for v in vals], marker="o", markersize=3)
    ax2.set_title(title)
    ax2.set_ylabel(ylabel)
    ax2.tick_params(axis="x", rotation=45)
    ax2.grid(alpha=0.3)
    save(fig2, filename)
    plt.close(fig)


def main():
    os.makedirs(CHARTS, exist_ok=True)
    os.makedirs(DOC_CHARTS, exist_ok=True)

    gdp = read_csv("gdp_per_capita_by_year.csv")
    line_chart(gdp, "year", "gdp_pc_usd",
               "GDP per person, 1960 to 2025 (USD)",
               "USD per person", "01_gdp_per_capita.png")

    growth = read_csv("gdp_growth_by_decade.csv")
    bar_chart(growth, "decade", "avg_growth_pct",
              "Average GDP growth by decade (percent)",
              "Percent per year", "02_growth_by_decade.png", rotate=0)

    prov = read_csv("provinces_top10.csv")
    barh_chart(prov, "province", "gdp_2024_m_cny",
               "Top 10 provinces by 2024 GDP (million CNY)",
               "Million CNY", "03_top_provinces.png")

    regions = read_csv("provinces_by_region.csv")
    bar_chart(regions, "region", "total_gdp_2024_m_cny",
              "Total 2024 GDP by region (million CNY)",
              "Million CNY", "04_gdp_by_region.png", rotate=30)

    status = read_csv("plan_14th_status.csv")
    bar_chart(status, "status", "targets",
              "14th plan scorecard: 17 met, 2 missed, 1 not yet reported",
              "Targets", "05_plan_scorecard.png", rotate=0)

    poverty = read_csv("poverty_by_year.csv")
    line_chart(poverty, "year", "poverty_215_pct",
               "Extreme poverty at 2.15 dollars a day, 1981 to 2022 (percent)",
               "Percent", "06_poverty.png")

    births = read_csv("births_by_year.csv")
    bar_chart(births, "year", "births_million",
              "Births per year, 2016 to 2025 (millions)",
              "Millions", "07_births.png", rotate=45)

    life = read_csv("life_expectancy_by_year.csv")
    line_chart(life, "year", "life_expectancy",
               "Life expectancy, 1960 to 2024 (years)",
               "Years", "08_life_expectancy.png")


if __name__ == "__main__":
    main()
