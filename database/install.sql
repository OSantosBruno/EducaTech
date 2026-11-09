-- Executar com psql, como proprietário, conectado ao banco de destino vazio.
\set ON_ERROR_STOP on
\ir 001_schema.sql
\ir 002_procedures.sql
\ir 003_seed.sql
\ir 004_permissions.sql
\ir 005_academic_features.sql
\ir 006_timed_assessments.sql
\ir 007_original_content.sql
\ir 008_access_and_study_flow.sql
\ir 009_question_bank_and_email.sql
\ir 010_security_hardening.sql
\ir 011_attempt_limit_and_access.sql
\ir 012_account_anonymization.sql
\ir 013_course_forum.sql
\ir 014_course_appearance_and_notifications.sql
