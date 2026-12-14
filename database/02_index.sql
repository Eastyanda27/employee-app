/* =====================================================================
   02_index.sql
   Index untuk DB_TestDeveloper + 10.000 baris dummy Karyawan untuk
   membuktikan Index Seek. Jalankan setelah 01_schema.sql dan
   sample_data.sql.

   Aman dijalankan berulang:
   - index dibuat hanya jika belum ada di sys.indexes
   - data dummy hanya menambah baris yang belum ada
   ===================================================================== */

SET NOCOUNT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;   -- wajib ON untuk filtered index
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
GO

USE DB_TestDeveloper;
GO

/* =====================================================================
   1. Nonclustered index pada kolom foreign key Karyawan

   Alasan: SQL Server TIDAK otomatis membuat index untuk foreign key.
   Tanpa index ini:
   - JOIN Karyawan ke Branch/Departments/TblOffice/TblPosition (misalnya
     di vw_KaryawanLengkap) harus scan seluruh Karyawan;
   - DELETE di tabel induk (misalnya usp_Branch_Delete) harus scan
     Karyawan untuk mengecek apakah baris induk masih dipakai, dan
     selama itu memegang lock lebih lama.
   Dengan index, pengecekan dan JOIN cukup melakukan seek.
   ===================================================================== */
IF NOT EXISTS (SELECT 1 FROM sys.indexes
               WHERE name = N'IX_Karyawan_BranchID' AND object_id = OBJECT_ID(N'dbo.Karyawan'))
    CREATE NONCLUSTERED INDEX IX_Karyawan_BranchID ON dbo.Karyawan (BranchID);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes
               WHERE name = N'IX_Karyawan_Dept_ID' AND object_id = OBJECT_ID(N'dbo.Karyawan'))
    CREATE NONCLUSTERED INDEX IX_Karyawan_Dept_ID ON dbo.Karyawan (Dept_ID);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes
               WHERE name = N'IX_Karyawan_OfficeID' AND object_id = OBJECT_ID(N'dbo.Karyawan'))
    CREATE NONCLUSTERED INDEX IX_Karyawan_OfficeID ON dbo.Karyawan (OfficeID);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes
               WHERE name = N'IX_Karyawan_PositionID' AND object_id = OBJECT_ID(N'dbo.Karyawan'))
    CREATE NONCLUSTERED INDEX IX_Karyawan_PositionID ON dbo.Karyawan (PositionID);
GO

/* =====================================================================
   2. Composite index Karyawan (Isactive, BranchID)
      INCLUDE (Dept_ID, PositionID)

   Alasan: menu "daftar karyawan aktif per cabang" selalu memfilter
   WHERE Isactive = 1 AND BranchID = @BranchID.
   - Kedua kolom filter menjadi key, sehingga SQL Server langsung seek
     ke rentang (Isactive, BranchID) yang dicari.
   - Dept_ID dan PositionID di-INCLUDE (hanya disimpan di level leaf,
     tidak ikut diurutkan) sehingga query yang menampilkan kolom itu
     tidak perlu Key Lookup ke clustered index. KaryawanID sebagai
     clustered key sudah otomatis ikut di setiap nonclustered index.
   - Isactive diletakkan di depan karena filter ini selalu memakai
     equality pada kedua kolom; index juga bisa dipakai untuk query
     "semua karyawan aktif" tanpa filter cabang.
   ===================================================================== */
IF NOT EXISTS (SELECT 1 FROM sys.indexes
               WHERE name = N'IX_Karyawan_Isactive_BranchID' AND object_id = OBJECT_ID(N'dbo.Karyawan'))
    CREATE NONCLUSTERED INDEX IX_Karyawan_Isactive_BranchID
        ON dbo.Karyawan (Isactive, BranchID)
        INCLUDE (Dept_ID, PositionID);
GO

/* =====================================================================
   3. Unique filtered index DetailKaryawan (EmailAddress)
      WHERE EmailAddress IS NOT NULL

   Alasan: EmailAddress wajib unik, tetapi boleh kosong.
   - UNIQUE constraint biasa menganggap NULL sebagai satu nilai, sehingga
     hanya satu karyawan yang boleh tanpa email.
   - Filtered index hanya berisi baris yang emailnya terisi: keunikan
     berlaku untuk email yang ada, dan banyak baris NULL tetap boleh.
   - Index ini juga mempercepat pencarian / cek duplikat berdasarkan
     email di stored procedure.
   ===================================================================== */
IF NOT EXISTS (SELECT 1 FROM sys.indexes
               WHERE name = N'UX_DetailKaryawan_EmailAddress' AND object_id = OBJECT_ID(N'dbo.DetailKaryawan'))
    CREATE UNIQUE NONCLUSTERED INDEX UX_DetailKaryawan_EmailAddress
        ON dbo.DetailKaryawan (EmailAddress)
        WHERE EmailAddress IS NOT NULL;
GO

/* =====================================================================
   4. Nonclustered index Anggota (KaryawanID)
      INCLUDE (Plafond, isValid, void)

   Alasan:
   - KaryawanID adalah foreign key ke Karyawan. usp_Karyawan_Delete harus
     mengecek "apakah karyawan masih punya data di Anggota"; tanpa index
     ini setiap pengecekan menjadi scan Anggota.
   - Plafond, isValid, dan void di-INCLUDE karena query keanggotaan per
     karyawan (vw_AnggotaPlafond, laporan plafond) membaca dan memfilter
     kolom tersebut. Index menjadi covering, tanpa Key Lookup.
   ===================================================================== */
