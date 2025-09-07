//=========================================//
// Load raw data
//=========================================//

// Prepare stage and file format
CREATE OR REPLACE FILE FORMAT MANAGE_DB.FILE_FORMATS.PARQUET_FORMAT
    TYPE = PARQUET;

// Note that Snowflake suggests to always use file format in copy statement and not in stage creation
CREATE OR REPLACE STAGE MANAGE_DB.EXTERNAL_STAGES.PARQUET_STAGE
    URL = 's3://snowflakeparquetdemo/'
    FILE_FORMAT = MANAGE_DB.FILE_FORMATS.PARQUET_FORMAT;

SELECT * 
FROM @MANAGE_DB.EXTERNAL_STAGES.PARQUET_STAGE;



//=========================================//
// Extract informations
//=========================================//

SELECT
    $1:__index_level_0__::INT AS INDEX_LEVEL,
    $1:cat_id::VARCHAR(50) AS CATEGORY,
    DATE($1:d::INT) AS DATADATE, // Using DATE to transfer unix time to date
    $1:dept_id::VARCHAR(50) AS DEPT_ID,
    $1:id::VARCHAR(50) AS ID,
    $1:item_id::VARCHAR(50) AS ITEM_ID,
    $1:state_id::VARCHAR(50) AS STAT_ID,
    $1:store_id::VARCHAR(50) AS STORE_ID,
    $1:value::INT AS VALUE,
    // Adding metadata
    METADATA$FILENAME AS FILENAME,
    METADATA$FILE_ROW_NUMBER AS ROWNUMBER,
    TO_TIMESTAMP_NTZ(CURRENT_TIMESTAMP()) AS LOADTIME
FROM @MANAGE_DB.EXTERNAL_STAGES.PARQUET_STAGE;

CREATE OR REPLACE TABLE DEMO_DB.PUBLIC.DAILY_SALES_ITEM AS
SELECT
    $1:__index_level_0__::INT AS INDEX_LEVEL,
    $1:cat_id::VARCHAR(50) AS CATEGORY,
    DATE($1:d::INT) AS DATADATE, // Using DATE to transfer unix time to date
    $1:dept_id::VARCHAR(50) AS DEPT_ID,
    $1:id::VARCHAR(50) AS ID,
    $1:item_id::VARCHAR(50) AS ITEM_ID,
    $1:state_id::VARCHAR(50) AS STAT_ID,
    $1:store_id::VARCHAR(50) AS STORE_ID,
    $1:value::INT AS VALUE,
    // Adding metadata from stage
    METADATA$FILENAME AS FILENAME,
    METADATA$FILE_ROW_NUMBER AS ROWNUMBER,
    TO_TIMESTAMP_NTZ(CURRENT_TIMESTAMP()) AS LOADTIME
FROM @MANAGE_DB.EXTERNAL_STAGES.PARQUET_STAGE;

SELECT * FROM DEMO_DB.PUBLIC.DAILY_SALES_ITEM;