/***************************************************************
 Besides using FROM to copy whole data, we can also use:
 1. Column subset to only extract necessary columns
 2. SQL functions to tranfer data
 3. Increment to get default value
***************************************************************/



//=========================================//
// Example1: Column subset
//=========================================//

CREATE OR REPLACE TABLE DEMO_DB.PUBLIC.ORDERS_EX (
    ORDER_ID VARCHAR(30),
    AMOUNT INT
);

COPY INTO DEMO_DB.PUBLIC.ORDERS_EX
FROM
    (
        select
            s.$1,
            s.$2
        from
            @MANAGE_DB.EXTERNAL_STAGES.AWS_STAGE s
    )
    FILE_FORAMT = (type = csv field_delimiter = ',' skip_header = 1)
    FILES = ('OrderDetails.csv');
// $ means column index
// Use lower letters select/from for readability

SELECT TOP 100 *
FROM DEMO_DB.PUBLIC.ORDERS_EX;


CREATE OR REPLACE TABLE DEMO_DB.PUBLIC.ORDERS_EX (
    ORDER_ID VARCHAR(30),
    AMOUNT INT,
    PROFIT INT,
    PROFITABLE_FLAG VARCHAR(15)
);

// The column order is important
COPY INTO DEMO_DB.PUBLIC.ORDERS_EX (ORDER_ID, PROFIT)
FROM
    (
        select
            s.$1,
            s.$3
        from
            @MANAGE_DB.EXTERNAL_STAGES.AWS_STAGE s
    )
    FILE_FORMAT = (type = csv field_delimiter = ',' skip_header = 1)
    FILES = ('OrderDetails.csv');

SELECT TOP 100 *
FROM DEMO_DB.PUBLIC.ORDERS_EX;



//=========================================//
// Example2: SQL functions
//=========================================//

CREATE OR REPLACE TABLE DEMO_DB.PUBLIC.ORDERS_EX (
    ORDER_ID VARCHAR(30),
    AMOUNT INT,
    PROFIT INT,
    PROFITABLE_FLAG VARCHAR(15)
);

COPY INTO DEMO_DB.PUBLIC.ORDERS_EX
FROM
    (
        select
            s.$1,
            s.$2,
            s.$3,
            CASE
                WHEN CAST(S.$3 as int) < 0 THEN 'not profitable'
                ELSE 'profitable'
            END
        from
            @MANAGE_DB.EXTERNAL_STAGES.AWS_STAGE s
    )
    FILE_FORMAT = (type = csv field_delimiter = ',' skip_header = 1)
    FILES = ('OrderDetails.csv');
// Only few SQL functions work in Snowflake, check https://docs.snowflake.com/en/user-guide/data-load-transform#supported-functions

SELECT TOP 100 *
FROM DEMO_DB.PUBLIC.ORDERS_EX;


CREATE OR REPLACE TABLE DEMO_DB.PUBLIC.ORDERS_EX (
    ORDER_ID VARCHAR(30),
    AMOUNT INT,
    PROFIT INT,
    PROFITABLE_FLAG VARCHAR(15)
);

COPY INTO DEMO_DB.PUBLIC.ORDERS_EX
FROM
    (
        select
            s.$1,
            s.$2,
            s.$3,
            SUBSTRING(s.$5, 1, 5)
        from
            @MANAGE_DB.EXTERNAL_STAGES.AWS_STAGE s
    )
    FILE_FORMAT = (type = csv field_delimiter = ',' skip_header = 1)
    FILES = ('OrderDetails.csv');

SELECT TOP 100 *
FROM DEMO_DB.PUBLIC.ORDERS_EX;



//=========================================//
// Example3: Table auto increment
//=========================================//

CREATE OR REPLACE TABLE DEMO_DB.PUBLIC.ORDERS_EX (
    ORDER_ID NUMBER autoincrement start 1 increment 1,
    AMOUNT INT,
    PROFIT INT,
    PROFITABLE_FLAG VARCHAR(15)
);
// NUMBER(p, s), same as DECIMAL or NUMERIC, default is NUMBER(38,0)
// - p: precision (total digits, max 38)
// - s: scale (digits after the decimal point)

COPY INTO DEMO_DB.PUBLIC.ORDERS_EX (AMOUNT, PROFIT)
FROM
    (
        select
            s.$2,
            s.$3
        from
            @MANAGE_DB.EXTERNAL_STAGES.AWS_STAGE s
    )
    FILE_FORMAT = (type = csv field_delimiter = ',' skip_header = 1)
    FILES = ('OrderDetails.csv');

SELECT *
FROM DEMO_DB.PUBLIC.ORDERS_EX
WHERE ORDER_ID < 15;