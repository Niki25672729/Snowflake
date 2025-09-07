/***************************************************************  
 Role relation graph:
    ACCOUNTADMIN --- SYSADMIN -------- Custom Role
                  |- SECURITYADMIN --- USERADMIN ----- PUBLIC
 1. ACCOUNTADMIN
    - Top-level role in the system
    - Should be granted only to a limited number of users
 2. SYSADMIN
    - Create and manage warehouses, databases, and objects
    - Grant privileges on warehouses, databases, and objects to custom roles
    - Recommended that all custom roles are assigned
 3. SECURITYADMIN
    - Create and manage users, roles, and object privileges globally
 4. USERADMIN
    - Create and manage users and roles
 5. PUBLIC
    - Automatically granted to every user
    - Create own objects and available to all other users/roles

 Manage roles:
 CREATE ROLE <role_name>;

 GRANT ROLE <lower_role_name>
 TO ROLE <higher_role_name>;

 Manage users:
 CREATE USER <user_name>
    PASSWORD = '<password>'
    [ DEFAULT_ROLE = <role_name> ]       -- Default role after login, doesn't mean having the related privileges
    [ MUST_CHANGE_PASSWORD = { TRUE | FALSE } ];

 GRANT <privilege>
 ON <object> <obj_name>
 TO ROLE <role_name>

 GRANT ROLE <role_name>
 TO USER <user_name>

 Two types of access control:
 1. Discretionary Access Control (DAC): each object has an owner who can grant access
 2. Role-based Access Control (RBAC): access privileges are signed to roles

 Note:
 1. Each object is owned by single role (multiple users)
 2. Owner (role) has all privilege by default
***************************************************************/




//=========================================//
// Create
//=========================================//

// User
CREATE USER TestUser
    PASSWORD = '0000'
    DEFAULT_ROLE = ACCOUNTADMIN; -- Default role after login, doesn't mean having the related privileges

GRANT ROLE ACCOUNTADMIN TO USER TestUser;