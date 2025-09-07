/***************************************************************
 Performance aspects:
 1. Dedicated virtual warehouses: seperate warehouses according to different workloads
    - Not too many warehouses to avoid underutilization
    - Regularlly review and refine classifications
 2. Scaling up/down: increase/decrease warehouse size
    - Changing virtual warehouse size depending on different work loads in different periods
    - For increased query complexity, not increased users
 3. Scaling out: add/remove virtual warehouses dynamically (via multi-clustering warehouse)
 4. Maximize cache usage: automatic caching can be maximized
    - Automatical process to speed up the queries
    - Results are cached in cloud services layer for 24hrs
    - There are some constraints for the query (https://docs.snowflake.com/en/user-guide/querying-persisted-results)
 5. Cluster keys: for large table (multiple terabytes) with high access and low update frequency
    CREATE TABLE <table_name> ... CLUSTER BY ({ <column_name_1>[ ,... ] | <expression> });
    ALTER TABLE <table_name> CLUSTER BY ({ <column_name_1>[ ,... ] | <expression> });
    ALTER TABLE <table_name> DROP CLUSTERING KEY;
    - Automatically mentained by Snowflake
    - Not alwaysideal and can hange over time
    - Can manually customize (choose the columns that appears in WHERE, JOIN)
    - Columns with appropriate amount of distinct values (not for each row has distinct value like id or only few distinct values)
    - The size for one partition should be column_name_1 > column_name_2 > ...
***************************************************************/



//=========================================//
// Dedicated virtual warehouses
//=========================================//

// Create warehouse using SYSADMIN
// For Data Scientists
CREATE WAREHOUSE DS_WH 
    WAREHOUSE_SIZE = 'SMALL'
    WAREHOUSE_TYPE = 'STANDARD' 
    AUTO_SUSPEND = 60 
    AUTO_RESUME = TRUE 
    MIN_CLUSTER_COUNT = 1 
    MAX_CLUSTER_COUNT = 1 
    SCALING_POLICY = 'STANDARD';

// FOR DBA
CREATE WAREHOUSE DBA_WH 
    WAREHOUSE_SIZE = 'XSMALL'
    WAREHOUSE_TYPE = 'STANDARD' 
    AUTO_SUSPEND = 60 
    AUTO_RESUME = TRUE 
    MIN_CLUSTER_COUNT = 1 
    MAX_CLUSTER_COUNT = 1 
    SCALING_POLICY = 'STANDARD';

// Create role for Data Scientists & DBAs
CREATE ROLE DATA_SCIENTIST;
GRANT USAGE ON WAREHOUSE DS_WH TO ROLE DATA_SCIENTIST;

CREATE ROLE DBA;
GRANT USAGE ON WAREHOUSE DBA_WH TO ROLE DBA;

// Set up users with roles
// Data Scientists
CREATE USER DS1
    PASSWORD = 'DS1'
    LOGIN_NAME = 'DS1'
    DEFAULT_ROLE='DATA_SCIENTIST'
    DEFAULT_WAREHOUSE = 'DS_WH' 
    MUST_CHANGE_PASSWORD = FALSE;
CREATE USER DS2
    PASSWORD = 'DS2'
    LOGIN_NAME = 'DS2'
    DEFAULT_ROLE='DATA_SCIENTIST'
    DEFAULT_WAREHOUSE = 'DS_WH'
    MUST_CHANGE_PASSWORD = FALSE;
CREATE USER DS3
    PASSWORD = 'DS3'
    LOGIN_NAME = 'DS3'
    DEFAULT_ROLE='DATA_SCIENTIST'
    DEFAULT_WAREHOUSE = 'DS_WH'
    MUST_CHANGE_PASSWORD = FALSE;

GRANT ROLE DATA_SCIENTIST TO USER DS1;
GRANT ROLE DATA_SCIENTIST TO USER DS2;
GRANT ROLE DATA_SCIENTIST TO USER DS3;

// DBAs
CREATE USER DBA1
    PASSWORD = 'DBA1'
    LOGIN_NAME = 'DBA1'
    DEFAULT_ROLE='DBA'
    DEFAULT_WAREHOUSE = 'DBA_WH'
    MUST_CHANGE_PASSWORD = FALSE;
CREATE USER DBA2
    PASSWORD = 'DBA2'
    LOGIN_NAME = 'DBA2'
    DEFAULT_ROLE='DBA'
    DEFAULT_WAREHOUSE = 'DBA_WH'
    MUST_CHANGE_PASSWORD = FALSE;

GRANT ROLE DBA TO USER DBA1;
GRANT ROLE DBA TO USER DBA2;

// Drop objects again
DROP USER DBA1;
DROP USER DBA2;

DROP USER DS1;
DROP USER DS2;
DROP USER DS3;

DROP ROLE DATA_SCIENTIST;
DROP ROLE DBA;

DROP WAREHOUSE DS_WH;
DROP WAREHOUSE DBA_WH;



//=========================================//
// Scaling up/down
//=========================================//

ALTER WAREHOUSE COMPUTE_WH
SET WAREHOUSE_SIZE = SMALL;

ALTER WAREHOUSE COMPUTE_WH
SET WAREHOUSE_SIZE = XSMALL;



//=========================================//
// Cluster keys
//=========================================//

CREATE OR REPLACE TABLE DEMO_DB.PUBLIC.ORDERS (
    ORDER_ID VARCHAR(30),
    AMOUNT INT,
    PROFIT INT,
    QUANTITY INT,
    CATEGORY VARCHAR(30),
    SUBCATEGORY VARCHAR(30)
);

COPY INTO DEMO_DB.PUBLIC.ORDERS
FROM @MANAGE_DB.EXTERNAL_STAGES.AWS_STAGE
    FILE_FORMAT = MANAGE_DB.FILE_FORMATS.CSV_FORMAT
    FILES = ('OrderDetails.csv');

// Create table without cluster key
CREATE OR REPLACE TABLE DEMO_DB.PUBLIC.ORDERS_CACHING (
    ORDER_ID VARCHAR(30),
    AMOUNT INT,
    PROFIT INT,
    QUANTITY INT,
    CATEGORY VARCHAR(30),
    SUBCATEGORY VARCHAR(30),
    DATADATE DATE
);

INSERT INTO DEMO_DB.PUBLIC.ORDERS_CACHING
SELECT
    t.*,
    DATE(UNIFORM(1500000000, 1700000000, RANDOM())) AS DATADATE
FROM DEMO_DB.PUBLIC.ORDERS t
    CROSS JOIN DEMO_DB.PUBLIC.ORDERS
    CROSS JOIN (select top 100 * from DEMO_DB.PUBLIC.ORDERS);

// Chechk query performance, takes 2.3s and 63/63 partitions are scaned
SELECT * FROM DEMO_DB.PUBLIC.ORDERS_CACHING WHERE DATADATE = '2021-09-10';

// Set cluster key
// Note that this is just a metadata operation
// Snowflake would process the data in backend and need to take a while after query shows complete
ALTER TABLE DEMO_DB.PUBLIC.ORDERS_CACHING CLUSTER BY (DATADATE);

// Chechk query performance, takes 1.1s and 3/70 partitions are scaned
SELECT * FROM DEMO_DB.PUBLIC.ORDERS_CACHING WHERE DATADATE = '2022-08-17';