CREATE DATABASE acx_collision_analytics;
USE acx_collision_analytics;
CREATE TABLE collision_repairs_staging (
    RepairOrderID VARCHAR(50),
    OpenDate VARCHAR(50),
    CloseDate VARCHAR(50),
    ShopID VARCHAR(50),
    ShopName VARCHAR(100),
    City VARCHAR(100),
    Province VARCHAR(100),
    Region VARCHAR(50),
    VehicleMake VARCHAR(50),
    VehicleYear VARCHAR(20),
    InsuranceProvider VARCHAR(100),
    RepairType VARCHAR(50),
    RepairStatus VARCHAR(50),
    EstimateAmount VARCHAR(50),
    FinalRepairCost VARCHAR(50),
    Revenue VARCHAR(50),
    PartsCost VARCHAR(50),
    LabourHours VARCHAR(50),
    CycleTimeDays VARCHAR(50),
    CustomerSatisfaction VARCHAR(50),
    TechnicianID VARCHAR(50),
    HailClaim VARCHAR(20),
    LastUpdated VARCHAR(50)
);

SELECT COUNT(*)
FROM collision_repairs_staging;

CREATE TABLE collision_repairs (
    RepairOrderID VARCHAR(20),
    OpenDate DATE,
    CloseDate DATE,
    ShopID VARCHAR(10),
    ShopName VARCHAR(100),
    City VARCHAR(50),
    Province VARCHAR(50),
    Region VARCHAR(30),
    VehicleMake VARCHAR(30),
    VehicleYear INT,
    InsuranceProvider VARCHAR(50),
    RepairType VARCHAR(30),
    RepairStatus VARCHAR(30),
    EstimateAmount DECIMAL(12,2),
    FinalRepairCost DECIMAL(12,2),
    Revenue DECIMAL(12,2),
    PartsCost DECIMAL(12,2),
    LabourHours DECIMAL(8,1),
    CycleTimeDays INT,
    CustomerSatisfaction DECIMAL(3,1),
    TechnicianID VARCHAR(20),
    HailClaim VARCHAR(10),
    LastUpdated DATE
);

INSERT INTO collision_repairs
SELECT
    TRIM(RepairOrderID),

    STR_TO_DATE(NULLIF(OpenDate, ''), '%Y-%m-%d'),

    STR_TO_DATE(NULLIF(CloseDate, ''), '%Y-%m-%d'),

    TRIM(ShopID),

    TRIM(ShopName),

    TRIM(City),

    TRIM(Province),

    TRIM(Region),

    TRIM(VehicleMake),

    CAST(NULLIF(VehicleYear, '') AS UNSIGNED),

    TRIM(InsuranceProvider),

    TRIM(RepairType),

    TRIM(RepairStatus),

    CAST(
        REPLACE(REPLACE(EstimateAmount, '$', ''), ',', '')
        AS DECIMAL(12,2)
    ),

    CAST(
        REPLACE(REPLACE(FinalRepairCost, '$', ''), ',', '')
        AS DECIMAL(12,2)
    ),

    CAST(
        REPLACE(REPLACE(Revenue, '$', ''), ',', '')
        AS DECIMAL(12,2)
    ),

    CAST(
        REPLACE(REPLACE(PartsCost, '$', ''), ',', '')
        AS DECIMAL(12,2)
    ),

    CAST(NULLIF(LabourHours, '') AS DECIMAL(8,1)),

    CAST(NULLIF(CycleTimeDays, '') AS SIGNED),

    CAST(NULLIF(CustomerSatisfaction, '') AS DECIMAL(3,1)),

    TRIM(TechnicianID),

    TRIM(HailClaim),

    STR_TO_DATE(NULLIF(LastUpdated, ''), '%Y-%m-%d')

FROM collision_repairs_staging;


SELECT COUNT(*) AS total_rows
FROM collision_repairs;

SELECT ROUND(SUM(Revenue), 2) AS total_revenue
FROM collision_repairs;

SELECT
    DATE_FORMAT(OpenDate, '%b') AS Month,
    COUNT(RepairOrderID) AS Repair_Orders,
    ROUND(SUM(Revenue), 2) AS Total_Revenue
FROM collision_repairs
GROUP BY MONTH(OpenDate), DATE_FORMAT(OpenDate, '%b')
ORDER BY MONTH(OpenDate);

SELECT
    ShopName,
    COUNT(RepairOrderID) AS Repair_Orders,
    ROUND(SUM(Revenue), 2) AS Total_Revenue,
    ROUND(AVG(FinalRepairCost), 2) AS Avg_Repair_Cost
FROM collision_repairs
GROUP BY ShopName
ORDER BY Total_Revenue DESC;

SELECT
    ShopName,
    ROUND(AVG(CycleTimeDays), 1) AS Avg_Closed_Cycle_Time,
    ROUND(AVG(CustomerSatisfaction), 1) AS Avg_CSAT
FROM collision_repairs
WHERE RepairStatus = 'Closed'
GROUP BY ShopName
ORDER BY Avg_Closed_Cycle_Time ASC;

SELECT
    ROUND(AVG(CycleTimeDays), 1) AS Avg_Closed_Cycle_Time,
    ROUND(AVG(CustomerSatisfaction), 1) AS Avg_CSAT
FROM collision_repairs
WHERE RepairStatus = 'Closed';


UPDATE collision_repairs
SET ShopName = 'ACX Edmonton North'
WHERE LOWER(TRIM(ShopName)) = 'acx edmonton north';

UPDATE collision_repairs
SET ShopName = 'ACX Regina'
WHERE LOWER(TRIM(ShopName)) = 'acx regina';

UPDATE collision_repairs
SET ShopName = 'ACX Ottawa'
WHERE LOWER(TRIM(ShopName)) = 'acx ottawa';

UPDATE collision_repairs
SET ShopName = 'ACX Mississauga'
WHERE LOWER(TRIM(ShopName)) = 'acx mississauga';

SELECT
    ShopName,
    COUNT(*) AS Repair_Orders,
    ROUND(SUM(Revenue), 2) AS Total_Revenue
FROM collision_repairs
GROUP BY ShopName
ORDER BY Total_Revenue DESC;