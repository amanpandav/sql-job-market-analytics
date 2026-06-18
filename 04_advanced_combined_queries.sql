-- ============================================================
-- HARD SQL QUERIES (9.5/10 DIFFICULTY)
-- BIG TECH LEVEL PRACTICE
-- Topics: UNION, CTEs, Subqueries, INTERSECT, EXCEPT, JOINS
-- ============================================================


-- Q1. Top 3 skills demanded by companies that consistently hired
-- (posted in all 3 months) for remote Data Analyst positions
WITH all_jobs AS (
	SELECT company_id
	FROM jan_2023
	INTERSECT
	SELECT company_id
	FROM feb_2023
	INTERSECT
	SELECT company_id
	FROM mar_2023
),
skills_demanded AS (
	SELECT jpf.job_id
	FROM job_postings_fact jpf JOIN all_jobs aj ON aj.company_id = jpf.company_id
	WHERE jpf.job_work_from_home IS true AND jpf.job_title_short = 'Data Analyst'
)
SELECT
	s1.skills,
	COUNT(*) AS no_of_postings
FROM 
	skills_demanded sd JOIN job_postings_fact jpf ON jpf.job_id = sd.job_id
	JOIN skills_job_dim sjd ON sjd.job_id = jpf.job_id
	JOIN skills_dim s1 ON s1.skill_id = sjd.skill_id
GROUP BY 
	s1.skills
ORDER BY
	no_of_postings DESC NULLS LAST
LIMIT 3;


-- Q2. For each month, find the single company that paid the highest average salary
WITH all_companies AS (
	SELECT * FROM jan_2023
	UNION ALL
	SELECT * FROM feb_2023
	UNION ALL
	SELECT * FROM mar_2023
),
month_company_sal AS (
	SELECT
		CASE
			WHEN EXTRACT(MONTH FROM ac.job_posted_date) = 1 THEN 'January'
			WHEN EXTRACT(MONTH FROM ac.job_posted_date) = 2 THEN 'February'
			ELSE 'March'
		END AS month_,
		ac.company_id, 
		AVG(ac.salary_year_avg) AS avg_sal
	FROM all_companies ac
	GROUP BY month_, ac.company_id
)
SELECT
	mcs.month_,
	cd.name,
	mcs.avg_sal
FROM
	month_company_sal mcs JOIN company_dim cd ON mcs.company_id = cd.company_id
WHERE
	avg_sal IN (
		SELECT MAX(avg_sal)
		FROM month_company_sal
		GROUP BY month_
	)
ORDER BY
	CASE 
		WHEN month_ = 'January' THEN 1
		WHEN month_ = 'February' THEN 2
		ELSE 3
	END, mcs.avg_sal DESC NULLS LAST;


-- Q3. Skills exclusively demanded in January (never in Feb or Mar)
WITH jan_skills AS(
	SELECT sjd.skill_id
	FROM jan_2023 j1 JOIN skills_job_dim sjd ON sjd.job_id = j1.job_id
),
feb_skills AS(
	SELECT sjd.skill_id
	FROM feb_2023 f1 JOIN skills_job_dim sjd ON sjd.job_id = f1.job_id
),
mar_skills AS(
	SELECT sjd.skill_id
	FROM mar_2023 m1 JOIN skills_job_dim sjd ON sjd.job_id = m1.job_id
),
only_jan AS (
	SELECT skill_id
	FROM jan_skills
	EXCEPT
	(
		SELECT skill_id
		FROM feb_skills
		UNION ALL
		SELECT skill_id
		FROM mar_skills
	)
)
SELECT
	sd.skills,
	COUNT(*) AS jan_appearings
FROM
	only_jan oj JOIN skills_job_dim sjd ON sjd.skill_id = oj.skill_id
	JOIN job_postings_fact jpf ON jpf.job_id = sjd.job_id
	JOIN skills_dim sd ON sd.skill_id = sjd.skill_id
GROUP BY
	sd.skills
ORDER BY
	jan_appearings DESC NULLS LAST;


-- Q4. Companies whose Q1 average salary is above overall average
-- showing the difference
WITH all_jobs AS (
	SELECT * FROM jan_2023
	UNION ALL
	SELECT * FROM feb_2023
	UNION ALL
	SELECT * FROM mar_2023
),
company_sal AS (
	SELECT company_id, AVG(salary_year_avg) AS avg_sal
	FROM all_jobs
	GROUP BY company_id
),
overall_avg AS (
	SELECT AVG(salary_year_avg) AS avg_all FROM job_postings_fact
)
SELECT 
	cd.name, 
	cs.avg_sal,
	oa.avg_all,
	ABS(cs.avg_sal - oa.avg_all) AS difference,
	CASE
		WHEN cs.avg_sal > oa.avg_all THEN 'Above'
		WHEN cs.avg_sal = oa.avg_all THEN 'Equal'
		ELSE 'Below'
	END AS status
FROM 
	company_sal cs JOIN company_dim cd ON cd.company_id = cs.company_id 
	CROSS JOIN overall_avg oa
WHERE
	cs.avg_sal > oa.avg_all
ORDER BY
	difference DESC;


-- Q5. For each job title, find the month with highest postings in Q1,
-- but only for job titles above average Q1 postings
WITH all_jobs AS (
	SELECT job_id, job_title_short, job_posted_date
	FROM jan_2023
	UNION ALL
	SELECT job_id, job_title_short, job_posted_date
	FROM feb_2023
	UNION ALL
	SELECT job_id, job_title_short, job_posted_date
	FROM mar_2023
),
avg_counts_per_jobs AS (
	SELECT job_title_short, COUNT(*) AS jobs
	FROM all_jobs
	GROUP BY job_title_short
),
job_count_month AS (
	SELECT
		CASE
			WHEN EXTRACT(MONTH FROM aj.job_posted_date) = 1 THEN 'January'
			WHEN EXTRACT(MONTH FROM aj.job_posted_date) = 2 THEN 'February'
			ELSE 'March'
		END AS month_,
		aj.job_title_short,
		COUNT(*) AS job_postings
	FROM
		all_jobs aj JOIN avg_counts_per_jobs acpj ON acpj.job_title_short = aj.job_title_short
	GROUP BY
		month_, aj.job_title_short
),
semi_result AS (
	SELECT 
		jcm.month_,
		jcm.job_title_short,
		jcm.job_postings
	FROM job_count_month jcm JOIN avg_counts_per_jobs acpj ON acpj.job_title_short = jcm.job_title_short
	WHERE acpj.jobs > (SELECT AVG(jobs) FROM avg_counts_per_jobs)
)
SELECT *
FROM semi_result
WHERE semi_result.job_postings IN (
	SELECT MAX(job_postings)
	FROM semi_result
	GROUP BY month_
)
ORDER BY
	CASE
		WHEN month_ = 'January' THEN 1
		WHEN month_ = 'February' THEN 2
		ELSE 3
	END;

