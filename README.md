# Student Feedback Management System

A web-based application that provides a centralized platform for student feedback collection and student, instructor and course management.

## Features

- **Admin:** Manage students, instructors and courses, and view submitted feedback.
- **Student:** View enrolled courses and submit feedback for courses and instructors.
- **Instructor:** View feedback submitted by students and analyse their performance.
- **Role-Based Access:** Provides separate functionalities based on user roles.

## Tech Stack

- **Frontend:** HTML, CSS, JavaScript
- **Backend:** Node.js, Express.js
- **Database:** MySQL
- **Database Connectivity:** mysql2

## Architecture

The application follows a three-tier architecture:

1. **Presentation Layer:** HTML, CSS and JavaScript.
2. **Application Layer:** Node.js and Express.js.
3. **Database Layer:** MySQL.

The frontend communicates with the backend through REST APIs using the Fetch API.

## Database

The system uses MySQL to store and manage:
- Admin details
- Student details
- Instructor details
- Course information
- Student enrolments
- Feedback and comments

## Installation and Setup

**1. Clone the repository**

```bash
git clone https://github.com/RithikaAnanth/StudentFeedback_System.git
```

**2. Navigate to the project directory**

```bash
cd StudentFeedback_System
```

**3. Install dependencies**

```bash
npm install
```

**4. Set up the MySQL database**

Execute the provided SQL setup script and configure the database connection in `server.js`.

**5. Start the server**

```bash
npm start
```

**6. Open the application**

Access the frontend through your browser.

## Future Enhancements

- Anonymous feedback submission.
- Data visualization and analytics.
- Automated email notifications.
- Enhanced security and authentication.
- AI-based sentiment analysis.

## Objective

To digitize the traditional feedback collection process, reduce manual effort and provide an organized platform for managing student feedback.
