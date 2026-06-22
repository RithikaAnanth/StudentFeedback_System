const express = require('express');
const mysql = require('mysql2');
const cors = require('cors');
const bodyParser = require('body-parser');

const app = express();
const port = 3000;

// Middleware
app.use(cors());
app.use(bodyParser.json());
app.use(express.static('public'));

// Database connection
const db = mysql.createConnection({
    host: 'localhost',
    user: 'root',      // Change to your MySQL username
    password: 'Vrrddhirithika246',      // Change to your MySQL password
    database: 'feedback_management_system'
});

db.connect((err) => {
    if (err) {
        console.error('Error connecting to the database:', err);
        return;
    }
    console.log('Connected to MySQL database');
});

// Authentication routes
app.post('/api/login', (req, res) => {
    const { userType, username, password } = req.body;
    // Trim whitespace from username and password
    const trimmedUsername = username.trim();
    const trimmedPassword = password.trim();
    
    console.log('Login attempt:', { userType, username: trimmedUsername, password: trimmedPassword }); // Debug log
    
    let table = '';
    switch(userType) {
        case 'admin': table = 'admin'; break;
        case 'student': table = 'student'; break;
        case 'instructor': table = 'instructor'; break;
        default: return res.status(400).json({ error: 'Invalid user type' });
    }

    const query = `SELECT * FROM ${table} WHERE username = ? AND password = ?`;
    console.log('Executing query:', query, [trimmedUsername, trimmedPassword]); // Debug log
    
    db.query(query, [trimmedUsername, trimmedPassword], (err, results) => {
        if (err) {
            console.error('Database error:', err); // Debug log
            return res.status(500).json({ error: 'Database error' });
        }
        console.log('Query results:', results); // Debug log
        
        if (results.length === 0) {
            return res.status(401).json({ error: 'Invalid credentials' });
        }
        res.json({ success: true, user: results[0] });
    });
});

// Course routes
app.get('/api/courses', (req, res) => {
    const query = 'SELECT * FROM course';
    db.query(query, (err, results) => {
        if (err) {
            return res.status(500).json({ error: 'Database error' });
        }
        res.json(results);
    });
});

app.post('/api/courses', (req, res) => {
    const { courseCode, courseName, department, credits } = req.body;
    const query = 'INSERT INTO course (course_code, course_name, department, credits) VALUES (?, ?, ?, ?)';
    db.query(query, [courseCode, courseName, department, credits], (err, results) => {
        if (err) {
            return res.status(500).json({ error: 'Database error' });
        }
        res.json({ success: true, id: results.insertId });
    });
});

// Feedback routes
app.post('/api/feedback', (req, res) => {
    const { studentId, instructorCourseId, rating, feedbackText } = req.body;
    const query = 'INSERT INTO feedback (student_id, instructor_course_id, rating, feedback_text) VALUES (?, ?, ?, ?)';
    db.query(query, [studentId, instructorCourseId, rating, feedbackText], (err, results) => {
        if (err) {
            return res.status(500).json({ error: 'Database error' });
        }
        res.json({ success: true, id: results.insertId });
    });
});

app.get('/api/feedback', (req, res) => {
    const { courseId } = req.query;
    let query = `
        SELECT f.*, s.full_name as student_name, c.course_name, i.full_name as instructor_name
        FROM feedback f
        JOIN student s ON f.student_id = s.student_id
        JOIN instructor_course ic ON f.instructor_course_id = ic.instructor_course_id
        JOIN course c ON ic.course_id = c.course_id
        JOIN instructor i ON ic.instructor_id = i.instructor_id
    `;
    
    if (courseId) {
        query += ` WHERE c.course_id = ?`;
        db.query(query, [courseId], (err, results) => {
            if (err) {
                return res.status(500).json({ error: 'Database error' });
            }
            res.json(results);
        });
    } else {
        db.query(query, (err, results) => {
            if (err) {
                return res.status(500).json({ error: 'Database error' });
            }
            res.json(results);
        });
    }
});

// Student courses
app.get('/api/student-courses/:studentId', (req, res) => {
    const { studentId } = req.params;
    const query = `
        SELECT c.*, i.full_name as instructor_name, sc.semester, sc.academic_year
        FROM student_course sc
        JOIN course c ON sc.course_id = c.course_id
        JOIN instructor_course ic ON c.course_id = ic.course_id
        JOIN instructor i ON ic.instructor_id = i.instructor_id
        WHERE sc.student_id = ?
    `;
    db.query(query, [studentId], (err, results) => {
        if (err) {
            return res.status(500).json({ error: 'Database error' });
        }
        res.json(results);
    });
});

// Instructor courses
app.get('/api/instructor-courses/:instructorId', (req, res) => {
    const { instructorId } = req.params;
    console.log('Fetching courses for instructor:', instructorId);

    const query = `
        SELECT 
            c.course_id,
            c.course_code,
            c.course_name,
            c.department,
            c.credits,
            ic.semester,
            ic.academic_year,
            ic.instructor_course_id,
            COUNT(DISTINCT sc.student_id) as student_count,
            COALESCE(AVG(f.rating), 0) as avg_rating
        FROM instructor_course ic
        JOIN course c ON ic.course_id = c.course_id
        LEFT JOIN student_course sc ON c.course_id = sc.course_id 
            AND sc.semester = ic.semester 
            AND sc.academic_year = ic.academic_year
        LEFT JOIN feedback f ON ic.instructor_course_id = f.instructor_course_id
        WHERE ic.instructor_id = ?
        GROUP BY c.course_id, ic.semester, ic.academic_year, ic.instructor_course_id
    `;
    
    db.query(query, [instructorId], (err, results) => {
        if (err) {
            console.error('Error fetching courses:', err);
            return res.status(500).json({ error: 'Database error' });
        }
        console.log('Courses found:', results);
        res.json(results);
    });
});

// Admin routes
app.get('/api/instructors', (req, res) => {
    const query = 'SELECT * FROM instructor';
    db.query(query, (err, results) => {
        if (err) {
            console.error('Error fetching instructors:', err);
            return res.status(500).json({ error: 'Database error' });
        }
        res.json(results);
    });
});

app.post('/api/instructors', (req, res) => {
    const { fullName, username, password, email } = req.body;
    const query = 'INSERT INTO instructor (full_name, username, password, email) VALUES (?, ?, ?, ?)';
    db.query(query, [fullName, username, password, email], (err, results) => {
        if (err) {
            console.error('Error adding instructor:', err);
            return res.status(500).json({ error: 'Database error' });
        }
        res.json({ success: true, id: results.insertId });
    });
});

app.get('/api/students', (req, res) => {
    const query = 'SELECT * FROM student';
    db.query(query, (err, results) => {
        if (err) {
            console.error('Error fetching students:', err);
            return res.status(500).json({ error: 'Database error' });
        }
        res.json(results);
    });
});

app.post('/api/students', (req, res) => {
    const { fullName, username, password, email } = req.body;
    const query = 'INSERT INTO student (full_name, username, password, email) VALUES (?, ?, ?, ?)';
    db.query(query, [fullName, username, password, email], (err, results) => {
        if (err) {
            console.error('Error adding student:', err);
            return res.status(500).json({ error: 'Database error' });
        }
        res.json({ success: true, id: results.insertId });
    });
});

app.listen(port, () => {
    console.log(`Server running on port ${port}`);
}); 