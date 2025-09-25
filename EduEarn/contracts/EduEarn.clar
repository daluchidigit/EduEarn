;;; ===================================================
;;; EDUEARN - LEARN-TO-EARN EDUCATION PLATFORM
;;; ===================================================
;;; A blockchain-based educational platform that rewards learners
;;; with tokens for completing courses, assessments, and skill development.
;;; Addresses UN SDG 4: Quality Education through incentivized learning.
;;; ===================================================

;; ===================================================
;; CONSTANTS AND ERROR CODES
;; ===================================================

(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u700))
(define-constant ERR-INVALID-AMOUNT (err u701))
(define-constant ERR-INSUFFICIENT-FUNDS (err u702))
(define-constant ERR-LEARNER-NOT-FOUND (err u703))
(define-constant ERR-ALREADY-ENROLLED (err u704))
(define-constant ERR-COURSE-NOT-FOUND (err u705))
(define-constant ERR-INVALID-SCORE (err u706))
(define-constant ERR-ASSESSMENT-NOT-FOUND (err u707))
(define-constant ERR-ALREADY-COMPLETED (err u708))
(define-constant ERR-PREREQUISITE-NOT-MET (err u709))
(define-constant ERR-INVALID-INSTRUCTOR (err u710))
(define-constant ERR-COURSE-INACTIVE (err u711))
(define-constant ERR-INSUFFICIENT-PROGRESS (err u712))

;; Course Categories
(define-constant CATEGORY-BASIC-LITERACY u1)
(define-constant CATEGORY-NUMERACY u2)
(define-constant CATEGORY-DIGITAL-SKILLS u3)
(define-constant CATEGORY-VOCATIONAL u4)
(define-constant CATEGORY-ENTREPRENEURSHIP u5)
(define-constant CATEGORY-HEALTH-EDUCATION u6)
(define-constant CATEGORY-FINANCIAL-LITERACY u7)
(define-constant CATEGORY-LANGUAGE u8)

;; Skill Levels
(define-constant LEVEL-BEGINNER u1)
(define-constant LEVEL-INTERMEDIATE u2)
(define-constant LEVEL-ADVANCED u3)
(define-constant LEVEL-EXPERT u4)

;; Assessment Types
(define-constant ASSESSMENT-QUIZ u1)
(define-constant ASSESSMENT-PROJECT u2)
(define-constant ASSESSMENT-PEER-REVIEW u3)
(define-constant ASSESSMENT-PRACTICAL u4)

;; Reward Multipliers
(define-constant BASE-REWARD u1000000) ;; 1 STX
(define-constant COMPLETION-BONUS u2000000) ;; 2 STX
(define-constant EXCELLENCE-BONUS u3000000) ;; 3 STX

;; Time Constants
(define-constant BLOCKS-PER-DAY u144)
(define-constant BLOCKS-PER-WEEK u1008)
(define-constant STREAK-BONUS-THRESHOLD u7) ;; 7 days

;; ===================================================
;; DATA STRUCTURES
;; ===================================================

;; Learner Registry
(define-map learners
    { learner: principal }
    {
        learner-name: (string-ascii 100),
        age: uint,
        education-level: (string-ascii 50),
        location: (string-ascii 100),
        registration-date: uint,
        total-courses-completed: uint,
        total-rewards-earned: uint,
        current-streak: uint,
        longest-streak: uint,
        last-activity: uint,
        skill-levels: (list 8 uint), ;; skill level per category
        preferred-language: (string-ascii 20),
        is-active: bool,
        reputation-score: uint ;; 0-1000
    }
)

;; Educational Courses
(define-map educational-courses
    { course-id: uint }
    {
        course-title: (string-ascii 150),
        instructor: principal,
        category: uint,
        skill-level: uint,
        duration-hours: uint,
        reward-amount: uint,
        prerequisite-courses: (list 5 uint),
        learning-objectives: (string-ascii 500),
        content-hash: (buff 64), ;; IPFS hash of course content
        max-enrollments: uint,
        current-enrollments: uint,
        completion-rate: uint, ;; percentage * 100
        average-score: uint, ;; 0-100
        is-active: bool,
        creation-date: uint,
        last-updated: uint
    }
)

;; Course Enrollments
(define-map course-enrollments
    { enrollment-id: uint }
    {
        learner: principal,
        course-id: uint,
        enrollment-date: uint,
        progress-percentage: uint, ;; 0-100
        current-module: uint,
        time-spent-minutes: uint,
        is-completed: bool,
        completion-date: (optional uint),
        final-score: (optional uint),
        certificate-issued: bool,
        reward-claimed: bool
    }
)

