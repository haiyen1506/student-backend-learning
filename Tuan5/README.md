# Student Management System - Tuần 5

Tuần 5 chuyển trọng tâm từ `List<Student>` trong RAM của API tuần 4 sang Database quan hệ SQL Server. Sản phẩm gồm schema, seed data, CRUD, JOIN, report, View, Stored Procedure, pagination, test runner và tài liệu chuẩn bị cho EF Core tuần 6.

## Trạng thái triển khai

- Đã tạo đầy đủ SQL script và tài liệu trong `Tuan5`.
- Đã kiểm tra source tuần 4, giữ tương thích `MaSinhVien`, `HoTen`, `Tuoi`, search tên, lọc tuổi và sort tuổi + mã.
- Máy hiện tại có .NET SDK `8.0.428`.
- Đã cài SQL Server 2025 Express 17.0.1000.7, instance `DESKTOP-TM0NHHB\SQLEXPRESS`, và SSMS 22.12.1.
- Đã chạy thực tế `01–10`: **30 PASS, 0 FAIL, 0 NOT RUN**. `sqlcmd` chưa có trong PATH; test runner dùng ADO.NET.
- Không sửa source `Tuan1` đến `Tuan4`.

## Mục tiêu học tập

Thiết kế relational database; sử dụng constraint, CRUD, JOIN, GROUP BY, View, Stored Procedure, transaction, output parameter và pagination an toàn; biết kiểm thử và chuẩn bị tích hợp EF Core.

## Công nghệ và yêu cầu môi trường

- Windows, PowerShell, .NET 8.
- SQL Server Developer hoặc Express.
- SSMS khuyến nghị; `sqlcmd` là tùy chọn.
- Không cần EF Core trong tuần 5.

## Cấu trúc thư mục

```text
Tuan5/
├── Database/
│   ├── 01_CreateDatabase.sql
│   ├── 02_CreateTables.sql
│   ├── 03_SeedData.sql
│   ├── 04_CrudQueries.sql
│   ├── 05_JoinQueries.sql
│   ├── 06_ReportQueries.sql
│   ├── 07_Views.sql
│   ├── 08_StoredProcedures.sql
│   ├── 09_Pagination.sql
│   ├── 10_TestQueries.sql
│   └── 11_BackupRestore.sql
├── Docs/
│   ├── DatabaseDesign.md
│   ├── ERD.md
│   ├── SqlServerSetup.md
│   ├── SqlLearningNotes.md
│   ├── TestingReport.md
│   ├── Checkpoint.md
│   └── Tuan6_Handover.md
└── README.md
```

## Schema và ERD

Database tên `StudentManagement`, gồm `Classes`, `Students`, `Subjects`, `StudentSubjects`. Xem chi tiết tại [DatabaseDesign.md](Docs/DatabaseDesign.md) và [ERD.md](Docs/ERD.md).

| Bảng | Vai trò |
|---|---|
| Classes | lớp học, `Id` PK, `MaLop` UNIQUE |
| Students | sinh viên, `Id` PK, `MaSinhVien` UNIQUE, `ClassId` FK |
| Subjects | môn học, `Id` PK, `MaMonHoc` UNIQUE |
| StudentSubjects | liên kết N-N, PK ghép và hai FK |

## View

- `vw_StudentDetails`: sinh viên kèm lớp.
- `vw_ClassStudentStatistics`: số lượng và tuổi theo lớp.
- `vw_StudentSubjectDetails`: sinh viên và môn đã đăng ký.

## Stored Procedure

- `usp_GetStudents`: đọc danh sách, sort tuổi.
- `usp_GetStudentByCode`: đọc theo mã.
- `usp_CreateStudent`: validate, insert, trả `@NewStudentId OUTPUT`.
- `usp_UpdateStudent`: sửa tên/tuổi/lớp, không đổi mã, cập nhật `UpdatedAt`.
- `usp_DeleteStudent`: xóa liên kết và sinh viên trong transaction.
- `usp_GetStudentsPaged`: keyword, tuổi tối thiểu, sort, page/page size, `@TotalRecords OUTPUT`.

## Cài đặt và chạy bằng SSMS

