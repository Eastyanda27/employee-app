/* =====================================================================
   sample_data.sql
   Data contoh untuk DB_TestDeveloper. Jalankan setelah 01_schema.sql.

   Aman dijalankan berulang: setiap INSERT hanya menambah baris yang
   belum ada (WHERE NOT EXISTS). ModifiedDate tidak diisi manual,
   memakai DEFAULT GETDATE().
   ===================================================================== */

SET NOCOUNT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

USE DB_TestDeveloper;
GO

/* --- TblMaritalStatus --- */
INSERT INTO dbo.TblMaritalStatus (MaritalStatusID, MaritalStatusDescription)
SELECT v.ID, v.Descr
FROM (VALUES
        ('S', 'Belum Menikah'),
        ('M', 'Menikah'),
        ('D', 'Cerai Hidup'),
        ('W', 'Cerai Mati')
     ) AS v (ID, Descr)
WHERE NOT EXISTS (SELECT 1 FROM dbo.TblMaritalStatus t WHERE t.MaritalStatusID = v.ID);
GO

/* --- TblGenderType --- */
INSERT INTO dbo.TblGenderType (GenderTypeID, GenderTypeDescription)
SELECT v.ID, v.Descr
FROM (VALUES
        ('L', 'Laki-laki'),
        ('P', 'Perempuan')
     ) AS v (ID, Descr)
WHERE NOT EXISTS (SELECT 1 FROM dbo.TblGenderType t WHERE t.GenderTypeID = v.ID);
GO

/* --- TblPosition --- */
INSERT INTO dbo.TblPosition (PositionID, PositionDescription)
SELECT v.ID, v.Descr
FROM (VALUES
        (N'POS-DIR',   N'Direktur'),
        (N'POS-MGR',   N'Manager'),
        (N'POS-SPV',   N'Supervisor'),
        (N'POS-STAFF', N'Staff'),
        (N'POS-ADM',   N'Admin')
     ) AS v (ID, Descr)
WHERE NOT EXISTS (SELECT 1 FROM dbo.TblPosition t WHERE t.PositionID = v.ID);
GO

/* --- TblOffice --- */
INSERT INTO dbo.TblOffice (OfficeID, OfficeDescription)
SELECT v.ID, v.Descr
FROM (VALUES
        (N'OFC-HO',  N'Kantor Pusat'),
        (N'OFC-KC',  N'Kantor Cabang'),
        (N'OFC-KCP', N'Kantor Cabang Pembantu')
     ) AS v (ID, Descr)
WHERE NOT EXISTS (SELECT 1 FROM dbo.TblOffice t WHERE t.OfficeID = v.ID);
GO

/* --- Departments (4 level, untuk uji usp_Departments_GetTree) ---
   Induk dan anak dimasukkan dalam satu statement: FK self reference
   divalidasi setelah statement selesai, jadi urutan baris aman. */
INSERT INTO dbo.Departments (dept_id, dept_parentid, dept_name)
SELECT v.ID, v.ParentID, v.Name
FROM (VALUES
        (N'DIR',        NULL,         N'Direksi'),
        (N'FIN',        N'DIR',       N'Keuangan'),
        (N'FIN-ACC',    N'FIN',       N'Akuntansi'),
        (N'FIN-TAX',    N'FIN',       N'Perpajakan'),
        (N'OPS',        N'DIR',       N'Operasional'),
        (N'OPS-IT',     N'OPS',       N'Teknologi Informasi'),
        (N'OPS-IT-DEV', N'OPS-IT',    N'Pengembangan Aplikasi'),
        (N'OPS-IT-INF', N'OPS-IT',    N'Infrastruktur'),
        (N'HRD',        N'DIR',       N'Sumber Daya Manusia'),
        (N'HRD-REC',    N'HRD',       N'Rekrutmen')
     ) AS v (ID, ParentID, Name)
WHERE NOT EXISTS (SELECT 1 FROM dbo.Departments t WHERE t.dept_id = v.ID);
GO

/* --- TblPlafond --- */
INSERT INTO dbo.TblPlafond (PlafondID, Amount, PlafondDescription)
SELECT v.ID, v.Amount, v.Descr
FROM (VALUES
        (N'PLF-BRONZE',   CAST( 5000000 AS money), N'Plafond Bronze'),
        (N'PLF-SILVER',   CAST(10000000 AS money), N'Plafond Silver'),
        (N'PLF-GOLD',     CAST(25000000 AS money), N'Plafond Gold'),
        (N'PLF-PLATINUM', CAST(50000000 AS money), N'Plafond Platinum')
     ) AS v (ID, Amount, Descr)
