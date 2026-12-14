/* =====================================================================
   04_procedures.sql
   Stored procedure DB_TestDeveloper. Jalankan setelah 01_schema.sql
   dan 03_views.sql (usp_Karyawan_* membaca vw_KaryawanLengkap).

   Aman dijalankan berulang: setiap prosedur di-DROP jika sudah ada
   (IF OBJECT_ID(...) IS NOT NULL DROP PROCEDURE), lalu CREATE ulang.

   Semua prosedur: awalan usp_, SET NOCOUNT ON, TRY...CATCH, dan
   melempar error lewat THROW. Blok CATCH memakai THROW; (tanpa
   argumen) agar nomor dan pesan error asli diteruskan ke aplikasi.

   Kode error (dipetakan ke HTTP oleh backend PHP):
     50001  karyawan masih punya data di Anggota          -> 409
     50002  data masih dipakai tabel lain                 -> 409
     50003  ID sudah ada (duplikat)                       -> 409
     50004  data tidak ditemukan                          -> 404
     50005  data referensi (foreign key) tidak ditemukan  -> 409
     50006  email sudah dipakai karyawan lain             -> 409
     50007  nilai wajib kosong / tidak valid              -> 422

   Parameter untuk kolom nchar memakai nvarchar agar nilai tidak
   ber-padding spasi saat divalidasi; hasil SELECT dirapikan dengan
   RTRIM. GetList memakai OPTION (RECOMPILE) karena filternya opsional
   (catch-all query), supaya plan dibuat sesuai parameter yang terisi.
   ===================================================================== */

SET NOCOUNT ON;
-- wajib ON saat CREATE PROCEDURE: opsi ini tersimpan di prosedur dan
-- dibutuhkan untuk DML ke tabel yang punya filtered index / indexed view
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

USE DB_TestDeveloper;
GO


/* #####################################################################
   1. TblMaritalStatus
   ##################################################################### */

IF OBJECT_ID(N'dbo.usp_TblMaritalStatus_GetList', N'P') IS NOT NULL
    DROP PROCEDURE dbo.usp_TblMaritalStatus_GetList;
GO
CREATE PROCEDURE dbo.usp_TblMaritalStatus_GetList
    @MaritalStatusID varchar(10) = NULL,
    @Search          varchar(50) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        DECLARE @Pattern varchar(60) = '%' + NULLIF(LTRIM(RTRIM(@Search)), '') + '%';

        SELECT MaritalStatusID, MaritalStatusDescription, ModifiedDate
        FROM dbo.TblMaritalStatus
        WHERE (@MaritalStatusID IS NULL OR MaritalStatusID = @MaritalStatusID)
          AND (@Pattern IS NULL
               OR MaritalStatusID LIKE @Pattern
               OR MaritalStatusDescription LIKE @Pattern)
        ORDER BY MaritalStatusID
        OPTION (RECOMPILE);
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

IF OBJECT_ID(N'dbo.usp_TblMaritalStatus_Insert', N'P') IS NOT NULL
    DROP PROCEDURE dbo.usp_TblMaritalStatus_Insert;
