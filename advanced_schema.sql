-- Use the existing database
USE feedback_management_system;

-- Add derived attributes to existing tables
ALTER TABLE instructor_course ADD COLUMN total_feedback_count INT DEFAULT 0;
ALTER TABLE instructor_course ADD COLUMN average_rating DECIMAL(3,2) DEFAULT 0.00;

-- Create a view for instructor performance
CREATE VIEW instructor_performance AS
SELECT 
    i.instructor_id,
    i.full_name,
    i.department,
    COUNT(DISTINCT ic.course_id) AS total_courses,
    COUNT(f.feedback_id) AS total_feedback,
    AVG(f.rating) AS average_rating
FROM instructor i
LEFT JOIN instructor_course ic ON i.instructor_id = ic.instructor_id
LEFT JOIN feedback f ON ic.instructor_course_id = f.instructor_course_id
GROUP BY i.instructor_id, i.full_name, i.department;

-- Create a function to calculate instructor rating
DELIMITER //
CREATE FUNCTION calculate_instructor_rating(instructor_id_param INT)
RETURNS DECIMAL(3,2)
DETERMINISTIC
BEGIN
    DECLARE avg_rating DECIMAL(3,2);
    SELECT AVG(f.rating) INTO avg_rating
    FROM feedback f
    JOIN instructor_course ic ON f.instructor_course_id = ic.instructor_course_id
    WHERE ic.instructor_id = instructor_id_param;
    RETURN IFNULL(avg_rating, 0.00);
END //
DELIMITER ;

-- Create a function to check if student can submit feedback
DELIMITER //
CREATE FUNCTION can_submit_feedback(student_id_param INT, instructor_course_id_param INT)
RETURNS BOOLEAN
DETERMINISTIC
BEGIN
    DECLARE is_enrolled BOOLEAN;
    DECLARE feedback_count INT;
    
    -- Check if student is enrolled in the course
    SELECT COUNT(*) > 0 INTO is_enrolled
    FROM student_course sc
    JOIN instructor_course ic ON sc.course_id = ic.course_id
    WHERE sc.student_id = student_id_param 
    AND ic.instructor_course_id = instructor_course_id_param;
    
    -- Check if student has already submitted feedback
    SELECT COUNT(*) INTO feedback_count
    FROM feedback
    WHERE student_id = student_id_param 
    AND instructor_course_id = instructor_course_id_param;
    
    RETURN is_enrolled AND feedback_count = 0;
END //
DELIMITER ;

-- Create a procedure to update instructor statistics
DELIMITER //
CREATE PROCEDURE update_instructor_stats(IN instructor_id_param INT)
BEGIN
    DECLARE total_feedback INT;
    DECLARE avg_rating DECIMAL(3,2);
    
    -- Calculate statistics
    SELECT COUNT(f.feedback_id), AVG(f.rating)
    INTO total_feedback, avg_rating
    FROM feedback f
    JOIN instructor_course ic ON f.instructor_course_id = ic.instructor_course_id
    WHERE ic.instructor_id = instructor_id_param;
    
    -- Update instructor_course table
    UPDATE instructor_course
    SET total_feedback_count = IFNULL(total_feedback, 0),
        average_rating = IFNULL(avg_rating, 0.00)
    WHERE instructor_id = instructor_id_param;
END //
DELIMITER ;

-- Create a trigger to update instructor stats after feedback insertion
DELIMITER //
CREATE TRIGGER after_feedback_insert
AFTER INSERT ON feedback
FOR EACH ROW
BEGIN
    DECLARE instructor_id_val INT;
    
    -- Get instructor_id from instructor_course
    SELECT instructor_id INTO instructor_id_val
    FROM instructor_course
    WHERE instructor_course_id = NEW.instructor_course_id;
    
    -- Update instructor statistics
    CALL update_instructor_stats(instructor_id_val);
END //
DELIMITER ;

-- Create a trigger to update instructor stats after feedback update
DELIMITER //
CREATE TRIGGER after_feedback_update
AFTER UPDATE ON feedback
FOR EACH ROW
BEGIN
    DECLARE instructor_id_val INT;
    
    -- Get instructor_id from instructor_course
    SELECT instructor_id INTO instructor_id_val
    FROM instructor_course
    WHERE instructor_course_id = NEW.instructor_course_id;
    
    -- Update instructor statistics
    CALL update_instructor_stats(instructor_id_val);
END //
DELIMITER ;

-- Create a procedure to generate feedback report
DELIMITER //
CREATE PROCEDURE generate_feedback_report(
    IN semester_param VARCHAR(20),
    IN academic_year_param VARCHAR(20)
)
BEGIN
    DECLARE done INT DEFAULT FALSE;
    DECLARE instructor_id_val INT;
    DECLARE instructor_name VARCHAR(100);
    DECLARE course_code_val VARCHAR(20);
    DECLARE avg_rating_val DECIMAL(3,2);
    DECLARE feedback_count_val INT;
    
    -- Create temporary table for results
    CREATE TEMPORARY TABLE IF NOT EXISTS feedback_report (
        instructor_name VARCHAR(100),
        course_code VARCHAR(20),
        average_rating DECIMAL(3,2),
        feedback_count INT
    );
    
    -- Declare cursor
    DECLARE instructor_cursor CURSOR FOR
    SELECT DISTINCT i.instructor_id, i.full_name, c.course_code
    FROM instructor i
    JOIN instructor_course ic ON i.instructor_id = ic.instructor_id
    JOIN course c ON ic.course_id = c.course_id
    WHERE ic.semester = semester_param 
    AND ic.academic_year = academic_year_param;
    
    -- Declare continue handler
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;
    
    -- Open cursor
    OPEN instructor_cursor;
    
    -- Loop through instructors
    read_loop: LOOP
        FETCH instructor_cursor INTO instructor_id_val, instructor_name, course_code_val;
        IF done THEN
            LEAVE read_loop;
        END IF;
        
        -- Calculate statistics
        SELECT AVG(f.rating), COUNT(f.feedback_id)
        INTO avg_rating_val, feedback_count_val
        FROM feedback f
        JOIN instructor_course ic ON f.instructor_course_id = ic.instructor_course_id
        WHERE ic.instructor_id = instructor_id_val
        AND ic.semester = semester_param
        AND ic.academic_year = academic_year_param;
        
        -- Insert into temporary table
        INSERT INTO feedback_report
        VALUES (instructor_name, course_code_val, IFNULL(avg_rating_val, 0.00), IFNULL(feedback_count_val, 0));
    END LOOP;
    
    -- Close cursor
    CLOSE instructor_cursor;
    
    -- Return results
    SELECT * FROM feedback_report ORDER BY average_rating DESC;
    
    -- Drop temporary table
    DROP TEMPORARY TABLE IF EXISTS feedback_report;
END //
DELIMITER ;

-- Create a procedure to get course statistics
DELIMITER //
CREATE PROCEDURE get_course_statistics(IN course_id_param INT)
BEGIN
    SELECT 
        c.course_code,
        c.course_name,
        COUNT(DISTINCT sc.student_id) AS total_students,
        COUNT(DISTINCT ic.instructor_id) AS total_instructors,
        COUNT(f.feedback_id) AS total_feedback,
        AVG(f.rating) AS average_rating
    FROM course c
    LEFT JOIN student_course sc ON c.course_id = sc.course_id
    LEFT JOIN instructor_course ic ON c.course_id = ic.course_id
    LEFT JOIN feedback f ON ic.instructor_course_id = f.instructor_course_id
    WHERE c.course_id = course_id_param
    GROUP BY c.course_code, c.course_name;
END //
DELIMITER ; 