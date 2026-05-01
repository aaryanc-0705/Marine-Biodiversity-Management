-- ============================================================
-- Marine Biodiversity Monitoring System
-- PostgreSQL Schema — DDL
-- Course: UCS310 – Database Management Systems
-- ============================================================

-- Drop tables in reverse dependency order (safe re-run)
DROP TABLE IF EXISTS ReportSighting    CASCADE;
DROP TABLE IF EXISTS ReportReading     CASCADE;
DROP TABLE IF EXISTS ReportLocation    CASCADE;
DROP TABLE IF EXISTS ResearcherLocation CASCADE;
DROP TABLE IF EXISTS Report            CASCADE;
DROP TABLE IF EXISTS SpeciesSighting   CASCADE;
DROP TABLE IF EXISTS OceanographicReading CASCADE;
DROP TABLE IF EXISTS Sensor            CASCADE;
DROP TABLE IF EXISTS Species           CASCADE;
DROP TABLE IF EXISTS MarineLocation    CASCADE;
DROP TABLE IF EXISTS Researcher        CASCADE;

-- ============================================================
-- 1. Researcher
-- ============================================================
CREATE TABLE Researcher (
    ResearcherID   SERIAL          PRIMARY KEY,
    Name           VARCHAR(100)    NOT NULL,
    Email          VARCHAR(100)    NOT NULL UNIQUE,
    Phone          VARCHAR(15),
    Affiliation    VARCHAR(150)    NOT NULL,
    Specialization VARCHAR(100)
);

-- ============================================================
-- 2. MarineLocation
-- ============================================================
CREATE TABLE MarineLocation (
    LocationID        SERIAL          PRIMARY KEY,
    Name              VARCHAR(100)    NOT NULL,
    GPS_Lat           DECIMAL(9,6)    NOT NULL,
    GPS_Long          DECIMAL(9,6)    NOT NULL,
    Depth_Min         DECIMAL(6,2)    NOT NULL CHECK (Depth_Min >= 0),
    Depth_Max         DECIMAL(6,2)    NOT NULL CHECK (Depth_Max > Depth_Min),
    Area_SqKm         DECIMAL(10,4)   CHECK (Area_SqKm > 0),
    Protection_Status VARCHAR(50)     CHECK (Protection_Status IN ('MPA','Open','Restricted'))
);

-- ============================================================
-- 3. Species
-- ============================================================
CREATE TABLE Species (
    SpeciesID           SERIAL          PRIMARY KEY,
    ScientificName      VARCHAR(150)    NOT NULL UNIQUE,
    CommonName          VARCHAR(100)    NOT NULL,
    Taxonomy_Group      VARCHAR(50)     NOT NULL,
    Conservation_Status VARCHAR(30)     CHECK (Conservation_Status IN ('LC','NT','VU','EN','CR','EX')),
    Description         TEXT
);

-- ============================================================
-- 4. Sensor
-- ============================================================
CREATE TABLE Sensor (
    SensorID           SERIAL          PRIMARY KEY,
    Type               VARCHAR(50)     NOT NULL,
    SerialNumber       VARCHAR(50)     NOT NULL UNIQUE,
    Installation_Date  DATE            NOT NULL,
    Calibration_Status VARCHAR(20)     CHECK (Calibration_Status IN ('Calibrated','Due','Faulty')),
    LocationID         INT             NOT NULL REFERENCES MarineLocation(LocationID) ON DELETE RESTRICT,
    ResearcherID       INT             NOT NULL REFERENCES Researcher(ResearcherID) ON DELETE RESTRICT
);

-- ============================================================
-- 5. OceanographicReading  (Weak Entity — existence depends on Sensor)
-- ============================================================
CREATE TABLE OceanographicReading (
    ReadingID   SERIAL          PRIMARY KEY,
    Timestamp   TIMESTAMP       NOT NULL,
    Value       DECIMAL(10,4)   NOT NULL,
    Unit        VARCHAR(20)     NOT NULL,
    SensorID    INT             NOT NULL REFERENCES Sensor(SensorID) ON DELETE CASCADE
);

