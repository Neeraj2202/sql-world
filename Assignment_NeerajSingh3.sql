DROP TABLE IF EXISTS Employees;
DROP TABLE IF EXISTS Departments; 
DROP TABLE IF EXISTS Companies;

CREATE TABLE IF NOT EXISTS Companies (
    company_id INT PRIMARY KEY,
    company_name VARCHAR(100) NOT NULL,
    location VARCHAR(100)
);

-- SQL Assignment: Advanced Query Techniques
-- File: Assignment_YourName.sql

-- ===============================================
-- TABLE CREATION AND SAMPLE DATA INSERTION
-- ===============================================

-- Option 1: Drop existing tables and recreate (USE WITH CAUTION!)
-- Uncomment the following lines if you want to start fresh
/*
DROP TABLE IF EXISTS Employees;
DROP TABLE IF EXISTS Departments; 
DROP TABLE IF EXISTS Companies;
*/

-- Option 2: Create tables only if they don't exist
CREATE TABLE IF NOT EXISTS Companies (
    company_id INT PRIMARY KEY,
    company_name VARCHAR(100) NOT NULL,
    location VARCHAR(100)
);

CREATE TABLE IF NOT EXISTS Departments (
    department_id INT PRIMARY KEY,
    department_name VARCHAR(100) NOT NULL,
    company_id INT,
    FOREIGN KEY (company_id) REFERENCES Companies(company_id)
);

CREATE TABLE IF NOT EXISTS Employees (
    employee_id INT PRIMARY KEY,
    employee_name VARCHAR(100) NOT NULL,
    department_id INT,
    salary DECIMAL(10,2),
    hire_date DATE,
    FOREIGN KEY (department_id) REFERENCES Departments(department_id)
);

-- Insert sample data into Companies (with duplicate handling)
INSERT IGNORE INTO Companies (company_id, company_name, location) VALUES
(1, 'TechCorp Solutions', 'New York'),
(2, 'Global Innovations', 'California'),
(3, 'Future Systems', 'Texas');

-- Insert sample data into Departments (with duplicate handling)
INSERT IGNORE INTO Departments (department_id, department_name, company_id) VALUES
(1, 'Human Resources', 1),
(2, 'Engineering', 1),
(3, 'Sales', 1),
(4, 'Marketing', 2),
(5, 'Finance', 2),
(6, 'IT Support', 3),
(7, 'Research & Development', 3);

-- Insert sample data into Employees (with duplicate handling)
INSERT IGNORE INTO Employees (employee_id, employee_name, department_id, salary, hire_date) VALUES
(1, 'John Smith', 1, 55000.00, '2022-01-15'),
(2, 'Sarah Johnson', 2, 85000.00, '2021-03-20'),
(3, 'Mike Davis', 2, 92000.00, '2020-07-10'),
(4, 'Emily Brown', 3, 48000.00, '2023-02-05'),
(5, 'David Wilson', 3, 52000.00, '2022-09-12'),
(6, 'Lisa Garcia', 4, 67000.00, '2021-11-08'),
(7, 'James Miller', 4, 71000.00, '2020-12-03'),
(8, 'Anna Taylor', 5, 78000.00, '2021-05-17'),
(9, 'Robert Anderson', 5, 82000.00, '2019-08-25'),
(10, 'Jennifer Lee', 6, 59000.00, '2022-04-14'),
(11, 'William Clark', 6, 61000.00, '2021-10-30'),
(12, 'Maria Rodriguez', 7, 95000.00, '2020-01-22'),
(13, 'Thomas White', 7, 88000.00, '2021-06-18'),
(14, 'Jessica Martinez', 2, 89000.00, '2022-08-07'),
(15, 'Christopher Hall', 1, 53000.00, '2023-01-11');

-- ===============================================
-- TASK 1: SUBQUERY FOR ABOVE AVERAGE SALARIES
-- ===============================================

