USE BlinkitDB
SELECT * FROM Blinkit;
SELECT COUNT(*) FROM Blinkit;

-- Data Cleaning: Standardizing values in Item_Fat_Content column
UPDATE Blinkit
SET Item_Fat_Content = CASE
    WHEN Item_Fat_Content IN ('low fat', 'LF') THEN 'Low Fat'
    WHEN Item_Fat_Content = 'reg' THEN 'Regular'
    ELSE Item_Fat_Content
END;



--Aggregation, Grouping, sorting:
    --Objective: Analyze the impact of fat content on total sales.
    --Additional KPI Metrics: Assess how other KPIs (Average Sales, Number of Items, Average Rating) vary with fat content.

SELECT Item_Fat_Content,
        CAST(SUM(Total_Sales)/1000000 AS DECIMAL (10,2)) AS total_sales,
        CAST(AVG([Total_Sales]) AS DECIMAL (10,2)) AS Average_Sales,
        CAST(AVG([Rating]) AS DECIMAL (2,1)) AS Average_Rating,
        COUNT(*) AS Number_of_Items
    FROM Blinkit 
    GROUP BY Item_Fat_Content
    ORDER BY total_sales Asc;


--Conditional Aggregation
    --Count how many “Low Fat” and “Regular” products each outlet sells.

SELECT Outlet_Identifier,
    SUM(CASE WHEN Item_Fat_Content = 'Low Fat' THEN 1 ELSE 0 END) AS Low_Fat_Count,
    SUM(CASE WHEN Item_Fat_Content = 'Regular' THEN 1 ELSE 0 END) AS Regular_Count
FROM Blinkit
GROUP BY Outlet_Identifier;


-- Fat Content by Outlet for Total Sales
SELECT Outlet_Location_Type, 
       ISNULL([Low Fat], 0) AS Low_Fat, 
       ISNULL([Regular], 0) AS Regular
FROM 
(
    SELECT Outlet_Location_Type, Item_Fat_Content, 
           CAST(SUM(Total_Sales) AS DECIMAL(10,2)) AS Total_Sales
    FROM Blinkit
    GROUP BY Outlet_Location_Type, Item_Fat_Content
) AS SourceTable
PIVOT 
(
    SUM(Total_Sales) 
    FOR Item_Fat_Content IN ([Low Fat], [Regular])
) AS PivotTable
ORDER BY Outlet_Location_Type;



--Percentage of Sales by Outlet Size
    --Objective: Analyze the correlation between outlet size and total sales.
SELECT 
    Outlet_Size, 
    CAST(SUM(Total_Sales) AS DECIMAL(10,2)) AS Total_Sales,
    CAST((SUM(Total_Sales) * 100.0 / SUM(SUM(Total_Sales)) OVER()) AS DECIMAL(10,2)) AS Sales_Percentage
FROM Blinkit
GROUP BY Outlet_Size
ORDER BY Total_Sales DESC;


--All Metrics by Outlet Type:
SELECT Outlet_Type, 
CAST(SUM(Total_Sales) AS DECIMAL(10,2)) AS Total_Sales,
        CAST(AVG(Total_Sales) AS DECIMAL(10,0)) AS Avg_Sales,
        COUNT(*) AS No_Of_Items,
        CAST(AVG(Rating) AS DECIMAL(10,2)) AS Avg_Rating,
        CAST(AVG(Item_Visibility) AS DECIMAL(10,2)) AS Item_Visibility
FROM Blinkit
GROUP BY Outlet_Type
ORDER BY Total_Sales DESC;



--Filtering and HAVING
    --Show outlets with average sales above ₹150.

SELECT Outlet_Identifier, AVG(Total_Sales) AS Avg_Sales
FROM Blinkit
GROUP BY Outlet_Identifier
HAVING AVG(Total_Sales) > 150;

--Window Functions
    --Rank each item’s sales within its Outlet_Type.

SELECT Item_Identifier, Outlet_Type, Total_Sales,
       RANK() OVER (PARTITION BY Outlet_Type ORDER BY Total_Sales DESC) AS Sales_Rank
FROM Blinkit;


--Find the top-selling item per outlet.

SELECT *
FROM (
    SELECT Outlet_Identifier, Item_Identifier, Total_Sales,
           RANK() OVER (PARTITION BY Outlet_Identifier ORDER BY Total_Sales DESC) AS Rank_Sales
    FROM Blinkit
) ranked
WHERE Rank_Sales = 1;


--Subqueries
--Find items with sales above the overall average.

SELECT Item_Identifier, Total_Sales
FROM Blinkit
WHERE Total_Sales > (SELECT AVG(Total_Sales) FROM Blinkit);


--Find which outlet type contributes most to total sales.

SELECT Outlet_Type, ROUND(SUM(Total_Sales), 2) AS Total_Sales
FROM Blinkit
GROUP BY Outlet_Type
ORDER BY Total_Sales DESC;

--Derived Columns
--Classify items as “High Selling” or “Low Selling” based on sales average.

SELECT Item_Identifier, Total_Sales,
       CASE
           WHEN Total_Sales > (SELECT AVG(Total_Sales) FROM Blinkit) THEN 'High Selling'
           ELSE 'Low Selling'
       END AS Sales_Category
FROM Blinkit;


--Analytical Summary
    --Find the oldest outlet and its total sales.

SELECT TOP 1 Outlet_Identifier, Outlet_Establishment_Year, SUM(Total_Sales) AS Total_Sales
FROM Blinkit
GROUP BY Outlet_Identifier, Outlet_Establishment_Year
ORDER BY Outlet_Establishment_Year ASC;



