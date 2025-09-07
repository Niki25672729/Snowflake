/***************************************************************
 COPY INTO <table_name>
 FROM <external_stage_name>
 {
     FILES = ('<file_name_1>', ...) |
     PATTERN = '<regex_pattern>'
 }
 FILE_FORMAT = <file_format_name>
 [ copyOptions ::=
     ON_ERROR = { ABORT_STATEMENT | CONTINUE | SKIP_FILE_<limit> }
     SIZE_LIMIT = <num>
     RETURN_FAILED_ONLY = { TRUE | FALSE }
     TRUNCATECOLUMNS = { TRUE | FALSE }
     FORCE = { TRUE | FALSE }
 ]
 [ VALIDATION_MODE = { RETURN_<n>_ROWS | RETURN_ERRORS } ];
***************************************************************/

// List files contained in stage
LIST @MANAGE_DB.EXTERNAL_STAGES.AWS_STAGE;

CREATE OR REPLACE TABLE DEMO_DB.PUBLIC.ORDERS (
    ORDER_ID VARCHAR(30),
    AMOUNT INT,
    PROFIT INT,
    QUANTITY INT,
    CATEGORY VARCHAR(30),
    SUBCATEGORY VARCHAR(30)
);



//=========================================//
// COPY command with specified file(s)
//=========================================//

COPY INTO DEMO_DB.PUBLIC.ORDERS
FROM @MANAGE_DB.EXTERNAL_STAGES.AWS_STAGE
FILE_FORMAT = (type=csv field_delimiter=',' skip_header=1)
FILES = ('OrderDetails.csv');



//=========================================//
// COPY command with pattern for file names
//=========================================//

COPY INTO DEMO_DB.PUBLIC.ORDERS
FROM @MANAGE_DB.EXTERNAL_STAGES.AWS_STAGE
    FILE_FORMAT = (type=csv field_delimiter=',' skip_header=1)
    PATTERN = '.*OrderDetails.*';
// Note that Snowflake would collect metadata about loaded files and will skip them
// So the result here should be 0 files processed

// Use MANAGE_DB
USE DATABASE MANAGE_DB;
USE SCHEMA EXTERNAL_STAGES;
COPY INTO DEMO_DB.PUBLIC.ORDERS
FROM @AWS_STAGE
    FILE_FORMAT = (type=csv field_delimiter=',' skip_header=1)
    FILES = ('OrderDetails.csv');



//=========================================//
// Copy history
//=========================================//

SELECT * FROM DEMO_DB.INFORMATION_SCHEMA.LOAD_HISTORY;

// Global level, can check TABLE_ID in case there are multiple talbes with same name or be created several times
SELECT * FROM SNOWFLAKE.ACCOUNT_USAGE.LOAD_HISTORY
WHERE TABLE_NAME='ORDERS';

// Filter on specific date
SELECT * FROM SNOWFLAKE.ACCOUNT_USAGE.LOAD_HISTORY
WHERE LAST_LOAD_TIME >= DATEADD(days, -1, CURRENT_DATE());



//=========================================//
// Exercise
//=========================================//

USE DATABASE EXERCISE_DB;
CREATE OR REPLACE STAGE EXERCISE_DB.PUBLIC.AWS_STAGE
    URL = 's3://snowflake-assignments-mc/loadingdata/';

LIST @AWS_STAGE;

COPY INTO EXERCISE_DB.PUBLIC.CUSTOMERS
FROM @AWS_STAGE
    FILE_FORAMT = (type=csv field_delimiter=';' skip_header=1);