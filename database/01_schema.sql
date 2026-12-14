/* =====================================================================
   01_schema.sql
   Database : DB_TestDeveloper
   Target   : SQL Server 2016 (COMPATIBILITY_LEVEL = 130)

   Script ini aman dijalankan berulang kali:
   - database dibuat hanya jika DB_ID(...) IS NULL
   - tabel dibuat hanya jika OBJECT_ID(..., 'U') IS NULL
   - foreign key ditambahkan hanya jika OBJECT_ID(..., 'F') IS NULL
   Data yang sudah ada tidak dihapus.

   Konvensi nama constraint:
   PK_<Tabel>, FK_<TabelAnak>_<TabelInduk>, DF_<Tabel>_<Kolom>,
   CK_<Tabel>_<Aturan>
   ===================================================================== */

SET NOCOUNT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

IF DB_ID(N'DB_TestDeveloper') IS NULL
BEGIN
    CREATE DATABASE DB_TestDeveloper;
END
GO

ALTER DATABASE DB_TestDeveloper SET COMPATIBILITY_LEVEL = 130;
GO

USE DB_TestDeveloper;
GO

/* ---------------------------------------------------------------------
   1. TblMaritalStatus
   --------------------------------------------------------------------- */
IF OBJECT_ID(N'dbo.TblMaritalStatus', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.TblMaritalStatus
    (
        MaritalStatusID          varchar(10) NOT NULL,
        MaritalStatusDescription varchar(50) NOT NULL,
        ModifiedDate             datetime    NOT NULL
            CONSTRAINT DF_TblMaritalStatus_ModifiedDate DEFAULT (GETDATE()),

        CONSTRAINT PK_TblMaritalStatus PRIMARY KEY CLUSTERED (MaritalStatusID)
    );
END
GO

/* ---------------------------------------------------------------------
   2. TblGenderType
   --------------------------------------------------------------------- */
IF OBJECT_ID(N'dbo.TblGenderType', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.TblGenderType
    (
        GenderTypeID          varchar(10) NOT NULL,
        GenderTypeDescription varchar(50) NOT NULL,
        ModifiedDate          datetime    NOT NULL
            CONSTRAINT DF_TblGenderType_ModifiedDate DEFAULT (GETDATE()),

        CONSTRAINT PK_TblGenderType PRIMARY KEY CLUSTERED (GenderTypeID)
    );
END
GO

/* ---------------------------------------------------------------------
   3. TblPosition
   --------------------------------------------------------------------- */
IF OBJECT_ID(N'dbo.TblPosition', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.TblPosition
    (
        PositionID          nchar(16)  NOT NULL,
        PositionDescription nchar(100) NOT NULL,
        ModifiedDate        datetime   NOT NULL
            CONSTRAINT DF_TblPosition_ModifiedDate DEFAULT (GETDATE()),

        CONSTRAINT PK_TblPosition PRIMARY KEY CLUSTERED (PositionID)
    );
END
GO

/* ---------------------------------------------------------------------
   4. TblOffice
   --------------------------------------------------------------------- */
IF OBJECT_ID(N'dbo.TblOffice', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.TblOffice
    (
        OfficeID          nchar(8)   NOT NULL,
        OfficeDescription nchar(120) NOT NULL,
        ModifiedDate      datetime   NOT NULL
            CONSTRAINT DF_TblOffice_ModifiedDate DEFAULT (GETDATE()),

        CONSTRAINT PK_TblOffice PRIMARY KEY CLUSTERED (OfficeID)
    );
END
GO

/* ---------------------------------------------------------------------
   5. Departments (hierarki, self reference lewat dept_parentid)
   --------------------------------------------------------------------- */
IF OBJECT_ID(N'dbo.Departments', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Departments
    (
        dept_id       nchar(16)  NOT NULL,
        dept_parentid nchar(16)  NULL,
        dept_name     nchar(100) NOT NULL,

        CONSTRAINT PK_Departments PRIMARY KEY CLUSTERED (dept_id),
        -- departemen tidak boleh menjadi induk dirinya sendiri
        CONSTRAINT CK_Departments_NotOwnParent
            CHECK (dept_parentid IS NULL OR dept_parentid <> dept_id)
    );
END
GO

/* ---------------------------------------------------------------------
   6. TblPlafond
   --------------------------------------------------------------------- */
IF OBJECT_ID(N'dbo.TblPlafond', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.TblPlafond
    (
        PlafondID          nchar(16)  NOT NULL,
        Amount             money      NOT NULL,
        PlafondDescription nchar(100) NOT NULL,
        ModifiedDate       datetime   NOT NULL
            CONSTRAINT DF_TblPlafond_ModifiedDate DEFAULT (GETDATE()),

        CONSTRAINT PK_TblPlafond PRIMARY KEY CLUSTERED (PlafondID),
        -- Amount tidak boleh negatif
        CONSTRAINT CK_TblPlafond_Amount CHECK (Amount >= 0)
    );
END
GO

/* ---------------------------------------------------------------------
   7. Branch
   --------------------------------------------------------------------- */
IF OBJECT_ID(N'dbo.Branch', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Branch
    (
        BranchID       varchar(10)  NOT NULL,
        BranchFullName varchar(100) NOT NULL,
        BranchAddress  varchar(200) NULL,
        ModifiedDate   datetime     NOT NULL
            CONSTRAINT DF_Branch_ModifiedDate DEFAULT (GETDATE()),

        CONSTRAINT PK_Branch PRIMARY KEY CLUSTERED (BranchID)
    );
END
GO

/* ---------------------------------------------------------------------
   8. Karyawan
   --------------------------------------------------------------------- */
IF OBJECT_ID(N'dbo.Karyawan', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Karyawan
    (
        KaryawanID varchar(10) NOT NULL,
        BranchID   varchar(10) NOT NULL,
        Isactive   bit         NOT NULL
            CONSTRAINT DF_Karyawan_Isactive DEFAULT (1),
        Dept_ID    nchar(16)   NOT NULL,
        OfficeID   nchar(8)    NOT NULL,
        PositionID nchar(16)   NOT NULL,

        CONSTRAINT PK_Karyawan PRIMARY KEY CLUSTERED (KaryawanID)
    );
END
GO

/* ---------------------------------------------------------------------
   9. DetailKaryawan (relasi 1:1 dengan Karyawan: PK sekaligus FK)

   EmailAddress harus unik, tetapi boleh kosong. UNIQUE constraint biasa
   hanya mengizinkan satu baris NULL, sehingga keunikan ditegakkan oleh
   unique filtered index UX_DetailKaryawan_EmailAddress
   (WHERE EmailAddress IS NOT NULL) di 02_index.sql.
   --------------------------------------------------------------------- */
IF OBJECT_ID(N'dbo.DetailKaryawan', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.DetailKaryawan
    (
        KaryawanID    varchar(10) NOT NULL,
        FirstName     varchar(50) NOT NULL,
        MiddleName    varchar(50) NULL,
        LastName      varchar(50) NULL,
        EmailAddress  varchar(50) NULL,
        Phone         varchar(50) NULL,
        BirthDate     datetime    NULL,
        BirthPlace    nchar(200)  NULL,
        MaritalStatus varchar(10) NOT NULL,
        Gender        varchar(10) NOT NULL,
        Other         nchar(60)   NULL,
        HP            nchar(100)  NULL,
        ModifiedDate  datetime    NOT NULL
            CONSTRAINT DF_DetailKaryawan_ModifiedDate DEFAULT (GETDATE()),

        CONSTRAINT PK_DetailKaryawan PRIMARY KEY CLUSTERED (KaryawanID),
        -- format email minimal: ada teks sebelum @, ada domain dan titik
        CONSTRAINT CK_DetailKaryawan_EmailAddress
            CHECK (EmailAddress IS NULL OR EmailAddress LIKE '%_@_%._%'),
        -- tanggal lahir tidak boleh di masa depan
        CONSTRAINT CK_DetailKaryawan_BirthDate
            CHECK (BirthDate IS NULL OR BirthDate <= GETDATE())
    );
END
GO

/* ---------------------------------------------------------------------
   10. Anggota
   --------------------------------------------------------------------- */
IF OBJECT_ID(N'dbo.Anggota', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Anggota
    (
        AnggotaID    varchar(20) NOT NULL,
        BranchID     varchar(10) NOT NULL,
        KaryawanID   varchar(10) NOT NULL,
        Plafond      nchar(16)   NOT NULL,
        isValid      bit         NOT NULL
            CONSTRAINT DF_Anggota_isValid DEFAULT (0),
        void         bit         NOT NULL
            CONSTRAINT DF_Anggota_void DEFAULT (0),
        ModifiedDate datetime    NOT NULL
            CONSTRAINT DF_Anggota_ModifiedDate DEFAULT (GETDATE()),

        CONSTRAINT PK_Anggota PRIMARY KEY CLUSTERED (AnggotaID)
    );
END
GO

/* =====================================================================
   FOREIGN KEY
   Semua memakai ON DELETE NO ACTION / ON UPDATE NO ACTION:
   data induk yang masih dipakai tabel anak tidak bisa dihapus.
   ===================================================================== */

-- Departments -> Departments (self reference)
IF OBJECT_ID(N'dbo.FK_Departments_Departments', N'F') IS NULL
    ALTER TABLE dbo.Departments WITH CHECK
        ADD CONSTRAINT FK_Departments_Departments
        FOREIGN KEY (dept_parentid) REFERENCES dbo.Departments (dept_id)
        ON DELETE NO ACTION ON UPDATE NO ACTION;
GO

-- Karyawan -> Branch, Departments, TblOffice, TblPosition
IF OBJECT_ID(N'dbo.FK_Karyawan_Branch', N'F') IS NULL
    ALTER TABLE dbo.Karyawan WITH CHECK
        ADD CONSTRAINT FK_Karyawan_Branch
        FOREIGN KEY (BranchID) REFERENCES dbo.Branch (BranchID)
        ON DELETE NO ACTION ON UPDATE NO ACTION;
GO

IF OBJECT_ID(N'dbo.FK_Karyawan_Departments', N'F') IS NULL
    ALTER TABLE dbo.Karyawan WITH CHECK
        ADD CONSTRAINT FK_Karyawan_Departments
        FOREIGN KEY (Dept_ID) REFERENCES dbo.Departments (dept_id)
        ON DELETE NO ACTION ON UPDATE NO ACTION;
GO

IF OBJECT_ID(N'dbo.FK_Karyawan_TblOffice', N'F') IS NULL
    ALTER TABLE dbo.Karyawan WITH CHECK
        ADD CONSTRAINT FK_Karyawan_TblOffice
        FOREIGN KEY (OfficeID) REFERENCES dbo.TblOffice (OfficeID)
        ON DELETE NO ACTION ON UPDATE NO ACTION;
GO

IF OBJECT_ID(N'dbo.FK_Karyawan_TblPosition', N'F') IS NULL
    ALTER TABLE dbo.Karyawan WITH CHECK
        ADD CONSTRAINT FK_Karyawan_TblPosition
        FOREIGN KEY (PositionID) REFERENCES dbo.TblPosition (PositionID)
        ON DELETE NO ACTION ON UPDATE NO ACTION;
GO

-- DetailKaryawan -> Karyawan (1:1), TblMaritalStatus, TblGenderType
IF OBJECT_ID(N'dbo.FK_DetailKaryawan_Karyawan', N'F') IS NULL
    ALTER TABLE dbo.DetailKaryawan WITH CHECK
        ADD CONSTRAINT FK_DetailKaryawan_Karyawan
        FOREIGN KEY (KaryawanID) REFERENCES dbo.Karyawan (KaryawanID)
        ON DELETE NO ACTION ON UPDATE NO ACTION;
GO

IF OBJECT_ID(N'dbo.FK_DetailKaryawan_TblMaritalStatus', N'F') IS NULL
    ALTER TABLE dbo.DetailKaryawan WITH CHECK
        ADD CONSTRAINT FK_DetailKaryawan_TblMaritalStatus
        FOREIGN KEY (MaritalStatus) REFERENCES dbo.TblMaritalStatus (MaritalStatusID)
        ON DELETE NO ACTION ON UPDATE NO ACTION;
GO

IF OBJECT_ID(N'dbo.FK_DetailKaryawan_TblGenderType', N'F') IS NULL
    ALTER TABLE dbo.DetailKaryawan WITH CHECK
        ADD CONSTRAINT FK_DetailKaryawan_TblGenderType
        FOREIGN KEY (Gender) REFERENCES dbo.TblGenderType (GenderTypeID)
        ON DELETE NO ACTION ON UPDATE NO ACTION;
GO

-- Anggota -> Branch, Karyawan, TblPlafond
IF OBJECT_ID(N'dbo.FK_Anggota_Branch', N'F') IS NULL
    ALTER TABLE dbo.Anggota WITH CHECK
        ADD CONSTRAINT FK_Anggota_Branch
        FOREIGN KEY (BranchID) REFERENCES dbo.Branch (BranchID)
        ON DELETE NO ACTION ON UPDATE NO ACTION;
GO

IF OBJECT_ID(N'dbo.FK_Anggota_Karyawan', N'F') IS NULL
    ALTER TABLE dbo.Anggota WITH CHECK
        ADD CONSTRAINT FK_Anggota_Karyawan
        FOREIGN KEY (KaryawanID) REFERENCES dbo.Karyawan (KaryawanID)
        ON DELETE NO ACTION ON UPDATE NO ACTION;
GO

IF OBJECT_ID(N'dbo.FK_Anggota_TblPlafond', N'F') IS NULL
    ALTER TABLE dbo.Anggota WITH CHECK
        ADD CONSTRAINT FK_Anggota_TblPlafond
        FOREIGN KEY (Plafond) REFERENCES dbo.TblPlafond (PlafondID)
        ON DELETE NO ACTION ON UPDATE NO ACTION;
GO

PRINT 'DB_TestDeveloper: schema siap (10 tabel, PK, FK, DEFAULT, CHECK).';
GO
