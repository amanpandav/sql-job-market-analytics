# SQL Analytics Practice — Job Market Dataset

Self-practiced SQL queries written and solved on a PostgreSQL analytics schema, progressing from foundational joins through advanced window-function patterns like gaps-and-islands and event sessionization.

**Author:** Aman Pandav
**Database:** PostgreSQL
**Dataset:** Job postings analytics schema (fact + dimension tables) — extended here with custom month-partitioned tables (`jan_2023`, `feb_2023`, `mar_2023`) for additional set-operation practice, and a self-designed `invoices_fact` table for extra aggregation practice.

## Schema

![Schema Diagram](schema-diagram.png)

- `job_postings_fact` — fact table of job postings (title, location, salary, remote flag, posted date, company)
- `company_dim` — company details
- `skills_dim` — skill catalog
- `skills_job_dim` — bridge table linking postings to required skills
- `jan_2023` / `feb_2023` / `mar_2023` — Q1 2023 postings split by month (self-added, for UNION/INTERSECT/EXCEPT practice)
- `invoices_fact` — supplementary table I designed and created myself, used in a couple of aggregation exercises outside the core schema

## Contents

| File | Topics | Queries |
|---|---|---|
| `01_joins_aggregates_having.sql` | Multi-table joins, GROUP BY / HAVING, conditional aggregation | 10 |
| `02_date_functions_case_subqueries_ctes.sql` | Date/time functions & timezone conversion, CASE logic, scalar / correlated / derived subqueries, CTEs | 31 |
| `03_set_operations_union_intersect_except.sql` | UNION / UNION ALL, INTERSECT, EXCEPT, multi-way self-joins across CTEs | 20 |
| `04_advanced_combined_queries.sql` | Combined "hard" queries mixing joins, CTEs, and set operations | 5 |
| `05_gaps_and_islands_and_sessionization.sql` | Three gaps-and-islands variants | 3 |

**69 queries total.**

## Highlight: Gaps-and-Islands & Sessionization (`05_gaps_and_islands_and_sessionization.sql`)

The three queries in this file each solve the "gaps and islands" problem a different way:

1. **Date-streak islands** — using `date - ROW_NUMBER()` to find consecutive-day posting streaks per company.
2. **Categorical-state islands** — using the difference of two row numbers (global vs. partitioned by state) to isolate unbroken "remote-only" hiring eras.
3. **Timestamp sessionization** — using `LAG()` plus a running `SUM()` of session-break flags to group postings into 30-minute activity sessions. This is the same pattern used in real-world clickstream and session analytics.

## Note

`01_joins_aggregates_having.sql` (Q5, Q7) references `invoices_fact`, a table I designed and created myself to extend practice into basic schema design and reporting-style aggregation, beyond the provided dataset.
