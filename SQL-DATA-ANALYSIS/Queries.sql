
--- Find the total number of employees in each department

SELECT dept_id, COUNT(*) AS active_count
FROM pay_employees
GROUP BY dept_id;

--Calculate the average, minimum, and maximum annual_ctc for each band_code.

SELECT band_code, 
       ROUND(AVG(annual_ctc), 2) AS avg_ctc, 
       MIN(annual_ctc) AS min_ctc, 
       MAX(annual_ctc) AS max_ctc
FROM pay_employees
GROUP BY band_code;

---  List cities that have more than 10 active employees.
SELECT work_city, COUNT(*) AS emp_count
FROM pay_employees
GROUP BY work_city
HAVING COUNT(*) > 10;


-- Find all former employees (left_on IS NOT NULL)

SELECT emp_id, full_name, joined_on, left_on
FROM pay_employees
WHERE left_on IS NOT NULL;


---Audit for missing critical employee data (Data Quality Check)

SELECT emp_id, full_name, dept_id, band_code, work_city, annual_ctc
FROM pay_employees
WHERE full_name IS NULL
   OR dept_id IS NULL
   OR band_code IS NULL
   OR work_city IS NULL
   OR joined_on IS NULL

-- Replace NULL values in left_on and work_city with readable default labels
SELECT 
    emp_id,
    full_name,
    COALESCE(work_city, 'Remote / Unassigned') AS work_city,
    COALESCE(CAST(left_on AS VARCHAR), 'Currently Active') AS employment_status
FROM pay_employees;

--Count NULL vs. non-NULL records across key columns in pay_employees

SELECT 
    COUNT(*) AS total_rows,
    COUNT(left_on) AS former_employees_count,
    SUM(CASE WHEN left_on IS NULL THEN 1 ELSE 0 END) AS active_employees_count,
    SUM(CASE WHEN annual_ctc IS NULL THEN 1 ELSE 0 END) AS missing_salary_count,
    SUM(CASE WHEN dept_id IS NULL THEN 1 ELSE 0 END) AS unassigned_dept_count
FROM pay_employees;


---Find bonus records missing a performance rating or bonus_amount

SELECT bonus_id, emp_id, fiscal_year, rating, bonus_amount
FROM pay_bonuses
WHERE rating IS NULL 
   OR bonus_amount IS NULL;


---Safely calculate total payout per fiscal year treating NULL bonuses as 0

SELECT 
    fiscal_year,
    COUNT(bonus_id) AS total_records,
    COUNT(bonus_amount) AS paid_bonus_records,
    SUM(COALESCE(bonus_amount, 0)) AS total_payout
FROM pay_bonuses
GROUP BY fiscal_year;


--- Find all active employees who have NEVER received a bonus

SELECT 
    e.emp_id,
    e.full_name,
    e.dept_id,
    e.band_code,
    e.joined_on
FROM pay_employees e
LEFT JOIN pay_bonuses b ON e.emp_id = b.emp_id
WHERE e.left_on IS NULL
  AND b.bonus_id IS NULL;

--Find active employees who did NOT receive a bonus specifically in fiscal year 2025

SELECT 
    e.emp_id,
    e.full_name,
    e.dept_id,
    e.annual_ctc
FROM pay_employees e
LEFT JOIN pay_bonuses b 
    ON e.emp_id = b.emp_id 
    AND b.fiscal_year = 2025
WHERE e.left_on IS NULL
  AND b.bonus_id IS NULL;

--- Find orphaned bonus records (bonuses tied to an emp_id that does not exist in pay_employees)

SELECT 
    b.bonus_id,
    b.emp_id,
    b.fiscal_year,
    b.bonus_amount
FROM pay_bonuses b
LEFT JOIN pay_employees e ON b.emp_id = e.emp_id
WHERE e.emp_id IS NULL;

--- Display all employees with 0 for NULL bonuses and 'No Rating' for NULL ratings

SELECT 
    e.emp_id,
    e.full_name,
    COALESCE(CAST(b.fiscal_year AS VARCHAR), 'N/A') AS fiscal_year,
    COALESCE(CAST(b.rating AS VARCHAR), 'No Rating') AS rating,
    COALESCE(b.bonus_amount, 0) AS bonus_amount
FROM pay_employees e
LEFT JOIN pay_bonuses b ON e.emp_id = b.emp_id;


---total annual payroll cost (annual_ctc) per department for active staff, ordered from highest to lowest.
SELECT dept_id, SUM(annual_ctc) AS total_payroll
FROM pay_employees
GROUP BY dept_id
ORDER BY total_payroll DESC;

