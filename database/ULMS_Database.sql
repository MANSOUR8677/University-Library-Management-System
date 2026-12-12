SET DEFINE OFF;
SET SERVEROUTPUT ON;

-- 0. Clean up existing tables
BEGIN
    FOR t IN (
        SELECT table_name FROM user_tables
        WHERE table_name IN (
            'PAYMENTS', 'FINES', 'LOANS', 'RESERVATIONS', 'COURSES',
            'COLLEGES', 'MEMBERS', 'STAFF', 'BOOK_COPIES', 'BRANCHES',
            'DEPARTMENTS', 'BOOKS', 'CATEGORIES', 'AUTHORS'
        )
    ) LOOP
        EXECUTE IMMEDIATE 'DROP TABLE ' || t.table_name || ' CASCADE CONSTRAINTS';
    END LOOP;
END;
/

-- 1. AUTHORS
CREATE TABLE AUTHORS (
    authorID     NUMBER(6) PRIMARY KEY,
    fullName     VARCHAR2(100) NOT NULL,
    nationality  VARCHAR2(50),
    birthYear    NUMBER(4) CHECK (birthYear BETWEEN 1000 AND 2010),
    biography    VARCHAR2(500)
);

-- 2. CATEGORIES
CREATE TABLE CATEGORIES (
    categoryID    NUMBER(4) PRIMARY KEY,
    categoryName  VARCHAR2(80) NOT NULL UNIQUE,
    deweyCode     VARCHAR2(20) NOT NULL UNIQUE,
    description   VARCHAR2(300)
);

-- 3. BOOKS
CREATE TABLE BOOKS (
    bookID      NUMBER(8) PRIMARY KEY,
    isbn        VARCHAR2(20) NOT NULL UNIQUE,
    title       VARCHAR2(200) NOT NULL,
    publisher   VARCHAR2(100) NOT NULL,
    pubYear     NUMBER(4),
    edition     VARCHAR2(20) DEFAULT '1st',
    authorID    NUMBER(6),
    categoryID  NUMBER(4),
    CONSTRAINT booksFK1 FOREIGN KEY (authorID)
        REFERENCES AUTHORS(authorID),
    CONSTRAINT booksFK2 FOREIGN KEY (categoryID)
        REFERENCES CATEGORIES(categoryID)
);

-- 4. BRANCHES
CREATE TABLE BRANCHES (
    branchID       NUMBER(4) PRIMARY KEY,
    branchName     VARCHAR2(100) NOT NULL UNIQUE,
    campusLocation VARCHAR2(120) NOT NULL,
    phone          VARCHAR2(20) NOT NULL,
    openingHours   VARCHAR2(60) NOT NULL
);

-- 5. BOOK_COPIES
CREATE TABLE BOOK_COPIES (
    copyID         NUMBER(10) PRIMARY KEY,
    barcode        VARCHAR2(30) NOT NULL UNIQUE,
    copyStatus     VARCHAR2(20) DEFAULT 'AVAILABLE'
        CHECK (copyStatus IN ('AVAILABLE', 'LOANED', 'RESERVED', 'MAINTENANCE')),
    conditionNotes VARCHAR2(200) DEFAULT 'Good',
    acquiredDate   DATE NOT NULL,
    bookID         NUMBER(8),
    branchID       NUMBER(4),
    CONSTRAINT copiesBookFK FOREIGN KEY (bookID)
        REFERENCES BOOKS(bookID),
    CONSTRAINT copiesBranchFK FOREIGN KEY (branchID)
        REFERENCES BRANCHES(branchID)
);

-- 6. DEPARTMENTS
CREATE TABLE DEPARTMENTS (
    deptID       NUMBER(4) PRIMARY KEY,
    deptName     VARCHAR2(100) NOT NULL UNIQUE,
    collegeName  VARCHAR2(120) NOT NULL,
    buildingCode VARCHAR2(20)
);

-- 7. STAFF
CREATE TABLE STAFF (
    staffID    NUMBER(6) PRIMARY KEY,
    empNo      VARCHAR2(20) NOT NULL UNIQUE,
    fullName   VARCHAR2(100) NOT NULL,
    roleTitle  VARCHAR2(60)
        CHECK (roleTitle IN ('Chief Librarian', 'Circulation Officer', 'Cataloger', 'Cashier')),
    email      VARCHAR2(100) NOT NULL UNIQUE,
    hireDate   DATE NOT NULL,
    branchID   NUMBER(4),
    CONSTRAINT staffBranchFK FOREIGN KEY (branchID)
        REFERENCES BRANCHES(branchID)
);

