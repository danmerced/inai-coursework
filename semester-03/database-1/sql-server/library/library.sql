USE master;
GO
IF DB_ID(N'LibraryLab') IS NULL
    CREATE DATABASE LibraryLab;
GO
USE LibraryLab;
GO

IF OBJECT_ID(N'dbo.Readers', N'U') IS NULL
CREATE TABLE dbo.Readers (
    ReaderID INT PRIMARY KEY,
    FullName NVARCHAR(120) NOT NULL,
    GroupName NVARCHAR(30) NOT NULL
);
IF OBJECT_ID(N'dbo.Books', N'U') IS NULL
CREATE TABLE dbo.Books (
    BookID INT PRIMARY KEY,
    Title NVARCHAR(200) NOT NULL,
    Author NVARCHAR(120) NOT NULL,
    PublishedYear INT CHECK (PublishedYear > 0)
);
IF OBJECT_ID(N'dbo.Copies', N'U') IS NULL
CREATE TABLE dbo.Copies (
    CopyID INT PRIMARY KEY,
    BookID INT NOT NULL REFERENCES dbo.Books(BookID),
    InventoryNumber NVARCHAR(30) NOT NULL UNIQUE
);
IF OBJECT_ID(N'dbo.Loans', N'U') IS NULL
CREATE TABLE dbo.Loans (
    LoanID INT PRIMARY KEY,
    ReaderID INT NOT NULL REFERENCES dbo.Readers(ReaderID),
    CopyID INT NOT NULL REFERENCES dbo.Copies(CopyID),
    IssuedOn DATE NOT NULL,
    DueOn DATE NOT NULL,
    ReturnedOn DATE NULL,
    CONSTRAINT CK_Loans_Dates CHECK (
        DueOn >= IssuedOn AND (ReturnedOn IS NULL OR ReturnedOn >= IssuedOn)
    )
);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.Loans') AND name = N'UX_Loans_ActiveCopy')
    CREATE UNIQUE INDEX UX_Loans_ActiveCopy
    ON dbo.Loans(CopyID) WHERE ReturnedOn IS NULL;
GO
IF NOT EXISTS (SELECT 1 FROM dbo.Readers WHERE ReaderID = 1)
    INSERT dbo.Readers VALUES (1,N'Учебный читатель 1',N'AIN'),(2,N'Учебный читатель 2',N'AIN');
IF NOT EXISTS (SELECT 1 FROM dbo.Books WHERE BookID = 1)
    INSERT dbo.Books VALUES
        (1,N'Основы информатики',N'Учебный автор',2024),
        (2,N'Алгоритмы',N'Учебный автор',2023),
        (3,N'Базы данных',N'Учебный автор',2022);
IF NOT EXISTS (SELECT 1 FROM dbo.Copies WHERE CopyID = 1)
    INSERT dbo.Copies VALUES (1,1,N'LIB-001'),(2,1,N'LIB-002'),(3,2,N'LIB-003'),(4,3,N'LIB-004');
IF NOT EXISTS (SELECT 1 FROM dbo.Loans WHERE LoanID = 1)
    INSERT dbo.Loans VALUES (1,1,1,'20260301','20260315',NULL),(2,2,3,'20260302','20260316','20260310');
GO

-- Выданные книги и читатели.
SELECT r.FullName,b.Title,c.InventoryNumber,l.IssuedOn,l.DueOn,l.ReturnedOn
FROM dbo.Loans AS l
JOIN dbo.Readers AS r ON r.ReaderID=l.ReaderID
JOIN dbo.Copies AS c ON c.CopyID=l.CopyID
JOIN dbo.Books AS b ON b.BookID=c.BookID
ORDER BY l.IssuedOn;

-- Свободные экземпляры.
SELECT b.Title,c.InventoryNumber
FROM dbo.Copies AS c JOIN dbo.Books AS b ON b.BookID=c.BookID
WHERE NOT EXISTS (SELECT 1 FROM dbo.Loans AS l WHERE l.CopyID=c.CopyID AND l.ReturnedOn IS NULL);

-- Количество экземпляров по названию.
SELECT b.Title,COUNT(c.CopyID) AS CopiesCount
FROM dbo.Books AS b LEFT JOIN dbo.Copies AS c ON c.BookID=b.BookID
GROUP BY b.BookID,b.Title;

-- Просроченные выдачи на демонстрационную дату.
DECLARE @AsOf DATE='20260320';
SELECT r.FullName,b.Title,l.DueOn,DATEDIFF(day,l.DueOn,@AsOf) AS DaysOverdue
FROM dbo.Loans AS l
JOIN dbo.Readers AS r ON r.ReaderID=l.ReaderID
JOIN dbo.Copies AS c ON c.CopyID=l.CopyID
JOIN dbo.Books AS b ON b.BookID=c.BookID
WHERE l.ReturnedOn IS NULL AND l.DueOn < @AsOf;