1. Cài SQL Server/SSMS theo [SqlServerSetup.md](Docs/SqlServerSetup.md).
2. Mở SSMS bằng Windows Authentication.
3. Chạy lần lượt `01` đến `03`.
4. Chạy `04` đến `07` để học truy vấn và tạo View.
5. Chạy `08` và `09` để tạo Stored Procedure.
6. Chạy `10` để test; lưu result grid.
7. Chỉ chạy phần backup trong `11` sau khi đã chọn thư mục tồn tại và được SQL Server Service Account cấp quyền.

## Chạy bằng Terminal

Khi đã cài `sqlcmd`, ví dụ Windows Authentication:

```powershell
sqlcmd -S .\SQLEXPRESS -E -i .\Tuan5\Database\01_CreateDatabase.sql
sqlcmd -S .\SQLEXPRESS -E -d StudentManagement -i .\Tuan5\Database\02_CreateTables.sql
```

Tiếp tục với các file còn lại theo thứ tự. Thay `.\SQLEXPRESS` bằng instance thực tế; không ghi password vào command history hoặc Git.

## Ví dụ sử dụng

```sql
USE StudentManagement;
GO

EXEC dbo.usp_GetStudents @GiamDan = 0;
EXEC dbo.usp_GetStudentByCode @MaSinhVien = N'SV001';

DECLARE @NewId int;
DECLARE @ClassId int = (SELECT Id FROM dbo.Classes WHERE MaLop = N'CNTT01');
EXEC dbo.usp_CreateStudent
    @MaSinhVien = N'TEST-001',
    @HoTen = N'Sinh viên thử nghiệm',
    @Tuoi = 20,
    @ClassId = @ClassId,
    @NewStudentId = @NewId OUTPUT;
SELECT @NewId AS NewStudentId;

DECLARE @Total int;
EXEC dbo.usp_GetStudentsPaged
    @Keyword = N'Nguyễn',
    @TuoiToiThieu = 20,
    @GiamDan = 0,
    @Page = 1,
    @PageSize = 10,
    @TotalRecords = @Total OUTPUT;
SELECT @Total AS TotalRecords;
```

Không dùng `@ClassId = 1` nếu chưa kiểm tra ID thực tế; seed và procedure phải tra theo mã khi viết code tích hợp.

## Backup/Restore

`11_BackupRestore.sql` chỉ chứa mẫu có comment và không tự động ghi file. Cần thư mục trên máy SQL Server, quyền ghi của Service Account, `RESTORE VERIFYONLY` và `FILELISTONLY`. Restore vào Database thử nghiệm riêng; không dùng `WITH REPLACE` lên Database hiện tại và không commit `.bak`.

## Kiểm thử thực tế

`10_TestQueries.sql` có 30 test case, dùng transaction/rollback. Theo [TestingReport.md](Docs/TestingReport.md), kết quả chạy thật hiện tại: **PASS 30, FAIL 0, NOT RUN 0**.

## Lỗi thường gặp

- Không kết nối được: kiểm tra service, instance, Authentication và firewall.
- `CREATE DATABASE` không đủ quyền: dùng tài khoản có quyền hoặc nhờ quản trị viên.
- `CREATE TABLE` lỗi FK: chạy đúng thứ tự script.
- Seed duplicate: kiểm tra Database/schema có phải Database học tập không.
- `COUNT(*)` lớp rỗng ra 1: dùng `COUNT(s.Id)`.
- Pagination sai trang: kiểm tra Page bắt đầu 1 và ORDER BY ổn định.
- Restore lỗi quyền: cấp quyền thư mục cho SQL Server Service Account.

## Git và an toàn dữ liệu

Chỉ thêm sản phẩm tuần 5; không stage thay đổi cá nhân ngoài phạm vi. Không `git reset --hard`, `git clean -fd`, force push, commit secret hoặc `.bak`. Commit message đề xuất:

```text
feat: complete week 5 SQL Server database and stored procedures
```

## Chuẩn bị tuần 6

Đọc [Tuan6_Handover.md](Docs/Tuan6_Handover.md). Tuần 6 mới tạo DbContext/EF Core, cấu hình connection string an toàn, map quan hệ và tích hợp API.

