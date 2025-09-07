/***************************************************************
 Can travel 1/90 days in the past for standard/enterprise version, methods:
 1. Timestamp
    SELECT * FROM <table_name> AT/BEFORE (TIMESTAMP => <timestamp>);
 2. Offset
    SELECT * FROM <table_name> AT/BEFORE (OFFSET => <numer_of_seconds>);
 3. Query
    SELECT * FROM <table_name> BEFORE (STATEMENT => <query_id>);
 4. Undrop
    UNDROP TABLE/SCHEMA/DATABASE <name>;
    - Fail if the same name exists
    - Need ownership privileges
 Snowflake also supports fail safe, which is a data recovery feature that provides a mandatory 7-day period of extended data protection after a table's Time Travel retention period expires
***************************************************************/



//=========================================//
// Timestamp, Offset, Query
//=========================================//

CREATE OR REPLACE TABLE DEMO_DB.PUBLIC.TEST (
    ID INT,
    FIRST_NAME STRING,
    LAST_NAME STRING,
    EMAIL STRING,
    GENDER STRING,
    JOB STRING,
    PHONE STRING
);

CREATE OR REPLACE STAGE MANAGE_DB.EXTERNAL_STAGES.TIME_TRAVEL_STAGE
    URL = 's3://data-snowflake-fundamentals/time-travel/';

LIST @MANAGE_DB.EXTERNAL_STAGES.TIME_TRAVEL_STAGE;

COPY INTO DEMO_DB.PUBLIC.TEST
FROM @MANAGE_DB.EXTERNAL_STAGES.TIME_TRAVEL_STAGE
    FILE_FORMAT = MANAGE_DB.FILE_FORMATS.CSV_FORMAT
    FILES = ('customers.csv');

SELECT * FROM DEMO_DB.PUBLIC.TEST;

UPDATE DEMO_DB.PUBLIC.TEST
SET FIRST_NAME = 'Joyen';

SELECT * FROM DEMO_DB.PUBLIC.TEST AT (OFFSET => -1*60);

SELECT CURRENT_TIMESTAMP();
SELECT * FROM DEMO_DB.PUBLIC.TEST BEFORE (TIMESTAMP => '2025-09-01 11:18:20.473 -0700'::timestamp_tz);
// ::timestamp_tz means casting string to timestamp with timezone

ALTER SESSION SET TIMEZONE = 'UTC';
SELECT CURRENT_TIMESTAMP();
SELECT * FROM DEMO_DB.PUBLIC.TEST BEFORE (TIMESTAMP => '2025-09-02 02:18:20.473');

SELECT * FROM DEMO_DB.PUBLIC.TEST BEFORE (STATEMENT => '01bec5b8-0002-bfcc-0002-acfa0009f13e');



//=========================================//
// Restore
//=========================================//

// Bad method, risk of losing data
-- CREATE OR REPLACE TABLE DEMO_DB.PUBLIC.TEST AS
-- SELECT * FROM DEMO_DB.PUBLIC.TEST BEFORE (STATEMENT => '01bec5b8-0002-bfcc-0002-acfa0009f13e');

// Good method, with TRUNCATE we can still use time travel if there is any issue
CREATE OR REPLACE TABLE DEMO_DB.PUBLIC.TEST_BACKUP AS
SELECT * FROM DEMO_DB.PUBLIC.TEST BEFORE (STATEMENT => '01bec5b8-0002-bfcc-0002-acfa0009f13e');

TRUNCATE DEMO_DB.PUBLIC.TEST;

INSERT INTO DEMO_DB.PUBLIC.TEST
SELECT * FROM DEMO_DB.PUBLIC.TEST_BACKUP;



//=========================================//
// Undrop
//=========================================//

// Table
DROP TABLE DEMO_DB.PUBLIC.TEST;
SELECT * FROM DEMO_DB.PUBLIC.TEST;
UNDROP TABLE DEMO_DB.PUBLIC.TEST;

