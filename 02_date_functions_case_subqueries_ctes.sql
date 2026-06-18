-- ============================================================
-- SQL PRACTICE QUESTIONS & ANSWERS
-- Topics: Date Functions, CASE, Subqueries, CTEs
-- ============================================================


-- ============================================================
-- DATE FUNCTIONS
-- ============================================================

-- Q1. Extract month and year from job_posted_date
SELECT
    EXTRACT(MONTH FROM job_posted_date) AS month_,
    EXTRACT(YEAR FROM job_posted_date) AS year_
FROM job_postings_fact;

-- Q2. Count jobs posted in each month of 2023
SELECT
    EXTRACT(MONTH FROM job_posted_date AT TIME ZONE 'UTC' AT TIME ZONE 'America/New_York') AS month_2023,
    COUNT(*) AS no_of_job_postings
FROM job_postings_fact
WHERE EXTRACT(YEAR FROM job_posted_date) = 2023
GROUP BY month_2023
ORDER BY month_2023;

-- Q3. Find all job postings in January 2023
SELECT *
FROM job_postings_fact
WHERE
    EXTRACT(MONTH FROM job_posted_date) = 1
    AND EXTRACT(YEAR FROM job_posted_date) = 2023;

-- Q4. Average yearly salary per job title for second half of 2023
SELECT
    job_title_short AS jobs,
    AVG(salary_year_avg) AS avg_salary
FROM job_postings_fact
WHERE
    EXTRACT(MONTH FROM job_posted_date) > 6
    AND EXTRACT(YEAR FROM job_posted_date) = 2023
GROUP BY job_title_short;

-- Q5. Count jobs by day of week (America/New_York timezone)
SELECT
    EXTRACT(DOW FROM job_posted_date AT TIME ZONE 'UTC' AT TIME ZONE 'America/New_York') AS day_of_week,
    COUNT(*) AS no_of_jobs
FROM job_postings_fact
GROUP BY day_of_week
ORDER BY day_of_week;

-- Q6. Find all jobs posted more than 6 months ago
SELECT *
FROM job_postings_fact
WHERE job_posted_date < CURRENT_DATE - INTERVAL '6 months';

-- Q7. Earliest and latest job posting date per job title
SELECT
    job_title_short,
    MIN(job_posted_date) AS earliest_posting,
    MAX(job_posted_date) AS latest_posting
FROM job_postings_fact
GROUP BY job_title_short;

-- Q8. Top 3 months in 2023 with highest job postings + avg salary
SELECT
    EXTRACT(MONTH FROM job_posted_date) AS month_,
    COUNT(*) AS no_of_job_postings,
    AVG(salary_year_avg) AS avg_salary
FROM job_postings_fact
WHERE EXTRACT(YEAR FROM job_posted_date) = 2023
GROUP BY month_
ORDER BY no_of_job_postings DESC
LIMIT 3;

-- Q9. Companies that posted jobs in both Q1 and Q4 of 2023
SELECT DISTINCT cd.name AS company
FROM job_postings_fact jpf
JOIN company_dim cd ON cd.company_id = jpf.company_id
WHERE EXTRACT(YEAR FROM jpf.job_posted_date) = 2023
    AND cd.company_id IN (
        SELECT company_id FROM job_postings_fact
        WHERE EXTRACT(MONTH FROM job_posted_date) BETWEEN 1 AND 3
        AND EXTRACT(YEAR FROM job_posted_date) = 2023
    )
    AND cd.company_id IN (
        SELECT company_id FROM job_postings_fact
        WHERE EXTRACT(MONTH FROM job_posted_date) BETWEEN 10 AND 12
        AND EXTRACT(YEAR FROM job_posted_date) = 2023
    );


-- ============================================================
-- CASE
-- ============================================================

-- Q1. Add salary_category column
SELECT
    job_id,
    job_title_short,
    salary_year_avg,
    CASE
        WHEN salary_year_avg > 100000 THEN 'High'
        ELSE 'Low'
    END AS salary_category
FROM job_postings_fact;

-- Q2. Add experience_level column
SELECT
    job_title_short,
    CASE
        WHEN job_title_short LIKE '%Senior%' THEN 'Senior'
        WHEN job_title_short LIKE '%Junior%' THEN 'Junior'
        ELSE 'Other'
    END AS experience_level
FROM job_postings_fact;

-- Q3. Count jobs per salary category per job title
SELECT
    job_title_short,
    SUM(CASE WHEN salary_year_avg > 100000 THEN 1 ELSE 0 END) AS high,
    SUM(CASE WHEN salary_year_avg IS NULL THEN 1 ELSE 0 END) AS no_salary_listed,
    SUM(CASE WHEN salary_year_avg < 100000 THEN 1 ELSE 0 END) AS low
FROM job_postings_fact
GROUP BY job_title_short;

-- Q4a. Add work_type column
SELECT *,
    CASE
        WHEN job_work_from_home IS true THEN 'Remote'
        ELSE 'On-site'
    END AS work_type
FROM job_postings_fact;

-- Q4b. Count remote vs on-site jobs
SELECT
    SUM(CASE WHEN job_work_from_home IS true THEN 1 ELSE 0 END) AS remote_jobs,
    SUM(CASE WHEN job_work_from_home IS false THEN 1 ELSE 0 END) AS on_site_jobs
FROM job_postings_fact;

-- Q5. Total, remote, on-site, above 100k jobs per job title
SELECT
    job_title_short,
    SUM(CASE WHEN job_work_from_home IS true THEN 1 ELSE 0 END) AS remote_jobs,
    SUM(CASE WHEN job_work_from_home IS false THEN 1 ELSE 0 END) AS on_site_jobs,
    COUNT(*) AS total_jobs,
    SUM(CASE WHEN salary_year_avg > 100000 THEN 1 ELSE 0 END) AS above_100k_jobs
