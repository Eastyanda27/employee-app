/* Tampilkan execution plan query uji 02_index.sql (Soal 1, Indexing no. 5).
   Jalankan:
   sqlcmd -S localhost\SQLEXPRESS -U sa -d DB_TestDeveloper -I -W -i docs\explain-plan.sql
   Hasil yang diharapkan: Index Seek pada IX_Karyawan_Isactive_BranchID. */

SET NOCOUNT ON;
GO

SET SHOWPLAN_TEXT ON;
GO

SELECT KaryawanID, BranchID, Dept_ID, PositionID
FROM dbo.Karyawan
WHERE Isactive = 1
  AND BranchID = 'JKT01';
GO

SET SHOWPLAN_TEXT OFF;
GO
