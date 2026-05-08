# 📚 Library Management System using SQL

## 📌 Project Overview

**Project Title:** Library Management System  
**Level:** Intermediate  
**Database:** `library_management`

This project demonstrates the implementation of a Library Management System using SQL. The project focuses on database creation, relational table management, CRUD operations, CTAS operations, stored procedures, and analytical SQL querying.

The system manages information related to branches, employees, members, books, issued books, and returned books while generating useful operational insights through SQL analysis.

---

# 🎯 Objectives

- Create and manage a relational library database.
- Perform CRUD operations on library records.
- Use CTAS (Create Table As Select) for summary table creation.
- Perform SQL analysis using joins, aggregations, subqueries, and GROUP BY operations.
- Build stored procedures for handling book issue and return workflows.
- Generate reports related to overdue books, branch performance, active members, and employee activity.

---

# 🛠️ Tech Stack

The project was built using the following tools and technologies:<br>

• 🗄️ **MySQL** – Used for database creation, querying, and analysis.<br>

• 🧠 **SQL Concepts Used** – Joins, Subqueries, GROUP BY, HAVING, Aggregations, CTAS, Stored Procedures.<br>

• ⚙️ **Stored Procedures** – Used to automate book issuing and return processes.<br>

• 🔗 **Relational Database Design** – Used to establish relationships between tables.<br>

• 📁 **File Formats** – `.sql` files for schema creation and analytical queries.

---

# 🗂️ Database Structure

The database contains the following relational tables:

- `branch`
- `employees`
- `members`
- `books`
- `issued_status`
- `return_status`

These tables are connected using primary keys and foreign key relationships to manage library transactions efficiently.

---

# 🏗️ Database Setup

## 📌 Database Creation

```sql
CREATE DATABASE library_management;
```

---

## 📌 Tables Created

The following tables were created:

- Branch
- Employees
- Members
- Books
- Issued Status
- Return Status

The schema includes:
- Primary Keys
- Foreign Keys
- Relational Constraints

---

# 🔄 CRUD Operations

## 📌 Create Operations

Inserted records into tables such as `books`.

```sql
INSERT INTO books(isbn, book_title, category, rental_price, status, author, publisher)
VALUES('978-1-60129-456-2', 'To Kill a Mockingbird', 'Classic', 6.00, 'yes', 'Harper Lee', 'J.B. Lippincott & Co.');
```

---

## 📌 Read Operations

Retrieved records using SQL queries.

```sql
SELECT * FROM books;
```

---

## 📌 Update Operations

Updated member records.

```sql
UPDATE members
SET member_address = '125 Oak St'
WHERE member_id = 'C103';
```

---

## 📌 Delete Operations

Deleted records from issued status.

```sql
DELETE FROM issued_status
WHERE issued_id = 'IS121';
```

---

# 📊 SQL Analysis & Querying

## 📌 Books Issued by a Specific Employee

```sql
SELECT * FROM issued_status
WHERE issued_emp_id = 'E101';
```

---

## 📌 Members Who Issued More Than One Book

```sql
SELECT
    issued_emp_id,
    COUNT(*)
FROM issued_status
GROUP BY 1
HAVING COUNT(*) > 1;
```

---

# 🏗️ CTAS (Create Table As Select)

## 📌 Book Issue Count Summary Table

```sql
CREATE TABLE book_issued_cnt AS
SELECT b.isbn, b.book_title, COUNT(ist.issued_id) AS issue_count
FROM issued_status as ist
JOIN books as b
ON ist.issued_book_isbn = b.isbn
GROUP BY b.isbn, b.book_title;
```

---

# 📈 Data Analysis & Findings

## 📌 Retrieve Books in a Specific Category

```sql
SELECT * FROM books
WHERE category = 'Classic';
```

---

## 📌 Total Rental Income by Category

```sql
SELECT 
    b.category,
    SUM(b.rental_price),
    COUNT(*)
FROM issued_status as ist
JOIN books as b
ON b.isbn = ist.issued_book_isbn
GROUP BY 1;
```

---

## 📌 Members Registered in the Last 180 Days

```sql
SELECT * FROM members
WHERE reg_date >= CURRENT_DATE - INTERVAL '180 days';
```

---

## 📌 Employees with Branch Manager Details

```sql
SELECT 
    e1.emp_id,
    e1.emp_name,
    e1.position,
    e1.salary,
    b.*,
    e2.emp_name as manager
FROM employees as e1
JOIN branch as b
ON e1.branch_id = b.branch_id    
JOIN employees as e2
ON e2.emp_id = b.manager_id;
```

---

## 📌 Books Not Yet Returned

```sql
SELECT * FROM issued_status as ist
LEFT JOIN return_status as rs
ON rs.issued_id = ist.issued_id
WHERE rs.return_id IS NULL;
```

---

# ⚙️ Stored Procedures

## 📌 Procedure for Returning Books

The procedure:
- Inserts return records
- Updates book availability status
- Displays confirmation messages

```sql
CALL add_return_records('RS138', 'IS135', 'Good');
```

---

## 📌 Procedure for Issuing Books

The procedure:
- Checks book availability
- Issues books if available
- Updates book status
- Displays success/error messages

```sql
CALL issue_book('IS155', 'C108', '978-0-553-29698-2', 'E104');
```

---

# 📑 Advanced SQL Operations

## 📌 Overdue Books Analysis

Identified members with overdue books using joins and date calculations.

---

## 📌 Branch Performance Report

Created reports showing:
- Number of books issued
- Number of books returned
- Total revenue generated

---

## 📌 Active Members Table

Used CTAS to create a table containing members who issued books within the last 2 months.

---

## 📌 Employee Performance Analysis

Identified employees processing the highest number of book issues.

---

# 📌 Conclusion

This project demonstrates practical SQL skills through the development of a Library Management System. It covers database setup, relational schema design, CRUD operations, stored procedures, CTAS operations, and analytical SQL querying to manage and analyze library operations efficiently.
