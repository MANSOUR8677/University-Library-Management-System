# University Library Management System (ULMS)

## 1. Introduction

The University Library Management System (ULMS) is a database project developed to manage and organize the operations of a university library using Oracle Database and PL/SQL.

The system provides an organized way to manage colleges, courses, books, authors, categories, library branches, staff, members, reservations, loans, fines, and payments.

## 2. Project Objectives

- Organize and manage library information.
- Link university colleges and academic courses with their required textbooks.
- Store and retrieve book records efficiently.
- Manage library members and staff.
- Track book borrowing and return operations.
- Handle reservations and overdue fines.
- Record and manage payments.
- Maintain data accuracy and consistency.

## 3. Technologies Used

- Oracle Database
- Oracle SQL
- PL/SQL
- Oracle FreeSQL / Oracle SQL Developer
- GitHub

## 4. Database Structure

The database consists of 14 main tables:

| Table | Description |
|---|---|
| AUTHORS | Stores author information. |
| CATEGORIES | Stores book categories. |
| BOOKS | Stores book details. |
| BRANCHES | Stores library branch information. |
| BOOK_COPIES | Tracks individual book copies. |
| COLLEGES | Stores university college information. |
| COURSES | Stores academic course details and links them to colleges and textbooks. |
| DEPARTMENTS | Stores department information. |
| STAFF | Stores library staff information. |
| MEMBERS | Stores library member information. |
| RESERVATIONS | Manages book reservations. |
| LOANS | Records borrowing and return transactions. |
| FINES | Stores overdue fines. |
| PAYMENTS | Records fine payments. |

### Database Relationships

The database uses Primary Keys (PK) and Foreign Keys (FK) to establish relationships between the 14 tables.

| Parent Table | Child Table | Relationship |
|---|---|---|
| AUTHORS | BOOKS | One-to-Many (1:N) |
| CATEGORIES | BOOKS | One-to-Many (1:N) |
| BOOKS | BOOK_COPIES | One-to-Many (1:N) |
| BRANCHES | BOOK_COPIES | One-to-Many (1:N) |
| BRANCHES | STAFF | One-to-Many (1:N) |
| COLLEGES | COURSES | One-to-Many (1:N) |
| BOOKS | COURSES | One-to-Many (1:N) |
| DEPARTMENTS | MEMBERS | One-to-Many (1:N) |
| MEMBERS | RESERVATIONS | One-to-Many (1:N) |
| BOOKS | RESERVATIONS | One-to-Many (1:N) |
| BOOK_COPIES | LOANS | One-to-Many (1:N) |
| MEMBERS | LOANS | One-to-Many (1:N) |
| STAFF | LOANS | One-to-Many (1:N) |
| LOANS | FINES | One-to-Many (1:N) |
| FINES | PAYMENTS | One-to-Many (1:N) |
| STAFF | PAYMENTS | One-to-Many (1:N) |

These relationships help maintain referential integrity and organize the data across the library system.

## 5. Main System Features

### Book Management
- Add and manage books.
- Organize books by category and author.
- Track individual book copies.

### College & Course Management
- Store university colleges and academic courses.
- Link courses to their respective colleges and required textbooks.

### Member Management
- Store member information.
- Manage library membership records.

### Staff Management
- Store and maintain staff information.
- Assign staff members to library branches.
- Manage staff roles and contact information.

### Reservation Management
- Record book reservations.
- Track reservation status.

### Loan Management
- Record borrowing transactions.
- Track borrowing and return dates.
- Manage loan status.

### Fine and Payment Management
- Record overdue fines.
- Track payment transactions.
- Maintain payment records.

## 6. Database Programming Features

The project uses Oracle SQL and PL/SQL features, including:

- Primary Keys and Foreign Keys.
- Constraints for data integrity.
- Stored Procedures.
- Functions.
- Database Triggers.
- Views.
- Cursor-based operations.
- SQL Queries.

### Stored Procedures

The database includes 14 insertion procedures, one for each main table:

- authorsInsert
- categoriesInsert
- booksInsert
- branchesInsert
- bookCopiesInsert
- collegesInsert
- coursesInsert
- departmentsInsert
- staffInsert
- membersInsert
- reservationsInsert
- loansInsert
- finesInsert
- paymentsInsert

Additional procedure:

- displayActiveMembers: Uses a cursor to display active library members.

### Database Function

- getBranchDetails: Returns branch information based on the provided branch ID.

### Database Views

The project includes five views:

| View Name | Purpose |
|---|---|
| booksCatalogView | Displays book details, authors, and categories. |
| bookCopiesBranchView | Displays book copies and their library branches. |
| memberLoansView | Displays member borrowing transactions. |
| finesPaymentsAuditView | Displays fines and related payment information. |
| collegeCoursesBooksView | Displays colleges, their courses, and assigned textbooks. |

### Database Trigger

- trg_updateCopyStatusOnLoan: Automatically updates the physical book copy status when a loan is inserted or updated.

## 7. Entity Relationship Diagram (ERD)

The Entity Relationship Diagram (ERD) represents the conceptual database structure of the University Library Management System.

It illustrates:
- The 14 database entities.
- Entity attributes.
- Primary Keys (PK).
- Foreign Keys (FK).
- Relationships and cardinality between entities.

The ERD is available in the repository as `ULMS_ER.jpeg`.

![University Library Management System ER Diagram](ULMS_ER.jpeg)

## 8. Database Constraints

The ULMS database uses different integrity constraints to maintain data accuracy and consistency.

### Primary Key Constraints
Each table has a Primary Key that uniquely identifies every record.

### Foreign Key Constraints
Foreign Keys establish relationships between related tables and prevent invalid references.

### NOT NULL Constraints
Required attributes are defined using NOT NULL to prevent missing values.

### UNIQUE Constraints
Unique constraints prevent duplicate values in important fields such as ISBN, email, barcode, course code, and receipt number.

### CHECK Constraints
Check constraints validate data values, including:

- Book copy status.
- Loan status.
- Reservation status.
- Member type and status.
- Fine status.
- Payment method.
- Positive fine and payment amounts.

### DEFAULT Constraints
Default values are used for selected fields, including dates and record statuses.

## 9. Database Implementation

The database is implemented using Oracle SQL and PL/SQL.

The main SQL script includes:
- Sample data insertion (9 colleges, 55 academic courses, 20 authors, 20 discipline-specific textbooks, and 10 book copies across 4 branches).
- Table creation statements.
- Relationship and constraint definitions.
- Sample data insertion.
- Stored procedures and functions.
- Triggers and views.
- SQL queries for testing.

## 10. How to Run the Project

1. Open Oracle FreeSQL (`freesql.com`) or Oracle SQL Developer.
2. Open the SQL Worksheet.
3. Copy the contents of the main SQL script (`ULMS_Database.sql`).
4. Execute the entire script (`Run Script` / `F5`).
5. Run the provided queries to verify the views, procedures, and functions.

## 11. Project Purpose

This project was developed for academic purposes as part of a Database Concepts and Design course.

It demonstrates practical knowledge of relational database design, SQL, and PL/SQL programming.

## 12. Conclusion

The University Library Management System provides a structured database solution for managing university library operations. It demonstrates how database concepts and programming techniques can be applied to build an organized and reliable information system.

---

**Project:** University Library Management System (ULMS)  
**Database Platform:** Oracle Database  
**Programming Language:** SQL and PL/SQL  
**Project Type:** Academic Database Project
