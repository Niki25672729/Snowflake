/***************************************************************  
 Change clause is similar to stream but we have a little bit more control and more dynamic
 If we have stream on the table then we don't need to turn on CHANGE_TRACKING
 SELECT *
 FROM <table_name>
 CHANGES(INFORMATION => { DEFAULT | APPEND_ONLY } )
 AT ( { OFFSET | TIMESTAMP } => { <numer_of_seconds> | <timestamp>} );
***************************************************************/
CREATE OR REPLACE TABLE STREAM_DB.PUBLIC.SALES_RAW (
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

ALTER TABLE STREAM_DB.PUBLIC.SALES_RAW
SET CHANGE_TRACKING = TRUE;

INSERT INTO STREAM_DB.PUBLIC.SALES_RAW
    VALUES
        (6, 'Grape', 1.89, 1, 1),
        (7, 'Mango', 3.89, 4, 2);

INSERT INTO STREAM_DB.PUBLIC.SALES_RAW
    VALUES
        (8, 'Chocolate', 2.89, 1, 1);

SELECT *
FROM STREAM_DB.PUBLIC.SALES_RAW
CHANGES(INFORMATION => DEFAULT) -- DEFAULT or APPEND_ONLY
AT (OFFSET => -2*60);

ALTER SESSION SET TIMEZONE = 'UTC';
SELECT CURRENT_TIMESTAMP();
SELECT *
FROM STREAM_DB.PUBLIC.SALES_RAW
CHANGES(INFORMATION => DEFAULT)
AT (TIMESTAMP => '2025-09-05 04:00:43.383');

// Update
UPDATE STREAM_DB.PUBLIC.SALES_RAW
SET AMOUNT = 10
WHERE PRODUCT = 'Chocolate';

SELECT *
FROM STREAM_DB.PUBLIC.SALES_RAW
CHANGES(INFORMATION => DEFAULT)
AT (TIMESTAMP => '2025-09-05 04:09:14.858 +0000');

// Nothing in APPEND_ONLY
SELECT *
FROM STREAM_DB.PUBLIC.SALES_RAW
CHANGES(INFORMATION => APPEND_ONLY)
AT (TIMESTAMP => '2025-09-05 04:09:14.858 +0000');