/*
  04_procedures.sql - stored procedure DB_TestDeveloper
  Jalankan setelah 03_views.sql. Prosedur lama di-DROP lalu dibuat ulang.

  Kode error THROW:
    50001 karyawan masih punya data Anggota
    50002 data masih dipakai tabel lain
    50003 data sudah ada (ID / email duplikat)
    50004 data tidak ditemukan
    50005 data tidak valid (field wajib kosong, dll)
*/

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

USE DB_TestDeveloper;
GO

/* ===================== TblMaritalStatus ===================== */

IF OBJECT_ID('dbo.usp_TblMaritalStatus_GetList', 'P') IS NOT NULL DROP PROCEDURE dbo.usp_TblMaritalStatus_GetList;
GO
CREATE PROCEDURE dbo.usp_TblMaritalStatus_GetList
    @MaritalStatusID varchar(10) = NULL,
    @Search varchar(50) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        SELECT MaritalStatusID, MaritalStatusDescription, ModifiedDate
        FROM dbo.TblMaritalStatus
        WHERE (@MaritalStatusID IS NULL OR MaritalStatusID = @MaritalStatusID)
          AND (@Search IS NULL OR MaritalStatusID LIKE '%' + @Search + '%' OR MaritalStatusDescription LIKE '%' + @Search + '%')
        ORDER BY MaritalStatusID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

IF OBJECT_ID('dbo.usp_TblMaritalStatus_Insert', 'P') IS NOT NULL DROP PROCEDURE dbo.usp_TblMaritalStatus_Insert;
GO
CREATE PROCEDURE dbo.usp_TblMaritalStatus_Insert
    @MaritalStatusID varchar(10),
    @MaritalStatusDescription varchar(50)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF ISNULL(@MaritalStatusID, '') = '' OR ISNULL(@MaritalStatusDescription, '') = ''
            THROW 50005, 'ID dan deskripsi status pernikahan wajib diisi.', 1;

        IF EXISTS (SELECT 1 FROM dbo.TblMaritalStatus WHERE MaritalStatusID = @MaritalStatusID)
            THROW 50003, 'ID status pernikahan sudah ada.', 1;

        INSERT INTO dbo.TblMaritalStatus (MaritalStatusID, MaritalStatusDescription)
        VALUES (@MaritalStatusID, @MaritalStatusDescription);
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

IF OBJECT_ID('dbo.usp_TblMaritalStatus_Update', 'P') IS NOT NULL DROP PROCEDURE dbo.usp_TblMaritalStatus_Update;
GO
CREATE PROCEDURE dbo.usp_TblMaritalStatus_Update
    @MaritalStatusID varchar(10),
    @MaritalStatusDescription varchar(50)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF ISNULL(@MaritalStatusDescription, '') = ''
            THROW 50005, 'Deskripsi status pernikahan wajib diisi.', 1;

        IF NOT EXISTS (SELECT 1 FROM dbo.TblMaritalStatus WHERE MaritalStatusID = @MaritalStatusID)
            THROW 50004, 'Status pernikahan tidak ditemukan.', 1;

        UPDATE dbo.TblMaritalStatus
        SET MaritalStatusDescription = @MaritalStatusDescription,
            ModifiedDate = GETDATE()
        WHERE MaritalStatusID = @MaritalStatusID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

IF OBJECT_ID('dbo.usp_TblMaritalStatus_Delete', 'P') IS NOT NULL DROP PROCEDURE dbo.usp_TblMaritalStatus_Delete;
GO
CREATE PROCEDURE dbo.usp_TblMaritalStatus_Delete
    @MaritalStatusID varchar(10)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.TblMaritalStatus WHERE MaritalStatusID = @MaritalStatusID)
            THROW 50004, 'Status pernikahan tidak ditemukan.', 1;

        IF EXISTS (SELECT 1 FROM dbo.DetailKaryawan WHERE MaritalStatus = @MaritalStatusID)
            THROW 50002, 'Status pernikahan masih dipakai data karyawan, tidak bisa dihapus.', 1;

        DELETE FROM dbo.TblMaritalStatus WHERE MaritalStatusID = @MaritalStatusID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

/* ===================== TblGenderType ===================== */

IF OBJECT_ID('dbo.usp_TblGenderType_GetList', 'P') IS NOT NULL DROP PROCEDURE dbo.usp_TblGenderType_GetList;
GO
CREATE PROCEDURE dbo.usp_TblGenderType_GetList
    @GenderTypeID varchar(10) = NULL,
    @Search varchar(50) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        SELECT GenderTypeID, GenderTypeDescription, ModifiedDate
        FROM dbo.TblGenderType
        WHERE (@GenderTypeID IS NULL OR GenderTypeID = @GenderTypeID)
          AND (@Search IS NULL OR GenderTypeID LIKE '%' + @Search + '%' OR GenderTypeDescription LIKE '%' + @Search + '%')
        ORDER BY GenderTypeID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

IF OBJECT_ID('dbo.usp_TblGenderType_Insert', 'P') IS NOT NULL DROP PROCEDURE dbo.usp_TblGenderType_Insert;
GO
CREATE PROCEDURE dbo.usp_TblGenderType_Insert
    @GenderTypeID varchar(10),
    @GenderTypeDescription varchar(50)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF ISNULL(@GenderTypeID, '') = '' OR ISNULL(@GenderTypeDescription, '') = ''
            THROW 50005, 'ID dan deskripsi gender wajib diisi.', 1;

        IF EXISTS (SELECT 1 FROM dbo.TblGenderType WHERE GenderTypeID = @GenderTypeID)
            THROW 50003, 'ID gender sudah ada.', 1;

        INSERT INTO dbo.TblGenderType (GenderTypeID, GenderTypeDescription)
        VALUES (@GenderTypeID, @GenderTypeDescription);
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

