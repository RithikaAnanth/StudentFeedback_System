-- Create the database
CREATE DATABASE IF NOT EXISTS feedback_management_system;
USE feedback_management_system;

-- Create Admin table
CREATE TABLE IF NOT EXISTS admin (
    admin_id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create Student table
CREATE TABLE IF NOT EXISTS student (
    student_id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    full_name VARCHAR(100) NOT NULL,
    department VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create Instructor table
CREATE TABLE IF NOT EXISTS instructor (
    instructor_id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    full_name VARCHAR(100) NOT NULL,
    department VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create Course table
CREATE TABLE IF NOT EXISTS course (
    course_id INT PRIMARY KEY AUTO_INCREMENT,
    course_code VARCHAR(20) NOT NULL UNIQUE,
    course_name VARCHAR(100) NOT NULL,
    department VARCHAR(50),
    credits INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create InstructorCourse table
CREATE TABLE IF NOT EXISTS instructor_course (
    instructor_course_id INT PRIMARY KEY AUTO_INCREMENT,
    instructor_id INT,
    course_id INT,
    semester VARCHAR(20),
    academic_year VARCHAR(20),
    FOREIGN KEY (instructor_id) REFERENCES instructor(instructor_id) ON DELETE CASCADE,
    FOREIGN KEY (course_id) REFERENCES course(course_id) ON DELETE CASCADE,
    UNIQUE KEY unique_instructor_course (instructor_id, course_id, semester, academic_year)
);

-- Create StudentCourse table
CREATE TABLE IF NOT EXISTS student_course (
    student_course_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id INT,
    course_id INT,
    semester VARCHAR(20),
    academic_year VARCHAR(20),
    FOREIGN KEY (student_id) REFERENCES student(student_id) ON DELETE CASCADE,
    FOREIGN KEY (course_id) REFERENCES course(course_id) ON DELETE CASCADE,
    UNIQUE KEY unique_student_course (student_id, course_id, semester, academic_year)
);

-- Create Feedback table
CREATE TABLE IF NOT EXISTS feedback (
    feedback_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id INT,
    instructor_course_id INT,
    rating INT CHECK (rating >= 1 AND rating <= 5),
    feedback_text TEXT,
    submission_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (student_id) REFERENCES student(student_id) ON DELETE CASCADE,
    FOREIGN KEY (instructor_course_id) REFERENCES instructor_course(instructor_course_id) ON DELETE CASCADE
);

-- Create Comments table
CREATE TABLE IF NOT EXISTS comments (
    comment_id INT PRIMARY KEY AUTO_INCREMENT,
    feedback_id INT,
    admin_id INT,
    comment_text TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (feedback_id) REFERENCES feedback(feedback_id) ON DELETE CASCADE,
    FOREIGN KEY (admin_id) REFERENCES admin(admin_id) ON DELETE CASCADE
);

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