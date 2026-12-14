/*
  02_index.sql - index + 10.000 data dummy Karyawan
  Jalankan setelah 01_schema.sql dan sample_data.sql.
*/

SET NOCOUNT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;  -- wajib ON untuk filtered index
GO

USE DB_TestDeveloper;
GO

/* 1. Index di kolom foreign key Karyawan.
   SQL Server tidak otomatis bikin index untuk FK. Tanpa index ini, JOIN ke
   tabel master dan cek "masih dipakai" waktu hapus data master jadi scan
   seluruh tabel Karyawan. */
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Karyawan_BranchID')
    CREATE NONCLUSTERED INDEX IX_Karyawan_BranchID ON dbo.Karyawan (BranchID);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Karyawan_Dept_ID')
    CREATE NONCLUSTERED INDEX IX_Karyawan_Dept_ID ON dbo.Karyawan (Dept_ID);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Karyawan_OfficeID')
    CREATE NONCLUSTERED INDEX IX_Karyawan_OfficeID ON dbo.Karyawan (OfficeID);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Karyawan_PositionID')
    CREATE NONCLUSTERED INDEX IX_Karyawan_PositionID ON dbo.Karyawan (PositionID);
GO

/* 2. Composite index untuk daftar karyawan aktif per cabang
   (WHERE Isactive = 1 AND BranchID = ...). Dua kolom filter jadi key supaya
   bisa Index Seek, Dept_ID dan PositionID di-INCLUDE supaya tidak perlu
   Key Lookup ke tabel. */
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Karyawan_Isactive_BranchID')
    CREATE NONCLUSTERED INDEX IX_Karyawan_Isactive_BranchID
        ON dbo.Karyawan (Isactive, BranchID)
        INCLUDE (Dept_ID, PositionID);
GO

/* 3. Email harus unik tapi boleh kosong. Filtered index hanya berisi baris
   yang emailnya terisi, jadi banyak NULL tetap boleh. */
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'UX_DetailKaryawan_EmailAddress')
    CREATE UNIQUE NONCLUSTERED INDEX UX_DetailKaryawan_EmailAddress
        ON dbo.DetailKaryawan (EmailAddress)
        WHERE EmailAddress IS NOT NULL;
GO

/* 4. Index Anggota per karyawan. Dipakai waktu cek apakah karyawan masih
   punya data anggota (usp_Karyawan_Delete) dan query plafond per karyawan.
   Plafond, isValid, void di-INCLUDE supaya query tidak perlu ke tabel lagi. */
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Anggota_KaryawanID')
    CREATE NONCLUSTERED INDEX IX_Anggota_KaryawanID
        ON dbo.Anggota (KaryawanID)
        INCLUDE (Plafond, isValid, void);
GO

/* 5. 10.000 data dummy Karyawan (DMY00001 - DMY10000).
   Hanya diisi kalau belum ada. */
IF NOT EXISTS (SELECT 1 FROM dbo.Karyawan WHERE KaryawanID LIKE 'DMY%')
BEGIN
    DECLARE @i int = 1;

    BEGIN TRAN;
    WHILE @i <= 10000
    BEGIN
        INSERT INTO dbo.Karyawan (KaryawanID, BranchID, Isactive, Dept_ID, OfficeID, PositionID)
        VALUES (
            'DMY' + RIGHT('00000' + CAST(@i AS varchar(5)), 5),
            CASE @i % 5 WHEN 0 THEN 'JKT01' WHEN 1 THEN 'BDG01' WHEN 2 THEN 'SBY01' WHEN 3 THEN 'MDN01' ELSE 'MKS01' END,
            CASE WHEN @i % 11 = 0 THEN 0 ELSE 1 END,
            CASE (@i / 5) % 5 WHEN 0 THEN 'FIN-ACC' WHEN 1 THEN 'FIN-TAX' WHEN 2 THEN 'OPS-IT-DEV' WHEN 3 THEN 'OPS-IT-INF' ELSE 'HRD-REC' END,
            CASE @i % 3 WHEN 0 THEN 'OFC-HO' WHEN 1 THEN 'OFC-KC' ELSE 'OFC-KCP' END,
            CASE (@i / 25) % 5 WHEN 0 THEN 'POS-STAFF' WHEN 1 THEN 'POS-ADM' WHEN 2 THEN 'POS-SPV' WHEN 3 THEN 'POS-MGR' ELSE 'POS-DIR' END
        );
        SET @i = @i + 1;
    END
    COMMIT;

    UPDATE STATISTICS dbo.Karyawan;
END
GO

/* 6. Data pribadi untuk karyawan dummy, supaya nama dan email tidak kosong
   di halaman Karyawan. Nama diambil dari daftar kecil berdasarkan nomor ID,
   email dibuat dari ID supaya tetap unik. */
INSERT INTO dbo.DetailKaryawan (KaryawanID, FirstName, LastName, EmailAddress, BirthDate, MaritalStatus, Gender)
SELECT k.KaryawanID,
       CASE x.n % 10 WHEN 0 THEN 'Agus'  WHEN 1 THEN 'Bayu'  WHEN 2 THEN 'Dimas' WHEN 3 THEN 'Fajar' WHEN 4 THEN 'Hendra'
                     WHEN 5 THEN 'Indah' WHEN 6 THEN 'Lina'  WHEN 7 THEN 'Maya'  WHEN 8 THEN 'Nadia' ELSE 'Putri' END,
       CASE (x.n / 10) % 10 WHEN 0 THEN 'Saputra'  WHEN 1 THEN 'Hidayat' WHEN 2 THEN 'Nugroho' WHEN 3 THEN 'Setiawan'
                            WHEN 4 THEN 'Kurniawan' WHEN 5 THEN 'Wibowo' WHEN 6 THEN 'Susanto' WHEN 7 THEN 'Gunawan'
                            WHEN 8 THEN 'Halim'     ELSE 'Purnama' END,
       LOWER(k.KaryawanID) + '@example.com',
       DATEADD(DAY, -(x.n % 9000), CAST('2000-12-31' AS datetime)),
       CASE WHEN x.n % 4 = 0 THEN 'S' ELSE 'M' END,
       CASE WHEN x.n % 10 < 5 THEN 'L' ELSE 'P' END
FROM dbo.Karyawan k
CROSS APPLY (SELECT CAST(RIGHT(k.KaryawanID, 5) AS int) AS n) x
WHERE k.KaryawanID LIKE 'DMY%'
  AND NOT EXISTS (SELECT 1 FROM dbo.DetailKaryawan d WHERE d.KaryawanID = k.KaryawanID);
GO

/* Query untuk execution plan (screenshot di docs/execution-plan.png).
   Hasilnya Index Seek di IX_Karyawan_Isactive_BranchID. */
SELECT KaryawanID, BranchID, Dept_ID, PositionID
FROM dbo.Karyawan
WHERE Isactive = 1
  AND BranchID = 'JKT01';
GO