-- 8. MEMBERS
CREATE TABLE MEMBERS (
    memberID    NUMBER(8) PRIMARY KEY,
    univID      VARCHAR2(20) NOT NULL UNIQUE,
    fullName    VARCHAR2(100) NOT NULL,
    email       VARCHAR2(100) NOT NULL UNIQUE,
    phone       VARCHAR2(20) NOT NULL,
    memberType  VARCHAR2(20)
        CHECK (memberType IN ('STUDENT', 'FACULTY', 'RESEARCHER')),
    status      VARCHAR2(15) DEFAULT 'ACTIVE'
        CHECK (status IN ('ACTIVE', 'SUSPENDED', 'GRADUATED')),
    deptID      NUMBER(4),
    CONSTRAINT membersDeptFK FOREIGN KEY (deptID)
        REFERENCES DEPARTMENTS(deptID)
);

-- 9. RESERVATIONS
CREATE TABLE RESERVATIONS (
    reservationID  NUMBER(10) PRIMARY KEY,
    resDate        DATE DEFAULT SYSDATE NOT NULL,
    expiryDate     DATE NOT NULL,
    resStatus      VARCHAR2(20) DEFAULT 'PENDING'
        CHECK (resStatus IN ('PENDING', 'FULFILLED', 'CANCELLED', 'EXPIRED')),
    memberID       NUMBER(8),
    bookID         NUMBER(8),
    CONSTRAINT reservationsMemberFK FOREIGN KEY (memberID)
        REFERENCES MEMBERS(memberID),
    CONSTRAINT reservationsBookFK FOREIGN KEY (bookID)
        REFERENCES BOOKS(bookID)
);

-- 10. LOANS
CREATE TABLE LOANS (
    loanID      NUMBER(10) PRIMARY KEY,
    loanDate    DATE DEFAULT SYSDATE NOT NULL,
    dueDate     DATE NOT NULL,
    returnDate  DATE,
    loanStatus  VARCHAR2(20) DEFAULT 'ACTIVE'
        CHECK (loanStatus IN ('ACTIVE', 'RETURNED', 'OVERDUE', 'LOST')),
    copyID      NUMBER(10),
    memberID    NUMBER(8),
    staffID     NUMBER(6),
    CONSTRAINT loansCopyFK FOREIGN KEY (copyID)
        REFERENCES BOOK_COPIES(copyID),
    CONSTRAINT loansMemberFK FOREIGN KEY (memberID)
        REFERENCES MEMBERS(memberID),
    CONSTRAINT loansStaffFK FOREIGN KEY (staffID)
        REFERENCES STAFF(staffID)
);

-- 11. FINES
CREATE TABLE FINES (
    fineID      NUMBER(10) PRIMARY KEY,
    fineAmount  NUMBER(8,2) NOT NULL CHECK (fineAmount > 0),
    fineReason  VARCHAR2(100) NOT NULL,
    issuedDate  DATE DEFAULT SYSDATE NOT NULL,
    fineStatus  VARCHAR2(20) DEFAULT 'UNPAID'
        CHECK (fineStatus IN ('UNPAID', 'PARTIAL', 'PAID', 'WAIVED')),
    loanID      NUMBER(10),
    CONSTRAINT finesLoanFK FOREIGN KEY (loanID)
        REFERENCES LOANS(loanID)
);

-- 12. PAYMENTS
CREATE TABLE PAYMENTS (
    paymentID     NUMBER(10) PRIMARY KEY,
    amountPaid    NUMBER(8,2) NOT NULL CHECK (amountPaid > 0),
    paymentDate   DATE DEFAULT SYSDATE NOT NULL,
    paymentMethod VARCHAR2(20)
        CHECK (paymentMethod IN ('MADA', 'CASH', 'SADAD', 'APPLE_PAY')),
    receiptNo     VARCHAR2(30) NOT NULL UNIQUE,
    fineID        NUMBER(10),
    staffID       NUMBER(6),
    CONSTRAINT paymentsFineFK FOREIGN KEY (fineID)
        REFERENCES FINES(fineID),
    CONSTRAINT paymentsStaffFK FOREIGN KEY (staffID)
        REFERENCES STAFF(staffID)
);

-- 13. COLLEGES (Matches ULMS_ER.jpeg)
CREATE TABLE COLLEGES (
    collegeID    NUMBER(4) PRIMARY KEY,
    collegeName  VARCHAR2(120) NOT NULL UNIQUE,
    buildingCode VARCHAR2(20)
);

-- 14. COURSES (Matches ULMS_ER.jpeg: linked to COLLEGES via collegeID)
CREATE TABLE COURSES (
    courseID    NUMBER(6) PRIMARY KEY,
    courseCode  VARCHAR2(20) NOT NULL UNIQUE,
    courseName  VARCHAR2(120) NOT NULL,
    collegeID   NUMBER(4) NOT NULL,
    bookID      NUMBER(8),
    CONSTRAINT coursesFK1 FOREIGN KEY (collegeID)
        REFERENCES COLLEGES(collegeID),
    CONSTRAINT coursesFK2 FOREIGN KEY (bookID)
        REFERENCES BOOKS(bookID)
);

