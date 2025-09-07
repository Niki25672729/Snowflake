/***************************************************************  
 Append-only stream only focus on INSERT
 CREATE STREAM <stream_name>
    ON TABLE <table_name>
    APPEND_ONLY = TRUE;
 Note that we can't alter a stream to become append-only
***************************************************************/

CREATE OR REPLACE STREAM STREAM_DB.PUBLIC.SALES_STREAM_APPEND
    ON TABLE STREAM_DB.PUBLIC.SALES_RAW_STAGING
    APPEND_ONLY = TRUE;

// The standard stream has type DEFAULT, append-only stream shows APPEND_ONLY
SHOW STREAMS;

// Insert, twp streams get same result
INSERT INTO STREAM_DB.PUBLIC.SALES_RAW_STAGING
    VALUES
        (11, 'Coffee', 1.89, 2, 2),
        (12, 'Chocolate', 0.89, 1, 1);

SELECT * FROM STREAM_DB.PUBLIC.SALES_STREAM;
SELECT * FROM STREAM_DB.PUBLIC.SALES_STREAM_APPEND;

// Update, only standard stream records
UPDATE STREAM_DB.PUBLIC.SALES_RAW_STAGING
SET AMOUNT = 4
WHERE PRODUCT = 'Coffee';

UPDATE STREAM_DB.PUBLIC.SALES_RAW_STAGING
SET AMOUNT = 5
WHERE PRODUCT = 'Mango';

SELECT * FROM STREAM_DB.PUBLIC.SALES_STREAM;
SELECT * FROM STREAM_DB.PUBLIC.SALES_STREAM_APPEND;

// Delete, since only provide minimal set of changes, new INSERT in standard stream is removed
DELETE FROM STREAM_DB.PUBLIC.SALES_RAW_STAGING
WHERE PRODUCT = 'Coffee';

SELECT * FROM STREAM_DB.PUBLIC.SALES_STREAM;
SELECT * FROM STREAM_DB.PUBLIC.SALES_STREAM_APPEND;

// Delete, only standard stream records this
DELETE FROM STREAM_DB.PUBLIC.SALES_RAW_STAGING
WHERE PRODUCT = 'Cereals';

SELECT * FROM STREAM_DB.PUBLIC.SALES_STREAM;
SELECT * FROM STREAM_DB.PUBLIC.SALES_STREAM_APPEND;