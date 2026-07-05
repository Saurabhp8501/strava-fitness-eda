
/*   STRAVA FITNESS DATA - SQL ANALYSIS  
   Author : Saurabh PAtil   */


CREATE DATABASE IF NOT EXISTS strava_db;
USE strava_db;

/* ------------------------------------------------------------
   0. SCHEMA
   ------------------------------------------------------------ */

DROP TABLE IF EXISTS daily_activity;
CREATE TABLE daily_activity (
    Id                          BIGINT,
    ActivityDate                DATE,
    TotalSteps                  INT,
    TotalDistance                DECIMAL(8,2),
    TrackerDistance               DECIMAL(8,2),
    LoggedActivitiesDistance      DECIMAL(8,2),
    VeryActiveDistance            DECIMAL(8,2),
    ModeratelyActiveDistance      DECIMAL(8,2),
    LightActiveDistance           DECIMAL(8,2),
    SedentaryActiveDistance       DECIMAL(8,2),
    VeryActiveMinutes            INT,
    FairlyActiveMinutes          INT,
    LightlyActiveMinutes         INT,
    SedentaryMinutes             INT,
    Calories                     INT
);

DROP TABLE IF EXISTS sleep_day;
CREATE TABLE sleep_day (
    Id                    BIGINT,
    SleepDay              DATETIME,
    TotalSleepRecords     INT,
    TotalMinutesAsleep    INT,
    TotalTimeInBed        INT
);

DROP TABLE IF EXISTS weight_log;
CREATE TABLE weight_log (
    Id               BIGINT,
    Date             DATETIME,
    WeightKg         DECIMAL(6,2),
    WeightPounds     DECIMAL(6,2),
    Fat              DECIMAL(6,2),
    BMI              DECIMAL(6,2),
    IsManualReport   VARCHAR(10),
    LogId            BIGINT
);

DROP TABLE IF EXISTS hourly_steps;
CREATE TABLE hourly_steps (
    Id            BIGINT,
    ActivityHour  DATETIME,
    StepTotal     INT
);

DROP TABLE IF EXISTS hourly_intensities;
CREATE TABLE hourly_intensities (
    Id                BIGINT,
    ActivityHour      DATETIME,
    TotalIntensity    INT,
    AverageIntensity  DECIMAL(6,2)
);

DROP TABLE IF EXISTS hourly_calories;
CREATE TABLE hourly_calories (
    Id            BIGINT,
    ActivityHour  DATETIME,
    Calories      INT
);


/*  1. DATA QUALITY CHECKS */

-- 1.1 Row counts & duplicate rows
SELECT 'daily_activity' AS tbl, COUNT(*) AS rows_count,
       COUNT(*) - COUNT(DISTINCT CONCAT(Id,'-',ActivityDate)) AS duplicate_rows
FROM daily_activity
UNION ALL
SELECT 'sleep_day', COUNT(*),
       COUNT(*) - COUNT(DISTINCT CONCAT(Id,'-',SleepDay))
FROM sleep_day
UNION ALL
SELECT 'weight_log', COUNT(*),
       COUNT(*) - COUNT(DISTINCT LogId)
FROM weight_log;

-- 1.2 Distinct users per table
SELECT 'daily_activity' AS tbl, COUNT(DISTINCT Id) AS unique_users FROM daily_activity
UNION ALL
SELECT 'sleep_day', COUNT(DISTINCT Id) FROM sleep_day
UNION ALL
SELECT 'weight_log', COUNT(DISTINCT Id) FROM weight_log;

-- 1.3 Date range covered
SELECT MIN(ActivityDate) AS start_date, MAX(ActivityDate) AS end_date,
       DATEDIFF(MAX(ActivityDate), MIN(ActivityDate)) + 1 AS days_covered
FROM daily_activity;


/*  2. OVERALL ACTIVITY & ENGAGEMENT */