-- Insertion procedures (14 Procedures)
CREATE OR REPLACE PROCEDURE authorsInsert (
    pauthorID    AUTHORS.authorID%TYPE,
    pfullName    AUTHORS.fullName%TYPE,
    pnationality AUTHORS.nationality%TYPE,
    pbirthYear   AUTHORS.birthYear%TYPE,
    pbiography   AUTHORS.biography%TYPE
) AS
BEGIN
    INSERT INTO AUTHORS (authorID, fullName, nationality, birthYear, biography)
    VALUES (pauthorID, pfullName, pnationality, pbirthYear, pbiography);
END;
/

CREATE OR REPLACE PROCEDURE categoriesInsert (
    pcategoryID   CATEGORIES.categoryID%TYPE,
    pcategoryName CATEGORIES.categoryName%TYPE,
    pdeweyCode    CATEGORIES.deweyCode%TYPE,
    pdescription  CATEGORIES.description%TYPE
) AS
BEGIN
    INSERT INTO CATEGORIES (categoryID, categoryName, deweyCode, description)
    VALUES (pcategoryID, pcategoryName, pdeweyCode, pdescription);
END;
/

CREATE OR REPLACE PROCEDURE booksInsert (
    pbookID     BOOKS.bookID%TYPE,
    pisbn       BOOKS.isbn%TYPE,
    ptitle      BOOKS.title%TYPE,
    ppublisher  BOOKS.publisher%TYPE,
    ppubYear    BOOKS.pubYear%TYPE,
    pedition    BOOKS.edition%TYPE,
    pauthorID   BOOKS.authorID%TYPE,
    pcategoryID BOOKS.categoryID%TYPE
) AS
BEGIN
    INSERT INTO BOOKS (bookID, isbn, title, publisher, pubYear, edition, authorID, categoryID)
    VALUES (pbookID, pisbn, ptitle, ppublisher, ppubYear, pedition, pauthorID, pcategoryID);
END;
/

CREATE OR REPLACE PROCEDURE branchesInsert (
    pbranchID       BRANCHES.branchID%TYPE,
    pbranchName     BRANCHES.branchName%TYPE,
    pcampusLocation BRANCHES.campusLocation%TYPE,
    pphone          BRANCHES.phone%TYPE,
    popeningHours   BRANCHES.openingHours%TYPE
) AS
BEGIN
    INSERT INTO BRANCHES (branchID, branchName, campusLocation, phone, openingHours)
    VALUES (pbranchID, pbranchName, pcampusLocation, pphone, popeningHours);
END;
/

CREATE OR REPLACE PROCEDURE bookCopiesInsert (
    pcopyID         BOOK_COPIES.copyID%TYPE,
    pbarcode        BOOK_COPIES.barcode%TYPE,
    pcopyStatus     BOOK_COPIES.copyStatus%TYPE,
    pconditionNotes BOOK_COPIES.conditionNotes%TYPE,
    pacquiredDate   BOOK_COPIES.acquiredDate%TYPE,
    pbookID         BOOK_COPIES.bookID%TYPE,
    pbranchID       BOOK_COPIES.branchID%TYPE
) AS
BEGIN
    INSERT INTO BOOK_COPIES (copyID, barcode, copyStatus, conditionNotes, acquiredDate, bookID, branchID)
    VALUES (pcopyID, pbarcode, pcopyStatus, pconditionNotes, pacquiredDate, pbookID, pbranchID);
END;
/

CREATE OR REPLACE PROCEDURE departmentsInsert (
    pdeptID       DEPARTMENTS.deptID%TYPE,
    pdeptName     DEPARTMENTS.deptName%TYPE,
    pcollegeName  DEPARTMENTS.collegeName%TYPE,
    pbuildingCode DEPARTMENTS.buildingCode%TYPE
) AS
BEGIN
    INSERT INTO DEPARTMENTS (deptID, deptName, collegeName, buildingCode)
    VALUES (pdeptID, pdeptName, pcollegeName, pbuildingCode);
END;
/

CREATE OR REPLACE PROCEDURE staffInsert (
    pstaffID   STAFF.staffID%TYPE,
    pempNo     STAFF.empNo%TYPE,
    pfullName  STAFF.fullName%TYPE,
    proleTitle STAFF.roleTitle%TYPE,
    pemail     STAFF.email%TYPE,
    phireDate  STAFF.hireDate%TYPE,
    pbranchID  STAFF.branchID%TYPE
) AS
BEGIN
    INSERT INTO STAFF (staffID, empNo, fullName, roleTitle, email, hireDate, branchID)
    VALUES (pstaffID, pempNo, pfullName, proleTitle, pemail, phireDate, pbranchID);
END;
/

