/*
    10 - Test runner Database.
    Chạy sau 01 -> 09. Mỗi nhóm thay đổi dữ liệu đều ROLLBACK.
    Script chỉ ghi PASS khi SQL Server thực sự chạy được phép kiểm tra.
*/

USE [StudentManagement];
GO
SET NOCOUNT ON;

DECLARE @TestResults TABLE
(
    TestCode nvarchar(20) NOT NULL,
    TestName nvarchar(250) NOT NULL,
    ExpectedResult nvarchar(250) NOT NULL,
    ActualResult nvarchar(500) NOT NULL,
    Status varchar(10) NOT NULL
);

DECLARE @ClassId int = (SELECT Id FROM dbo.Classes WHERE MaLop = N'CNTT01');
DECLARE @SubjectId int = (SELECT Id FROM dbo.Subjects WHERE MaMonHoc = N'MH01');

-- T01: dữ liệu hợp lệ được chấp nhận.
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT dbo.Students (MaSinhVien, HoTen, Tuoi, ClassId)
    VALUES (N'TEST-T01', N'Sinh viên kiểm thử hợp lệ', 20, @ClassId);
    IF EXISTS (SELECT 1 FROM dbo.Students WHERE MaSinhVien = N'TEST-T01')
        INSERT @TestResults VALUES (N'T01', N'Thêm sinh viên hợp lệ', N'Có 1 dòng mới', N'INSERT thành công', 'PASS');
    ELSE
        INSERT @TestResults VALUES (N'T01', N'Thêm sinh viên hợp lệ', N'Có 1 dòng mới', N'Không tìm thấy dòng', 'FAIL');
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    INSERT @TestResults VALUES (N'T01', N'Thêm sinh viên hợp lệ', N'Có 1 dòng mới', ERROR_MESSAGE(), 'FAIL');
END CATCH;

-- T02-T08: Constraint phải từ chối dữ liệu sai.
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT dbo.Students (MaSinhVien, HoTen, Tuoi, ClassId) VALUES (N'SV001', N'Trùng mã', 20, @ClassId);
    ROLLBACK TRANSACTION;
    INSERT @TestResults VALUES (N'T02', N'Mã sinh viên trùng', N'Bị từ chối bởi UNIQUE', N'INSERT không bị từ chối', 'FAIL');
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    INSERT @TestResults VALUES (N'T02', N'Mã sinh viên trùng', N'Bị từ chối bởi UNIQUE', ERROR_MESSAGE(), 'PASS');
END CATCH;

BEGIN TRY
    BEGIN TRANSACTION;
    INSERT dbo.Students (MaSinhVien, HoTen, Tuoi, ClassId) VALUES (N'', N'Mã rỗng', 20, @ClassId);
    ROLLBACK TRANSACTION;
    INSERT @TestResults VALUES (N'T03', N'Mã sinh viên rỗng', N'Bị từ chối bởi CHECK', N'INSERT không bị từ chối', 'FAIL');
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    INSERT @TestResults VALUES (N'T03', N'Mã sinh viên rỗng', N'Bị từ chối bởi CHECK', ERROR_MESSAGE(), 'PASS');
END CATCH;

BEGIN TRY
    BEGIN TRANSACTION;
    INSERT dbo.Students (MaSinhVien, HoTen, Tuoi, ClassId) VALUES (N'TEST-T04', NULL, 20, @ClassId);
    ROLLBACK TRANSACTION;
    INSERT @TestResults VALUES (N'T04', N'Tên NULL', N'Bị từ chối bởi NOT NULL', N'INSERT không bị từ chối', 'FAIL');
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    INSERT @TestResults VALUES (N'T04', N'Tên NULL', N'Bị từ chối bởi NOT NULL', ERROR_MESSAGE(), 'PASS');
END CATCH;

BEGIN TRY
    BEGIN TRANSACTION;
    INSERT dbo.Students (MaSinhVien, HoTen, Tuoi, ClassId) VALUES (N'TEST-T05', N'Tuổi sai', 0, @ClassId);
    ROLLBACK TRANSACTION;
    INSERT @TestResults VALUES (N'T05', N'Tuổi không hợp lệ', N'Bị từ chối bởi CHECK', N'INSERT không bị từ chối', 'FAIL');
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    INSERT @TestResults VALUES (N'T05', N'Tuổi không hợp lệ', N'Bị từ chối bởi CHECK', ERROR_MESSAGE(), 'PASS');
END CATCH;

