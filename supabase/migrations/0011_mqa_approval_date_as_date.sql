-- UNITAR APEL.Q Tracker — store the MQA Approval Date as a plain date.
-- Run this in the Supabase SQL Editor after 0010_lock_down_apel_tables.sql
-- (it does not depend on 0010, so it is safe to run before it as well).
--
-- apel.mqa_approval_date was created as `timestamptz`, while every other date
-- on the learner is a `date`. Supabase returns a timestamptz as
-- "2025-03-14T00:00:00+00:00", which <input type="date"> cannot show, so the
-- learner form displayed the MQA date as blank; the Excel export and Reports
-- showed the full timestamp. The form now trims the value itself (see
-- toDateInputValue in src/components/form-fields.tsx), so the app works either
-- way. This migration makes the column match the others.
--
-- Lossless: every value written so far is midnight UTC (the form and the bulk
-- importer only ever send YYYY-MM-DD), so the conversion reads the date in UTC.
-- No view or function references the column. Changing a column type does not
-- fire row triggers, so apel.updated_at (lead ageing) is not touched.

alter table apel
  alter column mqa_approval_date type date
  using (mqa_approval_date at time zone 'UTC')::date;
