# Blood Donation Network — Relational Database (MySQL)

A relational database for a blood donation network: donors, blood banks,
staff, donation camps, donations, blood bags, hospitals, blood requests
and bag issues — modelled with an ER diagram, normalised to 3NF, and
implemented in MySQL with constraints, views, triggers and a stored
procedure.

**Course:** CSE384 Database Design Lab, Southeast University (Section 4, Group 3)

**Team**
- MD. Shahadat Hossen (2024000000252) — requirement analysis, CREATE TABLE
- **Tarikul Islam Tamim (2024000000257) — sample data design, er-diagram and INSERT statements (482 rows)**
- Jobaer Al Nabil (2024000000265) — testing

## ER Diagram

![ER Diagram](er-diagram.png)

## Schema (11 tables)

| Table | Purpose |
|---|---|
| BloodGroup | The 8 blood groups (A+ … O-) |
| CompatibleGroup | Which group can donate to which group |
| BloodBank | Blood banks and storage capacity |
| Staff | Bank staff, with self-referencing supervisor |
| Donor | Registered donors (weight ≥ 45 kg enforced) |
| Campaign | Donation camps organised by banks |
| Donation | Each donation visit, accepted or rejected |
| BloodUnit | Blood bags produced from accepted donations |
| Hospital | Hospitals that request blood |
| BloodRequest | Patient requests with urgency and status |
| Issue | Which bag was given for which request, by whom |

## What's in this repo

- `01_schema.sql` — full schema (DDL for 11 tables)
- `02_data.sql` — sample-data INSERTs (482 rows designed; first rows shown)
- `03_queries.sql` — 29 SQL queries covering SELECT/WHERE/BETWEEN/LIKE/IN/DISTINCT,
  aggregate functions, GROUP BY/HAVING, INNER/LEFT/RIGHT/FULL/SELF joins,
  subqueries (AVG, MAX, IN, NOT IN, ANY, ALL), views, UPDATE and DELETE
- `04_improvements.sql` — v2 additions:
  - Indexes on common search columns
  - Trigger enforcing the 90-day gap between donations
  - Triggers blocking issue of unavailable/expired bags and
    auto-marking issued bags
  - Views: available bags with bank/group names, per-bank stock summary,
    donors eligible to donate again, pending critical requests
  - Stored procedure `FindCompatibleBlood('A+')` returning available
    compatible bags, soonest expiry first

## How to run

```bash
mysql -u root -p < 01_schema.sql
mysql -u root -p < 02_data.sql
mysql -u root -p < 04_improvements.sql
```

Then try:

```sql
CALL FindCompatibleBlood('A+');
SELECT * FROM BankStockSummary;
SELECT * FROM EligibleDonors;
```