IF OBJECT_ID('dbo.usp_TblGenderType_Update', 'P') IS NOT NULL DROP PROCEDURE dbo.usp_TblGenderType_Update;
GO
CREATE PROCEDURE dbo.usp_TblGenderType_Update
    @GenderTypeID varchar(10),
    @GenderTypeDescription varchar(50)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF ISNULL(@GenderTypeDescription, '') = ''
            THROW 50005, 'Deskripsi gender wajib diisi.', 1;

        IF NOT EXISTS (SELECT 1 FROM dbo.TblGenderType WHERE GenderTypeID = @GenderTypeID)
            THROW 50004, 'Gender tidak ditemukan.', 1;

        UPDATE dbo.TblGenderType
        SET GenderTypeDescription = @GenderTypeDescription,
            ModifiedDate = GETDATE()
        WHERE GenderTypeID = @GenderTypeID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

IF OBJECT_ID('dbo.usp_TblGenderType_Delete', 'P') IS NOT NULL DROP PROCEDURE dbo.usp_TblGenderType_Delete;
GO
CREATE PROCEDURE dbo.usp_TblGenderType_Delete
    @GenderTypeID varchar(10)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.TblGenderType WHERE GenderTypeID = @GenderTypeID)
            THROW 50004, 'Gender tidak ditemukan.', 1;

        IF EXISTS (SELECT 1 FROM dbo.DetailKaryawan WHERE Gender = @GenderTypeID)
            THROW 50002, 'Gender masih dipakai data karyawan, tidak bisa dihapus.', 1;

        DELETE FROM dbo.TblGenderType WHERE GenderTypeID = @GenderTypeID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

/* ===================== TblPosition ===================== */

IF OBJECT_ID('dbo.usp_TblPosition_GetList', 'P') IS NOT NULL DROP PROCEDURE dbo.usp_TblPosition_GetList;
GO
CREATE PROCEDURE dbo.usp_TblPosition_GetList
    @PositionID nvarchar(16) = NULL,
    @Search nvarchar(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        SELECT RTRIM(PositionID) AS PositionID, RTRIM(PositionDescription) AS PositionDescription, ModifiedDate
        FROM dbo.TblPosition
        WHERE (@PositionID IS NULL OR PositionID = @PositionID)
          AND (@Search IS NULL OR PositionID LIKE '%' + @Search + '%' OR PositionDescription LIKE '%' + @Search + '%')
        ORDER BY PositionID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

IF OBJECT_ID('dbo.usp_TblPosition_Insert', 'P') IS NOT NULL DROP PROCEDURE dbo.usp_TblPosition_Insert;
GO
CREATE PROCEDURE dbo.usp_TblPosition_Insert
    @PositionID nvarchar(16),
    @PositionDescription nvarchar(100)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF ISNULL(@PositionID, '') = '' OR ISNULL(@PositionDescription, '') = ''
            THROW 50005, 'ID dan deskripsi posisi wajib diisi.', 1;

        IF EXISTS (SELECT 1 FROM dbo.TblPosition WHERE PositionID = @PositionID)
            THROW 50003, 'ID posisi sudah ada.', 1;

        INSERT INTO dbo.TblPosition (PositionID, PositionDescription)
        VALUES (@PositionID, @PositionDescription);
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

IF OBJECT_ID('dbo.usp_TblPosition_Update', 'P') IS NOT NULL DROP PROCEDURE dbo.usp_TblPosition_Update;
GO
CREATE PROCEDURE dbo.usp_TblPosition_Update
    @PositionID nvarchar(16),
    @PositionDescription nvarchar(100)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF ISNULL(@PositionDescription, '') = ''
            THROW 50005, 'Deskripsi posisi wajib diisi.', 1;

        IF NOT EXISTS (SELECT 1 FROM dbo.TblPosition WHERE PositionID = @PositionID)
            THROW 50004, 'Posisi tidak ditemukan.', 1;

        UPDATE dbo.TblPosition
        SET PositionDescription = @PositionDescription,
            ModifiedDate = GETDATE()
        WHERE PositionID = @PositionID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

IF OBJECT_ID('dbo.usp_TblPosition_Delete', 'P') IS NOT NULL DROP PROCEDURE dbo.usp_TblPosition_Delete;
GO
CREATE PROCEDURE dbo.usp_TblPosition_Delete
    @PositionID nvarchar(16)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.TblPosition WHERE PositionID = @PositionID)
            THROW 50004, 'Posisi tidak ditemukan.', 1;

        IF EXISTS (SELECT 1 FROM dbo.Karyawan WHERE PositionID = @PositionID)
            THROW 50002, 'Posisi masih dipakai data karyawan, tidak bisa dihapus.', 1;

        DELETE FROM dbo.TblPosition WHERE PositionID = @PositionID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

/* ===================== TblOffice ===================== */

IF OBJECT_ID('dbo.usp_TblOffice_GetList', 'P') IS NOT NULL DROP PROCEDURE dbo.usp_TblOffice_GetList;
GO
CREATE PROCEDURE dbo.usp_TblOffice_GetList
    @OfficeID nvarchar(8) = NULL,
    @Search nvarchar(120) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        SELECT RTRIM(OfficeID) AS OfficeID, RTRIM(OfficeDescription) AS OfficeDescription, ModifiedDate
        FROM dbo.TblOffice
        WHERE (@OfficeID IS NULL OR OfficeID = @OfficeID)
          AND (@Search IS NULL OR OfficeID LIKE '%' + @Search + '%' OR OfficeDescription LIKE '%' + @Search + '%')
        ORDER BY OfficeID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

IF OBJECT_ID('dbo.usp_TblOffice_Insert', 'P') IS NOT NULL DROP PROCEDURE dbo.usp_TblOffice_Insert;
GO
CREATE PROCEDURE dbo.usp_TblOffice_Insert
    @OfficeID nvarchar(8),
    @OfficeDescription nvarchar(120)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF ISNULL(@OfficeID, '') = '' OR ISNULL(@OfficeDescription, '') = ''
            THROW 50005, 'ID dan deskripsi kantor wajib diisi.', 1;

        IF EXISTS (SELECT 1 FROM dbo.TblOffice WHERE OfficeID = @OfficeID)
            THROW 50003, 'ID kantor sudah ada.', 1;

        INSERT INTO dbo.TblOffice (OfficeID, OfficeDescription)
        VALUES (@OfficeID, @OfficeDescription);
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

