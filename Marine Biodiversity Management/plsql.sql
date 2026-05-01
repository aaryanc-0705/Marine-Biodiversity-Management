-- ============================================================
-- Marine Biodiversity Monitoring System
-- PL/pgSQL — Stored Procedures, Functions, Triggers, Cursors
-- Course: UCS310 – Database Management Systems
-- ============================================================


-- ============================================================
-- STORED PROCEDURES
-- ============================================================

-- ------------------------------------------------------------
-- SP 1: Add a new Species Sighting (with validation)
-- ------------------------------------------------------------
CREATE OR REPLACE PROCEDURE sp_add_sighting(
    p_timestamp      TIMESTAMP,
    p_count          INT,
    p_health_status  VARCHAR,
    p_notes          TEXT,
    p_photo_ref      VARCHAR,
    p_researcher_id  INT,
    p_location_id    INT,
    p_species_id     INT
)
LANGUAGE plpgsql AS $$
BEGIN
    -- Validate researcher exists
    IF NOT EXISTS (SELECT 1 FROM Researcher WHERE ResearcherID = p_researcher_id) THEN
        RAISE EXCEPTION 'Researcher ID % does not exist.', p_researcher_id;
    END IF;

    -- Validate location exists
    IF NOT EXISTS (SELECT 1 FROM MarineLocation WHERE LocationID = p_location_id) THEN
        RAISE EXCEPTION 'Location ID % does not exist.', p_location_id;
    END IF;

    -- Validate species exists
    IF NOT EXISTS (SELECT 1 FROM Species WHERE SpeciesID = p_species_id) THEN
        RAISE EXCEPTION 'Species ID % does not exist.', p_species_id;
    END IF;

    INSERT INTO SpeciesSighting (
        Timestamp, Count, Health_Status, Notes, Photo_Reference,
        ResearcherID, LocationID, SpeciesID
    ) VALUES (
        p_timestamp, p_count, p_health_status, p_notes, p_photo_ref,
        p_researcher_id, p_location_id, p_species_id
    );

    RAISE NOTICE 'Sighting logged successfully at % for species %.', p_timestamp, p_species_id;
END;
$$;


-- ------------------------------------------------------------
-- SP 2: Register a new Sensor at a Location
-- ------------------------------------------------------------
CREATE OR REPLACE PROCEDURE sp_register_sensor(
    p_type               VARCHAR,
    p_serial_number      VARCHAR,
    p_installation_date  DATE,
    p_calibration_status VARCHAR,
    p_location_id        INT,
    p_researcher_id      INT
)
LANGUAGE plpgsql AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM Sensor WHERE SerialNumber = p_serial_number) THEN
        RAISE EXCEPTION 'Sensor with serial number % already registered.', p_serial_number;
    END IF;

    INSERT INTO Sensor (Type, SerialNumber, Installation_Date, Calibration_Status, LocationID, ResearcherID)
    VALUES (p_type, p_serial_number, p_installation_date, p_calibration_status, p_location_id, p_researcher_id);

    RAISE NOTICE 'Sensor % registered at location %.', p_serial_number, p_location_id;
END;
$$;


-- ------------------------------------------------------------
-- SP 3: Generate a Report and link Sightings and Readings
-- ------------------------------------------------------------
CREATE OR REPLACE PROCEDURE sp_generate_report(
    p_title          VARCHAR,
    p_summary        TEXT,
    p_recommendations TEXT,
    p_researcher_id  INT,
    p_location_id    INT
)
LANGUAGE plpgsql AS $$
DECLARE
    v_report_id  INT;
    v_sid        INT;
    v_rid        INT;
