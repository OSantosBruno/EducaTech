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
\ir 015_personal_data_export.sql
\ir 016_hide_removed_user_forum.sql
\ir 017_cohorts.sql
\ir 018_class_diary.sql
\ir 019_lesson_attachments.sql
\ir 020_enrollment_cancellation.sql
\ir 021_dependents.sql
\ir 022_rich_text.sql
\ir 023_question_bank_content.sql
\ir 024_assessment_titles.sql
\ir 025_optional_email_confirmation.sql
