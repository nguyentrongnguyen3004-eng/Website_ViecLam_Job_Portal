use master
go
 CREATE DATABASE JobPortal;
 GO
USE JobPortal;
GO


CREATE TABLE Role(
    role_id      TINYINT       PRIMARY KEY,
    role_name    NVARCHAR(50)  NOT NULL
);

CREATE TABLE Account(
    account_id       UNIQUEIDENTIFIER PRIMARY KEY,
    username         NVARCHAR(100) NOT NULL,
    email            NVARCHAR(255) NOT NULL,
    password_hash    NVARCHAR(512) NOT NULL,
    role_id          TINYINT NOT NULL,
    is_active        BIT NOT NULL,
    is_locked        BIT NOT NULL,
    created_at       DATETIME2 NOT NULL,
    updated_at       DATETIME2 NULL,
    last_login_at    DATETIME2 NULL,
    is_deleted       BIT NOT NULL
);

CREATE TABLE Company(
    company_id       UNIQUEIDENTIFIER PRIMARY KEY,
    account_id       UNIQUEIDENTIFIER NOT NULL,
    company_name     NVARCHAR(255) NOT NULL,
    tax_code         NVARCHAR(50) NULL,
    website          NVARCHAR(255) NULL,
    phone            NVARCHAR(50) NULL,
    address          NVARCHAR(500) NULL,
    logo_url         NVARCHAR(500) NULL,
    is_verified      BIT NOT NULL,
    created_at       DATETIME2 NOT NULL,
    updated_at       DATETIME2 NULL,
    is_deleted       BIT NOT NULL
);

CREATE TABLE Industry(
    industry_id   INT IDENTITY(1,1) PRIMARY KEY,
    name          NVARCHAR(200) NOT NULL,
    slug          NVARCHAR(200) NULL,
    is_deleted    BIT NOT NULL
);

CREATE TABLE SalaryRange(
    salary_id     INT IDENTITY(1,1) PRIMARY KEY,
    label         NVARCHAR(100) NOT NULL,
    min_amount    INT NULL,
    max_amount    INT NULL,
    is_deleted    BIT NOT NULL
);

CREATE TABLE Location(
    location_id   INT IDENTITY(1,1) PRIMARY KEY,
    province      NVARCHAR(200) NOT NULL,
    city          NVARCHAR(200) NULL,
    is_deleted    BIT NOT NULL
);

CREATE TABLE ExperienceLevel(
    exp_id        INT IDENTITY(1,1) PRIMARY KEY,
    label         NVARCHAR(100) NOT NULL,
    is_deleted    BIT NOT NULL
);

CREATE TABLE Job(
    job_id            UNIQUEIDENTIFIER PRIMARY KEY,
    company_id        UNIQUEIDENTIFIER NOT NULL,
    title             NVARCHAR(400) NOT NULL,
    description       NVARCHAR(MAX) NOT NULL,
    requirements      NVARCHAR(MAX) NULL,
    salary_id         INT NULL,
    industry_id       INT NULL,
    location_id       INT NULL,
    experience_id     INT NULL,
    employment_type   NVARCHAR(50) NULL,
    created_by        UNIQUEIDENTIFIER NOT NULL,
    created_at        DATETIME2 NOT NULL,
    updated_at        DATETIME2 NULL,
    posted_at         DATETIME2 NULL,
    expires_at        DATETIME2 NULL,
    view_count        INT NOT NULL,
    status            SMALLINT NOT NULL,
    reject_reason     NVARCHAR(1000) NULL,
    is_deleted        BIT NOT NULL
);

CREATE TABLE Application(
    application_id    UNIQUEIDENTIFIER PRIMARY KEY,
    job_id            UNIQUEIDENTIFIER NOT NULL,
    candidate_id      UNIQUEIDENTIFIER NOT NULL,
    cv_url            NVARCHAR(500) NULL,
    cover_letter      NVARCHAR(MAX) NULL,
    applied_at        DATETIME2 NOT NULL,
    status            TINYINT NOT NULL,
    recruiter_note    NVARCHAR(1000) NULL,
    updated_at        DATETIME2 NULL,
    is_deleted        BIT NOT NULL
);

CREATE TABLE CandidateProfile(
    profile_id        UNIQUEIDENTIFIER PRIMARY KEY,
    account_id        UNIQUEIDENTIFIER NOT NULL,
    full_name         NVARCHAR(255) NULL,
    phone             NVARCHAR(50) NULL,
    avatar_url        NVARCHAR(500) NULL,
    headline          NVARCHAR(500) NULL,
    summary           NVARCHAR(MAX) NULL,
    is_default_cv     BIT NOT NULL,
    created_at        DATETIME2 NOT NULL,
    updated_at        DATETIME2 NULL,
    is_deleted        BIT NOT NULL
);

CREATE TABLE Notification(
    notification_id   UNIQUEIDENTIFIER PRIMARY KEY,
    account_id        UNIQUEIDENTIFIER NOT NULL,
    title             NVARCHAR(300) NOT NULL,
    body              NVARCHAR(MAX) NULL,
    url               NVARCHAR(1000) NULL,
    is_read           BIT NOT NULL,
    created_at        DATETIME2 NOT NULL,
    is_deleted        BIT NOT NULL
);

CREATE TABLE AuditLog(
    audit_id          BIGINT IDENTITY(1,1) PRIMARY KEY,
    actor_account_id  UNIQUEIDENTIFIER NULL,
    action_type       NVARCHAR(100) NOT NULL,
    target_type       NVARCHAR(100) NULL,
    target_id         NVARCHAR(100) NULL,
    detail            NVARCHAR(MAX) NULL,
    created_at        DATETIME2 NOT NULL
);

CREATE TABLE CompanyJobHistory(
    history_id        BIGINT IDENTITY(1,1) PRIMARY KEY,
    company_id        UNIQUEIDENTIFIER NOT NULL,
    job_id            UNIQUEIDENTIFIER NULL,
    event_type        NVARCHAR(50) NOT NULL,
    event_detail      NVARCHAR(MAX) NULL,
    created_at        DATETIME2 NOT NULL
);
ALTER TABLE Account ADD CONSTRAINT FK_Account_role_id FOREIGN KEY (role_id) REFERENCES Role(role_id); -- Khóa ngoại đến Role
ALTER TABLE Company ADD CONSTRAINT FK_Company_account_id FOREIGN KEY (account_id) REFERENCES Account(account_id) ON DELETE CASCADE; -- Khóa ngoại xóa cascade đến Account
ALTER TABLE Job ADD CONSTRAINT FK_Job_company_id FOREIGN KEY (company_id) REFERENCES Company(company_id); -- Khóa ngoại đến Company
ALTER TABLE Job ADD CONSTRAINT FK_Job_salary_id FOREIGN KEY (salary_id) REFERENCES SalaryRange(salary_id); -- Khóa ngoại đến SalaryRange
ALTER TABLE Job ADD CONSTRAINT FK_Job_industry_id FOREIGN KEY (industry_id) REFERENCES Industry(industry_id); -- Khóa ngoại đến Industry
ALTER TABLE Job ADD CONSTRAINT FK_Job_location_id FOREIGN KEY (location_id) REFERENCES Location(location_id); -- Khóa ngoại đến Location
ALTER TABLE Job ADD CONSTRAINT FK_Job_experience_id FOREIGN KEY (experience_id) REFERENCES ExperienceLevel(exp_id); -- Khóa ngoại đến ExperienceLevel
ALTER TABLE Job ADD CONSTRAINT FK_Job_created_by FOREIGN KEY (created_by) REFERENCES Account(account_id); -- Khóa ngoại đến Account (người tạo)
ALTER TABLE Application ADD CONSTRAINT FK_Application_job_id FOREIGN KEY (job_id) REFERENCES Job(job_id) ON DELETE CASCADE; -- Khóa ngoại xóa cascade đến Job
ALTER TABLE Application ADD CONSTRAINT FK_Application_candidate_id FOREIGN KEY (candidate_id) REFERENCES Account(account_id) ON DELETE CASCADE; -- Khóa ngoại xóa cascade đến Account
ALTER TABLE CandidateProfile ADD CONSTRAINT FK_CandidateProfile_account_id FOREIGN KEY (account_id) REFERENCES Account(account_id) ON DELETE CASCADE; -- Khóa ngoại xóa cascade đến Account
ALTER TABLE Notification ADD CONSTRAINT FK_Notification_account_id FOREIGN KEY (account_id) REFERENCES Account(account_id); -- Khóa ngoại đến Account
ALTER TABLE CompanyJobHistory ADD CONSTRAINT FK_CompanyJobHistory_company_id FOREIGN KEY (company_id) REFERENCES Company(company_id); -- Khóa ngoại đến Company

ALTER TABLE Role ADD CONSTRAINT UQ_Role_role_name UNIQUE (role_name); -- Tên vai trò là duy nhất
ALTER TABLE Account ADD CONSTRAINT UQ_Account_username UNIQUE (username); -- Tên đăng nhập là duy nhất
ALTER TABLE Account ADD CONSTRAINT UQ_Account_email UNIQUE (email); -- Email là duy nhất
ALTER TABLE Industry ADD CONSTRAINT UQ_Industry_name UNIQUE (name); -- Tên ngành nghề là duy nhất
ALTER TABLE SalaryRange ADD CONSTRAINT UQ_SalaryRange_label UNIQUE (label); -- Nhãn mức lương là duy nhất
ALTER TABLE ExperienceLevel ADD CONSTRAINT UQ_ExperienceLevel_label UNIQUE (label); -- Nhãn kinh nghiệm là duy nhất

ALTER TABLE Account ADD CONSTRAINT DF_Account_account_id DEFAULT NEWID() FOR account_id; -- Mặc định tạo GUID mới
ALTER TABLE Account ADD CONSTRAINT DF_Account_is_active DEFAULT 1 FOR is_active; -- Mặc định tài khoản hoạt động
ALTER TABLE Account ADD CONSTRAINT DF_Account_is_locked DEFAULT 0 FOR is_locked; -- Mặc định tài khoản không bị khóa
ALTER TABLE Account ADD CONSTRAINT DF_Account_created_at DEFAULT SYSUTCDATETIME() FOR created_at; -- Mặc định thời gian tạo UTC
ALTER TABLE Account ADD CONSTRAINT DF_Account_is_deleted DEFAULT 0 FOR is_deleted; -- Mặc định chưa xóa 

ALTER TABLE Company ADD CONSTRAINT DF_Company_company_id DEFAULT NEWID() FOR company_id; -- Mặc định tạo GUID mới
ALTER TABLE Company ADD CONSTRAINT DF_Company_is_verified DEFAULT 0 FOR is_verified; -- Mặc định chưa xác minh
ALTER TABLE Company ADD CONSTRAINT DF_Company_created_at DEFAULT SYSUTCDATETIME() FOR created_at; -- Mặc định thời gian tạo UTC
ALTER TABLE Company ADD CONSTRAINT DF_Company_is_deleted DEFAULT 0 FOR is_deleted; -- Mặc định chưa xóa 

ALTER TABLE Industry ADD CONSTRAINT DF_Industry_is_deleted DEFAULT 0 FOR is_deleted; -- Mặc định chưa xóa 
ALTER TABLE SalaryRange ADD CONSTRAINT DF_SalaryRange_is_deleted DEFAULT 0 FOR is_deleted; -- Mặc định chưa xóa
ALTER TABLE Location ADD CONSTRAINT DF_Location_is_deleted DEFAULT 0 FOR is_deleted; -- Mặc định chưa xóa 
ALTER TABLE ExperienceLevel ADD CONSTRAINT DF_ExperienceLevel_is_deleted DEFAULT 0 FOR is_deleted; -- Mặc định chưa xóa 

ALTER TABLE Job ADD CONSTRAINT DF_Job_job_id DEFAULT NEWID() FOR job_id; -- Mặc định tạo GUID mới
ALTER TABLE Job ADD CONSTRAINT DF_Job_created_at DEFAULT SYSUTCDATETIME() FOR created_at; -- Mặc định thời gian tạo UTC
ALTER TABLE Job ADD CONSTRAINT DF_Job_view_count DEFAULT 0 FOR view_count; -- Mặc định lượt xem = 0
ALTER TABLE Job ADD CONSTRAINT DF_Job_status DEFAULT 0 FOR status; -- Mặc định trạng thái nháp
ALTER TABLE Job ADD CONSTRAINT DF_Job_is_deleted DEFAULT 0 FOR is_deleted; -- Mặc định chưa xóa 

