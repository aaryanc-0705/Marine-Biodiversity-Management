-- ============================================================
-- Marine Biodiversity Monitoring System
-- Seed Data — Sample INSERT statements
-- ============================================================

-- 1. Researchers
INSERT INTO Researcher (Name, Email, Phone, Affiliation, Specialization) VALUES
('Dr. Anika Sharma',   'anika.sharma@ncmrwf.gov.in',  '+91-9876543210', 'National Centre for Medium Range Weather Forecasting', 'Coral Reef Ecology'),
('Prof. Rajan Mehta',  'rajan.mehta@iitb.ac.in',      '+91-9823456781', 'IIT Bombay',                                           'Marine Mammal Biology'),
('Dr. Priya Nair',     'priya.nair@cmlre.gov.in',      '+91-9812345678', 'Centre for Marine Living Resources and Ecology',       'Oceanography'),
('Arjun Kapoor',       'arjun.kapoor@wildlife.org',    '+91-9801234567', 'Wildlife Institute of India',                          'Fish Taxonomy'),
('Dr. Sunita Verma',   'sunita.verma@teri.res.in',     '+91-9790123456', 'The Energy and Resources Institute',                   'Conservation Biology');

-- 2. Marine Locations
INSERT INTO MarineLocation (Name, GPS_Lat, GPS_Long, Depth_Min, Depth_Max, Area_SqKm, Protection_Status) VALUES
('Lakshadweep Coral Atoll',     10.5667,  72.6417,   0.5,   40.0,  32.0,  'MPA'),
('Gulf of Mannar Reef Zone',    9.1000,   79.0000,   1.0,   25.0,  560.0, 'MPA'),
('Andaman Deep Channel',        11.7000,  92.7000,  10.0,  200.0,  125.0, 'Restricted'),
('Malvan Marine Sanctuary',     16.0600,  73.4700,   0.5,   18.0,   29.1, 'MPA'),
('Pondicherry Nearshore Zone',  11.9340,  79.8290,   0.2,   12.0,   15.5, 'Open');

-- 3. Species
INSERT INTO Species (ScientificName, CommonName, Taxonomy_Group, Conservation_Status, Description) VALUES
('Acropora cervicornis',      'Staghorn Coral',       'Coral',       'CR', 'Fast-growing branching coral, highly susceptible to bleaching.'),
('Chelonia mydas',            'Green Sea Turtle',     'Reptile',     'EN', 'Herbivorous sea turtle; key indicator of seagrass health.'),
('Rhincodon typus',           'Whale Shark',          'Fish',        'EN', 'Largest fish species; filter feeder on plankton.'),
('Dugong dugon',              'Dugong',               'Mammal',      'VU', 'Marine herbivore dependent on seagrass meadows.'),
('Panulirus homarus',         'Scalloped Spiny Lobster', 'Crustacean','LC', 'Commercially important reef crustacean.'),
('Tridacna gigas',            'Giant Clam',           'Mollusc',     'VU', 'Largest bivalve; symbiotic with zooxanthellae.'),
('Amphiprion ocellaris',      'Clownfish',            'Fish',        'LC', 'Iconic coral reef fish, anemone symbiont.');

-- 4. Sensors
INSERT INTO Sensor (Type, SerialNumber, Installation_Date, Calibration_Status, LocationID, ResearcherID) VALUES
('Temperature',  'SN-TEMP-001', '2024-01-15', 'Calibrated', 1, 1),
('pH',           'SN-PH-002',   '2024-01-15', 'Calibrated', 1, 1),
('Salinity',     'SN-SAL-003',  '2024-02-10', 'Due',        2, 3),
('Temperature',  'SN-TEMP-004', '2024-03-01', 'Calibrated', 3, 2),
('Turbidity',    'SN-TURB-005', '2024-03-20', 'Faulty',     4, 4),
('pH',           'SN-PH-006',   '2024-04-05', 'Calibrated', 5, 3),
('Salinity',     'SN-SAL-007',  '2024-04-10', 'Calibrated', 2, 1);

-- 5. Oceanographic Readings
INSERT INTO OceanographicReading (Timestamp, Value, Unit, SensorID) VALUES
('2024-05-01 08:00:00', 28.4,  '°C',  1),
('2024-05-01 12:00:00', 29.1,  '°C',  1),
('2024-05-01 16:00:00', 28.8,  '°C',  1),
('2024-05-01 08:00:00', 8.10,  'pH',  2),
('2024-05-01 12:00:00', 8.05,  'pH',  2),
('2024-05-02 08:00:00', 35.20, 'ppt', 3),
('2024-05-02 12:00:00', 35.45, 'ppt', 3),
('2024-05-03 10:00:00', 26.9,  '°C',  4),
('2024-05-03 14:00:00', 27.3,  '°C',  4),
('2024-05-05 09:00:00', 7.98,  'pH',  6),
('2024-05-06 08:00:00', 34.80, 'ppt', 7),
('2024-05-07 11:00:00', 29.5,  '°C',  1);