-- Find all employees whose salaries are above the average salary
SELECT 
    employee_id,
    employee_name,
    salary,
    (SELECT AVG(salary) FROM Employees) as average_salary,
    (salary - (SELECT AVG(salary) FROM Employees)) as salary_difference
FROM Employees 
WHERE salary > (SELECT AVG(salary) FROM Employees)
ORDER BY salary DESC;

-- Alternative version with department info
SELECT 
    e.employee_id,
    e.employee_name,
    d.department_name,
    e.salary,
    ROUND((SELECT AVG(salary) FROM Employees), 2) as average_salary
FROM Employees e
JOIN Departments d ON e.department_id = d.department_id
WHERE e.salary > (SELECT AVG(salary) FROM Employees)
ORDER BY e.salary DESC;

-- ===============================================
-- TASK 3: NESTED JOIN FOR EMPLOYEE, DEPARTMENT, AND COMPANY
-- ===============================================

-- Retrieve employee names, their department, and company using nested JOINs
SELECT 
    e.employee_name,
    e.salary,
    d.department_name,
    c.company_name,
    c.location as company_location
FROM Employees e
JOIN Departments d ON e.department_id = d.department_id
JOIN Companies c ON d.company_id = c.company_id
ORDER BY c.company_name, d.department_name, e.employee_name;

-- Alternative with additional employee details
SELECT 
    e.employee_id,
    e.employee_name,
    e.hire_date,
    e.salary,
    d.department_name,
    c.company_name,
    c.location as company_location
FROM Employees e
INNER JOIN Departments d ON e.department_id = d.department_id
INNER JOIN Companies c ON d.company_id = c.company_id
WHERE e.salary > 50000
ORDER BY e.salary DESC;

-- ===============================================
-- TASK 4: CTE TO FIND SECOND-HIGHEST SALARY
-- ===============================================

-- Use CTE to identify the employee with the second-highest salary
WITH SalaryRanking AS (
    SELECT 
        employee_id,
        employee_name,
        salary,
        ROW_NUMBER() OVER (ORDER BY salary DESC) as salary_rank
    FROM Employees
)
SELECT 
    employee_id,
    employee_name,
    salary,
    salary_rank
FROM SalaryRanking 
WHERE salary_rank = 2;

-- Alternative CTE approach using DENSE_RANK for handling ties
WITH UniqueSalaries AS (
    SELECT 
        employee_id,
        employee_name,
        salary,
        DENSE_RANK() OVER (ORDER BY salary DESC) as salary_rank
    FROM Employees
)
SELECT 
    employee_id,
    employee_name,
    salary,
    salary_rank
FROM UniqueSalaries 
WHERE salary_rank = 2;

-- CTE with additional context (department and company info)
WITH EmployeeRanking AS (
    SELECT 
        e.employee_id,
        e.employee_name,
        e.salary,
        d.department_name,
        c.company_name,
        ROW_NUMBER() OVER (ORDER BY e.salary DESC) as overall_rank
    FROM Employees e
    JOIN Departments d ON e.department_id = d.department_id
    JOIN Companies c ON d.company_id = c.company_id
)
SELECT 
    employee_id,
    employee_name,
    salary,
    department_name,
    company_name,
    overall_rank
FROM EmployeeRanking 
WHERE overall_rank = 2;

-- ===============================================
-- TASK 5: RANK EMPLOYEES BY SALARY WITHIN DEPARTMENTS
-- ===============================================

-- Use window functions to rank employees by salary within each department
SELECT 
    e.employee_name,
    d.department_name,
    c.company_name,
    e.salary,
    RANK() OVER (PARTITION BY e.department_id ORDER BY e.salary DESC) as dept_rank,
    DENSE_RANK() OVER (PARTITION BY e.department_id ORDER BY e.salary DESC) as dept_dense_rank,
    ROW_NUMBER() OVER (PARTITION BY e.department_id ORDER BY e.salary DESC) as dept_row_number
FROM Employees e
JOIN Departments d ON e.department_id = d.department_id
JOIN Companies c ON d.company_id = c.company_id
ORDER BY d.department_name, e.salary DESC;