IF OBJECT_ID('dbo.usp_TblOffice_Update', 'P') IS NOT NULL DROP PROCEDURE dbo.usp_TblOffice_Update;
GO
CREATE PROCEDURE dbo.usp_TblOffice_Update
    @OfficeID nvarchar(8),
    @OfficeDescription nvarchar(120)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF ISNULL(@OfficeDescription, '') = ''
            THROW 50005, 'Deskripsi kantor wajib diisi.', 1;

        IF NOT EXISTS (SELECT 1 FROM dbo.TblOffice WHERE OfficeID = @OfficeID)
            THROW 50004, 'Kantor tidak ditemukan.', 1;

        UPDATE dbo.TblOffice
        SET OfficeDescription = @OfficeDescription,
            ModifiedDate = GETDATE()
        WHERE OfficeID = @OfficeID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

IF OBJECT_ID('dbo.usp_TblOffice_Delete', 'P') IS NOT NULL DROP PROCEDURE dbo.usp_TblOffice_Delete;
GO
CREATE PROCEDURE dbo.usp_TblOffice_Delete
    @OfficeID nvarchar(8)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.TblOffice WHERE OfficeID = @OfficeID)
            THROW 50004, 'Kantor tidak ditemukan.', 1;

        IF EXISTS (SELECT 1 FROM dbo.Karyawan WHERE OfficeID = @OfficeID)
            THROW 50002, 'Kantor masih dipakai data karyawan, tidak bisa dihapus.', 1;

        DELETE FROM dbo.TblOffice WHERE OfficeID = @OfficeID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

/* ===================== Departments ===================== */

IF OBJECT_ID('dbo.usp_Departments_GetList', 'P') IS NOT NULL DROP PROCEDURE dbo.usp_Departments_GetList;
GO
CREATE PROCEDURE dbo.usp_Departments_GetList
    @dept_id nvarchar(16) = NULL,
    @Search nvarchar(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        SELECT RTRIM(d.dept_id) AS dept_id,
               RTRIM(d.dept_parentid) AS dept_parentid,
               RTRIM(d.dept_name) AS dept_name,
               RTRIM(p.dept_name) AS parent_name
        FROM dbo.Departments d
        LEFT JOIN dbo.Departments p ON p.dept_id = d.dept_parentid
        WHERE (@dept_id IS NULL OR d.dept_id = @dept_id)
          AND (@Search IS NULL OR d.dept_id LIKE '%' + @Search + '%' OR d.dept_name LIKE '%' + @Search + '%')
        ORDER BY d.dept_id;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

IF OBJECT_ID('dbo.usp_Departments_Insert', 'P') IS NOT NULL DROP PROCEDURE dbo.usp_Departments_Insert;
GO
CREATE PROCEDURE dbo.usp_Departments_Insert
    @dept_id nvarchar(16),
    @dept_parentid nvarchar(16) = NULL,
    @dept_name nvarchar(100)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF ISNULL(@dept_id, '') = '' OR ISNULL(@dept_name, '') = ''
            THROW 50005, 'ID dan nama departemen wajib diisi.', 1;

        IF EXISTS (SELECT 1 FROM dbo.Departments WHERE dept_id = @dept_id)
            THROW 50003, 'ID departemen sudah ada.', 1;

        INSERT INTO dbo.Departments (dept_id, dept_parentid, dept_name)
        VALUES (@dept_id, NULLIF(@dept_parentid, ''), @dept_name);
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

IF OBJECT_ID('dbo.usp_Departments_Update', 'P') IS NOT NULL DROP PROCEDURE dbo.usp_Departments_Update;
GO
CREATE PROCEDURE dbo.usp_Departments_Update
    @dept_id nvarchar(16),
    @dept_parentid nvarchar(16) = NULL,
    @dept_name nvarchar(100)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF ISNULL(@dept_name, '') = ''
            THROW 50005, 'Nama departemen wajib diisi.', 1;

        IF @dept_parentid = @dept_id
            THROW 50005, 'Departemen tidak boleh jadi induk dirinya sendiri.', 1;

        IF NOT EXISTS (SELECT 1 FROM dbo.Departments WHERE dept_id = @dept_id)
            THROW 50004, 'Departemen tidak ditemukan.', 1;

        UPDATE dbo.Departments
        SET dept_parentid = NULLIF(@dept_parentid, ''),
            dept_name = @dept_name
        WHERE dept_id = @dept_id;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

IF OBJECT_ID('dbo.usp_Departments_Delete', 'P') IS NOT NULL DROP PROCEDURE dbo.usp_Departments_Delete;
GO
CREATE PROCEDURE dbo.usp_Departments_Delete
    @dept_id nvarchar(16)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.Departments WHERE dept_id = @dept_id)
            THROW 50004, 'Departemen tidak ditemukan.', 1;

        IF EXISTS (SELECT 1 FROM dbo.Departments WHERE dept_parentid = @dept_id)
            THROW 50002, 'Departemen masih punya sub departemen, tidak bisa dihapus.', 1;

        IF EXISTS (SELECT 1 FROM dbo.Karyawan WHERE Dept_ID = @dept_id)
            THROW 50002, 'Departemen masih dipakai data karyawan, tidak bisa dihapus.', 1;

        DELETE FROM dbo.Departments WHERE dept_id = @dept_id;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

