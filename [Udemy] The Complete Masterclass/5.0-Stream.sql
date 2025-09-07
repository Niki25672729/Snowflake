/***************************************************************  
 Stream records data manipulation language (DML) changes made to tables, including inserts (including COPY INTO), updates, and deletes, as well as metadata about each change
 Relay on time travel, the metadata will expire after retention period (default is 1 day)
 Only store the metadata, not the full redundent rows, so the cost of storage is low
 Note that once the stream is consumed, all records in stream will be removed
 CREATE STREAM <stream_name>
    ON TABLE <table_name>;
 Then can INSERT INTO or MERGE INTO to consume the stream and update table
***************************************************************/

// Prepare data
CREATE OR REPLACE TRANSIENT DATABASE STREAM_DB;

CREATE OR REPLACE TABLE STREAM_DB.PUBLIC.SALES_RAW_STAGING (
    ID INT,
    PRODUCT VARCHAR,
    PRICE NUMBER,
    AMOUNT INT,
    STORE_ID INT
) AS
    SELECT *
    FROM VALUES
        (1, 'Banana', 1.99, 1, 1),
        (2, 'Lemon', 0.99, 1, 1),
        (3, 'Apple', 1.79, 1, 2),
        (4, 'Orange Juice', 1.89, 1, 2),
        (5, 'Cereals', 5.98, 2, 1);

SELECT * FROM STREAM_DB.PUBLIC.SALES_RAW_STAGING;

CREATE OR REPLACE TABLE STREAM_DB.PUBLIC.STORE_TABLE (
    STORE_ID INT,
    LOCATION VARCHAR,
    EMPLOYEES INT
) AS
    SELECT *
    FROM VALUES
        (1, 'Chicago', 33),
        (2, 'London', 12);

CREATE OR REPLACE TABLE STREAM_DB.PUBLIC.SALES_FINAL_TABLE (
    ID INT,
    PRODUCT VARCHAR,
    PRICE NUMBER,
    AMOUNT INT,
    STORE_ID INT,
    LOCATION VARCHAR,
    EMPLOYEES INT
) AS
    SELECT
        L.*,
        R.LOCATION,
        R.EMPLOYEES
    FROM STREAM_DB.PUBLIC.SALES_RAW_STAGING L
    LEFT OUTER JOIN
        STREAM_DB.PUBLIC.STORE_TABLE R
        ON L.STORE_ID = R.STORE_ID;

SELECT * FROM STREAM_DB.PUBLIC.SALES_FINAL_TABLE;

// Create a stream object
CREATE OR REPLACE STREAM STREAM_DB.PUBLIC.SALES_STREAM
    ON TABLE STREAM_DB.PUBLIC.SALES_RAW_STAGING;

SHOW STREAMS;
DESC STREAM STREAM_DB.PUBLIC.SALES_STREAM;
SELECT * FROM STREAM_DB.PUBLIC.SALES_STREAM;



//=========================================//
// Insert
//=========================================//

INSERT INTO STREAM_DB.PUBLIC.SALES_RAW_STAGING
    VALUES
        (6, 'Mango', 1.99, 1, 2),
        (7, 'Garlic', 0.99, 1, 1);

// Record the INSERT, note that ISUPDATE = FALSE
SELECT * FROM STREAM_DB.PUBLIC.SALES_STREAM;

// Check the final table keeps the same
SELECT * FROM STREAM_DB.PUBLIC.SALES_FINAL_TABLE;

// Use stream to update
INSERT INTO STREAM_DB.PUBLIC.SALES_FINAL_TABLE
    SELECT
        L.ID,
        L.PRODUCT,
        L.PRICE,
        L.AMOUNT,
        L.STORE_ID,
        R.LOCATION,
        R.EMPLOYEES
    FROM STREAM_DB.PUBLIC.SALES_STREAM L
    LEFT OUTER JOIN
        STREAM_DB.PUBLIC.STORE_TABLE R
        ON L.STORE_ID = R.STORE_ID;

// Stream is empty now
SELECT * FROM STREAM_DB.PUBLIC.SALES_STREAM;

// Final table updated
SELECT * FROM STREAM_DB.PUBLIC.SALES_FINAL_TABLE;



//=========================================//
// Update
//=========================================//

UPDATE STREAM_DB.PUBLIC.SALES_RAW_STAGING
SET PRODUCT = 'Potato'
WHERE PRODUCT = 'Banana';

UPDATE STREAM_DB.PUBLIC.SALES_RAW_STAGING
SET PRODUCT = 'Grape'
WHERE PRODUCT = 'Potato';

SELECT * FROM STREAM_DB.PUBLIC.SALES_RAW_STAGING;

// Only store minimal set of changes
// One insert and one delete, marked ISUPDATE = TRUE
SELECT * FROM STREAM_DB.PUBLIC.SALES_STREAM;

// Merge into final table
MERGE INTO STREAM_DB.PUBLIC.SALES_FINAL_TABLE F     -- Target table to merge changes from source table
    USING STREAM_DB.PUBLIC.SALES_STREAM S           -- Stream that has captured the changes
    ON F.ID = S.ID