CREATE OR REPLACE PROCEDURE membersInsert (
    pmemberID   MEMBERS.memberID%TYPE,
    punivID     MEMBERS.univID%TYPE,
    pfullName   MEMBERS.fullName%TYPE,
    pemail      MEMBERS.email%TYPE,
    pphone      MEMBERS.phone%TYPE,
    pmemberType MEMBERS.memberType%TYPE,
    pstatus     MEMBERS.status%TYPE,
    pdeptID     MEMBERS.deptID%TYPE
) AS
BEGIN
    INSERT INTO MEMBERS (memberID, univID, fullName, email, phone, memberType, status, deptID)
    VALUES (pmemberID, punivID, pfullName, pemail, pphone, pmemberType, pstatus, pdeptID);
END;
/

CREATE OR REPLACE PROCEDURE reservationsInsert (
    preservationID RESERVATIONS.reservationID%TYPE,
    presDate       RESERVATIONS.resDate%TYPE,
    pexpiryDate    RESERVATIONS.expiryDate%TYPE,
    presStatus     RESERVATIONS.resStatus%TYPE,
    pmemberID      RESERVATIONS.memberID%TYPE,
    pbookID        RESERVATIONS.bookID%TYPE
) AS
BEGIN
    INSERT INTO RESERVATIONS (reservationID, resDate, expiryDate, resStatus, memberID, bookID)
    VALUES (preservationID, presDate, pexpiryDate, presStatus, pmemberID, pbookID);
END;
/

CREATE OR REPLACE PROCEDURE loansInsert (
    ploanID     LOANS.loanID%TYPE,
    ploanDate   LOANS.loanDate%TYPE,
    pdueDate    LOANS.dueDate%TYPE,
    preturnDate LOANS.returnDate%TYPE,
    ploanStatus LOANS.loanStatus%TYPE,
    pcopyID     LOANS.copyID%TYPE,
    pmemberID   LOANS.memberID%TYPE,
    pstaffID    LOANS.staffID%TYPE
) AS
BEGIN
    INSERT INTO LOANS (loanID, loanDate, dueDate, returnDate, loanStatus, copyID, memberID, staffID)
    VALUES (ploanID, ploanDate, pdueDate, preturnDate, ploanStatus, pcopyID, pmemberID, pstaffID);
END;
/

CREATE OR REPLACE PROCEDURE finesInsert (
    pfineID     FINES.fineID%TYPE,
    pfineAmount FINES.fineAmount%TYPE,
    pfineReason FINES.fineReason%TYPE,
    pissuedDate FINES.issuedDate%TYPE,
    pfineStatus FINES.fineStatus%TYPE,
    ploanID     FINES.loanID%TYPE
) AS
BEGIN
    INSERT INTO FINES (fineID, fineAmount, fineReason, issuedDate, fineStatus, loanID)
    VALUES (pfineID, pfineAmount, pfineReason, pissuedDate, pfineStatus, ploanID);
END;
/

CREATE OR REPLACE PROCEDURE paymentsInsert (
    ppaymentID     PAYMENTS.paymentID%TYPE,
    pamountPaid    PAYMENTS.amountPaid%TYPE,
    ppaymentDate   PAYMENTS.paymentDate%TYPE,
    ppaymentMethod PAYMENTS.paymentMethod%TYPE,
    preceiptNo     PAYMENTS.receiptNo%TYPE,
    pfineID        PAYMENTS.fineID%TYPE,
    pstaffID       PAYMENTS.staffID%TYPE
) AS
BEGIN
    INSERT INTO PAYMENTS (paymentID, amountPaid, paymentDate, paymentMethod, receiptNo, fineID, staffID)
    VALUES (ppaymentID, pamountPaid, ppaymentDate, ppaymentMethod, preceiptNo, pfineID, pstaffID);
END;
/

CREATE OR REPLACE PROCEDURE collegesInsert (
    pcollegeID    COLLEGES.collegeID%TYPE,
    pcollegeName  COLLEGES.collegeName%TYPE,
    pbuildingCode COLLEGES.buildingCode%TYPE
) AS
BEGIN
    INSERT INTO COLLEGES (collegeID, collegeName, buildingCode)
    VALUES (pcollegeID, pcollegeName, pbuildingCode);
END;
/

CREATE OR REPLACE PROCEDURE coursesInsert (
    pcourseID   COURSES.courseID%TYPE,
    pcourseCode COURSES.courseCode%TYPE,
    pcourseName COURSES.courseName%TYPE,
    pcollegeID  COURSES.collegeID%TYPE,
    pbookID     COURSES.bookID%TYPE
) AS
BEGIN
    INSERT INTO COURSES (courseID, courseCode, courseName, collegeID, bookID)
    VALUES (pcourseID, pcourseCode, pcourseName, pcollegeID, pbookID);
END;
/

-- Trigger
CREATE OR REPLACE TRIGGER trg_updateCopyStatusOnLoan
AFTER INSERT OR UPDATE ON LOANS
FOR EACH ROW
BEGIN
    UPDATE BOOK_COPIES
    SET copyStatus = CASE
        WHEN :NEW.loanStatus = 'RETURNED' THEN 'AVAILABLE'
        ELSE 'LOANED'
    END
    WHERE copyID = :NEW.copyID;
END;
/