BEGIN
    -- Insert report
    INSERT INTO Report (Title, Generation_Date, Summary, Recommendations, ResearcherID)
    VALUES (p_title, CURRENT_DATE, p_summary, p_recommendations, p_researcher_id)
    RETURNING ReportID INTO v_report_id;

    -- Link to location
    INSERT INTO ReportLocation (ReportID, LocationID) VALUES (v_report_id, p_location_id);

    -- Auto-link all sightings at this location in the last 90 days
    FOR v_sid IN
        SELECT SightingID FROM SpeciesSighting
        WHERE LocationID = p_location_id
          AND Timestamp >= NOW() - INTERVAL '90 days'
    LOOP
        INSERT INTO ReportSighting (ReportID, SightingID) VALUES (v_report_id, v_sid)
        ON CONFLICT DO NOTHING;
    END LOOP;

    -- Auto-link all readings from sensors at this location in the last 90 days
    FOR v_rid IN
        SELECT r.ReadingID FROM OceanographicReading r
        JOIN Sensor s ON r.SensorID = s.SensorID
        WHERE s.LocationID = p_location_id
          AND r.Timestamp >= NOW() - INTERVAL '90 days'
    LOOP
        INSERT INTO ReportReading (ReportID, ReadingID) VALUES (v_report_id, v_rid)
        ON CONFLICT DO NOTHING;
    END LOOP;

    RAISE NOTICE 'Report "%" (ID: %) generated for location %.', p_title, v_report_id, p_location_id;
END;
$$;


-- ============================================================
-- FUNCTIONS
-- ============================================================

-- ------------------------------------------------------------
-- FN 1: Get average sensor reading for a sensor over N days
-- ------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_avg_reading(
    p_sensor_id INT,
    p_days      INT DEFAULT 30
)
RETURNS DECIMAL(10,4)
LANGUAGE plpgsql AS $$
DECLARE
    v_avg DECIMAL(10,4);
BEGIN
    SELECT AVG(Value)
    INTO v_avg
    FROM OceanographicReading
    WHERE SensorID = p_sensor_id
      AND Timestamp >= NOW() - (p_days || ' days')::INTERVAL;

    RETURN COALESCE(v_avg, 0);
END;
$$;


-- ------------------------------------------------------------
-- FN 2: Count total sightings of a species across all locations
-- ------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_total_species_sightings(
    p_species_id INT
)
RETURNS INT
LANGUAGE plpgsql AS $$
DECLARE
    v_count INT;
BEGIN
    SELECT COUNT(*) INTO v_count
    FROM SpeciesSighting
    WHERE SpeciesID = p_species_id;

    RETURN v_count;
END;
$$;


-- ------------------------------------------------------------
-- FN 3: Biodiversity index — distinct species count at a location
-- ------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_biodiversity_index(
    p_location_id INT
)
RETURNS INT
LANGUAGE plpgsql AS $$
DECLARE
    v_index INT;
BEGIN
    SELECT COUNT(DISTINCT SpeciesID)
    INTO v_index
    FROM SpeciesSighting
    WHERE LocationID = p_location_id;

    RETURN v_index;
END;
$$;


-- ------------------------------------------------------------
-- FN 4: Check if a location is under bleaching stress
--        Returns TRUE if >30% of recent sightings are Bleached
-- ------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_is_bleaching_alert(
    p_location_id INT,
    p_days        INT DEFAULT 30
)
RETURNS BOOLEAN
LANGUAGE plpgsql AS $$
DECLARE
    v_total    INT;
    v_bleached INT;
BEGIN
    SELECT COUNT(*) INTO v_total
    FROM SpeciesSighting
    WHERE LocationID = p_location_id
      AND Timestamp >= NOW() - (p_days || ' days')::INTERVAL;

    SELECT COUNT(*) INTO v_bleached
    FROM SpeciesSighting
    WHERE LocationID = p_location_id
      AND Health_Status = 'Bleached'
      AND Timestamp >= NOW() - (p_days || ' days')::INTERVAL;

    IF v_total = 0 THEN RETURN FALSE; END IF;
    RETURN (v_bleached::DECIMAL / v_total) > 0.30;
END;
$$;


-- ============================================================
-- TRIGGERS
-- ============================================================