IF NOT EXISTS (SELECT 1 FROM sys.indexes
               WHERE name = N'IX_Anggota_KaryawanID' AND object_id = OBJECT_ID(N'dbo.Anggota'))
    CREATE NONCLUSTERED INDEX IX_Anggota_KaryawanID
        ON dbo.Anggota (KaryawanID)
        INCLUDE (Plafond, isValid, void);
GO

/* =====================================================================
   5. 10.000 baris dummy di Karyawan

   ID dummy: DMY00001 .. DMY10000. Cabang, departemen, kantor, dan
   posisi dibagi rata dari data master yang ada. Pembaginya bertingkat
   (cabang = n mod jumlah cabang, departemen = (n / jumlah cabang) mod
   jumlah departemen, dst.), sehingga setiap kombinasi cabang,
   departemen, dan posisi muncul merata, tidak selalu berpasangan.
   Sekitar 1 dari 11 karyawan dibuat nonaktif (n mod 11 = 0).
   Tanpa CTE: deret angka dan daftar master disimpan di temp table,
   lalu dihapus dengan DROP TABLE di akhir.
   ===================================================================== */
IF NOT EXISTS (SELECT 1 FROM dbo.Branch)
   OR NOT EXISTS (SELECT 1 FROM dbo.Departments)
   OR NOT EXISTS (SELECT 1 FROM dbo.TblOffice)
   OR NOT EXISTS (SELECT 1 FROM dbo.TblPosition)
BEGIN
    ;THROW 50000, 'Data master kosong. Jalankan sample_data.sql sebelum 02_index.sql.', 1;
END
GO

IF OBJECT_ID(N'tempdb..#Numbers')  IS NOT NULL DROP TABLE #Numbers;
IF OBJECT_ID(N'tempdb..#Branch')   IS NOT NULL DROP TABLE #Branch;
IF OBJECT_ID(N'tempdb..#Dept')     IS NOT NULL DROP TABLE #Dept;
IF OBJECT_ID(N'tempdb..#Office')   IS NOT NULL DROP TABLE #Office;
IF OBJECT_ID(N'tempdb..#Position') IS NOT NULL DROP TABLE #Position;

-- deret angka 1..10000
SELECT TOP (10000)
       ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
INTO #Numbers
FROM sys.all_columns AS a
CROSS JOIN sys.all_columns AS b;

-- daftar master bernomor 0..(jumlah-1), untuk dibagi rata dengan modulo
SELECT ROW_NUMBER() OVER (ORDER BY BranchID) - 1   AS rn, BranchID   INTO #Branch   FROM dbo.Branch;
SELECT ROW_NUMBER() OVER (ORDER BY dept_id) - 1    AS rn, dept_id    INTO #Dept     FROM dbo.Departments;
SELECT ROW_NUMBER() OVER (ORDER BY OfficeID) - 1   AS rn, OfficeID   INTO #Office   FROM dbo.TblOffice;
SELECT ROW_NUMBER() OVER (ORDER BY PositionID) - 1 AS rn, PositionID INTO #Position FROM dbo.TblPosition;

DECLARE @BranchCount   int = (SELECT COUNT(*) FROM #Branch),
        @DeptCount     int = (SELECT COUNT(*) FROM #Dept),
        @OfficeCount   int = (SELECT COUNT(*) FROM #Office),
        @PositionCount int = (SELECT COUNT(*) FROM #Position);

INSERT INTO dbo.Karyawan (KaryawanID, BranchID, Isactive, Dept_ID, OfficeID, PositionID)
SELECT 'DMY' + RIGHT('00000' + CAST(num.n AS varchar(5)), 5),
       b.BranchID,
       CASE WHEN num.n % 11 = 0 THEN 0 ELSE 1 END,
       d.dept_id,
       o.OfficeID,
       p.PositionID
FROM #Numbers AS num
JOIN #Branch   AS b ON b.rn = num.n % @BranchCount
JOIN #Dept     AS d ON d.rn = (num.n / @BranchCount) % @DeptCount
JOIN #Position AS p ON p.rn = (num.n / (@BranchCount * @DeptCount)) % @PositionCount
JOIN #Office   AS o ON o.rn = num.n % @OfficeCount
WHERE NOT EXISTS (SELECT 1 FROM dbo.Karyawan AS k
                  WHERE k.KaryawanID = 'DMY' + RIGHT('00000' + CAST(num.n AS varchar(5)), 5));

PRINT CAST(@@ROWCOUNT AS varchar(10)) + ' baris dummy ditambahkan ke Karyawan.';

DROP TABLE #Numbers;
DROP TABLE #Branch;
DROP TABLE #Dept;
DROP TABLE #Office;
DROP TABLE #Position;
GO

-- statistik diperbarui agar optimizer langsung memakai distribusi data terbaru
UPDATE STATISTICS dbo.Karyawan WITH FULLSCAN;
GO

/* =====================================================================
   Query uji execution plan (Soal 1, Indexing no. 5)

   Di SSMS: aktifkan "Include Actual Execution Plan" (Ctrl+M), lalu
   jalankan query di bawah. Plan yang diharapkan:
   Index Seek (NonClustered) pada [Karyawan].[IX_Karyawan_Isactive_BranchID],
   bukan Table Scan / Clustered Index Scan, tanpa Key Lookup karena
   kolom yang dipilih tercakup oleh key + INCLUDE + clustered key.
   Screenshot disimpan di docs/execution-plan.png.
   ===================================================================== */
SELECT KaryawanID, BranchID, Dept_ID, PositionID
FROM dbo.Karyawan
WHERE Isactive = 1
  AND BranchID = 'JKT01';
GO
