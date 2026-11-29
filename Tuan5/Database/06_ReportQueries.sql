/* 06 - GROUP BY, aggregate functions và báo cáo. */
USE [StudentManagement];
GO

SELECT COUNT(*) AS TotalStudents FROM dbo.Students;
SELECT COUNT(*) AS TotalClasses FROM dbo.Classes;
SELECT COUNT(*) AS TotalSubjects FROM dbo.Subjects;

-- COUNT(s.Id), không phải COUNT(*), để lớp rỗng có số lượng 0.
SELECT c.MaLop, c.TenLop, COUNT(s.Id) AS StudentCount
FROM dbo.Classes AS c
LEFT JOIN dbo.Students AS s ON s.ClassId = c.Id
GROUP BY c.Id, c.MaLop, c.TenLop
ORDER BY c.MaLop;

-- Tuổi trung bình theo lớp; lớp rỗng có AVG NULL.
SELECT c.MaLop, c.TenLop,
       COUNT(s.Id) AS StudentCount,
       AVG(CAST(s.Tuoi AS decimal(5, 2))) AS AverageAge
FROM dbo.Classes AS c
LEFT JOIN dbo.Students AS s ON s.ClassId = c.Id
GROUP BY c.Id, c.MaLop, c.TenLop
ORDER BY c.MaLop;

SELECT MIN(Tuoi) AS YoungestAge, MAX(Tuoi) AS OldestAge
FROM dbo.Students;

-- Số môn và tổng tín chỉ của từng sinh viên, vẫn hiển thị sinh viên chưa đăng ký.
SELECT s.MaSinhVien, s.HoTen,
       COUNT(ss.SubjectId) AS SubjectCount,
       COALESCE(SUM(su.SoTinChi), 0) AS TotalCredits
FROM dbo.Students AS s
LEFT JOIN dbo.StudentSubjects AS ss ON ss.StudentId = s.Id
LEFT JOIN dbo.Subjects AS su ON su.Id = ss.SubjectId
GROUP BY s.Id, s.MaSinhVien, s.HoTen
ORDER BY s.MaSinhVien;

-- HAVING lọc sau GROUP BY: các lớp có trên ngưỡng 5 sinh viên.
DECLARE @StudentThreshold int = 5;
SELECT c.MaLop, c.TenLop, COUNT(s.Id) AS StudentCount
FROM dbo.Classes AS c
LEFT JOIN dbo.Students AS s ON s.ClassId = c.Id
GROUP BY c.Id, c.MaLop, c.TenLop
HAVING COUNT(s.Id) > @StudentThreshold;

-- Các môn có ít nhất 5 sinh viên đăng ký.
SELECT su.MaMonHoc, su.TenMonHoc, COUNT(ss.StudentId) AS RegisteredStudentCount
FROM dbo.Subjects AS su
LEFT JOIN dbo.StudentSubjects AS ss ON ss.SubjectId = su.Id
GROUP BY su.Id, su.MaMonHoc, su.TenMonHoc
HAVING COUNT(ss.StudentId) >= 5
ORDER BY RegisteredStudentCount DESC, su.MaMonHoc;

/* WHERE lọc dòng trước GROUP BY; HAVING lọc nhóm sau GROUP BY.
   SUM/AVG/MIN/MAX bỏ qua NULL; COUNT(column) đếm giá trị khác NULL. */

