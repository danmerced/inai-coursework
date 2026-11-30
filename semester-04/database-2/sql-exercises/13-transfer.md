# Перенос базы SQL Server

```sql
DBCC CHECKDB('INAI_Contacts') WITH NO_INFOMSGS;
USE INAI_Contacts;
SELECT COUNT(*) AS clients FROM klient;
SELECT COUNT(*) AS contacts FROM kontakty;
```

