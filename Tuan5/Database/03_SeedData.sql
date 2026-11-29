/*
    03 - Dữ liệu mẫu idempotent.
    Chạy lại không tạo bản ghi trùng nhờ mã nghiệp vụ và khóa duy nhất.
    Các IDENTITY được lấy bằng MaLop/MaSinhVien/MaMonHoc, không giả định bắt đầu từ 1.
*/

USE [StudentManagement];
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO dbo.Classes (MaLop, TenLop)
    SELECT v.MaLop, v.TenLop
    FROM (VALUES
        (N'CNTT01', N'Công nghệ thông tin 01'),
        (N'CNTT02', N'Công nghệ thông tin 02'),
        (N'QTKD01', N'Quản trị kinh doanh 01'),
        (N'KTPM01', N'Kỹ thuật phần mềm 01'),
        (N'LT01',   N'Lớp lập trình thử nghiệm chưa có sinh viên')
    ) AS v(MaLop, TenLop)
    WHERE NOT EXISTS
    (
        SELECT 1 FROM dbo.Classes AS c WHERE c.MaLop = v.MaLop
    );

    INSERT INTO dbo.Students (MaSinhVien, HoTen, Tuoi, ClassId)
    SELECT v.MaSinhVien, v.HoTen, v.Tuoi, c.Id
    FROM (VALUES
        (N'SV001', N'Nguyễn Văn An', 20, N'CNTT01'),
        (N'SV002', N'Trần Thị Bình', 21, N'CNTT01'),
        (N'SV003', N'Lê Hoàng Nam', 22, N'CNTT01'),
        (N'SV004', N'Phạm Minh Anh', 19, N'CNTT01'),
        (N'SV005', N'Võ Thị Mai', 23, N'CNTT01'),
        (N'SV006', N'Đặng Quốc Huy', 20, N'CNTT01'),
        (N'SV007', N'Bùi Ngọc Lan', 21, N'CNTT01'),
        (N'SV008', N'Đỗ Đức Anh', 24, N'CNTT01'),
        (N'SV009', N'Ngô Hải Yến', 20, N'CNTT02'),
        (N'SV010', N'Phan Tuấn Kiệt', 22, N'CNTT02'),
        (N'SV011', N'Hoàng Thu Hà', 19, N'CNTT02'),
        (N'SV012', N'Vũ Thành Long', 25, N'CNTT02'),
        (N'SV013', N'Đinh Khánh Linh', 21, N'CNTT02'),
        (N'SV014', N'Nguyễn Đức Minh', 23, N'CNTT02'),
        (N'SV015', N'Tạ Phương Thảo', 20, N'CNTT02'),
        (N'SV016', N'Phạm Quang Hùng', 26, N'CNTT02'),
        (N'SV017', N'Lương Gia Bảo', 18, N'QTKD01'),
        (N'SV018', N'Nguyễn Thùy Dương', 22, N'QTKD01'),
        (N'SV019', N'Trần Quốc Việt', 24, N'QTKD01'),
        (N'SV020', N'Hoàng Mai Chi', 21, N'QTKD01'),
        (N'SV021', N'Đặng Minh Khoa', 27, N'QTKD01'),
        (N'SV022', N'Lê Ngọc Trâm', 20, N'QTKD01'),
        (N'SV023', N'Bùi Thanh Tùng', 23, N'KTPM01'),
        (N'SV024', N'Phan Ngọc Ánh', 19, N'KTPM01'),
        (N'SV025', N'Võ Minh Quân', 28, N'KTPM01'),
        (N'SV026', N'Nguyễn Hà My', 21, N'KTPM01'),
        (N'SV027', N'Trần Minh Đức', 22, N'KTPM01'),
        (N'SV028', N'Đỗ Thùy Trang', 20, N'KTPM01'),
        (N'SV029', N'Lê Nhật Nam', 24, N'KTPM01'),
        (N'SV030', N'Nguyễn Khôi Nguyên', 19, N'KTPM01')
    ) AS v(MaSinhVien, HoTen, Tuoi, MaLop)
    JOIN dbo.Classes AS c ON c.MaLop = v.MaLop
    WHERE NOT EXISTS
    (
        SELECT 1 FROM dbo.Students AS s WHERE s.MaSinhVien = v.MaSinhVien
    );

    INSERT INTO dbo.Subjects (MaMonHoc, TenMonHoc, SoTinChi)
    SELECT v.MaMonHoc, v.TenMonHoc, v.SoTinChi
    FROM (VALUES
        (N'MH01', N'Cơ sở dữ liệu', 3),
        (N'MH02', N'Lập trình C#', 3),
        (N'MH03', N'Web API với ASP.NET Core', 3),
        (N'MH04', N'Cấu trúc dữ liệu và giải thuật', 4),
        (N'MH05', N'Phân tích thiết kế hệ thống', 3),
        (N'MH06', N'Kiểm thử phần mềm', 2),
        (N'MH07', N'Kỹ năng làm việc nhóm', 2),
        (N'MH08', N'Môn học chưa có đăng ký', 3)
    ) AS v(MaMonHoc, TenMonHoc, SoTinChi)
    WHERE NOT EXISTS
    (
        SELECT 1 FROM dbo.Subjects AS s WHERE s.MaMonHoc = v.MaMonHoc
    );

    INSERT INTO dbo.StudentSubjects (StudentId, SubjectId)
    SELECT st.Id, su.Id
    FROM (VALUES
        (N'SV001', N'MH01'), (N'SV001', N'MH02'), (N'SV001', N'MH03'),
        (N'SV002', N'MH01'), (N'SV002', N'MH02'), (N'SV002', N'MH04'),
        (N'SV003', N'MH01'), (N'SV003', N'MH03'), (N'SV003', N'MH05'),
        (N'SV004', N'MH01'), (N'SV004', N'MH04'), (N'SV004', N'MH06'),
        (N'SV005', N'MH01'), (N'SV005', N'MH05'), (N'SV005', N'MH07'),
        (N'SV006', N'MH02'), (N'SV006', N'MH03'), (N'SV006', N'MH04'),
        (N'SV007', N'MH02'), (N'SV007', N'MH05'), (N'SV007', N'MH06'),
        (N'SV008', N'MH02'), (N'SV008', N'MH06'), (N'SV008', N'MH07'),
        (N'SV009', N'MH03'), (N'SV009', N'MH04'), (N'SV009', N'MH05'),
        (N'SV010', N'MH03'), (N'SV010', N'MH06'), (N'SV010', N'MH07'),
        (N'SV011', N'MH04'), (N'SV011', N'MH05'), (N'SV011', N'MH06'),
        (N'SV012', N'MH04'), (N'SV012', N'MH07'),
        (N'SV013', N'MH05'), (N'SV013', N'MH06'),
        (N'SV014', N'MH05'), (N'SV014', N'MH07'),
        (N'SV015', N'MH06')
    ) AS v(MaSinhVien, MaMonHoc)
    JOIN dbo.Students AS st ON st.MaSinhVien = v.MaSinhVien
    JOIN dbo.Subjects AS su ON su.MaMonHoc = v.MaMonHoc
    WHERE NOT EXISTS
    (
        SELECT 1
        FROM dbo.StudentSubjects AS ss
        WHERE ss.StudentId = st.Id AND ss.SubjectId = su.Id
    );

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO

SELECT N'Classes' AS TableName, COUNT(*) AS TotalRows FROM dbo.Classes
UNION ALL SELECT N'Students', COUNT(*) FROM dbo.Students
UNION ALL SELECT N'Subjects', COUNT(*) FROM dbo.Subjects
UNION ALL SELECT N'StudentSubjects', COUNT(*) FROM dbo.StudentSubjects;
GO

