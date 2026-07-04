-- ============================================================================
-- ADVANCED SQL CHALLENGES: GAPS & ISLANDS PATTERNS
-- Target Practice: Time-Series Boundary Analysis & Sessionization
-- Schema Context: Job Postings Dataset (jan_2023, feb_2023, mar_2023)
-- ============================================================================

/*
==============================================================================
CHALLENGE 1: THE CONSISTENT RECRUITER (PATTERN 1 - BASIC)
==============================================================================
PROBLEM STATEMENT:
A tech company is aggressively hiring and posting at least one job description 
every single day. Write a query using your jan_2023 table to find all companies 
(company_id) that had a consecutive job-posting streak lasting 4 or more 
calendar days in January.

EXPECTED OUTPUT:
1. company_id
2. streaks (Total continuous days in that unbroken streak >= 4)
*/

WITH result_1 AS (
	SELECT
		company_id,
		job_posted_date::DATE AS job_date,
		COUNT(*) AS jobs_posted,
		ROW_NUMBER() OVER (PARTITION BY company_id ORDER BY job_posted_date::DATE) AS row_num
	FROM 
		jan_2023
	GROUP BY
		company_id, job_posted_date::DATE
),
result_2 AS (
	SELECT
		company_id,
		job_date,
		row_num,
		job_date - row_num::INT AS island
	FROM result_1
)
SELECT
	company_id,
	COUNT(*) AS streaks
FROM result_2
GROUP BY company_id, island
HAVING COUNT(*) >= 4
ORDER BY streaks DESC; 






/*
==============================================================================
CHALLENGE 2: THE REIGNING CHAMPION OF Q1 CONSECUTIVE STREAKS (PATTERN 1)
==============================================================================
PROBLEM STATEMENT:
Find the single longest continuous day-over-day posting streak across the entire 
first quarter of 2023. You need to identify the exact company name, when their 
streak started, when it ended, and exactly how many continuous calendar days 
it lasted.

EXPECTED OUTPUT:
1. name             -> Company name from company_dim
2. start_of_the_streak
3. end_of_the_streak
4. streaks          -> The total continuous days of the single longest streak
*/

WITH all_jobs AS (
	SELECT *
	FROM jan_2023
	UNION ALL
	SELECT * 
	FROM feb_2023
	UNION ALL
	SELECT * 
	FROM mar_2023
),
result_1 AS (
	SELECT
		company_id,
		job_posted_date::DATE AS job_date,
		COUNT(*) AS jobs_posted,
		ROW_NUMBER() OVER (PARTITION BY company_id ORDER BY job_posted_date::DATE) AS row_num
	FROM all_jobs
	GROUP BY company_id, job_posted_date::DATE
),
result_2 AS (
	SELECT
		company_id,
		MIN(job_date) AS start_of_streak,
		MAX(job_date) AS end_of_streak,
		COUNT(*) AS streaks
	FROM result_1
	GROUP BY company_id, (job_date - row_num::INT)
)
SELECT
	cd.name,
	r2.start_of_streak,
	r2.end_of_streak,
	r2.streaks
FROM result_2 r2 JOIN company_dim cd ON cd.company_id = r2.company_id
ORDER BY r2.streaks DESC
LIMIT 1;






/*
==============================================================================
CHALLENGE 3: THE PERSISTENT SKILL DEMAND (PATTERN 1 - SKILL SEGMENTATION)
==============================================================================
PROBLEM STATEMENT:
Track which technical skills are trending consistently day-over-day. Find any 
skill name (`skills`) from `skills_dim` that appeared in a job posting for a 
consecutive streak of 5 or more calendar days in January 2023. If a skill has 
multiple qualifying streaks, return its maximum streak length.

EXPECTED OUTPUT:
1. skills           -> Skill name from skills_dim
2. max_mentions     -> Longest continuous day streak length (>= 5 days)
*/

WITH relevant_data AS (
	SELECT
		j.*,
		sjd.skill_id
	FROM
		jan_2023 j JOIN skills_job_dim sjd ON sjd.job_id = j.job_id
),
result_1 AS (
	SELECT
		skill_id,
		job_posted_date::DATE AS job_date,
		COUNT(*) AS skill_counts,
		ROW_NUMBER() OVER (PARTITION BY skill_id ORDER BY job_posted_date::DATE) AS row_num
	FROM relevant_data
	GROUP BY 
		skill_id, job_posted_date::DATE
),
result_2 AS (
	SELECT
		skill_id,
		COUNT(*) AS streak
	FROM
		result_1
	GROUP BY
		skill_id, (job_date - row_num::INT)
	HAVING 
		COUNT(*) >= 5
)
SELECT 
	sd.skills,
	MAX(r2.streak) AS max_mentions
FROM result_2 r2 JOIN skills_dim sd ON sd.skill_id = r2.skill_id
GROUP BY r2.skill_id, sd.skills
ORDER BY max_mentions DESC;






/*
==============================================================================
CHALLENGE 4: THE CONSECUTIVE DATA ANALYST STREAK (PATTERN 1 - FILTERED)
==============================================================================
PROBLEM STATEMENT:
Track user or organizational posting consistency. Write a query using the `Q1 tables` 
to find the continuous daily streaks a specific company interacts with the 
platform by posting 'Data Analyst' jobs without a single calendar day's gap[cite: 1].

EXPECTED OUTPUT:
1. company_id
2. max_streak (Total continuous days in that unbroken streak)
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
CHALLENGE 5: THE REMOTE HIRING ERA TRACKER (PATTERN 2)
==============================================================================
BUSINESS SCENARIO:
The Talent Acquisition team wants to analyze historical shifts in company hiring 
strategies across the first quarter of 2023. Specifically, they want to track 
continuous "Remote Eras"—unbroken periods where a company exclusively posted 
remote 'Data Analyst' positions[cite: 1]. 

If a company posts an 'On-Site' or 'Hybrid' job, their current remote streak 
is broken, and any future remote postings must be tracked as a completely new 
hiring era[cite: 1].

CONSTRAINTS & CONTEXT:
1. Data must be aggregated across Q1 2023 tables (`jan_2023`, `feb_2023`, `mar_2023`)[cite: 1].
2. Filter exclusively for `job_title_short = 'Data Analyst'`[cite: 1].
3. Classify `job_work_from_home IS TRUE` as 'remote' and all others as 'on-site'[cite: 1].
4. Isolate only the continuous 'remote' eras for the final output[cite: 1].

EXPECTED OUTPUT COLUMNS:
1. company_id       	 -> Unique identifier for the hiring firm[cite: 1].
2. start_of_the_streak   -> The start timestamp of that specific continuous remote era[cite: 1].
3. workplace_type    	 -> The strategy state being tracked (hardcoded to 'remote')[cite: 1].
4. streak           	 -> The total volume of remote jobs posted within that unbroken era[cite: 1].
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
CHALLENGE 6: THE TIMESTAMP BOUNDARY RUNNING SUM (PATTERN 3 - SESSIONIZATION)
==============================================================================
PROBLEM STATEMENT:
Track erratic behavioral data logs into distinct "work sessions" across the entire 
first quarter. Combine your quarterly tables (`jan_2023`, `feb_2023`, `mar_2023`) 
and isolate 'Data Analyst' roles[cite: 1]. 

A recruiter's session remains continuous as long as they post a job within 30 minutes 
of their previous post. If inactivity between postings exceeds 30 minutes, the 
current session breaks, and the next post initializes a brand-new session bucket[cite: 1].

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
