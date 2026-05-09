# Boat E-Commerce SQL Analysis

## Project Overview
End-to-end SQL analysis of a boat e-commerce dataset using MySQL Workbench.
The project covers data cleaning, KPI calculation, business insights and advanced subquery analysis across 5 related tables.

## Dataset
| Table | Description |
|-------|-------------|
| boat_customer | Customer details — name, city, state, registration date |
| order_boat | Order details — dates, payment method, order channel |
| order_detail | Product quantities, unit price, discount, amount |
| products | Product name, category, rating, color |
| returns | Return date, reason, refund status |

## Project Structure
| Step | Description |
|------|-------------|
| Step 1 | Database Setup |
| Step 2 | Data Cleaning — fixed mixed date formats, corrected datatypes across all 5 tables |
| Step 3 | KPI Calculation — total customers, orders, revenue, products, quantity, returns |
| Step 4 | Business Insights — 11 queries using aggregations, joins and date functions |
| Step 5 | Advanced Subquery Analysis — 10 deep business questions using nested subqueries |

## Tools Used
- MySQL Workbench
- SQL (DDL, DML, Joins, Subqueries, Views, Aggregations, Date Functions)

## KPIs Calculated
- Total Customers
- Total Orders
- Total Sales Revenue
- Total Products
- Total Order Quantity
- Total Returns

## Key Business Insights

### Advanced Subquery Analysis
- **High Customers, Low Revenue Cities** — Indore (2,852 customers, ₹61.3L) and Ahmedabad (3,070 customers, ₹64.7L) show high customer bases but below average revenue — indicating untapped sales potential
- **High Sales, Low Profit Products** — TRebel Matrix (₹31.4L sales, 11.2% avg discount) and Aavante Bar 2000 (₹25.9L sales, 11.7% avg discount) are top sellers but heavily discounted — hurting profit margins
- **High Return Rate Products** — Misfit T200 has the highest return rate at 10.9%, followed by Watch Storm Iron Man Edition at 8.5% — potential quality issues
- **Low Revenue, High Return Cities** — Chennai, New Delhi, Kolkata and Surat all show below average revenue combined with above average return rates — flagged as problem markets

### General Insights
- 54% of customers are repeat buyers — strong customer loyalty
- Mumbai has the highest quality-related returns (40) — potential regional supply issue
- BoatProduct is the highest revenue category with 180 products
- Top selling product in last 30 days — Rockerz 385 V2 (61 units, ₹81,852)
- Rockerz 333 ANC generated highest revenue in last 30 days at ₹1,01,950

## Skills Demonstrated
- Data Cleaning & Type Casting
- Multi-table Joins (INNER, LEFT)
- Aggregate Functions (SUM, COUNT, AVG)
- Subqueries & Nested Queries
- Views
- Date Functions
- Business Thinking & Insight Generation