/* Hierarki departemen tanpa CTE: isi #Tree level per level pakai WHILE */
IF OBJECT_ID('dbo.usp_Departments_GetTree', 'P') IS NOT NULL DROP PROCEDURE dbo.usp_Departments_GetTree;
GO
CREATE PROCEDURE dbo.usp_Departments_GetTree
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        DECLARE @Level int = 0;

        CREATE TABLE #Tree (
            dept_id       nvarchar(16),
            dept_parentid nvarchar(16),
            dept_name     nvarchar(100),
            [Level]       int,
            [Path]        nvarchar(1000)
        );

        -- level 0: departemen paling atas
        INSERT INTO #Tree
        SELECT RTRIM(dept_id), NULL, RTRIM(dept_name), 0, RTRIM(dept_name)
        FROM dbo.Departments
        WHERE dept_parentid IS NULL;

        -- level berikutnya: anak dari level sebelumnya, sampai tidak ada lagi
        WHILE @@ROWCOUNT > 0
        BEGIN
            SET @Level = @Level + 1;

            INSERT INTO #Tree
            SELECT RTRIM(d.dept_id), t.dept_id, RTRIM(d.dept_name), @Level, t.[Path] + ' > ' + RTRIM(d.dept_name)
            FROM dbo.Departments d
            JOIN #Tree t ON t.dept_id = d.dept_parentid
            WHERE t.[Level] = @Level - 1;
        END

        SELECT dept_id, dept_parentid, dept_name, [Level], [Path]
        FROM #Tree
        ORDER BY [Path];

        DROP TABLE #Tree;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

/* ===================== TblPlafond ===================== */

IF OBJECT_ID('dbo.usp_TblPlafond_GetList', 'P') IS NOT NULL DROP PROCEDURE dbo.usp_TblPlafond_GetList;
GO
CREATE PROCEDURE dbo.usp_TblPlafond_GetList
    @PlafondID nvarchar(16) = NULL,
    @Search nvarchar(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        SELECT RTRIM(PlafondID) AS PlafondID, Amount, RTRIM(PlafondDescription) AS PlafondDescription, ModifiedDate
        FROM dbo.TblPlafond
        WHERE (@PlafondID IS NULL OR PlafondID = @PlafondID)
          AND (@Search IS NULL OR PlafondID LIKE '%' + @Search + '%' OR PlafondDescription LIKE '%' + @Search + '%')
        ORDER BY Amount;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

IF OBJECT_ID('dbo.usp_TblPlafond_Insert', 'P') IS NOT NULL DROP PROCEDURE dbo.usp_TblPlafond_Insert;
GO
CREATE PROCEDURE dbo.usp_TblPlafond_Insert
    @PlafondID nvarchar(16),
    @Amount money,
    @PlafondDescription nvarchar(100)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF ISNULL(@PlafondID, '') = '' OR ISNULL(@PlafondDescription, '') = '' OR @Amount IS NULL
            THROW 50005, 'ID, amount, dan deskripsi plafond wajib diisi.', 1;

        IF @Amount < 0
            THROW 50005, 'Amount tidak boleh negatif.', 1;

        IF EXISTS (SELECT 1 FROM dbo.TblPlafond WHERE PlafondID = @PlafondID)
            THROW 50003, 'ID plafond sudah ada.', 1;

        INSERT INTO dbo.TblPlafond (PlafondID, Amount, PlafondDescription)
        VALUES (@PlafondID, @Amount, @PlafondDescription);
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

IF OBJECT_ID('dbo.usp_TblPlafond_Update', 'P') IS NOT NULL DROP PROCEDURE dbo.usp_TblPlafond_Update;
GO
CREATE PROCEDURE dbo.usp_TblPlafond_Update
    @PlafondID nvarchar(16),
    @Amount money,
    @PlafondDescription nvarchar(100)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF ISNULL(@PlafondDescription, '') = '' OR @Amount IS NULL
            THROW 50005, 'Amount dan deskripsi plafond wajib diisi.', 1;

        IF @Amount < 0
            THROW 50005, 'Amount tidak boleh negatif.', 1;

        IF NOT EXISTS (SELECT 1 FROM dbo.TblPlafond WHERE PlafondID = @PlafondID)
            THROW 50004, 'Plafond tidak ditemukan.', 1;

        UPDATE dbo.TblPlafond
        SET Amount = @Amount,
            PlafondDescription = @PlafondDescription,
            ModifiedDate = GETDATE()
        WHERE PlafondID = @PlafondID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

IF OBJECT_ID('dbo.usp_TblPlafond_Delete', 'P') IS NOT NULL DROP PROCEDURE dbo.usp_TblPlafond_Delete;
GO
CREATE PROCEDURE dbo.usp_TblPlafond_Delete
    @PlafondID nvarchar(16)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.TblPlafond WHERE PlafondID = @PlafondID)
            THROW 50004, 'Plafond tidak ditemukan.', 1;

        IF EXISTS (SELECT 1 FROM dbo.Anggota WHERE Plafond = @PlafondID)
            THROW 50002, 'Plafond masih dipakai data anggota, tidak bisa dihapus.', 1;

        DELETE FROM dbo.TblPlafond WHERE PlafondID = @PlafondID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

/* ===================== Branch ===================== */

