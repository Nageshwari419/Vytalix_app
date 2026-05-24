CREATE DATABASE IF NOT EXISTS vytalix_cyber_security;
USE vytalix_cyber_security;

-- 1. Users Table
CREATE TABLE IF NOT EXISTS users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    phone VARCHAR(20),
    age INT,
    user_type VARCHAR(50), -- 'elderly', 'youngster', 'pregnant', etc.
    email_verified BOOLEAN DEFAULT FALSE,
    profile_photo LONGTEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. User Health Profiles
CREATE TABLE IF NOT EXISTS user_health_profiles (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    date_of_birth DATE,
    gender VARCHAR(20),
    blood_group VARCHAR(10),
    height_cm INT,
    weight DECIMAL(5,2),
    weight_unit VARCHAR(10),
    bmi DECIMAL(5,2),
    medical_conditions TEXT,
    allergies TEXT,
    current_medications TEXT,
    emergency_contact_name VARCHAR(100),
    emergency_contact_phone VARCHAR(20),
    district VARCHAR(100),
    country VARCHAR(100),
    state VARCHAR(100),
    -- Pregnancy & Critical Health Fields
    last_period_date DATE,
    trimester VARCHAR(20),
    edd DATE, -- Added EDD column
    avg_cycle_length INT,
    period_duration INT,
    is_cycle_regular VARCHAR(50),
    has_severe_cramps VARCHAR(50),
    pregnancy_risk_factors TEXT,
    has_thyroid BOOLEAN DEFAULT FALSE,
    has_gestational_diabetes BOOLEAN DEFAULT FALSE,
    has_hypertension BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- 3. Medicines Table
CREATE TABLE IF NOT EXISTS medicines (
    medicine_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    medicine_name VARCHAR(255) NOT NULL,
    dosage VARCHAR(100),
    reminder_time TIME,
    reminder_date DATE,
    completed BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- 4. Diets Table
CREATE TABLE IF NOT EXISTS diets (
    diet_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    meal_type ENUM('Breakfast', 'Lunch', 'Dinner', 'Snack', 'Other') NOT NULL,
    food_items TEXT NOT NULL,
    meal_time TIME,
    completed BOOLEAN DEFAULT FALSE,
    calories INT DEFAULT 0,
    protein VARCHAR(100) DEFAULT 'N/A',
    date DATE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- 5. Exercises Table
CREATE TABLE IF NOT EXISTS exercises (
    exercise_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    exercise_name VARCHAR(255) NOT NULL,
    description TEXT,
    duration VARCHAR(50),
    intensity VARCHAR(50),
    calories INT,
    video_url VARCHAR(255),
    completed BOOLEAN DEFAULT FALSE,
    exercise_time TIME,
    date DATE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- 6. Hospital Visits Table
CREATE TABLE IF NOT EXISTS hospital_visits (
    visit_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    hospital_name VARCHAR(255) NOT NULL,
    doctor_name VARCHAR(255),
    visit_date DATE NOT NULL,
    visit_time TIME NOT NULL,
    reason TEXT,
    status ENUM('Scheduled', 'Completed', 'Cancelled') DEFAULT 'Scheduled',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- 7. Caregiver Assignments Table
CREATE TABLE IF NOT EXISTS caregiver_assignments (
    assignment_id INT AUTO_INCREMENT PRIMARY KEY,
    caregiver_id INT NOT NULL,
    patient_id INT NOT NULL,
    status ENUM('active', 'pending', 'rejected') DEFAULT 'pending',
    relationship VARCHAR(50),
    permissions JSON,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (caregiver_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (patient_id) REFERENCES users(user_id) ON DELETE CASCADE,
    UNIQUE KEY unique_link (caregiver_id, patient_id)
);

-- 11. Health Readings Table
CREATE TABLE IF NOT EXISTS health_readings (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    type ENUM('bp', 'sugar', 'weight', 'water', 'mood', 'kicks', 'screen_time') NOT NULL,
    value TEXT NOT NULL, -- Stored as JSON or string
    notes TEXT,
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- 12. Caregiver Activity Table
CREATE TABLE IF NOT EXISTS caregiver_activity (
    id INT AUTO_INCREMENT PRIMARY KEY,
    caregiver_id INT NOT NULL,
    caregiver_name VARCHAR(100),
    action TEXT NOT NULL,
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (caregiver_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- 13. Security Events Table
CREATE TABLE IF NOT EXISTS security_events (
    event_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT, -- Can be NULL for failed attempts with non-existent users
    email VARCHAR(100), -- Track email even if user doesn't exist
    event_type ENUM('login_success', 'login_failure', 'password_change', 'profile_update', 'unauthorized_access') NOT NULL,
    ip_address VARCHAR(45),
    user_agent TEXT,
    status ENUM('success', 'warning', 'critical') DEFAULT 'success',
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);
