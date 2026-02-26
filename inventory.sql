-- Queries

-- Low Stock Alert
SELECT Store, Dept, Current_Stock, Reorder_Point, Lead_Time
FROM stock_inventory_analysis
WHERE Current_Stock < Reorder_Point
ORDER BY Current_Stock ASC;

-- Total Sales Overview
SELECT 
    ROUND(SUM(Weekly_Sales),2) AS total_sales
FROM stock_inventory_analysis;

-- Sales by Store
SELECT Store,ROUND(SUM(Weekly_Sales),2) AS total_sales
FROM stock_inventory_analysis
GROUP BY Store
ORDER BY total_sales DESC;

-- Stock Status Distribution
SELECT Stock_Status, COUNT(*) as Count
FROM stock_inventory_analysis
GROUP BY Stock_Status;

-- Holiday vs. Non-Holiday Sales
SELECT IsHoliday, AVG(Weekly_Sales) as Avg_Sales
FROM stock_inventory_analysis
GROUP BY IsHoliday;

-- Stock-to-Sales Ratio
SELECT Store, Dept, Date, 
       (Current_Stock / Weekly_Sales) as Stock_to_Sales_Ratio
FROM stock_inventory_analysis
WHERE Weekly_Sales > 0;

-- Safety Stock Risk Classification
SELECT Store,Dept,Current_Stock,Safety_Stock,
    CASE 
        WHEN Current_Stock < Safety_Stock THEN 'Below Safety'
        ELSE 'Safe'
    END AS stock_status
FROM stock_inventory_analysis;

-- Monthly Sales Growth
SELECT Year, Month, SUM(Weekly_Sales) as Monthly_Sales
FROM stock_inventory_analysis
GROUP BY Year, Month
ORDER BY Year, Month;

-- Rolling Average Sales
SELECT Store, Dept, Date, Weekly_Sales,
       AVG(Weekly_Sales) OVER(PARTITION BY Store, Dept ORDER BY Date ROWS BETWEEN 3 PRECEDING AND CURRENT ROW) as 4_Week_Moving_Avg
FROM stock_inventory_analysis;

-- Stockout Risk Score
SELECT Store, Dept, 
       (Lead_Time * (Reorder_Point / (Current_Stock + 1))) as Risk_Index
FROM stock_inventory_analysis
WHERE Stock_Status = 'Low Stock'
ORDER BY Risk_Index DESC;

-- Economic Reorder Quantity (EOQ) Estimation
SELECT Store, Dept, 
       SQRT((2 * Weekly_Sales * Lead_Time) / 0.2) as Suggested_Order_Qty
FROM stock_inventory_analysis
WHERE Current_Stock < Reorder_Point;

-- Top 3 High-Risk Departments per Store
SELECT *
FROM (
    SELECT Store,Dept,Current_Stock,
        ROW_NUMBER() OVER (PARTITION BY Store ORDER BY Current_Stock ASC) AS risk_rank
    FROM stock_inventory_analysis
) ranked
WHERE risk_rank <= 3;

-- Demand Growth Trend
SELECT Store,Dept,Date,Weekly_Sales,Weekly_Sales -
    LAG(Weekly_Sales) OVER (PARTITION BY Store, Dept ORDER BY Date) AS weekly_growth
FROM stock_inventory_analysis;

-- Recommended Reorder Level
SELECT Store,Dept,Weekly_Sales,Lead_Time,Safety_Stock,
(Weekly_Sales * Lead_Time) + Safety_Stock AS recommended_reorder_level
FROM stock_inventory_analysis;

-- View
CREATE OR REPLACE VIEW vw_inventory_dashboard AS
SELECT
    Store,
    Dept,
    Date,
    Year,
    Month,
    Week,
    Quarter,
    Weekly_Sales,
    Temperature,
    Fuel_Price,
    CPI,
    Unemployment,
    Type,
    Size,
    IsHoliday,
    Lead_Time,
    Current_Stock,
    Safety_Stock,
    Reorder_Point,
    Stock_Status,
    MarkDown1,
    MarkDown2,
    MarkDown3,
    MarkDown4,
    MarkDown5,

    -- Only classification logic (not KPIs)
    CASE 
        WHEN Current_Stock <= Reorder_Point THEN 'High Risk'
        WHEN Current_Stock <= Safety_Stock THEN 'Medium Risk'
        ELSE 'Low Risk'
    END AS Risk_Level

FROM stock_inventory_analysis;