USE master;
GO
IF NOT EXISTS (SELECT 1 FROM sys.server_principals WHERE name = N'aifreelance_app')
    CREATE LOGIN aifreelance_app WITH PASSWORD = N'Group38@App2026', CHECK_POLICY = OFF;
GO

USE AIFreelanceDB;
GO
IF NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = N'aifreelance_app')
    CREATE USER aifreelance_app FOR LOGIN aifreelance_app;
GO


ALTER ROLE db_datareader ADD MEMBER aifreelance_app;


IF DATABASE_PRINCIPAL_ID('AppServiceRole') IS NOT NULL
    ALTER ROLE AppServiceRole ADD MEMBER aifreelance_app;


GRANT EXECUTE ON SCHEMA::dbo TO aifreelance_app;
GRANT SELECT  ON SCHEMA::dbo TO aifreelance_app;


GRANT INSERT, UPDATE ON SCHEMA::dbo TO aifreelance_app;
GO


DENY SELECT ON dbo.PlatformUser (PasswordHash, PasswordSalt) TO aifreelance_app;
GO
