/*
    08 - Stored Procedure CRUD.
    Quy ước lỗi: dùng THROW, để ASP.NET Core có thể bắt SqlException về sau.
    UNIQUE constraint vẫn là lớp bảo vệ cuối cùng khi có hai request đồng thời.
*/

USE [StudentManagement];
GO

CREATE OR ALTER PROCEDURE dbo.usp_GetStudents
    @GiamDan bit = 0
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        s.Id, s.MaSinhVien, s.HoTen, s.Tuoi,
        c.Id AS ClassId, c.MaLop, c.TenLop,
        s.CreatedAt, s.UpdatedAt
    FROM dbo.Students AS s
    INNER JOIN dbo.Classes AS c ON c.Id = s.ClassId
    ORDER BY
        CASE WHEN @GiamDan = 0 THEN s.Tuoi END ASC,
        CASE WHEN @GiamDan = 1 THEN s.Tuoi END DESC,
        s.MaSinhVien ASC;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_GetStudentByCode
    @MaSinhVien nvarchar(30)
AS
BEGIN
    SET NOCOUNT ON;
    SET @MaSinhVien = NULLIF(LTRIM(RTRIM(@MaSinhVien)), N'');

    IF @MaSinhVien IS NULL
        THROW 50001, N'Ma sinh vien khong duoc de trong.', 1;

    IF NOT EXISTS (SELECT 1 FROM dbo.Students WHERE MaSinhVien = @MaSinhVien)
        THROW 50002, N'Khong tim thay sinh vien.', 1;

    SELECT s.Id, s.MaSinhVien, s.HoTen, s.Tuoi,
           c.Id AS ClassId, c.MaLop, c.TenLop,
           s.CreatedAt, s.UpdatedAt
    FROM dbo.Students AS s
    INNER JOIN dbo.Classes AS c ON c.Id = s.ClassId
    WHERE s.MaSinhVien = @MaSinhVien;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_CreateStudent
    @MaSinhVien nvarchar(30),
    @HoTen nvarchar(150),
    @Tuoi tinyint,
    @ClassId int,
    @NewStudentId int OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET @NewStudentId = NULL;
    SET @MaSinhVien = NULLIF(LTRIM(RTRIM(@MaSinhVien)), N'');
    SET @HoTen = NULLIF(LTRIM(RTRIM(@HoTen)), N'');

    IF @MaSinhVien IS NULL THROW 50001, N'Ma sinh vien khong duoc de trong.', 1;
    IF @MaSinhVien LIKE N'%[^0-9A-Za-z-]%'
        THROW 50007, N'Ma sinh vien chi gom chu, so va dau gach ngang.', 1;
    IF @HoTen IS NULL THROW 50003, N'Ho ten khong duoc de trong.', 1;
    IF @Tuoi IS NULL OR @Tuoi NOT BETWEEN 1 AND 150
        THROW 50004, N'Tuoi phai tu 1 den 150.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.Classes WHERE Id = @ClassId)
        THROW 50005, N'Lop hoc khong ton tai.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;

        INSERT INTO dbo.Students (MaSinhVien, HoTen, Tuoi, ClassId)
        VALUES (@MaSinhVien, @HoTen, @Tuoi, @ClassId);

        SET @NewStudentId = CONVERT(int, SCOPE_IDENTITY());
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        IF ERROR_NUMBER() IN (2601, 2627)
            THROW 50006, N'Ma sinh vien da ton tai.', 1;
        THROW;
    END CATCH;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_UpdateStudent
    @MaSinhVien nvarchar(30),
    @HoTen nvarchar(150),
    @Tuoi tinyint,
    @ClassId int
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET @MaSinhVien = NULLIF(LTRIM(RTRIM(@MaSinhVien)), N'');
    SET @HoTen = NULLIF(LTRIM(RTRIM(@HoTen)), N'');

    IF @MaSinhVien IS NULL THROW 50001, N'Ma sinh vien khong duoc de trong.', 1;
    IF @HoTen IS NULL THROW 50003, N'Ho ten khong duoc de trong.', 1;
    IF @Tuoi IS NULL OR @Tuoi NOT BETWEEN 1 AND 150
        THROW 50004, N'Tuoi phai tu 1 den 150.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.Students WHERE MaSinhVien = @MaSinhVien)
        THROW 50002, N'Khong tim thay sinh vien.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.Classes WHERE Id = @ClassId)
        THROW 50005, N'Lop hoc khong ton tai.', 1;

    UPDATE dbo.Students
    SET HoTen = @HoTen,
        Tuoi = @Tuoi,
        ClassId = @ClassId,
        UpdatedAt = SYSUTCDATETIME()
    WHERE MaSinhVien = @MaSinhVien;

    IF @@ROWCOUNT = 0 THROW 50002, N'Khong tim thay sinh vien.', 1;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_DeleteStudent
    @MaSinhVien nvarchar(30)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET @MaSinhVien = NULLIF(LTRIM(RTRIM(@MaSinhVien)), N'');

    IF @MaSinhVien IS NULL THROW 50001, N'Ma sinh vien khong duoc de trong.', 1;

    DECLARE @StudentId int;
    SELECT @StudentId = Id
    FROM dbo.Students
    WHERE MaSinhVien = @MaSinhVien;

    IF @StudentId IS NULL THROW 50002, N'Khong tim thay sinh vien.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- FK không cascade; xóa liên kết trước rồi mới xóa sinh viên.
        DELETE FROM dbo.StudentSubjects WHERE StudentId = @StudentId;
        DELETE FROM dbo.Students WHERE Id = @StudentId;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO

/* Ví dụ gọi:
   EXEC dbo.usp_GetStudents @GiamDan = 0;
   EXEC dbo.usp_GetStudentByCode @MaSinhVien = N'SV001';
   DECLARE @NewId int;
   EXEC dbo.usp_CreateStudent N'TEST-SP-001', N'Sinh viên SP', 20, 1, @NewId OUTPUT;
   SELECT @NewId AS NewStudentId;
   EXEC dbo.usp_UpdateStudent N'TEST-SP-001', N'Sinh viên SP đã sửa', 21, 1;
   EXEC dbo.usp_DeleteStudent N'TEST-SP-001';
*/

