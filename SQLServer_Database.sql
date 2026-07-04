CREATE DATABASE RainfallForecastDB;
GO
USE RainfallForecastDB;
GO

CREATE TABLE Stations (
    StationID INT PRIMARY KEY,
    StationName NVARCHAR(100) NOT NULL,
    Region NVARCHAR(50) NOT NULL
);

INSERT INTO Stations VALUES
(1, N'Hà Nội', N'North'),
(2, N'Đà Nẵng', N'Central'),
(3, N'TP. Hồ Chí Minh', N'South');

CREATE TABLE Users (
    UserID INT IDENTITY PRIMARY KEY,
    Username NVARCHAR(50) UNIQUE NOT NULL,
    PasswordHash NVARCHAR(255) NOT NULL,
    Email NVARCHAR(100),
    Role NVARCHAR(20) CHECK (Role IN ('Admin','Customer')),
    Tier NVARCHAR(20) CHECK (Tier IN ('Free','Pro')),
    ExpiryDate DATE NULL,
    ProfileImage NVARCHAR(500),
    FullName NVARCHAR(100),
    Phone NVARCHAR(20),
    LastLoginAt DATETIME,
    LoginCount INT DEFAULT 0,
    Segment NVARCHAR(20) DEFAULT 'New'
);

INSERT INTO Users (Username,PasswordHash,Email,Role,Tier,ExpiryDate) VALUES
('admin','admin123','admin@mail.com','Admin','Pro','2099-12-31'),
('user_free','123','free@mail.com','Customer','Free',NULL),
('user_pro','123','pro@mail.com','Customer','Pro','2026-12-31');

CREATE TABLE RainfallData (
    LogID INT IDENTITY PRIMARY KEY,
    StationID INT NOT NULL,
    MeasureDate DATE NOT NULL,
    RainfallMM DECIMAL(6,2) NOT NULL,
    CONSTRAINT UQ_Station_Date UNIQUE (StationID,MeasureDate),
    FOREIGN KEY (StationID) REFERENCES Stations(StationID)
);

CREATE INDEX IX_Rainfall_StationDate
ON RainfallData(StationID,MeasureDate);

CREATE TABLE ServicePackages (
    PackageID INT IDENTITY PRIMARY KEY,
    PackageName NVARCHAR(50),
    DurationMonths INT,
    Price DECIMAL(10,2)
);

INSERT INTO ServicePackages VALUES
('Free',0,0),
('Pro Monthly',1,50000),
('Pro Quarterly',3,130000),
('Pro Yearly',12,500000);

CREATE TABLE Orders (
    OrderID INT IDENTITY PRIMARY KEY,
    UserID INT NOT NULL,
    OrderDate DATETIME DEFAULT GETDATE(),
    Amount DECIMAL(10,2),
    Status NVARCHAR(20) CHECK (Status IN ('Pending','Completed','Failed','Cancelled')),
    TransactionCode NVARCHAR(50) UNIQUE,
    PackageID INT DEFAULT 2,
    PaymentReference NVARCHAR(50) NULL,
    FOREIGN KEY (UserID) REFERENCES Users(UserID),
    FOREIGN KEY (PackageID) REFERENCES ServicePackages(PackageID)
);

CREATE UNIQUE NONCLUSTERED INDEX UX_Orders_PaymentRef
ON Orders(PaymentReference)
WHERE PaymentReference IS NOT NULL;

CREATE TABLE ForecastLogs (
    ForecastID INT IDENTITY PRIMARY KEY,
    StationID INT,
    ForecastMonth NVARCHAR(7),          -- 'yyyy-MM' (e.g. '2025-03')
    PredictedRainfall DECIMAL(6,2),
    RiskLevel NVARCHAR(50),
    CreatedAt DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (StationID) REFERENCES Stations(StationID)
);

INSERT INTO ForecastLogs (StationID,ForecastMonth,PredictedRainfall,RiskLevel) VALUES
(3,'2025-03',180,N'Mưa lớn'),
(2,'2025-03',250,N'Nguy cơ ngập');

CREATE TABLE WatchedStations (
    WatchID INT IDENTITY PRIMARY KEY,
    UserID INT NOT NULL,
    StationID INT NOT NULL,
    AddedAt DATETIME DEFAULT GETDATE(),
    IsActive BIT DEFAULT 1,
    CONSTRAINT UQ_Watch UNIQUE (UserID,StationID),
    FOREIGN KEY (UserID) REFERENCES Users(UserID),
    FOREIGN KEY (StationID) REFERENCES Stations(StationID)
);

CREATE INDEX IX_WatchedStations_User
ON WatchedStations(UserID);