-- Sample data
BEGIN
    authorsInsert(101, 'Ramez Elmasri', 'American', 1950, 'Database Systems Co-Author');
    authorsInsert(102, 'Abraham Silberschatz', 'American', 1952, 'Database Concepts Author');
    authorsInsert(103, 'Thomas Connolly', 'British', 1958, 'Relational Design Specialist');
    authorsInsert(104, 'Raghu Ramakrishnan', 'Indian', 1960, 'Database Management Systems');
    authorsInsert(105, 'Hector Garcia-Molina', 'Mexican', 1953, 'Database Implementation');

    categoriesInsert(10, 'Database Systems', '005.74', 'Relational Modeling and Oracle SQL');
    categoriesInsert(20, 'Computer Architecture', '004.22', 'Digital Logic and Processors');
    categoriesInsert(30, 'Artificial Intelligence', '006.3', 'Machine Learning and Neural Nets');
    categoriesInsert(40, 'Computer Networks', '004.6', 'Protocols and Network Security');
    categoriesInsert(50, 'Software Engineering', '005.1', 'Agile and System Design');

    branchesInsert(1, 'Central Library - Main Campus', 'Al Maarefah Road, Jazan', '017-3295000', 'Sun-Thu 07:30-20:00');
    branchesInsert(2, 'Engineering and CS Library', 'Building 14, Engineering Complex', '017-3295120', 'Sun-Thu 08:00-17:00');
    branchesInsert(3, 'Medical Sciences Library', 'Health Campus, Jazan', '017-3295200', 'Sun-Thu 08:00-18:00');
    branchesInsert(4, 'Science College Library', 'Building 08, North Campus', '017-3295310', 'Sun-Thu 08:00-16:00');

    departmentsInsert(1,  'Computer Science',         'College of Engineering and Computer Science', 'ENG-B1');
    departmentsInsert(2,  'Information Systems',      'College of Engineering and Computer Science', 'ENG-B2');
    departmentsInsert(3,  'Computer Engineering',     'College of Engineering and Computer Science', 'ENG-B3');
    departmentsInsert(4,  'Electrical Engineering',   'College of Engineering and Computer Science', 'ENG-B4');
    departmentsInsert(5,  'Mathematics',              'College of Science',                        'SCI-B1');
    departmentsInsert(6,  'Physics',                  'College of Science',                        'SCI-B2');
    departmentsInsert(7,  'Arabic Language',          'College of Arts and Humanities',            'ART-B1');
    departmentsInsert(8,  'English Language',         'College of Arts and Humanities',            'ART-B2');
    departmentsInsert(9,  'Islamic Studies',          'College of Sharia and Law',                 'SHR-B1');
    departmentsInsert(10, 'Medicine and Surgery',     'College of Medicine',                       'MED-B1');
    departmentsInsert(11, 'Pharmacy',                 'College of Pharmacy',                       'PHM-B1');
    departmentsInsert(12, 'Nursing',                  'College of Nursing',                        'NUR-B1');
    departmentsInsert(13, 'Business Administration',  'College of Business Administration',        'BUS-B1');
    departmentsInsert(14, 'Architecture',             'College of Architecture and Design',        'ARC-B1');

    collegesInsert(1, 'College of Engineering and Computer Science', 'ENG-MAIN');
    collegesInsert(2, 'College of Science',                        'SCI-MAIN');
    collegesInsert(3, 'College of Arts and Humanities',            'ART-MAIN');
    collegesInsert(4, 'College of Sharia and Law',                 'SHR-MAIN');
    collegesInsert(5, 'College of Medicine',                       'MED-MAIN');
    collegesInsert(6, 'College of Pharmacy',                       'PHM-MAIN');
    collegesInsert(7, 'College of Nursing',                        'NUR-MAIN');
    collegesInsert(8, 'College of Business Administration',        'BUS-MAIN');
    collegesInsert(9, 'College of Architecture and Design',        'ARC-MAIN');

    booksInsert(1001, '978-0133970777', 'Fundamentals of Database Systems', 'Pearson', 2016, '7th', 101, 10);
    booksInsert(1002, '978-0078022159', 'Database System Concepts', 'McGraw-Hill', 2019, '7th', 102, 10);
    booksInsert(1003, '978-0321523068', 'Database Systems Practical Approach', 'Pearson', 2015, '6th', 103, 10);
    booksInsert(1004, '978-0072465631', 'Database Management Systems', 'McGraw-Hill', 2014, '3rd', 104, 10);
    booksInsert(1005, '978-0131873254', 'Database Systems Complete Book', 'Pearson', 2018, '2nd', 105, 10);

    staffInsert(201, 'EMP-8801', 'Fahad Ahmed Hakami', 'Circulation Officer', 'fhakami@jazanu.edu.sa', DATE '2021-02-15', 1);
    staffInsert(202, 'EMP-8802', 'Nasser Ali Al-Zahrani', 'Cashier', 'nalzahrani@jazanu.edu.sa', DATE '2022-08-10', 1);
    staffInsert(203, 'EMP-8803', 'Khalid Saeed Al-Ghamdi', 'Chief Librarian', 'kghamdi@jazanu.edu.sa', DATE '2019-05-01', 2);
    staffInsert(204, 'EMP-8804', 'Sami Hassan Aseri', 'Cataloger', 'saseri@jazanu.edu.sa', DATE '2023-01-20', 2);

    membersInsert(3001, '202509601', 'Ibrahim Masloum Saleh Al Siwar', '202509601@stu.jazanu.edu.sa', '0550009601', 'STUDENT', 'ACTIVE', 1);
    membersInsert(3002, '202509615', 'Tariq Mohammed Al-Qahtani', '202509615@stu.jazanu.edu.sa', '0550009615', 'STUDENT', 'ACTIVE', 2);
    membersInsert(3003, '202509622', 'Abdullah Ali Al-Harbi', '202509622@stu.jazanu.edu.sa', '0550009622', 'STUDENT', 'ACTIVE', 1);
    membersInsert(3004, 'FAC-4410', 'Dr. Mansour Yahya Al-Malki', 'mmalki@jazanu.edu.sa', '0550004410', 'FACULTY', 'ACTIVE', 1);

    bookCopiesInsert(5001, 'JAZ-LIB-005001', 'LOANED', 'Excellent', DATE '2025-09-01', 1001, 1);
    bookCopiesInsert(5002, 'JAZ-LIB-005002', 'AVAILABLE', 'Good', DATE '2025-09-01', 1001, 2);
    bookCopiesInsert(5003, 'JAZ-LIB-005003', 'AVAILABLE', 'Excellent', DATE '2025-09-10', 1002, 2);
    bookCopiesInsert(5004, 'JAZ-LIB-005004', 'RESERVED', 'Good', DATE '2025-09-15', 1003, 1);
    bookCopiesInsert(5005, 'JAZ-LIB-005005', 'AVAILABLE', 'New', DATE '2025-10-01', 1004, 2);

    reservationsInsert(7001, DATE '2026-11-10', DATE '2026-11-15', 'FULFILLED', 3001, 1001);
    reservationsInsert(7002, DATE '2026-11-18', DATE '2026-11-23', 'PENDING', 3002, 1003);
    reservationsInsert(7003, DATE '2026-11-20', DATE '2026-11-25', 'CANCELLED', 3003, 1002);

    loansInsert(8001, DATE '2026-11-12', DATE '2026-11-26', DATE '2026-12-01', 'RETURNED', 5001, 3001, 201);
    loansInsert(8002, DATE '2026-11-20', DATE '2026-12-04', NULL, 'ACTIVE', 5002, 3002, 201);
    loansInsert(8003, DATE '2026-11-05', DATE '2026-11-19', NULL, 'OVERDUE', 5003, 3003, 203);

    finesInsert(9001, 25.00, 'Late Return - 5 Days (5 SAR/day)', DATE '2026-12-01', 'PAID', 8001);
    finesInsert(9002, 70.00, 'Overdue 14 Days', DATE '2026-12-03', 'UNPAID', 8003);

    paymentsInsert(9501, 25.00, DATE '2026-12-02', 'MADA', 'REC-2026-009501', 9001, 202);

    -- 4. College of Sharia and Law (collegeID = 4)
    coursesInsert(101, 'ISLM-101', 'Islamic Culture 1', 4, 1001);
    coursesInsert(301, 'ISLM-102', 'Islamic Culture 2', 4, 1001);

    -- 3. College of Arts and Humanities (collegeID = 3)
    coursesInsert(102, 'ENG-101',  'English Language 1', 3, 1001);
    coursesInsert(105, 'ARAB-102', 'Arabic Editing', 3, 1001);
    coursesInsert(201, 'ENG-102',  'English Language 2', 3, 1001);

    -- 2. College of Science (collegeID = 2)
    coursesInsert(103, 'MATH-105', 'Differential Calculus', 2, 1001);
    coursesInsert(202, 'MATH-106', 'Matrix Algebra', 2, 1001);
    coursesInsert(203, 'MATH-107', 'Discrete Mathematics', 2, 1001);
    coursesInsert(302, 'PHYS-204', 'Fundamentals of Physics 1', 2, 1002);
    coursesInsert(304, 'MATH-246', 'Graph Theory and its Applications', 2, 1001);
    coursesInsert(305, 'MATH-234', 'Calculus 2', 2, 1001);
    coursesInsert(401, 'PHYS-205', 'Fundamentals of Physics 2', 2, 1002);
    coursesInsert(403, 'MATH-326', 'Linear Algebra', 2, 1001);
    coursesInsert(502, 'MATH-262', 'Statistics and Probability', 2, 1001);

    -- 8. College of Business Administration (collegeID = 8)
    coursesInsert(1002, 'NET-573', 'Entrepreneurship', 8, 1005);

    -- 1. College of Engineering and Computer Science (collegeID = 1)
    coursesInsert(104,  'COMP-111', 'Introduction to Computing', 1, 1001);
    coursesInsert(204,  'CS-112',   'Programming 1', 1, 1001);
    coursesInsert(303,  'CS-213',   'Programming 2', 1, 1001);
    coursesInsert(402,  'NET-212',  'Operating Systems Architecture', 1, 1003);
    coursesInsert(404,  'NET-211',  'Computer Organization and Architecture', 1, 1003);
    coursesInsert(405,  'NET-233',  'Logic Design', 1, 1003);
    coursesInsert(501,  'IS-211',   'Database Concepts and Design', 1, 1001);
    coursesInsert(503,  'NET-313',  'Computer Networks', 1, 1003);
    coursesInsert(504,  'NET-322',  'Data Structures and Network Algorithms', 1, 1003);
    coursesInsert(505,  'NET-331',  'Signals and Systems', 1, 1003);
    coursesInsert(506,  'NET-334',  'Electric Circuits 1', 1, 1004);
    coursesInsert(601,  'NET-321',  'Microprocessors and Assembly Language', 1, 1003);
    coursesInsert(602,  'NET-323',  'Advanced Programming', 1, 1001);
    coursesInsert(603,  'NET-341',  'Data Communications 1', 1, 1003);
    coursesInsert(604,  'NET-353',  'Network Architecture and Design', 1, 1003);
    coursesInsert(605,  'NET-335',  'Electric Circuits 2', 1, 1004);
    coursesInsert(701,  'NET-432',  'Introduction to Communication Systems', 1, 1003);
    coursesInsert(702,  'NET-452',  'Network Operating Systems', 1, 1003);
    coursesInsert(703,  'NET-442',  'Data Communications 2', 1, 1003);
    coursesInsert(704,  'NET-454',  'Mobile Network Technologies', 1, 1003);
    coursesInsert(705,  'NET-451',  'Advanced Network Infrastructure Technologies', 1, 1003);
    coursesInsert(706,  'NET-461',  'Cryptography', 1, 1005);
    coursesInsert(801,  'IS-322',   'Software Engineering', 1, 1005);
    coursesInsert(802,  'NET-443',  'Network Protocols', 1, 1003);
    coursesInsert(803,  'NET-455',  'Internet of Things (IoT)', 1, 1003);
    coursesInsert(804,  'NET-444',  'Distributed Systems', 1, 1005);
    coursesInsert(805,  'NET-401',  'Elective Course 1', 1, 1003);
    coursesInsert(806,  'NET-476',  'Data Analysis', 1, 1002);
    coursesInsert(901,  'NET-524',  'Cooperative Training', 1, 1003);
    coursesInsert(902,  'NET-562',  'Network Security', 1, 1005);
    coursesInsert(903,  'NET-571',  'Network Programming', 1, 1003);
    coursesInsert(904,  'NET-574',  'Graduation Project (Stage 1)', 1, 1005);
    coursesInsert(905,  'NET-402',  'Elective Course 2', 1, 1003);
    coursesInsert(1001, 'NET-572',  'Computer Ethics', 1, 1005);
    coursesInsert(1003, 'NET-503',  'Elective Course 3', 1, 1003);
    coursesInsert(1004, 'NET-575',  'Graduation Project (Stage 2)', 1, 1005);

    -- Health and Architecture Colleges (5, 6, 7, 9)
    coursesInsert(1101, 'MED-201',  'Human Anatomy', 5, 1004);
    coursesInsert(1102, 'PHM-205',  'Pharmacology I', 6, 1005);
    coursesInsert(1103, 'NUR-102',  'Fundamentals of Nursing', 7, 1001);
    coursesInsert(1104, 'ARC-110',  'Architectural Design I', 9, 1003);

    COMMIT;
