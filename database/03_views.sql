/*
  03_views.sql - view DB_TestDeveloper
  View lama di-DROP dulu lalu dibuat ulang.
*/

-- setting ini wajib ON untuk indexed view
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
GO

USE DB_TestDeveloper;
GO

/* vw_KaryawanLengkap
   Gabungan 8 tabel. Departemen induk pakai self join ke Departments.
   DetailKaryawan pakai LEFT JOIN supaya karyawan tanpa detail (data dummy)
   tetap muncul. Nama lengkap: bagian nama yang kosong dilewati, jadi tidak
   NULL walaupun MiddleName kosong. */
IF OBJECT_ID('dbo.vw_KaryawanLengkap', 'V') IS NOT NULL
    DROP VIEW dbo.vw_KaryawanLengkap;
GO

CREATE VIEW dbo.vw_KaryawanLengkap
AS
SELECT
    k.KaryawanID,
    ISNULL(dk.FirstName
           + ISNULL(' ' + NULLIF(dk.MiddleName, ''), '')
           + ISNULL(' ' + NULLIF(dk.LastName, ''), ''), '-') AS NamaLengkap,
    dk.EmailAddress,
    RTRIM(dk.HP)                 AS HP,
    k.BranchID,
    b.BranchFullName             AS NamaCabang,
    RTRIM(k.Dept_ID)             AS Dept_ID,
    RTRIM(d.dept_name)           AS NamaDepartemen,
    RTRIM(dp.dept_name)          AS NamaDepartemenInduk,
    RTRIM(k.OfficeID)            AS OfficeID,
    RTRIM(o.OfficeDescription)   AS NamaKantor,
    RTRIM(k.PositionID)          AS PositionID,
    RTRIM(p.PositionDescription) AS NamaPosisi,
    dk.Gender                    AS GenderTypeID,
    g.GenderTypeDescription      AS Gender,
    dk.MaritalStatus             AS MaritalStatusID,
    ms.MaritalStatusDescription  AS StatusPernikahan,
    k.Isactive,
    CASE WHEN k.Isactive = 1 THEN 'Aktif' ELSE 'Nonaktif' END AS StatusKaryawan
FROM dbo.Karyawan k
JOIN dbo.Branch b                ON b.BranchID = k.BranchID
JOIN dbo.Departments d           ON d.dept_id = k.Dept_ID
LEFT JOIN dbo.Departments dp     ON dp.dept_id = d.dept_parentid
JOIN dbo.TblOffice o             ON o.OfficeID = k.OfficeID
JOIN dbo.TblPosition p           ON p.PositionID = k.PositionID
LEFT JOIN dbo.DetailKaryawan dk  ON dk.KaryawanID = k.KaryawanID
LEFT JOIN dbo.TblGenderType g    ON g.GenderTypeID = dk.Gender
LEFT JOIN dbo.TblMaritalStatus ms ON ms.MaritalStatusID = dk.MaritalStatus;
GO

/* vw_AnggotaPlafond - hanya anggota yang valid dan belum di-void */
IF OBJECT_ID('dbo.vw_AnggotaPlafond', 'V') IS NOT NULL
    DROP VIEW dbo.vw_AnggotaPlafond;
GO

CREATE VIEW dbo.vw_AnggotaPlafond
AS
SELECT
    a.AnggotaID,
    a.KaryawanID,
    ISNULL(dk.FirstName
           + ISNULL(' ' + NULLIF(dk.MiddleName, ''), '')
           + ISNULL(' ' + NULLIF(dk.LastName, ''), ''), '-') AS NamaLengkap,
    a.BranchID,
    b.BranchFullName              AS NamaCabang,
    RTRIM(pl.PlafondDescription)  AS DeskripsiPlafond,
    pl.Amount
FROM dbo.Anggota a
JOIN dbo.Branch b               ON b.BranchID = a.BranchID
JOIN dbo.TblPlafond pl          ON pl.PlafondID = a.Plafond
LEFT JOIN dbo.DetailKaryawan dk ON dk.KaryawanID = a.KaryawanID
WHERE a.isValid = 1
  AND a.void = 0;
GO

/* vw_JumlahKaryawanPerCabang - indexed view
   Syarat indexed view: WITH SCHEMABINDING, nama tabel dbo.xxx, COUNT_BIG(*),
   tidak boleh OUTER JOIN. Jadi cabang tanpa karyawan aktif tidak muncul.
   Di SQL Server Express bacanya pakai WITH (NOEXPAND) supaya index-nya dipakai. */
IF OBJECT_ID('dbo.vw_JumlahKaryawanPerCabang', 'V') IS NOT NULL
    DROP VIEW dbo.vw_JumlahKaryawanPerCabang;
GO

CREATE VIEW dbo.vw_JumlahKaryawanPerCabang
WITH SCHEMABINDING
AS
SELECT
    b.BranchID,
    b.BranchFullName,
    COUNT_BIG(*) AS JumlahKaryawanAktif
FROM dbo.Karyawan k
JOIN dbo.Branch b ON b.BranchID = k.BranchID
WHERE k.Isactive = 1
GROUP BY b.BranchID, b.BranchFullName;
GO

CREATE UNIQUE CLUSTERED INDEX UCX_vw_JumlahKaryawanPerCabang
    ON dbo.vw_JumlahKaryawanPerCabang (BranchID);
GO