ALTER TABLE Application ADD CONSTRAINT DF_Application_application_id DEFAULT NEWID() FOR application_id; -- Mặc định tạo GUID mới
ALTER TABLE Application ADD CONSTRAINT DF_Application_applied_at DEFAULT SYSUTCDATETIME() FOR applied_at; -- Mặc định thời gian ứng tuyển UTC
ALTER TABLE Application ADD CONSTRAINT DF_Application_status DEFAULT 0 FOR status; -- Mặc định trạng thái chờ xem
ALTER TABLE Application ADD CONSTRAINT DF_Application_is_deleted DEFAULT 0 FOR is_deleted; -- Mặc định chưa xóa 

ALTER TABLE CandidateProfile ADD CONSTRAINT DF_CandidateProfile_profile_id DEFAULT NEWID() FOR profile_id; -- Mặc định tạo GUID mới
ALTER TABLE CandidateProfile ADD CONSTRAINT DF_CandidateProfile_is_default_cv DEFAULT 0 FOR is_default_cv; -- Mặc định không phải CV chính
ALTER TABLE CandidateProfile ADD CONSTRAINT DF_CandidateProfile_created_at DEFAULT SYSUTCDATETIME() FOR created_at; -- Mặc định thời gian tạo UTC
ALTER TABLE CandidateProfile ADD CONSTRAINT DF_CandidateProfile_is_deleted DEFAULT 0 FOR is_deleted; -- Mặc định chưa xóa 

ALTER TABLE Notification ADD CONSTRAINT DF_Notification_notification_id DEFAULT NEWID() FOR notification_id; -- Mặc định tạo GUID mới
ALTER TABLE Notification ADD CONSTRAINT DF_Notification_is_read DEFAULT 0 FOR is_read; -- Mặc định chưa đọc
ALTER TABLE Notification ADD CONSTRAINT DF_Notification_created_at DEFAULT SYSUTCDATETIME() FOR created_at; -- Mặc định thời gian tạo UTC
ALTER TABLE Notification ADD CONSTRAINT DF_Notification_is_deleted DEFAULT 0 FOR is_deleted; -- Mặc định chưa xóa 

ALTER TABLE AuditLog ADD CONSTRAINT DF_AuditLog_created_at DEFAULT SYSUTCDATETIME() FOR created_at; -- Mặc định thời gian tạo UTC
ALTER TABLE CompanyJobHistory ADD CONSTRAINT DF_CompanyJobHistory_created_at DEFAULT SYSUTCDATETIME() FOR created_at; -- Mặc định thời gian tạo UTC

-- 1. Bảng Role
INSERT INTO Role (role_id, role_name) 
VALUES 
(1, 'Admin'),
(2, 'Employer'),
(3, 'Candidate');

-- 2. Bảng Account:
--  Mật khẩu theo role_id:
--- role_id = 1 → Admin123
--- role_id = 2 → Employer123
--- role_id = 3 → Candidate123
INSERT INTO Account (username, email, password_hash, role_id) 
VALUES 
('admin','admin@jobportal.com','$2a$12$O//RXMnwQM/YqWPx.yT5au9J.pAAA3tzi0fVQfOUng3kKxhSYicu2',1),
('fpt_hr','hr@fpt.vn','$2a$12$SJt.sTVy386Y2YhsohW4O.2SzfeP4OAYcKlrEEjeHS9/2Ae//GoRK',2),
('vng_recruit','recruit@vng.com','$2a$12$SJt.sTVy386Y2YhsohW4O.2SzfeP4OAYcKlrEEjeHS9/2Ae//GoRK',2),
('vintech_hr','hr@vintech.vn','$2a$12$SJt.sTVy386Y2YhsohW4O.2SzfeP4OAYcKlrEEjeHS9/2Ae//GoRK',2),
('shopee_vn','career@shopee.vn','$2a$12$SJt.sTVy386Y2YhsohW4O.2SzfeP4OAYcKlrEEjeHS9/2Ae//GoRK',2),
('tiki_corp','tuyendung@tiki.vn','$2a$12$SJt.sTVy386Y2YhsohW4O.2SzfeP4OAYcKlrEEjeHS9/2Ae//GoRK',2),
('nguyenvana','nguyenvana@gmail.com','$2a$12$1bj/n.eUUwlsUX6X7qhRDeIf7Ougrp5bfqpJUVsw4ej8RmjKm4UPm',3),
('tranthib','tranthib@gmail.com','$2a$12$1bj/n.eUUwlsUX6X7qhRDeIf7Ougrp5bfqpJUVsw4ej8RmjKm4UPm',3),
('levanc','levanc@yahoo.com','$2a$12$1bj/n.eUUwlsUX6X7qhRDeIf7Ougrp5bfqpJUVsw4ej8RmjKm4UPm',3),
('phamduyd','phamduyd@gmail.com','$2a$12$1bj/n.eUUwlsUX6X7qhRDeIf7Ougrp5bfqpJUVsw4ej8RmjKm4UPm',3),
('hovanthe','hovanthe90@gmail.com','$2a$12$1bj/n.eUUwlsUX6X7qhRDeIf7Ougrp5bfqpJUVsw4ej8RmjKm4UPm',3);

-- 3. Bảng Company
INSERT INTO Company (account_id, company_name, tax_code, website, phone, address, logo_url, is_verified)
VALUES 
((SELECT account_id FROM Account WHERE username='fpt_hr'), N'FPT Software','0123456789','https://fpt_hr.com','02412345678',N'Hà Nội / TP.HCM','fpt.jpg',1),
((SELECT account_id FROM Account WHERE username='vng_recruit'), N'VNG Corporation','0123456789','https://vng_recruit.com','02412345678',N'Hà Nội / TP.HCM','vng.jpg',1),
((SELECT account_id FROM Account WHERE username='vintech_hr'), N'Vintech Group','0123456789','https://vintech_hr.com','02412345678',N'Hà Nội / TP.HCM','vintech.png',1),
((SELECT account_id FROM Account WHERE username='shopee_vn'), N'Shopee Việt Nam','0123456789','https://shopee_vn.com','02412345678',N'Hà Nội / TP.HCM','shopee.jpg',1),
((SELECT account_id FROM Account WHERE username='tiki_corp'), N'Tiki Corporation','0123456789','https://tiki_corp.com','02412345678',N'Hà Nội / TP.HCM','tiki.png',1);

-- 4. Bảng CandidateProfile
INSERT INTO CandidateProfile (account_id, full_name, phone, avatar_url, headline, summary, is_default_cv)
VALUES 
((SELECT account_id FROM Account WHERE username='nguyenvana'), N'Nguyễn Văn An','0901000001','https://avatar.example.com/nguyenvana.jpg',N'Lập trình viên .NET / Fullstack / ReactJS',N'Ứng viên nhiệt huyết, có 2 năm kinh nghiệm...',1),
((SELECT account_id FROM Account WHERE username='tranthib'), N'Trần Thị Bích','0901000002','https://avatar.example.com/tranthib.jpg',N'Lập trình viên .NET / Fullstack / ReactJS',N'Ứng viên nhiệt huyết, có 2 năm kinh nghiệm...',1),
((SELECT account_id FROM Account WHERE username='levanc'), N'Lê Văn Cường','0901000003','https://avatar.example.com/levanc.jpg',N'Lập trình viên .NET / Fullstack / ReactJS',N'Ứng viên nhiệt huyết, có 2 năm kinh nghiệm...',1),
((SELECT account_id FROM Account WHERE username='phamduyd'), N'Phạm Duy Đức','0901000004','https://avatar.example.com/phamduyd.jpg',N'Lập trình viên .NET / Fullstack / ReactJS',N'Ứng viên nhiệt huyết, có 2 năm kinh nghiệm...',1),
((SELECT account_id FROM Account WHERE username='hovanthe'), N'Hồ Văn Thế','0901000005','https://avatar.example.com/hovanthe.jpg',N'Lập trình viên .NET / Fullstack / ReactJS',N'Ứng viên nhiệt huyết, có 2 năm kinh nghiệm...',1);

-- 5. Bảng Industry
INSERT INTO Industry (name, slug) 
VALUES 
(N'Công nghệ thông tin','it'),
(N'Kinh doanh - Bán hàng','sales'),
(N'Marketing - Quảng cáo','marketing'),
(N'Tài chính - Kế toán','finance'),
(N'Nhân sự - Hành chính','hr');

-- 6. Bảng SalaryRange
INSERT INTO SalaryRange (label, min_amount, max_amount)
VALUES
(N'Dưới 10 triệu',NULL,10000000),
(N'10 - 15 triệu',10000000,15000000),
(N'15 - 25 triệu',15000000,25000000),
(N'25 - 40 triệu',25000000,40000000),
(N'Thương lượng',NULL,NULL);

-- 7. Bảng Location
INSERT INTO Location (province, city)
VALUES
(N'TP. Hồ Chí Minh',N'TP. Hồ Chí Minh'),
(N'Hà Nội',N'Hà Nội'),
(N'Đà Nẵng',N'Đà Nẵng'),
(N'Bình Dương',N'Bình Dương'),
(N'Cần Thơ',N'Cần Thơ');

-- 8. Bảng ExperienceLevel
INSERT INTO ExperienceLevel (label)
VALUES
('Fresher (<1 năm)'),
('1-2 năm'),
('3-5 năm'),
('Trên 5 năm'),
('Quản lý');

-- 9. Bảng Job
INSERT INTO Job (company_id, title, description, requirements, salary_id, industry_id, location_id, experience_id, employment_type, created_by, posted_at, expires_at, status)
VALUES
((SELECT company_id FROM Company WHERE company_name=N'FPT Software'), N'Senior .NET Developer (ASP.NET Core)', N'Chúng tôi đang tìm kiếm ứng viên xuất sắc...', N'- Tốt nghiệp ĐH chính quy'+CHAR(10)+'- Kinh nghiệm 2+ năm...',3,1,1,3,'Full-time',(SELECT account_id FROM Account WHERE username='fpt_hr'), DATEADD(DAY,-10,SYSUTCDATETIME()), DATEADD(MONTH,2,SYSUTCDATETIME()),2),
((SELECT company_id FROM Company WHERE company_name=N'VNG Corporation'), N'Frontend ReactJS + TypeScript', N'Chúng tôi đang tìm kiếm ứng viên xuất sắc...', N'- Tốt nghiệp ĐH chính quy'+CHAR(10)+'- Kinh nghiệm 2+ năm...',3,1,1,3,'Full-time',(SELECT account_id FROM Account WHERE username='vng_recruit'), DATEADD(DAY,-10,SYSUTCDATETIME()), DATEADD(MONTH,2,SYSUTCDATETIME()),2),
((SELECT company_id FROM Company WHERE company_name=N'Vintech Group'), N'Java Spring Boot Engineer', N'Chúng tôi đang tìm kiếm ứng viên xuất sắc...', N'- Tốt nghiệp ĐH chính quy'+CHAR(10)+'- Kinh nghiệm 2+ năm...',3,1,1,3,'Full-time',(SELECT account_id FROM Account WHERE username='vintech_hr'), DATEADD(DAY,-10,SYSUTCDATETIME()), DATEADD(MONTH,2,SYSUTCDATETIME()),2),
((SELECT company_id FROM Company WHERE company_name=N'Shopee Việt Nam'), N'Business Analyst (BA)', N'Chúng tôi đang tìm kiếm ứng viên xuất sắc...', N'- Tốt nghiệp ĐH chính quy'+CHAR(10)+'- Kinh nghiệm 2+ năm...',3,1,1,3,'Full-time',(SELECT account_id FROM Account WHERE username='shopee_vn'), DATEADD(DAY,-10,SYSUTCDATETIME()), DATEADD(MONTH,2,SYSUTCDATETIME()),2),
((SELECT company_id FROM Company WHERE company_name=N'Tiki Corporation'), N'Data Analyst (SQL + Python)', N'Chúng tôi đang tìm kiếm ứng viên xuất sắc...', N'- Tốt nghiệp ĐH chính quy'+CHAR(10)+'- Kinh nghiệm 2+ năm...',3,1,1,3,'Full-time',(SELECT account_id FROM Account WHERE username='tiki_corp'), DATEADD(DAY,-10,SYSUTCDATETIME()), DATEADD(MONTH,2,SYSUTCDATETIME()),2);

