/*
  01_schema.sql - DB_TestDeveloper
  Bisa dijalankan ulang: objek hanya dibuat kalau belum ada.
*/

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

IF DB_ID('DB_TestDeveloper') IS NULL
    CREATE DATABASE DB_TestDeveloper;
GO

ALTER DATABASE DB_TestDeveloper SET COMPATIBILITY_LEVEL = 130;
GO

USE DB_TestDeveloper;
GO

-- TblMaritalStatus
IF OBJECT_ID('dbo.TblMaritalStatus', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.TblMaritalStatus (
        MaritalStatusID          varchar(10) NOT NULL,
        MaritalStatusDescription varchar(50) NOT NULL,
        ModifiedDate             datetime    NOT NULL CONSTRAINT DF_TblMaritalStatus_ModifiedDate DEFAULT GETDATE(),
        CONSTRAINT PK_TblMaritalStatus PRIMARY KEY (MaritalStatusID)
    );
END
GO

-- TblGenderType
IF OBJECT_ID('dbo.TblGenderType', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.TblGenderType (
        GenderTypeID          varchar(10) NOT NULL,
        GenderTypeDescription varchar(50) NOT NULL,
        ModifiedDate          datetime    NOT NULL CONSTRAINT DF_TblGenderType_ModifiedDate DEFAULT GETDATE(),
        CONSTRAINT PK_TblGenderType PRIMARY KEY (GenderTypeID)
    );
END
GO

-- TblPosition
IF OBJECT_ID('dbo.TblPosition', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.TblPosition (
        PositionID          nchar(16)  NOT NULL,
        PositionDescription nchar(100) NOT NULL,
        ModifiedDate        datetime   NOT NULL CONSTRAINT DF_TblPosition_ModifiedDate DEFAULT GETDATE(),
        CONSTRAINT PK_TblPosition PRIMARY KEY (PositionID)
    );
END
GO

-- TblOffice
IF OBJECT_ID('dbo.TblOffice', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.TblOffice (
        OfficeID          nchar(8)   NOT NULL,
        OfficeDescription nchar(120) NOT NULL,
        ModifiedDate      datetime   NOT NULL CONSTRAINT DF_TblOffice_ModifiedDate DEFAULT GETDATE(),
        CONSTRAINT PK_TblOffice PRIMARY KEY (OfficeID)
    );
END
GO

-- Departments (dept_parentid -> dept_id, self reference)
IF OBJECT_ID('dbo.Departments', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Departments (
        dept_id       nchar(16)  NOT NULL,
        dept_parentid nchar(16)  NULL,
        dept_name     nchar(100) NOT NULL,
        CONSTRAINT PK_Departments PRIMARY KEY (dept_id)
    );
END
GO

-- TblPlafond
IF OBJECT_ID('dbo.TblPlafond', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.TblPlafond (
        PlafondID          nchar(16)  NOT NULL,
        Amount             money      NOT NULL,
        PlafondDescription nchar(100) NOT NULL,
        ModifiedDate       datetime   NOT NULL CONSTRAINT DF_TblPlafond_ModifiedDate DEFAULT GETDATE(),
        CONSTRAINT PK_TblPlafond PRIMARY KEY (PlafondID),
        CONSTRAINT CK_TblPlafond_Amount CHECK (Amount >= 0)
    );
END
GO

-- Branch
IF OBJECT_ID('dbo.Branch', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Branch (
        BranchID       varchar(10)  NOT NULL,
        BranchFullName varchar(100) NOT NULL,
        BranchAddress  varchar(200) NULL,
        ModifiedDate   datetime     NOT NULL CONSTRAINT DF_Branch_ModifiedDate DEFAULT GETDATE(),
        CONSTRAINT PK_Branch PRIMARY KEY (BranchID)
    );
END
GO

-- Karyawan
IF OBJECT_ID('dbo.Karyawan', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Karyawan (
        KaryawanID varchar(10) NOT NULL,
        BranchID   varchar(10) NOT NULL,
        Isactive   bit         NOT NULL CONSTRAINT DF_Karyawan_Isactive DEFAULT 1,
        Dept_ID    nchar(16)   NOT NULL,
        OfficeID   nchar(8)    NOT NULL,
        PositionID nchar(16)   NOT NULL,
        CONSTRAINT PK_Karyawan PRIMARY KEY (KaryawanID)
    );
END
GO

-- DetailKaryawan (1:1 dengan Karyawan)
-- EmailAddress unik lewat unique filtered index di 02_index.sql,
-- karena UNIQUE constraint biasa cuma boleh satu NULL.
IF OBJECT_ID('dbo.DetailKaryawan', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.DetailKaryawan (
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
        ModifiedDate  datetime    NOT NULL CONSTRAINT DF_DetailKaryawan_ModifiedDate DEFAULT GETDATE(),
        CONSTRAINT PK_DetailKaryawan PRIMARY KEY (KaryawanID)
    );
END
GO

-- Anggota
IF OBJECT_ID('dbo.Anggota', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Anggota (
        AnggotaID    varchar(20) NOT NULL,
        BranchID     varchar(10) NOT NULL,
        KaryawanID   varchar(10) NOT NULL,
        Plafond      nchar(16)   NOT NULL,
        isValid      bit         NOT NULL CONSTRAINT DF_Anggota_isValid DEFAULT 0,
        void         bit         NOT NULL CONSTRAINT DF_Anggota_void DEFAULT 0,
        ModifiedDate datetime    NOT NULL CONSTRAINT DF_Anggota_ModifiedDate DEFAULT GETDATE(),
        CONSTRAINT PK_Anggota PRIMARY KEY (AnggotaID)
    );
END
GO

/* Foreign key - semua ON DELETE NO ACTION,
   jadi data induk yang masih dipakai tidak bisa dihapus. */

IF OBJECT_ID('dbo.FK_Departments_Departments', 'F') IS NULL
    ALTER TABLE dbo.Departments ADD CONSTRAINT FK_Departments_Departments
        FOREIGN KEY (dept_parentid) REFERENCES dbo.Departments (dept_id) ON DELETE NO ACTION;
GO

IF OBJECT_ID('dbo.FK_Karyawan_Branch', 'F') IS NULL
    ALTER TABLE dbo.Karyawan ADD CONSTRAINT FK_Karyawan_Branch
        FOREIGN KEY (BranchID) REFERENCES dbo.Branch (BranchID) ON DELETE NO ACTION;
GO

IF OBJECT_ID('dbo.FK_Karyawan_Departments', 'F') IS NULL
    ALTER TABLE dbo.Karyawan ADD CONSTRAINT FK_Karyawan_Departments
        FOREIGN KEY (Dept_ID) REFERENCES dbo.Departments (dept_id) ON DELETE NO ACTION;
GO

IF OBJECT_ID('dbo.FK_Karyawan_TblOffice', 'F') IS NULL
    ALTER TABLE dbo.Karyawan ADD CONSTRAINT FK_Karyawan_TblOffice
        FOREIGN KEY (OfficeID) REFERENCES dbo.TblOffice (OfficeID) ON DELETE NO ACTION;
GO

IF OBJECT_ID('dbo.FK_Karyawan_TblPosition', 'F') IS NULL
    ALTER TABLE dbo.Karyawan ADD CONSTRAINT FK_Karyawan_TblPosition
        FOREIGN KEY (PositionID) REFERENCES dbo.TblPosition (PositionID) ON DELETE NO ACTION;
GO

IF OBJECT_ID('dbo.FK_DetailKaryawan_Karyawan', 'F') IS NULL
    ALTER TABLE dbo.DetailKaryawan ADD CONSTRAINT FK_DetailKaryawan_Karyawan
        FOREIGN KEY (KaryawanID) REFERENCES dbo.Karyawan (KaryawanID) ON DELETE NO ACTION;
GO

IF OBJECT_ID('dbo.FK_DetailKaryawan_TblMaritalStatus', 'F') IS NULL
    ALTER TABLE dbo.DetailKaryawan ADD CONSTRAINT FK_DetailKaryawan_TblMaritalStatus
        FOREIGN KEY (MaritalStatus) REFERENCES dbo.TblMaritalStatus (MaritalStatusID) ON DELETE NO ACTION;
GO

IF OBJECT_ID('dbo.FK_DetailKaryawan_TblGenderType', 'F') IS NULL
    ALTER TABLE dbo.DetailKaryawan ADD CONSTRAINT FK_DetailKaryawan_TblGenderType
        FOREIGN KEY (Gender) REFERENCES dbo.TblGenderType (GenderTypeID) ON DELETE NO ACTION;
GO

IF OBJECT_ID('dbo.FK_Anggota_Branch', 'F') IS NULL
    ALTER TABLE dbo.Anggota ADD CONSTRAINT FK_Anggota_Branch
        FOREIGN KEY (BranchID) REFERENCES dbo.Branch (BranchID) ON DELETE NO ACTION;
GO

IF OBJECT_ID('dbo.FK_Anggota_Karyawan', 'F') IS NULL
    ALTER TABLE dbo.Anggota ADD CONSTRAINT FK_Anggota_Karyawan
        FOREIGN KEY (KaryawanID) REFERENCES dbo.Karyawan (KaryawanID) ON DELETE NO ACTION;
GO

IF OBJECT_ID('dbo.FK_Anggota_TblPlafond', 'F') IS NULL
    ALTER TABLE dbo.Anggota ADD CONSTRAINT FK_Anggota_TblPlafond
        FOREIGN KEY (Plafond) REFERENCES dbo.TblPlafond (PlafondID) ON DELETE NO ACTION;
GO
