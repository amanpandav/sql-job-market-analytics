-- ============================================================
-- UNION / INTERSECT / EXCEPT PRACTICE QUESTIONS & ANSWERS
-- ============================================================


-- ============================================================
-- BASIC UNION QUESTIONS
-- ============================================================

-- Q1. Combine all job postings from jan, feb, mar using UNION ALL
SELECT *
FROM jan_2023
UNION ALL
SELECT *
FROM feb_2023
UNION ALL
SELECT *
FROM mar_2023;

-- Q2. Get all unique job titles from jan_2023 and feb_2023
SELECT job_title
FROM jan_2023
UNION
SELECT job_title
FROM feb_2023;

-- Q3. Get all unique job_location values across all 3 months
SELECT job_location
FROM jan_2023
UNION
SELECT job_location
FROM feb_2023
UNION
SELECT job_location
FROM mar_2023;

-- Q4. Count total job postings from all 3 months as a single number
SELECT COUNT(*) AS total_jobs
FROM(
	SELECT *
	FROM jan_2023
	UNION ALL
	SELECT *
	FROM feb_2023
	UNION ALL
	SELECT *
	FROM mar_2023
);

-- Q5. Combine all 3 months with a month label column
SELECT *,
	CASE
		WHEN EXTRACT(MONTH FROM job_posted_date) = 1 THEN 'January'
		WHEN EXTRACT(MONTH FROM job_posted_date) = 2 THEN 'February'
		WHEN EXTRACT(MONTH FROM job_posted_date) = 3 THEN 'March'
	END AS month_
FROM(
	SELECT *
	FROM jan_2023
	UNION ALL
	SELECT *
	FROM feb_2023
	UNION ALL
	SELECT *
	FROM mar_2023
);

-- Q6. Get all unique companies that posted jobs in any of the 3 months
SELECT 
	DISTINCT cd.name
FROM(
	SELECT *
	FROM jan_2023
	UNION ALL
	SELECT *
	FROM feb_2023
	UNION ALL
	SELECT *
	FROM mar_2023
) AS all_jobs JOIN company_dim cd ON cd.company_id = all_jobs.company_id;

-- Q7. Find all remote jobs across all 3 months combined
SELECT *
FROM(
	SELECT *
	FROM jan_2023
	UNION ALL
	SELECT *
	FROM feb_2023
	UNION ALL
	SELECT *
	FROM mar_2023
) all_jobs
WHERE all_jobs.job_work_from_home IS true;

-- Q8. Find job titles that appear in both jan_2023 and feb_2023
SELECT job_title FROM jan_2023
INTERSECT
SELECT job_title FROM feb_2023;

-- Q9. Average salary of the combined dataset across all 3 months
SELECT AVG(all_jobs.salary_year_avg) AS avg_total
FROM(
	SELECT *
	FROM jan_2023
	UNION ALL
	SELECT *
	FROM feb_2023
	UNION ALL
	SELECT *
	FROM mar_2023
) all_jobs;

-- Q10. Which month had the most job postings?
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
jobs_per_month AS (
	SELECT
		CASE
			WHEN EXTRACT(MONTH FROM job_posted_date) = 1 THEN 'January'
			WHEN EXTRACT(MONTH FROM job_posted_date) = 2 THEN 'February'
			ELSE 'March'
		END AS month_,
		job_title_short,
		COUNT(*) AS no_of_jobs
	FROM
		all_jobs
	GROUP BY
		job_title_short, month_
	ORDER BY
		no_of_jobs DESC NULLS LAST
)
SELECT 
	month_,
	job_title_short,
	no_of_jobs
FROM
	jobs_per_month
WHERE
	no_of_jobs IN (
		SELECT MAX(no_of_jobs)
		FROM jobs_per_month
		GROUP BY month_
	)
ORDER BY no_of_jobs DESC
LIMIT 1;


-- ============================================================
-- INTERSECT & EXCEPT QUESTIONS
-- ============================================================

-- Q1. Find job titles that appear in all 3 months
SELECT job_title FROM jan_2023
INTERSECT
SELECT job_title FROM feb_2023
INTERSECT
SELECT job_title FROM mar_2023;

-- Q2. Find company_ids that posted in feb_2023 but not in jan_2023
SELECT company_id
FROM feb_2023
EXCEPT
SELECT company_id
FROM jan_2023;

-- Q3. Find job titles in jan and mar but not in feb
SELECT job_title_short
FROM jan_2023
INTERSECT
SELECT job_title_short
FROM mar_2023
EXCEPT
SELECT job_title_short
FROM feb_2023;