IF OBJECT_ID('dbo.usp_Branch_GetList', 'P') IS NOT NULL DROP PROCEDURE dbo.usp_Branch_GetList;
GO
CREATE PROCEDURE dbo.usp_Branch_GetList
    @BranchID varchar(10) = NULL,
    @Search varchar(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        SELECT BranchID, BranchFullName, BranchAddress, ModifiedDate
        FROM dbo.Branch
        WHERE (@BranchID IS NULL OR BranchID = @BranchID)
          AND (@Search IS NULL OR BranchID LIKE '%' + @Search + '%' OR BranchFullName LIKE '%' + @Search + '%')
        ORDER BY BranchID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

IF OBJECT_ID('dbo.usp_Branch_Insert', 'P') IS NOT NULL DROP PROCEDURE dbo.usp_Branch_Insert;
GO
CREATE PROCEDURE dbo.usp_Branch_Insert
    @BranchID varchar(10),
    @BranchFullName varchar(100),
    @BranchAddress varchar(200) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF ISNULL(@BranchID, '') = '' OR ISNULL(@BranchFullName, '') = ''
            THROW 50005, 'ID dan nama cabang wajib diisi.', 1;

        IF EXISTS (SELECT 1 FROM dbo.Branch WHERE BranchID = @BranchID)
            THROW 50003, 'ID cabang sudah ada.', 1;

        INSERT INTO dbo.Branch (BranchID, BranchFullName, BranchAddress)
        VALUES (@BranchID, @BranchFullName, @BranchAddress);
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

IF OBJECT_ID('dbo.usp_Branch_Update', 'P') IS NOT NULL DROP PROCEDURE dbo.usp_Branch_Update;
GO
CREATE PROCEDURE dbo.usp_Branch_Update
    @BranchID varchar(10),
    @BranchFullName varchar(100),
    @BranchAddress varchar(200) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF ISNULL(@BranchFullName, '') = ''
            THROW 50005, 'Nama cabang wajib diisi.', 1;

        IF NOT EXISTS (SELECT 1 FROM dbo.Branch WHERE BranchID = @BranchID)
            THROW 50004, 'Cabang tidak ditemukan.', 1;

        UPDATE dbo.Branch
        SET BranchFullName = @BranchFullName,
            BranchAddress = @BranchAddress,
            ModifiedDate = GETDATE()
        WHERE BranchID = @BranchID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

IF OBJECT_ID('dbo.usp_Branch_Delete', 'P') IS NOT NULL DROP PROCEDURE dbo.usp_Branch_Delete;
GO
CREATE PROCEDURE dbo.usp_Branch_Delete
    @BranchID varchar(10)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.Branch WHERE BranchID = @BranchID)
            THROW 50004, 'Cabang tidak ditemukan.', 1;

        IF EXISTS (SELECT 1 FROM dbo.Karyawan WHERE BranchID = @BranchID)
           OR EXISTS (SELECT 1 FROM dbo.Anggota WHERE BranchID = @BranchID)
            THROW 50002, 'Cabang masih dipakai data karyawan/anggota, tidak bisa dihapus.', 1;

        DELETE FROM dbo.Branch WHERE BranchID = @BranchID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

/* ===================== Karyawan ===================== */

IF OBJECT_ID('dbo.usp_Karyawan_GetList', 'P') IS NOT NULL DROP PROCEDURE dbo.usp_Karyawan_GetList;
GO
CREATE PROCEDURE dbo.usp_Karyawan_GetList
    @KaryawanID varchar(10) = NULL,
    @Search varchar(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        SELECT v.KaryawanID, v.BranchID, v.NamaCabang, v.Isactive, v.StatusKaryawan,
               v.Dept_ID, v.NamaDepartemen, v.OfficeID, v.NamaKantor, v.PositionID, v.NamaPosisi,
               dk.FirstName, dk.MiddleName, dk.LastName, v.NamaLengkap, dk.EmailAddress, dk.Phone,
               dk.BirthDate, RTRIM(dk.BirthPlace) AS BirthPlace,
               dk.MaritalStatus, v.StatusPernikahan, dk.Gender, v.Gender AS GenderDescription,
               RTRIM(dk.Other) AS Other, RTRIM(dk.HP) AS HP, dk.ModifiedDate
        FROM dbo.vw_KaryawanLengkap v
        LEFT JOIN dbo.DetailKaryawan dk ON dk.KaryawanID = v.KaryawanID
        WHERE (@KaryawanID IS NULL OR v.KaryawanID = @KaryawanID)
          AND (@Search IS NULL OR v.KaryawanID LIKE '%' + @Search + '%' OR v.NamaLengkap LIKE '%' + @Search + '%')
        ORDER BY v.KaryawanID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

IF OBJECT_ID('dbo.usp_Karyawan_Insert', 'P') IS NOT NULL DROP PROCEDURE dbo.usp_Karyawan_Insert;
GO
CREATE PROCEDURE dbo.usp_Karyawan_Insert
    @KaryawanID varchar(10),
    @BranchID varchar(10),
    @Isactive bit = 1,
    @Dept_ID nvarchar(16),
    @OfficeID nvarchar(8),
    @PositionID nvarchar(16)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF ISNULL(@KaryawanID, '') = ''
            THROW 50005, 'ID karyawan wajib diisi.', 1;

        IF EXISTS (SELECT 1 FROM dbo.Karyawan WHERE KaryawanID = @KaryawanID)
            THROW 50003, 'ID karyawan sudah ada.', 1;

        INSERT INTO dbo.Karyawan (KaryawanID, BranchID, Isactive, Dept_ID, OfficeID, PositionID)
        VALUES (@KaryawanID, @BranchID, @Isactive, @Dept_ID, @OfficeID, @PositionID);
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

IF OBJECT_ID('dbo.usp_Karyawan_Update', 'P') IS NOT NULL DROP PROCEDURE dbo.usp_Karyawan_Update;
GO
CREATE PROCEDURE dbo.usp_Karyawan_Update
    @KaryawanID varchar(10),
    @BranchID varchar(10),
    @Isactive bit,
    @Dept_ID nvarchar(16),
    @OfficeID nvarchar(8),
    @PositionID nvarchar(16)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.Karyawan WHERE KaryawanID = @KaryawanID)
            THROW 50004, 'Karyawan tidak ditemukan.', 1;

        UPDATE dbo.Karyawan
        SET BranchID = @BranchID,
            Isactive = @Isactive,
            Dept_ID = @Dept_ID,
            OfficeID = @OfficeID,
            PositionID = @PositionID
        WHERE KaryawanID = @KaryawanID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

/* Ditolak kalau karyawan masih punya data di Anggota.
   DetailKaryawan ikut dihapus karena relasinya 1:1. */
IF OBJECT_ID('dbo.usp_Karyawan_Delete', 'P') IS NOT NULL DROP PROCEDURE dbo.usp_Karyawan_Delete;
GO
CREATE PROCEDURE dbo.usp_Karyawan_Delete
    @KaryawanID varchar(10)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.Karyawan WHERE KaryawanID = @KaryawanID)
            THROW 50004, 'Karyawan tidak ditemukan.', 1;

        IF EXISTS (SELECT 1 FROM dbo.Anggota WHERE KaryawanID = @KaryawanID)
            THROW 50001, 'Karyawan masih terdaftar sebagai anggota, tidak bisa dihapus.', 1;

        BEGIN TRAN;
        DELETE FROM dbo.DetailKaryawan WHERE KaryawanID = @KaryawanID;
        DELETE FROM dbo.Karyawan WHERE KaryawanID = @KaryawanID;
        COMMIT;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK;
        THROW;
    END CATCH
