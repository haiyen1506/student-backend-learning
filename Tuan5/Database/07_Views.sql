/* 07 - Các View phục vụ đọc dữ liệu. */
USE [StudentManagement];
GO

CREATE OR ALTER VIEW dbo.vw_StudentDetails
AS
SELECT
    s.Id,
    s.MaSinhVien,
    s.HoTen,
    s.Tuoi,
    c.Id AS ClassId,
    c.MaLop,
    c.TenLop,
    s.CreatedAt,
    s.UpdatedAt
FROM dbo.Students AS s
INNER JOIN dbo.Classes AS c ON c.Id = s.ClassId;
GO

CREATE OR ALTER VIEW dbo.vw_ClassStudentStatistics
AS
SELECT
    c.Id AS ClassId,
    c.MaLop,
    c.TenLop,
    COUNT(s.Id) AS StudentCount,
    AVG(CAST(s.Tuoi AS decimal(5, 2))) AS AverageAge,
    MIN(s.Tuoi) AS YoungestAge,
    MAX(s.Tuoi) AS OldestAge
FROM dbo.Classes AS c
LEFT JOIN dbo.Students AS s ON s.ClassId = c.Id
GROUP BY c.Id, c.MaLop, c.TenLop;
GO

CREATE OR ALTER VIEW dbo.vw_StudentSubjectDetails
AS
SELECT
    s.Id AS StudentId,
    s.MaSinhVien,
    s.HoTen,
    su.Id AS SubjectId,
    su.MaMonHoc,
    su.TenMonHoc,
    su.SoTinChi,
    ss.RegisteredAt
FROM dbo.StudentSubjects AS ss
INNER JOIN dbo.Students AS s ON s.Id = ss.StudentId
INNER JOIN dbo.Subjects AS su ON su.Id = ss.SubjectId;
GO

-- Kiểm thử đọc View.
SELECT Id, MaSinhVien, HoTen, MaLop, TenLop FROM dbo.vw_StudentDetails;
SELECT ClassId, MaLop, StudentCount, AverageAge FROM dbo.vw_ClassStudentStatistics;
SELECT MaSinhVien, HoTen, MaMonHoc, TenMonHoc, SoTinChi
FROM dbo.vw_StudentSubjectDetails;
GO

