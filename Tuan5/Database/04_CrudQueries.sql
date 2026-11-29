/*
    04 - SQL CRUD và các mệnh đề lọc/sắp xếp.
    Các thao tác INSERT/UPDATE/DELETE đều nằm trong transaction ROLLBACK để
    người học có thể chạy thử mà không làm thay đổi seed data.
*/

USE [StudentManagement];
GO

-- SELECT cơ bản.
SELECT Id, MaSinhVien, HoTen, Tuoi, ClassId, CreatedAt, UpdatedAt
FROM dbo.Students;

-- Tìm chính xác theo mã sinh viên.
DECLARE @MaSinhVien nvarchar(30) = N'SV001';
SELECT Id, MaSinhVien, HoTen, Tuoi
FROM dbo.Students
WHERE MaSinhVien = @MaSinhVien;

-- Tìm theo tên và từ khóa. LIKE hỗ trợ tìm một phần chuỗi.
DECLARE @Keyword nvarchar(100) = N'Nguyễn';
SELECT Id, MaSinhVien, HoTen, Tuoi
FROM dbo.Students
WHERE HoTen LIKE N'%' + @Keyword + N'%';

-- AND, OR, NOT, IN, BETWEEN, IS NULL/IS NOT NULL.
SELECT MaSinhVien, HoTen, Tuoi
FROM dbo.Students
WHERE Tuoi >= 20 AND Tuoi <= 25;

SELECT MaSinhVien, HoTen, ClassId
FROM dbo.Students
WHERE ClassId IN
(
    SELECT Id FROM dbo.Classes WHERE MaLop IN (N'CNTT01', N'CNTT02')
)
OR NOT (Tuoi < 20);

SELECT MaSinhVien, HoTen, Tuoi
FROM dbo.Students
WHERE Tuoi BETWEEN 20 AND 22;

SELECT s.MaSinhVien, s.HoTen
FROM dbo.Students AS s
WHERE s.UpdatedAt IS NOT NULL;

-- IS NULL: hiện không trả dòng vì ClassId được thiết kế NOT NULL.
SELECT s.MaSinhVien, s.HoTen
FROM dbo.Students AS s
WHERE s.ClassId IS NULL;

-- DISTINCT, TOP, ORDER BY ASC/DESC.
SELECT DISTINCT ClassId FROM dbo.Students;
SELECT TOP (5) MaSinhVien, HoTen, Tuoi
FROM dbo.Students
ORDER BY Tuoi ASC, MaSinhVien ASC;
SELECT TOP (5) MaSinhVien, HoTen, Tuoi
FROM dbo.Students
ORDER BY Tuoi DESC, MaSinhVien ASC;

-- INSERT thử nghiệm: ROLLBACK để không lưu dữ liệu.
BEGIN TRANSACTION;
INSERT INTO dbo.Students (MaSinhVien, HoTen, Tuoi, ClassId)
SELECT N'TEST-CRUD-INSERT', N'Sinh viên thử INSERT', 20, c.Id
FROM dbo.Classes AS c
WHERE c.MaLop = N'CNTT01'
  AND NOT EXISTS
  (
      SELECT 1 FROM dbo.Students WHERE MaSinhVien = N'TEST-CRUD-INSERT'
  );
SELECT * FROM dbo.Students WHERE MaSinhVien = N'TEST-CRUD-INSERT';
ROLLBACK TRANSACTION;

-- UPDATE thử nghiệm có điều kiện bằng mã duy nhất.
BEGIN TRANSACTION;
UPDATE dbo.Students
SET HoTen = N'Tên sau cập nhật thử nghiệm', UpdatedAt = SYSUTCDATETIME()
WHERE MaSinhVien = N'SV001';
SELECT MaSinhVien, HoTen, UpdatedAt
FROM dbo.Students
WHERE MaSinhVien = N'SV001';
ROLLBACK TRANSACTION;

-- DELETE thử nghiệm có điều kiện bằng mã duy nhất.
BEGIN TRANSACTION;
DELETE FROM dbo.StudentSubjects
WHERE StudentId = (SELECT Id FROM dbo.Students WHERE MaSinhVien = N'SV001');
DELETE FROM dbo.Students
WHERE MaSinhVien = N'SV001';
SELECT * FROM dbo.Students WHERE MaSinhVien = N'SV001';
ROLLBACK TRANSACTION;

-- INSERT lớp/môn học riêng, sau đó rollback.
BEGIN TRANSACTION;
INSERT INTO dbo.Classes (MaLop, TenLop)
VALUES (N'TEST-CLASS', N'Lớp thử nghiệm');
INSERT INTO dbo.Subjects (MaMonHoc, TenMonHoc, SoTinChi)
VALUES (N'TEST-SUBJECT', N'Môn thử nghiệm', 2);
SELECT MaLop, TenLop FROM dbo.Classes WHERE MaLop = N'TEST-CLASS';
SELECT MaMonHoc, TenMonHoc FROM dbo.Subjects WHERE MaMonHoc = N'TEST-SUBJECT';
ROLLBACK TRANSACTION;

/*
    Liên hệ LINQ tuần 4:
    - Where -> WHERE (nhưng SQL chạy ở Database, LINQ-to-Objects chạy trên List).
    - Select -> SELECT (SQL còn có thể biểu diễn phép chiếu/aggregate).
    - OrderBy/OrderByDescending -> ORDER BY ASC/DESC.
    - Count -> COUNT; Skip/Take -> OFFSET/FETCH theo mục đích.
    SQL có collation, NULL và tối ưu hóa riêng; không nên đánh đồng tuyệt đối với LINQ.
*/

