# University Library Management System (ULMS)

A comprehensive University Library Management System developed using Oracle SQL and PL/SQL to manage colleges, courses, books, authors, members, staff, loans, reservations, fines, and payments.

![Project Status](https://img.shields.io/badge/Status-Completed-brightgreen)
![Database](https://img.shields.io/badge/Database-sql-blue)
![normalization](https://img.shields.io/badge/normalization-3NF-orange)

## 1. Project Overview

The University Library Management System (ULMS) is a relational database project designed to organize and manage university library operations.

The system manages colleges, courses, books, authors, categories, library branches, book copies, departments, staff, members, reservations, loans, fines, and payments.

The project follows a structured database development approach, covering database design, relational modeling, SQL implementation, and database programming using Oracle Database.

### Database Development Lifecycle

1. Requirements Analysis
2. Conceptual Database Design
3. Entity Relationship Diagram (ERD)
4. Logical Database Design
5. Database Normalization
6. Physical Database Implementation
7. SQL Queries and Database Programming

## 2. Key Features

- College and academic course management
- Book and author management
- Book category management
- Library branch management
- Department management
- Staff and member management
- Book copy management
- Book reservations
- Book borrowing and returns
- Fine calculation and management
- Payment tracking
- Data integrity using Primary Keys and Foreign Keys
- Data validation using CHECK, UNIQUE, and NOT NULL constraints
- Automated book copy status updates using Triggers
- Stored Procedures and Functions
- Database Views for organized data retrieval
- Sample data for testing database operations

## 3. Database Design

The ULMS database is designed using a relational database model consisting of 14 main tables.

### Database Tables

| No. | Table Name | Description |
|---|---|---|
| 1 | AUTHORS | Stores author information |
| 2 | CATEGORIES | Stores book categories |
| 3 | BOOKS | Stores book details |
| 4 | BRANCHES | Stores library branch information |
| 5 | BOOK_COPIES | Manages physical book copies |
| 6 | COLLEGES | Stores university college information |
| 7 | COURSES | Stores academic courses linked to colleges and textbooks |
| 8 | DEPARTMENTS | Stores university departments |
| 9 | STAFF | Stores library staff information |
| 10 | MEMBERS | Stores library member information |
| 11 | RESERVATIONS | Manages book reservations |
| 12 | LOANS | Records borrowing and return transactions |
| 13 | FINES | Manages fines associated with loans |
| 14 | PAYMENTS | Records fine payment transactions |

### Entity Relationship Diagram (ERD)

The ERD illustrates the database entities, attributes, primary keys, foreign keys, and relationships between the 14 tables.

![University Library Management System ER Diagram](ULMS_ER.jpeg)

## 4. Relationships & Cardinality

The database uses Primary Keys and Foreign Keys to establish relationships between its tables and maintain referential integrity.

### Table Relationships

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

### Referential Integrity

- Primary Keys uniquely identify each record.
- Foreign Keys connect related tables.
- Referential integrity prevents invalid references between records.
- Database constraints help maintain data consistency.

## 5. Normalization Process

Database normalization is used to organize relational tables, reduce unnecessary data redundancy, and maintain data integrity.

The ULMS database applies normalization principles through the separation of major entities into independent tables connected by primary and foreign keys.

### First Normal Form (1NF)

The database tables follow First Normal Form principles:

- Each table has a primary key to uniquely identify records.
- Each column stores a single value.
- Repeating groups and multivalued columns are avoided.
- Each record represents one entity or transaction.

**Example:**
The AUTHORS table stores author information separately, while the BOOKS table references authors through authorID.

### Second Normal Form (2NF)

The database follows Second Normal Form principles:

- Tables satisfy First Normal Form.
- Every table uses a single-column primary key.
- Non-key attributes depend on the whole primary key.
- Partial dependencies are avoided.

**Example:**
The LOANS table uses loanID as its primary key, and its attributes describe the specific loan transaction.

### Third Normal Form (3NF)

The database design applies Third Normal Form principles by separating independent entities into dedicated tables.

**Examples:**

- AUTHORS stores author details separately from BOOKS.
- CATEGORIES stores category details separately from BOOKS.
- BRANCHES stores branch information separately from BOOK_COPIES.
- COLLEGES stores college details separately from COURSES.
- DEPARTMENTS stores department information separately from MEMBERS.

Foreign keys connect these tables without unnecessarily duplicating the descriptive information of related entities.

### Normalization Benefits

- Reduces unnecessary data duplication.
- Improves data consistency.
- Supports referential integrity.
- Simplifies database maintenance.
- Makes the database easier to extend.

## 6. SQL Queries and Database Operations

The following SQL queries demonstrate how the database retrieves and manages library information through predefined database views, procedures, and functions.

### Database Views, Procedures, and Functions

```sql
SELECT * FROM booksCatalogView;
SELECT * FROM bookCopiesBranchView;
SELECT * FROM memberLoansView;
SELECT * FROM finesPaymentsAuditView;
SELECT * FROM collegeCoursesBooksView;

BEGIN
    displayActiveMembers;
END;
/

SELECT getBranchDetails(1) AS branchDetails FROM dual;
```

## 7. Use Case Overview

This section outlines the main operations supported by the University Library Management System.

### Main Actors

- **Library Staff:** Manages colleges, courses, books, book copies, members, loans, reservations, fines, and payments.
- **Library Members:** Participate in book reservation and borrowing operations.

### Main Use Cases

- Manage Colleges and Academic Courses
- Manage Books and Authors
- Manage Book Categories
- Manage Library Branches
- Manage Members and Staff
- Manage Book Copies
- Create and Manage Reservations
- Process Book Loans and Returns
- Manage Fines and Payments
- Retrieve Library Information

## 8. Technology Stack

| Technology | Purpose |
|---|---|
| Oracle Database | Relational Database Management System |
| Oracle SQL | Database creation and data manipulation |
| PL/SQL | Stored Procedures, Functions, and Triggers |
| Oracle FreeSQL / SQL Developer | Database development and execution environment |
| GitHub | Project version control and documentation |

## 9. Repository Structure

```text
University-Library-Management-System/
│
├── database/
│   └── ULMS_Database.sql
│
├── ULMS_ER.jpeg
├── PROJECT_DOCUMENTATION.md
├── README.md
└── LICENSE
```

## 10. Authors

**GitHub:** [MANSOUR8677](https://github.com/MANSOUR8677) | [ibra-swar](https://github.com/ibra-swar)

**Project:** University Library Management System (ULMS)

**Purpose:** Academic Database Project
