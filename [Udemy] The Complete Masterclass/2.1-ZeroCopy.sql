/***************************************************************
 Copy in Snowflake only create a snapshot but reference to the same data (so it is super quick and storage saving)
 If there are some modifications then only store those modified part
 CREATE <object> <object_name> CLONE <source_object_name>

 Needed privileges:
 1. Table: select
 2. Pipe, Stream, Task: owner
 3. Other objects: usage

 Note:
 1. Load history metadata is not copied
    If load data into original table and then do a copy, we can still load the same data into copied table (since the metadata is not copied) but for original data the loading would be skipped
 2. Copy the table at some point is possible
***************************************************************/



//=========================================//
// Clone table
//=========================================//

// Validate data
SELECT * FROM DEMO_DB.PUBLIC.EMPLOYEES;

CREATE TABLE DEMO_DB.PUBLIC.EMPLOYEES_CLONE
CLONE DEMO_DB.PUBLIC.EMPLOYEES;

// Check the data is the same
SELECT * FROM DEMO_DB.PUBLIC.EMPLOYEES_CLONE;

// Note we can use LIKE if only want the same schema
-- CREATE TABLE DEMO_DB.PUBLIC.EMPLOYEES2
-- LIKE DEMO_DB.PUBLIC.EMPLOYEES;
-- SELECT * FROM DEMO_DB.PUBLIC.EMPLOYEES2;

// Update cloned table and validate the data changed
UPDATE DEMO_DB.PUBLIC.EMPLOYEES_CLONE
SET EMAIL = '';
SELECT * FROM DEMO_DB.PUBLIC.EMPLOYEES_CLONE;

// Original table is the same
SELECT * FROM DEMO_DB.PUBLIC.EMPLOYEES;

// Clone a temporary table to a permenent table is impossible, but can clone to transient table
CREATE OR REPLACE TEMPORARY TABLE DEMO_DB.PUBLIC.TEST (
    ID INT
);

// Error
CREATE TABLE DEMO_DB.PUBLIC.TEST_CLONE
CLONE DEMO_DB.PUBLIC.TEST;

// Success
CREATE TRANSIENT TABLE DEMO_DB.PUBLIC.TEST_CLONE
CLONE DEMO_DB.PUBLIC.TEST;

// The opposite way works
CREATE TEMPORARY TABLE DEMO_DB.PUBLIC.EMPLOYEES_CLONE
CLONE DEMO_DB.PUBLIC.EMPLOYEES;



//=========================================//
// Clone schema
//=========================================//

CREATE TRANSIENT SCHEMA DEMO_DB.PUBLIC_CLONE
CLONE DEMO_DB.PUBLIC;

SELECT * FROM DEMO_DB.PUBLIC_CLONE.EMPLOYEES;

// Cross database
CREATE TRANSIENT SCHEMA DEMO_DB.STAGE_CLONE
CLONE MANAGE_DB.EXTERNAL_STAGES;



//=========================================//
// Clone database
//=========================================//

CREATE TRANSIENT DATABASE DEMO_DB_CLONE
CLONE DEMO_DB;