--Determine top 3 item types per outlet by total sales
SELECT Outlet_Identifier, Item_Type, Total_Sales
FROM (
    SELECT 
        Outlet_Identifier, Item_Type, SUM(Total_Sales) AS Total_Sales,
        DENSE_RANK() OVER (PARTITION BY Outlet_Identifier ORDER BY SUM(Total_Sales) DESC) AS rnk
    FROM Blinkit
    GROUP BY Outlet_Identifier, Item_Type
) ranked
WHERE rnk <= 3;


--Identify items with above-average rating but below-average sales
SELECT Item_Identifier, Item_Type, Rating, Total_Sales
FROM Blinkit
WHERE Rating > (SELECT AVG(Rating) FROM Blinkit)
  AND Total_Sales < (SELECT AVG(Total_Sales) FROM Blinkit);


  --Calculate weighted average sales by item visibility
SELECT 
    Item_Type,
    SUM(Total_Sales * Item_Visibility) / SUM(Item_Visibility) AS Weighted_Avg_Sales
FROM Blinkit
GROUP BY Item_Type
ORDER BY Weighted_Avg_Sales DESC;

--Find correlation between outlet size and average sales
SELECT Outlet_Size, 
       ROUND(AVG(Total_Sales),2) AS Avg_Sales,
       COUNT(*) AS Item_Count
FROM Blinkit
GROUP BY Outlet_Size
ORDER BY Avg_Sales DESC;

--Identify items whose sales rank improved across outlets
WITH RankedSales AS (
    SELECT 
        Item_Identifier, Outlet_Identifier, Total_Sales,
        RANK() OVER (PARTITION BY Outlet_Identifier ORDER BY Total_Sales DESC) AS Rank_Sales
    FROM Blinkit
)
SELECT a.Item_Identifier, a.Outlet_Identifier, a.Rank_Sales AS Current_Rank,
       b.Rank_Sales AS Previous_Rank,
       (b.Rank_Sales - a.Rank_Sales) AS Rank_Change
FROM RankedSales a
JOIN RankedSales b
  ON a.Item_Identifier = b.Item_Identifier
WHERE a.Outlet_Identifier <> b.Outlet_Identifier
  AND (b.Rank_Sales - a.Rank_Sales) > 0;


  --Find most profitable outlet type per location tier
SELECT Outlet_Location_Type, Outlet_Type,
       ROUND(SUM(Total_Sales), 2) AS Total_Sales
FROM Blinkit
GROUP BY Outlet_Location_Type, Outlet_Type
ORDER BY Outlet_Location_Type, Total_Sales DESC;


--Find outlets having the most product variety
SELECT Outlet_Identifier, COUNT(DISTINCT Item_Type) AS Product_Variety
FROM Blinkit
GROUP BY Outlet_Identifier
ORDER BY Product_Variety DESC;


--Compute running total and moving average of sales per outlet
SELECT 
    Outlet_Identifier,
    Item_Identifier,
    Total_Sales,
    SUM(Total_Sales) OVER (PARTITION BY Outlet_Identifier ORDER BY Item_Identifier) AS Running_Total,
    AVG(Total_Sales) OVER (PARTITION BY Outlet_Identifier ORDER BY Item_Identifier ROWS BETWEEN 2 PRECEDING AND CURRENT ROW) AS Moving_Avg
FROM Blinkit;



--Find item type dominance by sales percentage per outlet
WITH TypeSales AS (
    SELECT Outlet_Identifier, Item_Type, SUM(Total_Sales) AS Type_Sales
    FROM Blinkit
    GROUP BY Outlet_Identifier, Item_Type
),
TotalSales AS (
    SELECT Outlet_Identifier, SUM(Total_Sales) AS Outlet_Sales
    FROM Blinkit
    GROUP BY Outlet_Identifier
)
SELECT 
    t.Outlet_Identifier, t.Item_Type,
    ROUND((t.Type_Sales / o.Outlet_Sales) * 100, 2) AS Sales_Percentage
FROM TypeSales t
JOIN TotalSales o
  ON t.Outlet_Identifier = o.Outlet_Identifier
ORDER BY Sales_Percentage DESC;


--Find outlets performing above average within their size group
WITH SizeAvg AS (
    SELECT Outlet_Size, AVG(Total_Sales) AS Avg_Sales_Size
    FROM Blinkit
    GROUP BY Outlet_Size
)
SELECT b.Outlet_Identifier, b.Outlet_Size, SUM(b.Total_Sales) AS Outlet_Sales
FROM Blinkit b
JOIN SizeAvg s
  ON b.Outlet_Size = s.Outlet_Size
GROUP BY b.Outlet_Identifier, b.Outlet_Size, s.Avg_Sales_Size
HAVING SUM(b.Total_Sales) > s.Avg_Sales_Size;


--Find outlet established earliest per tier
SELECT Outlet_Location_Type, Outlet_Identifier, MIN(Outlet_Establishment_Year) AS Oldest_Year
FROM Blinkit
GROUP BY Outlet_Location_Type, Outlet_Identifier
ORDER BY Oldest_Year;


--Identify most visible high-rated item type per outlet
SELECT Outlet_Identifier, Item_Type, MAX(Item_Visibility) AS Max_Visibility, AVG(Rating) AS Avg_Rating
FROM Blinkit
WHERE Rating >= 4.5
GROUP BY Outlet_Identifier, Item_Type
ORDER BY Max_Visibility DESC;