--- Find the gender distribution (count of each gender) within each department.
SELECT dept_id, gender, COUNT(*) AS count_per_gender
FROM pay_employees
GROUP BY dept_id, gender
ORDER BY dept_id, gender;


--- Identify band_code tiers where the average salary exceeds 100,000.
SELECT band_code, AVG(annual_ctc) AS avg_salary
FROM pay_employees
GROUP BY band_code
HAVING AVG(annual_ctc) > 100000;

--- Count how many employees have left the company in each work_city.
SELECT work_city, COUNT(*) AS attrition_count
FROM pay_employees
WHERE left_on IS NOT NULL
GROUP BY work_city;

--- Find the salary spread (difference between highest and lowest annual_ctc) in each department.
SELECT dept_id, MAX(annual_ctc) - MIN(annual_ctc) AS salary_spread
FROM pay_employees
GROUP BY dept_id;

--- Count the number of distinct job bands (band_code) present in each city.
SELECT work_city, COUNT(DISTINCT band_code) AS distinct_bands
FROM pay_employees
GROUP BY work_city;

--- Find departments where the total payroll for inactive employees exceeds 500,000.
SELECT dept_id, SUM(annual_ctc) AS lost_payroll
FROM pay_employees
WHERE left_on IS NOT NULL
GROUP BY dept_id
HAVING SUM(annual_ctc) > 500000;


-- Categorize employees into salary brackets ('Low' < 50k, 'Mid' 50k–100k, 'High' > 100k) and count them.
SELECT 
    CASE 
        WHEN annual_ctc < 50000 THEN 'Low'
        WHEN annual_ctc BETWEEN 50000 AND 100000 THEN 'Mid'
        ELSE 'High'
    END AS salary_bracket,
    COUNT(*) AS emp_count
FROM pay_employees
GROUP BY salary_bracket;

--- Calculate the active headcount vs. inactive headcount per department in a single row per department.

SELECT dept_id,
       SUM(CASE WHEN left_on IS NULL THEN 1 ELSE 0 END) AS active_employees,
       SUM(CASE WHEN left_on IS NOT NULL THEN 1 ELSE 0 END) AS former_employees
FROM pay_employees
GROUP BY dept_id;

---. Calculate the attrition rate percentage for each department.

SELECT dept_id,
       ROUND(100.0 * SUM(CASE WHEN left_on IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*), 2) AS attrition_rate_pct
FROM pay_employees
GROUP BY dept_id;

-- Compare average annual_ctc between genders across the company using conditional aggregation.

SELECT 
    ROUND(AVG(CASE WHEN gender = 'Male' THEN annual_ctc END), 2) AS avg_male_ctc,
    ROUND(AVG(CASE WHEN gender = 'Female' THEN annual_ctc END), 2) AS avg_female_ctc
FROM pay_employees;


--Flag employees as 'Senior' if they are in bands 'B4' or 'B5', otherwise 'Junior/Mid'.

SELECT emp_id, full_name, band_code,
       CASE WHEN band_code IN ('B4', 'B5') THEN 'Senior' ELSE 'Junior/Mid' END AS seniority_level
FROM pay_employees;

-- Simulate a 10% raise for employees earning under 60,000 and a 5% raise for everyone else.

SELECT emp_id, full_name, annual_ctc,
       CASE 
           WHEN annual_ctc < 60000 THEN annual_ctc * 1.10
           ELSE annual_ctc * 1.05
       END AS projected_ctc
FROM pay_employees
;

---Find cities where female employees outnumber male employees.

SELECT work_city
FROM pay_employees
GROUP BY work_city
HAVING SUM(CASE WHEN gender = 'Female' THEN 1 ELSE 0 END) > 
       SUM(CASE WHEN gender = 'Male' THEN 1 ELSE 0 END);

--- Count how many employees joined in Q1 (Jan–Mar) vs. the rest of the year.

SELECT 
    SUM(CASE WHEN EXTRACT(MONTH FROM joined_on) IN (1, 2, 3) THEN 1 ELSE 0 END) AS q1_hires,
    SUM(CASE WHEN EXTRACT(MONTH FROM joined_on) NOT IN (1, 2, 3) THEN 1 ELSE 0 END) AS other_hires
FROM pay_employees;

--- Display a custom status label ('Active', 'Left in 2025', 'Left Prior to 2025') for every employee.

