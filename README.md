# EDUEARN Smart Contract

## Overview

**EDUEARN** is a blockchain-based **Learn-to-Earn education platform** that incentivizes learners by rewarding them with tokens for completing courses, passing assessments, and developing skills.
It aligns with **UN SDG 4: Quality Education** by promoting accessible and rewarding lifelong learning.

---

## Features

* **Learner Management**

  * Register learners with personal details, education level, and preferences.
  * Track progress, streaks, reputation, and rewards.

* **Instructor Management**

  * Register and verify instructors.
  * Manage qualifications, specializations, courses, and earnings.

* **Course Management**

  * Create courses with categories, skill levels, objectives, and content hashes (IPFS).
  * Enroll learners with prerequisite checks.
  * Track progress, completion rates, and average scores.

* **Assessment Management**

  * Create quizzes, projects, peer reviews, and practical assessments.
  * Submit and grade assessments.
  * Provide feedback and track attempts.

* **Certificates & Rewards**

  * Issue skill certificates with verification hashes.
  * Calculate and distribute STX rewards based on scores and learning streaks.
  * Allocate 10% instructor earnings from learner rewards.

* **Learning Paths & Groups**

  * Create structured learning paths across multiple courses.
  * Form peer learning groups with shared activities and group rewards.

* **Platform Treasury**

  * Treasury funding and reward distribution management.

---

## Data Structures

* **Learners**: Registry with personal, academic, and performance data.
* **Educational Courses**: Course metadata, prerequisites, and rewards.
* **Course Enrollments**: Track learner progress and completion.
* **Learning Assessments**: Assessment definitions per course.
* **Assessment Submissions**: Stores learner attempts, scores, and feedback.
* **Instructors**: Instructor registry with stats and earnings.
* **Skill Certificates**: Certificates issued upon completion.
* **Learning Paths**: Structured multi-course journeys.
* **Study Groups**: Peer learning groups with reward pools.

---

## Constants

* **Error Codes**: `ERR-NOT-AUTHORIZED`, `ERR-COURSE-NOT-FOUND`, etc.
* **Categories**: Literacy, Numeracy, Digital Skills, Vocational, Entrepreneurship, Health, Finance, Languages.
* **Skill Levels**: Beginner → Expert.
* **Assessment Types**: Quiz, Project, Peer Review, Practical.
* **Rewards**: Base reward, completion bonus, excellence bonus.
* **Time Units**: Blocks per day/week, streak bonus thresholds.

---

## Core Public Functions

* **Learner**

  * `register-learner`
  * `get-learner-info`

* **Instructor**

  * `register-instructor`
  * `verify-instructor`

* **Course**

  * `create-course`
  * `enroll-in-course`
  * `get-course-info`

* **Assessment**

  * `create-assessment`
  * `submit-assessment`
  * `grade-submission`

* **Completion & Rewards**

  * `process-course-completion`
  * `get-certificate-info`
  * `calculate-potential-reward`

* **Statistics**

  * `get-platform-stats`

* **Admin**

  * `fund-treasury`

---

## Reward System

* Rewards scale based on:

  * **Performance**: Higher scores yield multipliers.
  * **Streaks**: Continuous daily activity grants bonuses.
  * **Instructor Share**: 10% of learner reward goes to instructor.

---

## Platform Stats

* Total learners
* Total courses
* Total enrollments
* Total certificates
* Total rewards distributed

---

## Use Cases

* Learners earn STX while building skills.
* Instructors monetize teaching and grow reputation.
* Institutions track educational impact with transparent blockchain data.
* Employers verify learner skills through certificates on-chain.
