-- ============================================================================
-- ADVANCED SQL CHALLENGES: GAPS & ISLANDS PATTERNS
-- Target Practice: Time-Series Boundary Analysis & Sessionization
-- Schema Context: Job Postings Dataset (jan_2023, feb_2023, mar_2023)
-- ============================================================================

/*
==============================================================================
CHALLENGE 1: THE CONSECUTIVE DATE STREAK (PATTERN 1)
==============================================================================
PROBLEM STATEMENT:
Track user or organizational posting consistency. Write a query using the `Q1 tables` 
to find the continuous daily streaks a specific company interacts with the 
platform by posting 'Data Analyst' jobs without a single calendar day's gap.

EXPECTED OUTPUT:
1. company_id
2. streak_length (Total continuous days in that unbroken streak)
*/

WITH all_jobs AS (
	SELECT * FROM jan_2023 WHERE job_title_short = 'Data Analyst'
	UNION ALL
	SELECT * FROM feb_2023 WHERE job_title_short = 'Data Analyst'
	UNION ALL
	SELECT * FROM mar_2023 WHERE job_title_short = 'Data Analyst'
),
result_1 AS (
	SELECT
		company_id,
		job_posted_date,
		COUNT(*) AS jobs_posted
	FROM all_jobs
	GROUP BY company_id, job_posted_date
),
result_2 AS (
	SELECT
		company_id,
		job_posted_date,
		jobs_posted,
		ROW_NUMBER() OVER (PARTITION BY company_id ORDER BY job_posted_date) AS row_num
	FROM result_1
),
streak_count AS (
	SELECT
		company_id,
		COUNT(*) AS longest_streak
	FROM result_2
	GROUP BY company_id, (job_posted_date::DATE - row_num::INT)
)
SELECT
	company_id,
	MAX(longest_streak) AS max_streak
FROM streak_count
GROUP BY company_id
ORDER BY max_streak DESC;






/*
==============================================================================
CHALLENGE 2: THE REMOTE HIRING ERA TRACKER (PATTERN 2)
==============================================================================
BUSINESS SCENARIO:
The Talent Acquisition team wants to analyze historical shifts in company hiring 
strategies across the first quarter of 2023. Specifically, they want to track 
continuous "Remote Eras"—unbroken periods where a company exclusively posted 
remote 'Data Analyst' positions. 

If a company posts an 'On-Site' or 'Hybrid' job, their current remote streak 
is broken, and any future remote postings must be tracked as a completely new 
hiring era.

CONSTRAINTS & CONTEXT:
1. Data must be aggregated across Q1 2023 tables (`jan_2023`, `feb_2023`, `mar_2023`).
2. Filter exclusively for `job_title_short = 'Data Analyst'`.
3. Classify `job_work_from_home IS TRUE` as 'remote' and all others as 'on-site'.
4. Isolate only the continuous 'remote' eras for the final output.

EXPECTED OUTPUT COLUMNS:
1. company_id       	 -> Unique identifier for the hiring firm.
2. start_of_the_streak   -> The start timestamp of that specific continuous remote era.
3. workplace_type    	 -> The strategy state being tracked (hardcoded to 'remote').
4. streak           	 -> The total volume of remote jobs posted within that unbroken era.
*/

WITH all_jobs AS (
	SELECT *
	FROM jan_2023 WHERE job_title_short = 'Data Analyst'
	UNION ALL
	SELECT * 
	FROM feb_2023 WHERE job_title_short = 'Data Analyst'
	UNION ALL
	SELECT *
	FROM mar_2023 WHERE job_title_short = 'Data Analyst'
),
result_1 AS (
	SELECT 
		company_id,
		job_posted_date,
		CASE
			WHEN job_work_from_home IS TRUE THEN 'remote'
			ELSE 'on-site'
		END AS workplace_type,
		ROW_NUMBER() OVER(PARTITION BY company_id ORDER BY job_posted_date) AS global_num
	FROM all_jobs
),
result_2 AS (
	SELECT
		company_id,
		job_posted_date,
		workplace_type,
		global_num,
		ROW_NUMBER() OVER(PARTITION BY company_id, workplace_type ORDER BY job_posted_date) AS local_num
	FROM result_1
),
islands AS (
	SELECT
		company_id,
		job_posted_date,
		workplace_type,
		(global_num::INT - local_num::INT) AS islands_ 
	FROM result_2
)
SELECT 
	company_id,
	MIN(job_posted_date) AS start_of_the_streak,
	workplace_type,
	COUNT(*) AS streak
FROM islands
WHERE workplace_type = 'remote'
GROUP BY company_id, workplace_type, islands_;






/*
==============================================================================
CHALLENGE 3: THE TIMESTAMP BOUNDARY RUNNING SUM (PATTERN 3 - SESSIONIZATION)
==============================================================================
PROBLEM STATEMENT:
Track erratic behavioral data logs into distinct "work sessions" across the entire 
first quarter. Combine your quarterly tables (`jan_2023`, `feb_2023`, `mar_2023`) 
and isolate 'Data Analyst' roles. 

A recruiter's session remains continuous as long as they post a job within 30 minutes 
of their previous post. If inactivity between postings exceeds 30 minutes, the 
current session breaks, and the next post initializes a brand-new session bucket.

EXPECTED OUTPUT:
1. company_id
2. total_sessions (The total count of distinct hiring sessions they had across Q1)
*/

WITH all_jobs AS (
	SELECT *
	FROM jan_2023 WHERE job_title_short = 'Data Analyst'
	UNION ALL
	SELECT * 
	FROM feb_2023 WHERE job_title_short = 'Data Analyst'
	UNION ALL
	SELECT *
	FROM mar_2023 WHERE job_title_short = 'Data Analyst'
),
added_prev AS (
	SELECT
		company_id,
		job_posted_date,
		LAG(job_posted_date) OVER (PARTITION BY company_id ORDER BY job_posted_date) AS previous_date
	FROM all_jobs
),
result_1 AS (
	SELECT
		company_id,
		job_posted_date,
		previous_date,
		CASE
			WHEN previous_date IS NULL OR (job_posted_date - previous_date) > INTERVAL '30 minutes' THEN '1'
			ELSE '0'
		END AS session_status
	FROM added_prev
),
result_2 AS (
	SELECT 
		company_id,
		SUM(session_status::INT) OVER (PARTITION BY company_id ORDER BY job_posted_date) AS session_id
	FROM result_1
)
SELECT 
	company_id,
	COUNT(DISTINCT session_id) AS total_sessions
FROM result_2
GROUP BY company_id;