SELECT emp_id, full_name,
       CASE 
           WHEN left_on IS NULL THEN 'Active'
           WHEN EXTRACT(YEAR FROM left_on) = 2025 THEN 'Left in 2025'
           ELSE 'Left Prior to 2025'
       END AS employment_status
FROM pay_employees;

--- Calculate the percentage of total company payroll consumed by each work_city.

SELECT work_city,
       ROUND(100.0 * SUM(annual_ctc) / (SELECT SUM(annual_ctc) FROM pay_employees WHERE left_on IS NULL), 2) AS pct_of_payroll
FROM pay_employees
WHERE left_on IS NULL
GROUP BY work_city;

-- Calculate the exact tenure in days for employees who have left the company.
SELECT emp_id, full_name, (left_on - joined_on) AS tenure_days
FROM pay_employees
WHERE left_on IS NOT NULL;

--Find employees who left within 90 days of joining (early attrition).

SELECT emp_id, full_name, joined_on, left_on
FROM pay_employees
WHERE left_on IS NOT NULL 
  AND (left_on - joined_on) <= 90;

-- List active employees who have been with the company for more than 5 years (approx. 1,825 days).

SELECT emp_id, full_name, joined_on
FROM pay_employees
WHERE left_on IS NULL 
  AND (CURRENT_DATE - joined_on) > 1825;


--30. Find the longest-serving active employee in each work_city.

SELECT work_city, emp_id, full_name, joined_on
FROM pay_employees p1
WHERE left_on IS NULL
  AND joined_on = (
      SELECT MIN(joined_on) 
      FROM pay_employees p2 
      WHERE p2.work_city = p1.work_city AND p2.left_on IS NULL
  );
  
-- Find all active employees earning more than the company-wide average annual_ctc.
SELECT emp_id, full_name, annual_ctc
FROM pay_employees
WHERE left_on IS NULL
  AND annual_ctc > (SELECT AVG(annual_ctc) FROM pay_employees WHERE left_on IS NULL);

-- Find employees earning more than the average salary of their own department (Correlated Subquery).

SELECT e1.emp_id, e1.full_name, e1.dept_id, e1.annual_ctc
FROM pay_employees e1
WHERE e1.annual_ctc > (
    SELECT AVG(e2.annual_ctc)
    FROM pay_employees e2
    WHERE e2.dept_id = e1.dept_id
);
--- Find departments whose average salary is higher than the overall company average salary.

SELECT dept_id, AVG(annual_ctc) AS dept_avg
FROM pay_employees
GROUP BY dept_id
HAVING AVG(annual_ctc) > (SELECT AVG(annual_ctc) FROM pay_employees);

--- Using a CTE, find the top 3 highest-paid employees across the entire organization.

WITH RankedPay AS (
    SELECT emp_id, full_name, annual_ctc,
           DENSE_RANK() OVER (ORDER BY annual_ctc DESC) AS rnk
    FROM pay_employees
    WHERE left_on IS NULL
)
SELECT emp_id, full_name, annual_ctc
FROM RankedPay
WHERE rnk <= 3;

--Find employees who earn the exact same annual_ctc as at least one other employee

SELECT emp_id, full_name, annual_ctc
FROM pay_employees
WHERE annual_ctc IN (
    SELECT annual_ctc
    FROM pay_employees
    GROUP BY annual_ctc
    HAVING COUNT(*) > 1
)
ORDER BY annual_ctc DESC;

--- List all employees working in the city that has the largest total workforce.

SELECT emp_id, full_name, work_city
FROM pay_employees
WHERE work_city = (
    SELECT work_city
    FROM pay_employees
    GROUP BY work_city
    ORDER BY COUNT(*) DESC
    LIMIT 1
);

---Using a CTE, identify departments where more than 50% of the staff is in band 'B1'.

WITH DeptStats AS (
    SELECT dept_id,
           COUNT(*) AS total_staff,
           SUM(CASE WHEN band_code = 'B1' THEN 1 ELSE 0 END) AS b1_staff
    FROM pay_employees
    GROUP BY dept_id
)
SELECT dept_id, total_staff, b1_staff
FROM DeptStats
WHERE (1.0 * b1_staff / total_staff) > 0.5;

---Find employees whose annual_ctc is lower than the minimum annual_ctc of anyone in band 'B3'.

SELECT emp_id, full_name, band_code, annual_ctc
FROM pay_employees
WHERE annual_ctc < (
    SELECT MIN(annual_ctc) 
    FROM pay_employees 
    WHERE band_code = 'B3'
);