-- Show only top 2 earners per department
SELECT 
    employee_name,
    department_name,
    salary,
    dept_rank
FROM (
    SELECT 
        e.employee_name,
        d.department_name,
        e.salary,
        RANK() OVER (PARTITION BY e.department_id ORDER BY e.salary DESC) as dept_rank
    FROM Employees e
    JOIN Departments d ON e.department_id = d.department_id
) ranked_employees
WHERE dept_rank <= 2
ORDER BY department_name, dept_rank;

-- ===============================================
-- TASK 6: CATEGORISE EMPLOYEES BY SALARY RANGES
-- ===============================================

-- Use CASE statement to categorize employees as 'Low', 'Medium', or 'High' earners
SELECT 
    e.employee_name,
    d.department_name,
    c.company_name,
    e.salary,
    CASE 
        WHEN e.salary >= 80000 THEN 'High'
        WHEN e.salary >= 60000 THEN 'Medium'
        ELSE 'Low'
    END as salary_category,
    CASE 
        WHEN e.salary >= 80000 THEN 'Executive Level'
        WHEN e.salary >= 60000 THEN 'Senior Level'
        ELSE 'Entry Level'
    END as experience_level
FROM Employees e
JOIN Departments d ON e.department_id = d.department_id
JOIN Companies c ON d.company_id = c.company_id
ORDER BY e.salary DESC;

-- Summary by salary categories
SELECT 
    CASE 
        WHEN salary >= 80000 THEN 'High'
        WHEN salary >= 60000 THEN 'Medium'
        ELSE 'Low'
    END as salary_category,
    COUNT(*) as employee_count,
    AVG(salary) as average_salary,
    MIN(salary) as min_salary,
    MAX(salary) as max_salary
FROM Employees
GROUP BY 
    CASE 
        WHEN salary >= 80000 THEN 'High'
        WHEN salary >= 60000 THEN 'Medium'
        ELSE 'Low'
    END
ORDER BY average_salary DESC;

-- ===============================================
-- BONUS QUERIES: ADDITIONAL INSIGHTS
-- ===============================================

-- Department-wise salary statistics
SELECT 
    d.department_name,
    c.company_name,
    COUNT(e.employee_id) as employee_count,
    AVG(e.salary) as avg_salary,
    MIN(e.salary) as min_salary,
    MAX(e.salary) as max_salary,
    SUM(e.salary) as total_salary_cost
FROM Departments d
LEFT JOIN Employees e ON d.department_id = e.department_id
LEFT JOIN Companies c ON d.company_id = c.company_id
GROUP BY d.department_id, d.department_name, c.company_name
ORDER BY avg_salary DESC;

-- Company-wise employee distribution and salary overview
SELECT 
    c.company_name,
    c.location,
    COUNT(e.employee_id) as total_employees,
    AVG(e.salary) as company_avg_salary,
    SUM(e.salary) as total_payroll
FROM Companies c
LEFT JOIN Departments d ON c.company_id = d.company_id
LEFT JOIN Employees e ON d.department_id = e.department_id
GROUP BY c.company_id, c.company_name, c.location
ORDER BY total_employees DESC;

-- ===============================================
-- VERIFICATION QUERIES
-- ===============================================

-- Verify table contents
SELECT 'Companies' as table_name, COUNT(*) as record_count FROM Companies
UNION ALL
SELECT 'Departments' as table_name, COUNT(*) as record_count FROM Departments
UNION ALL
SELECT 'Employees' as table_name, COUNT(*) as record_count FROM Employees;

-- Quick data validation
SELECT 
    'Average Salary' as metric,
    ROUND(AVG(salary), 2) as value
FROM Employees
UNION ALL
SELECT 
    'Highest Salary' as metric,
    MAX(salary) as value
FROM Employees
UNION ALL
SELECT 
    'Lowest Salary' as metric,
    MIN(salary) as value
FROM Employees;