END;
/

-- Views (5 Views)
CREATE OR REPLACE VIEW booksCatalogView AS
SELECT b.bookID, b.isbn, b.title, b.publisher, b.pubYear,
       a.fullName AS authorName, c.categoryName, c.deweyCode
FROM BOOKS b
JOIN AUTHORS a ON a.authorID = b.authorID
JOIN CATEGORIES c ON c.categoryID = b.categoryID;

CREATE OR REPLACE VIEW bookCopiesBranchView AS
SELECT bc.copyID, bc.barcode, bc.copyStatus, b.title,
       br.branchName, br.campusLocation
FROM BOOK_COPIES bc
JOIN BOOKS b ON b.bookID = bc.bookID
JOIN BRANCHES br ON br.branchID = bc.branchID;

CREATE OR REPLACE VIEW memberLoansView AS
SELECT l.loanID, m.univID, m.fullName AS studentName,
       d.deptName, b.title, bc.barcode, l.loanDate, l.dueDate, l.loanStatus
FROM LOANS l
JOIN MEMBERS m ON m.memberID = l.memberID
JOIN DEPARTMENTS d ON d.deptID = m.deptID
JOIN BOOK_COPIES bc ON bc.copyID = l.copyID
JOIN BOOKS b ON b.bookID = bc.bookID;