-- Q4. Find job locations in feb but not in any other month
SELECT job_location
FROM feb_2023
EXCEPT
(
	SELECT job_location
	FROM jan_2023
	UNION ALL
	SELECT job_location
	FROM mar_2023
);

-- Q5. Find company_ids that posted in jan and feb but not in mar
(SELECT company_id
FROM jan_2023
INTERSECT
SELECT company_id
FROM feb_2023)
EXCEPT
SELECT company_id
FROM mar_2023;


-- ============================================================
-- HARD UNION QUESTIONS (BIG TECH LEVEL)
-- ============================================================

-- Q1. Companies that posted in all 3 months with total job count
WITH all_jobs AS (
	SELECT company_id 
	FROM jan_2023
	INTERSECT
	SELECT company_id
	FROM feb_2023
	INTERSECT
	SELECT company_id
	FROM mar_2023
)
SELECT
	cd.name,
	COUNT(*) AS no_of_jobs
FROM
	company_dim cd JOIN all_jobs aj ON aj.company_id = cd.company_id 
	JOIN job_postings_fact jpf ON jpf.company_id = aj.company_id
GROUP BY
	cd.name
ORDER BY
	no_of_jobs DESC NULLS LAST;

-- Q2. Top 3 job titles by total postings across all 3 months with avg salary
WITH all_jobs AS (
	SELECT *
	FROM jan_2023
	UNION ALL
	SELECT *
	FROM feb_2023
	UNION ALL
	SELECT *
	FROM mar_2023
)
SELECT
	job_title_short,
	COUNT(*) AS no_of_jobs,
	AVG(salary_year_avg) AS avg_salary
FROM
	all_jobs
GROUP BY
	job_title_short
ORDER BY
	no_of_jobs DESC NULLS LAST
LIMIT 3;

-- Q3. Job titles that appeared in jan but disappeared in both feb and mar
WITH all_jobs AS (
	SELECT job_title_short
	FROM jan_2023
	EXCEPT(
	SELECT job_title_short
	FROM feb_2023
	UNION ALL
	SELECT job_title_short
	FROM mar_2023
	)
)
SELECT DISTINCT job_title_short
FROM all_jobs;

-- Q4. For each month, show the most posted job title and its count
WITH all_jobs AS (
	SELECT job_title_short, job_posted_date
	FROM jan_2023
	UNION ALL
	SELECT job_title_short, job_posted_date
	FROM feb_2023
	UNION ALL
	SELECT job_title_short, job_posted_date
	FROM mar_2023
),
jobs_per_month AS (
	SELECT
		CASE
			WHEN EXTRACT(MONTH FROM job_posted_date) = 1 THEN 'January'
			WHEN EXTRACT(MONTH FROM job_posted_date) = 2 THEN 'February'
			ELSE 'March'
		END AS month_,
		job_title_short,
		COUNT(*) AS no_of_jobs
	FROM
		all_jobs
	GROUP BY
		job_title_short, month_
	ORDER BY
		no_of_jobs DESC NULLS LAST
)
SELECT 
	month_,
	job_title_short,
	no_of_jobs
FROM
	jobs_per_month
WHERE
	no_of_jobs IN (
		SELECT MAX(no_of_jobs)
		FROM jobs_per_month
		GROUP BY month_
	);

-- Q5. Companies that increased job postings every month (jan < feb < mar)
WITH all_jobs AS (
	SELECT company_id, job_posted_date
	FROM jan_2023
	UNION ALL
	SELECT company_id, job_posted_date
	FROM feb_2023
	UNION ALL
	SELECT company_id, job_posted_date
	FROM mar_2023
),
company_postings AS(
	SELECT
		CASE
			WHEN EXTRACT(MONTH FROM job_posted_date) = 1 THEN 'January'
			WHEN EXTRACT(MONTH FROM job_posted_date) = 2 THEN 'February'
			ELSE 'March'
		END AS month_,
		company_id,
		COUNT(*) AS postings
	FROM
		all_jobs
	GROUP BY
		month_, company_id
	ORDER BY
		postings DESC NULLS LAST
)
SELECT
	cd.name
FROM
	company_postings jan JOIN company_postings feb ON jan.company_id = feb.company_id
	JOIN company_postings mar ON mar.company_id = feb.company_id 
	JOIN company_dim cd ON cd.company_id = mar.company_id
WHERE
	jan.month_='January' AND feb.month_='February' AND mar.month_='March' AND
	jan.postings < feb.postings AND feb.postings < mar.postings;

