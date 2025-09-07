//=========================================//
// Load raw data
//=========================================//

// Prepare stage and file format
CREATE OR REPLACE STAGE MANAGE_DB.EXTERNAL_STAGES.JSON_STAGE
    URL = 's3://bucketsnowflake-jsondemo/';

CREATE OR REPLACE FILE FORMAT MANAGE_DB.FILE_FORMATS.JSON_FORMAT
    TYPE = JSON;

// Create table for raw data
CREATE OR REPLACE TABLE DEMO_DB.PUBLIC.JSON_RAW (
    RAW_FILE VARIANT
);
// VARIANT is a special data type

COPY INTO DEMO_DB.PUBLIC.JSON_RAW
FROM @MANAGE_DB.EXTERNAL_STAGES.JSON_STAGE
    FILE_FORMAT = MANAGE_DB.FILE_FORMATS.JSON_FORMAT
    FILES = ('HR_data.json');

SELECT * FROM DEMO_DB.PUBLIC.JSON_RAW;



//=========================================//
// Extract informations
//=========================================//

// We can use column name directly, or positional column to get the data
// Note that using positional column in table
// Snowflake needs to internally transfer column into positional column first and then deserialize json
// which would cause extra computation and increase the execution time
// remember to use positional column for stage, and column for table
SELECT RAW_FILE:city FROM DEMO_DB.PUBLIC.JSON_RAW;
SELECT $1:city FROM DEMO_DB.PUBLIC.JSON_RAW;

// Transform scalar data
SELECT RAW_FILE:city::STRING as CITY FROM DEMO_DB.PUBLIC.JSON_RAW;

// Transform nested data
SELECT RAW_FILE:job.salary::INT AS SALARY FROM DEMO_DB.PUBLIC.JSON_RAW;

// Transform arrays
SELECT RAW_FILE:spoken_languages FROM DEMO_DB.PUBLIC.JSON_RAW;
SELECT ARRAY_SIZE(RAW_FILE:spoken_languages) FROM DEMO_DB.PUBLIC.JSON_RAW;

SELECT
    RAW_FILE:first_name::STRING AS FIRST_NAME,
    RAW_FILE:spoken_languages[0]::STRING AS FIRST_LANGUAGE
FROM DEMO_DB.PUBLIC.JSON_RAW;



//=========================================//
// Handle complex data type
//=========================================//

// Fixed approach, which is not good enough
SELECT
    RAW_FILE:id::INT AS ID,
    RAW_FILE:first_name::STRING AS FIRST_NAME,
    RAW_FILE:spoken_languages[0].language::STRING AS LANGUAGE_NAME,
    RAW_FILE:spoken_languages[0].level::STRING AS SPOKEN_LEVEL
FROM DEMO_DB.PUBLIC.JSON_RAW
UNION ALL
SELECT
    RAW_FILE:id::INT AS ID,
    RAW_FILE:first_name::STRING AS FIRST_NAME,
    RAW_FILE:spoken_languages[1].language::STRING AS LANGUAGE_NAME,
    RAW_FILE:spoken_languages[1].level::STRING AS SPOKEN_LEVEL
FROM DEMO_DB.PUBLIC.JSON_RAW
ORDER BY ID;

// Use FLATTEN function
SELECT
    RAW_FILE:id::INT AS ID,
    RAW_FILE:first_name::STRING AS FIRST_NAME,
    lang.*
FROM DEMO_DB.PUBLIC.JSON_RAW, TABLE(FLATTEN(RAW_FILE:spoken_languages)) lang;

CREATE OR REPLACE TABLE DEMO_DB.PUBLIC.HR AS
SELECT
    RAW_FILE:id::INT AS ID,
    RAW_FILE:first_name::STRING AS FIRST_NAME,
    lang.value:language::STRING AS LANGUAGE_NAME,
    lang.value:level::STRING AS SPOKEN_LEVEL
FROM DEMO_DB.PUBLIC.JSON_RAW, TABLE(FLATTEN(RAW_FILE:spoken_languages)) lang;

SELECT * FROM DEMO_DB.PUBLIC.HR;
DROP TABLE EXERCISE_DB.PUBLIC.HR;




//=========================================//
// Exercise
//=========================================//

CREATE OR REPLACE STAGE EXERCISE_DB.PUBLIC.EXE_STAGE
URL = 's3://snowflake-assignments-mc/unstructureddata/';
LIST @EXERCISE_DB.PUBLIC.EXE_STAGE;

CREATE OR REPLACE FILE FORMAT EXERCISE_DB.PUBLIC.EXE_FORMAT
TYPE = JSON;

CREATE OR REPLACE TABLE EXERCISE_DB.PUBLIC.JSON_RAW (
    Raw VARIANT
);

COPY INTO EXERCISE_DB.PUBLIC.JSON_RAW
FROM @EXERCISE_DB.PUBLIC.EXE_STAGE
FILE_FORMAT = EXERCISE_DB.PUBLIC.EXE_FORMAT
FILES = ('Jobskills.json');

SELECT * FROM EXERCISE_DB.PUBLIC.JSON_RAW;

SELECT
    RAW:first_name::STRING AS FIRST_NAME,
    RAW:last_name::STRING AS LAST_NAME,
    RAW:Skills::STRING AS SKILLS
FROM EXERCISE_DB.PUBLIC.JSON_RAW;

SELECT
    RAW:first_name::STRING AS FIRST_NAME,
    RAW:last_name::STRING AS LAST_NAME,
    RAW:Skills[0]::STRING AS SKILLS_1,
    RAW:Skills[1]::STRING AS SKILLS_2
FROM EXERCISE_DB.PUBLIC.JSON_RAW;

CREATE OR REPLACE TABLE EXERCISE_DB.PUBLIC.JOBSKILLS AS
SELECT
    RAW:first_name::STRING AS FIRST_NAME,
    RAW:last_name::STRING AS LAST_NAME,
    RAW:Skills[0]::STRING AS SKILLS_1,
    RAW:Skills[1]::STRING AS SKILLS_2
FROM EXERCISE_DB.PUBLIC.JSON_RAW;

SELECT * FROM EXERCISE_DB.PUBLIC.JOBSKILLS;