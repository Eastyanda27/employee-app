/* =====================================================================
   03_views.sql
   View untuk DB_TestDeveloper. Jalankan setelah 01_schema.sql.

   Aman dijalankan berulang: setiap view di-DROP jika sudah ada
   (IF OBJECT_ID(...) IS NOT NULL DROP VIEW), lalu CREATE ulang.
   Tidak ada SELECT *: semua kolom disebut eksplisit.

   Kolom nchar (misalnya dept_name, PositionDescription) selalu
   berisi spasi sampai panjang penuh, jadi dirapikan dengan RTRIM.
   ===================================================================== */

SET NOCOUNT ON;
-- opsi berikut wajib ON saat membuat indexed view (vw_JumlahKaryawanPerCabang)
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

/* =====================================================================
   1. vw_KaryawanLengkap
   Data karyawan lengkap dari 8 tabel:
   Karyawan, DetailKaryawan, Branch, Departments (+ self join untuk
   departemen induk), TblOffice, TblPosition, TblGenderType,
   TblMaritalStatus.

   - Branch, Departments, TblOffice, TblPosition: INNER JOIN karena
     kolom FK di Karyawan NOT NULL.
   - DetailKaryawan: LEFT JOIN agar karyawan yang belum punya detail
     (misalnya 10.000 data dummy) tetap tampil.
   - Departemen induk: LEFT JOIN ke Departments (alias dp) karena
     departemen puncak tidak punya induk.

   Nama lengkap tidak boleh NULL walau MiddleName/LastName kosong:
   setiap bagian nama diawali spasi HANYA jika terisi
   (ISNULL(' ' + NULLIF(...), '')), sehingga tidak ada spasi ganda.
   Karyawan tanpa DetailKaryawan mendapat nama '-'.
   ===================================================================== */
IF OBJECT_ID(N'dbo.vw_KaryawanLengkap', N'V') IS NOT NULL
    DROP VIEW dbo.vw_KaryawanLengkap;
GO

CREATE VIEW dbo.vw_KaryawanLengkap
AS
SELECT
    k.KaryawanID,
    ISNULL(
        LTRIM(RTRIM(
            dk.FirstName
            + ISNULL(' ' + NULLIF(LTRIM(RTRIM(dk.MiddleName)), ''), '')
            + ISNULL(' ' + NULLIF(LTRIM(RTRIM(dk.LastName)), ''), '')
        )),
        '-'
    )                                       AS NamaLengkap,
    dk.EmailAddress,
    RTRIM(dk.HP)                            AS HP,
    k.BranchID,
    b.BranchFullName                        AS NamaCabang,
    RTRIM(k.Dept_ID)                        AS Dept_ID,
    RTRIM(d.dept_name)                      AS NamaDepartemen,
    RTRIM(d.dept_parentid)                  AS DeptIndukID,
    RTRIM(dp.dept_name)                     AS NamaDepartemenInduk,
    RTRIM(k.OfficeID)                       AS OfficeID,
    RTRIM(o.OfficeDescription)              AS NamaKantor,
    RTRIM(k.PositionID)                     AS PositionID,
    RTRIM(p.PositionDescription)            AS NamaPosisi,
    dk.Gender                               AS GenderTypeID,
    g.GenderTypeDescription                 AS Gender,
    dk.MaritalStatus                        AS MaritalStatusID,
    ms.MaritalStatusDescription             AS StatusPernikahan,
    k.Isactive,
    CASE WHEN k.Isactive = 1 THEN 'Aktif' ELSE 'Nonaktif' END AS StatusKaryawan
FROM dbo.Karyawan             AS k
INNER JOIN dbo.Branch         AS b  ON b.BranchID   = k.BranchID
INNER JOIN dbo.Departments    AS d  ON d.dept_id    = k.Dept_ID
LEFT  JOIN dbo.Departments    AS dp ON dp.dept_id   = d.dept_parentid
INNER JOIN dbo.TblOffice      AS o  ON o.OfficeID   = k.OfficeID
INNER JOIN dbo.TblPosition    AS p  ON p.PositionID = k.PositionID
LEFT  JOIN dbo.DetailKaryawan AS dk ON dk.KaryawanID = k.KaryawanID
LEFT  JOIN dbo.TblGenderType  AS g  ON g.GenderTypeID = dk.Gender
LEFT  JOIN dbo.TblMaritalStatus AS ms ON ms.MaritalStatusID = dk.MaritalStatus;
GO

