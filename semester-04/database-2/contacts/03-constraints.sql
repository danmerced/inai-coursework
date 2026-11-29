USE INAI_Contacts;
GO
-- Lesson 3: primary/foreign keys, NOT NULL, UNIQUE, DEFAULT, CHECK, indexes.
-- Demo objects only. Roll back the rows and remove tables after the exercise.
SET XACT_ABORT OFF;
BEGIN TRY
    BEGIN TRANSACTION;
    CREATE TABLE dbo.ContactCategoryDemo (
        id INT PRIMARY KEY,
        name NVARCHAR(100) NOT NULL UNIQUE
    );
    CREATE TABLE dbo.ContactDemo (
        id INT PRIMARY KEY,
        category_id INT NOT NULL REFERENCES dbo.ContactCategoryDemo(id),
        value NVARCHAR(100) NOT NULL,
        priority INT NOT NULL DEFAULT 1 CHECK(priority BETWEEN 1 AND 5)
    );
    CREATE UNIQUE INDEX UX_ContactDemo_Value ON dbo.ContactDemo(value);
    INSERT INTO dbo.ContactCategoryDemo VALUES (1,N'Email');
    INSERT INTO dbo.ContactDemo(id,category_id,value) VALUES(1,1,N'demo@example.invalid');
    IF NOT EXISTS(SELECT 1 FROM dbo.ContactDemo WHERE id=1 AND priority=1)
        THROW 51400,'DEFAULT did not apply',1;
    DECLARE @rejected int=0;
    BEGIN TRY
        INSERT INTO dbo.ContactCategoryDemo VALUES(1,N'Duplicate key');
    END TRY
    BEGIN CATCH
        IF ERROR_NUMBER()<>2627 THROW;
        SET @rejected+=1;
    END CATCH;
    BEGIN TRY
        INSERT INTO dbo.ContactCategoryDemo VALUES(2,N'Email');
    END TRY
    BEGIN CATCH
        IF ERROR_NUMBER()<>2627 THROW;
        SET @rejected+=1;
    END CATCH;
    BEGIN TRY
        INSERT INTO dbo.ContactDemo VALUES(2,999,N'Invalid FK',1);
    END TRY
    BEGIN CATCH
        IF ERROR_NUMBER()<>547 THROW;
        SET @rejected+=1;
    END CATCH;
    BEGIN TRY
        INSERT INTO dbo.ContactDemo VALUES(2,1,NULL,1);
    END TRY
    BEGIN CATCH
        IF ERROR_NUMBER()<>515 THROW;
        SET @rejected+=1;
    END CATCH;
    BEGIN TRY
        INSERT INTO dbo.ContactDemo VALUES(2,1,N'Invalid priority',6);
    END TRY
    BEGIN CATCH
        IF ERROR_NUMBER()<>547 THROW;
        SET @rejected+=1;
    END CATCH;
    BEGIN TRY
        INSERT INTO dbo.ContactDemo VALUES(2,1,N'demo@example.invalid',1);
    END TRY
    BEGIN CATCH
        IF ERROR_NUMBER()<>2601 THROW;
        SET @rejected+=1;
    END CATCH;
    IF @rejected<>6 THROW 51401,'A constraint did not reject invalid data',1;
    SELECT * FROM dbo.ContactDemo;
    DROP INDEX UX_ContactDemo_Value ON dbo.ContactDemo;
    ROLLBACK;
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK;
    THROW;
END CATCH;
PRINT 'Lesson 3 checks passed';
GO