// Schema
DROP SCHEMA DEMO_DB.PUBLIC;
SELECT * FROM DEMO_DB.PUBLIC.TEST;
UNDROP SCHEMA DEMO_DB.PUBLIC;

// Database
DROP DATABASE DEMO_DB;
SELECT * FROM DEMO_DB.PUBLIC.TEST;
UNDROP DATABASE DEMO_DB;

// Use undrop to fix the bad method when restore
CREATE OR REPLACE TABLE DEMO_DB.PUBLIC.TEST AS
SELECT * FROM DEMO_DB.PUBLIC.TEST BEFORE (STATEMENT => '01bec5b8-0002-bfcc-0002-acfa0009f13e');

ALTER TABLE DEMO_DB.PUBLIC.TEST RENAME TO DEMO_DB.PUBLIC.TEST_WRONG;

UNDROP TABLE DEMO_DB.PUBLIC.TEST;

CREATE OR REPLACE TABLE DEMO_DB.PUBLIC.TEST_BACKUP AS
SELECT * FROM DEMO_DB.PUBLIC.TEST BEFORE (STATEMENT => '01bec5b8-0002-bfcc-0002-acfa0009f13e');



//=========================================//
// Manage
//=========================================//

// Retention time
SHOW TABLES LIKE '%TEST%';

ALTER TABLE DEMO_DB.PUBLIC.TEST
SET DATA_RETENTION_TIME_IN_DAYS = 2;

CREATE OR REPLACE TABLE DEMO_DB.PUBLIC.TEST2 (
    ID INT,
    FIRST_NAME STRING,
    LAST_NAME STRING,
    EMAIL STRING,
    GENDER STRING,
    JOB STRING,
    PHONE STRING
)
DATA_RETENTION_TIME_IN_DAYS = 2;

// Cost
// Daily storage data
SELECT * FROM SNOWFLAKE.ACCOUNT_USAGE.STORAGE_USAGE ORDER BY USAGE_DATE DESC;

// Table level storage, ACTIVE_BYTES means current data, and there is also TIME_TRAVEL_BYTES
SELECT * FROM SNOWFLAKE.ACCOUNT_USAGE.TABLE_STORAGE_METRICS WHERE TABLE_NAME LIKE '%TEST%';



//=========================================//
// Exercise
//=========================================//

USE ROLE ACCOUNTDMIN;
USE DATABASE DEMO_DB;
USE WAREHOUSE COMPUTE_WH;
 
CREATE OR REPLACE TABLE DEMO_DB.PUBLIC.PART AS
SELECT * FROM "SNOWFLAKE_SAMPLE_DATA"."TPCH_SF1"."PART";
 
SELECT * FROM PART
ORDER BY P_MFGR DESC;

UPDATE DEMO_DB.PUBLIC.PART
SET P_MFGR='Manufacturer#CompanyX'
WHERE P_MFGR='Manufacturer#5';
 
----> Note down query id here:
 
SELECT * FROM PART
ORDER BY P_MFGR DESC;

SELECT * FROM PART BEFORE (OFFSET => -3*60) ORDER BY P_MFGR DESC;
SELECT * FROM PART BEFORE (STATEMENT => '01bec5bd-0002-bfcb-0002-acfa000a50d6') ORDER BY P_MFGR DESC;



CREATE DATABASE TIMETRAVEL_EXERCISE;
CREATE SCHEMA TIMETRAVEL_EXERCISE.COMPANY_X;

CREATE TABLE TIMETRAVEL_EXERCISE.COMPANY_X.CUSTOMER AS
SELECT * FROM SNOWFLAKE_SAMPLE_DATA.TPCH_SF1.CUSTOMER
LIMIT 500;

SELECT * FROM TIMETRAVEL_EXERCISE.COMPANY_X.CUSTOMER;

DROP SCHEMA TIMETRAVEL_EXERCISE.COMPANY_X;

SELECT * FROM TIMETRAVEL_EXERCISE.COMPANY_X.CUSTOMER;

UNDROP SCHEMA TIMETRAVEL_EXERCISE.COMPANY_X;
