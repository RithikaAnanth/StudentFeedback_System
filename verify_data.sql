USE feedback_management_system;

-- Verify instructor data
SELECT * FROM instructor;

-- Verify course data
SELECT * FROM course;

-- Verify instructor_course data
SELECT * FROM instructor_course;

-- Verify student_course data
SELECT * FROM student_course;

-- Fix any missing data
INSERT IGNORE INTO instructor_course (instructor_id, course_id, semester, academic_year)
VALUES 
(1, 1, 'Spring', '2024'),
(1, 2, 'Spring', '2024'),
(2, 3, 'Spring', '2024'),
(3, 4, 'Spring', '2024');

-- Verify the relationships
SELECT 
    i.instructor_id,
    i.full_name as instructor_name,
    c.course_id,
    c.course_name,
    ic.semester,
    ic.academic_year
FROM instructor i
JOIN instructor_course ic ON i.instructor_id = ic.instructor_id
JOIN course c ON ic.course_id = c.course_id; 