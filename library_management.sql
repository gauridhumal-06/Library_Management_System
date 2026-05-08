USE library_management;
DROP TABLE IF EXISTS branch;
CREATE TABLE branch
(
            branch_id VARCHAR(10) PRIMARY KEY,
            manager_id VARCHAR(10),
            branch_address VARCHAR(30),
            contact_no VARCHAR(15)
);
ALTER TABLE branch
MODIFY COLUMN contact_no VARCHAR(20);

SELECT * FROM branch;
-- Create table "Employee"
DROP TABLE IF EXISTS employees;
CREATE TABLE employees
(
            emp_id VARCHAR(10) PRIMARY KEY,
            emp_name VARCHAR(30),
            position VARCHAR(30),
            salary DECIMAL(10,2),
            branch_id VARCHAR(10)
           
);
SELECT * FROM employees;


-- Create table "Members"
DROP TABLE IF EXISTS members;
CREATE TABLE members
(
            member_id VARCHAR(10) PRIMARY KEY,
            member_name VARCHAR(30),
            member_address VARCHAR(30),
            reg_date DATE
);
SELECT * FROM members;


-- Create table "Books"
DROP TABLE IF EXISTS books;
CREATE TABLE books
(
            isbn VARCHAR(50) PRIMARY KEY,
            book_title VARCHAR(80),
            category VARCHAR(30),
            rental_price DECIMAL(10,2),
            status VARCHAR(10),
            author VARCHAR(30),
            publisher VARCHAR(30)
);
SELECT * FROM books;


-- Create table "IssueStatus"
DROP TABLE IF EXISTS issued_status;
CREATE TABLE issued_status
(
            issued_id VARCHAR(10) PRIMARY KEY,
            issued_member_id VARCHAR(30),
            issued_book_name VARCHAR(80),
            issued_date DATE,
            issued_book_isbn VARCHAR(50),
            issued_emp_id VARCHAR(10)
            
);


ALTER TABLE issued_status DROP FOREIGN KEY fk_members;
ALTER TABLE issued_status
MODIFY COLUMN issued_member_id varchar(10);

-- Create table "ReturnStatus"
DROP TABLE IF EXISTS return_status;
CREATE TABLE return_status
(
            return_id VARCHAR(10) PRIMARY KEY,
            issued_id VARCHAR(30),
            return_book_name VARCHAR(80),
            return_date DATE,
            return_book_isbn VARCHAR(50)
      
);

ALTER TABLE issued_status
ADD CONSTRAINT fk_members
FOREIGN KEY (issued_member_id)
REFERENCES members(member_id);

ALTER TABLE issued_status 
ADD CONSTRAINT fk_books
FOREIGN KEY (issued_book_isbn)
REFERENCES books(isbn);

ALTER TABLE issued_status
ADD CONSTRAINT fk_employee
FOREIGN KEY (issued_emp_id)
REFERENCES employees(emp_id);

ALTER TABLE employees
ADD CONSTRAINT fk_branch
FOREIGN KEY (branch_id)
REFERENCES branch(branch_id);

ALTER TABLE return_status
ADD CONSTRAINT fk_issued
FOREIGN KEY (issued_id)
REFERENCES issued_status(issued_id);


-- Done with the creation of the schema 

-- First import the parent table always then the child table
SELECT * FROM branch;
SELECT * FROM members;
SELECT * FROM books;
SELECT * FROM employees;
SELECT * FROM issued_status;
SELECT * FROM return_status;


-- Create a New Book Record -- "978-1-60129-456-2', 'To Kill a Mockingbird', 'Classic', 6.00, 'yes', 'Harper Lee', 'J.B. Lippincott & Co.')"
-- And read the data

INSERT INTO books (isbn,book_title,category,rental_price,status,author,publisher)
VALUES ('978-1-60129-456-2', 'To Kill a Mockingbird', 'Classic', 6.00, 'yes', 'Harper Lee', 'J.B. Lippincott & Co.');
SELECT * FROM books;

-- Update an existing member's Address
SELECT * FROM members;
UPDATE members 
SET member_address = '125 Oak St'
WHERE member_id = 'C103'; 

-- Delete the record from the issued table where issued_id = 'IS121'

SELECT * FROM issued_status;
DELETE FROM issued_status
WHERE issued_id = 'IS121';

