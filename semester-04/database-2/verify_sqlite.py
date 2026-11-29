"""Portable tests for the supplied demo data and SELECT queries.

The stored-procedure SELECT bodies are also executed against the matching
SQLite schema. This checks their query results, not T-SQL compilation,
stored procedures, locking, or server-specific transaction behavior.
"""
from pathlib import Path
import re
import sqlite3
import unittest

ROOT = Path(__file__).resolve().parent


def read(path):
    return (ROOT / path).read_text(encoding="utf-8")


def database(folder):
    db = sqlite3.connect(":memory:")
    db.execute("PRAGMA foreign_keys=ON")
    db.executescript(read(f"{folder}/schema.sql"))
    return db


def statements(path):
    # The lesson query files contain only semicolon-terminated SELECTs.
    sql = re.sub(r"--[^\n]*", "", read(path))
    return [part.strip() for part in sql.split(";") if part.strip()]


class DatabaseTests(unittest.TestCase):
    def test_contacts_data(self):
        with database("contacts") as db:
            for table, count in (("tip_klienta", 6), ("field_of_industry", 6),
                                 ("tip_kontaktov", 6), ("district", 6),
                                 ("klient", 12), ("kontakty", 72)):
                self.assertEqual(db.execute(f"SELECT COUNT(*) FROM {table}").fetchone()[0], count)
            self.assertEqual(db.execute("PRAGMA foreign_key_check").fetchall(), [])
            self.assertEqual(db.execute(
                "SELECT COUNT(*) FROM (SELECT id_klient FROM kontakty GROUP BY id_klient "
                "HAVING COUNT(DISTINCT id_tip_kontaktov)=6)").fetchone()[0], 12)

    def test_contacts_queries(self):
        with database("contacts") as db:
            queries = statements("contacts/queries.sql")
            self.assertEqual(len(queries), 35)
            rows = [db.execute(query).fetchall() for query in queries]
            self.assertEqual(rows[0], [(1, "Клиент 1", "Асанов")])
            self.assertEqual(len(rows[1]), 6)
            self.assertEqual(len(rows[20]), 30)  # first five clients
            self.assertEqual(sum(r[-1] for r in rows[14]), 12)  # clients by district
            self.assertEqual(rows[33], [])  # HAVING excludes six-contact clients
            self.assertTrue(all(row for i, row in enumerate(rows) if i != 33))

    def test_fk_and_rollback(self):
        with database("contacts") as db:
            with self.assertRaises(sqlite3.IntegrityError):
                db.execute("DELETE FROM tip_klienta WHERE id_tip_klienta=6")
            db.rollback()
            db.execute("DELETE FROM kontakty WHERE id_klient>10")
            self.assertEqual(db.execute("SELECT COUNT(*) FROM kontakty").fetchone()[0], 60)
            db.rollback()
            self.assertEqual(db.execute("SELECT COUNT(*) FROM kontakty").fetchone()[0], 72)

    def test_student_groups(self):
        with database("students") as db:
            self.assertEqual(db.execute("PRAGMA foreign_key_check").fetchall(), [])
            self.assertEqual(db.execute("SELECT COUNT(*) FROM student").fetchone()[0], 20)
            self.assertEqual(db.execute("SELECT COUNT(*) FROM kontakty").fetchone()[0], 60)
            self.assertEqual(db.execute("SELECT id_gruppa,COUNT(*) FROM student GROUP BY id_gruppa ORDER BY id_gruppa").fetchall(),
                             [(1, 10), (2, 10)])
            self.assertEqual(db.execute("SELECT COUNT(DISTINCT fakultet),COUNT(DISTINCT kafedra) FROM student_details").fetchone(),
                             (2, 2))
            self.assertEqual(db.execute("SELECT COUNT(*) FROM (SELECT id_student FROM kontakty GROUP BY id_student "
                                        "HAVING COUNT(DISTINCT id_tip_kont)=3)").fetchone()[0], 20)
            queries = statements("students/queries.sql")
            rows = [db.execute(query).fetchall() for query in queries]
            self.assertEqual(len(rows[0]), 10)
            for group in rows[1:-1]:
                self.assertEqual(sum(row[-1] for row in group), 20)
            self.assertTrue(all(row[-1] == 3 for row in rows[-1]))

    def test_flower_procedure_selects(self):
        # Execute the same SELECT expressions with parameters in SQLite.
        # SQL Server procedures are independently exercised by verify-mssql.sql.
        sql = read("flower-shop/09-procedures.sql")
        bodies = dict(re.findall(
            r"CREATE OR ALTER PROCEDURE dbo\.(\w+)[^\n]*\nAS\s+BEGIN\s+SET NOCOUNT ON;\s*(.*?)\s*END;\s*GO",
            sql, flags=re.S))
        self.assertEqual(len(bodies), 24)
        calls = re.findall(r"EXEC dbo\.(\w+)([^;]*);", read("flower-shop/09-call-procedures.sql"))
        self.assertEqual(set(bodies), {name for name, _ in calls})
        self.assertEqual(len(calls), 24)
        expected_counts = [4, 3, 2, 3, 2, 4, 2, 1, 4, 2, 3, 3, 4, 3, 3, 1, 2, 2, 1, 2, 1, 2, 2, 3]
        with database("flower-shop") as db:
            self.assertEqual(db.execute("PRAGMA foreign_key_check").fetchall(), [])
            for (name, args), expected in zip(calls, expected_counts):
                with self.subTest(procedure=name):
                    params = {key: value[1:-1] if value.startswith("'") else int(value)
                              for key, value in re.findall(r"@(\w+)\s*=\s*('[^']*'|\d+)", args)}
                    result = db.execute(bodies[name].lstrip(";"), params).fetchall()
                    self.assertEqual(len(result), expected)
                    if name == "ProductBalance":
                        self.assertEqual(set(result), {("Rose", 0, 60, 8, 52),
                                                       ("Tulip", 0, 30, 2, 28),
                                                       ("Vase", 0, 10, 2, 8)})
                    elif name == "SalePaymentMethods":
                        self.assertEqual(result, [("Card", 1150)])
                    elif name == "ClientOrders":
                        self.assertEqual([r[-1] for r in result], [760, 390])

    def test_triggers(self):
        with sqlite3.connect(":memory:") as db:
            db.executescript(read("sql-exercises/10-triggers-sqlite.sql"))
            self.assertEqual(db.execute("SELECT * FROM products ORDER BY id").fetchall(), [(1, 250), (2, 300)])
            self.assertEqual(db.execute("SELECT * FROM audit").fetchall(), [(1, 150, 250)])
            for sql in ("INSERT INTO products VALUES(3,0)", "UPDATE products SET price=-1 WHERE id=1",
                        "INSERT INTO expensive VALUES(3,100)"):
                with self.assertRaises(sqlite3.IntegrityError):
                    db.execute(sql)
            self.assertEqual(db.execute("SELECT COUNT(*) FROM products").fetchone()[0], 2)

    def test_joins_and_cursor_equivalent(self):
        with sqlite3.connect(":memory:") as db:
            # RIGHT/FULL JOIN require SQLite 3.39+. They are always part of
            # the native SQL Server exercise; skip only on older SQLite.
            if sqlite3.sqlite_version_info < (3, 39):
                self.skipTest("RIGHT/FULL JOIN require SQLite 3.39")
            queries = statements("sql-exercises/12-joins.sql")
            for sql in queries[:4]:
                db.execute(sql)
            self.assertEqual([len(db.execute(sql).fetchall()) for sql in queries[4:]], [2, 3, 3, 4])
        with database("contacts") as db:
            self.assertEqual(db.execute("SELECT k.id_klient,COUNT(c.id_kontakty) FROM klient k "
                                        "LEFT JOIN kontakty c ON k.id_klient=c.id_klient "
                                        "GROUP BY k.id_klient ORDER BY k.id_klient").fetchall(),
                             [(i, 6) for i in range(1, 13)])


if __name__ == "__main__":
    unittest.main(verbosity=2)