-- 10. Bảng Application
INSERT INTO Application (job_id, candidate_id, cv_url, cover_letter, status)
VALUES
((SELECT job_id FROM Job WHERE title=N'Senior .NET Developer (ASP.NET Core)'), (SELECT account_id FROM Account WHERE username='nguyenvana'), 'https://cv.example.com/cv_1.pdf', N'Kính gửi Quý công ty, em rất mong được làm việc...', 0),
((SELECT job_id FROM Job WHERE title=N'Senior .NET Developer (ASP.NET Core)'), (SELECT account_id FROM Account WHERE username='tranthib'), 'https://cv.example.com/cv_2.pdf', N'Kính gửi Quý công ty, em rất mong được làm việc...', 1),
((SELECT job_id FROM Job WHERE title=N'Senior .NET Developer (ASP.NET Core)'), (SELECT account_id FROM Account WHERE username='levanc'), 'https://cv.example.com/cv_3.pdf', N'Kính gửi Quý công ty, em rất mong được làm việc...', 2),
((SELECT job_id FROM Job WHERE title=N'Senior .NET Developer (ASP.NET Core)'), (SELECT account_id FROM Account WHERE username='phamduyd'), 'https://cv.example.com/cv_4.pdf', N'Kính gửi Quý công ty, em rất mong được làm việc...', 3),
((SELECT job_id FROM Job WHERE title=N'Frontend ReactJS + TypeScript'), (SELECT account_id FROM Account WHERE username='nguyenvana'), 'https://cv.example.com/cv_5.pdf', N'Kính gửi Quý công ty, em rất mong được làm việc...', 0),
((SELECT job_id FROM Job WHERE title=N'Frontend ReactJS + TypeScript'), (SELECT account_id FROM Account WHERE username='tranthib'), 'https://cv.example.com/cv_6.pdf', N'Kính gửi Quý công ty, em rất mong được làm việc...', 1),
((SELECT job_id FROM Job WHERE title=N'Frontend ReactJS + TypeScript'), (SELECT account_id FROM Account WHERE username='hovanthe'), 'https://cv.example.com/cv_7.pdf', N'Kính gửi Quý công ty, em rất mong được làm việc...', 2),
((SELECT job_id FROM Job WHERE title=N'Java Spring Boot Engineer'), (SELECT account_id FROM Account WHERE username='levanc'), 'https://cv.example.com/cv_8.pdf', N'Kính gửi Quý công ty, em rất mong được làm việc...', 0),
((SELECT job_id FROM Job WHERE title=N'Java Spring Boot Engineer'), (SELECT account_id FROM Account WHERE username='phamduyd'), 'https://cv.example.com/cv_9.pdf', N'Kính gửi Quý công ty, em rất mong được làm việc...', 1),
((SELECT job_id FROM Job WHERE title=N'Business Analyst (BA)'), (SELECT account_id FROM Account WHERE username='nguyenvana'), 'https://cv.example.com/cv_10.pdf', N'Kính gửi Quý công ty, em rất mong được làm việc...', 2);

-- 11. Bảng Notification
INSERT INTO Notification (account_id, title, body, url)
VALUES
((SELECT account_id FROM Account WHERE username='admin'), N'Chào mừng bạn đến với JobPortal!', N'Chúc bạn tìm được công việc mơ ước.', '/dashboard'),
((SELECT account_id FROM Account WHERE username='fpt_hr'), N'Chào mừng bạn đến với JobPortal!', N'Chúc bạn tìm được công việc mơ ước.', '/dashboard'),
((SELECT account_id FROM Account WHERE username='nguyenvana'), N'Chào mừng bạn đến với JobPortal!', N'Chúc bạn tìm được công việc mơ ước.', '/dashboard'),
((SELECT account_id FROM Account WHERE username='tranthib'), N'Chào mừng bạn đến với JobPortal!', N'Chúc bạn tìm được công việc mơ ước.', '/dashboard'),
((SELECT account_id FROM Account WHERE username='levanc'), N'Chào mừng bạn đến với JobPortal!', N'Chúc bạn tìm được công việc mơ ước.', '/dashboard');

-- 12. Bảng AuditLog
INSERT INTO AuditLog (actor_account_id, action_type, target_type, target_id, detail)
VALUES
((SELECT account_id FROM Account WHERE username='admin'),'APPROVE_JOB','Job',(SELECT CAST(job_id AS NVARCHAR(100)) FROM Job WHERE title=N'Senior .NET Developer (ASP.NET Core)'), N'Admin đã duyệt tin tuyển dụng'),
((SELECT account_id FROM Account WHERE username='admin'),'VERIFY_COMPANY','Company',(SELECT CAST(company_id AS NVARCHAR(100)) FROM Company WHERE company_name=N'FPT Software'), N'Admin đã xác minh công ty'),
((SELECT account_id FROM Account WHERE username='admin'),'LOCK_ACCOUNT','Account',(SELECT CAST(account_id AS NVARCHAR(100)) FROM Account WHERE username='nguyenvana'), N'Admin đã khóa tài khoản'),
((SELECT account_id FROM Account WHERE username='admin'),'APPROVE_JOB','Job',(SELECT CAST(job_id AS NVARCHAR(100)) FROM Job WHERE title=N'Frontend ReactJS + TypeScript'), N'Admin đã duyệt tin tuyển dụng'),
((SELECT account_id FROM Account WHERE username='admin'),'VERIFY_COMPANY','Company',(SELECT CAST(company_id AS NVARCHAR(100)) FROM Company WHERE company_name=N'VNG Corporation'), N'Admin đã xác minh công ty');

-- 13. Bảng CompanyJobHistory
INSERT INTO CompanyJobHistory (company_id, job_id, event_type, event_detail)
VALUES
((SELECT company_id FROM Company WHERE company_name=N'FPT Software'), (SELECT job_id FROM Job WHERE title=N'Senior .NET Developer (ASP.NET Core)'), 'POST', N'Đăng tin thành công và đã được duyệt'),
((SELECT company_id FROM Company WHERE company_name=N'VNG Corporation'), (SELECT job_id FROM Job WHERE title=N'Frontend ReactJS + TypeScript'), 'POST', N'Đăng tin thành công và đã được duyệt'),
((SELECT company_id FROM Company WHERE company_name=N'Vintech Group'), (SELECT job_id FROM Job WHERE title=N'Java Spring Boot Engineer'), 'POST', N'Đăng tin thành công và đã được duyệt'),
((SELECT company_id FROM Company WHERE company_name=N'Shopee Việt Nam'), (SELECT job_id FROM Job WHERE title=N'Business Analyst (BA)'), 'POST', N'Đăng tin thành công và đã được duyệt'),
((SELECT company_id FROM Company WHERE company_name=N'Tiki Corporation'), (SELECT job_id FROM Job WHERE title=N'Data Analyst (SQL + Python)'), 'POST', N'Đăng tin thành công và đã được duyệt');

-- =============================================================
-- 1. THỦ TỤC ĐĂNG KÝ 
-- =============================================================
CREATE OR ALTER PROCEDURE usp_RegisterAccount
    @username       NVARCHAR(100),
    @email          NVARCHAR(255),
    @password_hash  NVARCHAR(512),      -- ĐÃ HASH từ C# (BCrypt)
    @role_name      NVARCHAR(50),       -- 'Employer' hoặc 'Candidate'
    @full_name      NVARCHAR(255) = NULL,
    @company_name   NVARCHAR(255) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

        -- Kiểm tra trùng username/email
        IF EXISTS (SELECT 1 FROM Account WHERE username = @username OR email = @email)
            THROW 50001, 'Username hoặc email đã tồn tại!', 1;

        DECLARE @role_id TINYINT = (SELECT role_id FROM Role WHERE role_name = @role_name);
        IF @role_id IS NULL
            THROW 50002, 'Role không hợp lệ!', 1;

        IF @role_id NOT IN (2,3)
            THROW 50002, 'Chỉ hỗ trợ đăng ký Employer hoặc Candidate!', 1;

        DECLARE @new_account_id UNIQUEIDENTIFIER = NEWID();

        -- Tạo tài khoản
        INSERT INTO Account (account_id, username, email, password_hash, role_id, created_at)
        VALUES (@new_account_id, @username, @email, @password_hash, @role_id, SYSUTCDATETIME());

        -- Employer → tạo Company (chưa verified)
        IF @role_id = 2
        BEGIN
            IF @company_name IS NULL OR LTRIM(RTRIM(@company_name)) = ''
                THROW 50003, 'Employer phải cung cấp tên công ty!', 1;

            INSERT INTO Company (account_id, company_name, is_verified, created_at)
            VALUES (@new_account_id, @company_name, 0, SYSUTCDATETIME());
        END

        -- Candidate → tạo profile mặc định
        IF @role_id = 3
        BEGIN
            INSERT INTO CandidateProfile (account_id, full_name, is_default_cv, created_at)
            VALUES (@new_account_id, @full_name, 1, SYSUTCDATETIME());
        END

        COMMIT TRANSACTION;
        SELECT 'Đăng ký thành công!' AS Message, @new_account_id AS account_id;

    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO
-------------------------
-- TEST 1: Đăng ký Candidate
EXEC usp_RegisterAccount
    @username = 'new_candidate_01',
    @email = 'candidate01@gmail.com',
    @password_hash = '$2a$12$Y3chJrqsU7cbUAgiUyUfUub/3VAd.oJXuX31qBtUs8fDMJ.9X69BW', -- BCrypt hash của 'Password123'
    @role_name = 'Candidate',
    @full_name = N'Trần Văn Candidate';

-- TEST 2: Đăng ký Employer
EXEC usp_RegisterAccount
    @username = 'new_employer_01',
    @email = 'employer01@company.com',
    @password_hash = '$2a$12$bb90Co6k24ZJsPYrwtijbuY1hCke355Jyz5ddaX2Y2jwiI8h07w.W', -- BCrypt hash của 'Company123'
    @role_name = 'Employer',
    @company_name = N'Công ty TNHH New Employer';
----------------------------------
	DELETE FROM Account 