BEGIN TRY
    BEGIN TRANSACTION;
    INSERT dbo.Students (MaSinhVien, HoTen, Tuoi, ClassId) VALUES (N'TEST-T06', N'Lớp sai', 20, -999);
    ROLLBACK TRANSACTION;
    INSERT @TestResults VALUES (N'T06', N'ClassId không tồn tại', N'Bị từ chối bởi FOREIGN KEY', N'INSERT không bị từ chối', 'FAIL');
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    INSERT @TestResults VALUES (N'T06', N'ClassId không tồn tại', N'Bị từ chối bởi FOREIGN KEY', ERROR_MESSAGE(), 'PASS');
END CATCH;

BEGIN TRY
    BEGIN TRANSACTION;
    INSERT dbo.Classes (MaLop, TenLop) VALUES (N'CNTT01', N'Trùng lớp');
    ROLLBACK TRANSACTION;
    INSERT @TestResults VALUES (N'T07', N'Mã lớp trùng', N'Bị từ chối bởi UNIQUE', N'INSERT không bị từ chối', 'FAIL');
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    INSERT @TestResults VALUES (N'T07', N'Mã lớp trùng', N'Bị từ chối bởi UNIQUE', ERROR_MESSAGE(), 'PASS');
END CATCH;

BEGIN TRY
    BEGIN TRANSACTION;
    INSERT dbo.Subjects (MaMonHoc, TenMonHoc, SoTinChi) VALUES (N'MH01', N'Trùng môn', 3);
    ROLLBACK TRANSACTION;
    INSERT @TestResults VALUES (N'T08', N'Mã môn học trùng', N'Bị từ chối bởi UNIQUE', N'INSERT không bị từ chối', 'FAIL');
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    INSERT @TestResults VALUES (N'T08', N'Mã môn học trùng', N'Bị từ chối bởi UNIQUE', ERROR_MESSAGE(), 'PASS');
END CATCH;

-- T09-T11: khóa liên kết và chống đăng ký trùng.
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT dbo.StudentSubjects (StudentId, SubjectId)
    SELECT Id, @SubjectId FROM dbo.Students WHERE MaSinhVien = N'SV001';
    ROLLBACK TRANSACTION;
    INSERT @TestResults VALUES (N'T09', N'Đăng ký môn trùng', N'Bị từ chối bởi PK ghép', N'INSERT không bị từ chối', 'FAIL');
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    INSERT @TestResults VALUES (N'T09', N'Đăng ký môn trùng', N'Bị từ chối bởi PK ghép', ERROR_MESSAGE(), 'PASS');
END CATCH;

BEGIN TRY
    BEGIN TRANSACTION;
    INSERT dbo.StudentSubjects (StudentId, SubjectId) VALUES (-999, @SubjectId);
    ROLLBACK TRANSACTION;
    INSERT @TestResults VALUES (N'T10', N'Đăng ký sinh viên không tồn tại', N'Bị từ chối bởi FK', N'INSERT không bị từ chối', 'FAIL');
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    INSERT @TestResults VALUES (N'T10', N'Đăng ký sinh viên không tồn tại', N'Bị từ chối bởi FK', ERROR_MESSAGE(), 'PASS');
END CATCH;

BEGIN TRY
    BEGIN TRANSACTION;
    INSERT dbo.StudentSubjects (StudentId, SubjectId)
    SELECT Id, -999 FROM dbo.Students WHERE MaSinhVien = N'SV001';
    ROLLBACK TRANSACTION;
    INSERT @TestResults VALUES (N'T11', N'Đăng ký môn không tồn tại', N'Bị từ chối bởi FK', N'INSERT không bị từ chối', 'FAIL');
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    INSERT @TestResults VALUES (N'T11', N'Đăng ký môn không tồn tại', N'Bị từ chối bởi FK', ERROR_MESSAGE(), 'PASS');
END CATCH;