WHERE NOT EXISTS (SELECT 1 FROM dbo.TblPlafond t WHERE t.PlafondID = v.ID);
GO

/* --- Branch --- */
INSERT INTO dbo.Branch (BranchID, BranchFullName, BranchAddress)
SELECT v.ID, v.Name, v.Addr
FROM (VALUES
        ('JKT01', 'Cabang Jakarta Pusat', 'Jl. M.H. Thamrin No. 1, Jakarta Pusat'),
        ('BDG01', 'Cabang Bandung',       'Jl. Asia Afrika No. 10, Bandung'),
        ('SBY01', 'Cabang Surabaya',      'Jl. Tunjungan No. 25, Surabaya'),
        ('MDN01', 'Cabang Medan',         'Jl. Gatot Subroto No. 40, Medan'),
        ('MKS01', 'Cabang Makassar',      'Jl. Penghibur No. 8, Makassar')
     ) AS v (ID, Name, Addr)
WHERE NOT EXISTS (SELECT 1 FROM dbo.Branch t WHERE t.BranchID = v.ID);
GO

/* --- Karyawan --- */
INSERT INTO dbo.Karyawan (KaryawanID, BranchID, Isactive, Dept_ID, OfficeID, PositionID)
SELECT v.ID, v.BranchID, v.Isactive, v.DeptID, v.OfficeID, v.PositionID
FROM (VALUES
        ('K0001', 'JKT01', 1, N'DIR',        N'OFC-HO',  N'POS-DIR'),
        ('K0002', 'JKT01', 1, N'FIN',        N'OFC-HO',  N'POS-MGR'),
        ('K0003', 'JKT01', 1, N'FIN-ACC',    N'OFC-HO',  N'POS-STAFF'),
        ('K0004', 'JKT01', 1, N'OPS-IT-DEV', N'OFC-HO',  N'POS-SPV'),
        ('K0005', 'JKT01', 1, N'OPS-IT-DEV', N'OFC-HO',  N'POS-STAFF'),
        ('K0006', 'BDG01', 1, N'OPS',        N'OFC-KC',  N'POS-MGR'),
        ('K0007', 'BDG01', 1, N'HRD-REC',    N'OFC-KC',  N'POS-STAFF'),
        ('K0008', 'SBY01', 1, N'FIN-TAX',    N'OFC-KC',  N'POS-SPV'),
        ('K0009', 'SBY01', 0, N'OPS-IT-INF', N'OFC-KC',  N'POS-STAFF'),
        ('K0010', 'MDN01', 1, N'HRD',        N'OFC-KCP', N'POS-ADM'),
        ('K0011', 'MKS01', 1, N'OPS',        N'OFC-KCP', N'POS-SPV'),
        ('K0012', 'MKS01', 0, N'FIN-ACC',    N'OFC-KCP', N'POS-STAFF')
     ) AS v (ID, BranchID, Isactive, DeptID, OfficeID, PositionID)
WHERE NOT EXISTS (SELECT 1 FROM dbo.Karyawan t WHERE t.KaryawanID = v.ID);
GO

/* --- DetailKaryawan (sebagian tanpa MiddleName/LastName untuk uji nama lengkap) --- */
INSERT INTO dbo.DetailKaryawan
    (KaryawanID, FirstName, MiddleName, LastName, EmailAddress, Phone,
     BirthDate, BirthPlace, MaritalStatus, Gender, Other, HP)
SELECT v.ID, v.FirstName, v.MiddleName, v.LastName, v.Email, v.Phone,
       v.BirthDate, v.BirthPlace, v.Marital, v.Gender, v.Other, v.HP
