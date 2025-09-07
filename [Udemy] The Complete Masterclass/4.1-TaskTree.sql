/***************************************************************  
 Task tree:
 CREATE TASK <task_name>
 AFTER <parent_task_name>
 AS ...

 ALTER TASK <task_name>
 ADD AFTER <parent_task_name>;

 Note:
 1. One parent task can have 100 child tasks
 2. One task tree can have 1000 tasks
 3. Need to suspend parent task before adding child task
***************************************************************/

SHOW TASKS;

// Create new table
CREATE OR REPLACE TABLE TASK_DB.PUBLIC.CUSTOMERS2
LIKE TASK_DB.PUBLIC.CUSTOMERS;

// Suspend parent task
ALTER TASK TASK_DB.PUBLIC.CUSTOMER_INSERT SUSPEND;

CREATE OR REPLACE TASK TASK_DB.PUBLIC.CUSTOMER_INSERT2
    WAREHOUSE = COMPUTE_WH
AFTER TASK_DB.PUBLIC.CUSTOMER_INSERT
AS
    INSERT INTO TASK_DB.PUBLIC.CUSTOMERS2
    SELECT *
    FROM TASK_DB.PUBLIC.CUSTOMERS;

SHOW TASKS;

// Resume the child task first
-- ALTER TASK TASK_DB.PUBLIC.CUSTOMER_INSERT2 RESUME;
-- ALTER TASK TASK_DB.PUBLIC.CUSTOMER_INSERT RESUME;

// Recursively resume a specific task and all its dependent tasks
SELECT SYSTEM$TASK_DEPENDENTS_ENABLE('TASK_DB.PUBLIC.CUSTOMER_INSERT');

SELECT COUNT(*) FROM TASK_DB.PUBLIC.CUSTOMERS;
SELECT COUNT(*) FROM TASK_DB.PUBLIC.CUSTOMERS2;

// Suspend from parent to child task
ALTER TASK TASK_DB.PUBLIC.CUSTOMER_INSERT SUSPEND;
ALTER TASK TASK_DB.PUBLIC.CUSTOMER_INSERT2 SUSPEND;