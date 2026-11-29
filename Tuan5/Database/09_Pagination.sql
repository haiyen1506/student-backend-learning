/*
    09 - Search, filtering, sorting và pagination bằng SQL tĩnh.
    Offset = (Page - 1) * PageSize; dùng bigint để tránh tràn số.
*/

USE [StudentManagement];
GO

CREATE OR ALTER PROCEDURE dbo.usp_GetStudentsPaged
    @Keyword nvarchar(100) = NULL,
    @TuoiToiThieu tinyint = NULL,
    @GiamDan bit = 0,
    @Page int = 1,
    @PageSize int = 10,
    @TotalRecords int OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @TotalRecords = 0;
    SET @Keyword = NULLIF(LTRIM(RTRIM(@Keyword)), N'');

    IF @Page < 1 THROW 50010, N'Page phai lon hon hoac bang 1.', 1;
    IF @PageSize < 1 OR @PageSize > 100
        THROW 50011, N'PageSize phai tu 1 den 100.', 1;
    IF @TuoiToiThieu IS NOT NULL AND @TuoiToiThieu NOT BETWEEN 1 AND 150
        THROW 50012, N'Tuoi toi thieu phai tu 1 den 150.', 1;

    -- COUNT được thực hiện sau search/filter nhưng trước OFFSET/FETCH.
    SELECT @TotalRecords = COUNT(*)
    FROM dbo.Students AS s
    WHERE (@Keyword IS NULL
           OR s.MaSinhVien LIKE N'%' + @Keyword + N'%'
           OR s.HoTen LIKE N'%' + @Keyword + N'%')
      AND (@TuoiToiThieu IS NULL OR s.Tuoi >= @TuoiToiThieu);

    DECLARE @Offset bigint =
        (CONVERT(bigint, @Page) - CONVERT(bigint, 1))
        * CONVERT(bigint, @PageSize);

    SELECT
        s.Id, s.MaSinhVien, s.HoTen, s.Tuoi,
        c.Id AS ClassId, c.MaLop, c.TenLop,
        s.CreatedAt, s.UpdatedAt
    FROM dbo.Students AS s
    INNER JOIN dbo.Classes AS c ON c.Id = s.ClassId
    WHERE (@Keyword IS NULL
           OR s.MaSinhVien LIKE N'%' + @Keyword + N'%'
           OR s.HoTen LIKE N'%' + @Keyword + N'%')
      AND (@TuoiToiThieu IS NULL OR s.Tuoi >= @TuoiToiThieu)
    ORDER BY
        CASE WHEN @GiamDan = 0 THEN s.Tuoi END ASC,
        CASE WHEN @GiamDan = 1 THEN s.Tuoi END DESC,
        s.MaSinhVien ASC
    OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;
END;
GO

/* Ví dụ kiểm thử thủ công:
   DECLARE @Total int;
   EXEC dbo.usp_GetStudentsPaged NULL, NULL, 0, 1, 10, @Total OUTPUT;
   SELECT @Total AS TotalRecords;

   EXEC dbo.usp_GetStudentsPaged N'Nguyễn', NULL, 0, 1, 5, @Total OUTPUT;
   EXEC dbo.usp_GetStudentsPaged N'SV00', 21, 1, 2, 5, @Total OUTPUT;
*/