END
GO

/* Insert / update Karyawan + DetailKaryawan dalam satu transaksi.
   @IsNew = 1 untuk tambah, 0 untuk ubah. */
IF OBJECT_ID('dbo.usp_Karyawan_Save', 'P') IS NOT NULL DROP PROCEDURE dbo.usp_Karyawan_Save;
GO
CREATE PROCEDURE dbo.usp_Karyawan_Save
    @IsNew bit,
    @KaryawanID varchar(10),
    @BranchID varchar(10),
    @Isactive bit = 1,
    @Dept_ID nvarchar(16),
    @OfficeID nvarchar(8),
    @PositionID nvarchar(16),
    @FirstName varchar(50),
    @MiddleName varchar(50) = NULL,
    @LastName varchar(50) = NULL,
    @EmailAddress varchar(50) = NULL,
    @Phone varchar(50) = NULL,
    @BirthDate datetime = NULL,
    @BirthPlace nvarchar(200) = NULL,
    @MaritalStatus varchar(10),
    @Gender varchar(10),
    @Other nvarchar(60) = NULL,
    @HP nvarchar(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        SET @EmailAddress = NULLIF(@EmailAddress, '');

        IF ISNULL(@KaryawanID, '') = '' OR ISNULL(@FirstName, '') = ''
            THROW 50005, 'ID karyawan dan nama depan wajib diisi.', 1;

        IF @IsNew = 1 AND EXISTS (SELECT 1 FROM dbo.Karyawan WHERE KaryawanID = @KaryawanID)
            THROW 50003, 'ID karyawan sudah ada.', 1;

        IF @IsNew = 0 AND NOT EXISTS (SELECT 1 FROM dbo.Karyawan WHERE KaryawanID = @KaryawanID)
            THROW 50004, 'Karyawan tidak ditemukan.', 1;

        IF @EmailAddress IS NOT NULL AND EXISTS (SELECT 1 FROM dbo.DetailKaryawan
                                                 WHERE EmailAddress = @EmailAddress AND KaryawanID <> @KaryawanID)
            THROW 50003, 'Email sudah dipakai karyawan lain.', 1;

        BEGIN TRAN;

        IF @IsNew = 1
        BEGIN
            INSERT INTO dbo.Karyawan (KaryawanID, BranchID, Isactive, Dept_ID, OfficeID, PositionID)
            VALUES (@KaryawanID, @BranchID, @Isactive, @Dept_ID, @OfficeID, @PositionID);

            INSERT INTO dbo.DetailKaryawan (KaryawanID, FirstName, MiddleName, LastName, EmailAddress, Phone,
                                            BirthDate, BirthPlace, MaritalStatus, Gender, Other, HP)
            VALUES (@KaryawanID, @FirstName, @MiddleName, @LastName, @EmailAddress, @Phone,
                    @BirthDate, @BirthPlace, @MaritalStatus, @Gender, @Other, @HP);
        END
        ELSE
        BEGIN
            UPDATE dbo.Karyawan
            SET BranchID = @BranchID,
                Isactive = @Isactive,
                Dept_ID = @Dept_ID,
                OfficeID = @OfficeID,
                PositionID = @PositionID
            WHERE KaryawanID = @KaryawanID;

            -- karyawan dummy belum punya detail, jadi insert kalau belum ada
            IF EXISTS (SELECT 1 FROM dbo.DetailKaryawan WHERE KaryawanID = @KaryawanID)
                UPDATE dbo.DetailKaryawan
                SET FirstName = @FirstName,
                    MiddleName = @MiddleName,
                    LastName = @LastName,
                    EmailAddress = @EmailAddress,
                    Phone = @Phone,
                    BirthDate = @BirthDate,
                    BirthPlace = @BirthPlace,
                    MaritalStatus = @MaritalStatus,
                    Gender = @Gender,
                    Other = @Other,
                    HP = @HP,
                    ModifiedDate = GETDATE()
                WHERE KaryawanID = @KaryawanID;
            ELSE
                INSERT INTO dbo.DetailKaryawan (KaryawanID, FirstName, MiddleName, LastName, EmailAddress, Phone,
                                                BirthDate, BirthPlace, MaritalStatus, Gender, Other, HP)
                VALUES (@KaryawanID, @FirstName, @MiddleName, @LastName, @EmailAddress, @Phone,
                        @BirthDate, @BirthPlace, @MaritalStatus, @Gender, @Other, @HP);
        END

        COMMIT;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK;
        THROW;
    END CATCH
END
GO

/* Daftar karyawan per halaman: filter -> #Filtered -> hitung total -> OFFSET FETCH */
IF OBJECT_ID('dbo.usp_Karyawan_GetPaged', 'P') IS NOT NULL DROP PROCEDURE dbo.usp_Karyawan_GetPaged;
GO
CREATE PROCEDURE dbo.usp_Karyawan_GetPaged
    @Search varchar(100) = NULL,
    @BranchID varchar(10) = NULL,
    @IsActive bit = NULL,
    @PageNo int = 1,
    @PageSize int = 10,
    @TotalRows int = 0 OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @PageNo IS NULL OR @PageNo < 1 SET @PageNo = 1;
        IF @PageSize IS NULL OR @PageSize < 1 SET @PageSize = 10;

        SELECT KaryawanID, NamaLengkap, EmailAddress, HP, BranchID, NamaCabang,
               Dept_ID, NamaDepartemen, OfficeID, NamaKantor, PositionID, NamaPosisi,
               Isactive, StatusKaryawan
        INTO #Filtered
        FROM dbo.vw_KaryawanLengkap
        WHERE (@BranchID IS NULL OR BranchID = @BranchID)
          AND (@IsActive IS NULL OR Isactive = @IsActive)
          AND (@Search IS NULL
               OR KaryawanID LIKE '%' + @Search + '%'
               OR NamaLengkap LIKE '%' + @Search + '%'
               OR EmailAddress LIKE '%' + @Search + '%')
        OPTION (RECOMPILE); -- filter opsional: plan dibuat ulang sesuai nilai parameter

        SELECT @TotalRows = COUNT(*) FROM #Filtered;

        SELECT KaryawanID, NamaLengkap, EmailAddress, HP, BranchID, NamaCabang,
               Dept_ID, NamaDepartemen, OfficeID, NamaKantor, PositionID, NamaPosisi,
               Isactive, StatusKaryawan
        FROM #Filtered
        ORDER BY KaryawanID
        OFFSET (@PageNo - 1) * @PageSize ROWS
        FETCH NEXT @PageSize ROWS ONLY;

        DROP TABLE #Filtered;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

/* ===================== DetailKaryawan ===================== */

IF OBJECT_ID('dbo.usp_DetailKaryawan_GetList', 'P') IS NOT NULL DROP PROCEDURE dbo.usp_DetailKaryawan_GetList;
GO
CREATE PROCEDURE dbo.usp_DetailKaryawan_GetList
    @KaryawanID varchar(10) = NULL,
    @Search varchar(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        SELECT dk.KaryawanID, dk.FirstName, dk.MiddleName, dk.LastName, dk.EmailAddress, dk.Phone,
               dk.BirthDate, RTRIM(dk.BirthPlace) AS BirthPlace,
               dk.MaritalStatus, ms.MaritalStatusDescription, dk.Gender, g.GenderTypeDescription,
               RTRIM(dk.Other) AS Other, RTRIM(dk.HP) AS HP, dk.ModifiedDate
        FROM dbo.DetailKaryawan dk
        LEFT JOIN dbo.TblMaritalStatus ms ON ms.MaritalStatusID = dk.MaritalStatus
        LEFT JOIN dbo.TblGenderType g ON g.GenderTypeID = dk.Gender
        WHERE (@KaryawanID IS NULL OR dk.KaryawanID = @KaryawanID)
          AND (@Search IS NULL OR dk.KaryawanID LIKE '%' + @Search + '%'
               OR dk.FirstName LIKE '%' + @Search + '%' OR dk.EmailAddress LIKE '%' + @Search + '%')
        ORDER BY dk.KaryawanID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

IF OBJECT_ID('dbo.usp_DetailKaryawan_Insert', 'P') IS NOT NULL DROP PROCEDURE dbo.usp_DetailKaryawan_Insert;
GO
CREATE PROCEDURE dbo.usp_DetailKaryawan_Insert
    @KaryawanID varchar(10),
    @FirstName varchar(50),
    @MiddleName varchar(50) = NULL,
    @LastName varchar(50) = NULL,
    @EmailAddress varchar(50) = NULL,
    @Phone varchar(50) = NULL,
    @BirthDate datetime = NULL,
    @BirthPlace nvarchar(200) = NULL,
    @MaritalStatus varchar(10),
    @Gender varchar(10),
    @Other nvarchar(60) = NULL,
    @HP nvarchar(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF ISNULL(@KaryawanID, '') = '' OR ISNULL(@FirstName, '') = ''
            THROW 50005, 'ID karyawan dan nama depan wajib diisi.', 1;

        IF EXISTS (SELECT 1 FROM dbo.DetailKaryawan WHERE KaryawanID = @KaryawanID)
            THROW 50003, 'Detail karyawan ini sudah ada.', 1;

        INSERT INTO dbo.DetailKaryawan (KaryawanID, FirstName, MiddleName, LastName, EmailAddress, Phone,
                                        BirthDate, BirthPlace, MaritalStatus, Gender, Other, HP)
        VALUES (@KaryawanID, @FirstName, @MiddleName, @LastName, NULLIF(@EmailAddress, ''), @Phone,
                @BirthDate, @BirthPlace, @MaritalStatus, @Gender, @Other, @HP);
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

IF OBJECT_ID('dbo.usp_DetailKaryawan_Update', 'P') IS NOT NULL DROP PROCEDURE dbo.usp_DetailKaryawan_Update;
GO
CREATE PROCEDURE dbo.usp_DetailKaryawan_Update
    @KaryawanID varchar(10),
    @FirstName varchar(50),
    @MiddleName varchar(50) = NULL,
    @LastName varchar(50) = NULL,
    @EmailAddress varchar(50) = NULL,
    @Phone varchar(50) = NULL,
    @BirthDate datetime = NULL,
    @BirthPlace nvarchar(200) = NULL,
    @MaritalStatus varchar(10),
    @Gender varchar(10),
    @Other nvarchar(60) = NULL,
    @HP nvarchar(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF ISNULL(@FirstName, '') = ''
            THROW 50005, 'Nama depan wajib diisi.', 1;

        IF NOT EXISTS (SELECT 1 FROM dbo.DetailKaryawan WHERE KaryawanID = @KaryawanID)
            THROW 50004, 'Detail karyawan tidak ditemukan.', 1;

        UPDATE dbo.DetailKaryawan
        SET FirstName = @FirstName,
            MiddleName = @MiddleName,
            LastName = @LastName,
            EmailAddress = NULLIF(@EmailAddress, ''),
            Phone = @Phone,
            BirthDate = @BirthDate,
            BirthPlace = @BirthPlace,
            MaritalStatus = @MaritalStatus,
            Gender = @Gender,
            Other = @Other,
            HP = @HP,
            ModifiedDate = GETDATE()
        WHERE KaryawanID = @KaryawanID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

-- DetailKaryawan tidak direferensikan tabel lain, jadi cukup cek datanya ada
IF OBJECT_ID('dbo.usp_DetailKaryawan_Delete', 'P') IS NOT NULL DROP PROCEDURE dbo.usp_DetailKaryawan_Delete;
GO
CREATE PROCEDURE dbo.usp_DetailKaryawan_Delete
    @KaryawanID varchar(10)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.DetailKaryawan WHERE KaryawanID = @KaryawanID)
            THROW 50004, 'Detail karyawan tidak ditemukan.', 1;

        DELETE FROM dbo.DetailKaryawan WHERE KaryawanID = @KaryawanID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

/* ===================== Anggota ===================== */

-- anggota yang sudah di-void tidak ditampilkan
IF OBJECT_ID('dbo.usp_Anggota_GetList', 'P') IS NOT NULL DROP PROCEDURE dbo.usp_Anggota_GetList;
GO
CREATE PROCEDURE dbo.usp_Anggota_GetList
    @AnggotaID varchar(20) = NULL,
    @Search varchar(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        SELECT a.AnggotaID, a.BranchID, b.BranchFullName AS NamaCabang, a.KaryawanID,
               ISNULL(dk.FirstName + ISNULL(' ' + NULLIF(dk.LastName, ''), ''), '-') AS NamaKaryawan,
               RTRIM(a.Plafond) AS Plafond, RTRIM(pl.PlafondDescription) AS PlafondDescription, pl.Amount,
               a.isValid, a.void, a.ModifiedDate
        FROM dbo.Anggota a
        JOIN dbo.Branch b ON b.BranchID = a.BranchID
        JOIN dbo.TblPlafond pl ON pl.PlafondID = a.Plafond
        LEFT JOIN dbo.DetailKaryawan dk ON dk.KaryawanID = a.KaryawanID
        WHERE a.void = 0
          AND (@AnggotaID IS NULL OR a.AnggotaID = @AnggotaID)
          AND (@Search IS NULL OR a.AnggotaID LIKE '%' + @Search + '%' OR a.KaryawanID LIKE '%' + @Search + '%'
               OR dk.FirstName LIKE '%' + @Search + '%')
        ORDER BY a.AnggotaID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

IF OBJECT_ID('dbo.usp_Anggota_Insert', 'P') IS NOT NULL DROP PROCEDURE dbo.usp_Anggota_Insert;
GO
CREATE PROCEDURE dbo.usp_Anggota_Insert
    @AnggotaID varchar(20),
    @BranchID varchar(10),
    @KaryawanID varchar(10),
    @Plafond nvarchar(16),
    @isValid bit = 0
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF ISNULL(@AnggotaID, '') = ''
            THROW 50005, 'ID anggota wajib diisi.', 1;

        IF EXISTS (SELECT 1 FROM dbo.Anggota WHERE AnggotaID = @AnggotaID)
            THROW 50003, 'ID anggota sudah ada.', 1;

        INSERT INTO dbo.Anggota (AnggotaID, BranchID, KaryawanID, Plafond, isValid)
        VALUES (@AnggotaID, @BranchID, @KaryawanID, @Plafond, @isValid);
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

IF OBJECT_ID('dbo.usp_Anggota_Update', 'P') IS NOT NULL DROP PROCEDURE dbo.usp_Anggota_Update;
GO
CREATE PROCEDURE dbo.usp_Anggota_Update
    @AnggotaID varchar(20),
    @BranchID varchar(10),
    @KaryawanID varchar(10),
    @Plafond nvarchar(16),
    @isValid bit
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.Anggota WHERE AnggotaID = @AnggotaID AND void = 0)
            THROW 50004, 'Anggota tidak ditemukan.', 1;

        UPDATE dbo.Anggota
        SET BranchID = @BranchID,
            KaryawanID = @KaryawanID,
            Plafond = @Plafond,
            isValid = @isValid,
            ModifiedDate = GETDATE()
        WHERE AnggotaID = @AnggotaID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

-- soft delete: baris tidak dihapus, hanya void = 1
IF OBJECT_ID('dbo.usp_Anggota_Delete', 'P') IS NOT NULL DROP PROCEDURE dbo.usp_Anggota_Delete;
GO
CREATE PROCEDURE dbo.usp_Anggota_Delete
    @AnggotaID varchar(20)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.Anggota WHERE AnggotaID = @AnggotaID AND void = 0)
            THROW 50004, 'Anggota tidak ditemukan.', 1;

        UPDATE dbo.Anggota
        SET void = 1,
            ModifiedDate = GETDATE()
        WHERE AnggotaID = @AnggotaID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

/* ===================== Laporan ===================== */

/* Total plafond per cabang dan posisi.
   #Step1: anggota aktif + posisi karyawan + amount
   #Step2: dijumlah per cabang dan posisi */
IF OBJECT_ID('dbo.usp_Laporan_PlafondPerCabang', 'P') IS NOT NULL DROP PROCEDURE dbo.usp_Laporan_PlafondPerCabang;
GO
CREATE PROCEDURE dbo.usp_Laporan_PlafondPerCabang
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        SELECT a.BranchID, k.PositionID, pl.Amount
        INTO #Step1
        FROM dbo.Anggota a
        JOIN dbo.Karyawan k ON k.KaryawanID = a.KaryawanID
        JOIN dbo.TblPlafond pl ON pl.PlafondID = a.Plafond
        WHERE a.isValid = 1 AND a.void = 0;

        SELECT BranchID, PositionID, COUNT(*) AS JumlahAnggota, SUM(Amount) AS TotalPlafond
        INTO #Step2
        FROM #Step1
        GROUP BY BranchID, PositionID;

        SELECT s.BranchID, b.BranchFullName AS NamaCabang,
               RTRIM(s.PositionID) AS PositionID, RTRIM(p.PositionDescription) AS NamaPosisi,
               s.JumlahAnggota, s.TotalPlafond
        FROM #Step2 s
        JOIN dbo.Branch b ON b.BranchID = s.BranchID
        JOIN dbo.TblPosition p ON p.PositionID = s.PositionID
        ORDER BY s.BranchID, s.PositionID;

        DROP TABLE #Step1;
        DROP TABLE #Step2;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO
