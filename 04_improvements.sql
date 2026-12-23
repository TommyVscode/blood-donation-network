-- ============================================================
-- Blood Donation Network — Improvements (v2)
-- Built on top of the CSE384 group project schema.
-- New additions: indexes, triggers, views, stored procedure.
-- Run AFTER blood-donation-network.sql (schema + data).
-- ============================================================

USE BloodDonationDB;

-- ------------------------------------------------------------
-- 1. Indexes for common searches
-- ------------------------------------------------------------
CREATE INDEX idx_donor_city        ON Donor(City);
CREATE INDEX idx_donor_bloodgroup  ON Donor(BloodGroupID);
CREATE INDEX idx_donation_donor    ON Donation(DonorID, DonationDate);
CREATE INDEX idx_unit_status_exp   ON BloodUnit(Status, ExpiryDate);
CREATE INDEX idx_request_status    ON BloodRequest(Status, Urgency);
CREATE INDEX idx_issue_request     ON Issue(RequestID);

-- ------------------------------------------------------------
-- 2. Trigger: a donor must wait at least 90 days between donations
-- ------------------------------------------------------------
DELIMITER //
CREATE TRIGGER trg_donation_gap_check
BEFORE INSERT ON Donation
FOR EACH ROW
BEGIN
    DECLARE last_date DATE;
    SELECT MAX(DonationDate) INTO last_date
    FROM Donation
    WHERE DonorID = NEW.DonorID AND Status = 'Accepted';

    IF last_date IS NOT NULL AND DATEDIFF(NEW.DonationDate, last_date) < 90 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Donor must wait at least 90 days between donations';
    END IF;
END//
DELIMITER ;

-- ------------------------------------------------------------
-- 3. Trigger: only an Available, non-expired bag can be issued;
--    issuing marks the bag as Issued automatically
-- ------------------------------------------------------------
DELIMITER //
CREATE TRIGGER trg_issue_check
BEFORE INSERT ON Issue
FOR EACH ROW
BEGIN
    DECLARE unit_status VARCHAR(20);
    DECLARE unit_expiry DATE;

    SELECT Status, ExpiryDate INTO unit_status, unit_expiry
    FROM BloodUnit
    WHERE UnitID = NEW.UnitID;

    IF unit_status <> 'Available' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'This blood bag is not available for issue';
    END IF;

    IF unit_expiry < NEW.IssueDate THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'This blood bag has expired';
    END IF;
END//

CREATE TRIGGER trg_issue_mark_issued
AFTER INSERT ON Issue
FOR EACH ROW
BEGIN
    UPDATE BloodUnit
    SET Status = 'Issued'
    WHERE UnitID = NEW.UnitID;
END//
DELIMITER ;

-- ------------------------------------------------------------
-- 4. Views
-- ------------------------------------------------------------

-- Available bags with bank and blood group names
CREATE OR REPLACE VIEW AvailableBloodDetailed AS
SELECT bu.UnitID, bg.GroupName, bu.ComponentType, bu.VolumeML,
       bu.ExpiryDate, bb.BankName, bb.City
FROM BloodUnit bu
JOIN Donation d      ON bu.DonationID = d.DonationID
JOIN Donor dn        ON d.DonorID = dn.DonorID
JOIN BloodGroup bg   ON dn.BloodGroupID = bg.BloodGroupID
JOIN BloodBank bb    ON bu.BankID = bb.BankID
WHERE bu.Status = 'Available' AND bu.ExpiryDate >= CURDATE();

-- Stock summary per bank and blood group
CREATE OR REPLACE VIEW BankStockSummary AS
SELECT bb.BankName, bg.GroupName, COUNT(*) AS AvailableBags
FROM BloodUnit bu
JOIN Donation d    ON bu.DonationID = d.DonationID
JOIN Donor dn      ON d.DonorID = dn.DonorID
JOIN BloodGroup bg ON dn.BloodGroupID = bg.BloodGroupID
JOIN BloodBank bb  ON bu.BankID = bb.BankID
WHERE bu.Status = 'Available' AND bu.ExpiryDate >= CURDATE()
GROUP BY bb.BankName, bg.GroupName;

-- Donors who are eligible to donate again today (90-day rule)
CREATE OR REPLACE VIEW EligibleDonors AS
SELECT dn.DonorID, dn.FullName, bg.GroupName, dn.City, dn.Phone,
       MAX(d.DonationDate) AS LastDonationDate
FROM Donor dn
JOIN BloodGroup bg ON dn.BloodGroupID = bg.BloodGroupID
LEFT JOIN Donation d
       ON dn.DonorID = d.DonorID AND d.Status = 'Accepted'
WHERE dn.IsActive = TRUE
GROUP BY dn.DonorID, dn.FullName, bg.GroupName, dn.City, dn.Phone
HAVING LastDonationDate IS NULL
    OR DATEDIFF(CURDATE(), LastDonationDate) >= 90;

-- Pending critical requests, oldest first
CREATE OR REPLACE VIEW PendingCriticalRequests AS
SELECT br.RequestID, h.HospitalName, bg.GroupName, br.PatientName,
       br.UnitsRequired, br.RequestDate, br.RequiredByDate
FROM BloodRequest br
JOIN Hospital h    ON br.HospitalID = h.HospitalID
JOIN BloodGroup bg ON br.BloodGroupID = bg.BloodGroupID
WHERE br.Status = 'Pending' AND br.Urgency = 'Critical'
ORDER BY br.RequestDate;

-- ------------------------------------------------------------
-- 5. Stored procedure: find available bags compatible with a
--    recipient blood group (e.g. CALL FindCompatibleBlood('A+');)
-- ------------------------------------------------------------
DELIMITER //
CREATE PROCEDURE FindCompatibleBlood(IN recipient_group VARCHAR(3))
BEGIN
    SELECT bu.UnitID, bg.GroupName AS DonorGroup, bu.ComponentType,
           bu.VolumeML, bu.ExpiryDate, bb.BankName, bb.City
    FROM BloodUnit bu
    JOIN Donation d    ON bu.DonationID = d.DonationID
    JOIN Donor dn      ON d.DonorID = dn.DonorID
    JOIN BloodGroup bg ON dn.BloodGroupID = bg.BloodGroupID
    JOIN BloodBank bb  ON bu.BankID = bb.BankID
    WHERE bu.Status = 'Available'
      AND bu.ExpiryDate >= CURDATE()
      AND dn.BloodGroupID IN (
            SELECT cg.DonorGroupID
            FROM CompatibleGroup cg
            JOIN BloodGroup rg ON cg.RecipientGroupID = rg.BloodGroupID
            WHERE rg.GroupName = recipient_group
          )
    ORDER BY bu.ExpiryDate;
END//
DELIMITER ;

-- ------------------------------------------------------------
-- 6. Maintenance: mark expired bags (run daily / via event)
-- ------------------------------------------------------------
UPDATE BloodUnit
SET Status = 'Expired'
WHERE Status = 'Available' AND ExpiryDate < CURDATE();
