/* 05 - JOIN giữa Classes, Students, Subjects và StudentSubjects. */
USE [StudentManagement];
GO

-- INNER JOIN: chỉ các sinh viên có lớp hợp lệ.
SELECT s.MaSinhVien, s.HoTen, s.Tuoi, c.MaLop, c.TenLop
FROM dbo.Students AS s
INNER JOIN dbo.Classes AS c ON c.Id = s.ClassId
ORDER BY c.MaLop, s.MaSinhVien;

-- LEFT JOIN: tất cả lớp, kể cả lớp chưa có sinh viên.
SELECT c.MaLop, c.TenLop, s.MaSinhVien, s.HoTen
FROM dbo.Classes AS c
LEFT JOIN dbo.Students AS s ON s.ClassId = c.Id
ORDER BY c.MaLop, s.MaSinhVien;

-- Lớp chưa có sinh viên: phía bảng Students là NULL.
SELECT c.MaLop, c.TenLop
FROM dbo.Classes AS c
LEFT JOIN dbo.Students AS s ON s.ClassId = c.Id
WHERE s.Id IS NULL;

-- RIGHT JOIN mở rộng: viết ngược bảng để thấy mọi môn học.
SELECT su.MaMonHoc, su.TenMonHoc, s.MaSinhVien, s.HoTen
FROM dbo.StudentSubjects AS ss
RIGHT JOIN dbo.Subjects AS su ON su.Id = ss.SubjectId
LEFT JOIN dbo.Students AS s ON s.Id = ss.StudentId
ORDER BY su.MaMonHoc, s.MaSinhVien;

-- FULL OUTER JOIN mở rộng: giữ mọi lớp và mọi môn theo biểu diễn độc lập.
SELECT c.MaLop, c.TenLop, su.MaMonHoc, su.TenMonHoc
FROM dbo.Classes AS c
FULL OUTER JOIN dbo.Subjects AS su ON 1 = 0;

-- Sinh viên và các môn đã đăng ký.
SELECT s.MaSinhVien, s.HoTen, su.MaMonHoc, su.TenMonHoc, su.SoTinChi,
       ss.RegisteredAt
FROM dbo.Students AS s
INNER JOIN dbo.StudentSubjects AS ss ON ss.StudentId = s.Id
INNER JOIN dbo.Subjects AS su ON su.Id = ss.SubjectId
ORDER BY s.MaSinhVien, su.MaMonHoc;

-- Sinh viên chưa đăng ký môn nào.
SELECT s.MaSinhVien, s.HoTen
FROM dbo.Students AS s
LEFT JOIN dbo.StudentSubjects AS ss ON ss.StudentId = s.Id
WHERE ss.StudentId IS NULL;

-- Môn học chưa có sinh viên đăng ký.
SELECT su.MaMonHoc, su.TenMonHoc
FROM dbo.Subjects AS su
LEFT JOIN dbo.StudentSubjects AS ss ON ss.SubjectId = su.Id
WHERE ss.SubjectId IS NULL;

-- JOIN nhiều bảng: sinh viên, lớp, đăng ký và môn học.
SELECT s.MaSinhVien, s.HoTen, c.MaLop, c.TenLop,
       su.MaMonHoc, su.TenMonHoc, su.SoTinChi
FROM dbo.Students AS s
INNER JOIN dbo.Classes AS c ON c.Id = s.ClassId
LEFT JOIN dbo.StudentSubjects AS ss ON ss.StudentId = s.Id
LEFT JOIN dbo.Subjects AS su ON su.Id = ss.SubjectId
ORDER BY c.MaLop, s.MaSinhVien, su.MaMonHoc;

/*
    INNER JOIN loại dòng không có bản ghi ghép.
    LEFT JOIN giữ toàn bộ bảng bên trái; cột bên phải là NULL khi không có dòng ghép.
    RIGHT/FULL OUTER JOIN hữu ích để học và đối soát, nhưng trong code nghiệp vụ
    thường có thể viết lại bằng LEFT JOIN để dễ đọc hơn.
*/

