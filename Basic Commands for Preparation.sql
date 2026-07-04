USE RainfallForecastDB;
GO

IF EXISTS (SELECT name FROM sys.databases WHERE name = 'RainfallForecastDB')
BEGIN
    DROP DATABASE RainfallForecastDB;
END
GO

SELECT * FROM ...;

UPDATE ...
SET ...
WHERE ...

DELETE FROM ....
WHERE ...;

DBCC CHECKIDENT ('....', RESEED, ....);