-- 2.1 Average steps, distance and calories per user
SELECT Id,
       ROUND(AVG(TotalSteps), 0)    AS avg_steps,
       ROUND(AVG(TotalDistance), 2) AS avg_distance_km,
       ROUND(AVG(Calories), 0)      AS avg_calories,
       COUNT(*)                     AS days_logged
FROM daily_activity
GROUP BY Id
ORDER BY avg_steps DESC;

-- 2.2 Segment users by CDC activity-level thresholds
SELECT
    CASE
        WHEN avg_steps < 5000                       THEN 'Sedentary (<5k)'
        WHEN avg_steps BETWEEN 5000 AND 7499         THEN 'Low Active (5k-7.5k)'
        WHEN avg_steps BETWEEN 7500 AND 9999         THEN 'Somewhat Active (7.5k-10k)'
        ELSE 'Active (10k+)'
    END AS activity_segment,
    COUNT(*) AS num_users,
    ROUND(100.0 * COUNT(*) / (SELECT COUNT(DISTINCT Id) FROM daily_activity), 1) AS pct_of_users
FROM (
    SELECT Id, AVG(TotalSteps) AS avg_steps
    FROM daily_activity
    GROUP BY Id
) t
GROUP BY activity_segment
ORDER BY num_users DESC;

-- 2.3 Steps & calories by day of week
SELECT
    DAYNAME(ActivityDate) AS day_of_week,
    ROUND(AVG(TotalSteps), 0)       AS avg_steps,
    ROUND(AVG(Calories), 0)         AS avg_calories,
    ROUND(AVG(SedentaryMinutes), 0) AS avg_sedentary_minutes
FROM daily_activity
GROUP BY DAYNAME(ActivityDate), DAYOFWEEK(ActivityDate)
ORDER BY DAYOFWEEK(ActivityDate);

-- 2.4 Most active hour of day
SELECT HOUR(h.ActivityHour) AS hour_of_day,
       ROUND(AVG(h.StepTotal), 0) AS avg_steps,
       ROUND(AVG(c.Calories), 0)  AS avg_calories
FROM hourly_steps h
JOIN hourly_calories c
  ON h.Id = c.Id AND h.ActivityHour = c.ActivityHour
GROUP BY hour_of_day
ORDER BY avg_steps DESC;

-- 2.5 Sedentary-minutes share of the day
SELECT Id,
       ROUND(AVG(SedentaryMinutes) / 14.4, 1) AS avg_pct_day_sedentary
FROM daily_activity
GROUP BY Id
ORDER BY avg_pct_day_sedentary DESC;


/* 3. SLEEP ANALYSIS */

-- 3.1 Average sleep duration & sleep efficiency
SELECT ROUND(AVG(TotalMinutesAsleep) / 60.0, 2) AS avg_hours_asleep,
       ROUND(AVG(TotalTimeInBed) / 60.0, 2)     AS avg_hours_in_bed,
       ROUND(AVG(TotalMinutesAsleep) * 100.0 / AVG(TotalTimeInBed), 1) AS sleep_efficiency_pct
FROM sleep_day;

-- 3.2 % of logged nights meeting the 7-9 hour recommendation
SELECT
    SUM(CASE WHEN TotalMinutesAsleep BETWEEN 420 AND 540 THEN 1 ELSE 0 END) AS nights_meeting_recommendation,
    COUNT(*) AS total_nights_logged,
    ROUND(100.0 * SUM(CASE WHEN TotalMinutesAsleep BETWEEN 420 AND 540 THEN 1 ELSE 0 END) / COUNT(*), 1) AS pct
FROM sleep_day;

-- 3.3 Users who log sleep vs users who log activity
SELECT
    (SELECT COUNT(DISTINCT Id) FROM daily_activity) AS users_logging_activity,
    (SELECT COUNT(DISTINCT Id) FROM sleep_day) AS users_logging_sleep,
    ROUND(100.0 * (SELECT COUNT(DISTINCT Id) FROM sleep_day) /
          (SELECT COUNT(DISTINCT Id) FROM daily_activity), 1) AS pct_activity_users_who_also_log_sleep;

