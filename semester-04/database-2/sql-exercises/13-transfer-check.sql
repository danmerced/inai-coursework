-- Run before detaching and again after attaching/restoring to the new server.
-- Compare the ordered results from the same dataset on both servers.
USE INAI_Contacts;
GO
DBCC CHECKDB('INAI_Contacts') WITH NO_INFOMSGS;
SELECT 'tip_klienta' AS table_name,COUNT_BIG(*) AS rows FROM dbo.tip_klienta
UNION ALL SELECT 'field_of_industry',COUNT_BIG(*) FROM dbo.field_of_industry
UNION ALL SELECT 'tip_kontaktov',COUNT_BIG(*) FROM dbo.tip_kontaktov
UNION ALL SELECT 'district',COUNT_BIG(*) FROM dbo.district
UNION ALL SELECT 'klient',COUNT_BIG(*) FROM dbo.klient
UNION ALL SELECT 'kontakty',COUNT_BIG(*) FROM dbo.kontakty ORDER BY table_name;
SELECT * FROM dbo.tip_klienta ORDER BY id_tip_klienta;
SELECT * FROM dbo.field_of_industry ORDER BY id_field;
SELECT * FROM dbo.tip_kontaktov ORDER BY id_tip_kontaktov;
SELECT * FROM dbo.district ORDER BY id_district;
SELECT * FROM dbo.klient ORDER BY id_klient;
SELECT * FROM dbo.kontakty ORDER BY id_kontakty;
GO
