/***************************************************************  
 A materialized view is close to an auto-update cache table
 Only available for enterprise edition
 May cause bad user experience and high computing cost if the query is too complex and changes happen too frequently
 Snowfalke manages the cost for us in a serverless way
 CREATE OR REPLACE MATERIALIZED VIEW DEMO_DB.PUBLIC.ORDERS_MV
 AS <statement>;

 Below statements can't be used in materialized view:
 1. JOIN
 2. Some aggregation functions
 3. UDFs
 4. HAVING
 5. ORDER BY
 6. LIMIT

 Use cases:
 1. View (query) would take a long time and is used frequently
 2. Underlying table changes nit frequently and not on a regulr basis (ususally use task+stream in regular changing)
***************************************************************/



//=========================================//
// Materialized view
//=========================================//

ALTER SESSION
SET USE_CACHED_RESULT = FALSE;

CREATE OR REPLACE TABLE DEMO_DB.PUBLIC.ORDERS AS
SELECT *
FROM SNOWFLAKE_SAMPLE_DATA.TPCH_SF100.ORDERS;

SELECT *
FROM DEMO_DB.PUBLIC.ORDERS
LIMIT 100;

// Below statement takes 7.3s
SELECT
    YEAR(O_ORDERDATE) AS YEAR,
    MAX(O_COMMENT) AS MAX_COMMENT,
    MIN(O_COMMENT) AS MIN_COMMENT,
    MAX(O_CLERK) AS MAX_CLERK,
    MIN(O_CLERK) AS MIN_CLERK
FROM DEMO_DB.PUBLIC.ORDERS
GROUP BY YEAR(O_ORDERDATE)
ORDER BY YEAR(O_ORDERDATE);

// Create a materialized view
CREATE OR REPLACE MATERIALIZED VIEW DEMO_DB.PUBLIC.ORDERS_MV
AS
    SELECT
        YEAR(O_ORDERDATE) AS YEAR,
        MAX(O_COMMENT) AS MAX_COMMENT,
        MIN(O_COMMENT) AS MIN_COMMENT,
        MAX(O_CLERK) AS MAX_CLERK,
        MIN(O_CLERK) AS MIN_CLERK
    FROM DEMO_DB.PUBLIC.ORDERS
    GROUP BY YEAR(O_ORDERDATE);

// behaind_by is 0s now
SHOW MATERIALIZED VIEWS;

// Query view, only takes 628ms
SELECT *
FROM DEMO_DB.PUBLIC.ORDERS_MV
ORDER BY YEAR;

UPDATE DEMO_DB.PUBLIC.ORDERS
SET O_CLERK = 'KKClerk'
WHERE O_ORDERDATE = '1992-01-01';

// Query view, only takes 727ms
SELECT *
FROM DEMO_DB.PUBLIC.ORDERS_MV
ORDER BY YEAR;

// Check credits
SELECT *
FROM TABLE(INFORMATION_SCHEMA.MATERIALIZED_VIEW_REFRESH_HISTORY(
    DATE_RANGE_START => '2025-09-03 17:49:09.580 -0700'
));



//=========================================//
// Exercise
//=========================================//

// 7.4s
SELECT 
    AVG(PS_SUPPLYCOST) AS PS_SUPPLYCOST_AVG,
    AVG(PS_AVAILQTY) AS PS_AVAILQTY_AVG,
    MAX(PS_COMMENT) AS PS_COMMENT_MAX
FROM SNOWFLAKE_SAMPLE_DATA.TPCH_SF100.PARTSUPP;

CREATE OR REPLACE MATERIALIZED VIEW DEMO_DB.PUBLIC.PARTS
AS
    SELECT 
        AVG(PS_SUPPLYCOST) AS PS_SUPPLYCOST_AVG,
        AVG(PS_AVAILQTY) AS PS_AVAILQTY_AVG,
        MAX(PS_COMMENT) AS PS_COMMENT_MAX
    FROM SNOWFLAKE_SAMPLE_DATA.TPCH_SF100.PARTSUPP;

// 514ms
SELECT *
FROM DEMO_DB.PUBLIC.PARTS;