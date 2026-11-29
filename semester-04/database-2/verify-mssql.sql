-- SQLCMD mode, run only against an empty teaching instance.
-- Do not run on a server that already contains these named databases.
:ON ERROR EXIT
USE master;
GO
IF DB_ID(N'INAI_Contacts') IS NOT NULL OR DB_ID(N'INAI_Students') IS NOT NULL
 OR DB_ID(N'INAI_FlowerShop') IS NOT NULL OR DB_ID(N'INAI_DDL_Practice') IS NOT NULL
    THROW 51300,'Demo database names already exist; use a fresh teaching instance',1;
GO
:r contacts/sql-server.sql
GO
:r contacts/02-ddl.sql
GO
:r contacts/03-constraints.sql
GO
:r contacts/05-dml.sql
GO
USE INAI_Contacts;
GO
IF (SELECT COUNT(*) FROM dbo.tip_klienta)<>6 OR (SELECT COUNT(*) FROM dbo.field_of_industry)<>6
 OR (SELECT COUNT(*) FROM dbo.tip_kontaktov)<>6 OR (SELECT COUNT(*) FROM dbo.district)<>6
 OR (SELECT COUNT(*) FROM dbo.klient)<>12 OR (SELECT COUNT(*) FROM dbo.kontakty)<>72
    THROW 51301,'Contact database row counts do not match the demo',1;
IF EXISTS(SELECT k.id_klient FROM dbo.klient k LEFT JOIN dbo.kontakty c ON c.id_klient=k.id_klient
    GROUP BY k.id_klient HAVING COUNT(DISTINCT c.id_tip_kontaktov)<>6)
    THROW 51302,'Client contact types are incomplete',1;
GO
:r students/sql-server.sql
GO
:r students/08-hierarchy.sql
GO
:r flower-shop/01-create.sql
GO
:r flower-shop/09-procedures.sql
GO
:r flower-shop/09-call-procedures.sql
GO
USE INAI_FlowerShop;
GO
IF (SELECT COUNT(*) FROM sys.procedures WHERE is_ms_shipped=0)<>24
    THROW 51303,'Expected 24 sample procedures',1;
CREATE TABLE #balance (name varchar(100),opening int,supplied int,sold int,closing int);
INSERT INTO #balance EXEC dbo.ProductBalance @from='2026-02-01',@to='2026-04-01';
IF (SELECT COUNT(*) FROM #balance)<>3 OR
   NOT EXISTS(SELECT 1 FROM #balance WHERE name='Rose' AND opening=0 AND supplied=60 AND sold=8 AND closing=52) OR
   NOT EXISTS(SELECT 1 FROM #balance WHERE name='Tulip' AND opening=0 AND supplied=30 AND sold=2 AND closing=28) OR
   NOT EXISTS(SELECT 1 FROM #balance WHERE name='Vase' AND opening=0 AND supplied=10 AND sold=2 AND closing=8)
    THROW 51304,'Unexpected stock balance',1;
DROP TABLE #balance;
CREATE TABLE #payments(method varchar(40),total decimal(38,2));
INSERT INTO #payments EXEC dbo.SalePaymentMethods @from='2026-02-01',@to='2026-04-01',@method='Card';
IF (SELECT COUNT(*) FROM #payments)<>1 OR
   NOT EXISTS(SELECT 1 FROM #payments WHERE method='Card' AND total=1150)
    THROW 51305,'Unexpected card payments',1;
DROP TABLE #payments;
GO
:r flower-shop/11-transactions.sql
GO
:r sql-exercises/10-triggers.sql
GO
USE INAI_Contacts;
GO
IF EXISTS(SELECT 1 FROM dbo.TriggerDemo) OR (SELECT COUNT(*) FROM dbo.TriggerAudit)<>2
    THROW 51306,'Trigger validation/audit failed',1;
IF NOT EXISTS(SELECT 1 FROM dbo.TriggerAudit WHERE id=1 AND operation='UPDATE' AND old_amount=100 AND new_amount=120)
 OR NOT EXISTS(SELECT 1 FROM dbo.TriggerAudit WHERE id=1 AND operation='DELETE' AND old_amount=120 AND new_amount IS NULL)
    THROW 51307,'Audit changes incorrect',1;
GO
:r sql-exercises/12-joins.sql
GO
:r sql-exercises/13-transfer-check.sql
GO
:r sql-exercises/14-cursor.sql
GO
PRINT 'All native SQL practice scripts completed; transfer to a second instance is a separate manual step.';
GO