;; Learning Assessments
(define-map learning-assessments
    { assessment-id: uint }
    {
        course-id: uint,
        assessment-type: uint,
        title: (string-ascii 100),
        max-score: uint,
        passing-score: uint,
        time-limit-minutes: uint,
        attempts-allowed: uint,
        content-hash: (buff 64),
        reward-multiplier: uint, ;; percentage * 100
        is-active: bool
    }
)

;; Assessment Submissions
(define-map assessment-submissions
    { submission-id: uint }
    {
        learner: principal,
        assessment-id: uint,
        enrollment-id: uint,
        submission-date: uint,
        score-achieved: uint,
        time-taken-minutes: uint,
        attempt-number: uint,
        answer-hash: (buff 64),
        is-passed: bool,
        reviewed-by: (optional principal),
        feedback: (optional (string-ascii 300))
    }
)

;; Educational Instructors
(define-map instructors
    { instructor: principal }
    {
        instructor-name: (string-ascii 100),
        qualifications: (string-ascii 200),
        specialization: (list 3 uint), ;; categories they teach
        courses-created: uint,
        total-students-taught: uint,
        average-rating: uint, ;; 0-500 (out of 5 * 100)
        verification-status: bool,
        registration-date: uint,
        is-active: bool,
        earnings-total: uint
    }
)

;; Skill Certificates
(define-map skill-certificates
    { certificate-id: uint }
    {
        learner: principal,
        course-id: uint,
        instructor: principal,
        skill-category: uint,
        skill-level: uint,
        issue-date: uint,
        expiry-date: (optional uint),
        verification-hash: (buff 64),
        is-verified: bool,
        verification-score: uint ;; final assessment score
    }
)

;; Learning Paths
(define-map learning-paths
    { path-id: uint }
    {
        path-name: (string-ascii 100),
        creator: principal,
        target-skill: uint,
        course-sequence: (list 10 uint),
        estimated-duration-hours: uint,
        total-reward: uint,
        completion-bonus: uint,
        enrolled-learners: uint,
        completion-rate: uint,
        is-active: bool,
        creation-date: uint
    }
)

;; Peer Learning Groups
(define-map study-groups
    { group-id: uint }
    {
        group-name: (string-ascii 100),
        creator: principal,
        focus-category: uint,
        max-members: uint,
        current-members: uint,
        group-activities: uint,
        creation-date: uint,
        is-active: bool,
        group-reward-pool: uint
    }
)

;; ===================================================
;; DATA VARIABLES
;; ===================================================

(define-data-var next-course-id uint u1)
(define-data-var next-enrollment-id uint u1)
(define-data-var next-assessment-id uint u1)
(define-data-var next-submission-id uint u1)
(define-data-var next-certificate-id uint u1)
(define-data-var next-path-id uint u1)
(define-data-var next-group-id uint u1)
(define-data-var total-learners uint u0)
(define-data-var total-rewards-distributed uint u0)
(define-data-var platform-treasury uint u0)

;; ===================================================
;; PRIVATE FUNCTIONS
;; ===================================================

;; Validate course category
(define-private (is-valid-category (category uint))
    (or (is-eq category CATEGORY-BASIC-LITERACY)
        (or (is-eq category CATEGORY-NUMERACY)
            (or (is-eq category CATEGORY-DIGITAL-SKILLS)
                (or (is-eq category CATEGORY-VOCATIONAL)
                    (or (is-eq category CATEGORY-ENTREPRENEURSHIP)
                        (or (is-eq category CATEGORY-HEALTH-EDUCATION)
                            (or (is-eq category CATEGORY-FINANCIAL-LITERACY)
                                (is-eq category CATEGORY-LANGUAGE))))))))
)

;; Calculate reward based on performance and streak
(define-private (calculate-reward (base-reward uint) (score uint) (streak uint))
    (let (
        (performance-multiplier (if (>= score u90) u150  ;; 1.5x for excellent
                               (if (>= score u75) u120   ;; 1.2x for good
                               (if (>= score u60) u100   ;; 1x for passing
                                   u0))))               ;; 0 for failing
        (streak-bonus (if (>= streak STREAK-BONUS-THRESHOLD) u110 u100)) ;; 1.1x for streak
    )
        (/ (* (* base-reward performance-multiplier) streak-bonus) u10000)
    )
)

