/***************************************************************
CREATE TABLE ... LIKE ...
ALTER TABLE RENAME TO
INSERT INTO <table_name> (<col_name>) VALUES
INSERT INTO <table_name> FROM <stage>
INSERT INTO <table_name> SELECT ...
SHOW

 1. Permanent table
    CREATE TABLE
    - Supports both time travel and fail safe
    - Used for core, long-term, master data
 2. Transient table
    CREATE TRANSIENT TABLE
    - Only supports time travel with retention at most 1
    - Used for large data
 3. Temporary table
    CREATE TEMPORARY TABLE
    - Only supports time travel
    - Only exists in the session
    - Permanet table would be hidden if use same name for temporary table
    - Used for testing, developing
 Can also create permanent/transient/temporary schema, all tables would be at least permanent/transient/temporary
 Can create permanent/transient database

 VIEW/SECURE VIEW (create a secure view and grant select to public role)
***************************************************************/

/***************************************************************
 Sampling Two methods:
 1. ROW/BERNOULLI method
    SELECT <columns>
    FROM <table_name>
    SAMPLE ROW(<percentage>) [SEED(<n>)];
    - Every row is chosen with percentage p
 2. BLOCK/SYSTEM method
    - Every block (micro-partition) is chosen with percentage p
    - More efficiency (especially with large datasets)
    SELECT <columns>
    FROM <table_name>
    SAMPLE SYSTEM(<percentage>) [SEED(<n>)];
***************************************************************/

// Create database and table
// Use role as SYSADMIN for best practice (and grant permission for SECURITYADMIN)
CREATE DATABASE DEMO_DB;
CREATE WAREHOUSE EXERCISE_WH
    WAREHOUSE_SIZE = XSMALL
    AUTO_SUSPEND = 60
    AUTO_RESUME = TRUE;
CREATE TABLE DEMO_DB.PUBLIC.LOAN_PAYMENT (
    LOAN_ID STRING,
    LOAD_STATUS STRING,
    PRINCIPAL STRING,
    TERMS STRING,
    EFFECTIVE_DATE STRING,
    DUE_DATE STRING,
    PAID_OFF_TIME STRING,
    PAST_DUE_DAYS STRING,
    AGE STRING,
    EDUCATION STRING,
    GENDER STRING
);
// Note1: we can also use something like 'loan_ID' if we want case-sensitive column/table names
//        Or it would be all capital letters
// Note2: VARCHAR(n), STRING, and TEXT are the same, but usually
//        - VARCHAR(n), STRING: normal text
//        - TEXT: long/unstructured text (logs, JSON, etc)
//        CHAR(n)is for fixed-length padding (would be cruncated or add whitespace)

// Ingest data into table (from AWS S3)
USE DATABASE DEMO_DB;
COPY INTO LOAN_PAYMENT
FROM s3://bucketsnowflakes3/Loan_payments_data.csv
FILE_FORMAT = (
    TYPE = csv
    FIELD_DELIMITER = ','
    SKIP_HEADER = 1
);

// Append more records using INSERT
INSERT INTO LOAN_PAYMENT
FROM s3://bucketsnowflakes3/Loan_payments_data.csv
FILE_FORMAT = (
    TYPE = csv
    FIELD_DELIMITER = ','
    SKIP_HEADER = 1
);

// Validate
SELECT TOP 10 * FROM LOAN_PAYMENT;

CREATE OR REPLACE TRANSIENT DATABASE SAMPLING_DB;



//=========================================//
// COPY command with specified file(s)
//=========================================//
// Use SEED to keep reproducibility
CREATE OR REPLACE VIEW ADDRESS_SAMPLE AS
SELECT *
FROM SNOWFLAKE_SAMPLE_DATA.TPCDS_SF10TCL.CUSTOMER_ADDRESS
SAMPLE ROW(1) SEED(23);

CREATE OR REPLACE VIEW ADDRESS_SAMPLE AS
SELECT *
FROM SNOWFLAKE_SAMPLE_DATA.TPCDS_SF10TCL.CUSTOMER_ADDRESS
SAMPLE SYSTEM(1) SEED(23);


SHOW STAGES;