WHERE username IN ('new_candidate_01', 'new_employer_01');
-- =============================================================
-- 2. THỦ TỤC ĐĂNG NHẬP (chỉ so sánh chuỗi hash – verify ở C#)
-- =============================================================
CREATE OR ALTER PROCEDURE usp_Login
    @username_or_email NVARCHAR(255)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @account_id   UNIQUEIDENTIFIER;
    DECLARE @stored_hash  NVARCHAR(512);
    DECLARE @role_id      TINYINT;
    DECLARE @is_active    BIT;
    DECLARE @is_locked    BIT;

    SELECT 
        @account_id = account_id,
        @stored_hash = password_hash,
        @role_id = role_id,
        @is_active = is_active,
        @is_locked = is_locked
    FROM Account
    WHERE (username = @username_or_email OR email = @username_or_email)
      AND is_deleted = 0;

    IF @account_id IS NULL
        THROW 50010, 'Tài khoản không tồn tại hoặc đã bị xóa!', 1;

    IF @is_locked = 1
        THROW 50011, 'Tài khoản đã bị khóa!', 1;

    IF @is_active = 0
        THROW 50012, 'Tài khoản chưa được kích hoạt!', 1;

    UPDATE Account SET last_login_at = SYSUTCDATETIME() WHERE account_id = @account_id;

    SELECT 
        a.account_id,
        a.username,
        a.email,
        r.role_name,
        a.role_id,
        a.password_hash AS stored_password_hash
    FROM Account a
    JOIN Role r ON a.role_id = r.role_id
    WHERE a.account_id = @account_id;
END;
GO
--------


-- =============================================================
-- 3. THỦ TỤC ĐỔI MẬT KHẨU
-- =============================================================
CREATE OR ALTER PROCEDURE usp_ChangePassword
    @account_id     UNIQUEIDENTIFIER,
    @new_password_hash NVARCHAR(512)  
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

        UPDATE Account
        SET password_hash = @new_password_hash,
            updated_at = SYSUTCDATETIME()
        WHERE account_id = @account_id AND is_deleted = 0;

        IF @@ROWCOUNT = 0
            THROW 50020, 'Tài khoản không tồn tại!', 1;

        COMMIT TRANSACTION;
        SELECT 'Đổi mật khẩu thành công!' AS Message;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK;
        THROW;
    END CATCH
END;
GO

-- =============================================================
-- 4. TRIGGER AUDIT 
-- =============================================================
CREATE OR ALTER TRIGGER tr_Account_LockUnlock_Audit
ON Account
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF UPDATE(is_locked) OR UPDATE(is_active)
    BEGIN
        INSERT INTO AuditLog (actor_account_id, action_type, target_type, target_id, detail, created_at)
        SELECT
            NULL,
            CASE
                WHEN i.is_locked = 1 AND ISNULL(d.is_locked,0) = 0 THEN 'LOCK_ACCOUNT'
                WHEN i.is_locked = 0 AND ISNULL(d.is_locked,1) = 1 THEN 'UNLOCK_ACCOUNT'
                WHEN i.is_active = 0 AND ISNULL(d.is_active,1) = 1 THEN 'DEACTIVATE_ACCOUNT'
                WHEN i.is_active = 1 AND ISNULL(d.is_active,0) = 0 THEN 'ACTIVATE_ACCOUNT'
            END,
            'Account',
            CAST(i.account_id AS NVARCHAR(100)),
            CONCAT('Account ', i.username, ' (', i.email, ') status changed'),
            SYSUTCDATETIME()
        FROM inserted i
        LEFT JOIN deleted d ON i.account_id = d.account_id
        WHERE (i.is_locked <> ISNULL(d.is_locked,0)) OR (i.is_active <> ISNULL(d.is_active,1));
    END
END;
GO
/********************************************************************
   I. QUẢN LÝ TÀI KHOẢN (Admin)
********************************************************************/

-- 1. Xem danh sách tài khoản (có filter role, trạng thái)
CREATE OR ALTER PROCEDURE usp_Admin_GetAccounts
    @role_id    TINYINT = NULL,
    @is_locked  BIT = NULL,
    @is_active  BIT = NULL,
    @search     NVARCHAR(100) = NULL,
    @page       INT = 1,
    @pageSize   INT = 20
AS
BEGIN
    SET NOCOUNT ON;
    SELECT 
        a.account_id,
        a.username,
        a.email,
        r.role_name,
        a.is_active,
        a.is_locked,
        a.created_at,
        a.last_login_at,
        cp.full_name AS candidate_name,
        c.company_name
    FROM Account a
    JOIN Role r ON a.role_id = r.role_id
    LEFT JOIN Company c ON a.account_id = c.account_id AND c.is_deleted = 0
    LEFT JOIN CandidateProfile cp ON a.account_id = cp.account_id AND cp.is_deleted = 0
    WHERE a.is_deleted = 0
      AND (@role_id IS NULL OR a.role_id = @role_id)
      AND (@is_locked IS NULL OR a.is_locked = @is_locked)
      AND (@is_active IS NULL OR a.is_active = @is_active)
      AND (@search IS NULL OR a.username LIKE '%' + @search + '%' OR a.email LIKE '%' + @search + '%')
    ORDER BY a.created_at DESC
    OFFSET (@page-1)*@pageSize ROWS FETCH NEXT @pageSize ROWS ONLY;
END;
GO

-- 2. Khóa / Mở khóa tài khoản
CREATE OR ALTER PROCEDURE usp_Admin_LockUnlockAccount
    @admin_account_id UNIQUEIDENTIFIER,
    @target_account_id UNIQUEIDENTIFIER,
    @lock BIT, -- 1 = khóa, 0 = mở khóa
    @reason NVARCHAR(500) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRAN;
    UPDATE Account 
    SET is_locked = @lock, updated_at = SYSUTCDATETIME()
    WHERE account_id = @target_account_id;

    INSERT INTO AuditLog(actor_account_id, action_type, target_type, target_id, detail)
    VALUES(@admin_account_id, 
           CASE WHEN @lock = 1 THEN 'LOCK_ACCOUNT' ELSE 'UNLOCK_ACCOUNT' END,
           'Account', CAST(@target_account_id AS NVARCHAR(100)), @reason);
    COMMIT;
END;
GO

-- 3. Kích hoạt / Vô hiệu hóa tài khoản
CREATE OR ALTER PROCEDURE usp_Admin_ActivateAccount
    @admin_account_id UNIQUEIDENTIFIER,
    @target_account_id UNIQUEIDENTIFIER,
    @activate BIT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRAN;
    UPDATE Account SET is_active = @activate WHERE account_id = @target_account_id;

    INSERT INTO AuditLog(actor_account_id, action_type, target_type, target_id, detail)
    VALUES(@admin_account_id, 
           CASE WHEN @activate = 1 THEN 'ACTIVATE_ACCOUNT' ELSE 'DEACTIVATE_ACCOUNT' END,
           'Account', CAST(@target_account_id AS NVARCHAR(100)), NULL);
    COMMIT;
END;
GO

/********************************************************************
   II. QUẢN LÝ TIN TUYỂN DỤNG (Admin)
********************************************************************/

-- 1. Lấy danh sách tin cần duyệt / tất cả tin
CREATE OR ALTER PROCEDURE usp_Admin_GetJobs
    @status SMALLINT = NULL, -- NULL = tất cả, 1 = chờ duyệt
    @page INT = 1,
    @pageSize INT = 20
AS
BEGIN
    SELECT 
        j.job_id,
        j.title,
        c.company_name,
        a.username AS posted_by,
        j.status,
        j.created_at,
        j.posted_at,
        j.view_count
    FROM Job j
    JOIN Company c ON j.company_id = c.company_id
    JOIN Account a ON j.created_by = a.account_id
    WHERE j.is_deleted = 0
      AND (@status IS NULL OR j.status = @status)
    ORDER BY j.created_at DESC
    OFFSET (@page-1)*@pageSize ROWS FETCH NEXT @pageSize ROWS ONLY;
END;
GO

-- 2. Duyệt tin tuyển dụng
CREATE OR ALTER PROCEDURE usp_Admin_ApproveJob
    @admin_account_id UNIQUEIDENTIFIER,
    @job_id UNIQUEIDENTIFIER
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRAN;

    UPDATE Job 
    SET status = 2, -- Approved
        posted_at = SYSUTCDATETIME(),
        updated_at = SYSUTCDATETIME()
    WHERE job_id = @job_id AND status = 1;

    -- Ghi audit + history
    INSERT INTO AuditLog(actor_account_id, action_type, target_type, target_id, detail)
    VALUES(@admin_account_id, 'APPROVE_JOB', 'Job', CAST(@job_id AS NVARCHAR(100)), NULL);

    INSERT INTO CompanyJobHistory(company_id, job_id, event_type, event_detail)
    SELECT company_id, @job_id, 'APPROVED', 'Tin được admin duyệt'
    FROM Job WHERE job_id = @job_id;

    -- Thông báo cho Employer
    INSERT INTO Notification(account_id, title, body, url, created_at)
    SELECT created_by, N'Tin tuyển dụng đã được duyệt', 
           N'Tin "' + title + '" đã được duyệt và hiển thị công khai.', 
           '/employer/jobs/' + CAST(@job_id AS NVARCHAR(50)), SYSUTCDATETIME()
    FROM Job WHERE job_id = @job_id;

    COMMIT;
END;
GO

-- 3. Từ chối tin tuyển dụng
CREATE OR ALTER PROCEDURE usp_Admin_RejectJob
    @admin_account_id UNIQUEIDENTIFIER,
    @job_id UNIQUEIDENTIFIER,
    @reject_reason NVARCHAR(1000)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRAN;

    UPDATE Job 
    SET status = 3, -- Rejected
        reject_reason = @reject_reason,
        updated_at = SYSUTCDATETIME()
    WHERE job_id = @job_id;

    INSERT INTO AuditLog(actor_account_id, action_type, target_type, target_id, detail)
    VALUES(@admin_account_id, 'REJECT_JOB', 'Job', CAST(@job_id AS NVARCHAR(100)), @reject_reason);

    INSERT INTO CompanyJobHistory(company_id, job_id, event_type, event_detail)
    SELECT company_id, @job_id, 'REJECTED', @reject_reason
    FROM Job WHERE job_id = @job_id;

    -- Thông báo cho Employer
    INSERT INTO Notification(account_id, title, body, url, created_at)
    SELECT created_by, N'Tin tuyển dụng bị từ chối', 
           N'Tin "' + title + '" bị từ chối. Lý do: ' + @reject_reason, 
           '/employer/jobs/' + CAST(@job_id AS NVARCHAR(50)), SYSUTCDATETIME()
    FROM Job WHERE job_id = @job_id;

    COMMIT;
END;
GO

-- 4. Ẩn / Hiện tin (Hidden = 4)
CREATE OR ALTER PROCEDURE usp_Admin_HideShowJob
    @admin_account_id UNIQUEIDENTIFIER,
    @job_id UNIQUEIDENTIFIER,
    @hide BIT -- 1 = ẩn, 0 = hiện lại
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRAN;
    UPDATE Job 
    SET status = CASE WHEN @hide = 1 THEN 4 ELSE 2 END
    WHERE job_id = @job_id;

    INSERT INTO AuditLog(actor_account_id, action_type, target_type, target_id, detail)
    VALUES(@admin_account_id, 
           CASE WHEN @hide = 1 THEN 'HIDE_JOB' ELSE 'SHOW_JOB' END,
           'Job', CAST(@job_id AS NVARCHAR(100)), NULL);
    COMMIT;
END;
GO

/********************************************************************
   III. QUẢN LÝ NHÀ TUYỂN DỤNG (Company verification)
********************************************************************/

-- 1. Lấy danh sách công ty chờ duyệt / tất cả
CREATE OR ALTER PROCEDURE usp_Admin_GetCompanies
    @is_verified BIT = NULL,
    @page INT = 1,
    @pageSize INT = 20
AS
BEGIN
    SELECT 
        c.company_id,
        c.company_name,
        c.tax_code,
        c.website,
        c.phone,
        a.username,
        a.email,
        c.is_verified,
        c.created_at
    FROM Company c
    JOIN Account a ON c.account_id = a.account_id
    WHERE c.is_deleted = 0
      AND (@is_verified IS NULL OR c.is_verified = @is_verified)
    ORDER BY c.created_at DESC
    OFFSET (@page-1)*@pageSize ROWS FETCH NEXT @pageSize ROWS ONLY;
END;
GO

-- 2. Duyệt hồ sơ công ty
CREATE OR ALTER PROCEDURE usp_Admin_VerifyCompany
    @admin_account_id UNIQUEIDENTIFIER,
    @company_id UNIQUEIDENTIFIER,
    @verify BIT -- 1 = duyệt, 0 = hủy duyệt
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRAN;
    UPDATE Company SET is_verified = @verify WHERE company_id = @company_id;

    INSERT INTO AuditLog(actor_account_id, action_type, target_type, target_id, detail)
    VALUES(@admin_account_id, 
           CASE WHEN @verify = 1 THEN 'VERIFY_COMPANY' ELSE 'UNVERIFY_COMPANY' END,
           'Company', CAST(@company_id AS NVARCHAR(100)), NULL);
    COMMIT;
END;
GO

/********************************************************************
   IV. QUẢN LÝ DANH MỤC (Category)
********************************************************************/

-- 1. SalaryRange
CREATE OR ALTER PROCEDURE usp_Admin_ManageSalaryRange
    @salary_id INT = NULL,
    @label NVARCHAR(100),
    @min_amount INT = NULL,
    @max_amount INT = NULL,
    @action NVARCHAR(20) -- 'INSERT','UPDATE','DELETE' 
AS
BEGIN
    SET NOCOUNT ON;

    IF @action = 'INSERT'
    BEGIN
        INSERT INTO SalaryRange (label, min_amount, max_amount)
        VALUES (@label, @min_amount, @max_amount);
    END
    ELSE IF @action = 'UPDATE'
    BEGIN
        IF @salary_id IS NULL
            THROW 50000, 'salary_id không được NULL khi UPDATE', 1;

        UPDATE SalaryRange
        SET label = @label,
            min_amount = @min_amount,
            max_amount = @max_amount
        WHERE salary_id = @salary_id;
    END
    ELSE IF @action = 'DELETE'
    BEGIN
        IF @salary_id IS NULL
            THROW 50000, 'salary_id không được NULL khi DELETE', 1;

        UPDATE SalaryRange
        SET is_deleted = 1
        WHERE salary_id = @salary_id;
    END
    ELSE
        THROW 50000, 'Action không hợp lệ (INSERT/UPDATE/DELETE)', 1;
END;
GO

-- 2. ExperienceLevel
CREATE OR ALTER PROCEDURE usp_Admin_ManageExperienceLevel
    @exp_id INT = NULL,
    @label NVARCHAR(100),
    @action NVARCHAR(20) -- 'INSERT','UPDATE','DELETE'
AS
BEGIN
    SET NOCOUNT ON;

    IF @action = 'INSERT'
    BEGIN
        INSERT INTO ExperienceLevel (label)
        VALUES (@label);
    END
    ELSE IF @action = 'UPDATE'
    BEGIN
        IF @exp_id IS NULL
            THROW 50000, 'exp_id không được NULL khi UPDATE', 1;

        UPDATE ExperienceLevel
        SET label = @label
        WHERE exp_id = @exp_id;
    END
    ELSE IF @action = 'DELETE'
    BEGIN
        IF @exp_id IS NULL
            THROW 50000, 'exp_id không được NULL khi DELETE', 1;

        UPDATE ExperienceLevel
        SET is_deleted = 1
        WHERE exp_id = @exp_id;
    END
    ELSE
        THROW 50000, 'Action không hợp lệ (INSERT/UPDATE/DELETE)', 1;
END;
GO

-- 3. Location
CREATE OR ALTER PROCEDURE usp_Admin_ManageLocation
    @location_id INT = NULL,
    @province NVARCHAR(200),
    @city NVARCHAR(200) = NULL,
    @action NVARCHAR(20) -- 'INSERT','UPDATE','DELETE'
AS
BEGIN
    SET NOCOUNT ON;

    IF @action = 'INSERT'
    BEGIN
        INSERT INTO Location (province, city)
        VALUES (@province, @city);
    END
    ELSE IF @action = 'UPDATE'
    BEGIN
        IF @location_id IS NULL
            THROW 50000, 'location_id không được NULL khi UPDATE', 1;

        UPDATE Location
        SET province = @province,
            city = @city
        WHERE location_id = @location_id;
    END
    ELSE IF @action = 'DELETE'
    BEGIN
        IF @location_id IS NULL
            THROW 50000, 'location_id không được NULL khi DELETE', 1;

        UPDATE Location
        SET is_deleted = 1
        WHERE location_id = @location_id;
    END
    ELSE
        THROW 50000, 'Action không hợp lệ (INSERT/UPDATE/DELETE)', 1;
END;
GO

-- 4. Industry 
CREATE OR ALTER PROCEDURE usp_Admin_ManageIndustry
    @industry_id INT = NULL,
    @name NVARCHAR(200),
    @slug NVARCHAR(200) = NULL,
    @action NVARCHAR(20) -- 'INSERT','UPDATE','DELETE'
AS
BEGIN
    SET NOCOUNT ON;

    IF @action = 'INSERT'
    BEGIN
        INSERT INTO Industry (name, slug)
        VALUES (@name, @slug);
    END
    ELSE IF @action = 'UPDATE'
    BEGIN
        IF @industry_id IS NULL
            THROW 50000, 'industry_id không được NULL khi UPDATE', 1;

        UPDATE Industry
        SET name = @name,
            slug = @slug
        WHERE industry_id = @industry_id;
    END
    ELSE IF @action = 'DELETE'
    BEGIN
        IF @industry_id IS NULL
            THROW 50000, 'industry_id không được NULL khi DELETE', 1;

        UPDATE Industry
        SET is_deleted = 1
        WHERE industry_id = @industry_id;
    END
    ELSE
        THROW 50000, 'Action không hợp lệ (INSERT/UPDATE/DELETE)', 1;
END;
GO

/********************************************************************
   V. THỐNG KÊ - BÁO CÁO (Admin Dashboard)
********************************************************************/

CREATE OR ALTER PROCEDURE usp_Admin_Statistics
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        (SELECT COUNT(*) FROM Account WHERE role_id = 2 AND is_deleted = 0) AS TotalEmployers,
        (SELECT COUNT(*) FROM Account WHERE role_id = 3 AND is_deleted = 0) AS TotalCandidates,
        (SELECT COUNT(*) FROM Job WHERE is_deleted = 0) AS TotalJobs,
        (SELECT COUNT(*) FROM Job WHERE status = 2 AND is_deleted = 0) AS TotalActiveJobs,
        (SELECT COUNT(*) FROM Application WHERE is_deleted = 0) AS TotalApplications,
        (SELECT COUNT(*) FROM Company WHERE is_verified = 1 AND is_deleted = 0) AS TotalVerifiedCompanies;

    -- Tin đăng theo tháng (12 tháng gần nhất)
    SELECT 
        FORMAT(created_at, 'yyyy-MM') AS Month,
        COUNT(*) AS JobCount
    FROM Job 
    WHERE created_at >= DATEADD(MONTH, -12, SYSUTCDATETIME())
    GROUP BY FORMAT(created_at, 'yyyy-MM')
    ORDER BY Month DESC;

    -- Top 5 công ty đăng nhiều tin nhất
    SELECT TOP 5
        c.company_name,
        COUNT(j.job_id) AS JobPosted
    FROM Job j
    JOIN Company c ON j.company_id = c.company_id
    WHERE j.is_deleted = 0
    GROUP BY c.company_name
    ORDER BY JobPosted DESC;
END;
GO

/********************************************************************
   II. NGHIỆP VỤ EMPLOYER (Nhà tuyển dụng)
********************************************************************/

/* 1. Cập nhật hồ sơ công ty */
CREATE OR ALTER PROCEDURE usp_Employer_UpdateCompany
    @account_id     UNIQUEIDENTIFIER,
    @company_name   NVARCHAR(255),
    @tax_code       NVARCHAR(50) = NULL,
    @website        NVARCHAR(255) = NULL,
    @phone          NVARCHAR(50) = NULL,
    @address        NVARCHAR(500) = NULL,
    @logo_url       NVARCHAR(500) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE Company
    SET company_name = @company_name,
        tax_code     = @tax_code,
        website      = @website,
        phone        = @phone,
        address      = @address,
        logo_url     = @logo_url,
        updated_at   = SYSUTCDATETIME()
    WHERE account_id = @account_id AND is_deleted = 0;
END;
GO

/* 2. Tạo tin tuyển dụng mới (Draft) */
CREATE OR ALTER PROCEDURE usp_Employer_CreateJob
    @account_id       UNIQUEIDENTIFIER,
    @title            NVARCHAR(400),
    @description      NVARCHAR(MAX),
    @requirements     NVARCHAR(MAX) = NULL,
    @salary_id        INT = NULL,
    @industry_id      INT = NULL,
    @location_id      INT = NULL,
    @experience_id    INT = NULL,
    @employment_type  NVARCHAR(50) = NULL,
    @expires_at       DATETIME2 = NULL,
    @job_id           UNIQUEIDENTIFIER OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRAN;

    DECLARE @company_id UNIQUEIDENTIFIER;
    SELECT @company_id = company_id FROM Company WHERE account_id = @account_id AND is_verified = 1 AND is_deleted = 0;
    IF @company_id IS NULL
        THROW 50001, 'Công ty chưa được duyệt hoặc không tồn tại!', 1;

    SET @job_id = NEWID();

    INSERT INTO Job (
        job_id, company_id, title, description, requirements,
        salary_id, industry_id, location_id, experience_id, employment_type,
        created_by, expires_at, status
    ) VALUES (
        @job_id, @company_id, @title, @description, @requirements,
        @salary_id, @industry_id, @location_id, @experience_id, @employment_type,
        @account_id, @expires_at, 0
    );

    COMMIT;
    SELECT @job_id AS job_id;
END;
GO

/* 3. Chỉ sửa tin (khi còn Draft hoặc bị Reject) */
CREATE OR ALTER PROCEDURE usp_Employer_UpdateJob
    @account_id       UNIQUEIDENTIFIER,
    @job_id           UNIQUEIDENTIFIER,
    @title            NVARCHAR(400),
    @description      NVARCHAR(MAX),
    @requirements     NVARCHAR(MAX) = NULL,
    @salary_id        INT = NULL,
    @industry_id      INT = NULL,
    @location_id      INT = NULL,
    @experience_id    INT = NULL,
    @employment_type  NVARCHAR(50) = NULL,
    @expires_at       DATETIME2 = NULL
AS
BEGIN
    UPDATE Job SET
        title           = @title,
        description     = @description,
        requirements    = @requirements,
        salary_id       = @salary_id,
        industry_id     = @industry_id,
        location_id     = @location_id,
        experience_id   = @experience_id,
        employment_type = @employment_type,
        expires_at      = @expires_at,
        updated_at      = SYSUTCDATETIME()
    WHERE job_id = @job_id 
      AND created_by = @account_id 
      AND status IN (0, 3) 
      AND is_deleted = 0;
END;
GO

/* 4. Gửi tin để duyệt (từ Draft → Pending) */
CREATE OR ALTER PROCEDURE usp_Employer_SubmitJobForApproval
    @account_id UNIQUEIDENTIFIER,
    @job_id     UNIQUEIDENTIFIER
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRAN;

    UPDATE Job 
    SET status = 1,
        updated_at = SYSUTCDATETIME()
    WHERE job_id = @job_id 
      AND created_by = @account_id 
      AND status = 0 
      AND is_deleted = 0;

    -- Ghi lịch sử
    INSERT INTO CompanyJobHistory(company_id, job_id, event_type, event_detail)
    SELECT company_id, @job_id, 'SUBMITTED', N'Gửi tin chờ duyệt'
    FROM Job WHERE job_id = @job_id;

    COMMIT;
END;
GO

/* 5. Xóa tin*/
CREATE OR ALTER PROCEDURE usp_Employer_DeleteJob
    @account_id UNIQUEIDENTIFIER,
    @job_id     UNIQUEIDENTIFIER
AS
BEGIN
    UPDATE Job 
    SET is_deleted = 1, status = 5, updated_at = SYSUTCDATETIME()
    WHERE job_id = @job_id 
      AND created_by = @account_id 
      AND status IN (0, 3) 
      AND is_deleted = 0;
END;
GO

/* 6. Danh sách tin của công ty mình */
CREATE OR ALTER PROCEDURE usp_Employer_GetMyJobs
    @account_id UNIQUEIDENTIFIER,
    @status     SMALLINT = NULL,
    @page       INT = 1,
    @pageSize   INT = 20
AS
BEGIN
    SELECT 
        j.job_id, j.title, j.status, j.created_at, j.posted_at, j.view_count,
        s.label AS salary_label, i.name AS industry_name, l.province
    FROM Job j
    LEFT JOIN SalaryRange s ON j.salary_id = s.salary_id
    LEFT JOIN Industry i ON j.industry_id = i.industry_id
    LEFT JOIN Location l ON j.location_id = l.location_id
    WHERE j.created_by = @account_id AND j.is_deleted = 0
      AND (@status IS NULL OR j.status = @status)
    ORDER BY j.created_at DESC
    OFFSET (@page-1)*@pageSize ROWS FETCH NEXT @pageSize ROWS ONLY;
END;
GO

/* 7. Xem danh sách ứng viên ứng tuyển vào job của mình */
CREATE OR ALTER PROCEDURE usp_Employer_GetApplicationsByJob
    @account_id   UNIQUEIDENTIFIER,
    @job_id       UNIQUEIDENTIFIER,
    @status       TINYINT = NULL,
    @page         INT = 1,
    @pageSize     INT = 20
AS
BEGIN
    SELECT 
        a.application_id,
        a.applied_at,
        a.status,
        a.cv_url,
        a.cover_letter,
        cp.full_name,
        cp.phone,
        cp.headline,
        acc.email
    FROM Application a
    JOIN Account acc ON a.candidate_id = acc.account_id
    JOIN CandidateProfile cp ON acc.account_id = cp.account_id AND cp.is_default_cv = 1 AND cp.is_deleted = 0
    JOIN Job j ON a.job_id = j.job_id
    WHERE j.job_id = @job_id 
      AND j.created_by = @account_id 
      AND a.is_deleted = 0
      AND (@status IS NULL OR a.status = @status)
    ORDER BY a.applied_at DESC
    OFFSET (@page-1)*@pageSize ROWS FETCH NEXT @pageSize ROWS ONLY;
END;
GO

/* 8. Cập nhật trạng thái hồ sơ ứng tuyển */
CREATE OR ALTER PROCEDURE usp_Employer_UpdateApplicationStatus
    @account_id      UNIQUEIDENTIFIER,
    @application_id  UNIQUEIDENTIFIER,
    @new_status      TINYINT, -- 1=Đã xem,2=Hẹn PV,...
    @recruiter_note  NVARCHAR(1000) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRAN;

    UPDATE Application 
    SET status = @new_status,
        recruiter_note = @recruiter_note,
        updated_at = SYSUTCDATETIME()
    WHERE application_id = @application_id
      AND EXISTS (
        SELECT 1 FROM Job j WHERE j.job_id = Application.job_id AND j.created_by = @account_id
      );

    -- Tự động gửi thông báo cho ứng viên
    INSERT INTO Notification(account_id, title, body, url, created_at)
    SELECT 
        candidate_id,
        N'Trạng thái hồ sơ của bạn đã thay đổi',
        CASE @new_status
            WHEN 1 THEN N'Hồ sơ đã được xem'
            WHEN 2 THEN N'Bạn được mời phỏng vấn!'
            WHEN 4 THEN N'Chúc mừng! Bạn đã trúng tuyển'
            WHEN 5 THEN N'Rất tiếc, bạn chưa phù hợp lần này'
            ELSE N'Trạng thái hồ sơ đã được cập nhật'
        END + ISNULL(' - Ghi chú: ' + @recruiter_note, ''),
        '/candidate/applications',
        SYSUTCDATETIME()
    FROM Application WHERE application_id = @application_id;

    COMMIT;
END;
GO

/* 9. Trigger: Khi có ứng tuyển mới => tự động thông báo cho Employer */
CREATE OR ALTER TRIGGER tr_Application_New_NotifyEmployer
ON Application
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO Notification(account_id, title, body, url, created_at)
    SELECT 
        j.created_by,
        N'Ứng viên mới ứng tuyển',
        N'Ứng viên ' + cp.full_name + N' vừa nộp hồ sơ cho tin "' + j.title + '"',
        '/employer/applications?job=' + CAST(i.job_id AS NVARCHAR(50)),
        SYSUTCDATETIME()
    FROM inserted i
    JOIN Job j ON i.job_id = j.job_id
    JOIN CandidateProfile cp ON i.candidate_id = cp.account_id AND cp.is_default_cv = 1;
END;
GO

/* 10. Thống kê nhanh cho Employer Dashboard */
CREATE OR ALTER PROCEDURE usp_Employer_DashboardStats
    @account_id UNIQUEIDENTIFIER
AS
BEGIN
    SELECT
        (SELECT COUNT(*) FROM Job WHERE created_by = @account_id AND is_deleted = 0) AS TotalJobs,
        (SELECT COUNT(*) FROM Job WHERE created_by = @account_id AND status = 2 AND is_deleted = 0) AS ActiveJobs,
        (SELECT COUNT(*) FROM Job WHERE created_by = @account_id AND status = 1) AS PendingJobs,
        (SELECT COUNT(*) FROM Application a JOIN Job j ON a.job_id = j.job_id WHERE j.created_by = @account_id AND a.is_deleted = 0) AS TotalApplications,
        (SELECT COUNT(*) FROM Application a JOIN Job j ON a.job_id = j.job_id WHERE j.created_by = @account_id AND a.status = 0 AND a.is_deleted = 0) AS NewApplications;
END;
GO

/********************************************************************
   III. NGHIỆP VỤ CANDIDATE (Ứng viên)
********************************************************************/

/* 1. Cập nhật thông tin cá nhân + ảnh đại diện */
CREATE OR ALTER PROCEDURE usp_Candidate_UpdateProfile
    @account_id   UNIQUEIDENTIFIER,
    @full_name    NVARCHAR(255),
    @phone        NVARCHAR(50) = NULL,
    @avatar_url   NVARCHAR(500) = NULL,
    @headline     NVARCHAR(500) = NULL,
    @summary      NVARCHAR(MAX) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE CandidateProfile
    SET full_name  = @full_name,
        phone      = @phone,
        avatar_url = @avatar_url,
        headline   = @headline,
        summary    = @summary,
        updated_at = SYSUTCDATETIME()
    WHERE account_id = @account_id 
      AND is_default_cv = 1 
      AND is_deleted = 0;
END;
GO
select*from CandidateProfile
/* 2. Upload CV mới (có thể có nhiều CV, nhưng luôn có 1 default) */
ALTER TABLE CandidateProfile 
ADD cv_url NVARCHAR(500) NULL;

CREATE OR ALTER PROCEDURE usp_Candidate_UploadCV
    @account_id   UNIQUEIDENTIFIER,
    @cv_url       NVARCHAR(500),
    @is_default   BIT = 0
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRAN;

    -- Nếu muốn làm default → bỏ default cũ
    IF @is_default = 1
        UPDATE CandidateProfile SET is_default_cv = 0 WHERE account_id = @account_id;

    INSERT INTO CandidateProfile(account_id, cv_url, is_default_cv, created_at)
    VALUES (@account_id, @cv_url, @is_default, SYSUTCDATETIME());

    COMMIT;
END;
GO

/* 3. Đặt CV mặc định */
CREATE OR ALTER PROCEDURE usp_Candidate_SetDefaultCV
    @account_id  UNIQUEIDENTIFIER,
    @profile_id  UNIQUEIDENTIFIER
AS
BEGIN
    BEGIN TRAN;
    UPDATE CandidateProfile SET is_default_cv = 0 WHERE account_id = @account_id;
    UPDATE CandidateProfile SET is_default_cv = 1 WHERE profile_id = @profile_id AND account_id = @account_id;
    COMMIT;
END;
GO

/* 4. Xem danh sách CV của mình */
CREATE OR ALTER PROCEDURE usp_Candidate_GetMyCVs
    @account_id UNIQUEIDENTIFIER
AS
BEGIN
    SELECT profile_id, cv_url, is_default_cv, created_at, updated_at
    FROM CandidateProfile
    WHERE account_id = @account_id AND is_deleted = 0
    ORDER BY is_default_cv DESC, created_at DESC;
END;
GO

/* 5. Tìm kiếm & lọc việc làm */
CREATE OR ALTER PROCEDURE usp_Candidate_SearchJobs
    @keyword       NVARCHAR(200) = NULL,
    @industry_id   INT = NULL,
    @salary_id     INT = NULL,
    @location_id   INT = NULL,
    @experience_id INT = NULL,
    @page          INT = 1,
    @pageSize      INT = 20
AS
BEGIN
    SELECT 
        j.job_id,
        j.title,
        j.description,
        c.company_name,
        c.logo_url,
        l.province,
        s.label AS salary,
        i.name AS industry,
        j.posted_at,
        j.expires_at,
        j.view_count
    FROM Job j
    JOIN Company c ON j.company_id = c.company_id AND c.is_verified = 1 AND c.is_deleted = 0
    LEFT JOIN Location l ON j.location_id = l.location_id
    LEFT JOIN SalaryRange s ON j.salary_id = s.salary_id
    LEFT JOIN Industry i ON j.industry_id = i.industry_id
    WHERE j.status = 2 -- Chỉ hiển thị tin đã duyệt
      AND j.is_deleted = 0
      AND j.expires_at > SYSUTCDATETIME()
      AND (@keyword IS NULL OR j.title LIKE '%' + @keyword + '%' OR j.description LIKE '%' + @keyword + '%')
      AND (@industry_id IS NULL OR j.industry_id = @industry_id)
      AND (@salary_id IS NULL OR j.salary_id = @salary_id)
      AND (@location_id IS NULL OR j.location_id = @location_id)
      AND (@experience_id IS NULL OR j.experience_id = @experience_id)
    ORDER BY j.posted_at DESC
    OFFSET (@page-1)*@pageSize ROWS FETCH NEXT @pageSize ROWS ONLY;
END;
GO

/* 6. Xem chi tiết 1 tin tuyển dụng + tăng view_count */
CREATE OR ALTER PROCEDURE usp_Candidate_GetJobDetail
    @job_id UNIQUEIDENTIFIER
AS
BEGIN
    BEGIN TRAN;
    UPDATE Job SET view_count = view_count + 1 WHERE job_id = @job_id;

    SELECT 
        j.*, 
        c.company_name, c.logo_url, c.website, c.address,
        s.label AS salary_label,
        i.name AS industry_name,
        l.province, l.city,
        e.label AS experience_label
    FROM Job j
    JOIN Company c ON j.company_id = c.company_id
    LEFT JOIN SalaryRange s ON j.salary_id = s.salary_id
    LEFT JOIN Industry i ON j.industry_id = i.industry_id
    LEFT JOIN Location l ON j.location_id = l.location_id
    LEFT JOIN ExperienceLevel e ON j.experience_id = e.exp_id
    WHERE j.job_id = @job_id AND j.status = 2 AND j.is_deleted = 0;
    COMMIT;
END;
GO

/* 7. Ứng tuyển việc làm */
CREATE OR ALTER PROCEDURE usp_Candidate_ApplyJob
    @candidate_id   UNIQUEIDENTIFIER,
    @job_id         UNIQUEIDENTIFIER,
    @cv_url         NVARCHAR(500) = NULL,  -- nếu NULL thì lấy default
    @cover_letter   NVARCHAR(MAX) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRAN;

    -- Kiểm tra đã ứng tuyển chưa
    IF EXISTS (SELECT 1 FROM Application WHERE job_id = @job_id AND candidate_id = @candidate_id AND is_deleted = 0)
        THROW 50001, 'Bạn đã ứng tuyển vị trí này rồi!', 1;

    -- Lấy CV default nếu không truyền
    IF @cv_url IS NULL
        SELECT @cv_url = cv_url FROM CandidateProfile 
        WHERE account_id = @candidate_id AND is_default_cv = 1 AND is_deleted = 0;

    INSERT INTO Application(job_id, candidate_id, cv_url, cover_letter)
    VALUES (@job_id, @candidate_id, @cv_url, @cover_letter);

    -- Tự động thông báo cho ứng viên
    INSERT INTO Notification(account_id, title, body, url, created_at)
    VALUES (@candidate_id, 
            N'Ứng tuyển thành công!', 
            N'Bạn đã nổ hồ sơ cho vị trí "' + (SELECT title FROM Job WHERE job_id = @job_id) + '"',
            '/candidate/applications', SYSUTCDATETIME());

    COMMIT;
END;
GO

/* 8. Hủy ứng tuyển (nếu chưa được xem) */
CREATE OR ALTER PROCEDURE usp_Candidate_WithdrawApplication
    @candidate_id   UNIQUEIDENTIFIER,
    @application_id UNIQUEIDENTIFIER
AS
BEGIN
    UPDATE Application 
    SET status = 6, -- Withdrawn
        is_deleted = 1,
        updated_at = SYSUTCDATETIME()
    WHERE application_id = @application_id 
      AND candidate_id = @candidate_id 
      AND status = 0; -- Chỉ hủy được khi chưa xem
END;
GO

/* 9. Xem lịch sử ứng tuyển của mình */
CREATE OR ALTER PROCEDURE usp_Candidate_GetMyApplications
    @account_id UNIQUEIDENTIFIER,
    @page       INT = 1,
    @pageSize   INT = 20
AS
BEGIN
    SELECT 
        a.application_id,
        a.applied_at,
        a.status,
        a.recruiter_note,
        j.title,
        j.job_id,
        c.company_name,
        c.logo_url
    FROM Application a
    JOIN Job j ON a.job_id = j.job_id
    JOIN Company c ON j.company_id = c.company_id
    WHERE a.candidate_id = @account_id 
      AND a.is_deleted = 0
    ORDER BY a.applied_at DESC
    OFFSET (@page-1)*@pageSize ROWS FETCH NEXT @pageSize ROWS ONLY;
END;
GO

/* 10. Xem danh sách thông báo của mình */
CREATE OR ALTER PROCEDURE usp_Candidate_GetNotifications
    @account_id UNIQUEIDENTIFIER,
    @is_read    BIT = NULL,
    @page       INT = 1,
    @pageSize   INT = 20
AS
BEGIN
    SELECT notification_id, title, body, url, is_read, created_at
    FROM Notification
    WHERE account_id = @account_id 
      AND is_deleted = 0
      AND (@is_read IS NULL OR is_read = @is_read)
    ORDER BY created_at DESC
    OFFSET (@page-1)*@pageSize ROWS FETCH NEXT @pageSize ROWS ONLY;
END;
GO

/* 11. Đánh dấu đã đọc thông báo */
CREATE OR ALTER PROCEDURE usp_Candidate_ReadNotification
    @account_id        UNIQUEIDENTIFIER,
    @notification_id   UNIQUEIDENTIFIER = NULL  -- NULL = đọc tất cả
AS
BEGIN
    UPDATE Notification 
    SET is_read = 1
    WHERE account_id = @account_id 
      AND (@notification_id IS NULL OR notification_id = @notification_id);
END;
GO

/* 12. Dashboard thống kê nhanh cho Candidate */
CREATE OR ALTER PROCEDURE usp_Candidate_DashboardStats
    @account_id UNIQUEIDENTIFIER
AS
BEGIN
    SELECT
        (SELECT COUNT(*) FROM Application WHERE candidate_id = @account_id AND is_deleted = 0) AS TotalApplied,
        (SELECT COUNT(*) FROM Application WHERE candidate_id = @account_id AND status = 0 AND is_deleted = 0) AS PendingReview,
        (SELECT COUNT(*) FROM Application WHERE candidate_id = @account_id AND status = 2 AND is_deleted = 0) AS InterviewScheduled,
        (SELECT COUNT(*) FROM Application WHERE candidate_id = @account_id AND status = 4 AND is_deleted = 0) AS Offered,
        (SELECT COUNT(*) FROM Notification WHERE account_id = @account_id AND is_read = 0 AND is_deleted = 0) AS UnreadNotifications;
END;
GO
-- Tạo 1 Employer và Company cho employer này
-- Employer: trungdev_employer (password: Employer123)
INSERT INTO Account (account_id, username, email, password_hash, role_id, created_at, is_active)
VALUES (
    NEWID(),
    'SCdev_employer',
    'hr@SCdev.com',
    '$2a$12$yvtuUS9.MIDjAF/PQIdJhuAqBaVuLxtxGEtoCVD61TnOvNxLOBclO', -- BCrypt hash của 'Employer123'
    2, -- Employer
    SYSUTCDATETIME(),
    1
);

-- Tạo Company cho employer vừa tạo
INSERT INTO Company (
    account_id,
    company_name,
    tax_code,
    website,
    phone,
    address,
    logo_url,
    is_verified,
    created_at
)
SELECT 
    account_id,
    N'Công ty TNHH SC Dev',
    '0123456789',
    'https://SCdev.com',
    '02812345678',
    N'123 Nguyễn Văn Linh, Quận 1, TP.HCM',
    'sc.jpg',
    1, -- Đã xác thực
    SYSUTCDATETIME()
FROM Account 
WHERE username = 'SCdev_employer';
-----------------------------------
-- Kiểm tra kết quả
SELECT 
    'Đã tạo Employer và Company:' AS Status,
    a.username,
    a.email,
    r.role_name,
    c.company_name,
    c.tax_code,
    c.phone,
    c.address,
    c.is_verified,
    'Password: Employer123' AS TestPassword
FROM Account a
JOIN Role r ON a.role_id = r.role_id
JOIN Company c ON a.account_id = c.account_id
WHERE a.username = 'SCdev_employer';
------------------------------------------------------------------------
-- Thêm 20 Job 

INSERT INTO Job (
    company_id, 
    title, 
    description, 
    requirements, 
    salary_id, 
    industry_id, 
    location_id, 
    experience_id, 
    employment_type, 
    created_by, 
    posted_at, 
    expires_at, 
    status
)
SELECT 
    c.company_id,
    
    CASE 
        WHEN c.company_name = N'FPT Software' THEN 
            CASE (nums.n)
                WHEN 1 THEN N'Senior .NET Developer (ASP.NET Core)'
                WHEN 2 THEN N'DevOps Engineer (AWS/Kubernetes)'
                WHEN 3 THEN N'Mobile Developer (React Native)'
                WHEN 4 THEN N'QA Tester (Automation)'
            END
        WHEN c.company_name = N'VNG Corporation' THEN 
            CASE (nums.n)
                WHEN 1 THEN N'Backend Engineer (Go/Python)'
                WHEN 2 THEN N'Frontend Developer (VueJS)'
                WHEN 3 THEN N'Product Manager'
                WHEN 4 THEN N'Data Scientist'
            END
        WHEN c.company_name = N'Vintech Group' THEN 
            CASE (nums.n)
                WHEN 1 THEN N'Java Spring Boot Developer'
                WHEN 2 THEN N'System Administrator'
                WHEN 3 THEN N'Network Engineer'
                WHEN 4 THEN N'Cybersecurity Specialist'
            END
        WHEN c.company_name = N'Shopee Việt Nam' THEN 
            CASE (nums.n)
                WHEN 1 THEN N'E-commerce Business Analyst'
                WHEN 2 THEN N'Digital Marketing Executive'
                WHEN 3 THEN N'Sales Operations Manager'
                WHEN 4 THEN N'Customer Service Team Lead'
            END
        WHEN c.company_name = N'Tiki Corporation' THEN 
            CASE (nums.n)
                WHEN 1 THEN N'Supply Chain Analyst'
                WHEN 2 THEN N'Warehouse Operations Manager'
                WHEN 3 THEN N'Logistics Coordinator'
                WHEN 4 THEN N'Procurement Specialist'
            END
        ELSE  -- Fallback cho các công ty khác
            CASE (nums.n)
                WHEN 1 THEN N'Full Stack Developer'
                WHEN 2 THEN N'Software Engineer'
                WHEN 3 THEN N'Technical Lead'
                WHEN 4 THEN N'Project Manager'
            END
    END,
    
    N'Chúng tôi đang tìm kiếm ứng viên xuất sắc có kinh nghiệm trong lĩnh vực liên quan. Môi trường làm việc chuyên nghiệp, cơ hội thăng tiến cao.',
    
    N'- Tốt nghiệp Đại học chính quy chuyên ngành liên quan\n- Có kinh nghiệm từ 1-3 năm\n- Kỹ năng giao tiếp tốt\n- Sẵn sàng học hỏi công nghệ mới',
    
    ABS(CHECKSUM(NEWID())) % 5 + 1,  -- salary_id
    ABS(CHECKSUM(NEWID())) % 5 + 1,  -- industry_id
    ABS(CHECKSUM(NEWID())) % 5 + 1,  -- location_id
    ABS(CHECKSUM(NEWID())) % 5 + 1,  -- experience_id
    CASE (ABS(CHECKSUM(NEWID())) % 3)
        WHEN 0 THEN 'Full-time'
        WHEN 1 THEN 'Part-time'
        WHEN 2 THEN 'Remote'
    END,
    c.account_id,
    DATEADD(DAY, - (ABS(CHECKSUM(NEWID())) % 30), SYSUTCDATETIME()),
    DATEADD(MONTH, (ABS(CHECKSUM(NEWID())) % 3) + 1, SYSUTCDATETIME()),
    CASE (ABS(CHECKSUM(NEWID())) % 10)
        WHEN 0 THEN 1  -- Pending
        ELSE 2  -- Approved
    END

FROM Company c
CROSS JOIN (VALUES (1), (2), (3), (4)) AS nums(n)
WHERE c.company_name IN (
    N'FPT Software', 
    N'VNG Corporation', 
    N'Vintech Group', 
    N'Shopee Việt Nam', 
    N'Tiki Corporation',
    N'Công ty TNHH SC Dev'
);
---------------------------------------
--Back up--

-- Procedure Full Backup 
CREATE OR ALTER PROCEDURE usp_BackupDatabaseFull
AS
BEGIN
    DECLARE @backupFile VARCHAR(500);
    SET @backupFile = 'D:\JobPortal_Backup\Full\JobPortal_Full_' 
                    + REPLACE(CONVERT(VARCHAR, GETDATE(), 112), '-', '') 
                    + '_' + REPLACE(CONVERT(VARCHAR, GETDATE(), 108), ':', '') 
                    + '.bak';
    
    BACKUP DATABASE JobPortal 
    TO DISK = @backupFile
    WITH FORMAT, INIT, NAME = 'JobPortal Full Backup';
    
    PRINT 'Full Backup created: ' + @backupFile;
END;
GO

-- Procedure Differential Backup 
CREATE OR ALTER PROCEDURE usp_BackupDatabaseDiff
AS
BEGIN
    DECLARE @backupFile VARCHAR(500);
    SET @backupFile = 'D:\JobPortal_Backup\Diff\JobPortal_Diff_' 
                    + REPLACE(CONVERT(VARCHAR, GETDATE(), 112), '-', '') 
                    + '_' + REPLACE(CONVERT(VARCHAR, GETDATE(), 108), ':', '') 
                    + '.bak';
    
    BACKUP DATABASE JobPortal 
    TO DISK = @backupFile
    WITH DIFFERENTIAL, FORMAT, INIT, NAME = 'JobPortal Differential Backup';
    
    PRINT 'Differential Backup created: ' + @backupFile;
END;
GO

-- Procedure Restore khi database bị lỗi
CREATE OR ALTER PROCEDURE usp_RestoreDatabase
    @backupFile VARCHAR(500)
AS
BEGIN
    -- Đưa database về single user mode
    ALTER DATABASE JobPortal SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    
    -- Restore database
    RESTORE DATABASE JobPortal 
    FROM DISK = @backupFile
    WITH REPLACE, RECOVERY, STATS = 5;
    
    -- Đưa database về multi user mode
    ALTER DATABASE JobPortal SET MULTI_USER;
    
    PRINT 'Database restored from: ' + @backupFile;
END;
GO

-- Procedure Restore Full + Diff
CREATE OR ALTER PROCEDURE usp_RestoreFullAndDiff
    @fullBackup VARCHAR(500),
    @diffBackup VARCHAR(500)
AS
BEGIN
    PRINT 'Restoring Full + Differential...';
    
    -- Restore Full với NORECOVERY
    RESTORE DATABASE JobPortal 
    FROM DISK = @fullBackup
    WITH NORECOVERY, REPLACE, STATS = 5;
    
    PRINT 'Full backup restored (NORECOVERY)';
    
    -- Restore Differential với RECOVERY
    RESTORE DATABASE JobPortal 
    FROM DISK = @diffBackup
    WITH RECOVERY, STATS = 5;
    
    PRINT 'Differential backup restored (RECOVERY)';
    PRINT 'Database restored successfully!';
END;
GO

-- THÊM Procedure Restore khi Database bị XÓA
CREATE OR ALTER PROCEDURE usp_RestoreDeletedDatabase
    @backupFile VARCHAR(500)
AS
BEGIN
    PRINT '=== RESTORING DELETED DATABASE ===';
    
    -- Kiểm tra file backup có tồn tại không
    BEGIN TRY
        RESTORE FILELISTONLY FROM DISK = @backupFile;
        PRINT 'Backup file is valid';
    END TRY
    BEGIN CATCH
        PRINT 'Backup file error: ' + ERROR_MESSAGE();
        RETURN;
    END CATCH
    
    -- Restore với MOVE 
    BEGIN TRY
        RESTORE DATABASE JobPortal 
        FROM DISK = @backupFile
        WITH 
            MOVE 'JobPortal' TO 'D:\SQLData\JobPortal.mdf',
            MOVE 'JobPortal_log' TO 'D:\SQLData\JobPortal_log.ldf',
            RECOVERY,
            STATS = 5;
        
        PRINT 'Database restored from backup (was deleted)';
        PRINT '   Data file: D:\SQLData\JobPortal.mdf';
        PRINT '   Log file: D:\SQLData\JobPortal_log.ldf';
    END TRY
    BEGIN CATCH
        PRINT 'Restore failed: ' + ERROR_MESSAGE();
    END CATCH
END;
GO

-------------test backup----------------
use JobPortal
-- Tạo Full Backup
EXEC usp_BackupDatabaseFull;

-- Thêm dữ liệu mới
INSERT INTO AuditLog (action_type, target_type, detail)
VALUES ('BACKUP_TEST', 'Database', 'Test data added before differential backup');

-- Tạo Differential Backup
EXEC usp_BackupDatabaseDiff;

-------------test restore----------------
-- Kiểm tra backup files 
-- Xem thông tin backup 
use master

SELECT TOP 5 
    backup_start_date,
    CASE type 
        WHEN 'D' THEN 'Full Backup' 
        WHEN 'I' THEN 'Differential Backup' 
    END AS backup_type,
    physical_device_name AS file_path
FROM msdb.dbo.backupset bs
JOIN msdb.dbo.backupmediafamily bmf ON bs.media_set_id = bmf.media_set_id
WHERE database_name = 'JobPortal'
ORDER BY backup_start_date DESC;
-----------------------------------------
-- Test restore từ Full backup 
DECLARE @fullBackup VARCHAR(500);
SELECT TOP 1 @fullBackup = physical_device_name
FROM msdb.dbo.backupset bs
JOIN msdb.dbo.backupmediafamily bmf ON bs.media_set_id = bmf.media_set_id
WHERE database_name = 'JobPortal' AND type = 'D'
ORDER BY backup_start_date DESC;

IF @fullBackup IS NOT NULL
BEGIN
    PRINT 'Restoring from: ' + @fullBackup;
    EXEC usp_RestoreDatabase @fullBackup;
END
-------------------------------------------------------
-- Test restore Full + Differential
DECLARE @fullBackup VARCHAR(500), @diffBackup VARCHAR(500);

SELECT TOP 1 @fullBackup = physical_device_name
FROM msdb.dbo.backupset bs
JOIN msdb.dbo.backupmediafamily bmf ON bs.media_set_id = bmf.media_set_id
WHERE database_name = 'JobPortal' AND type = 'D'
ORDER BY backup_start_date DESC;

SELECT TOP 1 @diffBackup = physical_device_name
FROM msdb.dbo.backupset bs
JOIN msdb.dbo.backupmediafamily bmf ON bs.media_set_id = bmf.media_set_id
WHERE database_name = 'JobPortal' AND type = 'I'
ORDER BY backup_start_date DESC;

IF @fullBackup IS NOT NULL AND @diffBackup IS NOT NULL
BEGIN
    PRINT 'Restoring Full + Differential...';
    EXEC usp_RestoreFullAndDiff @fullBackup, @diffBackup;
END

-------------Test restore khi database bị xóa----------------

-- Sau khi database bị xóa, restore bằng:
DECLARE @latestBackup VARCHAR(500);
SELECT TOP 1 @latestBackup = physical_device_name
FROM msdb.dbo.backupset bs
JOIN msdb.dbo.backupmediafamily bmf ON bs.media_set_id = bmf.media_set_id
WHERE database_name = 'JobPortal' AND type = 'D'
ORDER BY backup_start_date DESC;

IF @latestBackup IS NOT NULL
BEGIN
    PRINT 'Restore command for deleted database:';
    PRINT 'EXEC usp_RestoreDeletedDatabase ''' + @latestBackup + ''';';
END
ELSE
    PRINT 'No backup file found!';

---------------------------------------------------------


-- *********************************************************************************************************************************************************************************************************
---------------------------------------------------------
-- FUNCTION
---------------------------------------------------------
-- Hàm Trả Về Bảng
CREATE OR ALTER FUNCTION fn_SearchActiveJobs (
    @Keyword NVARCHAR(255),
    @LocationID INT,
    @IndustryID INT
)
RETURNS TABLE
AS
RETURN (
    SELECT
        j.job_id,
        j.title,
        c.company_name,
        l.province AS location_name,  
        s.label AS salary_range_label,  
        j.posted_at,
        j.expires_at
    FROM
        Job j
    INNER JOIN
        Company c ON j.company_id = c.company_id
    LEFT JOIN
        Location l ON j.location_id = l.location_id
    LEFT JOIN
        SalaryRange s ON j.salary_id = s.salary_id
    WHERE
        j.status = 2 
        AND j.is_deleted = 0
        AND j.expires_at > SYSUTCDATETIME() 
        AND (@Keyword IS NULL OR j.title LIKE '%' + @Keyword + '%' OR j.description LIKE '%' + @Keyword + '%')
        AND (@LocationID IS NULL OR j.location_id = @LocationID)
        AND (@IndustryID IS NULL OR j.industry_id = @IndustryID)
);
GO

---------------------------------------------------------

CREATE OR ALTER FUNCTION fn_CalculateJobAgeInDays (
    @job_id UNIQUEIDENTIFIER
)
RETURNS INT
AS
BEGIN
    DECLARE @days INT;
    
    -- Tính toán số ngày giữa ngày tạo và ngày hiện tại
    SELECT @days = DATEDIFF(DAY, created_at, SYSUTCDATETIME())
    FROM Job
    WHERE job_id = @job_id;
    
    -- Trả về 0 nếu không tìm thấy ID công việc
    RETURN ISNULL(@days, 0);
END
GO

---------------------------------------------------------

CREATE OR ALTER FUNCTION fn_GetUnreadNotifications (
    @account_id UNIQUEIDENTIFIER
)
RETURNS TABLE
AS
RETURN (
    SELECT
        n.notification_id,
        n.title,
        n.body AS message_content, 
        n.created_at
    FROM
        Notification n
    WHERE
        n.account_id = @account_id
        AND n.is_read = 0      
        AND n.is_deleted = 0   
);
GO

-- *********************************************************************************************************************************************************************************************************
---------------------------------------------------------
-- CURSOR
---------------------------------------------------------
CREATE OR ALTER PROCEDURE usp_Admin_BulkExtendExpiringJobs (
    @admin_account_id UNIQUEIDENTIFIER, 
    @ExtensionDays INT = 30            
)
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @JobID UNIQUEIDENTIFIER;
    DECLARE @CompanyID UNIQUEIDENTIFIER;
    DECLARE @JobTitle NVARCHAR(400);

    DECLARE JobExtendCursor CURSOR FOR
        SELECT job_id, company_id, title
        FROM Job
        WHERE status = 2 -- Đã duyệt
          AND is_deleted = 0
          AND expires_at BETWEEN SYSUTCDATETIME() AND DATEADD(DAY, 7, SYSUTCDATETIME()); 

    OPEN JobExtendCursor;

    FETCH NEXT FROM JobExtendCursor INTO @JobID, @CompanyID, @JobTitle;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        BEGIN TRY
            -- Bắt đầu giao dịch cho từng lần gia hạn
            BEGIN TRANSACTION;

            -- A. Cập nhật ngày hết hạn
            UPDATE Job
            SET expires_at = DATEADD(DAY, @ExtensionDays, expires_at),
                updated_at = SYSUTCDATETIME()
            WHERE job_id = @JobID;
            
            -- B. Ghi Audit Log (Admin)
            INSERT INTO AuditLog(actor_account_id, action_type, target_type, target_id, detail)
            VALUES(@admin_account_id, 
                   'EXTEND_JOB', 
                   'Job', 
                   CAST(@JobID AS NVARCHAR(100)), 
                   N'Tự động gia hạn tin: ' + @JobTitle + N' thêm ' + CAST(@ExtensionDays AS NVARCHAR(10)) + N' ngày.');

            -- C. Ghi lịch sử Job (Employer)
            INSERT INTO CompanyJobHistory(company_id, job_id, event_type, event_detail)
            VALUES (@CompanyID, @JobID, 'EXTEND', N'Admin đã tự động gia hạn thêm ' + CAST(@ExtensionDays AS NVARCHAR(10)) + N' ngày.');

            COMMIT TRANSACTION;
            
        END TRY
        BEGIN CATCH
            -- Nếu có lỗi xảy ra trong quá trình xử lý 1 tin, ROLLBACK giao dịch đó
            IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
            PRINT N'LỖI: Không thể gia hạn tin tuyển dụng ID: ' + CAST(@JobID AS NVARCHAR(50)) + N'. Chi tiết lỗi: ' + ERROR_MESSAGE();
        END CATCH

        -- Đọc dòng tiếp theo
        FETCH NEXT FROM JobExtendCursor INTO @JobID, @CompanyID, @JobTitle;
    END

    -- 6. Đóng và Hủy Cursor
    CLOSE JobExtendCursor;
    DEALLOCATE JobExtendCursor;

    -- Thông báo hoàn thành
    SELECT N'Hoàn thành quá trình gia hạn tự động cho các tin tuyển dụng sắp hết hạn.' AS Message;
END
GO

---------------------------------------------------------

CREATE OR ALTER PROCEDURE usp_Admin_ArchiveOldNotifications (
    @admin_account_id UNIQUEIDENTIFIER, 
    @DaysOld INT = 90 -- Số ngày tối thiểu để được xem là 'cũ'
)
AS
BEGIN
    SET NOCOUNT ON;
    
    -- 1. Khai báo biến
    DECLARE @NotificationID UNIQUEIDENTIFIER;
    DECLARE @ArchivedCount INT = 0;
    
    -- 2. Định nghĩa Cursor: Lấy tất cả thông báo cũ hơn @DaysOld và chưa bị xóa mềm
    DECLARE NotificationArchiveCursor CURSOR FOR
        SELECT notification_id
        FROM Notification
        WHERE DATEDIFF(DAY, created_at, SYSUTCDATETIME()) >= @DaysOld
          AND is_deleted = 0; 

    -- 3. Mở Cursor
    OPEN NotificationArchiveCursor;

    -- 4. Đọc dòng dữ liệu đầu tiên
    FETCH NEXT FROM NotificationArchiveCursor INTO @NotificationID;

    -- 5. Vòng lặp xử lý từng dòng
    WHILE @@FETCH_STATUS = 0
    BEGIN
        BEGIN TRY
            -- Thực hiện Soft Delete trên từng bản ghi
            UPDATE Notification
            SET is_deleted = 1
            WHERE notification_id = @NotificationID;
            
            SET @ArchivedCount = @ArchivedCount + 1;
            
        END TRY
        BEGIN CATCH
            PRINT N'Lỗi khi lưu trữ thông báo ID: ' + CAST(@NotificationID AS NVARCHAR(50)) + N'.';
        END CATCH

        -- Đọc dòng tiếp theo
        FETCH NEXT FROM NotificationArchiveCursor INTO @NotificationID;
    END

    -- 6. Đóng và Hủy Cursor
    CLOSE NotificationArchiveCursor;
    DEALLOCATE NotificationArchiveCursor;

    -- 7. Ghi Audit Log cho hành động quản trị
    INSERT INTO AuditLog(actor_account_id, action_type, target_type, target_id, detail)
    VALUES(@admin_account_id, 
           'ARCHIVE_NOTIFICATION', 
           'System', 
           NULL, 
           N'Đã lưu trữ thành công ' + CAST(@ArchivedCount AS NVARCHAR(10)) + N' thông báo cũ hơn ' 
                                     + CAST(@DaysOld AS NVARCHAR(10)) + N' ngày.');

    SELECT N'Hoàn thành lưu trữ. Đã xóa mềm ' + CAST(@ArchivedCount AS NVARCHAR(10)) + N' thông báo.' AS Message;
END
GO

-- *********************************************************************************************************************************************************************************************************
-- *******************************************************************
-- TẠO LOGIN
-- *******************************************************************
USE master;
GO

-- 1. Login Quản trị viên CSDL 
CREATE LOGIN [JP_Admin1] 
    WITH PASSWORD = N'JobPortal_2025!Secure' 
    , CHECK_POLICY = ON; 
GO

-- 2. Login Ứng dụng
CREATE LOGIN [JobPortal_App_Login] 
    WITH PASSWORD = N'JD_App_Secure_Pwd_456!' 
    , CHECK_POLICY = ON;
GO

-- *******************************************************************
-- TẠO USER (CẤP ĐỘ DATABASE)
-- *******************************************************************
USE JobPortal;
GO

-- 1. Tạo User cho JP_Admin 
CREATE USER [JP_Admin_User] FOR LOGIN [JP_Admin1];
GO

-- 2. Tạo User cho Login Ứng dụng
CREATE USER [JobPortal_App_User] FOR LOGIN [JobPortal_App_Login];
GO

-- *******************************************************************
-- TẠO PHÂN QUYỀN (DATABASE ROLE)
-- *******************************************************************
CREATE ROLE [db_AdminRole];
CREATE ROLE [db_EmployerRole];
CREATE ROLE [db_CandidateRole];
GO

-- Gán User vào các Role đã tạo
-- 1. Gán Admin User vào Admin Role 
ALTER ROLE [db_AdminRole] ADD MEMBER [JP_Admin_User];

-- 2. Gán Application User vào Role Employer và Candidate
ALTER ROLE [db_EmployerRole] ADD MEMBER [JobPortal_App_User];
ALTER ROLE [db_CandidateRole] ADD MEMBER [JobPortal_App_User];

EXEC sp_addrolemember 'db_owner', 'JP_Admin_User';
GO

-- *******************************************************************
-- CẤP QUYỀN THỰC THI (EXECUTE)
-- *******************************************************************
-- 1. Cấp quyền cho Candidate Role
GRANT EXECUTE ON OBJECT::usp_Candidate_ApplyJob TO [db_CandidateRole];
GRANT EXECUTE ON OBJECT::usp_Candidate_GetJobDetail TO [db_CandidateRole];
GRANT EXECUTE ON OBJECT::fn_SearchActiveJobs TO [db_CandidateRole];
GRANT EXECUTE ON OBJECT::fn_GetUnreadNotifications TO [db_CandidateRole];
GRANT EXECUTE ON OBJECT::usp_RegisterAccount TO [db_CandidateRole];
GO

-- 2. Cấp quyền cho Employer Role
GRANT EXECUTE ON OBJECT::usp_Employer_CreateJob TO [db_EmployerRole];
GRANT EXECUTE ON OBJECT::usp_Employer_UpdateJob TO [db_EmployerRole];
GRANT EXECUTE ON OBJECT::usp_Employer_UpdateApplicationStatus TO [db_EmployerRole];
GRANT EXECUTE ON OBJECT::fn_SearchActiveJobs TO [db_EmployerRole];
GRANT EXECUTE ON OBJECT::fn_GetUnreadNotifications TO [db_EmployerRole];
GRANT EXECUTE ON OBJECT::usp_RegisterAccount TO [db_EmployerRole];
GO

-- 3. Cấp quyền cho Admin Role
GRANT EXECUTE ON OBJECT::usp_Admin_ApproveJob TO [db_AdminRole];
GRANT EXECUTE ON OBJECT::usp_Admin_LockUnlockAccount TO [db_AdminRole];
GRANT EXECUTE ON OBJECT::usp_Admin_ArchiveOldNotifications TO [db_AdminRole];
GRANT EXECUTE ON OBJECT::usp_Admin_Statistics TO [db_AdminRole];
GO

-- *******************************************************************
-- THU HỒI QUYỀN TRUY CẬP (REVOKE)
-- *******************************************************************
REVOKE EXECUTE ON OBJECT::usp_RegisterAccount FROM [db_AdminRole];
GO

REVOKE EXECUTE ON OBJECT::usp_Employer_UpdateApplicationStatus FROM [db_CandidateRole];
GO