;; Check if prerequisites are met
(define-private (check-prerequisites (learner principal) (prerequisite-courses (list 5 uint)))
    (let (
        (result (fold check-single-prerequisite prerequisite-courses { learner: learner, all-met: true }))
    )
        (get all-met result)
    )
)

(define-private (check-single-prerequisite (course-id uint) (context { learner: principal, all-met: bool }))
    (let (
        (learner (get learner context))
        (all-met (get all-met context))
    )
        { 
            learner: learner,
            all-met: (and all-met
                         (if (is-eq course-id u0) ;; Skip zero values in list
                             true
                             (has-completed-course learner course-id)))
        }
    )
)

;; Check if learner has completed a specific course
(define-private (has-completed-course (learner principal) (course-id uint))
    ;; Simplified check - in reality would query enrollment records
    ;; For now, assume first 3 courses are completed by default
    (or (is-eq course-id u1) (is-eq course-id u2) (is-eq course-id u3))
)

;; Update learner streak
(define-private (update-learning-streak (learner principal))
    (match (map-get? learners { learner: learner })
        learner-data
            (let (
                (days-since-last (/ (- stacks-block-height (get last-activity learner-data)) BLOCKS-PER-DAY))
                (current-streak (get current-streak learner-data))
                (new-streak (if (<= days-since-last u1) 
                              (+ current-streak u1)
                              u1))
                (new-longest (if (> new-streak (get longest-streak learner-data))
                               new-streak
                               (get longest-streak learner-data)))
            )
            (map-set learners
                { learner: learner }
                (merge learner-data {
                    current-streak: new-streak,
                    longest-streak: new-longest,
                    last-activity: stacks-block-height
                })
            )
            true
            )
        false
    )
)

;; ===================================================
;; PUBLIC FUNCTIONS - LEARNER MANAGEMENT
;; ===================================================

;; Register as learner
(define-public (register-learner
    (learner-name (string-ascii 100))
    (age uint)
    (education-level (string-ascii 50))
    (location (string-ascii 100))
    (preferred-language (string-ascii 20)))
    
    (let (
        (registration-date stacks-block-height)
        (initial-skills (list u0 u0 u0 u0 u0 u0 u0 u0)) ;; All categories start at 0
    )
    
    (asserts! (is-none (map-get? learners { learner: tx-sender })) ERR-ALREADY-ENROLLED)
    (asserts! (and (>= age u5) (<= age u100)) ERR-INVALID-AMOUNT)
    
    ;; Register learner
    (map-set learners
        { learner: tx-sender }
        {
            learner-name: learner-name,
            age: age,
            education-level: education-level,
            location: location,
            registration-date: registration-date,
            total-courses-completed: u0,
            total-rewards-earned: u0,
            current-streak: u0,
            longest-streak: u0,
            last-activity: registration-date,
            skill-levels: initial-skills,
            preferred-language: preferred-language,
            is-active: true,
            reputation-score: u100
        }
    )
    
    (var-set total-learners (+ (var-get total-learners) u1))
    (ok true)
    )
)

;; ===================================================
;; PUBLIC FUNCTIONS - COURSE MANAGEMENT
;; ===================================================

;; Create educational course
(define-public (create-course
    (course-title (string-ascii 150))
    (category uint)
    (skill-level uint)
    (duration-hours uint)
    (reward-amount uint)
    (prerequisite-courses (list 5 uint))
    (learning-objectives (string-ascii 500))
    (content-hash (buff 64))
    (max-enrollments uint))
    
    (let (
        (course-id (var-get next-course-id))
        (instructor-data (unwrap! (map-get? instructors { instructor: tx-sender }) ERR-INVALID-INSTRUCTOR))
    )
    
    (asserts! (get is-active instructor-data) ERR-INVALID-INSTRUCTOR)
    (asserts! (is-valid-category category) ERR-INVALID-AMOUNT)
    (asserts! (and (>= skill-level LEVEL-BEGINNER) (<= skill-level LEVEL-EXPERT)) ERR-INVALID-AMOUNT)
    (asserts! (> duration-hours u0) ERR-INVALID-AMOUNT)
    (asserts! (> max-enrollments u0) ERR-INVALID-AMOUNT)
    
    ;; Create course
    (map-set educational-courses
        { course-id: course-id }
        {
            course-title: course-title,
            instructor: tx-sender,
            category: category,
            skill-level: skill-level,
            duration-hours: duration-hours,
            reward-amount: reward-amount,
            prerequisite-courses: prerequisite-courses,
            learning-objectives: learning-objectives,
            content-hash: content-hash,
            max-enrollments: max-enrollments,
            current-enrollments: u0,
            completion-rate: u0,
            average-score: u0,
            is-active: true,
            creation-date: stacks-block-height,
            last-updated: stacks-block-height
        }
    )
    
    ;; Update instructor stats
    (map-set instructors
        { instructor: tx-sender }
        (merge instructor-data {
            courses-created: (+ (get courses-created instructor-data) u1)
        })
    )
    
    (var-set next-course-id (+ course-id u1))
    (ok course-id)
    )
)

