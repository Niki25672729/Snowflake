/***************************************************************
 Predefined objects
 1. Stage
    CREATE [ OR REPLACE ] STAGE <external_stage_name>
    URL = '<protocol>://<bucket>[/<path>/]'
    [ FILE_FORMAt = <file_format_name> ];

 2. File format
    CREATE [ OR REPLACE ] FILE FORMAT <file_format_name>
    [ TYPE = { CSV | JSON | AVRO | ORC | PARQUET | XML | CUSTOM } ]
    [ formatTypeOptions ];

 Extract data from stage direcly
 SELECT
     $1,
     ...
 FROM @<external_stage_name>
 [(FILE_FORMAT => '<file_format_name>', PATTERN => '<regex_pattern>')];
 Note:
 1. Don't neet single quotes for <file_format_name> if referencing a file format in the current namespace
 2. Don't need FILE_FORMAT if already describing the file format when creating stage
 3. For parquet stage can use * to get all columns direcly
***************************************************************/

// Database to manage stage objects, file formats etc.
// The name "MANAGE_DB" is the best practice for storing all adminitrative objects
CREATE OR REPLACE DATABASE MANAGE_DB;
CREATE OR REPLACE SCHEMA EXTERNAL_STAGES;
CREATE OR REPLACE SCHEMA FILE_FORMATS;



//=========================================//
// Create external stage
//=========================================//

// Shouldn't just hardcode credentials in worksheet
// Use storage integration object is a more secure way
CREATE OR REPLACE STAGE MANAGE_DB.EXTERNAL_STAGES.AWS_STAGE
    URL = 's3://bucketsnowflakes3/'
    CREDENTIALS = (aws_key_id='ABCD_DUMMY_ID' aws_secret_key='1234abcd_key');


// Description of external stage
DESC STAGE MANAGE_DB.EXTERNAL_STAGES.AWS_STAGE;
// There are file format or copy options in stage, but it is the best practice to seperate them
    
    
// Alter external stage   
ALTER STAGE AWS_STAGE
SET credentials=(aws_key_id='XYZ_DUMMY_ID' aws_secret_key='987xyz');
    
    
// Publicly accessible staging area doesn't need CREDENTIALS
CREATE OR REPLACE STAGE MANAGE_DB.EXTERNAL_STAGES.AWS_STAGE
    URL = 's3://bucketsnowflakes3/';

// List files in stage
// Use '@' to refer to external stage
LIST @AWS_STAGE;


//=========================================//
// Create file format object
//=========================================//

CREATE OR REPLACE FILE FORMAT MANAGE_DB.FILE_FORMATS.CSV_FORMAT;

// See properties of file format object
DESC FILE FORMAT MANAGE_DB.FILE_FORMATS.CSV_FORMAT;

ALTER FILE FORMAT MANAGE_DB.FILE_FORMATS.CSV_FORMAT
SET SKIP_HEADER = 1;

// Define properties on creation of file format object
CREATE OR REPLACE FILE FORMAT MANAGE_DB.FILE_FORMATS.CSV_FORMAT
    TYPE=JSON,
    TIME_FORMAT=AUTO;

// This won't work since different types have different options
ALTER FILE FORMAT MANAGE_DB.FILE_FORMATS.CSV_FORMAT
SET TYPE = CSV;



//=========================================//
// Start to ingest data
//=========================================//

SELECT
    $1,
    $2,
    $3
FROM @MANAGE_DB.EXTERNAL_STAGES.AWS_STAGE
(FILE_FORMAT => 'MANAGE_DB.FILE_FORMATS.CSV_FORMAT', PATTERN => 'OrderDetails.csv');

// Create table
CREATE OR REPLACE TABLE DEMO_DB.PUBLIC.ORDERS (
    ORDER_ID VARCHAR(30),
    AMOUNT INT,
    PROFIT INT,
    QUANTITY INT,
    CATEGORY VARCHAR(30),
    SUBCATEGORY VARCHAR(30)
);

SELECT * FROM DEMO_DB.PUBLIC.ORDERS;

COPY INTO DEMO_DB.PUBLIC.ORDERS
FROM @MANAGE_DB.EXTERNAL_STAGES.AWS_STAGE
FILE_FORMAT = MANAGE_DB.FILE_FORMATS.CSV_FORMAT
FILES = ('OrderDetails.csv');

// Overwrite properties of the file format object
COPY INTO DEMO_DB.PUBLIC.ORDERS
FROM @MANAGE_DB.EXTERNAL_STAGES.AWS_STAGE
FILE_FORMAT = (format_name = MANAGE_DB.FILE_FORMATS.CSV_FORMAT skip_header=1)
FILES = ('OrderDetails.csv');



//=========================================//
// Extracting data from stage
//=========================================//

SELECT
    $1,
    $2,
    $3
FROM @MANAGE_DB.EXTERNAL_STAGES.AWS_STAGE
(FILE_FORMAT => 'MANAGE_DB.FILE_FORMATS.CSV_FORMAT', PATTERN => 'OrderDetails.csv');

// Describe file format when creating stage
CREATE OR REPLACE STAGE MANAGE_DB.EXTERNAL_STAGES.AWS_STAGE
    URL = 's3://bucketsnowflakes3/'
    FILE_FORMAT = MANAGE_DB.FILE_FORMATS.CSV_FORMAT;

SELECT
    $1,
    $2,
    $3
FROM @MANAGE_DB.EXTERNAL_STAGES.AWS_STAGE
(PATTERN => 'OrderDetails.csv');

// Create table with stage directly
CREATE OR REPLACE TABLE DEMO_DB.PUBLIC.ORDERS AS
SELECT
    $1::VARCHAR(30) AS ORDER_ID,
    $2::INT AS AMOUNT,
    $3::INT AS PROFIT,
    $4::INT AS QUANTITY,
    $5::VARCHAR(30) AS CATEGORY,
    $6::VARCHAR(30) AS SUBCATEGORY
FROM @MANAGE_DB.EXTERNAL_STAGES.AWS_STAGE
(file_format => MANAGE_DB.FILE_FORMATS.CSV_FORMAT, pattern => 'OrderDetails.csv');