CREATE TABLE ReportCart (
    CartID INT IDENTITY PRIMARY KEY,
    UserID INT NOT NULL,
    StationID INT NOT NULL,
    FromDate DATE NOT NULL,
    ToDate DATE NOT NULL,
    ReportType NVARCHAR(50) DEFAULT 'General',
    AddedAt DATETIME DEFAULT GETDATE(),
    IsAbandoned BIT DEFAULT 0,
    FOREIGN KEY (UserID) REFERENCES Users(UserID),
    FOREIGN KEY (StationID) REFERENCES Stations(StationID)
);

CREATE TABLE ForecastRequests (
    RequestID INT IDENTITY PRIMARY KEY,
    UserID INT NOT NULL,
    StationID INT NOT NULL,
    FromDate DATE,
    ToDate DATE,
    Status NVARCHAR(20)
        CHECK (Status IN ('PENDING','PROCESSING','READY','DELIVERED','CANCELLED'))
        DEFAULT 'PENDING',
    RequestedAt DATETIME DEFAULT GETDATE(),
    ProcessedAt DATETIME NULL,
    DeliveredAt DATETIME NULL,
    ResultJSON NVARCHAR(MAX),
    Notes NVARCHAR(500),
    FOREIGN KEY (UserID) REFERENCES Users(UserID),
    FOREIGN KEY (StationID) REFERENCES Stations(StationID)
);

CREATE INDEX IX_ForecastRequests_Status
ON ForecastRequests(Status);

CREATE TABLE RevenueTimeSeries (
    RevenueID INT IDENTITY PRIMARY KEY,
    RevenueMonth DATE UNIQUE NOT NULL,
    TotalRevenue DECIMAL(15,2) DEFAULT 0,
    NewSubscribers INT DEFAULT 0,
    Churned INT DEFAULT 0
);

CREATE TABLE MarketingEvents (
    EventID INT IDENTITY PRIMARY KEY,
    EventName NVARCHAR(100) NOT NULL,
    EventDate DATE NOT NULL,
    EventType NVARCHAR(30) NOT NULL
);

GO

IF OBJECT_ID('trg_DeleteUserRelatedData','TR') IS NOT NULL
DROP TRIGGER trg_DeleteUserRelatedData;
GO

CREATE TRIGGER trg_DeleteUserRelatedData
ON Users
INSTEAD OF DELETE
AS
BEGIN
SET NOCOUNT ON;

DELETE FROM ForecastRequests WHERE UserID IN (SELECT UserID FROM deleted);
DELETE FROM ReportCart WHERE UserID IN (SELECT UserID FROM deleted);
DELETE FROM WatchedStations WHERE UserID IN (SELECT UserID FROM deleted);
DELETE FROM Orders WHERE UserID IN (SELECT UserID FROM deleted);
DELETE FROM Users WHERE UserID IN (SELECT UserID FROM deleted);

END
GO

IF OBJECT_ID('trg_DeleteStationRelatedData','TR') IS NOT NULL
DROP TRIGGER trg_DeleteStationRelatedData;
GO

CREATE TRIGGER trg_DeleteStationRelatedData
ON Stations
INSTEAD OF DELETE
AS
BEGIN
SET NOCOUNT ON;

DELETE FROM ForecastRequests WHERE StationID IN (SELECT StationID FROM deleted);
DELETE FROM ReportCart WHERE StationID IN (SELECT StationID FROM deleted);
DELETE FROM WatchedStations WHERE StationID IN (SELECT StationID FROM deleted);
DELETE FROM ForecastLogs WHERE StationID IN (SELECT StationID FROM deleted);
DELETE FROM RainfallData WHERE StationID IN (SELECT StationID FROM deleted);
DELETE FROM Stations WHERE StationID IN (SELECT StationID FROM deleted);

END
GO

IF OBJECT_ID('trg_UpdateRevenue','TR') IS NOT NULL
DROP TRIGGER trg_UpdateRevenue;
GO

CREATE TRIGGER trg_UpdateRevenue
ON Orders
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON;

IF EXISTS(
    SELECT 1
    FROM inserted i
    JOIN deleted d ON i.OrderID=d.OrderID
    WHERE i.Status='Completed'
    AND d.Status<>'Completed'
)
BEGIN

DECLARE @date DATE = CAST(GETDATE() AS DATE);
DECLARE @rev DECIMAL(15,2);
DECLARE @cnt INT;

SELECT
@rev = SUM(i.Amount),
@cnt = COUNT(*)
FROM inserted i
JOIN deleted d ON i.OrderID=d.OrderID
WHERE i.Status='Completed'
AND d.Status<>'Completed';

IF EXISTS (SELECT 1 FROM RevenueTimeSeries WHERE RevenueMonth=@date)

UPDATE RevenueTimeSeries
SET
TotalRevenue = TotalRevenue + ISNULL(@rev,0),
NewSubscribers = NewSubscribers + @cnt
WHERE RevenueMonth=@date;