FROM job_postings_fact
GROUP BY job_title_short;

-- Q6. Order jobs by work type (remote first), then salary desc
SELECT *,
    CASE
        WHEN job_work_from_home IS true THEN 'remote'
        ELSE 'on-site'
    END AS work_type
FROM job_postings_fact
ORDER BY
    CASE
        WHEN job_work_from_home IS true THEN 1
        ELSE 2
    END,
    salary_year_avg DESC NULLS LAST;


-- ============================================================
-- SUBQUERIES & CTEs
-- ============================================================

-- Q1. Jobs with salary above overall average
SELECT *
FROM job_postings_fact
WHERE salary_year_avg > (SELECT AVG(salary_year_avg) FROM job_postings_fact);

-- Q2. Job with highest salary
SELECT *
FROM job_postings_fact
WHERE salary_year_avg = (SELECT MAX(salary_year_avg) FROM job_postings_fact);

-- Q3. Companies that have at least one job posting
SELECT *
FROM company_dim
WHERE company_id IN (SELECT DISTINCT company_id FROM job_postings_fact);

-- Q4. Jobs with salary below minimum Data Scientist salary
SELECT *
FROM job_postings_fact
WHERE salary_year_avg < (
    SELECT MIN(salary_year_avg)
    FROM job_postings_fact
    WHERE job_title_short = 'Data Scientist'
);

-- Q5. Jobs with salary equal to max Data Analyst salary
SELECT *
FROM job_postings_fact
WHERE salary_year_avg = (
    SELECT MAX(salary_year_avg)
    FROM job_postings_fact
    WHERE job_title_short = 'Data Analyst'
);

-- Q6. Jobs posted after the earliest job posting date
SELECT *
FROM job_postings_fact
WHERE job_posted_date > (SELECT MIN(job_posted_date) FROM job_postings_fact);

-- Q7. Jobs where job title has average salary above 100k
SELECT *
FROM job_postings_fact
WHERE job_title_short IN (
    SELECT job_title_short
    FROM job_postings_fact
    GROUP BY job_title_short
    HAVING AVG(salary_year_avg) > 100000
);

-- Q8. Jobs from companies whose name starts with 'A'
SELECT *
FROM job_postings_fact
WHERE company_id IN (
    SELECT company_id FROM company_dim WHERE name LIKE 'A%'
);

-- Q9. Total jobs posted by the company with most postings
WITH top_company AS (
    SELECT company_id
    FROM job_postings_fact
    GROUP BY company_id
    ORDER BY COUNT(*) DESC
    LIMIT 1
)
SELECT COUNT(*) AS total_jobs
FROM job_postings_fact jpf
JOIN top_company tc ON tc.company_id = jpf.company_id;

-- Q10 (FROM). Job titles with average salary above 120000
SELECT jobs
FROM (
    SELECT job_title_short AS jobs
    FROM job_postings_fact
    GROUP BY job_title_short
    HAVING AVG(salary_year_avg) > 120000
) AS title;

-- Q11 (FROM). Companies with more than 5 postings ordered by total jobs
SELECT *
FROM (
    SELECT
        cd.name AS company_name,
        COUNT(*) AS total_jobs
    FROM job_postings_fact jpf
    JOIN company_dim cd ON cd.company_id = jpf.company_id
    GROUP BY cd.name
) AS companies
WHERE companies.total_jobs > 5
ORDER BY companies.total_jobs DESC;

-- Q12 (SELECT). Job title with avg salary of that title + overall avg + difference
WITH avg_salaries AS (
    SELECT job_title_short, AVG(salary_year_avg) AS salary_avg
    FROM job_postings_fact
    GROUP BY job_title_short
)
SELECT
    jpf.job_title_short,
    av.salary_avg,
    jpf.salary_year_avg - (SELECT AVG(salary_year_avg) FROM job_postings_fact) AS salary_difference
FROM job_postings_fact jpf
JOIN avg_salaries av ON av.job_title_short = jpf.job_title_short
WHERE jpf.salary_year_avg IS NOT NULL
ORDER BY salary_difference DESC;

-- Q13 (HAVING). Job titles where avg salary is above overall average
WITH avg_sal_title_wise AS (
    SELECT job_title_short, AVG(salary_year_avg) AS avg_salary
    FROM job_postings_fact
    GROUP BY job_title_short
)
SELECT DISTINCT
    jpf.job_title_short,
    astw.avg_salary
FROM job_postings_fact jpf
JOIN avg_sal_title_wise astw ON astw.job_title_short = jpf.job_title_short
WHERE astw.avg_salary > (SELECT AVG(salary_year_avg) FROM job_postings_fact);

-- Q14 (HAVING). Companies with total postings above average postings per company
WITH avg_jobs_per_company AS (
    SELECT cd.name AS company_name, COUNT(*) AS no_of_jobs
    FROM job_postings_fact jpf
    JOIN company_dim cd ON cd.company_id = jpf.company_id
    GROUP BY cd.name
)
SELECT *
FROM avg_jobs_per_company
WHERE no_of_jobs > (SELECT AVG(no_of_jobs) FROM avg_jobs_per_company);

-- Q15 (JOIN). All jobs from top 5 companies by job postings
WITH top_5_companies AS (
    SELECT company_id
    FROM job_postings_fact
    GROUP BY company_id
    ORDER BY COUNT(*) DESC
    LIMIT 5
)
SELECT *
FROM job_postings_fact jpf
JOIN top_5_companies tc ON tc.company_id = jpf.company_id;

