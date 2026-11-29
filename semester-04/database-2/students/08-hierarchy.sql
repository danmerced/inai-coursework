USE INAI_Students;
GO
-- Lesson 8: derive insert levels from actual foreign keys, not from
-- the undocumented sp_MSdependencies. Level 0 has no referenced parent.
;WITH dependencies AS (
    SELECT DISTINCT parent_object_id AS child_id, referenced_object_id AS parent_id
    FROM sys.foreign_keys
), tree AS (
    SELECT t.object_id, 0 AS dependency_level
    FROM sys.tables t
    WHERE NOT EXISTS(SELECT 1 FROM dependencies d WHERE d.child_id=t.object_id)
    UNION ALL
    SELECT d.child_id, tree.dependency_level+1
    FROM tree JOIN dependencies d ON d.parent_id=tree.object_id
), levels AS (
    SELECT object_id,MAX(dependency_level) AS dependency_level FROM tree GROUP BY object_id
)
SELECT SCHEMA_NAME(t.schema_id) AS schema_name,t.name AS table_name,l.dependency_level
FROM sys.tables t LEFT JOIN levels l ON l.object_id=t.object_id
ORDER BY l.dependency_level,t.name
OPTION(MAXRECURSION 100);
-- Insert in ascending order; delete in descending order.
IF (SELECT COUNT(*) FROM dbo.student)<>20 OR (SELECT COUNT(*) FROM dbo.kontakty)<>60
    THROW 51100,'Expected 20 students and 60 contacts',1;
IF (SELECT COUNT(*) FROM dbo.gruppa)<>2 OR
   (SELECT COUNT(DISTINCT g.id_kafedra) FROM dbo.gruppa g)<>2 OR
   (SELECT COUNT(DISTINCT k.id_fakultet) FROM dbo.gruppa g JOIN dbo.kafedra k ON g.id_kafedra=k.id_kafedra)<>2
    THROW 51101,'Expected groups in different departments and faculties',1;
IF EXISTS(SELECT g.id_gruppa FROM dbo.gruppa g LEFT JOIN dbo.student s ON s.id_gruppa=g.id_gruppa
    GROUP BY g.id_gruppa HAVING COUNT(s.id_student)<>10)
    THROW 51102,'Each group must have ten students',1;
IF EXISTS(SELECT s.id_student FROM dbo.student s LEFT JOIN dbo.kontakty k ON s.id_student=k.id_student
    GROUP BY s.id_student HAVING COUNT(k.id_kontakty)<>3 OR COUNT(DISTINCT k.id_tip_kont)<>3)
    THROW 51103,'Each student must have three distinct contact types',1;
PRINT 'Lesson 8 checks passed';
GO
