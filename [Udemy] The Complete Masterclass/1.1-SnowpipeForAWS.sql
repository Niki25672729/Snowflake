/***************************************************************
 Snowpipe for real-time data streaming, steps:
 1. Prepare integration, table, format, and stage
 2. Varify all objexts work with data
 3. Create pipe
    CREATE OR REPLACE PIPE <pipe_name>
        AUTO_INGEST = TRUE
    AS
        COPY INTO <table_name>
        FROM @<external_stage_name>;
 4. Go to AWS and set up event notification
***************************************************************/



//=========================================//
// Build
//=========================================//

CREATE OR REPLACE TABLE DEMO_DB.PUBLIC.EMPLOYEES (
    ID INT,
    FIRST_NAME STRING,
    LAST_NAME STRING,
    EMAIL STRING,
    LOCATION STRING,
    DEPARTMENT STRING
);

CREATE OR REPLACE FILE FORMAT MANAGE_DB.FILE_FORMATS.CSV_FORMAT
    TYPE = CSV
    FIELD_DELIMITER = ','
    SKIP_HEADER = 1
    NULL_IF = ('NULL', 'null')
    EMPTY_FIELD_AS_NULL = TRUE;

CREATE OR REPLACE STAGE MANAGE_DB.EXTERNAL_STAGES.AWS_STAGE_PIPE
    URL = 's3://<bucket_name>/snowpipe'
    STORAGE_INTEGRATION = S3_INT
    FILE_FORMAT = MANAGE_DB.FILE_FORMATS.CSV_FORMAT;

LIST @MANAGE_DB.EXTERNAL_STAGES.AWS_STAGE_PIPE;

// Test stage to make sure everything works before set up pipe
COPY INTO DEMO_DB.PUBLIC.EMPLOYEES
FROM @MANAGE_DB.EXTERNAL_STAGES.AWS_STAGE_PIPE;

SELECT * FROM DEMO_DB.PUBLIC.EMPLOYEES;

// Create schema in MANAGE_DB to keep thing organized
CREATE SCHEMA MANAGE_DB.PIPES;

// Define pipe
// Snowflake will use their own warehouse for the pipe objects
CREATE OR REPLACE PIPE MANAGE_DB.PIPES.EMPLOYEE_PIPE
    AUTO_INGEST = TRUE
AS
    COPY INTO DEMO_DB.PUBLIC.EMPLOYEES
    FROM @MANAGE_DB.EXTERNAL_STAGES.AWS_STAGE_PIPE;

SELECT COUNT(*) FROM DEMO_DB.PUBLIC.EMPLOYEES;

// Create event notification via AWS bucket -> Properties -> Event notifications
// Copy notification_channel to SQS queue
DESC PIPE MANAGE_DB.PIPES.EMPLOYEE_PIPE;

// Adding new file into S3 bucket and row count should change after few seconds
SELECT COUNT(*) FROM DEMO_DB.PUBLIC.EMPLOYEES;



//=========================================//
// Manage
//=========================================//

// Ingest data to another table
CREATE OR REPLACE TABLE DEMO_DB.PUBLIC.EMPLOYEES2 (
    ID INT,
    FIRST_NAME STRING,
    LAST_NAME STRING,
    EMAIL STRING,
    LOCATION STRING,
    DEPARTMENT STRING
);

// Need to pause pipe before changing it
ALTER PIPE MANAGE_DB.PIPES.EMPLOYEE_PIPE
SET PIPE_EXECUTION_PAUSED = TRUE;

// Varify pipe is paused and pendingFileCount is 0
SELECT SYSTEM$PIPE_STATUS('EMPLOYEE_PIPE');

// Recreate the pipe
CREATE OR REPLACE PIPE MANAGE_DB.PIPES.EMPLOYEE_PIPE
    AUTO_INGEST = TRUE
AS
    COPY INTO DEMO_DB.PUBLIC.EMPLOYEES2
    FROM @MANAGE_DB.EXTERNAL_STAGES.AWS_STAGE_PIPE;

// Medadata still keeps the same as before recreating
ALTER PIPE MANAGE_DB.PIPES.EMPLOYEE_PIPE REFRESH;

// Manaully loading data in case
COPY INTO DEMO_DB.PUBLIC.EMPLOYEES2
FROM @MANAGE_DB.EXTERNAL_STAGES.AWS_STAGE_PIPE;
SELECT * FROM DEMO_DB.PUBLIC.EMPLOYEES2;

// Resume pipe
ALTER PIPE MANAGE_DB.PIPES.EMPLOYEE_PIPE
SET PIPE_EXECUTION_PAUSED = FALSE;

// Describe all basic information
DESC PIPE MANAGE_DB.PIPES.EMPLOYEE_PIPE;

// Show all pipes in plural
SHOW PIPES;

// Show pipes with filters
SHOW PIPES LIKE '%EMPLOYEE%';
SHOW PIPES IN SCHEMA MANAGE_DB.PIPES;
SHOW PIPES IN DATABASE MANAGE_DB;
SHOW PIPES LIKE '%EMPLOYEE%' IN DATABASE MANAGE_DB;



//=========================================//
// Debug
//=========================================//

// Check what files were sent through the pipe
ALTER PIPE MANAGE_DB.PIPES.EMPLOYEE_PIPE REFRESH;

// Validate whether the pipe is actually working
SELECT SYSTEM$PIPE_STATUS('EMPLOYEE_PIPE');

// Snowpipe error message
SELECT * FROM TABLE(VALIDATE_PIPE_LOAD(
    PIPE_NAME => 'MANAGE_DB.PIPES.EMPLOYEE_PIPE',
    START_TIME => DATEADD(HOUR, -2, CURRENT_TIMESTAMP())
));

// The table functions in INFORMATION_SCHEMA can be used to return account-level usage and historical information
SELECT * FROM TABLE(INFORMATION_SCHEMA.COPY_HISTORY(
    TABLE_NAME => 'DEMO_DB.PUBLIC.EMPLOYEES2',
    START_TIME => DATEADD(HOUR, -2, CURRENT_TIMESTAMP())
));