/*
    Student Management System - Tuần 5
    01 - Tạo Database

    Script an toàn khi chạy lại: không DROP Database hiện có.
    Chạy file này bằng Windows Authentication trên SQL Server.
*/

USE [master];
GO

IF DB_ID(N'StudentManagement') IS NULL
BEGIN
    -- Dùng dynamic SQL vì CREATE DATABASE nên được chạy như một batch riêng.
    EXEC(N'CREATE DATABASE [StudentManagement];');
    PRINT N'Đã tạo Database StudentManagement.';
END
ELSE
BEGIN
    PRINT N'Database StudentManagement đã tồn tại; không thay đổi hoặc xóa Database.';
END
GO

USE [StudentManagement];
GO

SELECT
    DB_NAME() AS CurrentDatabase,
    DB_ID() AS DatabaseId,
    SUSER_SNAME() AS LoginName,
    SERVERPROPERTY('ServerName') AS ServerName,
    SERVERPROPERTY('ProductVersion') AS SqlServerVersion;
GO

-- Nếu Database đã có object, liệt kê để người học đối chiếu trước khi chạy các file tiếp theo.
-- Script này không tự ý sửa hoặc xóa schema có sẵn.
SELECT name AS ExistingUserTable
FROM sys.tables
WHERE is_ms_shipped = 0
ORDER BY name;
GO

