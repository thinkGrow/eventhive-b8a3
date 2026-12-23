-- =====================================================================
-- Online Course Enrollment Database
-- PostgreSQL – Module 15 Practice Tasks
-- =====================================================================

-- Clean start (safe to re-run)
DROP TABLE IF EXISTS enrollments;
DROP TABLE IF EXISTS courses;
DROP TABLE IF EXISTS students;

-- =====================================================================
-- TABLE CREATION
-- =====================================================================

CREATE TABLE students (
    student_id      INT PRIMARY KEY,
    first_name      VARCHAR(50)  NOT NULL,
    last_name       VARCHAR(50)  NOT NULL,
    email           VARCHAR(100) NOT NULL UNIQUE,
    phone           VARCHAR(20),               -- NULL allowed
    country         VARCHAR(50)  NOT NULL,
    enrollment_date DATE         NOT NULL
);

CREATE TABLE courses (
    course_id      INT PRIMARY KEY,
    course_title   VARCHAR(150)   NOT NULL,
    category       VARCHAR(50)    NOT NULL,
    price          DECIMAL(10, 2) NOT NULL CHECK (price >= 0),
    instructor     VARCHAR(100)   NOT NULL,
    published_year INT            NOT NULL
);

CREATE TABLE enrollments (
    enrollment_id       INT PRIMARY KEY,
    student_id          INT            NOT NULL REFERENCES students (student_id),
    course_id           INT            NOT NULL REFERENCES courses (course_id),
    enrollment_date     DATE           NOT NULL,
    progress_percentage INT CHECK (progress_percentage BETWEEN 0 AND 100), -- NULL allowed
    paid_amount         DECIMAL(10, 2) NOT NULL CHECK (paid_amount >= 0)
);

-- =====================================================================
-- DATA INSERTION
-- =====================================================================

INSERT INTO students (student_id, first_name, last_name, email, phone, country, enrollment_date) VALUES
(1,  'Rahim',  'Uddin',    'rahim@email.com',  '01711111111', 'Bangladesh', '2023-01-10'),
(2,  'Karim',  'Ahmed',    'karim@email.com',  NULL,          'Bangladesh', '2023-01-15'),
(3,  'Sara',   'Khan',     'sara@email.com',   '01822222222', 'Pakistan',   '2023-02-01'),
(4,  'John',   'Smith',    'john@email.com',   NULL,          'USA',        '2023-02-10'),
(5,  'Emma',   'Brown',    'emma@email.com',   '01933333333', 'UK',         '2023-02-20'),
(6,  'Ayaan',  'Ali',      'ayaan@email.com',  NULL,          'India',      '2023-03-05'),
(7,  'Lina',   'Rahman',   'lina@email.com',   '01644444444', 'Bangladesh', '2023-03-12'),
(8,  'Mark',   'Taylor',   'mark@email.com',   NULL,          'Australia',  '2023-03-25'),
(9,  'Sophia', 'Lee',      'sophia@email.com', '01555555555', 'USA',        '2023-04-01'),
(10, 'Daniel', 'Martinez', 'daniel@email.com', NULL,          'Spain',      '2023-04-10');

INSERT INTO courses (course_id, course_title, category, price, instructor, published_year) VALUES
(1, 'Complete SQL Bootcamp',        'Database',     49.99, 'John Carter',   2021),
(2, 'Advanced JavaScript',          'Programming',  59.99, 'Sarah Miller',  2020),
(3, 'Python for Data Science',      'Data Science', 69.99, 'David Kim',     2022),
(4, 'Web Development with React',   'Programming',  54.99, 'Emily Stone',   2021),
(5, 'Machine Learning Basics',      'AI',           79.99, 'Andrew Ng',     2019),
(6, 'Cloud Computing Fundamentals', 'Cloud',        64.99, 'James Allen',   2020),
(7, 'UI/UX Design Essentials',      'Design',       39.99, 'Laura Scott',   2022),
(8, 'DevOps for Beginners',         'DevOps',       74.99, 'Michael Brown', 2023);

INSERT INTO enrollments (enrollment_id, student_id, course_id, enrollment_date, progress_percentage, paid_amount) VALUES
(1,  1,  1, '2023-05-01', 80,   49.99),
(2,  2,  2, '2023-05-03', NULL, 59.99),
(3,  3,  3, '2023-05-05', 60,   69.99),
(4,  4,  1, '2023-05-07', 100,  49.99),
(5,  5,  4, '2023-05-10', 40,   54.99),
(6,  6,  5, '2023-05-12', NULL, 79.99),
(7,  7,  2, '2023-06-01', 90,   59.99),
(8,  8,  6, '2023-06-02', 30,   64.99),
(9,  9,  3, '2023-06-03', 70,   69.99),
(10, 10, 7, '2023-06-04', NULL, 39.99),
(11, 1,  8, '2023-06-05', 20,   74.99),
(12, 2,  1, '2023-06-06', 50,   49.99),
(13, 3,  6, '2023-06-07', NULL, 64.99),
(14, 4,  4, '2023-06-08', 85,   54.99),
(15, 5,  5, '2023-06-09', 60,   79.99);

