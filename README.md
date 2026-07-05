# Strava Fitness Data - EDA Project

## Project Overview
This project explores fitness tracking data (Strava/Fitbit-style) to uncover user activity, 
engagement, and health trends. Multiple datasets - daily activity, calories, intensities, 
steps, sleep, and weightclogs are merged and analyzed to answer key business questions 
around user behavior and app engagement.

**Author:** Saurabh Patil

## Problem Statement
We have multiple datasets tracking a user's activity on Strava. The goal is to merge these 
datasets into one and perform exploratory data analysis (EDA) to generate insights and 
solutions for business objectives.

## Business Objectives
1. Identify trends that attract more users to download the app.
2. Understand how to encourage users toward a subscription model.
3. Surface insights on user activity, sleep, and health patterns to improve engagement.

## Files in this Repository

| File | Description |
|------|-------------|
| `Saurabh_Strava_EDA.ipynb` | Python notebook performing full EDA data cleaning, merging, visualization, and insights using pandas, seaborn, matplotlib, and scikit-learn. |
| `strava_sql_analysis_mysql.sql` | SQL script(s) used for querying and analyzing the fitness dataset. |
| `Strava Dashboard.twb` | Tableau workbook containing the interactive dashboard (steps by day, calories vs. steps, activity segments, sleep distribution, BMI distribution, and logging consistency). |

## Key Analysis Areas
- Data cleaning: duplicate removal, missing value handling, dataset merging
- Step and calorie trends by day of week and hour of day
- Active vs. sedentary minute breakdown
- Sleep duration distribution
- BMI category distribution
- Manual vs. automatic weight log reporting
- User logging consistency over time

## Dashboard Preview
The Tableau workbook (`Strava Dashboard.twb`) produces a **Strava Fitness Data Usage & Engagement Dashboard**, 
covering:
- Avg Steps by Day of Week
- Steps vs Calories
- Activity Segments (Active / Low Active / Sedentary / Somewhat Active)
- Hourly Activity Pattern
- Sedentary vs Active Minutes
- Manual vs Auto Weight Logs
- Sleep Duration Distribution
- Logging Consistency
- BMI Distribution

## Tools & Technologies
- **Python**: pandas, numpy, matplotlib, seaborn, missingno, scikit-learn
- **SQL**: data querying and aggregation
- **Tableau**: interactive dashboard and visualization

## How to Use
1. Clone this repository.
2. Open `Saurabh_Strava_EDA.ipynb` in Jupyter Notebook or JupyterLab to view the full analysis.
3. Run the `strava_sql_analysis_mysql.sql` file against your database to reproduce the query-based insights.
4. Open the `Strava Dashboard.twb` file in Tableau Desktop to explore the interactive dashboard.