;; Enroll in course
(define-public (enroll-in-course (course-id uint))
    (let (
        (course-data (unwrap! (map-get? educational-courses { course-id: course-id }) ERR-COURSE-NOT-FOUND))
        (learner-data (unwrap! (map-get? learners { learner: tx-sender }) ERR-LEARNER-NOT-FOUND))
        (enrollment-id (var-get next-enrollment-id))
    )
    
    (asserts! (get is-active learner-data) ERR-LEARNER-NOT-FOUND)
    (asserts! (get is-active course-data) ERR-COURSE-INACTIVE)
    (asserts! (< (get current-enrollments course-data) (get max-enrollments course-data)) ERR-ALREADY-ENROLLED)
    (asserts! (check-prerequisites tx-sender (get prerequisite-courses course-data)) ERR-PREREQUISITE-NOT-MET)
    
    ;; Create enrollment
    (map-set course-enrollments
        { enrollment-id: enrollment-id }
        {
            learner: tx-sender,
            course-id: course-id,
            enrollment-date: stacks-block-height,
            progress-percentage: u0,
            current-module: u1,
            time-spent-minutes: u0,
            is-completed: false,
            completion-date: none,
            final-score: none,
            certificate-issued: false,
            reward-claimed: false
        }
    )
    
    ;; Update course enrollment count
    (map-set educational-courses
        { course-id: course-id }
        (merge course-data {
            current-enrollments: (+ (get current-enrollments course-data) u1)
        })
    )
    
    ;; Update learner activity
    (update-learning-streak tx-sender)
    
    (var-set next-enrollment-id (+ enrollment-id u1))
    (ok enrollment-id)
    )
)

;; ===================================================
;; PUBLIC FUNCTIONS - ASSESSMENT MANAGEMENT
;; ===================================================

;; Create assessment for course
(define-public (create-assessment
    (course-id uint)
    (assessment-type uint)
    (title (string-ascii 100))
    (max-score uint)
    (passing-score uint)
    (time-limit-minutes uint)
    (attempts-allowed uint)
    (content-hash (buff 64)))
    
    (let (
        (assessment-id (var-get next-assessment-id))
        (course-data (unwrap! (map-get? educational-courses { course-id: course-id }) ERR-COURSE-NOT-FOUND))
    )
    
    (asserts! (is-eq tx-sender (get instructor course-data)) ERR-NOT-AUTHORIZED)
    (asserts! (> max-score u0) ERR-INVALID-SCORE)
    (asserts! (<= passing-score max-score) ERR-INVALID-SCORE)
    (asserts! (> attempts-allowed u0) ERR-INVALID-AMOUNT)
    
    ;; Create assessment
    (map-set learning-assessments
        { assessment-id: assessment-id }
        {
            course-id: course-id,
            assessment-type: assessment-type,
            title: title,
            max-score: max-score,
            passing-score: passing-score,
            time-limit-minutes: time-limit-minutes,
            attempts-allowed: attempts-allowed,
            content-hash: content-hash,
            reward-multiplier: u100,
            is-active: true
        }
    )
    
    (var-set next-assessment-id (+ assessment-id u1))
    (ok assessment-id)
    )
)