FROM (VALUES
        ('K0001', 'Budi',    'Santoso', 'Wijaya',   'budi.wijaya@example.com',    '021-5550001', CAST('1975-03-12' AS datetime), N'Jakarta',    'M', 'L', NULL,               N'081200000001'),
        ('K0002', 'Siti',    NULL,      'Rahmawati','siti.rahmawati@example.com', '021-5550002', CAST('1982-07-25' AS datetime), N'Bogor',      'M', 'P', NULL,               N'081200000002'),
        ('K0003', 'Andi',    NULL,      'Pratama',  'andi.pratama@example.com',   NULL,          CAST('1995-11-02' AS datetime), N'Depok',      'S', 'L', NULL,               N'081200000003'),
        ('K0004', 'Dewi',    'Ayu',     'Lestari',  'dewi.lestari@example.com',   NULL,          CAST('1990-01-18' AS datetime), N'Bekasi',     'M', 'P', NULL,               N'081200000004'),
        ('K0005', 'Rizky',   NULL,      NULL,       'rizky@example.com',          NULL,          CAST('1998-06-30' AS datetime), N'Tangerang',  'S', 'L', N'Karyawan kontrak', N'081200000005'),
        ('K0006', 'Agus',    NULL,      'Setiawan', 'agus.setiawan@example.com',  '022-5550006', CAST('1980-09-09' AS datetime), N'Bandung',    'M', 'L', NULL,               N'081200000006'),
        ('K0007', 'Rina',    NULL,      'Marlina',  NULL,                         NULL,          CAST('1996-04-14' AS datetime), N'Cimahi',     'S', 'P', NULL,               N'081200000007'),
        ('K0008', 'Hendra',  'Putra',   'Gunawan',  'hendra.gunawan@example.com', '031-5550008', CAST('1987-12-01' AS datetime), N'Surabaya',   'D', 'L', NULL,               N'081200000008'),
        ('K0009', 'Maya',    NULL,      'Sari',     'maya.sari@example.com',      NULL,          CAST('1993-02-20' AS datetime), N'Sidoarjo',   'S', 'P', N'Resign 2026',      N'081200000009'),
        ('K0010', 'Yusuf',   NULL,      'Hidayat',  'yusuf.hidayat@example.com',  '061-5550010', CAST('1985-08-17' AS datetime), N'Medan',      'W', 'L', NULL,               N'081200000010'),
        ('K0011', 'Nurul',   'Fitri',   'Hasanah',  'nurul.hasanah@example.com',  NULL,          CAST('1991-05-05' AS datetime), N'Makassar',   'M', 'P', NULL,               N'081200000011'),
        ('K0012', 'Fajar',   NULL,      NULL,       NULL,                         NULL,          NULL,                           NULL,          'S', 'L', N'Nonaktif',         NULL)
     ) AS v (ID, FirstName, MiddleName, LastName, Email, Phone, BirthDate, BirthPlace, Marital, Gender, Other, HP)
WHERE NOT EXISTS (SELECT 1 FROM dbo.DetailKaryawan t WHERE t.KaryawanID = v.ID);
GO

/* --- Anggota (termasuk 1 tidak valid dan 1 void untuk uji vw_AnggotaPlafond) --- */
INSERT INTO dbo.Anggota (AnggotaID, BranchID, KaryawanID, Plafond, isValid, void)
SELECT v.ID, v.BranchID, v.KaryawanID, v.Plafond, v.isValid, v.void
FROM (VALUES
        ('AGT-0001', 'JKT01', 'K0001', N'PLF-PLATINUM', 1, 0),
        ('AGT-0002', 'JKT01', 'K0002', N'PLF-GOLD',     1, 0),
        ('AGT-0003', 'JKT01', 'K0003', N'PLF-SILVER',   1, 0),
        ('AGT-0004', 'JKT01', 'K0004', N'PLF-SILVER',   1, 0),
        ('AGT-0005', 'BDG01', 'K0006', N'PLF-GOLD',     1, 0),
        ('AGT-0006', 'BDG01', 'K0007', N'PLF-BRONZE',   0, 0),
        ('AGT-0007', 'SBY01', 'K0008', N'PLF-SILVER',   1, 0),
        ('AGT-0008', 'SBY01', 'K0009', N'PLF-BRONZE',   1, 1),
        ('AGT-0009', 'MDN01', 'K0010', N'PLF-BRONZE',   1, 0),
        ('AGT-0010', 'MKS01', 'K0011', N'PLF-SILVER',   1, 0)
     ) AS v (ID, BranchID, KaryawanID, Plafond, isValid, void)
WHERE NOT EXISTS (SELECT 1 FROM dbo.Anggota t WHERE t.AnggotaID = v.ID);
GO

PRINT 'DB_TestDeveloper: data contoh siap.';
GO