ELSE

INSERT INTO RevenueTimeSeries (RevenueMonth,TotalRevenue,NewSubscribers)
VALUES (@date,ISNULL(@rev,0),@cnt);

END
END
GO

CREATE PROCEDURE GetRainfallReport
AS
BEGIN

SELECT
s.StationName,
CONVERT(VARCHAR(7),r.MeasureDate,120) AS Month,
SUM(r.RainfallMM) AS TotalRainfall
FROM RainfallData r
JOIN Stations s ON r.StationID=s.StationID
GROUP BY
s.StationName,
CONVERT(VARCHAR(7),r.MeasureDate,120)
ORDER BY Month;

END
GO

CREATE PROCEDURE GetRevenueByMonth
@Months INT = 12
AS
BEGIN

SELECT TOP(@Months)
CONVERT(VARCHAR(7),RevenueMonth,120) AS Month,
SUM(TotalRevenue) AS Revenue,
SUM(NewSubscribers) AS NewSubs,
SUM(Churned) AS Churned
FROM RevenueTimeSeries
GROUP BY CONVERT(VARCHAR(7),RevenueMonth,120)
ORDER BY Month DESC;

END
GO

CREATE PROCEDURE GetTopWatchedStations
@N INT = 5
AS
BEGIN

SELECT TOP(@N)
s.StationName,
s.Region,
COUNT(w.WatchID) AS WatchCount
FROM WatchedStations w
JOIN Stations s ON w.StationID=s.StationID
WHERE w.IsActive=1
GROUP BY s.StationName,s.Region
ORDER BY WatchCount DESC;

END
GO

CREATE PROCEDURE GetAbandonedReports
AS
BEGIN

SELECT
rc.CartID,
u.Username,
u.Email,
s.StationName,
rc.ReportType,
rc.AddedAt
FROM ReportCart rc
JOIN Users u ON rc.UserID=u.UserID
JOIN Stations s ON rc.StationID=s.StationID
WHERE rc.IsAbandoned=1
ORDER BY rc.AddedAt DESC;

END
GO

INSERT INTO MarketingEvents (EventName,EventDate,EventType) VALUES
(N'Tết Nguyên Đán 2023','2023-01-22','holiday'),
(N'Tết Nguyên Đán 2024','2024-02-10','holiday'),
(N'Tết Nguyên Đán 2025','2025-01-29','holiday'),
(N'Bão Noru 2022','2022-09-27','typhoon'),
(N'Bão Molave 2023','2023-10-14','typhoon'),
(N'Bão Yagi 2024','2024-09-07','typhoon'),
(N'La Niña 2023','2023-07-01','la_nina'),
(N'El Niño 2024','2024-03-01','el_nino'),
(N'Lũ lụt miền Trung 2023','2023-10-10','flood'),
(N'Lũ quét miền Bắc 2024','2024-09-10','flood');

INSERT INTO RevenueTimeSeries (RevenueMonth,TotalRevenue,NewSubscribers,Churned) VALUES
('2023-01-01',150000,3,0),
('2023-02-01',200000,4,1),
('2023-03-01',250000,5,0),
('2023-04-01',180000,3,1),
('2023-05-01',300000,6,0),
('2023-06-01',350000,7,1),
('2023-07-01',420000,8,0),
('2023-08-01',400000,8,1),
('2023-09-01',380000,7,2),
('2023-10-01',290000,5,2),
('2023-11-01',310000,6,1),
('2023-12-01',480000,9,0),
('2024-01-01',500000,10,1),
('2024-02-01',460000,9,2),
('2024-03-01',390000,7,1),
('2024-04-01',420000,8,1),
('2024-05-01',510000,10,0),
('2024-06-01',580000,11,1),
('2024-07-01',620000,12,0),
('2024-08-01',610000,12,1),
('2024-09-01',590000,11,2),
('2024-10-01',530000,10,2),
('2024-11-01',560000,11,1),
('2024-12-01',700000,14,0);

INSERT INTO Orders (UserID,Amount,Status,TransactionCode,PackageID) VALUES
(2,50000,'Completed','TXN_2025_A9X',2),
(3,500000,'Completed','TXN_2025_B7Y',4);

INSERT INTO WatchedStations (UserID,StationID) VALUES
(2,1),(2,3),(3,1),(3,2),(3,3);

PRINT 'RainfallForecastDB fully created and seeded.';

-- ==========================================================================
-- Migration: Feature Upgrade Tables
-- Run this on: RainfallForecastDB
-- ==========================================================================

