/***************************************************************
 Can create reader account for non-Snowflake user, which still belongs to provider account
 Can use below statement or create via web portal Manage -> Admin -> Accounts
 CREATE MANAGED ACCOUNT <reader_account_name>
 ADMIN_NAME = <reader_account_admin_name>,
 ADMIN_PASSWORD = '<reader_account_admin_password>',
 TYPE = READER;

 Note:
 - Become visible immedately once shared, including new added objects
 - Each account can share and consume
 - Virtual Private Edition doesn't allow sharing
 - Snowflake Marketplace: find & import third-party datasets
 - Data Exchange: private hub for sharing data, need to be enabled by reaching out to Snowflake Support and then invite members
***************************************************************/



//=========================================//
// Provider
//=========================================//

// Create reader account
CREATE MANAGED ACCOUNT EXTERNAL_USER_ACCOUNT
    ADMIN_NAME = EXTERNAL_USER,
    ADMIN_PASSWORD = 'DummyDummy0000',
    TYPE = READER;

// Use account_locator_url and information above to log in, account_locator to share the data
SHOW MANAGED ACCOUNTS;

// Share the data
ALTER SHARE ORDERS_SHARE ADD ACCOUNT = <account_locator>;



//=========================================//
// Consumer
//=========================================//

// Show all shares
SHOW SHARES;

// See details
DESC SHARE <provider_account>.ORDERS_SHARE;

CREATE WAREHOUSE COMPUTE_WH
WITH 
    WAREHOUSE_SIZE = XSMALL
    AUTO_SUSPEND = 60
    AUTO_RESUME = TRUE;

// Create a database in consumer account using the share
CREATE DATABASE DATA_SHARE_DB FROM SHARE <provider_account>.ORDERS_SHARE;

// Validate access
SELECT * FROM DATA_SHARE_DB.PUBLIC.ORDERS_VIEW;

// Create user under this reader account
CREATE USER SUPPORTTEAM
    PASSWORD = 'support0000';

// Grant usage on warehouse
GRANT USAGE ON WAREHOUSE COMPUTE_WH TO ROLE PUBLIC;

// Grant privileges on shared database for other roles
GRANT IMPORTED PRIVILEGES ON DATABASE DATA_SHARE_DB TO ROLE PUBLIC;