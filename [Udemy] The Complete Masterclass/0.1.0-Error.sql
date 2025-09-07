/***************************************************************
 Turn on ON_ERROR option:
 1. ABORT_STATEMENT: abort whole statement when meet error (default)
 2. CONTINUE: skip the error line(s) and continue
 3. SKIP_FILE_<limit>: skip the file (which the number of error line reach the limitation)
 4. 'SKIP_FILE_<limit>%': skip the file (which the percentage of error line reach the limitation)
***************************************************************/

// Create new stage
CREATE OR REPLACE STAGE MANAGE_DB.EXTERNAL_STAGES.AWS_STAGE_ERR
    URL = 's3://bucketsnowflakes4';

LIST @MANAGE_DB.EXTERNAL_STAGES.AWS_STAGE_ERR;

CREATE OR REPLACE TABLE DEMO_DB.PUBLIC.ORDERS_EX (
    ORDER_ID VARCHAR(30),
    AMOUNT INT,
    PROFIT INT,
    QUANTITY INT,
    CATEGORY VARCHAR(30),
    SUBCATEGORY VARCHAR(30)
);

// Demonstrate error message
COPY INTO DEMO_DB.PUBLIC.ORDERS_EX
FROM @MANAGE_DB.EXTERNAL_STAGES.AWS_STAGE_ERR
    FILE_FORMAT = (type = csv field_delimiter = ',' skip_header = 1)
    FILES =('OrderDetails_error.csv');
// Show "Numeric value 'one thousand' is not recognized"

// Validate table is empty
SELECT TOP 10 *
FROM DEMO_DB.PUBLIC.ORDERS_EX;



//=========================================//
// Error handling using ON_ERROR = 'ABORT_STATEMENT' (default)
//=========================================//

COPY INTO DEMO_DB.PUBLIC.ORDERS_EX
FROM @MANAGE_DB.EXTERNAL_STAGES.AWS_STAGE_ERR
    FILE_FORAMT = (type = csv field_delimiter = ',' skip_header = 1)
    FILES =('OrderDetails_error.csv', 'OrderDetails_error2.csv')
    ON_ERROR = ABORT_STATEMENT;
// Even the error only occurs in first file, the second file still won't be copied

SELECT TOP 10 *
FROM DEMO_DB.PUBLIC.ORDERS_EX;



//=========================================//
// Error handling using ON_ERROR = CONTINUE
//=========================================//

COPY INTO DEMO_DB.PUBLIC.ORDERS_EX
FROM @MANAGE_DB.EXTERNAL_STAGES.AWS_STAGE_ERR
    FILE_FORAMT = (type = csv field_delimiter = ',' skip_header = 1)
    FILES =('OrderDetails_error.csv', 'OrderDetails_error2.csv')
    ON_ERROR = CONTINUE;

SELECT TOP 10 *
FROM DEMO_DB.PUBLIC.ORDERS_EX;

SELECT COUNT(*)
FROM DEMO_DB.PUBLIC.ORDERS_EX;

// Clean table
TRUNCATE TABLE DEMO_DB.PUBLIC.ORDERS_EX;



//=========================================//
// Error handling using ON_ERROR = SKIP_FILE
//=========================================//

COPY INTO DEMO_DB.PUBLIC.ORDERS_EX
FROM @MANAGE_DB.EXTERNAL_STAGES.AWS_STAGE_ERR
    FILE_FORAMT = (type = csv field_delimiter = ',' skip_header = 1)
    FILES =('OrderDetails_error.csv', 'OrderDetails_error2.csv')
    ON_ERROR = SKIP_FILE;

SELECT TOP 10 *
FROM DEMO_DB.PUBLIC.ORDERS_EX;

SELECT COUNT(*)
FROM DEMO_DB.PUBLIC.ORDERS_EX;

// Clean table
TRUNCATE TABLE DEMO_DB.PUBLIC.ORDERS_EX;



//=========================================//
// Error handling using ON_ERROR = SKIP_FILE_<limit>
//=========================================//

COPY INTO DEMO_DB.PUBLIC.ORDERS_EX
FROM @MANAGE_DB.EXTERNAL_STAGES.AWS_STAGE_ERR
    FILE_FORAMT = (type = csv field_delimiter = ',' skip_header = 1)
    FILES =('OrderDetails_error.csv', 'OrderDetails_error2.csv')
    ON_ERROR = SKIP_FILE_3;
// SKIP_FILE_2 works same as SKIP_FILE since the error count reaches limitation
// SKIP_FILE_3 works same as CONTINUE since the error count doesn't reach limitation
// Can set something like 'SKIP_FILE_10%''

SELECT TOP 10 *
FROM DEMO_DB.PUBLIC.ORDERS_EX;

SELECT COUNT(*)
FROM DEMO_DB.PUBLIC.ORDERS_EX;



//=========================================//
// Exercise
//=========================================//

CREATE OR REPLACE TABLE EXERCISE_DB.PUBLIC.CUSTOMERS (
    ID INT,
    first_name varchar,
    last_name varchar,
    email varchar,
    age int,
    city varchar
);

CREATE OR REPLACE STAGE EXERCISE_DB.PUBLIC.EXE_STAGE
    URL = s3://snowflake-assignments-mc/fileformat/;

LIST @EXERCISE_DB.PUBLIC.EXE_STAGE;

CREATE OR REPLACE FILE FORMAT EXERCISE_DB.PUBLIC.EXE_FORMAT
    TYPE=CSV,
    FIELD_DELIMITER='|',
    SKIP_HEADER=1;

COPY INTO EXERCISE_DB.PUBLIC.CUSTOMERS
FROM @EXERCISE_DB.PUBLIC.EXE_STAGE
    FILE_FORAMT = (FORMAT_NAME=EXERCISE_DB.PUBLIC.EXE_FORMAT)
    FILES = ('customers4.csv');