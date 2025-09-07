/***************************************************************
 Share all tables instead of granting select one by one
 GRANT SELECT ON ALL TABLES IN DATABASE/SCHEMA <database_name>/<schema_name> TO SHARE <share_name>;
***************************************************************/



//=========================================//
// Prepare share
//=========================================//

// Create one more table
CREATE OR REPLACE TABLE DATA_S.PUBLIC.EMPLOYEE
CLONE DEMO_DB.PUBLIC.EMPLOYEES;

SHOW SHARES;

// Create a new share that share all schema
CREATE OR REPLACE SHARE COMPLETE_SCHEMA_SHARE;

// Grant usage
GRANT USAGE ON DATABASE DATA_S TO SHARE COMPLETE_SCHEMA_SHARE;
GRANT USAGE ON SCHEMA DATA_S.PUBLIC TO SHARE COMPLETE_SCHEMA_SHARE;

// Grant select on all tables, below two statements are similar
GRANT SELECT ON ALL TABLES IN SCHEMA DATA_S.PUBLIC TO SHARE COMPLETE_SCHEMA_SHARE;
GRANT SELECT ON ALL TABLES IN DATABASE DATA_S TO SHARE COMPLETE_SCHEMA_SHARE;

// Validate grants
SHOW GRANTS TO SHARE COMPLETE_SCHEMA_SHARE;
DESC SHARE COMPLETE_SCHEMA_SHARE;

// Share the data
ALTER SHARE COMPLETE_SCHEMA_SHARE ADD ACCOUNT = <account_locator>;



//=========================================//
// Check sharing behaviors
//=========================================//

// Delete some rows (row count 2500 -> 820), consumer gets same result
DELETE FROM DATA_S.PUBLIC.ORDERS WHERE AMOUNT < 100;

// Create new table which should not be revealed to consumer
CREATE OR REPLACE TABLE DATA_S.PUBLIC.HR
CLONE DEMO_DB.PUBLIC.HR;