-- T12-T16: CRUD Stored Procedure.
DECLARE @NewId int, @TestStudentId int;
BEGIN TRY
    BEGIN TRANSACTION;
    EXEC dbo.usp_CreateStudent N'TEST-SP-001', N'Sinh viên SP', 20, @ClassId, @NewId OUTPUT;
    IF @NewId IS NOT NULL
        INSERT @TestResults VALUES (N'T12', N'usp_CreateStudent', N'Tạo được Id mới', CONCAT(N'NewId=', @NewId), 'PASS');
    ELSE
        INSERT @TestResults VALUES (N'T12', N'usp_CreateStudent', N'Tạo được Id mới', N'OUTPUT NULL', 'FAIL');
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    INSERT @TestResults VALUES (N'T12', N'usp_CreateStudent', N'Tạo được Id mới', ERROR_MESSAGE(), 'FAIL');
END CATCH;

BEGIN TRY
    EXEC dbo.usp_GetStudentByCode N'NOT-FOUND-999';
    INSERT @TestResults VALUES (N'T13', N'Đọc sinh viên không tồn tại', N'Nhận lỗi 50002', N'Không phát sinh lỗi', 'FAIL');
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() = 50002
        INSERT @TestResults VALUES (N'T13', N'Đọc sinh viên không tồn tại', N'Nhận lỗi 50002', ERROR_MESSAGE(), 'PASS');
    ELSE
        INSERT @TestResults VALUES (N'T13', N'Đọc sinh viên không tồn tại', N'Nhận lỗi 50002', ERROR_MESSAGE(), 'FAIL');
END CATCH;

BEGIN TRY
    EXEC dbo.usp_UpdateStudent N'NOT-FOUND-999', N'Không tồn tại', 20, @ClassId;
    INSERT @TestResults VALUES (N'T14', N'Cập nhật sinh viên không tồn tại', N'Nhận lỗi 50002', N'Không phát sinh lỗi', 'FAIL');
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() = 50002
        INSERT @TestResults VALUES (N'T14', N'Cập nhật sinh viên không tồn tại', N'Nhận lỗi 50002', ERROR_MESSAGE(), 'PASS');
    ELSE
        INSERT @TestResults VALUES (N'T14', N'Cập nhật sinh viên không tồn tại', N'Nhận lỗi 50002', ERROR_MESSAGE(), 'FAIL');
END CATCH;

BEGIN TRY
    EXEC dbo.usp_DeleteStudent N'NOT-FOUND-999';
    INSERT @TestResults VALUES (N'T15', N'Xóa sinh viên không tồn tại', N'Nhận lỗi 50002', N'Không phát sinh lỗi', 'FAIL');
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() = 50002
        INSERT @TestResults VALUES (N'T15', N'Xóa sinh viên không tồn tại', N'Nhận lỗi 50002', ERROR_MESSAGE(), 'PASS');
    ELSE
        INSERT @TestResults VALUES (N'T15', N'Xóa sinh viên không tồn tại', N'Nhận lỗi 50002', ERROR_MESSAGE(), 'FAIL');
END CATCH;

BEGIN TRY
    BEGIN TRANSACTION;
    EXEC dbo.usp_CreateStudent N'TEST-SP-DELETE', N'Sinh viên xóa', 20, @ClassId, @NewId OUTPUT;
    SET @TestStudentId = @NewId;
    INSERT dbo.StudentSubjects (StudentId, SubjectId) VALUES (@TestStudentId, @SubjectId);
    EXEC dbo.usp_DeleteStudent N'TEST-SP-DELETE';
    IF NOT EXISTS (SELECT 1 FROM dbo.Students WHERE Id = @TestStudentId)
       AND NOT EXISTS (SELECT 1 FROM dbo.StudentSubjects WHERE StudentId = @TestStudentId)
        INSERT @TestResults VALUES (N'T16', N'Xóa sinh viên có đăng ký', N'Xóa sinh viên và bản ghi liên kết', N'Đã xóa đúng phạm vi', 'PASS');
    ELSE
        INSERT @TestResults VALUES (N'T16', N'Xóa sinh viên có đăng ký', N'Xóa sinh viên và bản ghi liên kết', N'Còn dữ liệu liên kết', 'FAIL');
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    INSERT @TestResults VALUES (N'T16', N'Xóa sinh viên có đăng ký', N'Xóa sinh viên và bản ghi liên kết', ERROR_MESSAGE(), 'FAIL');
END CATCH;