CREATE OR REPLACE VIEW finesPaymentsAuditView AS
SELECT f.fineID, m.univID, m.fullName, f.fineAmount, f.fineStatus,
       p.receiptNo, p.amountPaid, p.paymentMethod
FROM FINES f
JOIN LOANS l ON l.loanID = f.loanID
JOIN MEMBERS m ON m.memberID = l.memberID
LEFT JOIN PAYMENTS p ON p.fineID = f.fineID;

CREATE OR REPLACE VIEW collegeCoursesBooksView AS
SELECT col.collegeName AS College,
       col.buildingCode AS Building,
       c.courseCode  AS Course_Code,
       c.courseName  AS Course_Name,
       b.title       AS Textbook
FROM COURSES c
INNER JOIN COLLEGES col ON c.collegeID = col.collegeID
LEFT JOIN BOOKS b ON c.bookID = b.bookID
ORDER BY col.collegeName, c.courseCode;

-- Cursor-based report of active members
CREATE OR REPLACE PROCEDURE displayActiveMembers AS
    CURSOR members_cursor IS
        SELECT memberID, univID, fullName, email, memberType, status, deptID
        FROM MEMBERS
        WHERE status = 'ACTIVE';
BEGIN
    FOR mem_rec IN members_cursor LOOP
        DBMS_OUTPUT.PUT_LINE(
            'Member ID: ' || mem_rec.memberID ||
            ', Univ ID: ' || mem_rec.univID ||
            ', Name: ' || mem_rec.fullName ||
            ', Type: ' || mem_rec.memberType ||
            ', Status: ' || mem_rec.status
        );
    END LOOP;