--- Find the second highest annual_ctc in the table without using window functions.

SELECT MAX(annual_ctc) AS second_highest_ctc
FROM pay_employees
WHERE annual_ctc < (SELECT MAX(annual_ctc) FROM pay_employees);

--Using a CTE, calculate the difference between each employee's salary and their job band's average salary.

WITH BandAverages AS (
    SELECT band_code, AVG(annual_ctc) AS avg_band_ctc
    FROM pay_employees
    GROUP BY band_code
)
SELECT p.emp_id, p.full_name, p.band_code, p.annual_ctc,
       ROUND(p.annual_ctc - b.avg_band_ctc, 2) AS diff_from_band_avg
FROM pay_employees p
JOIN BandAverages b ON p.band_code = b.band_code;


--- Rank employees by annual_ctc within each department from highest to lowest.
SELECT emp_id, full_name, dept_id, annual_ctc,
       RANK() OVER (PARTITION BY dept_id ORDER BY annual_ctc DESC) AS dept_salary_rank
FROM pay_employees
WHERE left_on IS NULL;

---Find the highest-paid employee in each department using ROW_NUMBER().

WITH RankedDept AS (
    SELECT emp_id, full_name, dept_id, annual_ctc,
           ROW_NUMBER() OVER (PARTITION BY dept_id ORDER BY annual_ctc DESC) AS rn
    FROM pay_employees
    WHERE left_on IS NULL
)
SELECT emp_id, full_name, dept_id, annual_ctc
FROM RankedDept
WHERE rn = 1;

-- Calculate a running total of annual payroll cost ordered by joined_on date.

SELECT emp_id, full_name, joined_on, annual_ctc,
       SUM(annual_ctc) OVER (ORDER BY joined_on ROWS UNBOUNDED PRECEDING) AS running_payroll
FROM pay_employees


--Show each employee's salary alongside the salary of the person hired immediately before them in the same department.
sql
SELECT emp_id, full_name, dept_id, joined_on, annual_ctc,
       LAG(annual_ctc) OVER (PARTITION BY dept_id ORDER BY joined_on) AS prev_hire_ctc
FROM pay_employees;

-- Divide active employees into 4 salary quartiles using NTILE(4).

SELECT emp_id, full_name, annual_ctc,
       NTILE(4) OVER (ORDER BY annual_ctc DESC) AS salary_quartile
FROM pay_employees
WHERE left_on IS NULL;

--- Calculate the percentage of their department's total payroll that each active employee represents.

SELECT emp_id, full_name, dept_id, annual_ctc,
       ROUND(100.0 * annual_ctc / SUM(annual_ctc) OVER (PARTITION BY dept_id), 2) AS pct_of_dept_payroll
FROM pay_employees
WHERE left_on IS NULL;

--- Find any potential duplicate employee records sharing the exact same full_name and joined_on date.

SELECT full_name, joined_on, COUNT(*) AS duplicate_count
FROM pay_employees
GROUP BY full_name, joined_on
HAVING COUNT(*) > 1;

-- Calculate the moving average of annual_ctc across the last 3 hires in each city.

SELECT work_city, emp_id, full_name, joined_on, annual_ctc,
       ROUND(AVG(annual_ctc) OVER (
           PARTITION BY work_city 
           ORDER BY joined_on 
           ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
       ), 2) AS moving_avg_3_hires
FROM pay_employees;

--Identify salary compression: find employees in a lower band (e.g., 'B1') earning more than the average of a higher band (e.g., 'B2') in the same department.

WITH BandDeptAvg AS (
    SELECT dept_id, band_code, AVG(annual_ctc) AS avg_ctc
    FROM pay_employees
    GROUP BY dept_id, band_code
)
SELECT p.emp_id, p.full_name, p.dept_id, p.annual_ctc AS b1_salary, b.avg_ctc AS b2_dept_avg
FROM pay_employees p
JOIN BandDeptAvg b ON p.dept_id = b.dept_id
WHERE p.band_code = 'B1' 
  AND b.band_code = 'B2'
  AND p.annual_ctc > b.avg_ctc;


--List all employees who received a bonus (INNER JOIN)

SELECT 
    e.emp_id,
    e.full_name,
    e.dept_id,
    b.fiscal_year,
    b.rating,
    b.bonus_amount
FROM pay_employees e
INNER JOIN pay_bonuses b ON e.emp_id = b.emp_id;

-- List all active employees and their bonuses, showing 0 if they didn't receive one (LEFT JOIN)

