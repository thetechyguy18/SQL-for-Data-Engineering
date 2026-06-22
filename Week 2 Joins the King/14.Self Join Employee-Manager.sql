-- Create a dedicated self-referencing employee table
CREATE TABLE employee_hierarchy (
    employee_id INT PRIMARY KEY AUTO_INCREMENT,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    job_title VARCHAR(50),
    manager_id INT,
    FOREIGN KEY (manager_id) REFERENCES employee_hierarchy(employee_id)
);

-- Insert 10 records establishing a clear corporate ladder
INSERT INTO employee_hierarchy (first_name, last_name, job_title, manager_id) VALUES
('Arthur', 'Pendragon', 'CEO', NULL),            -- 1. The top boss (No Manager)

('Merlin', 'Ambrose', 'VP of IT', 1),             -- 2. Reports to Arthur (1)
('Guinevere', 'LeFay', 'VP of HR', 1),            -- 3. Reports to Arthur (1)

('Lancelot', 'DuLac', 'IT Manager', 2),          -- 4. Reports to Merlin (2)
('Gawain', 'Orkney', 'Network Lead', 2),          -- 5. Reports to Merlin (2)
('Kay', 'Ector', 'HR Specialist', 3),             -- 6. Reports to Guinevere (3)

('Percival', 'Wales', 'Senior Dev', 4),           -- 7. Reports to Lancelot (4)
('Bors', 'Gannis', 'Junior Dev', 4),              -- 8. Reports to Lancelot (4)
('Galahad', 'Pure', 'IT Support', 5),             -- 9. Reports to Gawain (5)
('Bedivere', 'Lucas', 'HR Intern', 6);            -- 10. Reports to Kay (6)


SELECT 
e.first_name AS employee_name, 
e.job_title AS employee_title,
m.first_name AS manager_name,
m.job_title AS manager_title
FROM employee_hierarchy e
INNER JOIN employee_hierarchy m 
    ON e.manager_id = m.employee_id;