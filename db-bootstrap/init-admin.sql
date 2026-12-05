SET NOCOUNT ON;
GO

USE [master];
GO

-- 1. Create shared sysadmin login to replace sa
IF SUSER_ID(N'$(DB_ADMIN_USER)') IS NULL
    BEGIN
        PRINT N'Creating sysadmin login [$(DB_ADMIN_USER)]...';
        CREATE LOGIN [$(DB_ADMIN_USER)]
            WITH PASSWORD = N'$(DB_ADMIN_PASSWORD)',
            CHECK_POLICY = ON,
            CHECK_EXPIRATION = OFF;
    END
GO

ALTER SERVER ROLE [sysadmin] ADD MEMBER [$(DB_ADMIN_USER)];
GO

-- 2. Rotate sa password to a random unrecoverable value and disable sa
IF IS_SRVROLEMEMBER('sysadmin', N'$(DB_ADMIN_USER)') = 1
    AND EXISTS (SELECT 1
                FROM sys.server_principals
                WHERE name = N'sa'
                  AND is_disabled = 0)
    BEGIN
        PRINT N'Rotating [sa] password and disabling [sa] login...';
        DECLARE @randomSaPassword NVARCHAR(128) = CONCAT(
                CONVERT(NVARCHAR(36), NEWID()),
                N'!aA1',
                CONVERT(NVARCHAR(36), NEWID())
                                                  );
        DECLARE @alterSaSql NVARCHAR(MAX) =
            N'ALTER LOGIN [sa] WITH PASSWORD = ' + QUOTENAME(@randomSaPassword, '''') + N', CHECK_POLICY = ON;';
        EXEC sp_executesql @alterSaSql;
        ALTER LOGIN [sa] DISABLE;
        PRINT N'[sa] login has been rotated and disabled.';
    END
GO

PRINT N'Shared SQL Server bootstrap completed successfully.';
GO