-- Select all books issued by the employee with emp_id = 'E101'
SELECT * FROM books;
SELECT * FROM issued_status;

SELECT * FROM issued_status
WHERE issued_emp_id = 'E101';

--  List Members Who Have Issued More Than One Book 
-- Objective: Use GROUP BY to find members who have issued more than one book
SELECT issued_member_id,COUNT(*) AS no_of_books 
FROM issued_status
GROUP BY issued_member_id
HAVING no_of_books > 1;

-- CTAS (Create Table As Select)
-- Create Summary Tables: Used CTAS to generate new tables based on query results - each book and total book_issued_cnt**
SELECT * FROM issued_status;
CREATE TABLE book_cnt AS 
SELECT 
	issued_book_isbn,
	issued_book_name,
	COUNT(issued_id) AS book_issued_count
FROM issued_status
GROUP BY issued_book_isbn,issued_book_name;

SELECT * FROM book_cnt
ORDER BY book_issued_count DESC;


-- Books according to their specific category
SELECT * FROM books
WHERE category = 'Children';

-- Find Total Rental Income by Category:
SELECT * FROM issued_status;

SELECT category,SUM(rental_price * Total_no_of_books),SUM(Total_no_of_books)
FROM books
JOIN (
SELECT issued_book_isbn, COUNT(*) AS Total_no_of_books
FROM issued_status 
GROUP BY 1) AS t
ON books.isbn = t.issued_book_isbn
GROUP BY category;


SELECT b.category,b.book_title,SUM(b.rental_price),COUNT(*) AS total_no_of_books
FROM books b
JOIN issued_status i
ON b.isbn = i.issued_book_isbn
GROUP BY 1;
	
-- List Members Who Registered in the Last 180 Days:
SELECT * FROM members
WHERE DATEDIFF(CURRENT_DATE(),reg_date) <=180;

-- List Employees with Their Branch Manager's Name and their branch details:
SELECT * FROM Employees;
SELECT * FROM Branch;


SELECT t.emp_id,t.emp_name,e1.emp_name AS manager_name,t.branch_id,t.branch_address,t.contact_no
FROM Employees e1 
JOIN (
SELECT e.emp_id,e.emp_name,b.manager_id,b.branch_id,b.branch_address,b.contact_no
FROM Employees e 
JOIN Branch b 
ON e.branch_id = b.branch_id ) as t
ON t.manager_id = e1.emp_id;

-- OR--
SELECT 
e1.emp_id,e1.emp_name,
b.*,
e2.emp_name as manager
FROM Employees e1 
JOIN branch b
ON e1.branch_id = b.branch_id
JOIN Employees e2
ON b.manager_id = e2.emp_id;

-- Create a Table of Books with Rental Price Above a Certain Threshold:
CREATE TABLE expensive_books AS
SELECT  * FROM books
WHERE rental_price > 7.00;

-- Retrieve the List of Books Not Yet Returned
SELECT * FROM return_status;

SELECT i.* FROM 
issued_status i
LEFT JOIN return_status r
ON i.issued_id = r.issued_id
WHERE r.return_id IS NULL;


/*
Task 13: Identify Members with Overdue Books
Write a query to identify members who have overdue books (assume a 30-day return period). 
Display the member's_id, member's name, book title, issue date, and days overdue.
*/

SELECT * FROM issued_status;
SELECT * FROM members;
SELECT * FROM return_status;

SELECT i.issued_id,issued_book_name,issued_date,m.member_id,m.member_name,r.return_date,DATEDIFF(r.return_date,i.issued_date) AS days
FROM issued_status i 
JOIN members m 
ON i.issued_member_id = m.member_id
LEFT JOIN return_status r 
ON i.issued_id = r.issued_id
WHERE DATEDIFF(r.return_date,i.issued_date) > 30 OR r.return_date IS NULL;

-- Advanced SQL operations
-- Currently they have overdue books like the last 30 days 
SELECT m.member_id,m.member_name,i.issued_book_name,i.issued_date,
-- r.return_date,
DATEDIFF(CURRENT_DATE(),i.issued_date) AS days
FROM issued_status i 
JOIN members m 
ON i.issued_member_id = m.member_id
LEFT JOIN return_status r 
ON i.issued_id = r.issued_id
WHERE DATEDIFF(CURRENT_DATE(),i.issued_date) > 30 AND r.return_date IS NULL
ORDER BY 1;


