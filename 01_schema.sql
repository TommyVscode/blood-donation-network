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
-- PART 1: CREATE DATABASE and CREATE TABLE
-- ============================================================

DROP DATABASE IF EXISTS BloodDonationDB;
CREATE DATABASE BloodDonationDB;
USE BloodDonationDB;

-- 1. Blood groups (A+, A-, B+, B-, AB+, AB-, O+, O-)
CREATE TABLE BloodGroup (
    BloodGroupID INT PRIMARY KEY,
    GroupName    VARCHAR(3) NOT NULL UNIQUE,
    ABOType      ENUM('A', 'B', 'AB', 'O') NOT NULL,
    RhFactor     ENUM('+', '-') NOT NULL
);

-- 2. Which blood group can give blood to which blood group
CREATE TABLE CompatibleGroup (
    DonorGroupID     INT NOT NULL,
    RecipientGroupID INT NOT NULL,
    PRIMARY KEY (DonorGroupID, RecipientGroupID),
    FOREIGN KEY (DonorGroupID) REFERENCES BloodGroup(BloodGroupID),
    FOREIGN KEY (RecipientGroupID) REFERENCES BloodGroup(BloodGroupID)
);

-- 3. Blood banks
CREATE TABLE BloodBank (
    BankID          INT PRIMARY KEY AUTO_INCREMENT,
    BankName        VARCHAR(100) NOT NULL,
    City            VARCHAR(50) NOT NULL,
    Area            VARCHAR(80),
    Phone           VARCHAR(20) NOT NULL UNIQUE,
    Email           VARCHAR(100),
    EstablishedDate DATE,
    StorageCapacity INT NOT NULL
);

-- 4. Staff of the blood banks (SupervisorID is another staff member)
CREATE TABLE Staff (
    StaffID      INT PRIMARY KEY AUTO_INCREMENT,
    BankID       INT NOT NULL,
    FullName     VARCHAR(100) NOT NULL,
    Role         ENUM('Manager', 'Lab Officer', 'Technician', 'Nurse', 'Receptionist') NOT NULL,
    Phone        VARCHAR(20) NOT NULL UNIQUE,
    Email        VARCHAR(100),
    HireDate     DATE NOT NULL,
    Salary       DECIMAL(10,2) NOT NULL,
    SupervisorID INT,
    FOREIGN KEY (BankID) REFERENCES BloodBank(BankID),
    FOREIGN KEY (SupervisorID) REFERENCES Staff(StaffID)
);

-- 5. Donors (a donor must weigh at least 45 kg)
CREATE TABLE Donor (
    DonorID          INT PRIMARY KEY AUTO_INCREMENT,
    FullName         VARCHAR(100) NOT NULL,
    Gender           ENUM('Male', 'Female', 'Other') NOT NULL,
    DateOfBirth      DATE NOT NULL,
    BloodGroupID     INT NOT NULL,
    Phone            VARCHAR(20) NOT NULL UNIQUE,
    Email            VARCHAR(100),
    City             VARCHAR(50) NOT NULL,
    Address          VARCHAR(150),
    WeightKG         DECIMAL(5,2) NOT NULL CHECK (WeightKG >= 45),
    RegistrationDate DATE NOT NULL,
    IsActive         BOOLEAN NOT NULL DEFAULT TRUE,
    FOREIGN KEY (BloodGroupID) REFERENCES BloodGroup(BloodGroupID)
);

-- 6. Blood donation camps
CREATE TABLE Campaign (
    CampaignID  INT PRIMARY KEY AUTO_INCREMENT,
    Title       VARCHAR(120) NOT NULL,
    BankID      INT NOT NULL,
    VenueName   VARCHAR(120),
    City        VARCHAR(50) NOT NULL,
    StartDate   DATE NOT NULL,
    EndDate     DATE NOT NULL,
    TargetUnits INT NOT NULL,
    FOREIGN KEY (BankID) REFERENCES BloodBank(BankID)
);

-- 7. Each time a donor gives blood (CampaignID is NULL if it was not at a camp)
CREATE TABLE Donation (
    DonationID      INT PRIMARY KEY AUTO_INCREMENT,
    DonorID         INT NOT NULL,
    BankID          INT NOT NULL,
    CampaignID      INT,
    DonationDate    DATE NOT NULL,
    VolumeML        INT NOT NULL CHECK (VolumeML BETWEEN 200 AND 500),
    HemoglobinLevel DECIMAL(4,2) NOT NULL,
    Status          ENUM('Accepted', 'Rejected') NOT NULL DEFAULT 'Accepted',
    FOREIGN KEY (DonorID) REFERENCES Donor(DonorID),
    FOREIGN KEY (BankID) REFERENCES BloodBank(BankID),
    FOREIGN KEY (CampaignID) REFERENCES Campaign(CampaignID)
);

-- 8. Blood bags (each accepted donation gives one bag)
CREATE TABLE BloodUnit (
    UnitID        INT PRIMARY KEY AUTO_INCREMENT,
    DonationID    INT NOT NULL UNIQUE,
    BankID        INT NOT NULL,
    ComponentType ENUM('Whole Blood', 'Red Cells', 'Plasma', 'Platelets') NOT NULL,
    VolumeML      INT NOT NULL,
    ExpiryDate    DATE NOT NULL,
    Status        ENUM('Available', 'Reserved', 'Issued', 'Expired', 'Discarded') NOT NULL DEFAULT 'Available',
    FOREIGN KEY (DonationID) REFERENCES Donation(DonationID),
    FOREIGN KEY (BankID) REFERENCES BloodBank(BankID)
);

-- 9. Hospitals
CREATE TABLE Hospital (
    HospitalID    INT PRIMARY KEY AUTO_INCREMENT,
    HospitalName  VARCHAR(120) NOT NULL,
    HospitalType  ENUM('Government', 'Private', 'Specialized') NOT NULL,
    City          VARCHAR(50) NOT NULL,
    Address       VARCHAR(150),
    Phone         VARCHAR(20) NOT NULL UNIQUE,
    ContactPerson VARCHAR(100)
);

-- 10. Blood requests sent by hospitals
CREATE TABLE BloodRequest (
    RequestID      INT PRIMARY KEY AUTO_INCREMENT,
    HospitalID     INT NOT NULL,
    BloodGroupID   INT NOT NULL,
    PatientName    VARCHAR(100) NOT NULL,
    PatientAge     INT,
    UnitsRequired  INT NOT NULL CHECK (UnitsRequired > 0),
    Urgency        ENUM('Low', 'Normal', 'High', 'Critical') NOT NULL,
    RequestDate    DATE NOT NULL,
    RequiredByDate DATE NOT NULL,
    Status         ENUM('Pending', 'Approved', 'Fulfilled', 'Cancelled') NOT NULL DEFAULT 'Pending',
    FOREIGN KEY (HospitalID) REFERENCES Hospital(HospitalID),
    FOREIGN KEY (BloodGroupID) REFERENCES BloodGroup(BloodGroupID)
);

-- 11. Which blood bag was given for which request
CREATE TABLE Issue (
    IssueID         INT PRIMARY KEY AUTO_INCREMENT,
    RequestID       INT NOT NULL,
    UnitID          INT NOT NULL UNIQUE,
    IssuedByStaffID INT NOT NULL,
    IssueDate       DATE NOT NULL,
    FOREIGN KEY (RequestID) REFERENCES BloodRequest(RequestID),
    FOREIGN KEY (UnitID) REFERENCES BloodUnit(UnitID),
    FOREIGN KEY (IssuedByStaffID) REFERENCES Staff(StaffID)
);
