;; Academic Tutoring Coordinator
;; Manages tutor verification, student-tutor matching, and progress tracking

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-input (err u104))
(define-constant err-not-verified (err u105))
(define-constant err-session-conflict (err u106))

;; Session status
(define-constant status-scheduled u1)
(define-constant status-completed u2)
(define-constant status-cancelled u3)

;; Data Variables
(define-data-var next-tutor-id uint u1)
(define-data-var next-student-id uint u1)
(define-data-var next-session-id uint u1)
(define-data-var next-resource-id uint u1)
(define-data-var total-sessions-completed uint u0)

;; Data Maps
(define-map tutors
  principal
  {
    tutor-id: uint,
    name: (string-ascii 50),
    verified: bool,
    total-sessions: uint,
    average-rating: uint,
    rating-count: uint,
    registration-block: uint,
    active: bool
  }
)

(define-map tutor-ids
  uint
  principal
)

(define-map tutor-subjects
  { tutor: principal, subject: (string-ascii 30) }
  {
    proficiency-level: uint,
    sessions-taught: uint,
    added-block: uint
  }
)

(define-map students
  principal
  {
    student-id: uint,
    name: (string-ascii 50),
    total-sessions: uint,
    registration-block: uint,
    active: bool
  }
)

(define-map student-ids
  uint
  principal
)

(define-map tutoring-sessions
  uint
  {
    session-id: uint,
    tutor: principal,
    student: principal,
    subject: (string-ascii 30),
    scheduled-time: uint,
    duration: uint,
    status: uint,
    rating: uint,
    progress-notes: (string-ascii 200),
    created-block: uint
  }
)

(define-map student-progress
  { student: principal, subject: (string-ascii 30) }
  {
    sessions-completed: uint,
    last-session: uint,
    proficiency-level: uint,
    notes: (string-ascii 200)
  }
)

(define-map educational-resources
  uint
  {
    resource-id: uint,
    title: (string-ascii 100),
    subject: (string-ascii 30),
    contributor: principal,
    rating: uint,
    rating-count: uint,
    uploaded-block: uint
  }
)

(define-map tutor-availability
  { tutor: principal, time-slot: uint }
  bool
)

;; Read-only functions
(define-read-only (get-tutor (tutor principal))
  (map-get? tutors tutor)
)

(define-read-only (get-tutor-by-id (id uint))
  (match (map-get? tutor-ids id)
    tutor-principal (map-get? tutors tutor-principal)
    none
  )
)

(define-read-only (get-student (student principal))
  (map-get? students student)
)

(define-read-only (get-student-by-id (id uint))
  (match (map-get? student-ids id)
    student-principal (map-get? students student-principal)
    none
  )
)

(define-read-only (get-tutor-subject (tutor principal) (subject (string-ascii 30)))
  (map-get? tutor-subjects { tutor: tutor, subject: subject })
)

(define-read-only (get-session (session-id uint))
  (map-get? tutoring-sessions session-id)
)

(define-read-only (get-student-progress (student principal) (subject (string-ascii 30)))
  (map-get? student-progress { student: student, subject: subject })
)

(define-read-only (get-resource (resource-id uint))
  (map-get? educational-resources resource-id)
)

(define-read-only (get-tutor-availability (tutor principal) (time-slot uint))
  (ok (default-to false (map-get? tutor-availability { tutor: tutor, time-slot: time-slot })))
)

(define-read-only (get-total-sessions-completed)
  (ok (var-get total-sessions-completed))
)

;; Public functions

;; Register as a tutor
(define-public (register-tutor (name (string-ascii 50)))
  (let
    (
      (tutor-id (var-get next-tutor-id))
      (tutor tx-sender)
    )
    (asserts! (is-none (map-get? tutors tutor)) err-already-exists)
    (map-set tutors
      tutor
      {
        tutor-id: tutor-id,
        name: name,
        verified: false,
        total-sessions: u0,
        average-rating: u0,
        rating-count: u0,
        registration-block: stacks-block-height,
        active: true
      }
    )
    (map-set tutor-ids tutor-id tutor)
    (var-set next-tutor-id (+ tutor-id u1))
    (ok tutor-id)
  )
)