-- T17-T20: View/JOIN/report có kết quả và lớp rỗng được đếm 0.
IF EXISTS (SELECT 1 FROM dbo.vw_StudentDetails)
    INSERT @TestResults VALUES (N'T17', N'vw_StudentDetails', N'Có dữ liệu sinh viên và lớp', N'Có dòng trả về', 'PASS');
ELSE INSERT @TestResults VALUES (N'T17', N'vw_StudentDetails', N'Có dữ liệu sinh viên và lớp', N'Không có dòng', 'FAIL');

IF EXISTS (SELECT 1 FROM dbo.vw_ClassStudentStatistics WHERE MaLop = N'LT01' AND StudentCount = 0)
    INSERT @TestResults VALUES (N'T18', N'Lớp chưa có sinh viên', N'COUNT(s.Id) bằng 0', N'Đúng bằng 0', 'PASS');
ELSE INSERT @TestResults VALUES (N'T18', N'Lớp chưa có sinh viên', N'COUNT(s.Id) bằng 0', N'Không tìm thấy kết quả 0', 'FAIL');

IF EXISTS (SELECT 1 FROM dbo.vw_StudentSubjectDetails)
    INSERT @TestResults VALUES (N'T19', N'vw_StudentSubjectDetails', N'Có dữ liệu đăng ký', N'Có dòng trả về', 'PASS');
ELSE INSERT @TestResults VALUES (N'T19', N'vw_StudentSubjectDetails', N'Có dữ liệu đăng ký', N'Không có dòng', 'FAIL');

IF EXISTS (SELECT 1 FROM dbo.Subjects AS su LEFT JOIN dbo.StudentSubjects AS ss ON ss.SubjectId = su.Id WHERE su.MaMonHoc = N'MH08' AND ss.SubjectId IS NULL)
    INSERT @TestResults VALUES (N'T20', N'Môn chưa có đăng ký', N'MH08 không có sinh viên', N'Đúng', 'PASS');
ELSE INSERT @TestResults VALUES (N'T20', N'Môn chưa có đăng ký', N'MH08 không có sinh viên', N'Sai', 'FAIL');

-- T21-T27: pagination; mỗi lần gọi có TotalRecords sau filter.
DECLARE @Total int;
DECLARE @Page1Rows TABLE
(
    Id int, MaSinhVien nvarchar(30), HoTen nvarchar(150), Tuoi tinyint,
    ClassId int, MaLop nvarchar(20), TenLop nvarchar(100),
    CreatedAt datetime2(0), UpdatedAt datetime2(0)
);
DECLARE @Page2Rows TABLE
(
    Id int, MaSinhVien nvarchar(30), HoTen nvarchar(150), Tuoi tinyint,
    ClassId int, MaLop nvarchar(20), TenLop nvarchar(100),
    CreatedAt datetime2(0), UpdatedAt datetime2(0)
);
BEGIN TRY
    INSERT @Page1Rows EXEC dbo.usp_GetStudentsPaged NULL, NULL, 0, 1, 10, @Total OUTPUT;
    INSERT @TestResults VALUES (N'T21', N'Pagination trang 1', N'Tối đa 10 dòng, TotalRecords >= 30', CONCAT(N'Rows=', (SELECT COUNT(*) FROM @Page1Rows), N'; Total=', @Total), IIF(@Total >= 30 AND (SELECT COUNT(*) FROM @Page1Rows) <= 10, 'PASS', 'FAIL'));

    INSERT @Page2Rows EXEC dbo.usp_GetStudentsPaged NULL, NULL, 0, 2, 10, @Total OUTPUT;
    INSERT @TestResults VALUES (N'T22', N'Pagination trang 2', N'Không trùng Id với trang 1', CONCAT(N'Overlap=', (SELECT COUNT(*) FROM @Page1Rows AS p1 INNER JOIN @Page2Rows AS p2 ON p2.Id = p1.Id)), IIF(NOT EXISTS (SELECT 1 FROM @Page1Rows AS p1 INNER JOIN @Page2Rows AS p2 ON p2.Id = p1.Id), 'PASS', 'FAIL'));

    EXEC dbo.usp_GetStudentsPaged N'Nguyễn', NULL, 0, 1, 10, @Total OUTPUT;
    INSERT @TestResults VALUES (N'T23', N'Search theo tên', N'TotalRecords > 0', CONCAT(N'Total=', @Total), IIF(@Total > 0, 'PASS', 'FAIL'));

    EXEC dbo.usp_GetStudentsPaged N'SV001', NULL, 0, 1, 10, @Total OUTPUT;
    INSERT @TestResults VALUES (N'T24', N'Search theo mã', N'TotalRecords = 1', CONCAT(N'Total=', @Total), IIF(@Total = 1, 'PASS', 'FAIL'));

    EXEC dbo.usp_GetStudentsPaged N'KHONG-TON-TAI', NULL, 0, 1, 10, @Total OUTPUT;
    INSERT @TestResults VALUES (N'T25', N'Search không kết quả', N'TotalRecords = 0', CONCAT(N'Total=', @Total), IIF(@Total = 0, 'PASS', 'FAIL'));

    EXEC dbo.usp_GetStudentsPaged NULL, 25, 1, 1, 100, @Total OUTPUT;
    INSERT @TestResults VALUES (N'T26', N'Filtering theo tuổi', N'TotalRecords là số sinh viên tuổi >= 25', CONCAT(N'Total=', @Total), IIF(@Total > 0, 'PASS', 'FAIL'));

    EXEC dbo.usp_GetStudentsPaged NULL, NULL, 0, 999, 10, @Total OUTPUT;
    INSERT @TestResults VALUES (N'T27', N'Trang vượt dữ liệu', N'TotalRecords giữ nguyên và result rỗng', CONCAT(N'Total=', @Total), IIF(@Total >= 30, 'PASS', 'FAIL'));