-- 1. Forecast User Ratings (Feature 3 — Forecast Feedback)
CREATE TABLE ForecastFeedback (
    FeedbackID  INT IDENTITY(1,1) PRIMARY KEY,
    UserID      INT NOT NULL,
    ForecastID  INT NOT NULL,
    Rating      TINYINT NOT NULL CHECK (Rating BETWEEN 1 AND 5),
    Comment     NVARCHAR(500) NULL,
    CreatedAt   DATETIME DEFAULT GETDATE(),
    CONSTRAINT FK_Feedback_User     FOREIGN KEY (UserID)     REFERENCES Users(UserID)        ON DELETE CASCADE,
    CONSTRAINT FK_Feedback_Forecast FOREIGN KEY (ForecastID) REFERENCES ForecastLogs(ForecastID) ON DELETE CASCADE,
    CONSTRAINT UQ_OneFeedbackPerUserForecast UNIQUE (UserID, ForecastID)
);

-- 2. User Alert Rules (Feature 4 — Alert Notifications)
CREATE TABLE AlertRules (
    AlertID     INT IDENTITY(1,1) PRIMARY KEY,
    UserID      INT NOT NULL,
    StationID   INT NOT NULL,
    ThresholdMM DECIMAL(8,2) NOT NULL,
    Condition   VARCHAR(2) NOT NULL CHECK (Condition IN ('>', '<')),
    IsActive    BIT DEFAULT 1,
    CreatedAt   DATETIME DEFAULT GETDATE(),
    CONSTRAINT FK_Alert_User    FOREIGN KEY (UserID)    REFERENCES Users(UserID)    ON DELETE CASCADE,
    CONSTRAINT FK_Alert_Station FOREIGN KEY (StationID) REFERENCES Stations(StationID) ON DELETE CASCADE
);

-- Verify
SELECT 'ForecastFeedback' AS TableName, COUNT(*) AS Rows FROM ForecastFeedback
UNION ALL
SELECT 'AlertRules',       COUNT(*) FROM AlertRules;

-- ==========================================================
-- Migration: Create UserFeedback table
-- Run this script in SQL Server Management Studio (SSMS)
-- against your Precipitation_Assignment database.
-- ==========================================================

IF NOT EXISTS (
    SELECT 1 FROM INFORMATION_SCHEMA.TABLES
    WHERE TABLE_NAME = 'UserFeedback'
)
BEGIN
    CREATE TABLE UserFeedback (
        FeedbackID  INT IDENTITY(1,1) PRIMARY KEY,
        UserID      INT           NOT NULL REFERENCES Users(UserID),
        Category    NVARCHAR(50)  NOT NULL DEFAULT 'General',
        Subject     NVARCHAR(200) NOT NULL,
        Content     NVARCHAR(MAX) NOT NULL,
        Status      NVARCHAR(20)  NOT NULL DEFAULT 'New',
        AdminNote   NVARCHAR(500) NULL,
        CreatedAt   DATETIME      NOT NULL DEFAULT GETDATE(),
        UpdatedAt   DATETIME      NULL
    );

    PRINT 'UserFeedback table created successfully.';
END
ELSE
BEGIN
    PRINT 'UserFeedback table already exists — skipped.';
END


-- ==========================================================
-- Migration: Create Vouchers table + Orders.VoucherCode column
-- ==========================================================

IF NOT EXISTS (
    SELECT 1 FROM INFORMATION_SCHEMA.TABLES
    WHERE TABLE_NAME = 'Vouchers'
)
BEGIN
    CREATE TABLE Vouchers (
        VoucherID    INT IDENTITY(1,1) PRIMARY KEY,
        Code         NVARCHAR(20)  UNIQUE NOT NULL,
        DiscountPct  INT           NOT NULL CHECK (DiscountPct BETWEEN 1 AND 100),
        MaxUsage     INT           NOT NULL DEFAULT 100,
        UsedCount    INT           NOT NULL DEFAULT 0,
        ExpiryDate   DATE          NOT NULL,
        CreatedAt    DATETIME      DEFAULT GETDATE(),
        Active       BIT           NOT NULL DEFAULT 1
    );
    PRINT 'Vouchers table created successfully.';
END
ELSE
BEGIN
    PRINT 'Vouchers table already exists — skipped.';
END

-- Add VoucherCode column to Orders (nullable, tracks which voucher was used)
IF NOT EXISTS (
    SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_NAME = 'Orders' AND COLUMN_NAME = 'VoucherCode'
)
BEGIN
    ALTER TABLE Orders ADD VoucherCode NVARCHAR(20) NULL;
    PRINT 'Added VoucherCode column to Orders.';
END

-- Add OriginalAmount column to Orders (stores price before discount)
IF NOT EXISTS (
    SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_NAME = 'Orders' AND COLUMN_NAME = 'OriginalAmount'
)
BEGIN
    ALTER TABLE Orders ADD OriginalAmount FLOAT NULL;
    PRINT 'Added OriginalAmount column to Orders.';
END