WHEN MATCHED
    AND S.METADATA$ACTION = 'INSERT'
    AND S.METADATA$ISUPDATE = TRUE
THEN UPDATE
    SET
        F.PRODUCT = S.PRODUCT,
        F.PRICE = S.PRICE,
        F.AMOUNT = S.AMOUNT,
        F.STORE_ID = S.STORE_ID;

// Empty
SELECT * FROM STREAM_DB.PUBLIC.SALES_STREAM;
// Updated
SELECT * FROM STREAM_DB.PUBLIC.SALES_FINAL_TABLE;



//=========================================//
// Delete
//=========================================//

DELETE FROM STREAM_DB.PUBLIC.SALES_RAW_STAGING
WHERE PRODUCT = 'Lemon';

SELECT * FROM STREAM_DB.PUBLIC.SALES_RAW_STAGING;
SELECT * FROM STREAM_DB.PUBLIC.SALES_FINAL_TABLE;
SELECT * FROM STREAM_DB.PUBLIC.SALES_STREAM;

// Merge into final table
MERGE INTO STREAM_DB.PUBLIC.SALES_FINAL_TABLE F
    USING STREAM_DB.PUBLIC.SALES_STREAM S
    ON F.ID = S.ID
WHEN MATCHED
    AND S.METADATA$ACTION = 'DELETE'
    AND S.METADATA$ISUPDATE = FALSE
THEN DELETE;


// Empty
SELECT * FROM STREAM_DB.PUBLIC.SALES_STREAM;
// Deleted
SELECT * FROM STREAM_DB.PUBLIC.SALES_FINAL_TABLE;



//=========================================//
// Combination
//=========================================//

// Insert
INSERT INTO STREAM_DB.PUBLIC.SALES_RAW_STAGING
    VALUES
        (2, 'Lemon', 0.99, 1, 1);
INSERT INTO STREAM_DB.PUBLIC.SALES_RAW_STAGING
    VALUES
        (8, 'Kiwi', 0.99, 1, 2);

// Update
UPDATE STREAM_DB.PUBLIC.SALES_RAW_STAGING
SET PRODUCT = 'Lemonade'
WHERE PRODUCT = 'Lemon';

// Delete
DELETE FROM STREAM_DB.PUBLIC.SALES_RAW_STAGING
WHERE PRODUCT = 'Lemonade';

SELECT * FROM STREAM_DB.PUBLIC.SALES_RAW_STAGING;
SELECT * FROM STREAM_DB.PUBLIC.SALES_STREAM;

MERGE INTO STREAM_DB.PUBLIC.SALES_FINAL_TABLE F
    USING (
        SELECT
            L.*,
            R.LOCATION,
            R.EMPLOYEES
        FROM STREAM_DB.PUBLIC.SALES_STREAM L
        LEFT OUTER JOIN
            STREAM_DB.PUBLIC.STORE_TABLE R
            ON L.STORE_ID = R.STORE_ID) S
    ON F.ID = S.ID
// DELETE
WHEN MATCHED
    AND S.METADATA$ACTION = 'DELETE'
    AND S.METADATA$ISUPDATE = FALSE
THEN DELETE
// UPDATE
WHEN MATCHED
    AND S.METADATA$ACTION = 'INSERT'
    AND S.METADATA$ISUPDATE = TRUE
THEN UPDATE
    SET
        F.PRODUCT = S.PRODUCT,
        F.PRICE = S.PRICE,
        F.AMOUNT = S.AMOUNT,
        F.STORE_ID = S.STORE_ID
// INSERT
WHEN NOT MATCHED
THEN INSERT
    VALUES (S.ID, S.PRODUCT, S.PRICE, S.AMOUNT, S.STORE_ID, S.LOCATION, S.EMPLOYEES);

// Empty
SELECT * FROM STREAM_DB.PUBLIC.SALES_STREAM;
SELECT * FROM STREAM_DB.PUBLIC.SALES_FINAL_TABLE;



//=========================================//
// Manage
//=========================================//

// Stream records will become "stale" after time travel retention period
// That means we can't consume those records, only for debugging (to see what error happen and whether to restore data)
// After stale_after date the records will be removed
// View MAX_DATA_EXTENSION_TIME_IN_DAYS
SHOW PARAMETERS IN TABLE STREAM_DB.PUBLIC.SALES_RAW_STAGING;

// Check stale_after aligns with MAX_DATA_EXTENSION_TIME_IN_DAYS
DESC STREAM STREAM_DB.PUBLIC.SALES_STREAM;

// Change MAX_DATA_EXTENSION_TIME_IN_DAYS and stale_after also changed
ALTER TABLE STREAM_DB.PUBLIC.SALES_RAW_STAGING
SET MAX_DATA_EXTENSION_TIME_IN_DAYS = 10;
DESC STREAM STREAM_DB.PUBLIC.SALES_STREAM;