;; Verify a tutor
(define-public (verify-tutor (tutor principal))
  (let
    (
      (tutor-data (unwrap! (map-get? tutors tutor) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set tutors
      tutor
      (merge tutor-data { verified: true })
    )
    (ok true)
  )
)

;; Add subject expertise for a tutor
(define-public (add-tutor-subject (subject (string-ascii 30)) (proficiency-level uint))
  (let
    (
      (tutor tx-sender)
      (tutor-data (unwrap! (map-get? tutors tutor) err-not-found))
    )
    (asserts! (get verified tutor-data) err-not-verified)
    (asserts! (<= proficiency-level u10) err-invalid-input)
    (asserts! (> proficiency-level u0) err-invalid-input)
    (map-set tutor-subjects
      { tutor: tutor, subject: subject }
      {
        proficiency-level: proficiency-level,
        sessions-taught: u0,
        added-block: stacks-block-height
      }
    )
    (ok true)
  )
)

;; Register as a student
(define-public (register-student (name (string-ascii 50)))
  (let
    (
      (student-id (var-get next-student-id))
      (student tx-sender)
    )
    (asserts! (is-none (map-get? students student)) err-already-exists)
    (map-set students
      student
      {
        student-id: student-id,
        name: name,
        total-sessions: u0,
        registration-block: stacks-block-height,
        active: true
      }
    )
    (map-set student-ids student-id student)
    (var-set next-student-id (+ student-id u1))
    (ok student-id)
  )
)

;; Set tutor availability
(define-public (set-availability (time-slot uint) (available bool))
  (let
    (
      (tutor tx-sender)
      (tutor-data (unwrap! (map-get? tutors tutor) err-not-found))
    )
    (asserts! (get verified tutor-data) err-not-verified)
    (map-set tutor-availability
      { tutor: tutor, time-slot: time-slot }
      available
    )
    (ok true)
  )
)

;; Schedule a tutoring session
(define-public (schedule-session (tutor principal) (subject (string-ascii 30)) (scheduled-time uint) (duration uint))
  (let
    (
      (session-id (var-get next-session-id))
      (student tx-sender)
      (tutor-data (unwrap! (map-get? tutors tutor) err-not-found))
      (student-data (unwrap! (map-get? students student) err-not-found))
      (tutor-subject-data (unwrap! (map-get? tutor-subjects { tutor: tutor, subject: subject }) err-not-found))
      (availability (default-to false (map-get? tutor-availability { tutor: tutor, time-slot: scheduled-time })))
    )
    (asserts! (get verified tutor-data) err-not-verified)
    (asserts! (get active tutor-data) err-unauthorized)
    (asserts! (get active student-data) err-unauthorized)
    (asserts! availability err-session-conflict)
    (asserts! (> duration u0) err-invalid-input)
    
    (map-set tutoring-sessions
      session-id
      {
        session-id: session-id,
        tutor: tutor,
        student: student,
        subject: subject,
        scheduled-time: scheduled-time,
        duration: duration,
        status: status-scheduled,
        rating: u0,
        progress-notes: "",
        created-block: stacks-block-height
      }
    )
    
    ;; Mark time slot as unavailable
    (map-set tutor-availability { tutor: tutor, time-slot: scheduled-time } false)
    
    (var-set next-session-id (+ session-id u1))
    (ok session-id)
  )
)

;; Complete a session
(define-public (complete-session (session-id uint) (progress-notes (string-ascii 200)))
  (let
    (
      (session-data (unwrap! (map-get? tutoring-sessions session-id) err-not-found))
      (tutor (get tutor session-data))
      (student (get student session-data))
      (subject (get subject session-data))
      (tutor-data (unwrap! (map-get? tutors tutor) err-not-found))
      (student-data (unwrap! (map-get? students student) err-not-found))
      (tutor-subject-data (unwrap! (map-get? tutor-subjects { tutor: tutor, subject: subject }) err-not-found))
      (progress-data (default-to 
        { sessions-completed: u0, last-session: u0, proficiency-level: u0, notes: "" }
        (map-get? student-progress { student: student, subject: subject })
      ))
    )
    (asserts! (is-eq tx-sender tutor) err-unauthorized)
    (asserts! (is-eq (get status session-data) status-scheduled) err-unauthorized)
    
    ;; Update session
    (map-set tutoring-sessions
      session-id
      (merge session-data { status: status-completed, progress-notes: progress-notes })
    )
    
    ;; Update tutor stats
    (map-set tutors
      tutor
      (merge tutor-data { total-sessions: (+ (get total-sessions tutor-data) u1) })
    )
    
    ;; Update student stats
    (map-set students
      student
      (merge student-data { total-sessions: (+ (get total-sessions student-data) u1) })
    )
    
    ;; Update tutor subject stats
    (map-set tutor-subjects
      { tutor: tutor, subject: subject }
      (merge tutor-subject-data { sessions-taught: (+ (get sessions-taught tutor-subject-data) u1) })
    )
    
    ;; Update student progress
    (map-set student-progress
      { student: student, subject: subject }
      (merge progress-data {
        sessions-completed: (+ (get sessions-completed progress-data) u1),
        last-session: session-id,
        notes: progress-notes
      })
    )
    
    (var-set total-sessions-completed (+ (var-get total-sessions-completed) u1))
    (ok true)
  )
)

;; Rate a completed session
(define-public (rate-session (session-id uint) (rating uint))
  (let
    (
      (session-data (unwrap! (map-get? tutoring-sessions session-id) err-not-found))
      (student tx-sender)
      (tutor (get tutor session-data))
      (tutor-data (unwrap! (map-get? tutors tutor) err-not-found))
      (current-total-rating (* (get average-rating tutor-data) (get rating-count tutor-data)))
      (new-rating-count (+ (get rating-count tutor-data) u1))
      (new-average-rating (/ (+ current-total-rating rating) new-rating-count))
    )
    (asserts! (is-eq student (get student session-data)) err-unauthorized)
    (asserts! (is-eq (get status session-data) status-completed) err-unauthorized)
    (asserts! (is-eq (get rating session-data) u0) err-already-exists)
    (asserts! (<= rating u10) err-invalid-input)
    (asserts! (> rating u0) err-invalid-input)
    
    ;; Update session rating
    (map-set tutoring-sessions
      session-id
      (merge session-data { rating: rating })
    )
    
    ;; Update tutor rating
    (map-set tutors
      tutor
      (merge tutor-data {
        average-rating: new-average-rating,
        rating-count: new-rating-count
      })
    )
    
    (ok true)
  )
)

;; Update student progress proficiency
(define-public (update-progress-proficiency (student principal) (subject (string-ascii 30)) (proficiency-level uint))
  (let
    (
      (progress-data (unwrap! (map-get? student-progress { student: student, subject: subject }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= proficiency-level u10) err-invalid-input)
    (map-set student-progress
      { student: student, subject: subject }
      (merge progress-data { proficiency-level: proficiency-level })
    )
    (ok true)
  )
)

;; Add educational resource
(define-public (add-resource (title (string-ascii 100)) (subject (string-ascii 30)))
  (let
    (
      (resource-id (var-get next-resource-id))
      (contributor tx-sender)
      (tutor-data (unwrap! (map-get? tutors contributor) err-not-found))
    )
    (asserts! (get verified tutor-data) err-not-verified)
    (map-set educational-resources
      resource-id
      {
        resource-id: resource-id,
        title: title,
        subject: subject,
        contributor: contributor,
        rating: u0,
        rating-count: u0,
        uploaded-block: stacks-block-height
      }
    )
    (var-set next-resource-id (+ resource-id u1))
    (ok resource-id)
  )
)

;; Rate a resource
(define-public (rate-resource (resource-id uint) (rating uint))
  (let
    (
      (resource-data (unwrap! (map-get? educational-resources resource-id) err-not-found))
      (current-total-rating (* (get rating resource-data) (get rating-count resource-data)))
      (new-rating-count (+ (get rating-count resource-data) u1))
      (new-average-rating (/ (+ current-total-rating rating) new-rating-count))
    )
    (asserts! (<= rating u10) err-invalid-input)
    (asserts! (> rating u0) err-invalid-input)
    (map-set educational-resources
      resource-id
      (merge resource-data {
        rating: new-average-rating,
        rating-count: new-rating-count
      })
    )
    (ok true)
  )
)

;; Cancel a session
(define-public (cancel-session (session-id uint))
  (let
    (
      (session-data (unwrap! (map-get? tutoring-sessions session-id) err-not-found))
      (tutor (get tutor session-data))
      (student (get student session-data))
    )
    (asserts! (or (is-eq tx-sender tutor) (is-eq tx-sender student)) err-unauthorized)
    (asserts! (is-eq (get status session-data) status-scheduled) err-unauthorized)
    
    ;; Update session status
    (map-set tutoring-sessions
      session-id
      (merge session-data { status: status-cancelled })
    )
    
    ;; Free up the time slot
    (map-set tutor-availability 
      { tutor: tutor, time-slot: (get scheduled-time session-data) }
      true
    )
    
    (ok true)
  )
)