-- ------------------------------------------------------------
-- TRG 1: Prevent inserting readings from Faulty sensors
-- ------------------------------------------------------------
CREATE OR REPLACE FUNCTION trg_fn_block_faulty_sensor_reading()
RETURNS TRIGGER LANGUAGE plpgsql AS $$
DECLARE
    v_status VARCHAR(20);
BEGIN
    SELECT Calibration_Status INTO v_status
    FROM Sensor WHERE SensorID = NEW.SensorID;

    IF v_status = 'Faulty' THEN
        RAISE EXCEPTION
            'Cannot log reading: Sensor % is marked as Faulty. Service the sensor first.',
            NEW.SensorID;
    END IF;

    RETURN NEW;
END;
$$;

CREATE OR REPLACE TRIGGER trg_block_faulty_sensor_reading
BEFORE INSERT ON OceanographicReading
FOR EACH ROW EXECUTE FUNCTION trg_fn_block_faulty_sensor_reading();


-- ------------------------------------------------------------
-- TRG 2: Auto-log bleaching alert when a bleached sighting is inserted
-- ------------------------------------------------------------
-- Audit log table for bleaching events
CREATE TABLE IF NOT EXISTS BleachingAlertLog (
    LogID       SERIAL      PRIMARY KEY,
    SightingID  INT         NOT NULL,
    LocationID  INT         NOT NULL,
    SpeciesID   INT         NOT NULL,
    AlertTime   TIMESTAMP   DEFAULT NOW(),
    Message     TEXT
);

CREATE OR REPLACE FUNCTION trg_fn_log_bleaching_alert()
RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN
    IF NEW.Health_Status = 'Bleached' THEN
        INSERT INTO BleachingAlertLog (SightingID, LocationID, SpeciesID, Message)
        VALUES (
            NEW.SightingID,
            NEW.LocationID,
            NEW.SpeciesID,
            'BLEACHING ALERT: Species ' || NEW.SpeciesID ||
            ' observed bleached at location ' || NEW.LocationID ||
            ' on ' || NEW.Timestamp::DATE
        );
    END IF;
    RETURN NEW;
END;
$$;

CREATE OR REPLACE TRIGGER trg_log_bleaching_alert
AFTER INSERT ON SpeciesSighting
FOR EACH ROW EXECUTE FUNCTION trg_fn_log_bleaching_alert();


-- ------------------------------------------------------------
-- TRG 3: Update sensor calibration status to 'Due'
--         if installation date is over 180 days ago on SELECT
--         (implemented as a function to call periodically)
-- ------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_refresh_calibration_status()
RETURNS VOID LANGUAGE plpgsql AS $$
BEGIN
    UPDATE Sensor
    SET Calibration_Status = 'Due'
    WHERE Calibration_Status = 'Calibrated'
      AND Installation_Date < CURRENT_DATE - INTERVAL '180 days';

    RAISE NOTICE 'Calibration statuses refreshed.';
END;
$$;


-- ============================================================
-- CURSORS  (as stored procedures using cursor logic)
-- ============================================================

-- ------------------------------------------------------------
-- CUR 1: Iterate all locations and print their biodiversity index
-- ------------------------------------------------------------
CREATE OR REPLACE PROCEDURE sp_cursor_biodiversity_report()
LANGUAGE plpgsql AS $$
DECLARE
    cur_loc     CURSOR FOR SELECT LocationID, Name FROM MarineLocation ORDER BY LocationID;
    v_loc_id    INT;
    v_loc_name  VARCHAR;
    v_index     INT;
BEGIN
    OPEN cur_loc;
    LOOP
        FETCH cur_loc INTO v_loc_id, v_loc_name;
        EXIT WHEN NOT FOUND;

        v_index := fn_biodiversity_index(v_loc_id);
        RAISE NOTICE 'Location: % | Distinct Species Observed: %', v_loc_name, v_index;
    END LOOP;
    CLOSE cur_loc;
END;
$$;


