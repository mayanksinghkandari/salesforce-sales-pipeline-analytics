-- Run once after the original seed in a fresh database. This is a reference reconstruction.
PRAGMA foreign_keys = ON;
BEGIN IMMEDIATE;
CREATE TABLE opportunities_clean AS SELECT DISTINCT * FROM opportunities_raw;
CREATE UNIQUE INDEX clean_business_id ON opportunities_clean(opportunity_id);
COMMIT;
