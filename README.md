# Mumbai Indians – IPL Performance Analytics

An end-to-end cricket analytics project focused on analysing the historical performance of Mumbai Indians (MI) in the Indian Premier League using Python, MySQL, and Microsoft Power BI.

## Project Overview

This project explores Mumbai Indians' historical IPL performance through match-level and ball-by-ball data analysis.

The objective is to evaluate team performance, examine player contributions, identify match strategies, analyse head-to-head records, and compare Mumbai Indians against other IPL franchises.

The project follows an end-to-end data analytics workflow, covering data inspection, preprocessing, SQL-based analysis, and interactive dashboard development.

## Technology Stack

| Technology | Purpose |
|---|---|
| Python | Data inspection, cleaning and analysis |
| Pandas | Data manipulation and preprocessing |
| NumPy | Numerical operations |
| MySQL | Data storage, transformation and SQL analysis |
| Power BI | Interactive dashboards and visualisation |

## Dataset

- **Source:** Kaggle IPL historical dataset
- **Coverage:** 2008–2024
- **Total Matches:** 1,095
- **Total Deliveries:** 260,920

The dataset contains match information, participating teams, venues, player details, innings, runs, extras, and dismissal records.

The analysis uses historical data available through the 2024 IPL season.

## Key Findings – Mumbai Indians

Based on the historical match dataset:

| Performance Metric | Result |
|---|---:|
| Matches Played | 261 |
| Matches Won | 144 |
| Matches Lost | 117 |
| Overall Win Percentage | 55.17% |

### Areas of Analysis

- Overall team performance and season-wise trends.
- Batting-first versus chasing performance.
- Toss impact on match outcomes.
- Opponent-wise head-to-head records.
- Venue-wise team performance.
- Individual batting and bowling contributions.
- Player runs, strike rates, wickets and bowling economy.
- Runs scored and wickets taken across different match phases.
- Comparison with other IPL franchises.

## Power BI Dashboard

The interactive Power BI dashboard contains four analytical pages.

### 1. Mumbai Indians Performance Overview
Provides an overview of the franchise's historical performance through key performance indicators and team-level statistics.

### 2. MI Player Contributions & Legacy
Examines individual player contributions through batting and bowling statistics, including runs, strike rates, wickets and bowling performance.

### 3. MI Match & Strategy Analysis
Explores batting-first and chasing outcomes, toss impact, season-wise performance, venue analysis and match-phase statistics.

### 4. MI vs IPL Competition
Analyses Mumbai Indians' head-to-head records and win percentages against other IPL franchises, along with season-wise comparisons against major teams.

## Project Workflow

1. Imported and inspected historical IPL match and ball-by-ball datasets.
2. Cleaned and standardised team names and match information.
3. Filtered Mumbai Indians matches and prepared analytical datasets.
4. Stored and transformed data using MySQL.
5. Developed SQL queries for team, player, opponent and match analysis.
6. Generated processed datasets for further analysis and visualisation.
7. Developed a four-page interactive Power BI dashboard.

## Repository Contents

| File | Description |
|---|---|
| `01_dataset_inspection_mi.ipynb` | Python notebook for dataset inspection and analysis |
| `MI_Performance_Analysis.sql` | MySQL queries and analytical operations |
| `MI_Performance_Analytics.pbix` | Interactive Power BI dashboard |
| `MI_Performance_Analytics_Dashboards.pdf` | PDF export of the four dashboard pages |
| `batting_first_vs_chasing.csv` | Batting-first and chasing analysis |
| `opponent_wise_performance.csv` | Opponent-wise performance analysis |
| `toss_impact_analysis.csv` | Toss impact analysis |
| `venue_wise_performance.csv` | Venue-wise performance analysis |

## Project Objective

This project demonstrates the application of data analytics techniques to professional cricket performance analysis. It aims to transform historical IPL data into meaningful statistical insights that can support team evaluation, player assessment and match strategy analysis.

---

**Tools & Technologies:** Python | Pandas | NumPy | MySQL | Power BI

**Project:** Mumbai Indians – IPL Performance Analytics
