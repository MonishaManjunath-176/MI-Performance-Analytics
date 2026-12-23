# Mumbai Indians – IPL Performance Analytics

## Project Overview

This project presents an end-to-end cricket analytics study of **Mumbai Indians (MI)** using historical IPL match and ball-by-ball data.

The objective is to analyse Mumbai Indians' historical performance, evaluate player contributions, identify match strategies, and compare the franchise's performance against other IPL teams.

The project uses **Python, MySQL, and Microsoft Power BI** to transform raw cricket data into meaningful statistical insights and interactive visualisations.

## Tech Stack

- **Python:** Data cleaning, preprocessing, statistical analysis and feature engineering.
- **Pandas & NumPy:** Data manipulation and analysis.
- **MySQL:** Data storage, transformation and analytical SQL queries.
- **Power BI:** Interactive dashboards and data visualisation.

## Dataset

- Source: Kaggle IPL dataset.
- Coverage: 2008–2024.
- Matches: 1,095
- Deliveries: 260,920
- Data includes match details, teams, venues, player information, innings, runs, extras and dismissals.

## Key Findings – Mumbai Indians

Based on the historical dataset:

| Metric | Result |
|---|---:|
| Matches Played | 261 |
| Matches Won | 144 |
| Matches Lost | 117 |
| Overall Win Percentage | 55.17% |

Additional analysis covers:
- Batting first vs chasing performance.
- Toss outcomes and match results.
- Head-to-head records against IPL franchises.
- Venue-wise and season-wise performance.
- Individual batting and bowling contributions.
- Runs scored and wickets taken across match phases.

## Power BI Dashboard

The interactive dashboard consists of four pages:

### 1. Mumbai Indians Performance Overview
An overview of the franchise's historical performance, including matches played, wins, losses and win percentage.

### 2. MI Player Contributions & Legacy
Analysis of player batting and bowling contributions, including runs, strike rates, wickets and bowling performance.

### 3. MI Match & Strategy Analysis
Explores batting-first and chasing outcomes, toss performance, season-wise results, venue performance and match-phase analysis.

### 4. MI vs IPL Competition
Examines head-to-head wins, win percentages against individual franchises and season-wise comparisons against major IPL teams.

## Repository Structure

```text
MI-Performance-Analytics/
│
├── notebooks/
│   └── MI_Performance_Analysis.ipynb
│
├── sql/
│   └── MI_Performance_Analysis.sql
│
├── data/
│   └── Processed CSV files
│
├── dashboard/
│   └── MI_Performance_Dashboard.pbix
│
└── README.md
```

*Note: Folder and file names may vary depending on the final repository organisation.*

## Project Workflow

1. Imported and explored historical IPL datasets.
2. Cleaned and standardised team names and match information.
3. Filtered Mumbai Indians matches and prepared player-level datasets.
4. Stored and analysed the data using MySQL.
5. Developed SQL queries and analytical views.
6. Built an interactive Power BI dashboard to communicate key findings.

## Project Objective

This project demonstrates the application of data analytics techniques to cricket performance analysis, with a focus on extracting actionable insights from historical IPL data.

---

**Tools:** Python | Pandas | NumPy | MySQL | Power BI

**Project:** Mumbai Indians – IPL Performance Analytics
