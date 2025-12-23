# README

This README would normally document whatever steps are necessary to get the
application up and running.

Things you may want to cover:

* Ruby version
 ruby-3.1.0
``
* Database creation
  SQLITE

# School Management Application

## Project Overview
This application allows for the creation and management of schools, courses, batches, and students with different user types including Admin, School Admin, and Student. Each user type has specific permissions to ensure secure and flexible management of educational organizations.

## User Roles & Responsibilities

### Admin
- Full control over the system
- Can create schools and SchoolAdmins

### SchoolAdmin
- Update school information
- Create courses
- Create batches
- Add students to batches
- Approve or deny student enrolment requests

### Student
- Request enrolment in a batch
- View classmates and their progress within the same batch

## Features
- School creation and management
- Course creation and management
- Batch creation and management
- Student enrolment and batch assignment
- Role-based access control
- Optional: API access for all functionalities
