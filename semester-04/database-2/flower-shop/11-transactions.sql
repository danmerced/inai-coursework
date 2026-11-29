USE INAI_FlowerShop;
GO
-- Lesson 11. Each positive and negative branch is demonstrated on demo data.
-- Temporary rows are removed after the successful commits.
SET XACT_ABORT ON;
CREATE TABLE #sum_result(result int NOT NULL);
DECLARE @a int=10,@b int=15,@c int=0;
BEGIN TRANSACTION;
IF @c>=0
BEGIN
    INSERT INTO #sum_result VALUES(@a+@b);
    COMMIT;
END
ELSE ROLLBACK;
IF NOT EXISTS(SELECT 1 FROM #sum_result WHERE result=25)
    THROW 51200,'Expected committed sum of 25',1;
SET @c=-1;
BEGIN TRANSACTION;
INSERT INTO #sum_result VALUES(@a+@b+1);
IF @c>=0 COMMIT;
ELSE ROLLBACK;
IF (SELECT COUNT(*) FROM #sum_result)<>1 THROW 51201,'Sum rollback failed',1;
SELECT * FROM #sum_result;
DROP TABLE #sum_result;
GO

-- Client name: both invalid and valid attempts. The invalid row is
-- inserted inside a transaction to demonstrate actual rollback.
DECLARE @id int=(SELECT MAX(id)+1 FROM dbo.client), @last_name varchar(100)='';
DECLARE @rejected bit=0;
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO dbo.client(id,last_name,district_id,type_id) VALUES(@id,@last_name,1,1);
    IF NULLIF(LTRIM(RTRIM(@last_name)),'') IS NULL
        THROW 50001,'Last name is required',1;
    COMMIT;
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK;
    IF ERROR_NUMBER()<>50001 THROW;
    SET @rejected=1;
    SELECT ERROR_MESSAGE() AS expected_error;
END CATCH;
IF @rejected=0 OR EXISTS(SELECT 1 FROM dbo.client WHERE id=@id)
    THROW 51202,'Blank surname was not rolled back',1;
SET @last_name='Transaction Demo';
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO dbo.client(id,last_name,district_id,type_id) VALUES(@id,@last_name,1,1);
    IF NULLIF(LTRIM(RTRIM(@last_name)),'') IS NULL THROW 50001,'Last name is required',1;
    COMMIT;
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK;
    THROW;
END CATCH;
IF NOT EXISTS(SELECT 1 FROM dbo.client WHERE id=@id AND last_name=@last_name)
    THROW 51203,'Valid client was not committed',1;
DELETE FROM dbo.client WHERE id=@id;
GO

-- Client 2 owes 100; client 1 has covered previous orders.
-- Calculate each order's unpaid amount separately; a surplus on one
-- order does not conceal an unpaid balance on another.
SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;
DECLARE @client int=2,@id int=(SELECT MAX(id)+1 FROM dbo.sale);
DECLARE @debt decimal(18,2),@rejected bit=0;
BEGIN TRY
    BEGIN TRANSACTION;
    SELECT @debt=COALESCE(SUM(CASE WHEN COALESCE(i.total,0)>COALESCE(p.total,0)
        THEN COALESCE(i.total,0)-COALESCE(p.total,0) ELSE 0 END),0)
    FROM dbo.sale s WITH (UPDLOCK)
    LEFT JOIN (SELECT sale_id,SUM(qty*price) AS total FROM dbo.sale_item GROUP BY sale_id) i ON i.sale_id=s.id
    LEFT JOIN (SELECT sale_id,SUM(amount) AS total FROM dbo.sale_payment GROUP BY sale_id) p ON p.sale_id=s.id
    WHERE s.client_id=@client;
    INSERT INTO dbo.sale(id,client_id,employee_id,day,sale_type,order_type)
        VALUES(@id,@client,1,'2026-04-01','Retail','Store');
    IF @debt>0 THROW 50002,'Previous orders are not paid',1;
    COMMIT;
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK;
    IF ERROR_NUMBER()<>50002 THROW;
    SET @rejected=1;
    SELECT ERROR_MESSAGE() AS expected_error;
END CATCH;
IF @rejected=0 OR EXISTS(SELECT 1 FROM dbo.sale WHERE id=@id)
    THROW 51204,'Debtor order was not rolled back',1;
SET @client=1;
BEGIN TRY
    BEGIN TRANSACTION;
    SELECT @debt=COALESCE(SUM(CASE WHEN COALESCE(i.total,0)>COALESCE(p.total,0)
        THEN COALESCE(i.total,0)-COALESCE(p.total,0) ELSE 0 END),0)
    FROM dbo.sale s WITH (UPDLOCK)
    LEFT JOIN (SELECT sale_id,SUM(qty*price) AS total FROM dbo.sale_item GROUP BY sale_id) i ON i.sale_id=s.id
    LEFT JOIN (SELECT sale_id,SUM(amount) AS total FROM dbo.sale_payment GROUP BY sale_id) p ON p.sale_id=s.id
    WHERE s.client_id=@client;
    INSERT INTO dbo.sale(id,client_id,employee_id,day,sale_type,order_type)
        VALUES(@id,@client,1,'2026-04-01','Retail','Store');
    IF @debt>0 THROW 50002,'Previous orders are not paid',1;
    COMMIT;
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK;
    THROW;
END CATCH;
IF NOT EXISTS(SELECT 1 FROM dbo.sale WHERE id=@id AND client_id=@client)
    THROW 51205,'Paid client order was not committed',1;
DELETE FROM dbo.sale WHERE id=@id;
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
SET XACT_ABORT OFF;
PRINT 'Lesson 11 checks passed';
GO
