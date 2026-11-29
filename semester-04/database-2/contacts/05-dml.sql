USE INAI_Contacts;
GO
-- Lesson 5: FK restrictions, insert/delete order and DML.
-- Run on the supplied demo database. Every write is rolled back.
SET XACT_ABORT OFF;
DECLARE @rejected bit=0;
BEGIN TRY
    BEGIN TRANSACTION;
    DELETE FROM dbo.tip_klienta WHERE id_tip_klienta=6;
    ROLLBACK;
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK;
    IF ERROR_NUMBER()<>547 THROW;
    SET @rejected=1;
    SELECT ERROR_MESSAGE() AS expected_foreign_key_error;
END CATCH;
IF @rejected=0 THROW 51000,'Expected referenced client type to be protected',1;
GO
-- Insert parents before children. Specify columns, match data types,
-- fill required columns and respect PK, FK and UNIQUE constraints.
-- Delete children before parents (unless cascading deletion is configured).
BEGIN TRY
    BEGIN TRANSACTION;
    DECLARE @type int=(SELECT MAX(id_tip_klienta)+1 FROM dbo.tip_klienta);
    DECLARE @client int=(SELECT MAX(id_klient)+1 FROM dbo.klient);
    DECLARE @contact int=(SELECT MAX(id_kontakty)+1 FROM dbo.kontakty);
    INSERT INTO dbo.tip_klienta(id_tip_klienta,tip_klienta)
        VALUES(@type,N'DML practice');
    INSERT INTO dbo.klient(id_klient,first_name,last_name,record_date,id_tip_klienta,id_field,id_district)
        VALUES(@client,N'Демо',N'Пример',CAST(GETDATE() AS date),@type,1,1);
    INSERT INTO dbo.kontakty(id_kontakty,kontakty,id_tip_kontaktov,id_klient)
        VALUES(@contact,N'dml@example.invalid',2,@client);
    SELECT k.id_klient,c.kontakty FROM dbo.klient k
        JOIN dbo.kontakty c ON c.id_klient=k.id_klient WHERE k.id_klient=@client;
    DELETE FROM dbo.kontakty WHERE id_klient=@client;
    DELETE FROM dbo.klient WHERE id_klient=@client;
    DELETE FROM dbo.tip_klienta WHERE id_tip_klienta=@type;
    IF EXISTS(SELECT 1 FROM dbo.klient WHERE id_klient=@client)
        THROW 51001,'Child-first deletion failed',1;
    ROLLBACK;
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK;
    THROW;
END CATCH;
GO
DECLARE @initial int=(SELECT COUNT(*) FROM dbo.kontakty);
DECLARE @expected int=(SELECT COUNT(*) FROM dbo.kontakty WHERE id_klient>10);
BEGIN TRY
    BEGIN TRANSACTION;
    DELETE FROM dbo.kontakty WHERE id_klient>10;
    IF @@ROWCOUNT<>@expected THROW 51002,'Unexpected delete count',1;
    UPDATE dbo.klient SET last_name=N'Пробный' WHERE id_klient=10;
    IF @@ROWCOUNT<>1 THROW 51003,'Client 10 missing',1;
    UPDATE dbo.klient SET id_district=3 WHERE id_klient=1;
    UPDATE dbo.klient SET first_name=N'Тест',middle_name=N'Тестович',last_name=N'Примеров' WHERE id_klient=1;
    IF NOT EXISTS(SELECT 1 FROM dbo.klient WHERE id_klient=1 AND id_district=3
        AND first_name=N'Тест' AND last_name=N'Примеров')
        THROW 51004,'Client update failed',1;
    SELECT * FROM dbo.klient WHERE id_klient IN (1,10);
    SELECT COUNT(*) AS contacts_left FROM dbo.kontakty;
    TRUNCATE TABLE dbo.kontakty;
    IF EXISTS(SELECT 1 FROM dbo.kontakty) THROW 51005,'TRUNCATE failed',1;
    SELECT COUNT(*) AS after_truncate FROM dbo.kontakty;
    ROLLBACK;
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK;
    THROW;
END CATCH;
IF (SELECT COUNT(*) FROM dbo.kontakty)<>@initial
    THROW 51006,'Rollback failed to restore contacts',1;
PRINT 'Lesson 5 checks passed';
GO
