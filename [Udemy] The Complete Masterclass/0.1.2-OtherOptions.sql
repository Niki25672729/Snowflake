/***************************************************************
 Other copy options:
 1. SIZE_LIMIT: specify maximum size (in bytes) when loading, at least one file will be loaded
 2. RETURN_FAILED_ONLY: whether to return only failed-loaded files in result (for successful-loaded files show in '-')
 3. TRUNCATECOLUMNS: whether to truncate string that exceed the column length
 4. FORCE: whether to load the files even they have been already loaded before and have not changed
***************************************************************/



//=========================================//
// SIZE_LIMIT
//=========================================//

CREATE OR REPLACE STAGE MANAGE_DB.EXTERNAL_STAGES.AWS_STAGE_COPY
    URL='s3://snowflakebucket-copyoption/size/';

LIST @MANAGE_DB.EXTERNAL_STAGES.AWS_STAGE_COPY;

CREATE OR REPLACE TABLE DEMO_DB.PUBLIC.ORDERS (
    ORDER_ID VARCHAR(30),
    AMOUNT INT,
    PROFIT INT,
    QUANTITY INT,
    CATEGORY VARCHAR(30),
    SUBCATEGORY VARCHAR(30)
);

// Use SIZE_LIMIT, only the first file will be loaded (with all rows)
COPY INTO DEMO_DB.PUBLIC.ORDERS
FROM @MANAGE_DB.EXTERNAL_STAGES.AWS_STAGE_COPY
    FILE_FORMAT = MANAGE_DB.FILE_FORMATS.CSV_FORMAT
    PATTERN = '.*Order.*'
    SIZE_LIMIT = 50000;



//=========================================//
// RETURN_FAILED_ONLY
//=========================================//

CREATE OR REPLACE STAGE MANAGE_DB.EXTERNAL_STAGES.AWS_STAGE_COPY
    URL='s3://snowflakebucket-copyoption/returnfailed/';

LIST @MANAGE_DB.EXTERNAL_STAGES.AWS_STAGE_COPY;

CREATE OR REPLACE TABLE DEMO_DB.PUBLIC.ORDERS (
    ORDER_ID VARCHAR(30),
    AMOUNT INT,
    PROFIT INT,
    QUANTITY INT,
    CATEGORY VARCHAR(30),
    SUBCATEGORY VARCHAR(30)
);

// Use RETURN_FAILED_ONLY with ON_ERROR = CONTINUE (default is FALSE)
// If don't use ON_ERROR = CONTINUE then the result is same as RETURN_FAILED_ONLY = FALSE (since the loading failed)
COPY INTO DEMO_DB.PUBLIC.ORDERS
FROM @MANAGE_DB.EXTERNAL_STAGES.AWS_STAGE_COPY
    FILE_FORMAT = MANAGE_DB.FILE_FORMATS.CSV_FORMAT
    PATTERN = '.*Order.*'
    ON_ERROR = CONTINUE
    RETURN_FAILED_ONLY = TRUE;



//=========================================//
// TRUNCATECOLUMNS
//=========================================//

CREATE OR REPLACE STAGE MANAGE_DB.EXTERNAL_STAGES.AWS_STAGE_COPY
    URL='s3://snowflakebucket-copyoption/size/';

CREATE OR REPLACE TABLE DEMO_DB.PUBLIC.ORDERS (
    ORDER_ID VARCHAR(30),
    AMOUNT INT,
    PROFIT INT,
    QUANTITY INT,
    CATEGORY VARCHAR(5),
    SUBCATEGORY VARCHAR(30)
);

// Error occurs if set CATEGORY to VARCHAR(5)
COPY INTO DEMO_DB.PUBLIC.ORDERS
FROM @MANAGE_DB.EXTERNAL_STAGES.AWS_STAGE_COPY
    FILE_FORMAT = MANAGE_DB.FILE_FORMATS.CSV_FORMAT
    PATTERN = '.*Order.*';

// Use TRUNCATECOLUMNS (default is FALSE)
COPY INTO DEMO_DB.PUBLIC.ORDERS
FROM @MANAGE_DB.EXTERNAL_STAGES.AWS_STAGE_COPY
    FILE_FORMAT = MANAGE_DB.FILE_FORMATS.CSV_FORMAT
    PATTERN = '.*Order.*'
    TRUNCATECOLUMNS = TRUE;

// Check the column CATEGORY
SELECT * FROM DEMO_DB.PUBLIC.ORDERS;



//=========================================//
// FORCE
//=========================================//

CREATE OR REPLACE TABLE DEMO_DB.PUBLIC.ORDERS (
    ORDER_ID VARCHAR(30),
    AMOUNT INT,
    PROFIT INT,
    QUANTITY INT,
    CATEGORY VARCHAR(30),
    SUBCATEGORY VARCHAR(30)
);

// Nothing will be loaded if execute this statement more than once
COPY INTO DEMO_DB.PUBLIC.ORDERS
FROM @MANAGE_DB.EXTERNAL_STAGES.AWS_STAGE_COPY
    FILE_FORMAT = MANAGE_DB.FILE_FORMATS.CSV_FORMAT
    PATTERN = '.*Order.*';

// Use FORCE (default is FALSE)
COPY INTO DEMO_DB.PUBLIC.ORDERS
FROM @MANAGE_DB.EXTERNAL_STAGES.AWS_STAGE_COPY
    FILE_FORMAT = MANAGE_DB.FILE_FORMATS.CSV_FORMAT
    PATTERN = '.*Order.*'
    FORCE = TRUE;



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
    URL = 's3://snowflake-assignments-mc/copyoptions/example2/';
LIST @EXERCISE_DB.PUBLIC.EXE_STAGE;

CREATE OR REPLACE FILE FORMAT EXERCISE_DB.PUBLIC.EXE_FORMAT
    TYPE = CSV
    FIELD_DELIMITER = ','
    SKIP_HEADER = 1;

COPY INTO EXERCISE_DB.PUBLIC.EMPLOYEES
FROM @EXERCISE_DB.PUBLIC.EXE_STAGE
    FILE_FORMAT = EXERCISE_DB.PUBLIC.EXE_FORMAT
    FILES = ('employees_error.csv')
    VALIDATION_MODE = RETURN_ERRORS;

COPY INTO EXERCISE_DB.PUBLIC.EMPLOYEES
FROM @EXERCISE_DB.PUBLIC.EXE_STAGE
    FILE_FORMAT = EXERCISE_DB.PUBLIC.EXE_FORMAT
    FILES = ('employees_error.csv')
    TRUNCATECOLUMNS = TRUE;