-- Update Book Status On Return 
-- Write a query to update the status of books in the books table to "Yes" when they are returned (based on entries in the return_status table).
SELECT * FROM return_status;
ALTER TABLE return_status
ADD COLUMN book_quality VARCHAR(10);

DELIMITER $$

CREATE PROCEDURE add_return_records(
    IN p_return_id VARCHAR(10),
    IN p_issued_id VARCHAR(10),
    IN p_book_quality VARCHAR(10)
)
BEGIN
    DECLARE v_isbn VARCHAR(50);
    DECLARE v_book_name VARCHAR(80);

    -- inserting into returns based on users input
    INSERT INTO return_status(return_id, issued_id, return_date, book_quality)
    VALUES (p_return_id, p_issued_id, CURRENT_DATE, p_book_quality);

    SELECT 
        issued_book_isbn,
        issued_book_name
    INTO
        v_isbn,
        v_book_name
    FROM issued_status
    WHERE issued_id = p_issued_id;

    UPDATE books
    SET status = 'yes'
    WHERE isbn = v_isbn;

    -- replacement for RAISE NOTICE
    SELECT CONCAT('Thank you for returning the book: ', v_book_name) AS message;

END$$

DELIMITER ;


-- calling function 
CALL add_return_records('RS138', 'IS135', 'Good');

-- calling function 
CALL add_return_records('RS148', 'IS140', 'Good');


-- Branch Performance Report
-- Create a query that generates a performance report for each branch, showing the number of books issued, the number of books returned, and the total revenue generated from book rentals.

SELECT * FROM branch;
SELECT * FROM issued_status;
SELECT * FROM employees;
SELECT * FROM return_status;
SELECT * FROM books;

CREATE TABLE branch_reports
AS 
SELECT b.branch_id,
		COUNT(i.issued_id) AS no_of_books_issued,
        COUNT(r.return_id) AS no_of_books_returned,
        SUM(bk.rental_price) AS total_revenue_generated
FROM 
issued_status i
JOIN employees e
ON i.issued_emp_id = e.emp_id
JOIN branch b 
ON e.branch_id = b.branch_id
LEFT JOIN return_status r
ON r.issued_id = i.issued_id
JOIN books bk
ON i.issued_book_isbn = bk.isbn
GROUP BY b.branch_id;


SELECT * FROM branch_reports;

-- CTAS: Create a Table of Active Members
-- Use the CREATE TABLE AS (CTAS) statement to create a new table active_members containing members who have issued at least one book in the last 2 months.

SELECT * FROM issued_status;

CREATE TABLE active_members AS
SELECT * FROM 
members
WHERE member_id IN (

SELECT issued_member_id
FROM issued_status
WHERE DATEDIFF('2024-03-10',issued_date) <= 60);

DROP TABLE active_members;


SELECT * FROM active_members;



-- Find Employees with the Most Book Issues Processed
-- Write a query to find the top 3 employees who have processed the most book issues. Display the employee name, number of books processed, and their branch.
SELECT * FROM issued_status;
SELECT * FROM employees;

SELECT e.emp_id,e.emp_name,b.*,t.book_issued_processed FROM 
employees e 
JOIN (
SELECT issued_emp_id,COUNT(issued_id) AS book_issued_processed
FROM issued_status
GROUP BY issued_emp_id
ORDER BY book_issued_processed DESC
 LIMIT 3)as t
 ON e.emp_id = t.issued_emp_id
 JOIN branch b
 ON e.branch_id = b.branch_id;
 
 SELECT * FROM books;
 -- Write a query to identify members who have issued books more than twice with the status "damaged" in the books table. 
 -- Display the member name, book title, and the number of times they've issued damaged books.
 
 SELECT * FROM issued_status;
 SELECT i.issued_member_id,i.issued_book_name,COUNT(b.status) AS damaged_books_receieved
 FROM issued_status i 
 JOIN books b
 ON i.issued_book_isbn = b.isbn
 WHERE b.status = 'Damaged'
 GROUP BY 1 ,2
 HAVING damaged_books_receieved >= 2;
 
SELECT issued_member_id,issued_book_name,COUNT(issued_book_isbn)
FROM issued_status
GROUP BY 1,2;
 
UPDATE books
SET status ='Damaged'
WHERE isbn = '978-0-679-76489-8' OR isbn = '978-0-525-47535-5';