-- ------------------------------------------------------------
-- CUR 2: Cursor over all Endangered/Critically Endangered species
--         and print total sightings for each
-- ------------------------------------------------------------
CREATE OR REPLACE PROCEDURE sp_cursor_threatened_species_report()
LANGUAGE plpgsql AS $$
DECLARE
    cur_spp CURSOR FOR
        SELECT SpeciesID, CommonName, Conservation_Status
        FROM Species
        WHERE Conservation_Status IN ('EN', 'CR')
        ORDER BY Conservation_Status, CommonName;

    v_id     INT;
    v_name   VARCHAR;
    v_status VARCHAR;
    v_count  INT;
BEGIN
    OPEN cur_spp;
    LOOP
        FETCH cur_spp INTO v_id, v_name, v_status;
        EXIT WHEN NOT FOUND;

        v_count := fn_total_species_sightings(v_id);
        RAISE NOTICE '[%] % — Total Sightings: %', v_status, v_name, v_count;
    END LOOP;
    CLOSE cur_spp;
END;
$$;


-- ============================================================
-- TRANSACTION DEMO — ACID Properties
-- ============================================================
-- Example showing COMMIT / ROLLBACK / SAVEPOINT usage.
-- Run this block manually to observe transaction behaviour.

/*
BEGIN;
    SAVEPOINT sp_before_sighting;

    CALL sp_add_sighting(
        NOW(), 5, 'Healthy', 'Test sighting via transaction',
        NULL, 1, 1, 1
    );

       Simulate a conditional rollback
       ROLLBACK TO SAVEPOINT sp_before_sighting;

COMMIT;

============================================================
    USEFUL SELECT QUERIES
============================================================

Q1: All sightings with researcher and species info (JOIN)
    SELECT ss.SightingID, ss.Timestamp, r.Name AS Researcher,
            sp.CommonName AS Species, ml.Name AS Location,
            ss.Count, ss.Health_Status
    FROM SpeciesSighting ss
    JOIN Researcher r    ON ss.ResearcherID = r.ResearcherID
    JOIN Species sp      ON ss.SpeciesID = sp.SpeciesID
    JOIN MarineLocation ml ON ss.LocationID = ml.LocationID
    ORDER BY ss.Timestamp DESC;


Q2: Locations with bleaching alert active
   SELECT LocationID, Name
   FROM MarineLocation
   WHERE fn_is_bleaching_alert(LocationID, 90);

Q3: Average temperature readings per sensor (aggregate + GROUP BY)
   SELECT s.SensorID, s.SerialNumber, s.Type, AVG(r.Value) AS AvgValue, r.Unit
   FROM OceanographicReading r
   JOIN Sensor s ON r.SensorID = s.SensorID
   GROUP BY s.SensorID, s.SerialNumber, s.Type, r.Unit
   HAVING AVG(r.Value) IS NOT NULL;

   Q4: Subquery — species never sighted
   SELECT SpeciesID, CommonName FROM Species
   WHERE SpeciesID NOT IN (SELECT DISTINCT SpeciesID FROM SpeciesSighting);

Q5: Reports and how many sightings they include (GROUP BY + HAVING)
   SELECT r.ReportID, r.Title, COUNT(rs.SightingID) AS SightingCount
   FROM Report r
   LEFT JOIN ReportSighting rs ON r.ReportID = rs.ReportID
   GROUP BY r.ReportID, r.Title
   HAVING COUNT(rs.SightingID) > 0
   ORDER BY SightingCount DESC;

Q6: VIEW — threatened species sighting summary
   CREATE OR REPLACE VIEW v_threatened_sightings AS
   SELECT sp.SpeciesID, sp.CommonName, sp.Conservation_Status,
          COUNT(ss.SightingID) AS TotalSightings,
          MAX(ss.Timestamp) AS LastSeen
   FROM Species sp
   LEFT JOIN SpeciesSighting ss ON sp.SpeciesID = ss.SpeciesID
   WHERE sp.Conservation_Status IN ('VU','EN','CR')
   GROUP BY sp.SpeciesID, sp.CommonName, sp.Conservation_Status;
*/


