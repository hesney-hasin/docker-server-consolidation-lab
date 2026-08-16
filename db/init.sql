USE university_lab;

CREATE TABLE IF NOT EXISTS students (
    student_id VARCHAR(20) PRIMARY KEY,
    student_name VARCHAR(100) NOT NULL,
    program VARCHAR(100) NOT NULL
);

INSERT INTO students (student_id, student_name, program)
VALUES
('2022-3-60-038', 'Hasnay Hasin', 'Computer Science and Engineering'),
('2022-3-60-334', 'Rukaiah Bintey Morshed', 'Computer Science and Engineering'),
('2022-3-60-237', 'Farha Anjum', 'Computer Science and Engineering'),
('2022-3-60-006', 'Nusroth Nourin', 'Computer Science and Engineering')
ON DUPLICATE KEY UPDATE
    student_name = VALUES(student_name),
    program = VALUES(program);

SELECT * FROM students;