GO
CREATE PROCEDURE dbo.usp_TblMaritalStatus_Insert
    @MaritalStatusID          varchar(10),
    @MaritalStatusDescription varchar(50)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @msg nvarchar(2048);
    BEGIN TRY
        SET @MaritalStatusID          = NULLIF(LTRIM(RTRIM(@MaritalStatusID)), '');
        SET @MaritalStatusDescription = NULLIF(LTRIM(RTRIM(@MaritalStatusDescription)), '');

        IF @MaritalStatusID IS NULL
            THROW 50007, N'ID status pernikahan wajib diisi.', 1;
        IF @MaritalStatusDescription IS NULL
            THROW 50007, N'Deskripsi status pernikahan wajib diisi.', 1;

        IF EXISTS (SELECT 1 FROM dbo.TblMaritalStatus WHERE MaritalStatusID = @MaritalStatusID)
        BEGIN
            SET @msg = N'Status pernikahan dengan ID ''' + @MaritalStatusID + N''' sudah ada.';
            THROW 50003, @msg, 1;
        END

        INSERT INTO dbo.TblMaritalStatus (MaritalStatusID, MaritalStatusDescription)
        VALUES (@MaritalStatusID, @MaritalStatusDescription);

        EXEC dbo.usp_TblMaritalStatus_GetList @MaritalStatusID = @MaritalStatusID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

IF OBJECT_ID(N'dbo.usp_TblMaritalStatus_Update', N'P') IS NOT NULL
    DROP PROCEDURE dbo.usp_TblMaritalStatus_Update;
GO
CREATE PROCEDURE dbo.usp_TblMaritalStatus_Update
    @MaritalStatusID          varchar(10),
    @MaritalStatusDescription varchar(50)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @msg nvarchar(2048);
    BEGIN TRY
        SET @MaritalStatusID          = NULLIF(LTRIM(RTRIM(@MaritalStatusID)), '');
        SET @MaritalStatusDescription = NULLIF(LTRIM(RTRIM(@MaritalStatusDescription)), '');

        IF @MaritalStatusID IS NULL
            THROW 50007, N'ID status pernikahan wajib diisi.', 1;
        IF @MaritalStatusDescription IS NULL
            THROW 50007, N'Deskripsi status pernikahan wajib diisi.', 1;

        IF NOT EXISTS (SELECT 1 FROM dbo.TblMaritalStatus WHERE MaritalStatusID = @MaritalStatusID)
        BEGIN
            SET @msg = N'Status pernikahan dengan ID ''' + @MaritalStatusID + N''' tidak ditemukan.';
            THROW 50004, @msg, 1;
        END

        UPDATE dbo.TblMaritalStatus
        SET MaritalStatusDescription = @MaritalStatusDescription,
            ModifiedDate             = GETDATE()
        WHERE MaritalStatusID = @MaritalStatusID;

        EXEC dbo.usp_TblMaritalStatus_GetList @MaritalStatusID = @MaritalStatusID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

IF OBJECT_ID(N'dbo.usp_TblMaritalStatus_Delete', N'P') IS NOT NULL
    DROP PROCEDURE dbo.usp_TblMaritalStatus_Delete;
GO
CREATE PROCEDURE dbo.usp_TblMaritalStatus_Delete
    @MaritalStatusID varchar(10)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @msg nvarchar(2048), @Used int;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.TblMaritalStatus WHERE MaritalStatusID = @MaritalStatusID)
        BEGIN
            SET @msg = N'Status pernikahan dengan ID ''' + ISNULL(@MaritalStatusID, N'') + N''' tidak ditemukan.';
            THROW 50004, @msg, 1;
        END

        SET @Used = (SELECT COUNT(*) FROM dbo.DetailKaryawan WHERE MaritalStatus = @MaritalStatusID);
        IF @Used > 0
        BEGIN
            SET @msg = N'Status pernikahan ''' + @MaritalStatusID + N''' masih dipakai oleh '
                     + CAST(@Used AS nvarchar(10)) + N' data karyawan sehingga tidak dapat dihapus.';
            THROW 50002, @msg, 1;
        END

        DELETE FROM dbo.TblMaritalStatus WHERE MaritalStatusID = @MaritalStatusID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO


/* #####################################################################
   2. TblGenderType
   ##################################################################### */

IF OBJECT_ID(N'dbo.usp_TblGenderType_GetList', N'P') IS NOT NULL
    DROP PROCEDURE dbo.usp_TblGenderType_GetList;
GO
CREATE PROCEDURE dbo.usp_TblGenderType_GetList
    @GenderTypeID varchar(10) = NULL,
    @Search       varchar(50) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        DECLARE @Pattern varchar(60) = '%' + NULLIF(LTRIM(RTRIM(@Search)), '') + '%';

        SELECT GenderTypeID, GenderTypeDescription, ModifiedDate
        FROM dbo.TblGenderType
        WHERE (@GenderTypeID IS NULL OR GenderTypeID = @GenderTypeID)
          AND (@Pattern IS NULL
               OR GenderTypeID LIKE @Pattern
               OR GenderTypeDescription LIKE @Pattern)
        ORDER BY GenderTypeID
        OPTION (RECOMPILE);
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

IF OBJECT_ID(N'dbo.usp_TblGenderType_Insert', N'P') IS NOT NULL
    DROP PROCEDURE dbo.usp_TblGenderType_Insert;
GO
CREATE PROCEDURE dbo.usp_TblGenderType_Insert
    @GenderTypeID          varchar(10),
    @GenderTypeDescription varchar(50)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @msg nvarchar(2048);
    BEGIN TRY
        SET @GenderTypeID          = NULLIF(LTRIM(RTRIM(@GenderTypeID)), '');
        SET @GenderTypeDescription = NULLIF(LTRIM(RTRIM(@GenderTypeDescription)), '');

        IF @GenderTypeID IS NULL
            THROW 50007, N'ID gender wajib diisi.', 1;
        IF @GenderTypeDescription IS NULL
            THROW 50007, N'Deskripsi gender wajib diisi.', 1;

        IF EXISTS (SELECT 1 FROM dbo.TblGenderType WHERE GenderTypeID = @GenderTypeID)
        BEGIN
            SET @msg = N'Gender dengan ID ''' + @GenderTypeID + N''' sudah ada.';
            THROW 50003, @msg, 1;
        END

        INSERT INTO dbo.TblGenderType (GenderTypeID, GenderTypeDescription)
        VALUES (@GenderTypeID, @GenderTypeDescription);

        EXEC dbo.usp_TblGenderType_GetList @GenderTypeID = @GenderTypeID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

IF OBJECT_ID(N'dbo.usp_TblGenderType_Update', N'P') IS NOT NULL
    DROP PROCEDURE dbo.usp_TblGenderType_Update;
GO
CREATE PROCEDURE dbo.usp_TblGenderType_Update
    @GenderTypeID          varchar(10),
    @GenderTypeDescription varchar(50)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @msg nvarchar(2048);
    BEGIN TRY
        SET @GenderTypeID          = NULLIF(LTRIM(RTRIM(@GenderTypeID)), '');
        SET @GenderTypeDescription = NULLIF(LTRIM(RTRIM(@GenderTypeDescription)), '');

        IF @GenderTypeID IS NULL
            THROW 50007, N'ID gender wajib diisi.', 1;
        IF @GenderTypeDescription IS NULL
            THROW 50007, N'Deskripsi gender wajib diisi.', 1;

        IF NOT EXISTS (SELECT 1 FROM dbo.TblGenderType WHERE GenderTypeID = @GenderTypeID)
        BEGIN
            SET @msg = N'Gender dengan ID ''' + @GenderTypeID + N''' tidak ditemukan.';
            THROW 50004, @msg, 1;
        END

        UPDATE dbo.TblGenderType
        SET GenderTypeDescription = @GenderTypeDescription,
            ModifiedDate          = GETDATE()
        WHERE GenderTypeID = @GenderTypeID;

        EXEC dbo.usp_TblGenderType_GetList @GenderTypeID = @GenderTypeID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

IF OBJECT_ID(N'dbo.usp_TblGenderType_Delete', N'P') IS NOT NULL
    DROP PROCEDURE dbo.usp_TblGenderType_Delete;
GO
CREATE PROCEDURE dbo.usp_TblGenderType_Delete
    @GenderTypeID varchar(10)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @msg nvarchar(2048), @Used int;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.TblGenderType WHERE GenderTypeID = @GenderTypeID)
        BEGIN
            SET @msg = N'Gender dengan ID ''' + ISNULL(@GenderTypeID, N'') + N''' tidak ditemukan.';
            THROW 50004, @msg, 1;
        END

        SET @Used = (SELECT COUNT(*) FROM dbo.DetailKaryawan WHERE Gender = @GenderTypeID);
        IF @Used > 0
        BEGIN
            SET @msg = N'Gender ''' + @GenderTypeID + N''' masih dipakai oleh '
                     + CAST(@Used AS nvarchar(10)) + N' data karyawan sehingga tidak dapat dihapus.';
            THROW 50002, @msg, 1;
        END

        DELETE FROM dbo.TblGenderType WHERE GenderTypeID = @GenderTypeID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO


/* #####################################################################
   3. TblPosition
   ##################################################################### */

IF OBJECT_ID(N'dbo.usp_TblPosition_GetList', N'P') IS NOT NULL
    DROP PROCEDURE dbo.usp_TblPosition_GetList;
GO
CREATE PROCEDURE dbo.usp_TblPosition_GetList
    @PositionID nvarchar(16)  = NULL,
    @Search     nvarchar(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        DECLARE @Pattern nvarchar(110) = N'%' + NULLIF(LTRIM(RTRIM(@Search)), N'') + N'%';

        SELECT RTRIM(PositionID)          AS PositionID,
               RTRIM(PositionDescription) AS PositionDescription,
               ModifiedDate
        FROM dbo.TblPosition
        WHERE (@PositionID IS NULL OR PositionID = @PositionID)
          AND (@Pattern IS NULL
               OR PositionID LIKE @Pattern
               OR PositionDescription LIKE @Pattern)
        ORDER BY PositionID
        OPTION (RECOMPILE);
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

IF OBJECT_ID(N'dbo.usp_TblPosition_Insert', N'P') IS NOT NULL
    DROP PROCEDURE dbo.usp_TblPosition_Insert;
GO
CREATE PROCEDURE dbo.usp_TblPosition_Insert
    @PositionID          nvarchar(16),
    @PositionDescription nvarchar(100)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @msg nvarchar(2048);
    BEGIN TRY
        SET @PositionID          = NULLIF(LTRIM(RTRIM(@PositionID)), N'');
        SET @PositionDescription = NULLIF(LTRIM(RTRIM(@PositionDescription)), N'');

        IF @PositionID IS NULL
            THROW 50007, N'ID posisi wajib diisi.', 1;
        IF @PositionDescription IS NULL
            THROW 50007, N'Deskripsi posisi wajib diisi.', 1;

        IF EXISTS (SELECT 1 FROM dbo.TblPosition WHERE PositionID = @PositionID)
        BEGIN
            SET @msg = N'Posisi dengan ID ''' + @PositionID + N''' sudah ada.';
            THROW 50003, @msg, 1;
        END

        INSERT INTO dbo.TblPosition (PositionID, PositionDescription)
        VALUES (@PositionID, @PositionDescription);

        EXEC dbo.usp_TblPosition_GetList @PositionID = @PositionID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

IF OBJECT_ID(N'dbo.usp_TblPosition_Update', N'P') IS NOT NULL
    DROP PROCEDURE dbo.usp_TblPosition_Update;
GO
CREATE PROCEDURE dbo.usp_TblPosition_Update
    @PositionID          nvarchar(16),
    @PositionDescription nvarchar(100)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @msg nvarchar(2048);
    BEGIN TRY
        SET @PositionID          = NULLIF(LTRIM(RTRIM(@PositionID)), N'');
        SET @PositionDescription = NULLIF(LTRIM(RTRIM(@PositionDescription)), N'');

        IF @PositionID IS NULL
            THROW 50007, N'ID posisi wajib diisi.', 1;
        IF @PositionDescription IS NULL
            THROW 50007, N'Deskripsi posisi wajib diisi.', 1;

        IF NOT EXISTS (SELECT 1 FROM dbo.TblPosition WHERE PositionID = @PositionID)
        BEGIN
            SET @msg = N'Posisi dengan ID ''' + @PositionID + N''' tidak ditemukan.';
            THROW 50004, @msg, 1;
        END

        UPDATE dbo.TblPosition
        SET PositionDescription = @PositionDescription,
            ModifiedDate        = GETDATE()
        WHERE PositionID = @PositionID;

        EXEC dbo.usp_TblPosition_GetList @PositionID = @PositionID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

IF OBJECT_ID(N'dbo.usp_TblPosition_Delete', N'P') IS NOT NULL
    DROP PROCEDURE dbo.usp_TblPosition_Delete;
GO
CREATE PROCEDURE dbo.usp_TblPosition_Delete
    @PositionID nvarchar(16)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @msg nvarchar(2048), @Used int;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.TblPosition WHERE PositionID = @PositionID)
        BEGIN
            SET @msg = N'Posisi dengan ID ''' + ISNULL(@PositionID, N'') + N''' tidak ditemukan.';
            THROW 50004, @msg, 1;
        END

        SET @Used = (SELECT COUNT(*) FROM dbo.Karyawan WHERE PositionID = @PositionID);
        IF @Used > 0
        BEGIN
            SET @msg = N'Posisi ''' + @PositionID + N''' masih dipakai oleh '
                     + CAST(@Used AS nvarchar(10)) + N' karyawan sehingga tidak dapat dihapus.';
            THROW 50002, @msg, 1;
        END

        DELETE FROM dbo.TblPosition WHERE PositionID = @PositionID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO


/* #####################################################################
   4. TblOffice
   ##################################################################### */

IF OBJECT_ID(N'dbo.usp_TblOffice_GetList', N'P') IS NOT NULL
    DROP PROCEDURE dbo.usp_TblOffice_GetList;
GO
CREATE PROCEDURE dbo.usp_TblOffice_GetList
    @OfficeID nvarchar(8)   = NULL,
    @Search   nvarchar(120) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        DECLARE @Pattern nvarchar(130) = N'%' + NULLIF(LTRIM(RTRIM(@Search)), N'') + N'%';

        SELECT RTRIM(OfficeID)          AS OfficeID,
               RTRIM(OfficeDescription) AS OfficeDescription,
               ModifiedDate
        FROM dbo.TblOffice
        WHERE (@OfficeID IS NULL OR OfficeID = @OfficeID)
          AND (@Pattern IS NULL
               OR OfficeID LIKE @Pattern
               OR OfficeDescription LIKE @Pattern)
        ORDER BY OfficeID
        OPTION (RECOMPILE);
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

IF OBJECT_ID(N'dbo.usp_TblOffice_Insert', N'P') IS NOT NULL
    DROP PROCEDURE dbo.usp_TblOffice_Insert;
GO
CREATE PROCEDURE dbo.usp_TblOffice_Insert
    @OfficeID          nvarchar(8),
    @OfficeDescription nvarchar(120)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @msg nvarchar(2048);
    BEGIN TRY
        SET @OfficeID          = NULLIF(LTRIM(RTRIM(@OfficeID)), N'');
        SET @OfficeDescription = NULLIF(LTRIM(RTRIM(@OfficeDescription)), N'');

        IF @OfficeID IS NULL
            THROW 50007, N'ID kantor wajib diisi.', 1;
        IF @OfficeDescription IS NULL
            THROW 50007, N'Deskripsi kantor wajib diisi.', 1;

        IF EXISTS (SELECT 1 FROM dbo.TblOffice WHERE OfficeID = @OfficeID)
        BEGIN
            SET @msg = N'Kantor dengan ID ''' + @OfficeID + N''' sudah ada.';
            THROW 50003, @msg, 1;
        END

        INSERT INTO dbo.TblOffice (OfficeID, OfficeDescription)
        VALUES (@OfficeID, @OfficeDescription);

        EXEC dbo.usp_TblOffice_GetList @OfficeID = @OfficeID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

IF OBJECT_ID(N'dbo.usp_TblOffice_Update', N'P') IS NOT NULL
    DROP PROCEDURE dbo.usp_TblOffice_Update;
GO
CREATE PROCEDURE dbo.usp_TblOffice_Update
    @OfficeID          nvarchar(8),
    @OfficeDescription nvarchar(120)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @msg nvarchar(2048);
    BEGIN TRY
        SET @OfficeID          = NULLIF(LTRIM(RTRIM(@OfficeID)), N'');
        SET @OfficeDescription = NULLIF(LTRIM(RTRIM(@OfficeDescription)), N'');

        IF @OfficeID IS NULL
            THROW 50007, N'ID kantor wajib diisi.', 1;
        IF @OfficeDescription IS NULL
            THROW 50007, N'Deskripsi kantor wajib diisi.', 1;

        IF NOT EXISTS (SELECT 1 FROM dbo.TblOffice WHERE OfficeID = @OfficeID)
        BEGIN
            SET @msg = N'Kantor dengan ID ''' + @OfficeID + N''' tidak ditemukan.';
            THROW 50004, @msg, 1;
        END

        UPDATE dbo.TblOffice
        SET OfficeDescription = @OfficeDescription,
            ModifiedDate      = GETDATE()
        WHERE OfficeID = @OfficeID;

        EXEC dbo.usp_TblOffice_GetList @OfficeID = @OfficeID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

IF OBJECT_ID(N'dbo.usp_TblOffice_Delete', N'P') IS NOT NULL
    DROP PROCEDURE dbo.usp_TblOffice_Delete;
GO
CREATE PROCEDURE dbo.usp_TblOffice_Delete
    @OfficeID nvarchar(8)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @msg nvarchar(2048), @Used int;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.TblOffice WHERE OfficeID = @OfficeID)
        BEGIN
            SET @msg = N'Kantor dengan ID ''' + ISNULL(@OfficeID, N'') + N''' tidak ditemukan.';
            THROW 50004, @msg, 1;
        END

        SET @Used = (SELECT COUNT(*) FROM dbo.Karyawan WHERE OfficeID = @OfficeID);
        IF @Used > 0
        BEGIN
            SET @msg = N'Kantor ''' + @OfficeID + N''' masih dipakai oleh '
                     + CAST(@Used AS nvarchar(10)) + N' karyawan sehingga tidak dapat dihapus.';
            THROW 50002, @msg, 1;
        END

        DELETE FROM dbo.TblOffice WHERE OfficeID = @OfficeID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO


/* #####################################################################
   5. Departments
   ##################################################################### */

IF OBJECT_ID(N'dbo.usp_Departments_GetList', N'P') IS NOT NULL
    DROP PROCEDURE dbo.usp_Departments_GetList;
GO
CREATE PROCEDURE dbo.usp_Departments_GetList
    @dept_id nvarchar(16)  = NULL,
    @Search  nvarchar(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        DECLARE @Pattern nvarchar(110) = N'%' + NULLIF(LTRIM(RTRIM(@Search)), N'') + N'%';

        SELECT RTRIM(d.dept_id)       AS dept_id,
               RTRIM(d.dept_parentid) AS dept_parentid,
               RTRIM(d.dept_name)     AS dept_name,
               RTRIM(dp.dept_name)    AS parent_name
        FROM dbo.Departments AS d
        LEFT JOIN dbo.Departments AS dp ON dp.dept_id = d.dept_parentid
        WHERE (@dept_id IS NULL OR d.dept_id = @dept_id)
          AND (@Pattern IS NULL
               OR d.dept_id LIKE @Pattern
               OR d.dept_name LIKE @Pattern
               OR dp.dept_name LIKE @Pattern)
        ORDER BY d.dept_id
        OPTION (RECOMPILE);
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

IF OBJECT_ID(N'dbo.usp_Departments_Insert', N'P') IS NOT NULL
    DROP PROCEDURE dbo.usp_Departments_Insert;
GO
CREATE PROCEDURE dbo.usp_Departments_Insert
    @dept_id       nvarchar(16),
    @dept_parentid nvarchar(16) = NULL,
    @dept_name     nvarchar(100)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @msg nvarchar(2048);
    BEGIN TRY
        SET @dept_id       = NULLIF(LTRIM(RTRIM(@dept_id)), N'');
        SET @dept_parentid = NULLIF(LTRIM(RTRIM(@dept_parentid)), N'');
        SET @dept_name     = NULLIF(LTRIM(RTRIM(@dept_name)), N'');

        IF @dept_id IS NULL
            THROW 50007, N'ID departemen wajib diisi.', 1;
        IF @dept_name IS NULL
            THROW 50007, N'Nama departemen wajib diisi.', 1;
        IF @dept_parentid = @dept_id
            THROW 50007, N'Departemen tidak boleh menjadi induk dirinya sendiri.', 1;

        IF EXISTS (SELECT 1 FROM dbo.Departments WHERE dept_id = @dept_id)
        BEGIN
            SET @msg = N'Departemen dengan ID ''' + @dept_id + N''' sudah ada.';
            THROW 50003, @msg, 1;
        END

        IF @dept_parentid IS NOT NULL
           AND NOT EXISTS (SELECT 1 FROM dbo.Departments WHERE dept_id = @dept_parentid)
        BEGIN
            SET @msg = N'Departemen induk ''' + @dept_parentid + N''' tidak ditemukan.';
            THROW 50005, @msg, 1;
        END

        INSERT INTO dbo.Departments (dept_id, dept_parentid, dept_name)
        VALUES (@dept_id, @dept_parentid, @dept_name);

        EXEC dbo.usp_Departments_GetList @dept_id = @dept_id;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

IF OBJECT_ID(N'dbo.usp_Departments_Update', N'P') IS NOT NULL
    DROP PROCEDURE dbo.usp_Departments_Update;
GO
CREATE PROCEDURE dbo.usp_Departments_Update
    @dept_id       nvarchar(16),
    @dept_parentid nvarchar(16) = NULL,
    @dept_name     nvarchar(100)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @msg nvarchar(2048), @Ancestor nvarchar(16), @Depth int = 0;
    BEGIN TRY
        SET @dept_id       = NULLIF(LTRIM(RTRIM(@dept_id)), N'');
        SET @dept_parentid = NULLIF(LTRIM(RTRIM(@dept_parentid)), N'');
        SET @dept_name     = NULLIF(LTRIM(RTRIM(@dept_name)), N'');

        IF @dept_id IS NULL
            THROW 50007, N'ID departemen wajib diisi.', 1;
        IF @dept_name IS NULL
            THROW 50007, N'Nama departemen wajib diisi.', 1;

        IF NOT EXISTS (SELECT 1 FROM dbo.Departments WHERE dept_id = @dept_id)
        BEGIN
            SET @msg = N'Departemen dengan ID ''' + @dept_id + N''' tidak ditemukan.';
            THROW 50004, @msg, 1;
        END

        IF @dept_parentid IS NOT NULL
           AND NOT EXISTS (SELECT 1 FROM dbo.Departments WHERE dept_id = @dept_parentid)
        BEGIN
            SET @msg = N'Departemen induk ''' + @dept_parentid + N''' tidak ditemukan.';
            THROW 50005, @msg, 1;
        END

        -- Cegah hierarki melingkar: telusuri induk baru ke atas (tanpa CTE).
        -- Jika bertemu departemen ini sendiri, induk baru adalah turunannya.
        SET @Ancestor = @dept_parentid;
        WHILE @Ancestor IS NOT NULL AND @Depth < 100
        BEGIN
            IF @Ancestor = @dept_id
                THROW 50007, N'Induk departemen tidak valid: departemen tidak boleh berada di bawah dirinya sendiri atau turunannya.', 1;

            SET @Ancestor = (SELECT dept_parentid FROM dbo.Departments WHERE dept_id = @Ancestor);
            SET @Depth += 1;
        END

        UPDATE dbo.Departments
        SET dept_parentid = @dept_parentid,
            dept_name     = @dept_name
        WHERE dept_id = @dept_id;

        EXEC dbo.usp_Departments_GetList @dept_id = @dept_id;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

IF OBJECT_ID(N'dbo.usp_Departments_Delete', N'P') IS NOT NULL
    DROP PROCEDURE dbo.usp_Departments_Delete;
GO
CREATE PROCEDURE dbo.usp_Departments_Delete
    @dept_id nvarchar(16)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @msg nvarchar(2048), @UsedKaryawan int, @UsedChild int;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.Departments WHERE dept_id = @dept_id)
        BEGIN
            SET @msg = N'Departemen dengan ID ''' + ISNULL(@dept_id, N'') + N''' tidak ditemukan.';
            THROW 50004, @msg, 1;
        END

        SET @UsedChild = (SELECT COUNT(*) FROM dbo.Departments WHERE dept_parentid = @dept_id);
        IF @UsedChild > 0
        BEGIN
            SET @msg = N'Departemen ''' + @dept_id + N''' masih menjadi induk dari '
                     + CAST(@UsedChild AS nvarchar(10)) + N' departemen lain sehingga tidak dapat dihapus.';
            THROW 50002, @msg, 1;
        END

        SET @UsedKaryawan = (SELECT COUNT(*) FROM dbo.Karyawan WHERE Dept_ID = @dept_id);
        IF @UsedKaryawan > 0
        BEGIN
            SET @msg = N'Departemen ''' + @dept_id + N''' masih dipakai oleh '
                     + CAST(@UsedKaryawan AS nvarchar(10)) + N' karyawan sehingga tidak dapat dihapus.';
            THROW 50002, @msg, 1;
        END

        DELETE FROM dbo.Departments WHERE dept_id = @dept_id;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

/* ---------------------------------------------------------------------
   usp_Departments_GetTree
   Hierarki departemen dengan kolom Level dan Path, tanpa CTE:
   temp table #Tree diisi level per level dengan WHILE.
   Level 0 = departemen puncak (dept_parentid IS NULL). Setiap putaran
   menambahkan anak dari baris yang masuk di putaran sebelumnya, sampai
   tidak ada baris baru. Path = jalur nama dari puncak, dipisah ' > ';
   SortPath (jalur ID) dipakai untuk urutan tampilan pohon.
   --------------------------------------------------------------------- */
IF OBJECT_ID(N'dbo.usp_Departments_GetTree', N'P') IS NOT NULL
    DROP PROCEDURE dbo.usp_Departments_GetTree;
GO
CREATE PROCEDURE dbo.usp_Departments_GetTree
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Level int = 0, @Added int;
    BEGIN TRY
        IF OBJECT_ID(N'tempdb..#Tree') IS NOT NULL DROP TABLE #Tree;

        CREATE TABLE #Tree
        (
            dept_id       nvarchar(16)   NOT NULL PRIMARY KEY,
            dept_parentid nvarchar(16)   NULL,
            dept_name     nvarchar(100)  NOT NULL,
            [Level]       int            NOT NULL,
            [Path]        nvarchar(2000) NOT NULL,
            SortPath      nvarchar(2000) NOT NULL
        );

        -- level 0: departemen puncak
        INSERT INTO #Tree (dept_id, dept_parentid, dept_name, [Level], [Path], SortPath)
        SELECT RTRIM(d.dept_id), NULL, RTRIM(d.dept_name), 0, RTRIM(d.dept_name), RTRIM(d.dept_id)
        FROM dbo.Departments AS d
        WHERE d.dept_parentid IS NULL;

        SET @Added = @@ROWCOUNT;

        -- level berikutnya: anak dari baris level sebelumnya
        WHILE @Added > 0 AND @Level < 100
        BEGIN
            INSERT INTO #Tree (dept_id, dept_parentid, dept_name, [Level], [Path], SortPath)
            SELECT RTRIM(d.dept_id),
                   t.dept_id,
                   RTRIM(d.dept_name),
                   t.[Level] + 1,
                   t.[Path] + N' > ' + RTRIM(d.dept_name),
                   t.SortPath + N'/' + RTRIM(d.dept_id)
            FROM dbo.Departments AS d
            INNER JOIN #Tree AS t ON t.dept_id = d.dept_parentid
            WHERE t.[Level] = @Level
              AND NOT EXISTS (SELECT 1 FROM #Tree AS x WHERE x.dept_id = d.dept_id);

            SET @Added = @@ROWCOUNT;
            SET @Level += 1;
        END

        SELECT dept_id, dept_parentid, dept_name, [Level], [Path]
        FROM #Tree
        ORDER BY SortPath;

        DROP TABLE #Tree;
    END TRY
    BEGIN CATCH
        IF OBJECT_ID(N'tempdb..#Tree') IS NOT NULL DROP TABLE #Tree;
        THROW;
    END CATCH
END
GO


/* #####################################################################
   6. TblPlafond
   ##################################################################### */

IF OBJECT_ID(N'dbo.usp_TblPlafond_GetList', N'P') IS NOT NULL
    DROP PROCEDURE dbo.usp_TblPlafond_GetList;
GO
CREATE PROCEDURE dbo.usp_TblPlafond_GetList
    @PlafondID nvarchar(16)  = NULL,
    @Search    nvarchar(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        DECLARE @Pattern nvarchar(110) = N'%' + NULLIF(LTRIM(RTRIM(@Search)), N'') + N'%';

        SELECT RTRIM(PlafondID)          AS PlafondID,
               Amount,
               RTRIM(PlafondDescription) AS PlafondDescription,
               ModifiedDate
        FROM dbo.TblPlafond
        WHERE (@PlafondID IS NULL OR PlafondID = @PlafondID)
          AND (@Pattern IS NULL
               OR PlafondID LIKE @Pattern
               OR PlafondDescription LIKE @Pattern)
        ORDER BY Amount, PlafondID
        OPTION (RECOMPILE);
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

IF OBJECT_ID(N'dbo.usp_TblPlafond_Insert', N'P') IS NOT NULL
    DROP PROCEDURE dbo.usp_TblPlafond_Insert;
GO
CREATE PROCEDURE dbo.usp_TblPlafond_Insert
    @PlafondID          nvarchar(16),
    @Amount             money,
    @PlafondDescription nvarchar(100)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @msg nvarchar(2048);
    BEGIN TRY
        SET @PlafondID          = NULLIF(LTRIM(RTRIM(@PlafondID)), N'');
        SET @PlafondDescription = NULLIF(LTRIM(RTRIM(@PlafondDescription)), N'');

        IF @PlafondID IS NULL
            THROW 50007, N'ID plafond wajib diisi.', 1;
        IF @Amount IS NULL
            THROW 50007, N'Amount plafond wajib diisi.', 1;
        IF @Amount < 0
            THROW 50007, N'Amount plafond tidak boleh negatif.', 1;
        IF @PlafondDescription IS NULL
            THROW 50007, N'Deskripsi plafond wajib diisi.', 1;

        IF EXISTS (SELECT 1 FROM dbo.TblPlafond WHERE PlafondID = @PlafondID)
        BEGIN
            SET @msg = N'Plafond dengan ID ''' + @PlafondID + N''' sudah ada.';
            THROW 50003, @msg, 1;
        END

        INSERT INTO dbo.TblPlafond (PlafondID, Amount, PlafondDescription)
        VALUES (@PlafondID, @Amount, @PlafondDescription);

        EXEC dbo.usp_TblPlafond_GetList @PlafondID = @PlafondID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

IF OBJECT_ID(N'dbo.usp_TblPlafond_Update', N'P') IS NOT NULL
    DROP PROCEDURE dbo.usp_TblPlafond_Update;
GO
CREATE PROCEDURE dbo.usp_TblPlafond_Update
    @PlafondID          nvarchar(16),
    @Amount             money,
    @PlafondDescription nvarchar(100)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @msg nvarchar(2048);
    BEGIN TRY
        SET @PlafondID          = NULLIF(LTRIM(RTRIM(@PlafondID)), N'');
        SET @PlafondDescription = NULLIF(LTRIM(RTRIM(@PlafondDescription)), N'');

        IF @PlafondID IS NULL
            THROW 50007, N'ID plafond wajib diisi.', 1;
        IF @Amount IS NULL
            THROW 50007, N'Amount plafond wajib diisi.', 1;
        IF @Amount < 0
            THROW 50007, N'Amount plafond tidak boleh negatif.', 1;
        IF @PlafondDescription IS NULL
            THROW 50007, N'Deskripsi plafond wajib diisi.', 1;

        IF NOT EXISTS (SELECT 1 FROM dbo.TblPlafond WHERE PlafondID = @PlafondID)
        BEGIN
            SET @msg = N'Plafond dengan ID ''' + @PlafondID + N''' tidak ditemukan.';
            THROW 50004, @msg, 1;
        END

        UPDATE dbo.TblPlafond
        SET Amount             = @Amount,
            PlafondDescription = @PlafondDescription,
            ModifiedDate       = GETDATE()
        WHERE PlafondID = @PlafondID;

        EXEC dbo.usp_TblPlafond_GetList @PlafondID = @PlafondID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

IF OBJECT_ID(N'dbo.usp_TblPlafond_Delete', N'P') IS NOT NULL
    DROP PROCEDURE dbo.usp_TblPlafond_Delete;
GO
CREATE PROCEDURE dbo.usp_TblPlafond_Delete
    @PlafondID nvarchar(16)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @msg nvarchar(2048), @Used int;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.TblPlafond WHERE PlafondID = @PlafondID)
        BEGIN
            SET @msg = N'Plafond dengan ID ''' + ISNULL(@PlafondID, N'') + N''' tidak ditemukan.';
            THROW 50004, @msg, 1;
        END

        SET @Used = (SELECT COUNT(*) FROM dbo.Anggota WHERE Plafond = @PlafondID);
        IF @Used > 0
        BEGIN
            SET @msg = N'Plafond ''' + @PlafondID + N''' masih dipakai oleh '
                     + CAST(@Used AS nvarchar(10)) + N' data anggota sehingga tidak dapat dihapus.';
            THROW 50002, @msg, 1;
        END

        DELETE FROM dbo.TblPlafond WHERE PlafondID = @PlafondID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO


/* #####################################################################
   7. Branch
   ##################################################################### */

IF OBJECT_ID(N'dbo.usp_Branch_GetList', N'P') IS NOT NULL
    DROP PROCEDURE dbo.usp_Branch_GetList;
GO
CREATE PROCEDURE dbo.usp_Branch_GetList
    @BranchID varchar(10)  = NULL,
    @Search   varchar(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        DECLARE @Pattern varchar(110) = '%' + NULLIF(LTRIM(RTRIM(@Search)), '') + '%';

        SELECT BranchID, BranchFullName, BranchAddress, ModifiedDate
        FROM dbo.Branch
        WHERE (@BranchID IS NULL OR BranchID = @BranchID)
          AND (@Pattern IS NULL
               OR BranchID LIKE @Pattern
               OR BranchFullName LIKE @Pattern
               OR BranchAddress LIKE @Pattern)
        ORDER BY BranchID
        OPTION (RECOMPILE);
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

IF OBJECT_ID(N'dbo.usp_Branch_Insert', N'P') IS NOT NULL
    DROP PROCEDURE dbo.usp_Branch_Insert;
GO
CREATE PROCEDURE dbo.usp_Branch_Insert
    @BranchID       varchar(10),
    @BranchFullName varchar(100),
    @BranchAddress  varchar(200) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @msg nvarchar(2048);
    BEGIN TRY
        SET @BranchID       = NULLIF(LTRIM(RTRIM(@BranchID)), '');
        SET @BranchFullName = NULLIF(LTRIM(RTRIM(@BranchFullName)), '');
        SET @BranchAddress  = NULLIF(LTRIM(RTRIM(@BranchAddress)), '');

        IF @BranchID IS NULL
            THROW 50007, N'ID cabang wajib diisi.', 1;
        IF @BranchFullName IS NULL
            THROW 50007, N'Nama cabang wajib diisi.', 1;

        IF EXISTS (SELECT 1 FROM dbo.Branch WHERE BranchID = @BranchID)
        BEGIN
            SET @msg = N'Cabang dengan ID ''' + @BranchID + N''' sudah ada.';
            THROW 50003, @msg, 1;
        END

        INSERT INTO dbo.Branch (BranchID, BranchFullName, BranchAddress)
        VALUES (@BranchID, @BranchFullName, @BranchAddress);

        EXEC dbo.usp_Branch_GetList @BranchID = @BranchID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

IF OBJECT_ID(N'dbo.usp_Branch_Update', N'P') IS NOT NULL
    DROP PROCEDURE dbo.usp_Branch_Update;
GO
CREATE PROCEDURE dbo.usp_Branch_Update
    @BranchID       varchar(10),
    @BranchFullName varchar(100),
    @BranchAddress  varchar(200) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @msg nvarchar(2048);
    BEGIN TRY
        SET @BranchID       = NULLIF(LTRIM(RTRIM(@BranchID)), '');
        SET @BranchFullName = NULLIF(LTRIM(RTRIM(@BranchFullName)), '');
        SET @BranchAddress  = NULLIF(LTRIM(RTRIM(@BranchAddress)), '');

        IF @BranchID IS NULL
            THROW 50007, N'ID cabang wajib diisi.', 1;
        IF @BranchFullName IS NULL
            THROW 50007, N'Nama cabang wajib diisi.', 1;

        IF NOT EXISTS (SELECT 1 FROM dbo.Branch WHERE BranchID = @BranchID)
        BEGIN
            SET @msg = N'Cabang dengan ID ''' + @BranchID + N''' tidak ditemukan.';
            THROW 50004, @msg, 1;
        END

        UPDATE dbo.Branch
        SET BranchFullName = @BranchFullName,
            BranchAddress  = @BranchAddress,
            ModifiedDate   = GETDATE()
        WHERE BranchID = @BranchID;

        EXEC dbo.usp_Branch_GetList @BranchID = @BranchID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

IF OBJECT_ID(N'dbo.usp_Branch_Delete', N'P') IS NOT NULL
    DROP PROCEDURE dbo.usp_Branch_Delete;
GO
CREATE PROCEDURE dbo.usp_Branch_Delete
    @BranchID varchar(10)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @msg nvarchar(2048), @UsedKaryawan int, @UsedAnggota int;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.Branch WHERE BranchID = @BranchID)
        BEGIN
            SET @msg = N'Cabang dengan ID ''' + ISNULL(@BranchID, '') + N''' tidak ditemukan.';
            THROW 50004, @msg, 1;
        END

        SET @UsedKaryawan = (SELECT COUNT(*) FROM dbo.Karyawan WHERE BranchID = @BranchID);
        SET @UsedAnggota  = (SELECT COUNT(*) FROM dbo.Anggota  WHERE BranchID = @BranchID);
        IF @UsedKaryawan > 0 OR @UsedAnggota > 0
        BEGIN
            SET @msg = N'Cabang ''' + @BranchID + N''' masih dipakai oleh '
                     + CAST(@UsedKaryawan AS nvarchar(10)) + N' karyawan dan '
                     + CAST(@UsedAnggota AS nvarchar(10)) + N' data anggota sehingga tidak dapat dihapus.';
            THROW 50002, @msg, 1;
        END

        DELETE FROM dbo.Branch WHERE BranchID = @BranchID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO


/* #####################################################################
   8. Karyawan
   ##################################################################### */

/* ---------------------------------------------------------------------
   usp_Karyawan_ValidateReferences
   Validasi bersama untuk usp_Karyawan_Insert/Update/Save: kolom wajib
   terisi dan setiap foreign key menunjuk data yang ada.
   --------------------------------------------------------------------- */
IF OBJECT_ID(N'dbo.usp_Karyawan_ValidateReferences', N'P') IS NOT NULL
    DROP PROCEDURE dbo.usp_Karyawan_ValidateReferences;
GO
CREATE PROCEDURE dbo.usp_Karyawan_ValidateReferences
    @BranchID   varchar(10),
    @Dept_ID    nvarchar(16),
    @OfficeID   nvarchar(8),
    @PositionID nvarchar(16)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @msg nvarchar(2048);
    BEGIN TRY
        IF @BranchID IS NULL
            THROW 50007, N'Cabang wajib dipilih.', 1;
        IF @Dept_ID IS NULL
            THROW 50007, N'Departemen wajib dipilih.', 1;
        IF @OfficeID IS NULL
            THROW 50007, N'Kantor wajib dipilih.', 1;
        IF @PositionID IS NULL
            THROW 50007, N'Posisi wajib dipilih.', 1;

        IF NOT EXISTS (SELECT 1 FROM dbo.Branch WHERE BranchID = @BranchID)
        BEGIN
            SET @msg = N'Cabang ''' + @BranchID + N''' tidak ditemukan.';
            THROW 50005, @msg, 1;
        END
        IF NOT EXISTS (SELECT 1 FROM dbo.Departments WHERE dept_id = @Dept_ID)
        BEGIN
            SET @msg = N'Departemen ''' + @Dept_ID + N''' tidak ditemukan.';
            THROW 50005, @msg, 1;
        END
        IF NOT EXISTS (SELECT 1 FROM dbo.TblOffice WHERE OfficeID = @OfficeID)
        BEGIN
            SET @msg = N'Kantor ''' + @OfficeID + N''' tidak ditemukan.';
            THROW 50005, @msg, 1;
        END
        IF NOT EXISTS (SELECT 1 FROM dbo.TblPosition WHERE PositionID = @PositionID)
        BEGIN
            SET @msg = N'Posisi ''' + @PositionID + N''' tidak ditemukan.';
            THROW 50005, @msg, 1;
        END
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

/* ---------------------------------------------------------------------
   usp_Karyawan_GetList
   Data karyawan lengkap (Karyawan + DetailKaryawan + nama referensi).
   Dipakai untuk detail / form edit: GET /api/karyawan/{id}.
   --------------------------------------------------------------------- */
IF OBJECT_ID(N'dbo.usp_Karyawan_GetList', N'P') IS NOT NULL
    DROP PROCEDURE dbo.usp_Karyawan_GetList;
GO
CREATE PROCEDURE dbo.usp_Karyawan_GetList
    @KaryawanID varchar(10)  = NULL,
    @Search     varchar(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        DECLARE @Pattern varchar(110) = '%' + NULLIF(LTRIM(RTRIM(@Search)), '') + '%';

        SELECT v.KaryawanID,
               v.BranchID,
               v.NamaCabang,
               v.Isactive,
               v.StatusKaryawan,
               v.Dept_ID,
               v.NamaDepartemen,
               v.NamaDepartemenInduk,
               v.OfficeID,
               v.NamaKantor,
               v.PositionID,
               v.NamaPosisi,
               dk.FirstName,
               dk.MiddleName,
               dk.LastName,
               v.NamaLengkap,
               v.EmailAddress,
               dk.Phone,
               dk.BirthDate,
               RTRIM(dk.BirthPlace) AS BirthPlace,
               v.MaritalStatusID    AS MaritalStatus,
               v.StatusPernikahan,
               v.GenderTypeID       AS Gender,
               v.Gender             AS GenderDescription,
               RTRIM(dk.Other)      AS Other,
               v.HP,
               dk.ModifiedDate
        FROM dbo.vw_KaryawanLengkap AS v
        LEFT JOIN dbo.DetailKaryawan AS dk ON dk.KaryawanID = v.KaryawanID
        WHERE (@KaryawanID IS NULL OR v.KaryawanID = @KaryawanID)
          AND (@Pattern IS NULL
               OR v.KaryawanID LIKE @Pattern
               OR v.NamaLengkap LIKE @Pattern
               OR v.EmailAddress LIKE @Pattern)
        ORDER BY v.KaryawanID
        OPTION (RECOMPILE);
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

/* usp_Karyawan_Insert / _Update: hanya tabel Karyawan.
   Form aplikasi memakai usp_Karyawan_Save (Karyawan + DetailKaryawan). */
IF OBJECT_ID(N'dbo.usp_Karyawan_Insert', N'P') IS NOT NULL
    DROP PROCEDURE dbo.usp_Karyawan_Insert;
GO
CREATE PROCEDURE dbo.usp_Karyawan_Insert
    @KaryawanID varchar(10),
    @BranchID   varchar(10),
    @Isactive   bit = 1,
    @Dept_ID    nvarchar(16),
    @OfficeID   nvarchar(8),
    @PositionID nvarchar(16)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @msg nvarchar(2048);
    BEGIN TRY
        SET @KaryawanID = NULLIF(LTRIM(RTRIM(@KaryawanID)), '');
        SET @BranchID   = NULLIF(LTRIM(RTRIM(@BranchID)), '');
        SET @Dept_ID    = NULLIF(LTRIM(RTRIM(@Dept_ID)), N'');
        SET @OfficeID   = NULLIF(LTRIM(RTRIM(@OfficeID)), N'');
        SET @PositionID = NULLIF(LTRIM(RTRIM(@PositionID)), N'');

        IF @KaryawanID IS NULL
            THROW 50007, N'ID karyawan wajib diisi.', 1;

        IF EXISTS (SELECT 1 FROM dbo.Karyawan WHERE KaryawanID = @KaryawanID)
        BEGIN
            SET @msg = N'Karyawan dengan ID ''' + @KaryawanID + N''' sudah ada.';
            THROW 50003, @msg, 1;
        END

        EXEC dbo.usp_Karyawan_ValidateReferences
             @BranchID = @BranchID, @Dept_ID = @Dept_ID,
             @OfficeID = @OfficeID, @PositionID = @PositionID;

        INSERT INTO dbo.Karyawan (KaryawanID, BranchID, Isactive, Dept_ID, OfficeID, PositionID)
        VALUES (@KaryawanID, @BranchID, ISNULL(@Isactive, 1), @Dept_ID, @OfficeID, @PositionID);

        EXEC dbo.usp_Karyawan_GetList @KaryawanID = @KaryawanID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

IF OBJECT_ID(N'dbo.usp_Karyawan_Update', N'P') IS NOT NULL
    DROP PROCEDURE dbo.usp_Karyawan_Update;
GO
CREATE PROCEDURE dbo.usp_Karyawan_Update
    @KaryawanID varchar(10),
    @BranchID   varchar(10),
    @Isactive   bit,
    @Dept_ID    nvarchar(16),
    @OfficeID   nvarchar(8),
    @PositionID nvarchar(16)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @msg nvarchar(2048);
    BEGIN TRY
        SET @KaryawanID = NULLIF(LTRIM(RTRIM(@KaryawanID)), '');
        SET @BranchID   = NULLIF(LTRIM(RTRIM(@BranchID)), '');
        SET @Dept_ID    = NULLIF(LTRIM(RTRIM(@Dept_ID)), N'');
        SET @OfficeID   = NULLIF(LTRIM(RTRIM(@OfficeID)), N'');
        SET @PositionID = NULLIF(LTRIM(RTRIM(@PositionID)), N'');

        IF @KaryawanID IS NULL
            THROW 50007, N'ID karyawan wajib diisi.', 1;
        IF @Isactive IS NULL
            THROW 50007, N'Status aktif karyawan wajib diisi.', 1;

        IF NOT EXISTS (SELECT 1 FROM dbo.Karyawan WHERE KaryawanID = @KaryawanID)
        BEGIN
            SET @msg = N'Karyawan dengan ID ''' + @KaryawanID + N''' tidak ditemukan.';
            THROW 50004, @msg, 1;
        END

        EXEC dbo.usp_Karyawan_ValidateReferences
             @BranchID = @BranchID, @Dept_ID = @Dept_ID,
             @OfficeID = @OfficeID, @PositionID = @PositionID;

        UPDATE dbo.Karyawan
        SET BranchID   = @BranchID,
            Isactive   = @Isactive,
            Dept_ID    = @Dept_ID,
            OfficeID   = @OfficeID,
            PositionID = @PositionID
        WHERE KaryawanID = @KaryawanID;

        EXEC dbo.usp_Karyawan_GetList @KaryawanID = @KaryawanID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

/* ---------------------------------------------------------------------
   usp_Karyawan_Delete
   Ditolak (error 50001) jika karyawan masih punya data di Anggota,
   termasuk anggota yang sudah di-void: baris void tetap ada dan tetap
   terikat foreign key. DetailKaryawan (relasi 1:1, bagian dari data
   karyawan) ikut dihapus dalam satu transaksi.
   --------------------------------------------------------------------- */
IF OBJECT_ID(N'dbo.usp_Karyawan_Delete', N'P') IS NOT NULL
    DROP PROCEDURE dbo.usp_Karyawan_Delete;
GO
CREATE PROCEDURE dbo.usp_Karyawan_Delete
    @KaryawanID varchar(10)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @msg nvarchar(2048), @Used int;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.Karyawan WHERE KaryawanID = @KaryawanID)
        BEGIN
            SET @msg = N'Karyawan dengan ID ''' + ISNULL(@KaryawanID, '') + N''' tidak ditemukan.';
            THROW 50004, @msg, 1;
        END

        SET @Used = (SELECT COUNT(*) FROM dbo.Anggota WHERE KaryawanID = @KaryawanID);
        IF @Used > 0
        BEGIN
            SET @msg = N'Karyawan ''' + @KaryawanID + N''' tidak dapat dihapus karena masih memiliki '
                     + CAST(@Used AS nvarchar(10)) + N' data keanggotaan. '
                     + N'Nonaktifkan karyawan sebagai gantinya.';
            THROW 50001, @msg, 1;
        END

        BEGIN TRANSACTION;
            DELETE FROM dbo.DetailKaryawan WHERE KaryawanID = @KaryawanID;
            DELETE FROM dbo.Karyawan       WHERE KaryawanID = @KaryawanID;
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO


/* #####################################################################
   9. DetailKaryawan
   ##################################################################### */

/* ---------------------------------------------------------------------
   usp_DetailKaryawan_ValidateData
   Validasi bersama untuk usp_DetailKaryawan_Insert/Update dan
   usp_Karyawan_Save: field wajib, referensi, tanggal lahir, dan
   keunikan email (email milik karyawan yang sama tidak dihitung).
   --------------------------------------------------------------------- */
IF OBJECT_ID(N'dbo.usp_DetailKaryawan_ValidateData', N'P') IS NOT NULL
    DROP PROCEDURE dbo.usp_DetailKaryawan_ValidateData;
GO
CREATE PROCEDURE dbo.usp_DetailKaryawan_ValidateData
    @KaryawanID    varchar(10),
    @FirstName     varchar(50),
    @EmailAddress  varchar(50),
    @BirthDate     datetime,
    @MaritalStatus varchar(10),
    @Gender        varchar(10)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @msg nvarchar(2048);
    BEGIN TRY
        IF @FirstName IS NULL
            THROW 50007, N'Nama depan wajib diisi.', 1;
        IF @MaritalStatus IS NULL
            THROW 50007, N'Status pernikahan wajib dipilih.', 1;
        IF @Gender IS NULL
            THROW 50007, N'Gender wajib dipilih.', 1;
        IF @EmailAddress IS NOT NULL AND @EmailAddress NOT LIKE '%_@_%._%'
            THROW 50007, N'Format email tidak valid.', 1;
        IF @BirthDate IS NOT NULL AND @BirthDate > GETDATE()
            THROW 50007, N'Tanggal lahir tidak boleh di masa depan.', 1;

        IF NOT EXISTS (SELECT 1 FROM dbo.TblMaritalStatus WHERE MaritalStatusID = @MaritalStatus)
        BEGIN
            SET @msg = N'Status pernikahan ''' + @MaritalStatus + N''' tidak ditemukan.';
            THROW 50005, @msg, 1;
        END
        IF NOT EXISTS (SELECT 1 FROM dbo.TblGenderType WHERE GenderTypeID = @Gender)
        BEGIN
            SET @msg = N'Gender ''' + @Gender + N''' tidak ditemukan.';
            THROW 50005, @msg, 1;
        END

        IF @EmailAddress IS NOT NULL
           AND EXISTS (SELECT 1 FROM dbo.DetailKaryawan
                       WHERE EmailAddress = @EmailAddress
                         AND KaryawanID <> @KaryawanID)
        BEGIN
            SET @msg = N'Email ''' + @EmailAddress + N''' sudah dipakai karyawan lain.';
            THROW 50006, @msg, 1;
        END
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

IF OBJECT_ID(N'dbo.usp_DetailKaryawan_GetList', N'P') IS NOT NULL
    DROP PROCEDURE dbo.usp_DetailKaryawan_GetList;
GO
CREATE PROCEDURE dbo.usp_DetailKaryawan_GetList
    @KaryawanID varchar(10)  = NULL,
    @Search     varchar(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        DECLARE @Pattern varchar(110) = '%' + NULLIF(LTRIM(RTRIM(@Search)), '') + '%';

        SELECT dk.KaryawanID,
               dk.FirstName,
               dk.MiddleName,
               dk.LastName,
               dk.EmailAddress,
               dk.Phone,
               dk.BirthDate,
               RTRIM(dk.BirthPlace) AS BirthPlace,
               dk.MaritalStatus,
               ms.MaritalStatusDescription,
               dk.Gender,
               g.GenderTypeDescription,
               RTRIM(dk.Other)      AS Other,
               RTRIM(dk.HP)         AS HP,
               dk.ModifiedDate
        FROM dbo.DetailKaryawan AS dk
        LEFT JOIN dbo.TblMaritalStatus AS ms ON ms.MaritalStatusID = dk.MaritalStatus
        LEFT JOIN dbo.TblGenderType    AS g  ON g.GenderTypeID     = dk.Gender
        WHERE (@KaryawanID IS NULL OR dk.KaryawanID = @KaryawanID)
          AND (@Pattern IS NULL
               OR dk.KaryawanID LIKE @Pattern
               OR dk.FirstName LIKE @Pattern
               OR dk.MiddleName LIKE @Pattern
               OR dk.LastName LIKE @Pattern
               OR dk.EmailAddress LIKE @Pattern)
        ORDER BY dk.KaryawanID
        OPTION (RECOMPILE);
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

IF OBJECT_ID(N'dbo.usp_DetailKaryawan_Insert', N'P') IS NOT NULL
    DROP PROCEDURE dbo.usp_DetailKaryawan_Insert;
GO
CREATE PROCEDURE dbo.usp_DetailKaryawan_Insert
    @KaryawanID    varchar(10),
    @FirstName     varchar(50),
    @MiddleName    varchar(50)   = NULL,
    @LastName      varchar(50)   = NULL,
    @EmailAddress  varchar(50)   = NULL,
    @Phone         varchar(50)   = NULL,
    @BirthDate     datetime      = NULL,
    @BirthPlace    nvarchar(200) = NULL,
    @MaritalStatus varchar(10),
    @Gender        varchar(10),
    @Other         nvarchar(60)  = NULL,
    @HP            nvarchar(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @msg nvarchar(2048);
    BEGIN TRY
        SET @KaryawanID    = NULLIF(LTRIM(RTRIM(@KaryawanID)), '');
        SET @FirstName     = NULLIF(LTRIM(RTRIM(@FirstName)), '');
        SET @MiddleName    = NULLIF(LTRIM(RTRIM(@MiddleName)), '');
        SET @LastName      = NULLIF(LTRIM(RTRIM(@LastName)), '');
        SET @EmailAddress  = NULLIF(LTRIM(RTRIM(@EmailAddress)), '');
        SET @Phone         = NULLIF(LTRIM(RTRIM(@Phone)), '');
        SET @BirthPlace    = NULLIF(LTRIM(RTRIM(@BirthPlace)), N'');
        SET @MaritalStatus = NULLIF(LTRIM(RTRIM(@MaritalStatus)), '');
        SET @Gender        = NULLIF(LTRIM(RTRIM(@Gender)), '');
        SET @Other         = NULLIF(LTRIM(RTRIM(@Other)), N'');
        SET @HP            = NULLIF(LTRIM(RTRIM(@HP)), N'');

        IF @KaryawanID IS NULL
            THROW 50007, N'ID karyawan wajib diisi.', 1;

        IF NOT EXISTS (SELECT 1 FROM dbo.Karyawan WHERE KaryawanID = @KaryawanID)
        BEGIN
            SET @msg = N'Karyawan ''' + @KaryawanID + N''' tidak ditemukan.';
            THROW 50005, @msg, 1;
        END

        IF EXISTS (SELECT 1 FROM dbo.DetailKaryawan WHERE KaryawanID = @KaryawanID)
        BEGIN
            SET @msg = N'Detail untuk karyawan ''' + @KaryawanID + N''' sudah ada.';
            THROW 50003, @msg, 1;
        END

        EXEC dbo.usp_DetailKaryawan_ValidateData
             @KaryawanID = @KaryawanID, @FirstName = @FirstName,
             @EmailAddress = @EmailAddress, @BirthDate = @BirthDate,
             @MaritalStatus = @MaritalStatus, @Gender = @Gender;

        INSERT INTO dbo.DetailKaryawan
            (KaryawanID, FirstName, MiddleName, LastName, EmailAddress, Phone,
             BirthDate, BirthPlace, MaritalStatus, Gender, Other, HP)
        VALUES
            (@KaryawanID, @FirstName, @MiddleName, @LastName, @EmailAddress, @Phone,
             @BirthDate, @BirthPlace, @MaritalStatus, @Gender, @Other, @HP);

        EXEC dbo.usp_DetailKaryawan_GetList @KaryawanID = @KaryawanID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

IF OBJECT_ID(N'dbo.usp_DetailKaryawan_Update', N'P') IS NOT NULL
    DROP PROCEDURE dbo.usp_DetailKaryawan_Update;
GO
CREATE PROCEDURE dbo.usp_DetailKaryawan_Update
    @KaryawanID    varchar(10),
    @FirstName     varchar(50),
    @MiddleName    varchar(50)   = NULL,
    @LastName      varchar(50)   = NULL,
    @EmailAddress  varchar(50)   = NULL,
    @Phone         varchar(50)   = NULL,
    @BirthDate     datetime      = NULL,
    @BirthPlace    nvarchar(200) = NULL,
    @MaritalStatus varchar(10),
    @Gender        varchar(10),
    @Other         nvarchar(60)  = NULL,
    @HP            nvarchar(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @msg nvarchar(2048);
    BEGIN TRY
        SET @KaryawanID    = NULLIF(LTRIM(RTRIM(@KaryawanID)), '');
        SET @FirstName     = NULLIF(LTRIM(RTRIM(@FirstName)), '');
        SET @MiddleName    = NULLIF(LTRIM(RTRIM(@MiddleName)), '');
        SET @LastName      = NULLIF(LTRIM(RTRIM(@LastName)), '');
        SET @EmailAddress  = NULLIF(LTRIM(RTRIM(@EmailAddress)), '');
        SET @Phone         = NULLIF(LTRIM(RTRIM(@Phone)), '');
        SET @BirthPlace    = NULLIF(LTRIM(RTRIM(@BirthPlace)), N'');
        SET @MaritalStatus = NULLIF(LTRIM(RTRIM(@MaritalStatus)), '');
        SET @Gender        = NULLIF(LTRIM(RTRIM(@Gender)), '');
        SET @Other         = NULLIF(LTRIM(RTRIM(@Other)), N'');
        SET @HP            = NULLIF(LTRIM(RTRIM(@HP)), N'');

        IF @KaryawanID IS NULL
            THROW 50007, N'ID karyawan wajib diisi.', 1;

        IF NOT EXISTS (SELECT 1 FROM dbo.DetailKaryawan WHERE KaryawanID = @KaryawanID)
        BEGIN
            SET @msg = N'Detail untuk karyawan ''' + @KaryawanID + N''' tidak ditemukan.';
            THROW 50004, @msg, 1;
        END

        EXEC dbo.usp_DetailKaryawan_ValidateData
             @KaryawanID = @KaryawanID, @FirstName = @FirstName,
             @EmailAddress = @EmailAddress, @BirthDate = @BirthDate,
             @MaritalStatus = @MaritalStatus, @Gender = @Gender;

        UPDATE dbo.DetailKaryawan
        SET FirstName     = @FirstName,
            MiddleName    = @MiddleName,
            LastName      = @LastName,
            EmailAddress  = @EmailAddress,
            Phone         = @Phone,
            BirthDate     = @BirthDate,
            BirthPlace    = @BirthPlace,
            MaritalStatus = @MaritalStatus,
            Gender        = @Gender,
            Other         = @Other,
            HP            = @HP,
            ModifiedDate  = GETDATE()
        WHERE KaryawanID = @KaryawanID;

        EXEC dbo.usp_DetailKaryawan_GetList @KaryawanID = @KaryawanID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

/* Tidak ada tabel lain yang mereferensikan DetailKaryawan,
   sehingga penghapusan hanya ditolak jika data tidak ditemukan. */
IF OBJECT_ID(N'dbo.usp_DetailKaryawan_Delete', N'P') IS NOT NULL
    DROP PROCEDURE dbo.usp_DetailKaryawan_Delete;
GO
CREATE PROCEDURE dbo.usp_DetailKaryawan_Delete
    @KaryawanID varchar(10)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @msg nvarchar(2048);
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.DetailKaryawan WHERE KaryawanID = @KaryawanID)
        BEGIN
            SET @msg = N'Detail untuk karyawan ''' + ISNULL(@KaryawanID, '') + N''' tidak ditemukan.';
            THROW 50004, @msg, 1;
        END

        DELETE FROM dbo.DetailKaryawan WHERE KaryawanID = @KaryawanID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO


/* #####################################################################
   10. Anggota
   ##################################################################### */

/* GetList menyembunyikan anggota yang sudah di-void (soft delete),
   kecuali @IncludeVoid = 1. */
IF OBJECT_ID(N'dbo.usp_Anggota_GetList', N'P') IS NOT NULL
    DROP PROCEDURE dbo.usp_Anggota_GetList;
GO
CREATE PROCEDURE dbo.usp_Anggota_GetList
    @AnggotaID   varchar(20)  = NULL,
    @Search      varchar(100) = NULL,
    @IncludeVoid bit          = 0
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        DECLARE @Pattern varchar(110) = '%' + NULLIF(LTRIM(RTRIM(@Search)), '') + '%';

        SELECT a.AnggotaID,
               a.BranchID,
               b.BranchFullName              AS NamaCabang,
               a.KaryawanID,
               ISNULL(
                   LTRIM(RTRIM(
                       dk.FirstName
                       + ISNULL(' ' + NULLIF(LTRIM(RTRIM(dk.MiddleName)), ''), '')
                       + ISNULL(' ' + NULLIF(LTRIM(RTRIM(dk.LastName)), ''), '')
                   )),
                   '-'
               )                             AS NamaLengkap,
               RTRIM(a.Plafond)              AS Plafond,
               RTRIM(pl.PlafondDescription)  AS PlafondDescription,
               pl.Amount,
               a.isValid,
               a.void,
               a.ModifiedDate
        FROM dbo.Anggota AS a
        INNER JOIN dbo.Branch     AS b  ON b.BranchID   = a.BranchID
        INNER JOIN dbo.TblPlafond AS pl ON pl.PlafondID = a.Plafond
        LEFT  JOIN dbo.DetailKaryawan AS dk ON dk.KaryawanID = a.KaryawanID
        WHERE (@AnggotaID IS NULL OR a.AnggotaID = @AnggotaID)
          AND (ISNULL(@IncludeVoid, 0) = 1 OR a.void = 0)
          AND (@Pattern IS NULL
               OR a.AnggotaID LIKE @Pattern
               OR a.KaryawanID LIKE @Pattern
               OR dk.FirstName LIKE @Pattern
               OR dk.LastName LIKE @Pattern
               OR b.BranchFullName LIKE @Pattern)
        ORDER BY a.AnggotaID
        OPTION (RECOMPILE);
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

IF OBJECT_ID(N'dbo.usp_Anggota_Insert', N'P') IS NOT NULL
    DROP PROCEDURE dbo.usp_Anggota_Insert;
GO
CREATE PROCEDURE dbo.usp_Anggota_Insert
    @AnggotaID  varchar(20),
    @BranchID   varchar(10),
    @KaryawanID varchar(10),
    @Plafond    nvarchar(16),
    @isValid    bit = 0
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @msg nvarchar(2048);
    BEGIN TRY
        SET @AnggotaID  = NULLIF(LTRIM(RTRIM(@AnggotaID)), '');
        SET @BranchID   = NULLIF(LTRIM(RTRIM(@BranchID)), '');
        SET @KaryawanID = NULLIF(LTRIM(RTRIM(@KaryawanID)), '');
        SET @Plafond    = NULLIF(LTRIM(RTRIM(@Plafond)), N'');

        IF @AnggotaID IS NULL
            THROW 50007, N'ID anggota wajib diisi.', 1;
        IF @BranchID IS NULL
            THROW 50007, N'Cabang wajib dipilih.', 1;
        IF @KaryawanID IS NULL
            THROW 50007, N'Karyawan wajib dipilih.', 1;
        IF @Plafond IS NULL
            THROW 50007, N'Plafond wajib dipilih.', 1;

        IF EXISTS (SELECT 1 FROM dbo.Anggota WHERE AnggotaID = @AnggotaID)
        BEGIN
            SET @msg = N'Anggota dengan ID ''' + @AnggotaID + N''' sudah ada.';
            THROW 50003, @msg, 1;
        END

        IF NOT EXISTS (SELECT 1 FROM dbo.Branch WHERE BranchID = @BranchID)
        BEGIN
            SET @msg = N'Cabang ''' + @BranchID + N''' tidak ditemukan.';
            THROW 50005, @msg, 1;
        END
        IF NOT EXISTS (SELECT 1 FROM dbo.Karyawan WHERE KaryawanID = @KaryawanID)
        BEGIN
            SET @msg = N'Karyawan ''' + @KaryawanID + N''' tidak ditemukan.';
            THROW 50005, @msg, 1;
        END
        IF NOT EXISTS (SELECT 1 FROM dbo.TblPlafond WHERE PlafondID = @Plafond)
        BEGIN
            SET @msg = N'Plafond ''' + @Plafond + N''' tidak ditemukan.';
            THROW 50005, @msg, 1;
        END

        INSERT INTO dbo.Anggota (AnggotaID, BranchID, KaryawanID, Plafond, isValid)
        VALUES (@AnggotaID, @BranchID, @KaryawanID, @Plafond, ISNULL(@isValid, 0));

        EXEC dbo.usp_Anggota_GetList @AnggotaID = @AnggotaID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

/* Anggota yang sudah di-void dianggap terhapus: tidak bisa diubah. */
IF OBJECT_ID(N'dbo.usp_Anggota_Update', N'P') IS NOT NULL
    DROP PROCEDURE dbo.usp_Anggota_Update;
GO
CREATE PROCEDURE dbo.usp_Anggota_Update
    @AnggotaID  varchar(20),
    @BranchID   varchar(10),
    @KaryawanID varchar(10),
    @Plafond    nvarchar(16),
    @isValid    bit
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @msg nvarchar(2048);
    BEGIN TRY
        SET @AnggotaID  = NULLIF(LTRIM(RTRIM(@AnggotaID)), '');
        SET @BranchID   = NULLIF(LTRIM(RTRIM(@BranchID)), '');
        SET @KaryawanID = NULLIF(LTRIM(RTRIM(@KaryawanID)), '');
        SET @Plafond    = NULLIF(LTRIM(RTRIM(@Plafond)), N'');

        IF @AnggotaID IS NULL
            THROW 50007, N'ID anggota wajib diisi.', 1;
        IF @BranchID IS NULL
            THROW 50007, N'Cabang wajib dipilih.', 1;
        IF @KaryawanID IS NULL
            THROW 50007, N'Karyawan wajib dipilih.', 1;
        IF @Plafond IS NULL
            THROW 50007, N'Plafond wajib dipilih.', 1;
        IF @isValid IS NULL
            THROW 50007, N'Status valid anggota wajib diisi.', 1;

        IF NOT EXISTS (SELECT 1 FROM dbo.Anggota WHERE AnggotaID = @AnggotaID AND void = 0)
        BEGIN
            SET @msg = N'Anggota dengan ID ''' + @AnggotaID + N''' tidak ditemukan.';
            THROW 50004, @msg, 1;
        END

        IF NOT EXISTS (SELECT 1 FROM dbo.Branch WHERE BranchID = @BranchID)
        BEGIN
            SET @msg = N'Cabang ''' + @BranchID + N''' tidak ditemukan.';
            THROW 50005, @msg, 1;
        END
        IF NOT EXISTS (SELECT 1 FROM dbo.Karyawan WHERE KaryawanID = @KaryawanID)
        BEGIN
            SET @msg = N'Karyawan ''' + @KaryawanID + N''' tidak ditemukan.';
            THROW 50005, @msg, 1;
        END
        IF NOT EXISTS (SELECT 1 FROM dbo.TblPlafond WHERE PlafondID = @Plafond)
        BEGIN
            SET @msg = N'Plafond ''' + @Plafond + N''' tidak ditemukan.';
            THROW 50005, @msg, 1;
        END

        UPDATE dbo.Anggota
        SET BranchID     = @BranchID,
            KaryawanID   = @KaryawanID,
            Plafond      = @Plafond,
            isValid      = @isValid,
            ModifiedDate = GETDATE()
        WHERE AnggotaID = @AnggotaID;

        EXEC dbo.usp_Anggota_GetList @AnggotaID = @AnggotaID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

/* ---------------------------------------------------------------------
   usp_Anggota_Delete
   Soft delete: baris tidak dihapus, hanya void = 1 dan ModifiedDate
   diperbarui. Riwayat keanggotaan tetap tersimpan.
   --------------------------------------------------------------------- */
IF OBJECT_ID(N'dbo.usp_Anggota_Delete', N'P') IS NOT NULL
    DROP PROCEDURE dbo.usp_Anggota_Delete;
GO
CREATE PROCEDURE dbo.usp_Anggota_Delete
    @AnggotaID varchar(20)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @msg nvarchar(2048);
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.Anggota WHERE AnggotaID = @AnggotaID AND void = 0)
        BEGIN
            SET @msg = N'Anggota dengan ID ''' + ISNULL(@AnggotaID, '') + N''' tidak ditemukan atau sudah dihapus.';
            THROW 50004, @msg, 1;
        END

        UPDATE dbo.Anggota
        SET void         = 1,
            ModifiedDate = GETDATE()
        WHERE AnggotaID = @AnggotaID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO


/* #####################################################################
   Prosedur khusus Karyawan
   ##################################################################### */

/* ---------------------------------------------------------------------
   usp_Karyawan_Save
   Insert atau update Karyawan + DetailKaryawan dalam SATU transaksi.
   @IsNew = 1 -> tambah (ditolak jika ID sudah ada)
   @IsNew = 0 -> ubah   (ditolak jika ID tidak ada); detail yang belum
                 ada (misalnya data dummy) dibuat sekaligus.
   SET XACT_ABORT ON: error apa pun di dalam transaksi membatalkan
   seluruh transaksi; CATCH tetap melakukan ROLLBACK secara eksplisit.
   --------------------------------------------------------------------- */
IF OBJECT_ID(N'dbo.usp_Karyawan_Save', N'P') IS NOT NULL
    DROP PROCEDURE dbo.usp_Karyawan_Save;
GO
CREATE PROCEDURE dbo.usp_Karyawan_Save
    @IsNew         bit,
    @KaryawanID    varchar(10),
    @BranchID      varchar(10),
    @Isactive      bit           = 1,
    @Dept_ID       nvarchar(16),
    @OfficeID      nvarchar(8),
    @PositionID    nvarchar(16),
    @FirstName     varchar(50),
    @MiddleName    varchar(50)   = NULL,
    @LastName      varchar(50)   = NULL,
    @EmailAddress  varchar(50)   = NULL,
    @Phone         varchar(50)   = NULL,
    @BirthDate     datetime      = NULL,
    @BirthPlace    nvarchar(200) = NULL,
    @MaritalStatus varchar(10),
    @Gender        varchar(10),
    @Other         nvarchar(60)  = NULL,
    @HP            nvarchar(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @msg nvarchar(2048);
    BEGIN TRY
        SET @KaryawanID    = NULLIF(LTRIM(RTRIM(@KaryawanID)), '');
        SET @BranchID      = NULLIF(LTRIM(RTRIM(@BranchID)), '');
        SET @Dept_ID       = NULLIF(LTRIM(RTRIM(@Dept_ID)), N'');
        SET @OfficeID      = NULLIF(LTRIM(RTRIM(@OfficeID)), N'');
        SET @PositionID    = NULLIF(LTRIM(RTRIM(@PositionID)), N'');
        SET @FirstName     = NULLIF(LTRIM(RTRIM(@FirstName)), '');
        SET @MiddleName    = NULLIF(LTRIM(RTRIM(@MiddleName)), '');
        SET @LastName      = NULLIF(LTRIM(RTRIM(@LastName)), '');
        SET @EmailAddress  = NULLIF(LTRIM(RTRIM(@EmailAddress)), '');
        SET @Phone         = NULLIF(LTRIM(RTRIM(@Phone)), '');
        SET @BirthPlace    = NULLIF(LTRIM(RTRIM(@BirthPlace)), N'');
        SET @MaritalStatus = NULLIF(LTRIM(RTRIM(@MaritalStatus)), '');
        SET @Gender        = NULLIF(LTRIM(RTRIM(@Gender)), '');
        SET @Other         = NULLIF(LTRIM(RTRIM(@Other)), N'');
        SET @HP            = NULLIF(LTRIM(RTRIM(@HP)), N'');
        SET @Isactive      = ISNULL(@Isactive, 1);

        IF @IsNew IS NULL
            THROW 50007, N'Mode simpan (@IsNew) wajib diisi.', 1;
        IF @KaryawanID IS NULL
            THROW 50007, N'ID karyawan wajib diisi.', 1;

        IF @IsNew = 1 AND EXISTS (SELECT 1 FROM dbo.Karyawan WHERE KaryawanID = @KaryawanID)
        BEGIN
            SET @msg = N'Karyawan dengan ID ''' + @KaryawanID + N''' sudah ada.';
            THROW 50003, @msg, 1;
        END

        IF @IsNew = 0 AND NOT EXISTS (SELECT 1 FROM dbo.Karyawan WHERE KaryawanID = @KaryawanID)
        BEGIN
            SET @msg = N'Karyawan dengan ID ''' + @KaryawanID + N''' tidak ditemukan.';
            THROW 50004, @msg, 1;
        END

        EXEC dbo.usp_Karyawan_ValidateReferences
             @BranchID = @BranchID, @Dept_ID = @Dept_ID,
             @OfficeID = @OfficeID, @PositionID = @PositionID;

        EXEC dbo.usp_DetailKaryawan_ValidateData
             @KaryawanID = @KaryawanID, @FirstName = @FirstName,
             @EmailAddress = @EmailAddress, @BirthDate = @BirthDate,
             @MaritalStatus = @MaritalStatus, @Gender = @Gender;

        BEGIN TRANSACTION;

        IF @IsNew = 1
        BEGIN
            INSERT INTO dbo.Karyawan (KaryawanID, BranchID, Isactive, Dept_ID, OfficeID, PositionID)
            VALUES (@KaryawanID, @BranchID, @Isactive, @Dept_ID, @OfficeID, @PositionID);

            INSERT INTO dbo.DetailKaryawan
                (KaryawanID, FirstName, MiddleName, LastName, EmailAddress, Phone,
                 BirthDate, BirthPlace, MaritalStatus, Gender, Other, HP)
            VALUES
                (@KaryawanID, @FirstName, @MiddleName, @LastName, @EmailAddress, @Phone,
                 @BirthDate, @BirthPlace, @MaritalStatus, @Gender, @Other, @HP);
        END
        ELSE
        BEGIN
            UPDATE dbo.Karyawan
            SET BranchID   = @BranchID,
                Isactive   = @Isactive,
                Dept_ID    = @Dept_ID,
                OfficeID   = @OfficeID,
                PositionID = @PositionID
            WHERE KaryawanID = @KaryawanID;

            IF EXISTS (SELECT 1 FROM dbo.DetailKaryawan WHERE KaryawanID = @KaryawanID)
                UPDATE dbo.DetailKaryawan
                SET FirstName     = @FirstName,
                    MiddleName    = @MiddleName,
                    LastName      = @LastName,
                    EmailAddress  = @EmailAddress,
                    Phone         = @Phone,
                    BirthDate     = @BirthDate,
                    BirthPlace    = @BirthPlace,
                    MaritalStatus = @MaritalStatus,
                    Gender        = @Gender,
                    Other         = @Other,
                    HP            = @HP,
                    ModifiedDate  = GETDATE()
                WHERE KaryawanID = @KaryawanID;
            ELSE
                INSERT INTO dbo.DetailKaryawan
                    (KaryawanID, FirstName, MiddleName, LastName, EmailAddress, Phone,
                     BirthDate, BirthPlace, MaritalStatus, Gender, Other, HP)
                VALUES
                    (@KaryawanID, @FirstName, @MiddleName, @LastName, @EmailAddress, @Phone,
                     @BirthDate, @BirthPlace, @MaritalStatus, @Gender, @Other, @HP);
        END

        COMMIT TRANSACTION;

        EXEC dbo.usp_Karyawan_GetList @KaryawanID = @KaryawanID;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

/* ---------------------------------------------------------------------
   usp_Karyawan_GetPaged
   Daftar karyawan dengan filter dan pagination:
   1. hasil filter disimpan ke temp table #Filtered;
   2. @TotalRows dihitung dari #Filtered;
   3. halaman diambil dengan OFFSET ... FETCH.
   @IsActive NULL = semua status. @PageSize dibatasi 1..100.
   --------------------------------------------------------------------- */
IF OBJECT_ID(N'dbo.usp_Karyawan_GetPaged', N'P') IS NOT NULL
    DROP PROCEDURE dbo.usp_Karyawan_GetPaged;
GO
CREATE PROCEDURE dbo.usp_Karyawan_GetPaged
    @Search    varchar(100) = NULL,
    @BranchID  varchar(10)  = NULL,
    @IsActive  bit          = NULL,
    @PageNo    int          = 1,
    @PageSize  int          = 10,
    @TotalRows int          = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        SET @PageNo   = ISNULL(@PageNo, 1);
        SET @PageSize = ISNULL(@PageSize, 10);
        SET @BranchID = NULLIF(LTRIM(RTRIM(@BranchID)), '');

        IF @PageNo < 1
            THROW 50007, N'Nomor halaman minimal 1.', 1;
        IF @PageSize < 1 OR @PageSize > 100
            THROW 50007, N'Jumlah data per halaman harus antara 1 dan 100.', 1;

        DECLARE @Pattern varchar(110) = '%' + NULLIF(LTRIM(RTRIM(@Search)), '') + '%';

        IF OBJECT_ID(N'tempdb..#Filtered') IS NOT NULL DROP TABLE #Filtered;

        SELECT v.KaryawanID,
               v.NamaLengkap,
               v.EmailAddress,
               v.HP,
               v.BranchID,
               v.NamaCabang,
               v.Dept_ID,
               v.NamaDepartemen,
               v.OfficeID,
               v.NamaKantor,
               v.PositionID,
               v.NamaPosisi,
               v.Isactive,
               v.StatusKaryawan
        INTO #Filtered
        FROM dbo.vw_KaryawanLengkap AS v
        WHERE (@BranchID IS NULL OR v.BranchID = @BranchID)
          AND (@IsActive IS NULL OR v.Isactive = @IsActive)
          AND (@Pattern IS NULL
               OR v.KaryawanID LIKE @Pattern
               OR v.NamaLengkap LIKE @Pattern
               OR v.EmailAddress LIKE @Pattern)
        OPTION (RECOMPILE);

        SET @TotalRows = (SELECT COUNT(*) FROM #Filtered);

        SELECT KaryawanID, NamaLengkap, EmailAddress, HP,
               BranchID, NamaCabang, Dept_ID, NamaDepartemen,
               OfficeID, NamaKantor, PositionID, NamaPosisi,
               Isactive, StatusKaryawan
        FROM #Filtered
        ORDER BY KaryawanID
        OFFSET (@PageNo - 1) * @PageSize ROWS
        FETCH NEXT @PageSize ROWS ONLY;

        DROP TABLE #Filtered;
    END TRY
    BEGIN CATCH
        IF OBJECT_ID(N'tempdb..#Filtered') IS NOT NULL DROP TABLE #Filtered;
        THROW;
    END CATCH
END
GO


/* #####################################################################
   Laporan
   ##################################################################### */

/* ---------------------------------------------------------------------
   usp_Laporan_PlafondPerCabang
   Total plafond per cabang dan per posisi, dihitung bertahap:
   #Step1 = anggota aktif (isValid = 1, void = 0) + posisi karyawan
            + Amount plafond, satu baris per anggota;
   #Step2 = agregasi #Step1 per cabang dan posisi;
   hasil akhir = #Step2 + nama cabang/posisi + subtotal per cabang.
   @BranchID opsional untuk menyaring satu cabang.
   --------------------------------------------------------------------- */
IF OBJECT_ID(N'dbo.usp_Laporan_PlafondPerCabang', N'P') IS NOT NULL
    DROP PROCEDURE dbo.usp_Laporan_PlafondPerCabang;
GO
CREATE PROCEDURE dbo.usp_Laporan_PlafondPerCabang
    @BranchID varchar(10) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        SET @BranchID = NULLIF(LTRIM(RTRIM(@BranchID)), '');

        IF OBJECT_ID(N'tempdb..#Step1') IS NOT NULL DROP TABLE #Step1;
        IF OBJECT_ID(N'tempdb..#Step2') IS NOT NULL DROP TABLE #Step2;

        -- Step 1: data dasar per anggota aktif
        SELECT a.AnggotaID,
               a.BranchID,
               k.PositionID,
               pl.Amount
        INTO #Step1
        FROM dbo.Anggota AS a
        INNER JOIN dbo.Karyawan   AS k  ON k.KaryawanID = a.KaryawanID
        INNER JOIN dbo.TblPlafond AS pl ON pl.PlafondID = a.Plafond
        WHERE a.isValid = 1
          AND a.void    = 0
          AND (@BranchID IS NULL OR a.BranchID = @BranchID);

        -- Step 2: total per cabang dan posisi
        SELECT s.BranchID,
               s.PositionID,
               COUNT(*)      AS JumlahAnggota,
               SUM(s.Amount) AS TotalPlafond
        INTO #Step2
        FROM #Step1 AS s
        GROUP BY s.BranchID, s.PositionID;

        -- Hasil akhir: nama referensi + subtotal per cabang
        SELECT s.BranchID,
               b.BranchFullName              AS NamaCabang,
               RTRIM(s.PositionID)           AS PositionID,
               RTRIM(p.PositionDescription)  AS NamaPosisi,
               s.JumlahAnggota,
               s.TotalPlafond,
               SUM(s.TotalPlafond) OVER (PARTITION BY s.BranchID) AS TotalPlafondCabang
        FROM #Step2 AS s
        INNER JOIN dbo.Branch      AS b ON b.BranchID   = s.BranchID
        INNER JOIN dbo.TblPosition AS p ON p.PositionID = s.PositionID
        ORDER BY s.BranchID, s.TotalPlafond DESC, s.PositionID;

        DROP TABLE #Step1;
        DROP TABLE #Step2;
    END TRY
    BEGIN CATCH
        IF OBJECT_ID(N'tempdb..#Step1') IS NOT NULL DROP TABLE #Step1;
        IF OBJECT_ID(N'tempdb..#Step2') IS NOT NULL DROP TABLE #Step2;
        THROW;
    END CATCH
END
GO

PRINT 'DB_TestDeveloper: stored procedure siap.';
GO