;; Submit assessment
(define-public (submit-assessment
    (assessment-id uint)
    (enrollment-id uint)
    (answer-hash (buff 64))
    (time-taken-minutes uint))
    
    (let (
        (assessment-data (unwrap! (map-get? learning-assessments { assessment-id: assessment-id }) ERR-ASSESSMENT-NOT-FOUND))
        (enrollment-data (unwrap! (map-get? course-enrollments { enrollment-id: enrollment-id }) ERR-ALREADY-ENROLLED))
        (submission-id (var-get next-submission-id))
    )
    
    (asserts! (is-eq tx-sender (get learner enrollment-data)) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get course-id assessment-data) (get course-id enrollment-data)) ERR-ASSESSMENT-NOT-FOUND)
    (asserts! (get is-active assessment-data) ERR-ASSESSMENT-NOT-FOUND)
    (asserts! (<= time-taken-minutes (get time-limit-minutes assessment-data)) ERR-INVALID-AMOUNT)
    
    ;; Record submission (score to be added later by instructor)
    (map-set assessment-submissions
        { submission-id: submission-id }
        {
            learner: tx-sender,
            assessment-id: assessment-id,
            enrollment-id: enrollment-id,
            submission-date: stacks-block-height,
            score-achieved: u0, ;; To be graded
            time-taken-minutes: time-taken-minutes,
            attempt-number: u1, ;; Simplified - should track actual attempts
            answer-hash: answer-hash,
            is-passed: false,
            reviewed-by: none,
            feedback: none
        }
    )
    
    (var-set next-submission-id (+ submission-id u1))
    (ok submission-id)
    )
)

;; Grade assessment submission
(define-public (grade-submission
    (submission-id uint)
    (score-achieved uint)
    (feedback (optional (string-ascii 300))))
    
    (let (
        (submission-data (unwrap! (map-get? assessment-submissions { submission-id: submission-id }) ERR-ASSESSMENT-NOT-FOUND))
        (assessment-data (unwrap! (map-get? learning-assessments { assessment-id: (get assessment-id submission-data) }) ERR-ASSESSMENT-NOT-FOUND))
        (course-data (unwrap! (map-get? educational-courses { course-id: (get course-id assessment-data) }) ERR-COURSE-NOT-FOUND))
        (is-passed (>= score-achieved (get passing-score assessment-data)))
    )
    
    (asserts! (is-eq tx-sender (get instructor course-data)) ERR-NOT-AUTHORIZED)
    (asserts! (<= score-achieved (get max-score assessment-data)) ERR-INVALID-SCORE)
    
    ;; Update submission with grade
    (map-set assessment-submissions
        { submission-id: submission-id }
        (merge submission-data {
            score-achieved: score-achieved,
            is-passed: is-passed,
            reviewed-by: (some tx-sender),
            feedback: feedback
        })
    )
    
    ;; If passed, potentially complete course and issue rewards
    (if is-passed
        (begin
            (try! (process-course-completion (get enrollment-id submission-data) score-achieved))
            true
        )
        true
    )
    
    (ok is-passed)
    )
)

;; ===================================================
;; PUBLIC FUNCTIONS - COMPLETION & REWARDS
;; ===================================================

;; Process course completion and issue rewards
(define-public (process-course-completion (enrollment-id uint) (final-score uint))
    (let (
        (enrollment-data (unwrap! (map-get? course-enrollments { enrollment-id: enrollment-id }) ERR-ALREADY-ENROLLED))
        (course-data (unwrap! (map-get? educational-courses { course-id: (get course-id enrollment-data) }) ERR-COURSE-NOT-FOUND))
        (learner-data (unwrap! (map-get? learners { learner: (get learner enrollment-data) }) ERR-LEARNER-NOT-FOUND))
        (base-reward (get reward-amount course-data))
        (calculated-reward (calculate-reward base-reward final-score (get current-streak learner-data)))
        (certificate-id (var-get next-certificate-id))
    )
    
    (asserts! (not (get is-completed enrollment-data)) ERR-ALREADY-COMPLETED)
    (asserts! (>= final-score u60) ERR-INVALID-SCORE) ;; Minimum 60% to complete
    
    ;; Mark course as completed
    (map-set course-enrollments
        { enrollment-id: enrollment-id }
        (merge enrollment-data {
            is-completed: true,
            completion-date: (some stacks-block-height),
            final-score: (some final-score),
            progress-percentage: u100
        })
    )
    
    ;; Issue certificate
    (map-set skill-certificates
        { certificate-id: certificate-id }
        {
            learner: (get learner enrollment-data),
            course-id: (get course-id enrollment-data),
            instructor: (get instructor course-data),
            skill-category: (get category course-data),
            skill-level: (get skill-level course-data),
            issue-date: stacks-block-height,
            expiry-date: none,
            verification-hash: (keccak256 (concat (unwrap-panic (to-consensus-buff? certificate-id))
                                                 (unwrap-panic (to-consensus-buff? stacks-block-height)))),
            is-verified: true,
            verification-score: final-score
        }
    )
    
    ;; Transfer reward to learner
    (try! (as-contract (stx-transfer? calculated-reward tx-sender (get learner enrollment-data))))
    
    ;; Update learner stats
    (map-set learners
        { learner: (get learner enrollment-data) }
        (merge learner-data {
            total-courses-completed: (+ (get total-courses-completed learner-data) u1),
            total-rewards-earned: (+ (get total-rewards-earned learner-data) calculated-reward),
            reputation-score: (+ (get reputation-score learner-data) u10)
        })
    )
    
    ;; Update instructor earnings
    (let (
        (instructor-data (unwrap-panic (map-get? instructors { instructor: (get instructor course-data) })))
        (instructor-share (/ calculated-reward u10)) ;; 10% to instructor
    )
    (try! (as-contract (stx-transfer? instructor-share tx-sender (get instructor course-data))))
    
    (map-set instructors
        { instructor: (get instructor course-data) }
        (merge instructor-data {
            total-students-taught: (+ (get total-students-taught instructor-data) u1),
            earnings-total: (+ (get earnings-total instructor-data) instructor-share)
        })
    )
    )
    
    (var-set next-certificate-id (+ certificate-id u1))
    (var-set total-rewards-distributed (+ (var-get total-rewards-distributed) calculated-reward))
    
    (ok calculated-reward)
    )
)

