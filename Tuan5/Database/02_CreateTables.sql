/*
    02 - Tạo schema và các bảng chính.
    Không DROP bảng. Nếu bảng đã tồn tại, script giữ nguyên dữ liệu hiện có.
*/

USE [StudentManagement];
GO

IF OBJECT_ID(N'dbo.Classes', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Classes
    (
        Id        int IDENTITY(1, 1) NOT NULL,
        MaLop     nvarchar(20) NOT NULL,
        TenLop    nvarchar(100) NOT NULL,
        CreatedAt datetime2(0) NOT NULL
            CONSTRAINT DF_Classes_CreatedAt DEFAULT (SYSUTCDATETIME()),

        CONSTRAINT PK_Classes PRIMARY KEY CLUSTERED (Id),
        CONSTRAINT UQ_Classes_MaLop UNIQUE (MaLop),
        CONSTRAINT CK_Classes_MaLop_NotBlank CHECK (LEN(LTRIM(RTRIM(MaLop))) > 0),
        CONSTRAINT CK_Classes_TenLop_NotBlank CHECK (LEN(LTRIM(RTRIM(TenLop))) > 0)
    );
END
GO

IF OBJECT_ID(N'dbo.Students', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Students
    (
        Id          int IDENTITY(1, 1) NOT NULL,
        MaSinhVien  nvarchar(30) NOT NULL,
        HoTen       nvarchar(150) NOT NULL,
        Tuoi        tinyint NOT NULL,
        ClassId     int NOT NULL,
        CreatedAt   datetime2(0) NOT NULL
            CONSTRAINT DF_Students_CreatedAt DEFAULT (SYSUTCDATETIME()),
        UpdatedAt   datetime2(0) NOT NULL
            CONSTRAINT DF_Students_UpdatedAt DEFAULT (SYSUTCDATETIME()),

        CONSTRAINT PK_Students PRIMARY KEY CLUSTERED (Id),
        CONSTRAINT UQ_Students_MaSinhVien UNIQUE (MaSinhVien),
        CONSTRAINT FK_Students_Classes FOREIGN KEY (ClassId)
            REFERENCES dbo.Classes (Id),
        CONSTRAINT CK_Students_MaSinhVien_NotBlank CHECK (LEN(LTRIM(RTRIM(MaSinhVien))) > 0),
        CONSTRAINT CK_Students_MaSinhVien_Format CHECK (MaSinhVien NOT LIKE N'%[^0-9A-Za-z-]%'),
        CONSTRAINT CK_Students_HoTen_NotBlank CHECK (LEN(LTRIM(RTRIM(HoTen))) > 0),
        CONSTRAINT CK_Students_Tuoi_Range CHECK (Tuoi BETWEEN 1 AND 150)
    );
END
GO

IF OBJECT_ID(N'dbo.Subjects', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Subjects
    (
        Id        int IDENTITY(1, 1) NOT NULL,
        MaMonHoc  nvarchar(20) NOT NULL,
        TenMonHoc nvarchar(150) NOT NULL,
        SoTinChi  tinyint NOT NULL,
        CreatedAt datetime2(0) NOT NULL
            CONSTRAINT DF_Subjects_CreatedAt DEFAULT (SYSUTCDATETIME()),

        CONSTRAINT PK_Subjects PRIMARY KEY CLUSTERED (Id),
        CONSTRAINT UQ_Subjects_MaMonHoc UNIQUE (MaMonHoc),
        CONSTRAINT CK_Subjects_MaMonHoc_NotBlank CHECK (LEN(LTRIM(RTRIM(MaMonHoc))) > 0),
        CONSTRAINT CK_Subjects_TenMonHoc_NotBlank CHECK (LEN(LTRIM(RTRIM(TenMonHoc))) > 0),
        CONSTRAINT CK_Subjects_SoTinChi_Range CHECK (SoTinChi BETWEEN 1 AND 10)
    );
END
GO

IF OBJECT_ID(N'dbo.StudentSubjects', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.StudentSubjects
    (
        StudentId    int NOT NULL,
        SubjectId    int NOT NULL,
        RegisteredAt datetime2(0) NOT NULL
            CONSTRAINT DF_StudentSubjects_RegisteredAt DEFAULT (SYSUTCDATETIME()),

        CONSTRAINT PK_StudentSubjects PRIMARY KEY CLUSTERED (StudentId, SubjectId),
        CONSTRAINT FK_StudentSubjects_Students FOREIGN KEY (StudentId)
            REFERENCES dbo.Students (Id),
        CONSTRAINT FK_StudentSubjects_Subjects FOREIGN KEY (SubjectId)
            REFERENCES dbo.Subjects (Id)
    );
END
GO

-- Xác nhận nhanh schema sau khi tạo.
SELECT t.name AS TableName, c.name AS ColumnName, ty.name AS DataType,
       c.max_length AS MaxLength, c.is_nullable AS IsNullable
FROM sys.tables AS t
JOIN sys.columns AS c ON c.object_id = t.object_id
JOIN sys.types AS ty ON ty.user_type_id = c.user_type_id
WHERE t.name IN (N'Classes', N'Students', N'Subjects', N'StudentSubjects')
ORDER BY t.name, c.column_id;
GO

