/***************************************************************
 Snowpipe for real-time data streaming, steps:
 1. Prepare integration, table, format, and stage
 2. Varify all objexts work with data
 3. Queue + Notification on Azure
 4. Notification integration
    CREATE OR REPLACE NOTIFICATION INTEGRATION SNOWPIPE_EVENT
        ENABLE = TRUE
        TYPE = QUEUE
        NOTIFICATION_PROVIDER = AZURE_STORAGE_QUEUE
        AZURE_STORAGE_QUEUE_PRIMARY_URI = '<storage_queue_url>'
        AZURE_TENANT_ID = '<azure_tenant_id>'
 3. Create pipe
    CREATE OR REPLACE PIPE <pipe_name>
        AUTO_INGEST = TRUE
        INTEGRATION <notigication_integration_name>
    AS
        COPY INTO <table_name>
        FROM @<external_stage_name>;
***************************************************************/

//=========================================//
// Build
//=========================================//

CREATE OR REPLACE TABLE DEMO_DB.PUBLIC.HAPPINESS (
    COUNTRY_NAME VARCHAR,
    REGIONAL_INDICATOR VARCHAR,
    LADDER_SCORE NUMBER(4,3),
    STANDARD_ERROR NUMBER(4,3),
    UPPERWHISKER NUMBER(4,3),
    LOWERWHISKER NUMBER(4,3),
    LOGGED_GDP NUMBER(5,3),
    SOCIAL_SUPPORT NUMBER(4,3),
    HEALTHY_LIFE_EXPECTANCY NUMBER(5,3),
    FREEDOM_TO_MAKE_LIFE_CHOICES NUMBER(4,3),
    GENEROSITY NUMBER(4,3),
    PERCEPTIONS_OF_CORRUPTION NUMBER(4,3),
    LADDER_SCORE_IN_DYSTOPIA NUMBER(4,3),
    EXPLAINED_BY_LOG_GPD_PER_CAPITA NUMBER(4,3),
    EXPLAINED_BY_SOCIAL_SUPPORT NUMBER(4,3),
    EXPLAINED_BY_HEALTHY_LIFE_EXPECTANCY NUMBER(4,3),
    EXPLAINED_BY_FREEDOM_TO_MAKE_LIFE_CHOICES NUMBER(4,3),
    EXPLAINED_BY_GENEROSITY NUMBER(4,3),
    EXPLAINED_BY_PERCEPTIONS_OF_CORRUPTION NUMBER(4,3),
    DYSTOPIA_RESIDUAL NUMBER(4,3)
);

CREATE OR REPLACE FILE FORMAT MANAGE_DB.FILE_FORMATS.CSV_FORMAT
    TYPE = CSV
    FIELD_DELIMITER = ','
    SKIP_HEADER = 1
    NULL_IF = ('NULL', 'null')
    EMPTY_FIELD_AS_NULL = TRUE;

CREATE OR REPLACE STAGE MANAGE_DB.EXTERNAL_STAGES.AZURE_STAGE_PIPE
    URL = 'azure://<azure_storage_account_name>.blob.core.windows.net/snowpipe'
    STORAGE_INTEGRATION = AZURE_INT
    FILE_FORMAT = MANAGE_DB.FILE_FORMATS.CSV_FORMAT;

LIST @MANAGE_DB.EXTERNAL_STAGES.AZURE_STAGE_PIPE;

// Go to Azure Storage Account -> Queues to create a queue
// Go to Azure Storage Account -> Events to create event
// Set EventTypes = Blob Created, Endpoint Type = Storage Queues, Endpoint = the queue we just created
// May need to create subscription first
// Create notification integration
CREATE OR REPLACE NOTIFICATION INTEGRATION SNOWPIPE_EVENT
    ENABLE = TRUE
    TYPE = QUEUE
    NOTIFICATION_PROVIDER = AZURE_STORAGE_QUEUE
    AZURE_STORAGE_QUEUE_PRIMARY_URI = '<storage_queue_url>'
    AZURE_TENANT_ID = '<azure_tenant_id>'

// Register notification integration with Azure storage account and grant permission
// Open AZURE_CONSENT_URL with browser to grant permission and remember the permission name
DESC NOTIFICATION INTEGRATION SNOWPIPE_EVENT;
// Go to Azure Storage Account -> Access Control (IAM) -> create a role with Storage Queue Data Contributor (need read and delete)

// Validate data
SELECT 
    $1,
    $2,
    $3,
    $4,
    $5,
    $6,
    $7,
    $8,
    $9,
    $10,
    $11,
    $12,
    $13,
    $14,
    $15,
    $16,
    $17,
    $18,
    $19,
    $20
FROM @MANAGE_DB.EXTERNAL_STAGES.AZURE_STAGE_PIPE;

COPY INTO DEMO_DB.PUBLIC.HAPPINESS
FROM @MANAGE_DB.EXTERNAL_STAGES.AZURE_STAGE_PIPE;

SELECT * FROM DEMO_DB.PUBLIC.HAPPINESS;

// Drop the table, delete the file and dequeue on Azure for preparing the pipe
TRUNCATE TABLE DEMO_DB.PUBLIC.HAPPINESS;

// Create pipe
CREATE PIPE MANAGE_DB.PIPES.HAPPINESS_PIPE
  AUTO_INGEST = TRUE
  INTEGRATION = 'SNOWPIPE_EVENT'
AS
    COPY INTO DEMO_DB.PUBLIC.HAPPINESS
    FROM @MANAGE_DB.EXTERNAL_STAGES.AZURE_STAGE_PIPE;



//=========================================//
// Manage
//=========================================//

// Check what files were sent through the pipe
ALTER PIPE MANAGE_DB.PIPES.HAPPINESS_PIPE REFRESH;

// Pipe status
SELECT SYSTEM$PIPE_STATUS('HAPPINESS_PIPE');

// Describe all basic information
DESC PIPE MANAGE_DB.PIPES.HAPPINESS_PIPE;

// Show all pipes in plural
SHOW PIPES;

// Show pipes with filters
SHOW PIPES LIKE '%HAPPINESS%';
SHOW PIPES IN SCHEMA MANAGE_DB.PIPES;
SHOW PIPES IN DATABASE MANAGE_DB;
SHOW PIPES LIKE '%HAPPINESS%' IN DATABASE MANAGE_DB;



//=========================================//
// Debug
//=========================================//

// Check what files were sent through the pipe
ALTER PIPE MANAGE_DB.PIPES.HAPPINESS_PIPE REFRESH;

// Validate whether the pipe is actually working
SELECT SYSTEM$PIPE_STATUS('HAPPINESS_PIPE');

// Snowpipe error message
SELECT * FROM TABLE(VALIDATE_PIPE_LOAD(
    PIPE_NAME => 'MANAGE_DB.PIPES.HAPPINESS_PIPE',
    START_TIME => DATEADD(HOUR, -2, CURRENT_TIMESTAMP())
));

// The table functions in INFORMATION_SCHEMA can be used to return account-level usage and historical information
SELECT * FROM TABLE(INFORMATION_SCHEMA.COPY_HISTORY(
    TABLE_NAME => 'DEMO_DB.PUBLIC.EMPLOYEES2',
    START_TIME => DATEADD(HOUR, -2, CURRENT_TIMESTAMP())
));