END;
/

-- Function that returns the details of a branch
CREATE OR REPLACE FUNCTION getBranchDetails (
    pBranchID IN BRANCHES.branchID%TYPE
) RETURN VARCHAR2 IS
    vBranchDetails VARCHAR2(255);
BEGIN
    SELECT 'Branch ID: ' || branchID || ', Name: ' || branchName ||
           ', Location: ' || campusLocation || ', Phone: ' || phone
    INTO vBranchDetails
    FROM BRANCHES
    WHERE branchID = pBranchID;

    RETURN vBranchDetails;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN NULL;
END;
/

-- Verification Queries
SELECT * FROM COLLEGES;
SELECT * FROM collegeCoursesBooksView;
SELECT * FROM bookCopiesBranchView;
SELECT * FROM booksCatalogView;
SELECT * FROM memberLoansView;
SELECT * FROM finesPaymentsAuditView;

SELECT * FROM collegeCoursesBooksView
WHERE COLLEGE = 'College of Engineering and Computer Science';

SELECT * FROM collegeCoursesBooksView
WHERE COLLEGE = 'College of Science';

SELECT * FROM collegeCoursesBooksView
WHERE COLLEGE = 'College of Arts and Humanities';

SELECT * FROM collegeCoursesBooksView
WHERE COLLEGE = 'College of Business Administration';

SELECT * FROM collegeCoursesBooksView
WHERE COLLEGE = 'College of Architecture and Planning';

SELECT * FROM bookCopiesBranchView WHERE copyStatus = 'AVAILABLE';
SELECT * FROM bookCopiesBranchView WHERE copyStatus <> 'AVAILABLE';

SELECT * FROM memberLoansView
WHERE loanStatus IN ('ACTIVE', 'OVERDUE');

SELECT * FROM finesPaymentsAuditView
WHERE fineStatus = 'UNPAID';

SELECT * FROM finesPaymentsAuditView;

SELECT 
    b.bookID AS Book_ID,
    b.title  AS Textbook_Title,
    COUNT(c.courseID) AS Total_Courses
FROM BOOKS b
LEFT JOIN COURSES c ON b.bookID = c.bookID
GROUP BY b.bookID, b.title
ORDER BY COUNT(c.courseID) DESC;

SELECT 
    fineStatus      AS Fine_Status,
    COUNT(*)        AS Total_Fines,
    SUM(fineAmount) AS Total_Amount_SAR
FROM FINES
GROUP BY fineStatus
ORDER BY fineStatus;

SELECT 
    d.deptID          AS Dept_ID,
    d.deptName        AS Department_Name,
    COUNT(m.memberID) AS Total_Members
FROM DEPARTMENTS d
LEFT JOIN MEMBERS m ON d.deptID = m.deptID
GROUP BY d.deptID, d.deptName
ORDER BY COUNT(m.memberID) DESC, d.deptID;

SELECT getBranchDetails(1) AS Branch_1_Details,
       getBranchDetails(2) AS Branch_2_Details
FROM dual;

SET SERVEROUTPUT ON;
BEGIN
    displayActiveMembers;
END;
/
