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
-- PART 3: SQL Queries (29 queries, extracted from screenshots)
-- ============================================================

-- ---------- Basic Queries ----------

-- Q1. Show all the blood banks (SELECT)
SELECT * FROM BloodBank;

-- Q2. Donors who live in Dhaka (WHERE)
SELECT FullName, Phone, City
FROM Donor
WHERE City = 'Dhaka';

-- Q3. Donors whose weight is between 50 kg and 70 kg (BETWEEN)
SELECT FullName, WeightKG
FROM Donor
WHERE WeightKG BETWEEN 50 AND 70;

-- Q4. Donors whose name starts with the letter S (LIKE)
SELECT FullName, City
FROM Donor
WHERE FullName LIKE 'S%';

-- Q5. Donors who live in Sylhet, Khulna or Rangpur (IN)
SELECT FullName, City
FROM Donor
WHERE City IN ('Sylhet', 'Khulna', 'Rangpur');

-- Q6. Different cities where donors live (DISTINCT)
SELECT DISTINCT City
FROM Donor;

-- Q7. The 5 most recent donations (ORDER BY and LIMIT)
SELECT DonationID, DonorID, DonationDate, VolumeML
FROM Donation
ORDER BY DonationDate DESC
LIMIT 5;

-- ---------- Aggregate Functions ----------

-- Q8. Count the total number of donors (COUNT)
SELECT COUNT(*) AS TotalDonors
FROM Donor;

-- Q9. Total, average, highest and lowest blood volume (SUM, AVG, MAX, MIN)
SELECT SUM(VolumeML) AS TotalVolume,
       AVG(VolumeML) AS AverageVolume,
       MAX(VolumeML) AS HighestVolume,
       MIN(VolumeML) AS LowestVolume
FROM Donation;

-- ---------- GROUP BY and HAVING ----------

-- Q10. How many donors live in each city (GROUP BY)
SELECT City, COUNT(*) AS NumberOfDonors
FROM Donor
GROUP BY City;

-- Q11. How many blood bags in each status (GROUP BY)
SELECT Status, COUNT(*) AS NumberOfBags
FROM BloodUnit
GROUP BY Status;

-- Q12. Cities that have more than 3 donors (GROUP BY with HAVING)
SELECT City, COUNT(*) AS NumberOfDonors
FROM Donor
GROUP BY City
HAVING COUNT(*) > 3;

-- ---------- Joins ----------

-- Q13. Each donor's name with their blood group (INNER JOIN)
SELECT Donor.FullName, BloodGroup.GroupName
FROM Donor
INNER JOIN BloodGroup ON Donor.BloodGroupID = BloodGroup.BloodGroupID;

-- Q14. Each donation with donor name and blood bank name (INNER JOIN, three tables)
SELECT Donation.DonationID, Donor.FullName, BloodBank.BankName, Donation.DonationDate
FROM Donation
INNER JOIN Donor ON Donation.DonorID = Donor.DonorID
INNER JOIN BloodBank ON Donation.BankID = BloodBank.BankID;

-- Q15. All donors and their donation dates, including never-donated (LEFT JOIN)
SELECT Donor.FullName, Donation.DonationDate
FROM Donor
LEFT JOIN Donation ON Donor.DonorID = Donation.DonorID
ORDER BY Donation.DonationDate;

-- Q16. All staff and the bags they issued, including never-issued (RIGHT JOIN)
SELECT Staff.FullName, Issue.UnitID, Issue.IssueDate
FROM Issue
RIGHT JOIN Staff ON Issue.IssuedByStaffID = Staff.StaffID
ORDER BY Issue.IssueDate;

-- Q17. All camps and all donations (FULL JOIN via LEFT + RIGHT JOIN with UNION)
SELECT Campaign.Title, Donation.DonationID, Donation.DonationDate
FROM Campaign
LEFT JOIN Donation ON Campaign.CampaignID = Donation.CampaignID
UNION
SELECT Campaign.Title, Donation.DonationID, Donation.DonationDate
FROM Campaign
RIGHT JOIN Donation ON Campaign.CampaignID = Donation.CampaignID;

-- Q18. Each staff member with their supervisor's name (SELF JOIN)
SELECT S.FullName AS StaffName, M.FullName AS SupervisorName
FROM Staff S
INNER JOIN Staff M ON S.SupervisorID = M.StaffID;

-- ---------- Subqueries ----------

-- Q19. Donations with hemoglobin higher than the average (Subquery with AVG)
SELECT DonationID, DonorID, HemoglobinLevel
FROM Donation
WHERE HemoglobinLevel > (SELECT AVG(HemoglobinLevel) FROM Donation);

-- Q20. Staff member who gets the highest salary (Subquery with MAX)
SELECT FullName, Role, Salary
FROM Staff
WHERE Salary = (SELECT MAX(Salary) FROM Staff);

-- Q21. Donors who have never donated blood (Subquery with NOT IN)
SELECT FullName, City
FROM Donor
WHERE DonorID NOT IN (SELECT DonorID FROM Donation);

-- Q22. Hospitals that sent at least one Critical request (Subquery with IN)
SELECT HospitalName, City
FROM Hospital
WHERE HospitalID IN (SELECT HospitalID FROM BloodRequest WHERE Urgency = 'Critical');

-- Q23. Staff whose salary is greater than ANY salary in blood bank 2 (ANY)
SELECT FullName, BankID, Salary
FROM Staff
WHERE Salary > ANY (SELECT Salary FROM Staff WHERE BankID = 2);

-- Q24. Staff whose salary is greater than ALL salaries in blood bank 2 (ALL)
SELECT FullName, BankID, Salary
FROM Staff
WHERE Salary > ALL (SELECT Salary FROM Staff WHERE BankID = 2);

-- Q25. Blood groups that can receive blood from an O+ donor, ID 7 (IN)
SELECT GroupName
FROM BloodGroup
WHERE BloodGroupID IN (SELECT RecipientGroupID
                       FROM CompatibleGroup
                       WHERE DonorGroupID = 7);

-- ---------- View, Update and Delete ----------

-- Q26. Create a view of available blood bags (CREATE VIEW)
CREATE OR REPLACE VIEW AvailableBlood AS
SELECT UnitID, ComponentType, VolumeML, ExpiryDate, BankID
FROM BloodUnit
WHERE Status = 'Available';

-- Q27. Show all blood bags from the AvailableBlood view (Using a view)
SELECT * FROM AvailableBlood;

-- Q28. Increase salary of all technicians by 2000 taka (UPDATE)
UPDATE Staff
SET Salary = Salary + 2000
WHERE Role = 'Technician';

-- Q29. Delete all cancelled blood requests (DELETE)
DELETE FROM BloodRequest
WHERE Status = 'Cancelled';
