/***************************************************************
 Turn on VALIDATION_MODE option (won't load data into table):
 1. RETURN_<n>_ROWS: validate and return n rows, fails at the first error encountered
 2. RETURN_ERRORS: return all errors
***************************************************************/

CREATE OR REPLACE TABLE DEMO_DB.PUBLIC.ORDERS (
    ORDER_ID VARCHAR(30),
    AMOUNT INT,
    PROFIT INT,
    QUANTITY INT,
    CATEGORY VARCHAR(30),
    SUBCATEGORY VARCHAR(30)
);



//=========================================//
// Using data without errors
//=========================================//

CREATE OR REPLACE STAGE MANAGE_DB.EXTERNAL_STAGES.AWS_STAGE_COPY
    URL='s3://snowflakebucket-copyoption/size/';

LIST @MANAGE_DB.EXTERNAL_STAGES.AWS_STAGE_COPY;

// Use RETURN_ERRORS, no results
COPY INTO DEMO_DB.PUBLIC.ORDERS
FROM @MANAGE_DB.EXTERNAL_STAGES.AWS_STAGE_COPY
    FILE_FORMAT = MANAGE_DB.FILE_FORMATS.CSV_FORMAT
    PATTERN = '.*Order.*'
    VALIDATION_MODE = RETURN_ERRORS;

// No data in the table
SELECT * FROM DEMO_DB.PUBLIC.ORDERS;

// Use RETURN_5_ROWS, return 5 rows
COPY INTO DEMO_DB.PUBLIC.ORDERS
FROM @MANAGE_DB.EXTERNAL_STAGES.AWS_STAGE_COPY
    FILE_FORMAT = MANAGE_DB.FILE_FORMATS.CSV_FORMAT
    PATTERN = '.*Order.*'
    VALIDATION_MODE = RETURN_5_ROWS;

// No data in the table
SELECT * FROM DEMO_DB.PUBLIC.ORDERS;



//=========================================//
// Using data with errors
//=========================================//

CREATE OR REPLACE STAGE MANAGE_DB.EXTERNAL_STAGES.AWS_STAGE_COPY
    URL='s3://snowflakebucket-copyoption/returnfailed/';

LIST @MANAGE_DB.EXTERNAL_STAGES.AWS_STAGE_COPY;

// Using RETURN_ERRORS, showing there are totally 4 errors
COPY INTO DEMO_DB.PUBLIC.ORDERS
FROM @MANAGE_DB.EXTERNAL_STAGES.AWS_STAGE_COPY
    FILE_FORMAT = MANAGE_DB.FILE_FORMATS.CSV_FORMAT
    PATTERN = '.*Order.*'
    VALIDATION_MODE = RETURN_ERRORS;

// No data in the table
SELECT * FROM DEMO_DB.PUBLIC.ORDERS;

// Use RETURN_5_ROWS, validate first 5 rows
COPY INTO DEMO_DB.PUBLIC.ORDERS
FROM @MANAGE_DB.EXTERNAL_STAGES.AWS_STAGE_COPY
    FILE_FORMAT = MANAGE_DB.FILE_FORMATS.CSV_FORMAT
    PATTERN = '.*Order.*'
    VALIDATION_MODE = RETURN_5_ROWS;

// No data in the table
SELECT * FROM DEMO_DB.PUBLIC.ORDERS;



//=========================================//
// Storing rejected/failed results in a table
//=========================================//

// Example1: Saving rejected records using VALIDATION_MODE
COPY INTO DEMO_DB.PUBLIC.ORDERS
FROM @MANAGE_DB.EXTERNAL_STAGES.AWS_STAGE_COPY
    FILE_FORMAT = MANAGE_DB.FILE_FORMATS.CSV_FORMAT
    PATTERN = '.*Order.*'
    VALIDATION_MODE = RETURN_ERRORS;

CREATE OR REPLACE TABLE DEMO_DB.PUBLIC.REJECTED AS
SELECT
    'from VALIDATION_MODE' as SOURCE,
    rejected_record
FROM table(result_scan(last_query_id()));
// result_scan: returns the results that have occurred within the last 24hrs

// Example2: Saving rejected records without VALIDATION_MODE
COPY INTO DEMO_DB.PUBLIC.ORDERS
FROM @MANAGE_DB.EXTERNAL_STAGES.AWS_STAGE_COPY
    FILE_FORMAT = MANAGE_DB.FILE_FORMATS.CSV_FORMAT
    PATTERN = '.*Order.*'
    ON_ERROR = CONTINUE;

// Add additional records dynamically if meet further errors
INSERT INTO DEMO_DB.PUBLIC.REJECTED
SELECT
    'from ON_ERROR' as SOURCE,
    rejected_record
FROM table(validate(DEMO_DB.PUBLIC.ORDERS, job_id => '_last'));
// VALIDATE: validates the files loaded in a past execution of COPY INTO ommand and returns all the errors

SELECT * FROM DEMO_DB.PUBLIC.REJECTED;



//=========================================//
// Work with rejected records
//=========================================//

CREATE OR REPLACE TABLE DEMO_DB.PUBLIC.REJECTED_VALUE AS
SELECT
    split_part(rejected_record, ',', 1) AS ORDER_ID,
    split_part(rejected_record, ',', 2) AS AMOUNT,
    split_part(rejected_record, ',', 3) AS PROFIT,
    split_part(rejected_record, ',', 4) AS QUANTITY,
    split_part(rejected_record, ',', 5) AS CATEGORY,
    split_part(rejected_record, ',', 6) AS SUBCATEGORY
FROM DEMO_DB.PUBLIC.REJECTED
WHERE SOURCE = 'from VALIDATION_MODE';

SELECT * FROM DEMO_DB.PUBLIC.REJECTED_VALUE;



//=========================================//
// Exercise
//=========================================//

CREATE OR REPLACE TABLE EXERCISE_DB.PUBLIC.EMPLOYEES (
  customer_id int,
  first_name varchar(50),
  last_name varchar(50),
  email varchar(50),
  age int,
  department varchar(50)
);

CREATE OR REPLACE STAGE EXERCISE_DB.PUBLIC.EXE_STAGE
    URL = 's3://snowflake-assignments-mc/copyoptions/example1/';
LIST @EXERCISE_DB.PUBLIC.EXE_STAGE;

CREATE OR REPLACE FILE FORMAT EXERCISE_DB.PUBLIC.EXE_FORMAT
    TYPE = CSV
    FIELD_DELIMITER = ','
    SKIP_HEADER = 1;

COPY INTO EXERCISE_DB.PUBLIC.EMPLOYEES
FROM @EXERCISE_DB.PUBLIC.EXE_STAGE
    FILE_FORMAT = EXERCISE_DB.PUBLIC.EXE_FORMAT
    FILES = ('employees.csv')
    VALIDATION_MODE = RETURN_ERRORS;

COPY INTO EXERCISE_DB.PUBLIC.EMPLOYEES
FROM @EXERCISE_DB.PUBLIC.EXE_STAGE
    FILE_FORMAT = EXERCISE_DB.PUBLIC.EXE_FORMAT
    FILES = ('employees.csv')
    ON_ERROR = CONTINUE;