-- =====================================================================
-- PRACTICE QUESTIONS
-- Note: the queries run in order, so Q4 (price update) and Q5 (delete)
-- change the data that the later queries see.
-- =====================================================================

-- Q1. All students and their phone numbers; NULL -> 'Not Provided'
SELECT
    student_id,
    first_name || ' ' || last_name   AS full_name,
    COALESCE(phone, 'Not Provided')  AS phone
FROM students
ORDER BY student_id;


-- Q2. Courses ordered by price (highest first), top 5
SELECT course_id, course_title, price
FROM courses
ORDER BY price DESC
LIMIT 5;


-- Q3. Page 2 of courses, 3 per page  ->  OFFSET = (page - 1) * page_size = 3
SELECT course_id, course_title, price
FROM courses
ORDER BY course_id
LIMIT 3 OFFSET 3;


-- Q4. Increase price of all 'Programming' courses by 10%
UPDATE courses
SET price = price * 1.10
WHERE category = 'Programming'
RETURNING course_id, course_title, price;


-- Q5. Delete enrollments where progress_percentage is NULL
--     (must use IS NULL; "= NULL" never matches anything)
DELETE FROM enrollments
WHERE progress_percentage IS NULL
RETURNING *;


-- Q6. Total paid amount per course category
SELECT
    c.category,
    SUM(e.paid_amount) AS total_paid
FROM enrollments e
JOIN courses c ON c.course_id = e.course_id
GROUP BY c.category
ORDER BY total_paid DESC;


-- Q7. Categories whose average course price is greater than 60
SELECT
    category,
    ROUND(AVG(price), 2) AS avg_price
FROM courses
GROUP BY category
HAVING AVG(price) > 60
ORDER BY avg_price DESC;


-- Q8. Number of students enrolled in each course
--     (LEFT JOIN so courses with zero enrollments show 0)
SELECT
    c.course_id,
    c.course_title,
    COUNT(DISTINCT e.student_id) AS total_students
FROM courses c
LEFT JOIN enrollments e ON e.course_id = c.course_id
GROUP BY c.course_id, c.course_title
ORDER BY c.course_id;


-- Q9. What happens when inserting an enrollment with a student_id
--     that does not exist in students?
--
--     enrollments.student_id is a FOREIGN KEY referencing
--     students(student_id). PostgreSQL checks that the referenced row
--     exists; because it does not, the INSERT is rejected and nothing
--     is written. The error looks like:
--
--       ERROR:  insert or update on table "enrollments" violates foreign
--               key constraint "enrollments_student_id_fkey"
--       DETAIL: Key (student_id)=(99) is not present in table "students".
--
--     This is referential integrity: an enrollment can never point at a
--     student who doesn't exist (no "orphan" rows).
--
--     Example (uncomment to see the error):
-- INSERT INTO enrollments (enrollment_id, student_id, course_id, enrollment_date, progress_percentage, paid_amount)
-- VALUES (16, 99, 1, '2023-07-01', 10, 49.99);


-- Q10. Student full name, course title, paid amount (INNER JOIN)
SELECT
    s.first_name || ' ' || s.last_name AS full_name,
    c.course_title,
    e.paid_amount
FROM enrollments e
INNER JOIN students s ON s.student_id = e.student_id
INNER JOIN courses  c ON c.course_id  = e.course_id
ORDER BY e.enrollment_id;


-- Q11. All students and their courses, including students with no
--      enrollments (LEFT JOIN)
SELECT
    s.student_id,
    s.first_name || ' ' || s.last_name AS full_name,
    c.course_title
FROM students s
LEFT JOIN enrollments e ON e.student_id = s.student_id
LEFT JOIN courses     c ON c.course_id  = e.course_id
ORDER BY s.student_id, c.course_title;


-- Q12. All courses and their students, including courses with no
--      enrollments (RIGHT JOIN)
SELECT
    c.course_id,
    c.course_title,
    s.first_name || ' ' || s.last_name AS full_name
FROM students s
RIGHT JOIN enrollments e ON e.student_id = s.student_id
RIGHT JOIN courses     c ON c.course_id  = e.course_id
ORDER BY c.course_id, full_name;


-- Q13. All students and all courses, even without a matching
--      enrollment (FULL JOIN)
SELECT
    s.student_id,
    s.first_name || ' ' || s.last_name AS full_name,
    c.course_id,
    c.course_title
FROM students s
FULL JOIN enrollments e ON e.student_id = s.student_id
FULL JOIN courses     c ON c.course_id  = e.course_id
ORDER BY s.student_id NULLS LAST, c.course_id;


-- Q14. Number of enrollments per year
SELECT
    EXTRACT(YEAR FROM enrollment_date) AS enrollment_year,
    COUNT(*)                           AS total_enrollments
FROM enrollments
GROUP BY enrollment_year
ORDER BY enrollment_year;


-- Q15. Average progress per course, ignoring NULLs
--      (AVG skips NULLs on its own; the WHERE makes it explicit)
SELECT
    c.course_id,
    c.course_title,
    ROUND(AVG(e.progress_percentage), 2) AS avg_progress
FROM enrollments e
JOIN courses c ON c.course_id = e.course_id
WHERE e.progress_percentage IS NOT NULL
GROUP BY c.course_id, c.course_title
ORDER BY c.course_id;