-- 6. Species Sightings
INSERT INTO SpeciesSighting (Timestamp, Count, Health_Status, Notes, Photo_Reference, ResearcherID, LocationID, SpeciesID) VALUES
('2024-05-01 09:30:00', 12, 'Healthy',  'Colony thriving post-monsoon.',          'img_001.jpg', 1, 1, 1),
('2024-05-01 10:15:00',  3, 'Healthy',  'Juvenile turtles near seagrass bed.',    'img_002.jpg', 1, 1, 2),
('2024-05-02 07:45:00',  1, 'Healthy',  'Whale shark circling surface plankton.', 'img_003.jpg', 2, 2, 3),
('2024-05-02 11:00:00',  2, 'Healthy',  'Dugong pair in seagrass meadow.',        'img_004.jpg', 3, 2, 4),
('2024-05-03 14:00:00',  8, 'Bleached', 'Signs of thermal stress observed.',      'img_005.jpg', 4, 3, 1),
('2024-05-04 09:00:00', 15, 'Healthy',  'Dense clownfish cluster.',               'img_006.jpg', 1, 4, 7),
('2024-05-04 10:30:00',  4, 'Healthy',  'Giant clams in good condition.',         'img_007.jpg', 5, 4, 6),
('2024-05-05 08:00:00',  6, 'Healthy',  'Lobster colony under reef ledge.',       'img_008.jpg', 3, 5, 5),
('2024-05-06 09:15:00',  2, 'Bleached', 'Coral colony partially bleached.',      'img_009.jpg', 2, 1, 1),
('2024-05-07 07:30:00',  1, 'Healthy',  'Green turtle foraging near reef edge.', 'img_010.jpg', 4, 2, 2);

-- 7. Reports
INSERT INTO Report (Title, Generation_Date, Summary, Recommendations, ResearcherID) VALUES
(
    'Lakshadweep Coral Health Assessment – Q2 2024',
    '2024-06-01',
    'Coral cover remains moderate at 58%. Bleaching stress observed in northern sector. Temperature anomalies detected in May.',
    'Increase monitoring frequency in northern sector. Enforce no-anchor zones within 500m of reef edge.',
    1
),
(
    'Gulf of Mannar Megafauna Survey – May 2024',
    '2024-06-05',
    'Two dugong individuals confirmed in seagrass zone. One whale shark encounter recorded. Seagrass cover stable at 72%.',
    'Expand seagrass protection buffer. Coordinate with fisheries department on trawl exclusion zones.',
    2
),
(
    'Andaman Deep Channel Thermal Profile Report',
    '2024-06-10',
    'Temperature readings at 50m depth show 1.2°C above seasonal norm. Species diversity index slightly decreased.',
    'Deploy additional deep-water sensors. Flag channel for elevated thermal alert in IUCN reporting.',
    3
);

-- 8. ResearcherLocation (monitoring assignments)
INSERT INTO ResearcherLocation (ResearcherID, LocationID, AssignedDate, Role) VALUES
(1, 1, '2024-01-01', 'Lead Researcher'),
(1, 4, '2024-03-15', 'Co-Investigator'),
(2, 2, '2024-01-01', 'Lead Researcher'),
(2, 3, '2024-02-01', 'Visiting Scientist'),
(3, 2, '2024-01-15', 'Data Analyst'),
(3, 5, '2024-04-01', 'Lead Researcher'),
(4, 3, '2024-03-01', 'Field Technician'),
(4, 4, '2024-03-20', 'Field Technician'),
(5, 1, '2024-02-01', 'Conservation Advisor'),
(5, 5, '2024-04-10', 'Data Analyst');

-- 9. ReportLocation
INSERT INTO ReportLocation (ReportID, LocationID) VALUES
(1, 1),
(2, 2),
(3, 3);

-- 10. ReportReading
INSERT INTO ReportReading (ReportID, ReadingID) VALUES
(1, 1),(1, 2),(1, 3),(1, 4),(1, 5),(1, 12),
(2, 6),(2, 7),
(3, 8),(3, 9);

-- 11. ReportSighting
INSERT INTO ReportSighting (ReportID, SightingID) VALUES
(1, 1),(1, 2),(1, 6),(1, 9),
(2, 3),(2, 4),(2, 10),
(3, 5);
