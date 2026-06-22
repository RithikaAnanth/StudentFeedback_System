-- Insert sample data for Admin table
INSERT INTO admin (username, password, email) VALUES
('admin1', 'admin123', 'admin1@university.edu'),
('admin2', 'admin456', 'admin2@university.edu');

-- Insert sample data for Student table
INSERT INTO student (username, password, email, full_name, department) VALUES
('john_doe', 'student123', 'john.doe@student.edu', 'John Doe', 'Computer Science'),
('jane_smith', 'student456', 'jane.smith@student.edu', 'Jane Smith', 'Computer Science'),
('bob_wilson', 'student789', 'bob.wilson@student.edu', 'Bob Wilson', 'Electrical Engineering'),
('alice_brown', 'student101', 'alice.brown@student.edu', 'Alice Brown', 'Mechanical Engineering');

-- Insert sample data for Instructor table
INSERT INTO instructor (username, password, email, full_name, department) VALUES
('prof_white', 'teacher123', 'prof.white@university.edu', 'Prof. White', 'Computer Science'),
('dr_black', 'teacher456', 'dr.black@university.edu', 'Dr. Black', 'Electrical Engineering'),
('ms_green', 'teacher789', 'ms.green@university.edu', 'Ms. Green', 'Mechanical Engineering');

-- Insert sample data for Course table
INSERT INTO course (course_code, course_name, department, credits) VALUES
('CS101', 'Introduction to Programming', 'Computer Science', 3),
('CS201', 'Data Structures', 'Computer Science', 4),
('EE101', 'Basic Electronics', 'Electrical Engineering', 3),
('ME101', 'Thermodynamics', 'Mechanical Engineering', 4);

-- Insert sample data for InstructorCourse table
INSERT INTO instructor_course (instructor_id, course_id, semester, academic_year) VALUES
(1, 1, 'Spring', '2024'),
(1, 2, 'Spring', '2024'),
(2, 3, 'Spring', '2024'),
(3, 4, 'Spring', '2024');

-- Insert sample data for StudentCourse table
INSERT INTO student_course (student_id, course_id, semester, academic_year) VALUES
(1, 1, 'Spring', '2024'),
(1, 2, 'Spring', '2024'),
(2, 1, 'Spring', '2024'),
(2, 3, 'Spring', '2024'),
(3, 3, 'Spring', '2024'),
(3, 4, 'Spring', '2024'),
(4, 4, 'Spring', '2024'),
(4, 1, 'Spring', '2024'); 