-- ============================================================
-- 6. SpeciesSighting
-- ============================================================
CREATE TABLE SpeciesSighting (
    SightingID      SERIAL          PRIMARY KEY,
    Timestamp       TIMESTAMP       NOT NULL,
    Count           INT             NOT NULL CHECK (Count > 0),
    Health_Status   VARCHAR(20)     CHECK (Health_Status IN ('Healthy','Bleached','Dead')),
    Notes           TEXT,
    Photo_Reference VARCHAR(100),
    ResearcherID    INT             NOT NULL REFERENCES Researcher(ResearcherID) ON DELETE RESTRICT,
    LocationID      INT             NOT NULL REFERENCES MarineLocation(LocationID) ON DELETE RESTRICT,
    SpeciesID       INT             NOT NULL REFERENCES Species(SpeciesID) ON DELETE RESTRICT
);

-- ============================================================
-- 7. Report
-- ============================================================
CREATE TABLE Report (
    ReportID          SERIAL          PRIMARY KEY,
    Title             VARCHAR(200)    NOT NULL,
    Generation_Date   DATE            NOT NULL,
    Summary           TEXT,
    Recommendations   TEXT,
    ResearcherID      INT             NOT NULL REFERENCES Researcher(ResearcherID) ON DELETE RESTRICT
);

-- ============================================================
-- Junction Tables  (resolve M:N relationships)
-- ============================================================

-- 8. ResearcherLocation  (Researcher MONITORS MarineLocation)
CREATE TABLE ResearcherLocation (
    ResearcherID  INT     NOT NULL REFERENCES Researcher(ResearcherID) ON DELETE CASCADE,
    LocationID    INT     NOT NULL REFERENCES MarineLocation(LocationID) ON DELETE CASCADE,
    AssignedDate  DATE    NOT NULL,
    Role          VARCHAR(50),
    PRIMARY KEY (ResearcherID, LocationID)
);

-- 9. ReportLocation  (Report ANALYZES MarineLocation)
CREATE TABLE ReportLocation (
    ReportID    INT NOT NULL REFERENCES Report(ReportID) ON DELETE CASCADE,
    LocationID  INT NOT NULL REFERENCES MarineLocation(LocationID) ON DELETE CASCADE,
    PRIMARY KEY (ReportID, LocationID)
);

-- 10. ReportReading  (Report INCLUDES OceanographicReading)
CREATE TABLE ReportReading (
    ReportID   INT NOT NULL REFERENCES Report(ReportID) ON DELETE CASCADE,
    ReadingID  INT NOT NULL REFERENCES OceanographicReading(ReadingID) ON DELETE CASCADE,
    PRIMARY KEY (ReportID, ReadingID)
);

-- 11. ReportSighting  (Report INCLUDES SpeciesSighting)
CREATE TABLE ReportSighting (
    ReportID   INT NOT NULL REFERENCES Report(ReportID) ON DELETE CASCADE,
    SightingID INT NOT NULL REFERENCES SpeciesSighting(SightingID) ON DELETE CASCADE,
    PRIMARY KEY (ReportID, SightingID)
);

-- ============================================================
-- Indexes for frequently queried FK columns
-- ============================================================
CREATE INDEX idx_sensor_location     ON Sensor(LocationID);
CREATE INDEX idx_sensor_researcher   ON Sensor(ResearcherID);
CREATE INDEX idx_reading_sensor      ON OceanographicReading(SensorID);
CREATE INDEX idx_sighting_location   ON SpeciesSighting(LocationID);
CREATE INDEX idx_sighting_species    ON SpeciesSighting(SpeciesID);
CREATE INDEX idx_sighting_researcher ON SpeciesSighting(ResearcherID);
CREATE INDEX idx_report_researcher   ON Report(ResearcherID);
