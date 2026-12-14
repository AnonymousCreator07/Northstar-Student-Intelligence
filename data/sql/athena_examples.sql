-- Example assumes Glue Catalog database northstar and curated Parquet tables.
-- Workgroup policy must enforce encrypted output and scan limits.

-- Semester trend: aggregate only; suppress small cells in the consuming product.
SELECT school_id, academic_year, term_id,
       round(avg(gpa), 2) AS mean_gpa,
       count(DISTINCT student_key) AS student_count
FROM northstar.student_term_outcomes
WHERE academic_year = '2025-26'
  AND term_id = 'fall'
  AND school_id = 'synthetic-school-001'
GROUP BY school_id, academic_year, term_id;

-- Subject comparison with assessment volume for context.
SELECT subject_code, term_id,
       round(avg(score_percent), 1) AS mean_score_percent,
       count(*) AS assessment_count
FROM northstar.assessment_outcomes
WHERE academic_year = '2025-26'
  AND school_id = 'synthetic-school-001'
GROUP BY subject_code, term_id
ORDER BY mean_score_percent DESC;

-- Attendance trend. Production definition must align with district calendar/policy.
SELECT school_id, date_trunc('week', attendance_date) AS week_start,
       sum(CASE WHEN status = 'present' THEN 1 ELSE 0 END) * 1.0 / count(*) AS attendance_rate
FROM northstar.attendance_events
WHERE academic_year = '2025-26'
  AND school_id = 'synthetic-school-001'
GROUP BY school_id, date_trunc('week', attendance_date)
ORDER BY week_start;

-- Quality checks: duplicate source keys and invalid score bounds should be zero.
SELECT source_record_key, count(*) AS records
FROM northstar.assessment_outcomes
WHERE ingest_date >= DATE '2025-08-01'
GROUP BY source_record_key HAVING count(*) > 1;
SELECT count(*) AS invalid_scores
FROM northstar.assessment_outcomes
WHERE score_percent < 0 OR score_percent > 100;
