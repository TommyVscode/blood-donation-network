-- ============================================================
-- Blood Donation Network — Database Project (MySQL)
-- Course: CSE384 Database Design Lab, Southeast University
-- Section: 4, Group: 3
--
-- Group members:
--   MD. Shahadat Hossen    (2024000000252) — Requirement analysis, ER diagram, CREATE TABLE
--   Tarikul Islam Tamim    (2024000000257) — Sample data (INSERT statements)
--   Jobaer Al Nabil        (2024000000265) — Testing
--
-- Code extracted from the project report (19 September 2026):
-- DDL and INSERT samples from report text, 29 queries from screenshots.
-- ============================================================

-- ============================================================
-- PART 2: INSERT Statements (sample data — Tarikul's contribution)
-- 482 rows in total. Report shows the first rows of each table;
-- the full script was in the file 02_data.sql.
-- ============================================================

-- Blood groups (8 rows in total)
INSERT INTO BloodGroup (BloodGroupID, GroupName, ABOType, RhFactor) VALUES
(1, 'A+', 'A', '+'),
(2, 'A-', 'A', '-'),
(3, 'B+', 'B', '+'),
(4, 'B-', 'B', '-');
-- ... (8 rows in total)

-- Compatible groups (27 rows in total)
INSERT INTO CompatibleGroup (DonorGroupID, RecipientGroupID) VALUES
(1, 1),
(1, 5),
(2, 1),
(2, 2);
-- ... (27 rows in total)

-- Blood banks (10 rows in total)
INSERT INTO BloodBank (BankID, BankName, City, Area, Phone, Email, EstablishedDate, StorageCapacity) VALUES
(1, 'Sandhani Central Blood Bank', 'Dhaka', 'Dhaka Medical College', '+8802955101', 'info@sandhani-dhaka.org', '1978-03-21', 900),
(2, 'Quantum Blood Bank', 'Dhaka', 'Shantinagar', '+8802833102', 'contact@quantumblood.org', '1997-11-05', 750),
(3, 'Red Crescent Blood Centre', 'Dhaka', 'Mohammadpur', '+8802912103', 'blood@redcrescent-dh.org', '1985-06-14', 800),
(4, 'Chattogram Blood Foundation', 'Chattogram', 'Panchlaish', '+8803162104', 'help@ctgbloodfoundation.org', '2001-02-09', 500);
-- ... (10 rows in total)

-- Staff (22 rows in total)
INSERT INTO Staff (StaffID, BankID, FullName, Role, Phone, Email, HireDate, Salary, SupervisorID) VALUES
(1, 1, 'Dr. Rafiqul Islam', 'Manager', '+8801711200101', 'rafiqul.islam@sandhani-dhaka.org', '2014-02-10', 78000, NULL),
(2, 1, 'Nusrat Jahan', 'Lab Officer', '+8801711200102', 'nusrat.jahan@sandhani-dhaka.org', '2017-06-01', 46000, 1),
(3, 1, 'Mahbub Alam', 'Technician', '+8801711200103', 'mahbub.alam@sandhani-dhaka.org', '2019-09-15', 32000, 2),
(4, 2, 'Dr. Shahnaz Parvin', 'Manager', '+8801711200104', 'shahnaz.parvin@quantumblood.org', '2013-11-20', 81000, NULL);
-- ... (22 rows in total)

-- Donors (32 rows in total)
INSERT INTO Donor (DonorID, FullName, Gender, DateOfBirth, BloodGroupID, Phone, Email, City, Address, WeightKG, RegistrationDate, IsActive) VALUES
(1, 'Md. Ariful Islam', 'Male', '1996-04-12', 7, '+8801911000137', 'ariful.islam@gmail.com', 'Dhaka', 'House 11, Road 2, Dhaka', 72.5, '2021-01-15', 1),
(2, 'Sharmin Akter', 'Female', '1999-08-30', 1, '+8801911000274', 'sharmin.akter@gmail.com', 'Dhaka', 'House 12, Road 3, Dhaka', 55.0, '2021-03-02', 1),
(3, 'Tanjim Hossain', 'Male', '1994-12-05', 3, '+8801911000411', 'tanjim.hossain@gmail.com', 'Dhaka', 'House 13, Road 4, Dhaka', 78.0, '2020-11-19', 1),
(4, 'Nabila Rahman', 'Female', '2000-02-18', 5, '+8801911000548', 'nabila.rahman@gmail.com', 'Dhaka', 'House 14, Road 5, Dhaka', 52.5, '2022-05-10', 1);
-- ... (32 rows in total)

-- Campaigns (12 rows in total)
INSERT INTO Campaign (CampaignID, Title, BankID, VenueName, City, StartDate, EndDate, TargetUnits) VALUES
(1, 'World Blood Donor Day Drive 2026', 1, 'Dhaka University TSC', 'Dhaka', '2026-06-14', '2026-06-15', 120),
(2, 'Winter Blood Camp 2025', 2, 'Quantum Foundation Auditorium', 'Dhaka', '2025-12-19', '2025-12-20', 80),
(3, 'Southeast University Blood Camp', 3, 'Southeast University Campus', 'Dhaka', '2026-03-10', '2026-03-11', 90),
(4, 'Chattogram Port Workers Drive', 4, 'CPA Community Centre', 'Chattogram', '2026-02-05', '2026-02-06', 70);
-- ... (12 rows in total)

-- Donations (126 rows in total)
INSERT INTO Donation (DonationID, DonorID, BankID, CampaignID, DonationDate, VolumeML, HemoglobinLevel, Status) VALUES
(1, 1, 3, NULL, '2025-05-08', 450, 15.91, 'Accepted'),
(2, 1, 1, NULL, '2025-08-20', 450, 15.41, 'Accepted'),
(3, 1, 2, 2, '2025-12-19', 350, 16.61, 'Accepted'),
(4, 1, 1, NULL, '2026-04-18', 450, 12.83, 'Accepted');
-- ... (126 rows in total)

-- Blood units / bags (117 rows in total)
INSERT INTO BloodUnit (UnitID, DonationID, BankID, ComponentType, VolumeML, ExpiryDate, Status) VALUES
(1, 1, 3, 'Red Cells', 450, '2025-06-19', 'Expired'),
(2, 2, 1, 'Red Cells', 450, '2025-10-01', 'Issued'),
(3, 3, 2, 'Whole Blood', 350, '2026-01-23', 'Issued'),
(4, 4, 1, 'Red Cells', 450, '2026-05-30', 'Issued');
-- ... (117 rows in total)

-- Hospitals (14 rows in total)
INSERT INTO Hospital (HospitalID, HospitalName, HospitalType, City, Address, Phone, ContactPerson) VALUES
(1, 'Dhaka Medical College Hospital', 'Government', 'Dhaka', 'Bakshibazar, Dhaka-1000', '+8802955301', 'Dr. Aminul Haque'),
(2, 'Square Hospitals Ltd.', 'Private', 'Dhaka', '18/F Bir Uttam Qazi Nuruzzaman Rd', '+8802814302', 'Dr. Sabrina Rahman'),
(3, 'National Institute of Cardiovascular Diseases', 'Specialized', 'Dhaka', 'Sher-e-Bangla Nagar, Dhaka', '+8802913303', 'Dr. Mizanur Rahman'),
(4, 'Bangabandhu Sheikh Mujib Medical University', 'Government', 'Dhaka', 'Shahbagh, Dhaka-1000', '+8802966304', 'Dr. Nasima Sultana');
-- ... (14 rows in total)

-- Blood requests (60 rows in total)
INSERT INTO BloodRequest (RequestID, HospitalID, BloodGroupID, PatientName, PatientAge, UnitsRequired, Urgency, RequestDate, RequiredByDate, Status) VALUES
(1, 6, 1, 'Rehana Begum', 18, 2, 'Critical', '2025-05-07', '2025-05-08', 'Approved'),
(2, 11, 5, 'Abul Uddin', 25, 2, 'Normal', '2026-06-26', '2026-07-01', 'Fulfilled'),
(3, 2, 8, 'Rokeya Akter', 32, 2, 'High', '2025-08-30', '2025-09-01', 'Approved'),
(4, 7, 2, 'Sumon Rahman', 39, 2, 'Critical', '2026-07-28', '2026-07-29', 'Pending');
-- ... (60 rows in total)

-- Issues (54 rows in total)
INSERT INTO Issue (IssueID, RequestID, UnitID, IssuedByStaffID, IssueDate) VALUES
(1, 56, 110, 16, '2025-04-03'),
(2, 56, 37, 13, '2025-04-02'),
(3, 32, 32, 11, '2025-04-15'),
(4, 45, 53, 15, '2025-04-18');
-- ... (54 rows in total)
