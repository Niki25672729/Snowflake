/***************************************************************  
 1. Java
    CREATE OR REPLACE PROCEDURE <proc_name> ( [ <arg_name> <arg_type> [ DEFAULT <default_value> ] ] [ , ... ] )
        RETURNS { <result_type> [ [ NOT ] NULL ] | TABLE ( [ <col_name> <col_type> [ , ... ] ] ) }
        LANGUAGE JAVA
        RUNTIME_VERSION = '<java_runtime_version>'
        PACKAGES = ( 'com.snowflake:snowpark:<version>' [, '<package_name_and_version>' ...] )
        HANDLER = '<fully_qualified_method_name>'
    AS
        '<procedure_definition>'
 2. JavaScript
    CREATE OR REPLACE PROCEDURE <proc_name> ( [ <arg_name> <arg_type> [ DEFAULT <default_value> ] ] [ , ... ] )
        RETURNS <result_type> [ NOT NULL ]
        LANGUAGE JAVASCRIPT
    AS
        '<procedure_definition>'
  3. Python
     CREATE OR REPLACE PROCEDURE <proc_name> ( [ <arg_name> <arg_type> [ DEFAULT <default_value> ] ] [ , ... ] )
         RETURNS { <result_type> [ [ NOT ] NULL ] | TABLE ( [ <col_name> <col_type> [ , ... ] ] ) }
         LANGUAGE PYTHON
         RUNTIME_VERSION = '<python_version>'
         [ PACKAGES = ( '<package_name>' [ , ... ] ) ]
         [ IMPORTS = ( '<stage_path_and_file_name_to_read>' [, '<stage_path_and_file_name_to_read>' ...] ) ]
         HANDLER = '<function_name>'
     AS
         '<procedure_definition>'
  4. Snowflake Scripting
     CREATE OR REPLACE PROCEDURE <proc_name> ( [ <arg_name> [ { IN | INPUT | OUT | OUTPUT } ] <arg_type> [ DEFAULT <default_value> ] ] [ , ... ] )
        RETURNS { <result_type> | TABLE ( [ <col_name> <col_type> [ , ... ] ] ) } [ NOT NULL ]
        LANGUAGE SQL
     AS
        <procedure_definition>
***************************************************************/

TRUNCATE TASK_DB.PUBLIC.CUSTOMERS;
SELECT * FROM TASK_DB.PUBLIC.CUSTOMERS;

CREATE OR REPLACE PROCEDURE TASK_DB.PUBLIC.CUSTOMERS_INSERT_PROCEDURE (CREATE_DATE VARCHAR)
    RETURNS STRING NOT NULL
    LANGUAGE JAVASCRIPT
AS
    $$
    var sql_command = 'INSERT INTO CUSTOMERS(CREATE_DATE) VALUES(:1);'
    snowflake.execute(
        {
            sqlText: sql_command,
            binds: [CREATE_DATE]
        }
    );
    return "Successfully executed.";
    $$;
// VALUES(:1) is a placeholder, "binds" is an array for the values bind to the placeholder

// Create task using procedure
CREATE OR REPLACE TASK TASK_DB.PUBLIC.CUSTOMER_TASK_PROCEDURE
    WAREHOUSE = COMPUTE_WH
    SCHEDULE = '1 MINUTE'
AS
    CALL TASK_DB.PUBLIC.CUSTOMERS_INSERT_PROCEDURE (CURRENT_TIMESTAMP);

SHOW TASKS;

ALTER TASK TASK_DB.PUBLIC.CUSTOMER_TASK_PROCEDURE RESUME;

SELECT * FROM TASK_DB.PUBLIC.CUSTOMERS;

ALTER TASK TASK_DB.PUBLIC.CUSTOMER_TASK_PROCEDURE SUSPEND;



