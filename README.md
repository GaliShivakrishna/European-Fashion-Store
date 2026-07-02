# 📊 Fashion Store Sales Analysis using PostgreSQL

## 📌 Project Overview

This project analyzes **Fashion Store Sales Data** using **PostgreSQL** to generate business insights about customers, products, revenue, discounts, campaigns, and sales performance.

The project demonstrates SQL concepts ranging from basic queries to advanced analytical techniques such as **Joins, Aggregate Functions, Window Functions, Common Table Expressions (CTEs), Conditional Aggregation, and Time-Series Analysis**.

---

## 🎯 Objectives

* Analyze customer purchasing behavior.
* Identify top-performing products and brands.
* Calculate revenue, profit, and discounts.
* Evaluate campaign and sales channel performance.
* Analyze monthly sales trends and customer retention.
* Perform advanced business analysis using PostgreSQL.

---

## 🗂️ Dataset

The project consists of four tables:

### Customers (`cust`)

* Customer ID
* Customer Name
* Country
* Signup Date

### Sales (`sales`)

* Sale ID
* Customer ID
* Sale Date
* Sales Channel
* Campaign

### Sales Items (`stosalle`)

* Sale ID
* Product ID
* Quantity
* Item Total
* Discount Applied

### Products (`prd`)

* Product ID
* Product Name
* Brand
* Category
* Cost Price

---

## 🛠️ SQL Concepts Used

* SELECT
* WHERE
* ORDER BY
* GROUP BY
* HAVING
* INNER JOIN
* Aggregate Functions

  * SUM()
  * COUNT()
  * AVG()
* CASE Statement
* DATE_TRUNC()
* Window Functions

  * RANK()
  * ROW_NUMBER()
  * LAG()
  * SUM() OVER()
* Common Table Expressions (CTEs)
* Nested Queries
* Conditional Aggregation

---

## 📈 Business Analysis Performed

### Revenue Analysis

* Total revenue per customer
* Customer-wise discounts
* Top customers by country
* Product revenue analysis

### Profit Analysis

* Product profit calculation
* Negative profit products
* Profit margin analysis

### Campaign Analysis

* Revenue by campaign
* Channel performance
* Campaign effectiveness

### Customer Analysis

* New vs Returning Customers
* Customer purchase frequency
* High-value customers
* VIP customer identification

### Product Analysis

* Top-selling products
* Brand performance
* Monthly product ranking

### Time-Series Analysis

* Monthly revenue growth
* Moving average revenue
* Month-over-month growth

### Advanced SQL Analysis

* Pareto (80/20) Analysis
* Customer Segmentation
* Window Function Ranking
* Cumulative Revenue
* Multi-table Business Analysis

---

## 📚 Project Highlights

✔ Multi-table Joins

✔ Aggregate Functions

✔ Window Functions

✔ Common Table Expressions (CTEs)

✔ Time-Series Analysis

✔ Customer Segmentation

✔ Revenue & Profit Analysis

✔ Business Intelligence Reporting

---

## 💻 Software Used

* PostgreSQL
* pgAdmin 4

---

## 📂 Project Structure

```
Fashion-Store-Sales-Analysis/
│
├── Dataset/
│   ├── Customers.csv
│   ├── Sales.csv
│   ├── SalesItems.csv
│   └── Products.csv
│
├── SQL Queries/
│   ├── Project_Queries.sql
│
├── README.md
```

---

## 🚀 Learning Outcomes

Through this project, I gained practical experience in:

* Writing complex SQL queries
* Database design and relationships
* Revenue and profit analysis
* Business problem-solving using SQL
* Window Functions and CTEs
* Data-driven decision making
* PostgreSQL query optimization

---

## 📌 Key Skills Demonstrated

* PostgreSQL
* SQL
* Data Analysis
* Relational Database Management
* Business Intelligence
* Data Aggregation
* Window Functions
* Query Optimization
* Analytical Thinking

---

## 📸 Sample Analysis

* Top 5 Customers by Revenue
* Top 3 Products per Brand per Month
* Revenue Growth Analysis
* Campaign Performance Dashboard Queries
* Customer Loyalty Analysis
* Profit Margin Analysis

---

## 👨‍💻 Author

**Shiva Krishna Gali**

📧 Email: [shivakrishna0108@gmail.com](mailto:shivakrishna0108@gmail.com)

🔗 GitHub: [https://github.com/GaliShivakrishna](https://github.com/GaliShivakrishna)

---

## ⭐ Project Summary

This PostgreSQL project demonstrates the use of SQL for solving real-world retail business problems. By analyzing sales, customers, products, and campaigns, it provides actionable insights that support better business decisions. The project showcases advanced SQL techniques including joins, aggregations, window functions, CTEs, and time-based analysis, making it a strong portfolio project for Data Analyst and Business Analyst roles.