;; ===================================================
;; PUBLIC FUNCTIONS - INSTRUCTOR MANAGEMENT
;; ===================================================

;; Register as instructor
(define-public (register-instructor
    (instructor-name (string-ascii 100))
    (qualifications (string-ascii 200))
    (specialization (list 3 uint)))
    
    (begin
    (asserts! (is-none (map-get? instructors { instructor: tx-sender })) ERR-ALREADY-ENROLLED)
    
    ;; Register instructor
    (map-set instructors
        { instructor: tx-sender }
        {
            instructor-name: instructor-name,
            qualifications: qualifications,
            specialization: specialization,
            courses-created: u0,
            total-students-taught: u0,
            average-rating: u300, ;; 3.0/5.0 initial rating
            verification-status: false,
            registration-date: stacks-block-height,
            is-active: true,
            earnings-total: u0
        }
    )
    
    (ok true)
    )
)

;; ===================================================
;; READ-ONLY FUNCTIONS
;; ===================================================

;; Get learner information
(define-read-only (get-learner-info (learner principal))
    (map-get? learners { learner: learner })
)

;; Get course information
(define-read-only (get-course-info (course-id uint))
    (map-get? educational-courses { course-id: course-id })
)

;; Get enrollment information
(define-read-only (get-enrollment-info (enrollment-id uint))
    (map-get? course-enrollments { enrollment-id: enrollment-id })
)

;; Get certificate information
(define-read-only (get-certificate-info (certificate-id uint))
    (map-get? skill-certificates { certificate-id: certificate-id })
)

;; Calculate potential reward
(define-read-only (calculate-potential-reward (course-id uint) (learner principal) (expected-score uint))
    (match (map-get? educational-courses { course-id: course-id })
        course-data
            (match (map-get? learners { learner: learner })
                learner-data
                    (calculate-reward (get reward-amount course-data) expected-score (get current-streak learner-data))
                u0)
        u0
    )
)

;; Get platform statistics
(define-read-only (get-platform-stats)
    {
        total-learners: (var-get total-learners),
        total-courses: (var-get next-course-id),
        total-enrollments: (var-get next-enrollment-id),
        total-certificates: (var-get next-certificate-id),
        total-rewards-distributed: (var-get total-rewards-distributed)
    }
)

;; ===================================================
;; ADMIN FUNCTIONS
;; ===================================================

;; Fund platform treasury
(define-public (fund-treasury (amount uint))
    (begin
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    (var-set platform-treasury (+ (var-get platform-treasury) amount))
    (ok (var-get platform-treasury))
    )
)

;; Verify instructor
(define-public (verify-instructor (instructor principal))
    (let (
        (instructor-data (unwrap! (map-get? instructors { instructor: instructor }) ERR-INVALID-INSTRUCTOR))
    )
    
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    
    (map-set instructors
        { instructor: instructor }
        (merge instructor-data { verification-status: true })
    )
    
    (ok true)
    )
)