/* =====================================================================
   2. vw_AnggotaPlafond
   Anggota aktif beserta plafondnya: hanya isValid = 1 dan void = 0.
   Cabang diambil dari Anggota.BranchID (cabang keanggotaan).
   Nama lengkap memakai aturan yang sama dengan vw_KaryawanLengkap.
   ===================================================================== */
IF OBJECT_ID(N'dbo.vw_AnggotaPlafond', N'V') IS NOT NULL
    DROP VIEW dbo.vw_AnggotaPlafond;
GO

CREATE VIEW dbo.vw_AnggotaPlafond
AS
SELECT
    a.AnggotaID,
    a.KaryawanID,
    ISNULL(
        LTRIM(RTRIM(
            dk.FirstName
            + ISNULL(' ' + NULLIF(LTRIM(RTRIM(dk.MiddleName)), ''), '')
            + ISNULL(' ' + NULLIF(LTRIM(RTRIM(dk.LastName)), ''), '')
        )),
        '-'
    )                               AS NamaLengkap,
    a.BranchID,
    b.BranchFullName                AS NamaCabang,
    RTRIM(a.Plafond)                AS PlafondID,
    RTRIM(pl.PlafondDescription)    AS DeskripsiPlafond,
    pl.Amount
FROM dbo.Anggota              AS a
INNER JOIN dbo.Branch         AS b  ON b.BranchID   = a.BranchID
INNER JOIN dbo.TblPlafond     AS pl ON pl.PlafondID = a.Plafond
LEFT  JOIN dbo.DetailKaryawan AS dk ON dk.KaryawanID = a.KaryawanID
WHERE a.isValid = 1
  AND a.void    = 0;
GO

/* =====================================================================
   3. vw_JumlahKaryawanPerCabang (indexed view)
   Jumlah karyawan aktif per cabang, disimpan fisik lewat unique
   clustered index sehingga tidak dihitung ulang setiap dibaca.

   Syarat indexed view yang dipenuhi:
   - WITH SCHEMABINDING dan nama objek dua bagian (dbo.Tabel);
   - hanya INNER JOIN (OUTER JOIN tidak diizinkan), tanpa subquery;
   - agregasi dengan GROUP BY wajib menyertakan COUNT_BIG(*);
   - unique clustered index pada kolom GROUP BY (BranchID).

   Konsekuensi:
   - cabang yang tidak punya karyawan aktif tidak muncul (efek INNER
     JOIN + WHERE; OUTER JOIN tidak boleh di indexed view);
   - SCHEMABINDING mengunci kolom Karyawan/Branch yang dipakai: kolom
     itu tidak bisa diubah sebelum view di-DROP;
   - di edisi Express/Standard, optimizer tidak otomatis memakai index
     view, jadi baca dengan hint WITH (NOEXPAND).
   ===================================================================== */
IF OBJECT_ID(N'dbo.vw_JumlahKaryawanPerCabang', N'V') IS NOT NULL
    DROP VIEW dbo.vw_JumlahKaryawanPerCabang;   -- index view ikut terhapus
GO

CREATE VIEW dbo.vw_JumlahKaryawanPerCabang
WITH SCHEMABINDING
AS
SELECT
    b.BranchID,
    b.BranchFullName,
    COUNT_BIG(*) AS JumlahKaryawanAktif
FROM dbo.Karyawan     AS k
INNER JOIN dbo.Branch AS b ON b.BranchID = k.BranchID
WHERE k.Isactive = 1
GROUP BY b.BranchID, b.BranchFullName;
GO

CREATE UNIQUE CLUSTERED INDEX UCX_vw_JumlahKaryawanPerCabang
    ON dbo.vw_JumlahKaryawanPerCabang (BranchID);
GO

PRINT 'DB_TestDeveloper: 3 view siap (vw_KaryawanLengkap, vw_AnggotaPlafond, vw_JumlahKaryawanPerCabang).';
GO
