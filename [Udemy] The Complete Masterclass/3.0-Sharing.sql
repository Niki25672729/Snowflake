
/***************************************************************
 Share data (read-only) to another account, steps:
 1. Create share, ACCOUNTADMIN role or CREATE SHARE privileges required
    CREATE SHARE <share_name>;
 2. Grant privileges to share
    GRANT USAGE ON DATABASE <database_name> TO SHARE <share_name>;
    GRANT USAGE ON SCHEMA <database_name>.<schema_name> TO SHARE <share_name>;
    GRANT SELECT ON TABLE <database_name>.<schema_name>.<table_name> TO SHARE <share_name>;
    GRANT SELECT ON VIEW <database_name>.<schema_name>.<view_name> TO SHARE <share_name>;

    Need to grant reference usage if view uses tables from different database
    GRANT REFERENCE_USAGE ON DATABASE <refered_database_name> TO SHARE <share_name>;
 3. Add consumer account(s)
    ALTER SHARE <share_name> ADD ACCOUNT = <consumer_account>;
 4. Import share on consumer side, ACCOUNTADMIN role or IMPORT SHARE / CREATE DATABASE privileges required
    CREATE DATABASE <database_name> FROM SHARE <provider_account>.<share_name>;
 Above steps can be done via web portal

 Below entities can be shared:
 1. Tables
 2. External tables
 3. Secure views - best practice in case some secure data would be revealed
 4. Secure materialized views
 5. Secure UDFs
***************************************************************/



//=========================================//
// Provider
//=========================================//

// Prepare data
CREATE OR REPLACE DATABASE DATA_S;

LIST @MANAGE_DB.EXTERNAL_STAGES.AWS_STAGE;

CREATE OR REPLACE TABLE DATA_S.PUBLIC.ORDERS (
    ORDER_ID VARCHAR(30),
    AMOUNT INT,
    PROFIT INT,
    QUANTITY INT,
    CATEGORY VARCHAR(30),
    SUBCATEGORY VARCHAR(30)
);

COPY INTO DATA_S.PUBLIC.ORDERS
FROM @MANAGE_DB.EXTERNAL_STAGES.AWS_STAGE
FILE_FORMAT = MANAGE_DB.FILE_FORMATS.CSV_FORMAT
PATTERN = '.*OrderDetails.*';

CREATE OR REPLACE SECURE VIEW DATA_S.PUBLIC.ORDERS_VIEW AS
    SELECT
        ORDER_ID,
        AMOUNT,
        CATEGORY
    FROM 
        DATA_S.PUBLIC.ORDERS
    WHERE AMOUNT > 100;

// Create a share object
CREATE OR REPLACE SHARE ORDERS_SHARE;

// Grant privileges
// Grant usage on database (only one database for one share)
GRANT USAGE ON DATABASE DATA_S TO SHARE ORDERS_SHARE;
// Grant usage on schema
GRANT USAGE ON SCHEMA DATA_S.PUBLIC TO SHARE ORDERS_SHARE;
// Grant SELECT on table, suggest to use secure vuew instead of table/view directly
GRANT SELECT ON TABLE DATA_S.PUBLIC.ORDERS TO SHARE ORDERS_SHARE;
// Grant SELECT on secure view
GRANT SELECT ON VIEW DATA_S.PUBLIC.ORDERS_VIEW TO SHARE ORDERS_SHARE;
// Validate grants
SHOW GRANTS TO SHARE ORDERS_SHARE;

// Prepare secure view using different database
CREATE OR REPLACE SECURE VIEW DATA_S.PUBLIC.EMPLOYEES_VIEW AS
    SELECT
        t1.*
    FROM DATA_S.PUBLIC.EMPLOYEE t1
    INNER JOIN
        DEMO_DB.PUBLIC.EMPLOYEES2 t2
    ON t1.ID = t2.ID;

// Need to grant REFERENCE_USAGE before grant the select on view
GRANT REFERENCE_USAGE ON DATABASE DEMO_DB TO SHARE ORDERS_SHARE;
GRANT SELECT ON VIEW DATA_S.PUBLIC.EMPLOYEES_VIEW TO SHARE ORDERS_SHARE;

// Add consumer account
ALTER SHARE ORDERS_SHARE ADD ACCOUNT = <consumer_account>;



//=========================================//
// Consumer
//=========================================//

// Show all shares (consumers & providers)
SHOW SHARES;

// See details on share
DESC SHARE <provider_account>.ORDERS_SHARE;

// Create a database in consumer account using the share
CREATE DATABASE DATA_SHARE_DB FROM SHARE <provider_account>.ORDERS_SHARE;
// The icon on panel would be different, the souce of the database shows "Share"