# V9.1.0 — حفظ البيانات

DB V11 unchanged (59 tables); no new DDL or historical rewrite. Existing store_settings, user_permissions, attendance, audit_logs are reused. Protected file comparison: 74 files byte-identical (all inherited tests, schema source/DatabaseHelper, lockfile, analysis rules, Android build configuration and iOS). Existing V9 manifest 312/312 verified. Host suite covers historical migration and V11 receipt snapshots; actual upgrade of a production Android database not executed. No claim of zero data loss on device until independent backup and restore acceptance.
