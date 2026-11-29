/*
    11 - Backup/Restore reference.
    Không tự động chạy để tránh ghi file ngoài ý muốn hoặc ghi đè Database.
    Thay đường dẫn bằng thư mục đã cấp quyền cho SQL Server Service Account.
*/

USE [master];
GO

/*
DECLARE @BackupFile nvarchar(4000) = N'D:\SQLBackups\StudentManagement_20261129.bak';

-- BACKUP DATABASE tạo file .bak; thư mục phải tồn tại trên máy chủ SQL Server.
BACKUP DATABASE [StudentManagement]
TO DISK = @BackupFile
WITH INIT, CHECKSUM, STATS = 10;

-- Kiểm tra backup có đọc được không.
RESTORE VERIFYONLY
FROM DISK = @BackupFile
WITH CHECKSUM;

-- Xem logical file name trước khi restore sang Database thử nghiệm.
RESTORE FILELISTONLY
FROM DISK = @BackupFile;

-- Ví dụ restore an toàn sang Database thử nghiệm, không dùng WITH REPLACE.
-- Thay LogicalDataName/LogicalLogName bằng giá trị thực tế từ FILELISTONLY.
RESTORE DATABASE [StudentManagement_RestoreTest]
FROM DISK = @BackupFile
WITH
    MOVE N'StudentManagement'     TO N'D:\SQLData\StudentManagement_RestoreTest.mdf',
    MOVE N'StudentManagement_log' TO N'D:\SQLData\StudentManagement_RestoreTest_log.ldf',
    RECOVERY,
    STATS = 10;
*/

SELECT
    N'Chưa chạy tự động' AS Status,
    N'Cần thay đường dẫn và kiểm tra quyền ghi của SQL Server Service Account trước khi chạy.' AS Note;
GO