-- 3.4 Relationship between activity level and sleep
SELECT
    CASE
        WHEN a.TotalSteps < 5000  THEN 'Sedentary (<5k steps)'
        WHEN a.TotalSteps < 10000 THEN 'Moderately Active (5k-10k)'
        ELSE 'Active (10k+ steps)'
    END AS activity_level,
    ROUND(AVG(s.TotalMinutesAsleep) / 60.0, 2) AS avg_hours_asleep,
    COUNT(*) AS matched_days
FROM daily_activity a
JOIN sleep_day s
  ON a.Id = s.Id AND DATE(a.ActivityDate) = DATE(s.SleepDay)
GROUP BY activity_level
ORDER BY avg_hours_asleep DESC;


/*  4. WEIGHT / SUBSCRIPTION-POTENTIAL SEGMENT */

-- 4.1 Manual vs auto-synced weight logs
SELECT IsManualReport,
       COUNT(*) AS num_logs,
       COUNT(DISTINCT Id) AS num_users,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM weight_log), 1) AS pct_of_logs
FROM weight_log
GROUP BY IsManualReport;

-- 4.2 % of total user base that logs weight at all
SELECT
    (SELECT COUNT(DISTINCT Id) FROM weight_log) AS users_logging_weight,
    (SELECT COUNT(DISTINCT Id) FROM daily_activity) AS total_users,
    ROUND(100.0 * (SELECT COUNT(DISTINCT Id) FROM weight_log) /
          (SELECT COUNT(DISTINCT Id) FROM daily_activity), 1) AS pct_weight_adoption;

-- 4.3 BMI distribution among users who log weight
SELECT
    CASE
        WHEN BMI < 18.5 THEN 'Underweight'
        WHEN BMI < 25   THEN 'Normal'
        WHEN BMI < 30   THEN 'Overweight'
        ELSE 'Obese'
    END AS bmi_category,
    COUNT(DISTINCT Id) AS num_users
FROM weight_log
GROUP BY bmi_category
ORDER BY num_users DESC;


/*  5. RETENTION / CHURN-RISK SIGNAL */

-- 5.1 Logging consistency per user (lowest first = highest churn risk)
SELECT Id,
       COUNT(*) AS days_logged,
       (SELECT DATEDIFF(MAX(ActivityDate), MIN(ActivityDate)) + 1 FROM daily_activity) AS days_in_study,
       ROUND(100.0 * COUNT(*) /
             (SELECT DATEDIFF(MAX(ActivityDate), MIN(ActivityDate)) + 1 FROM daily_activity), 1) AS pct_days_logged
FROM daily_activity
GROUP BY Id
ORDER BY pct_days_logged ASC;

-- 5.2 Zero-step days
SELECT COUNT(*) AS zero_step_days,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM daily_activity), 1) AS pct_of_all_logged_days
FROM daily_activity
WHERE TotalSteps = 0;


/*  6. STEPS vs CALORIES SUMMARY */

-- 6.1 Avg calories burned by step-count bucket
SELECT
    CASE
        WHEN TotalSteps < 2500   THEN '0-2.5k'
        WHEN TotalSteps < 5000   THEN '2.5k-5k'
        WHEN TotalSteps < 7500   THEN '5k-7.5k'
        WHEN TotalSteps < 10000  THEN '7.5k-10k'
        WHEN TotalSteps < 12500  THEN '10k-12.5k'
        ELSE '12.5k+'
    END AS step_bucket,
    COUNT(*) AS num_days,
    ROUND(AVG(Calories), 0) AS avg_calories_burned
FROM daily_activity
GROUP BY step_bucket
ORDER BY MIN(TotalSteps);

/* END OF SCRIPT */
