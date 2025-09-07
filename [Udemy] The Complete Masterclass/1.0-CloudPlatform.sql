//=========================================//
// AWS
//=========================================//

// Need to create bucket on AWS S3 first and create a role with AmazonS3FullAccess
// Use ACCOUNTADMIN to create storage integration objects
CREATE OR REPLACE STORAGE INTEGRATION S3_INT
    TYPE = EXTERNAL_STAGE
    STORAGE_PROVIDER = S3
    ENABLED = TRUE
    STORAGE_AWS_ROLE_ARN = '<s3_role_arn>'
    STORAGE_ALLOWED_LOCATIONS = ('s3://<bucket_name>/<path>/');

// Descibe the integration object to provide access
// Copy STORAGE_AWS_IAM_USER_ARN and STORAGE_AWS_EXTERNAL_ID to AWS IAM role trust relationship
DESC STORAGE INTEGRATION S3_INT;

// Create stage object with storage integration
CREATE OR REPLACE STAGE MANAGE_DB.EXTERNAL_STAGES.AWS_STAGE
    URL = 's3://<bucket_name>/<path>/'
    STORAGE_INTEGRATION = S3_INT
    FILE_FORMAT = MANAGE_DB.FILE_FORMATS.CSV_FORMAT;



//=========================================//
// Microsoft Azure
//=========================================//

// Need to create container under Microsoft Azure storage account first
// Use ACCOUNTADMIN to create storage integration objects
CREATE OR REPLACE STORAGE INTEGRATION AZURE_INT
    TYPE = EXTERNAL_STAGE
    STORAGE_PROVIDER = AZURE
    ENABLED = TRUE
    AZURE_TENANT_ID = '<azure_tenant_id>'
    STORAGE_ALLOWED_LOCATIONS = ('azure://<azure_storage_account_name>.blob.core.windows.net/<container_name>/');

// Descibe the integration object to provide access
// Copy AZURE_CONSENT_URL to browser and granting permission
// Add the permission name (or AZURE_MULTI_TENANT_APP_NAME in storage integration description) into IAM container role member under Microsoft Azure account
DESC STORAGE INTEGRATION AZURE_INT;

// Create stage object with storage integration
CREATE OR REPLACE STAGE MANAGE_DB.EXTERNAL_STAGES.AZURE_STAGE
    URL = 'azure://<azure_storage_account_name>.blob.core.windows.net/<container_name>/'
    STORAGE_INTEGRATION = AZURE_INT
    FILE_FORMAT = MANAGE_DB.FILE_FORMATS.CSV_FORMAT;



//=========================================//
// GCP
//=========================================//

// Need to create bucket on GCP first
// Use ACCOUNTADMIN to create storage integration objects
CREATE OR REPLACE STORAGE INTEGRATION GCP_INT
    TYPE = EXTERNAL_STAGE
    STORAGE_PROVIDER = GCS
    ENABLED = TRUE
    AZURE_TENANT_ID = '<azure_tenant_id>'
    STORAGE_ALLOWED_LOCATIONS = ('gcs://<gcs_bucket_name>/<path>/');

// Descibe the integration object to provide access
// Add STORAGE_GCP_SERVICE_ACCOUNT to principals and select "cloud storage" as role in bucket permission
DESC STORAGE INTEGRATION GCP_INT;

// Create stage object with storage integration
CREATE OR REPLACE STAGE MANAGE_DB.EXTERNAL_STAGES.GCP_STAGE
    URL = 'gcs://<gcs_bucket_name>/<path>/'
    STORAGE_INTEGRATION = GCP_INT
    FILE_FORMAT = MANAGE_DB.FILE_FORMATS.CSV_FORMAT;

// Unload data into GCP (would be compressed)
COPY INTO @MANAGE_DB.EXTERNAL_STAGES.GCP_STAGE
FROM <table_name>;