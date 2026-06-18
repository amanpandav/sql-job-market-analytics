-- =============================================================
-- SQL PRACTICE QUERIES — JOINS, AGGREGATES, GROUP BY, HAVING
-- Database: data_jobs_database.sql
-- =============================================================


-- =============================================================
-- Q1: Find the average salary and total job postings for each
--     job title — only show job titles with more than 5 postings
-- =============================================================
SELECT 
	job_title_short,
	AVG(salary_year_avg),
	COUNT(*) AS job_postings
FROM
	job_postings_fact
GROUP BY
	job_title_short
HAVING
	COUNT(*) > 5;


-- =============================================================
-- Q2: For each job location, find the total number of job
--     postings and the average salary — only show locations
--     where the average salary is above $150,000
-- =============================================================
SELECT 
	job_location,
	AVG(salary_year_avg),
	COUNT(*) AS job_postings
FROM
	job_postings_fact
GROUP BY
	job_location
HAVING
	AVG(salary_year_avg) > 150000;


-- =============================================================
-- Q3: Find each company along with the number of unique skills
--     required across all their job postings — only show
--     companies that require more than 5 unique skills
-- =============================================================
SELECT
	cd.name AS company,
	COUNT(DISTINCT skills) AS no_of_skills_required
FROM
	job_postings_fact jpf JOIN skills_job_dim sjd ON sjd.job_id = jpf.job_id
	JOIN skills_dim sd ON sd.skill_id = sjd.skill_id
	JOIN company_dim cd ON cd.company_id = jpf.company_id
GROUP BY
	cd.name
HAVING
	COUNT(DISTINCT skills) > 5;


-- =============================================================
-- Q4: For each skill, show the number of job postings and the
--     percentage of those that are remote — only show skills
--     that appear in at least 3 postings
-- =============================================================
SELECT
    sd.skills,
    COUNT(*) AS no_of_jobs,
    ROUND(100.0 * SUM(CASE WHEN jpf.job_work_from_home = TRUE THEN 1 ELSE 0 END) / COUNT(*), 2) AS remote_jobs_pct
FROM
    job_postings_fact jpf JOIN skills_job_dim sjd ON sjd.job_id = jpf.job_id
    JOIN skills_dim sd ON sd.skill_id = sjd.skill_id
GROUP BY
    sd.skills
HAVING
    COUNT(*) >= 3
ORDER BY
    no_of_jobs DESC;


-- =============================================================
-- Q5: Find the total invoiced amount (hours x rate) per job
--     title in invoices_fact — only include job titles where
--     the total exceeds $50,000
-- =============================================================
SELECT
	job_title,
	SUM(hours_billed * rate_per_hour) AS total
FROM
	invoices_fact
GROUP BY
	job_title
HAVING
	SUM(hours_billed * rate_per_hour) > 50000;


-- =============================================================
-- Q6: For each company, show the number of Data Analyst job
--     postings and their average salary — only include
--     companies with at least 2 Data Analyst postings
-- =============================================================
SELECT
	cd.name,
	COUNT(*) AS no_of_DA_jobs,
	AVG(jpf.salary_year_avg) AS avg_salary
FROM
	job_postings_fact jpf JOIN company_dim cd ON jpf.company_id = cd.company_id
WHERE jpf.job_title_short = 'Data Analyst'
GROUP BY
	cd.name
HAVING
	COUNT(*) >= 2;


-- =============================================================
-- Q7: Find the average hours billed and average expenses per
--     company in invoices_fact — only show companies where
--     average expenses exceed $300
-- =============================================================
SELECT
	company_name,
	AVG(hours_billed) AS avg_hours_billed,
	AVG(expenses) AS avg_expenses
FROM
	invoices_fact
GROUP BY 
	company_name
HAVING
	AVG(expenses) > 300;


-- =============================================================
-- Q8: For each skill type (programming, cloud, etc.), show the
--     total number of remote job postings requiring that skill
--     type — only include skill types with more than 10 remote
--     postings
-- =============================================================
SELECT
	sd.type AS type,
	COUNT(*) AS no_of_jobs
FROM
	job_postings_fact jpf JOIN skills_job_dim sjd ON sjd.job_id = jpf.job_id
	JOIN skills_dim sd ON sd.skill_id = sjd.skill_id
WHERE jpf.job_work_from_home IS TRUE
GROUP BY
	sd.type
HAVING
	COUNT(*) > 10;


-- =============================================================
-- Q9: Find companies that have posted more than 3 job postings
--     in total — show the company name, total postings, and
--     average salary across all their postings
-- =============================================================
SELECT
	cd.name AS company_name,
	COUNT(*) AS no_of_jobs,
	AVG(jpf.salary_year_avg)
FROM
	job_postings_fact jpf JOIN company_dim cd ON jpf.company_id = cd.company_id
GROUP BY
	cd.name
HAVING
	COUNT(*) > 3;


-- =============================================================
-- Q10: For each skill, show the number of remote vs non-remote
--      job postings — only include skills that appear in both
--      remote and non-remote postings
-- =============================================================
SELECT
    sd.skills,
    SUM(CASE WHEN jpf.job_work_from_home = TRUE THEN 1 ELSE 0 END) AS remote_jobs,
    SUM(CASE WHEN jpf.job_work_from_home = FALSE THEN 1 ELSE 0 END) AS onsite_jobs,
    AVG(jpf.salary_year_avg) AS avg_salary
FROM
    job_postings_fact jpf JOIN skills_job_dim sjd ON sjd.job_id = jpf.job_id
    JOIN skills_dim sd ON sd.skill_id = sjd.skill_id
GROUP BY
    sd.skills
HAVING
    SUM(CASE WHEN jpf.job_work_from_home = TRUE THEN 1 ELSE 0 END) > 0
    AND SUM(CASE WHEN jpf.job_work_from_home = FALSE THEN 1 ELSE 0 END) > 0;
