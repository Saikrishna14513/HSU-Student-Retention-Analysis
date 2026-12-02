-- retention_queries.sql
-- Analysis queries for the student retention early-warning project.
--
-- Assumed schema (institutional data is not published with this repo):
--
--   students(student_id, programme, entry_year, entry_semester)
--   enrolment(student_id, semester_no, credits_attempted, credits_completed,
--             gpa, enrolled)          -- one row per student per semester;
--                                        -- enrolled = 1 if the student
--                                        -- returned the following semester

-- 1. At-risk flags: students showing one or more risk signals in their
--    most recent semester (low GPA, falling GPA, poor credit completion).
WITH latest AS (
    SELECT e.*,
           ROW_NUMBER() OVER (PARTITION BY e.student_id
                              ORDER BY e.semester_no DESC) AS rn
    FROM enrolment e
),
prev AS (
    SELECT student_id, gpa AS prev_gpa
    FROM (
        SELECT e.*,
               ROW_NUMBER() OVER (PARTITION BY e.student_id
                                  ORDER BY e.semester_no DESC) AS rn
        FROM enrolment e
    ) t
    WHERE rn = 2
)
SELECT l.student_id,
       l.gpa,
       p.prev_gpa,
       ROUND(1.0 * l.credits_completed / NULLIF(l.credits_attempted, 0), 2)
           AS credit_completion_ratio,
       CASE
           WHEN l.gpa < 2.0 THEN 'Low GPA'
           WHEN p.prev_gpa IS NOT NULL AND l.gpa < p.prev_gpa - 0.3
               THEN 'Falling GPA'
           WHEN 1.0 * l.credits_completed / NULLIF(l.credits_attempted, 0) < 0.7
               THEN 'Low credit completion'
           ELSE 'On track'
       END AS risk_flag
FROM latest l
LEFT JOIN prev p ON p.student_id = l.student_id
WHERE l.rn = 1
ORDER BY risk_flag, l.gpa;

-- 2. Retention rate by programme and semester:
--    of the students enrolled in a semester, what share returned next?
SELECT s.programme,
       e.semester_no,
       COUNT(*) AS students,
       SUM(e.enrolled) AS returned_next_semester,
       ROUND(1.0 * SUM(e.enrolled) / COUNT(*), 3) AS retention_rate
FROM enrolment e
JOIN students s ON s.student_id = e.student_id
GROUP BY s.programme, e.semester_no
ORDER BY s.programme, e.semester_no;

-- 3. GPA-trend cohorts: group students by their GPA direction over the
--    first two semesters and compare later retention.
WITH gpa_trend AS (
    SELECT student_id,
           MAX(CASE WHEN semester_no = 2 THEN gpa END)
             - MAX(CASE WHEN semester_no = 1 THEN gpa END) AS gpa_change
    FROM enrolment
    WHERE semester_no IN (1, 2)
    GROUP BY student_id
    HAVING MAX(CASE WHEN semester_no = 2 THEN gpa END) IS NOT NULL
),
cohorts AS (
    SELECT g.student_id,
           CASE
               WHEN g.gpa_change <= -0.3 THEN 'Declining'
               WHEN g.gpa_change >= 0.3 THEN 'Improving'
               ELSE 'Stable'
           END AS cohort
    FROM gpa_trend g
)
SELECT c.cohort,
       COUNT(DISTINCT c.student_id) AS students,
       ROUND(1.0 * SUM(e.enrolled) / COUNT(*), 3) AS avg_retention_rate
FROM cohorts c
JOIN enrolment e ON e.student_id = c.student_id
WHERE e.semester_no >= 3
GROUP BY c.cohort
ORDER BY avg_retention_rate;

-- 4. First-year watchlist: first-semester students already showing the
--    strongest early signals (for advisor outreach).
SELECT s.student_id, s.programme, e.gpa,
       e.credits_attempted, e.credits_completed
FROM enrolment e
JOIN students s ON s.student_id = e.student_id
WHERE e.semester_no = 1
  AND (e.gpa < 2.5
       OR 1.0 * e.credits_completed / NULLIF(e.credits_attempted, 0) < 0.75)
ORDER BY e.gpa;