SELECT 
    e.emp_id,
    e.full_name,
    e.band_code,
    b.fiscal_year,
    COALESCE(b.bonus_amount, 0) AS bonus_amount
FROM pay_employees e
LEFT JOIN pay_bonuses b ON e.emp_id = b.emp_id
;

--Find employees in a specific work_city who received a bonus in fiscal year 2025

SELECT 
    e.emp_id,
    e.full_name,
    e.work_city,
    b.rating,
    b.bonus_amount
FROM pay_employees e
INNER JOIN pay_bonuses b ON e.emp_id = b.emp_id
WHERE e.work_city = 'Gaborone'
  AND b.fiscal_year = 2025;

-- List all bonuses awarded to employees in band 'B4' or 'B5' ordered by highest bonus

SELECT 
    e.emp_id,
    e.full_name,
    e.band_code,
    b.fiscal_year,
    b.bonus_amount
FROM pay_employees e
INNER JOIN pay_bonuses b ON e.emp_id = b.emp_id
WHERE e.band_code IN ('B4', 'B5')
ORDER BY b.bonus_amount DESC;

--View bonus records alongside employee status (Active vs. Former)

SELECT 
    e.emp_id,
    e.full_name,
    CASE WHEN e.left_on IS NULL THEN 'Active' ELSE 'Former' END AS status,
    b.fiscal_year,
    b.bonus_amount
FROM pay_employees e
INNER JOIN pay_bonuses b ON e.emp_id = b.emp_id;




--Find active employees who have NEVER received a bonus (LEFT JOIN + IS NULL)

SELECT 
    e.emp_id,
    e.full_name,
    e.dept_id,
    e.band_code,
    e.joined_on
FROM pay_employees e
LEFT JOIN pay_bonuses b ON e.emp_id = b.emp_id
WHERE e.left_on IS NULL
  AND b.bonus_id IS NULL;

---Calculate total compensation (annual_ctc + bonus_amount) and bonus percentage of base pay

SELECT 
    e.emp_id,
    e.full_name,
    b.fiscal_year,
    e.annual_ctc,
    b.bonus_amount,
    (e.annual_ctc + b.bonus_amount) AS total_compensation,
    ROUND((b.bonus_amount * 100.0 / e.annual_ctc), 2) AS bonus_pct_of_ctc
FROM pay_employees e
INNER JOIN pay_bonuses b ON e.emp_id = b.emp_id
ORDER BY bonus_pct_of_ctc DESC;

---Calculate total bonus payout and average bonus per department (dept_id)

SELECT 
    e.dept_id,
    COUNT(b.bonus_id) AS bonuses_awarded,
    SUM(b.bonus_amount) AS total_bonus_payout,
    ROUND(AVG(b.bonus_amount), 2) AS avg_bonus
FROM pay_employees e
INNER JOIN pay_bonuses b ON e.emp_id = b.emp_id
GROUP BY e.dept_id
ORDER BY total_bonus_payout DESC;

--- Compare average bonus payout across band_code and gender

SELECT 
    e.band_code,
    e.gender,
    COUNT(b.bonus_id) AS bonus_count,
    ROUND(AVG(b.bonus_amount), 2) AS avg_bonus
FROM pay_employees e
INNER JOIN pay_bonuses b ON e.emp_id = b.emp_id
GROUP BY e.band_code, e.gender
ORDER BY e.band_code, e.gender;


--Calculate total cumulative bonuses earned by each employee across all fiscal years

SELECT 
    e.emp_id,
    e.full_name,
    e.dept_id,
    COUNT(b.bonus_id) AS years_bonused,
    SUM(b.bonus_amount) AS lifetime_bonus_total
FROM pay_employees e
INNER JOIN pay_bonuses b ON e.emp_id = b.emp_id
GROUP BY e.emp_id, e.full_name, e.dept_id
ORDER BY lifetime_bonus_total DESC;

--Find employees whose bonus was higher than the average bonus of their own department

SELECT 
    e1.emp_id,
    e1.full_name,
    e1.dept_id,
    b1.fiscal_year,
    b1.bonus_amount
FROM pay_employees e1
INNER JOIN pay_bonuses b1 ON e1.emp_id = b1.emp_id
WHERE b1.bonus_amount > (
    SELECT AVG(b2.bonus_amount)
    FROM pay_employees e2
    INNER JOIN pay_bonuses b2 ON e2.emp_id = b2.emp_id
    WHERE e2.dept_id = e1.dept_id
);






