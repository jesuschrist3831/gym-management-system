-- Gym Management System database (MySQL 8.0+)
-- MVP scope based on the project's Vision/Personas: members, trainers,
-- memberships, trainer assignments, workout plans, and staff accounts.

CREATE DATABASE IF NOT EXISTS gym_management_system 
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE gym_management_system;

-- 1) Members
CREATE TABLE IF NOT EXISTS members (
  member_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  full_name VARCHAR(120) NOT NULL,
  phone VARCHAR(25) NOT NULL,
  email VARCHAR(160) NULL,
  birth_date DATE NULL,
  gender VARCHAR(30) NULL,
  address VARCHAR(255) NULL,
  notes TEXT NULL,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY uq_members_phone (phone),
  UNIQUE KEY uq_members_email (email),
  KEY idx_members_name (full_name)
) ENGINE=InnoDB;

-- 2) Trainers
CREATE TABLE IF NOT EXISTS trainers (
  trainer_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  full_name VARCHAR(120) NOT NULL,
  phone VARCHAR(25) NOT NULL,
  email VARCHAR(160) NULL,
  specialization VARCHAR(120) NULL,
  notes TEXT NULL,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY uq_trainers_phone (phone),
  UNIQUE KEY uq_trainers_email (email)
) ENGINE=InnoDB;

-- 3) Memberships (one member can have multiple historical membership records)
CREATE TABLE IF NOT EXISTS memberships (
  membership_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  member_id INT UNSIGNED NOT NULL,
  membership_type VARCHAR(80) NOT NULL,
  start_date DATE NOT NULL,
  end_date DATE NOT NULL,
  status ENUM('pending','active','expired','cancelled') NOT NULL DEFAULT 'pending',
  notes VARCHAR(500) NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_memberships_member FOREIGN KEY (member_id)
    REFERENCES members(member_id) ON UPDATE CASCADE ON DELETE RESTRICT,
  KEY idx_memberships_member (member_id),
  KEY idx_memberships_dates_status (end_date, status),
  CONSTRAINT chk_membership_dates CHECK (end_date >= start_date)
) ENGINE=InnoDB;

-- 4) Trainer/member assignment history (supports reassignment over time)
CREATE TABLE IF NOT EXISTS trainer_assignments (
  assignment_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  member_id INT UNSIGNED NOT NULL,
  trainer_id INT UNSIGNED NOT NULL,
  assigned_from DATE NOT NULL,
  assigned_until DATE NULL,
  notes VARCHAR(500) NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_assignment_member FOREIGN KEY (member_id)
    REFERENCES members(member_id) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_assignment_trainer FOREIGN KEY (trainer_id)
    REFERENCES trainers(trainer_id) ON UPDATE CASCADE ON DELETE RESTRICT,
  KEY idx_assignment_member (member_id),
  KEY idx_assignment_trainer (trainer_id),
  CONSTRAINT chk_assignment_dates CHECK (assigned_until IS NULL OR assigned_until >= assigned_from)
) ENGINE=InnoDB;

-- 5) Workout plans: a member may have multiple plans over time
CREATE TABLE IF NOT EXISTS workout_plans (
  workout_plan_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  member_id INT UNSIGNED NOT NULL,
  trainer_id INT UNSIGNED NULL,
  plan_name VARCHAR(120) NOT NULL,
  start_date DATE NULL,
  end_date DATE NULL,
  notes TEXT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_workout_member FOREIGN KEY (member_id)
    REFERENCES members(member_id) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_workout_trainer FOREIGN KEY (trainer_id)
    REFERENCES trainers(trainer_id) ON UPDATE CASCADE ON DELETE SET NULL,
  KEY idx_workout_member (member_id),
  KEY idx_workout_trainer (trainer_id)
) ENGINE=InnoDB;

-- 6) Exercises/items inside a workout plan
CREATE TABLE IF NOT EXISTS workout_plan_items (
  item_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  workout_plan_id INT UNSIGNED NOT NULL,
  exercise_name VARCHAR(120) NOT NULL,
  sets_count TINYINT UNSIGNED NULL,
  reps VARCHAR(40) NULL,
  rest_seconds SMALLINT UNSIGNED NULL,
  display_order SMALLINT UNSIGNED NOT NULL DEFAULT 1,
  notes VARCHAR(500) NULL,
  CONSTRAINT fk_workout_item_plan FOREIGN KEY (workout_plan_id)
    REFERENCES workout_plans(workout_plan_id) ON UPDATE CASCADE ON DELETE CASCADE,
  KEY idx_workout_items_plan_order (workout_plan_id, display_order)
) ENGINE=InnoDB;


-- 7) Staff login accounts (members are not given self-service accounts in MVP)
-- Store password hashes only, never plain-text passwords.
CREATE TABLE IF NOT EXISTS staff_users (
  staff_user_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  full_name VARCHAR(120) NOT NULL,
  username VARCHAR(60) NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  role ENUM('manager','receptionist','trainer') NOT NULL,
  trainer_id INT UNSIGNED NULL,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY uq_staff_username (username),
  CONSTRAINT fk_staff_trainer FOREIGN KEY (trainer_id)
    REFERENCES trainers(trainer_id) ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB;


-- Useful starter queries for checking the database:
-- SELECT * FROM members ORDER BY member_id DESC;
-- SELECT * FROM trainers;
-- SELECT * FROM memberships;
-- SELECT m.full_name, ms.start_date, ms.end_date, ms.status
--   FROM members m JOIN memberships ms ON ms.member_id = m.member_id;
-- SELECT t.full_name AS trainer, m.full_name AS member
--   FROM trainer_assignments a JOIN trainers t ON t.trainer_id=a.trainer_id
--   JOIN members m ON m.member_id=a.member_id WHERE a.assigned_until IS NULL;