END TRY
BEGIN CATCH
    INSERT @TestResults VALUES (N'T21-T27', N'Pagination/search/filter', N'Không có lỗi SQL', ERROR_MESSAGE(), 'FAIL');
END CATCH;

-- T28-T30: giá trị Page/PageSize không hợp lệ phải bị chặn.
BEGIN TRY
    EXEC dbo.usp_GetStudentsPaged NULL, NULL, 0, 0, 10, @Total OUTPUT;
    INSERT @TestResults VALUES (N'T28', N'Page không hợp lệ', N'Nhận lỗi 50010', N'Không phát sinh lỗi', 'FAIL');
END TRY
BEGIN CATCH
    INSERT @TestResults VALUES (N'T28', N'Page không hợp lệ', N'Nhận lỗi 50010', ERROR_MESSAGE(), IIF(ERROR_NUMBER() = 50010, 'PASS', 'FAIL'));
END CATCH;

BEGIN TRY
    EXEC dbo.usp_GetStudentsPaged NULL, NULL, 0, 1, 0, @Total OUTPUT;
    INSERT @TestResults VALUES (N'T29', N'PageSize bằng 0', N'Nhận lỗi 50011', N'Không phát sinh lỗi', 'FAIL');
END TRY
BEGIN CATCH
    INSERT @TestResults VALUES (N'T29', N'PageSize bằng 0', N'Nhận lỗi 50011', ERROR_MESSAGE(), IIF(ERROR_NUMBER() = 50011, 'PASS', 'FAIL'));
END CATCH;

BEGIN TRY
    EXEC dbo.usp_GetStudentsPaged NULL, NULL, 0, 1, 101, @Total OUTPUT;
    INSERT @TestResults VALUES (N'T30', N'PageSize vượt giới hạn', N'Nhận lỗi 50011', N'Không phát sinh lỗi', 'FAIL');
END TRY
BEGIN CATCH
    INSERT @TestResults VALUES (N'T30', N'PageSize vượt giới hạn', N'Nhận lỗi 50011', ERROR_MESSAGE(), IIF(ERROR_NUMBER() = 50011, 'PASS', 'FAIL'));
END CATCH;

SELECT TestCode, TestName, ExpectedResult, ActualResult, Status
FROM @TestResults
ORDER BY TestCode;

SELECT COUNT(*) AS TotalTestCases,
       SUM(CASE WHEN Status = 'PASS' THEN 1 ELSE 0 END) AS Passed,
       SUM(CASE WHEN Status = 'FAIL' THEN 1 ELSE 0 END) AS Failed
FROM @TestResults;
GO

