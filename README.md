# BlinkIT Grocery SQL Analysis

**Author:** Amol Chavan

## Overview
This repository contains a set of production-ready SQL queries to analyze the BlinkIT Grocery dataset. 
It includes data cleaning, aggregation, window functions, pivots, and advanced analytics queries.

## Files
- `BlinkIT_Grocery_Data.csv`  -- Dataset (if available)
- `BlinkIT_Grocery_Analysis.sql` -- Full SQL script with queries
- `README.md` -- This file

## Quick Start (Step-by-step)
1. Clone this repo (after pushing to GitHub):
   ```bash
   git clone https://github.com/<your-username>/BlinkIT-Grocery-SQL-Analysis.git
   cd BlinkIT-Grocery-SQL-Analysis
   ```

2. Create database and table (SQL Server example):
   ```sql
   CREATE DATABASE BlinkitDB;
   USE BlinkitDB;
   CREATE TABLE Blinkit (
       Item_Fat_Content VARCHAR(50),
       Item_Identifier VARCHAR(50),
       Item_Type VARCHAR(100),
       Outlet_Establishment_Year INT,
       Outlet_Identifier VARCHAR(50),
       Outlet_Location_Type VARCHAR(50),
       Outlet_Size VARCHAR(50),
       Outlet_Type VARCHAR(100),
       Item_Visibility FLOAT,
       Item_Weight FLOAT,
       Total_Sales FLOAT,
       Rating FLOAT
   );
   ```

3. Import CSV into the Blinkit table.
   - **SQL Server (BULK INSERT)**:
     ```sql
     BULK INSERT Blinkit
     FROM 'C:\path\to\BlinkIT_Grocery_Data.csv'
     WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '\n', TABLOCK);
     ```
   - **MySQL (LOAD DATA INFILE)**:
     ```sql
     LOAD DATA INFILE '/path/to/BlinkIT_Grocery_Data.csv'
     INTO TABLE Blinkit
     FIELDS TERMINATED BY ','
     ENCLOSED BY '"'
     LINES TERMINATED BY '\n'
     IGNORE 1 ROWS;
     ```
   - **PostgreSQL (COPY)**:
     ```sql
     COPY Blinkit FROM '/path/to/BlinkIT_Grocery_Data.csv' CSV HEADER;
     ```

4. Open `BlinkIT_Grocery_Analysis.sql` in your SQL client and run sections you want to execute.

## How to push to GitHub (step-by-step)
1. Create a new repository on GitHub named `BlinkIT-Grocery-SQL-Analysis`.
2. From this project folder, run:
   ```bash
   git init
   git add .
   git commit -m "Initial commit - BlinkIT SQL analysis project"
   git branch -M main
   git remote add origin https://github.com/<your-username>/BlinkIT-Grocery-SQL-Analysis.git
   git push -u origin main
   ```
3. (Optional) If you use GitHub CLI:
   ```bash
   gh auth login
   gh repo create BlinkIT-Grocery-SQL-Analysis --public --source=. --remote=origin
   git push -u origin main
   ```

## Tips
- Replace `<your-username>` with your GitHub username.
- Use `.gitignore` to avoid committing database credentials or large files.
- Add visuals (screenshots, charts) to `images/` and reference them in README to make the repo attractive.

---
