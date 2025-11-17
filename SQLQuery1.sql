IF DB_ID(N'Hospital') IS NULL
    CREATE DATABASE Hospital;
GO
USE Hospital;
GO

IF OBJECT_ID('dbo.DoctorsSpecializations') IS NOT NULL DROP TABLE dbo.DoctorsSpecializations;
IF OBJECT_ID('dbo.Vacations') IS NOT NULL DROP TABLE dbo.Vacations;
IF OBJECT_ID('dbo.Donations') IS NOT NULL DROP TABLE dbo.Donations;
IF OBJECT_ID('dbo.Wards') IS NOT NULL DROP TABLE dbo.Wards;
IF OBJECT_ID('dbo.Doctors') IS NOT NULL DROP TABLE dbo.Doctors;
IF OBJECT_ID('dbo.Specializations') IS NOT NULL DROP TABLE dbo.Specializations;
IF OBJECT_ID('dbo.Sponsors') IS NOT NULL DROP TABLE dbo.Sponsors;
IF OBJECT_ID('dbo.Departments') IS NOT NULL DROP TABLE dbo.Departments;
GO

CREATE TABLE Departments(
    Id INT IDENTITY PRIMARY KEY,
    Name NVARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE Doctors(
    Id INT IDENTITY PRIMARY KEY,
    Name NVARCHAR(100) NOT NULL,
    Surname NVARCHAR(100) NOT NULL,
    Salary MONEY NOT NULL CHECK (Salary > 0),
    Premium MONEY NOT NULL CONSTRAINT DF_Doctors_Premium DEFAULT(0) CHECK (Premium >= 0)
);

CREATE TABLE Specializations(
    Id INT IDENTITY PRIMARY KEY,
    Name NVARCHAR(100) NOT NULL UNIQUE,
    SeverityMin INT NOT NULL DEFAULT 1
);

CREATE TABLE DoctorsSpecializations(
    Id INT IDENTITY PRIMARY KEY,
    DoctorId INT NOT NULL REFERENCES Doctors(Id),
    SpecializationId INT NOT NULL REFERENCES Specializations(Id)
);

CREATE TABLE Sponsors(
    Id INT IDENTITY PRIMARY KEY,
    Name NVARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE Donations(
    Id INT IDENTITY PRIMARY KEY,
    DepartmentId INT NOT NULL REFERENCES Departments(Id),
    SponsorId INT NOT NULL REFERENCES Sponsors(Id),
    Amount MONEY NOT NULL CHECK (Amount > 0),
    [Date] DATE NOT NULL DEFAULT(GETDATE()) CHECK ([Date] <= GETDATE())
);

CREATE TABLE Vacations(
    Id INT IDENTITY PRIMARY KEY,
    DoctorId INT NOT NULL REFERENCES Doctors(Id),
    StartDate DATE NOT NULL,
    EndDate DATE NOT NULL,
    CONSTRAINT CK_Vacations_Dates CHECK (EndDate > StartDate)
);

CREATE TABLE Wards(
    Id INT IDENTITY PRIMARY KEY,
    Name NVARCHAR(20) NOT NULL UNIQUE,
    DepartmentId INT NOT NULL REFERENCES Departments(Id),
    Building NVARCHAR(20) NOT NULL
);

CREATE TABLE Examinations(
    Id INT IDENTITY PRIMARY KEY,
    DoctorId INT NOT NULL REFERENCES Doctors(Id),
    DepartmentId INT NOT NULL REFERENCES Departments(Id),
    WardId INT NULL REFERENCES Wards(Id),
    SpecializationId INT NOT NULL REFERENCES Specializations(Id),
    DiseaseName NVARCHAR(100) NOT NULL,
    Severity INT NOT NULL,
    IsContagious BIT NOT NULL DEFAULT 0,
    ExamDate DATE NOT NULL
);
GO

INSERT INTO Departments(Name) VALUES
(N'Intensive Treatment'),
(N'Cardiology'),
(N'Neurology');

INSERT INTO Doctors(Name, Surname, Salary, Premium) VALUES
(N'Helen', N'Williams', 4000, 500),
(N'John', N'Doe', 3500, 0),
(N'Emily', N'Clark', 4200, 700),
(N'Michael', N'Brown', 3900, 0);

INSERT INTO Specializations(Name, SeverityMin) VALUES
(N'Therapy', 2),
(N'Cardiology', 3),
(N'Neurology', 4),
(N'Intensive Care', 4);

INSERT INTO DoctorsSpecializations(DoctorId, SpecializationId) VALUES
(1, 4),
(1, 2),
(2, 1),
(3, 2),
(3, 3),
(4, 1);

INSERT INTO Sponsors(Name) VALUES
(N'Umbrella Corporation'),
(N'Wayne Foundation'),
(N'OsCorp');

INSERT INTO Wards(Name, DepartmentId, Building) VALUES
(N'ICU-1', 1, N'A'),
(N'ICU-2', 1, N'A'),
(N'Cardio-1', 2, N'B'),
(N'Neuro-1', 3, N'C');

INSERT INTO Vacations(DoctorId, StartDate, EndDate) VALUES
(2, '2025-01-10', '2025-02-05');

INSERT INTO Donations(DepartmentId, SponsorId, Amount, [Date]) VALUES
(1, 1, 150000, DATEADD(DAY, -20, GETDATE())),
(2, 2, 60000, DATEADD(MONTH, -2, GETDATE())),
(3, 1, 80000, DATEADD(DAY, -5, GETDATE())),
(1, 3, 95000, DATEADD(MONTH, -4, GETDATE()));

INSERT INTO Examinations(DoctorId, DepartmentId, WardId, SpecializationId, DiseaseName, Severity, IsContagious, ExamDate) VALUES
(1, 1, 1, 4, N'Lung Failure', 5, 0, GETDATE()),
(1, 1, 2, 4, N'Sepsis', 4, 1, DATEADD(DAY, -10, GETDATE())),
(1, 2, 3, 2, N'Heart Attack', 4, 0, DATEADD(DAY, -30, GETDATE())),
(2, 2, 3, 1, N'Flu', 2, 1, DATEADD(DAY, -40, GETDATE())),
(3, 3, 4, 3, N'Migraine', 3, 0, DATEADD(MONTH, -5, GETDATE())),
(4, 2, 3, 1, N'COVID-27', 4, 1, DATEADD(DAY, -60, GETDATE()));
GO

SELECT d.Name + N' ' + d.Surname AS FullName, s.Name AS Specialization
FROM Doctors d
JOIN DoctorsSpecializations ds ON ds.DoctorId = d.Id
JOIN Specializations s ON s.Id = ds.SpecializationId;

SELECT d.Surname, d.Salary + d.Premium AS TotalPay
FROM Doctors d
WHERE NOT EXISTS (
    SELECT 1 FROM Vacations v
    WHERE v.DoctorId = d.Id
      AND GETDATE() BETWEEN v.StartDate AND v.EndDate
);

SELECT w.Name
FROM Wards w
JOIN Departments dep ON dep.Id = w.DepartmentId
WHERE dep.Name = N'Intensive Treatment';

SELECT DISTINCT dep.Name
FROM Donations don
JOIN Departments dep ON dep.Id = don.DepartmentId
JOIN Sponsors sp ON sp.Id = don.SponsorId
WHERE sp.Name = N'Umbrella Corporation';

SELECT dep.Name AS Department, sp.Name AS Sponsor, don.Amount, don.[Date]
FROM Donations don
JOIN Departments dep ON dep.Id = don.DepartmentId
JOIN Sponsors sp ON sp.Id = don.SponsorId
WHERE don.[Date] >= DATEADD(MONTH, -1, GETDATE());

SELECT DISTINCT d.Surname, dep.Name AS Department
FROM Examinations e
JOIN Doctors d ON d.Id = e.DoctorId
JOIN Departments dep ON dep.Id = e.DepartmentId
WHERE DATEPART(WEEKDAY, e.ExamDate) NOT IN (1, 7);

SELECT DISTINCT w.Name, w.Building
FROM Examinations e
JOIN Doctors d ON d.Id = e.DoctorId
JOIN Wards w ON w.Id = e.WardId
WHERE d.Name = N'Helen' AND d.Surname = N'Williams';

SELECT DISTINCT dep.Name AS Department, d.Name, d.Surname
FROM Donations don
JOIN Departments dep ON dep.Id = don.DepartmentId
JOIN Examinations e ON e.DepartmentId = dep.Id
JOIN Doctors d ON d.Id = e.DoctorId
WHERE don.Amount > 100000;

SELECT DISTINCT dep.Name
FROM Doctors d
JOIN Examinations e ON e.DoctorId = d.Id
JOIN Departments dep ON dep.Id = e.DepartmentId
WHERE d.Premium = 0;

SELECT DISTINCT s.Name
FROM Examinations e
JOIN Specializations s ON s.Id = e.SpecializationId
WHERE e.Severity > 3;

SELECT DISTINCT dep.Name AS Department, e.DiseaseName
FROM Examinations e
JOIN Departments dep ON dep.Id = e.DepartmentId
WHERE e.ExamDate >= DATEADD(MONTH, -6, GETDATE());

SELECT DISTINCT dep.Name AS Department, w.Name AS Ward
FROM Examinations e
JOIN Departments dep ON dep.Id = e.DepartmentId
LEFT JOIN Wards w ON w.Id = e.WardId
WHERE e.IsContagious = 1;