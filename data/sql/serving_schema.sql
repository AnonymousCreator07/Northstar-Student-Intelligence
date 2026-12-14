-- PostgreSQL serving projection. Do not store direct identifiers in this schema.
CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TABLE school (
  school_id UUID PRIMARY KEY,
  display_name TEXT NOT NULL,
  active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TABLE academic_term (
  term_id UUID PRIMARY KEY,
  school_id UUID NOT NULL REFERENCES school(school_id),
  label TEXT NOT NULL,
  starts_on DATE NOT NULL,
  ends_on DATE NOT NULL,
  UNIQUE (school_id, label), CHECK (ends_on > starts_on)
);
CREATE TABLE student_outcome (
  school_id UUID NOT NULL REFERENCES school(school_id),
  student_key UUID NOT NULL, -- Scoped pseudonymous key; mapping is held separately.
  term_id UUID NOT NULL REFERENCES academic_term(term_id),
  grade_level SMALLINT NOT NULL CHECK (grade_level BETWEEN 0 AND 12),
  gpa NUMERIC(3,2) CHECK (gpa BETWEEN 0 AND 4.5),
  attendance_rate NUMERIC(5,4) CHECK (attendance_rate BETWEEN 0 AND 1),
  missing_assignments INTEGER NOT NULL DEFAULT 0 CHECK (missing_assignments >= 0),
  risk_band TEXT NOT NULL CHECK (risk_band IN ('support', 'review', 'urgent_review')),
  risk_rule_version TEXT NOT NULL,
  source_watermark TIMESTAMPTZ NOT NULL,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  PRIMARY KEY (school_id, student_key, term_id)
);
CREATE INDEX student_outcome_school_term_risk ON student_outcome (school_id, term_id, risk_band);
CREATE INDEX student_outcome_school_term_grade ON student_outcome (school_id, term_id, grade_level);

-- Create separate application roles through controlled migrations. Do not grant table ownership to runtime.
-- Enforce school scope in the API and set a transaction-scoped school_id from verified identity claims.
ALTER TABLE student_outcome ENABLE ROW LEVEL SECURITY;
ALTER TABLE student_outcome FORCE ROW LEVEL SECURITY;
CREATE POLICY student_outcome_school_scope ON student_outcome
  USING (school_id = NULLIF(current_setting('app.school_id', true), '')::uuid)
  WITH CHECK (school_id = NULLIF(current_setting('app.school_id', true), '')::uuid);
