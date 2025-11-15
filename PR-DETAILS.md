## Description

This PR introduces the `academic-tutoring-coordinator` smart contract to create a decentralized marketplace for academic tutoring services with quality assurance and progress tracking.

## Key Features

### Tutor Management System
- Register tutors with unique identifiers
- Verification system to ensure tutor qualifications
- Subject expertise tracking with proficiency levels (1-10 scale)
- Performance metrics including average ratings and session counts
- Activity status management

### Student Registration & Tracking
- Student registration with unique identifiers
- Session history tracking
- Subject-specific progress monitoring
- Proficiency level assessments

### Session Coordination
- Schedule tutoring sessions between students and tutors
- Verify tutor availability before booking
- Track session status (scheduled, completed, cancelled)
- Record session duration and subject matter
- Allow both parties to cancel scheduled sessions

### Progress Monitoring
- Track student progress per subject
- Record session outcomes and tutor notes
- Monitor proficiency development over time
- Maintain complete learning history

### Quality Assurance
- Student rating system for completed sessions (1-10 scale)
- Aggregate tutor ratings with running averages
- Prevent duplicate ratings
- Track rating counts for statistical significance

### Resource Library
- Verified tutors can contribute educational resources
- Subject-categorized resource organization
- Community rating system for resources
- Track resource contributors and upload timestamps

### Availability Management
- Tutors set availability for specific time slots
- Automatic slot blocking when sessions are booked
- Automatic slot freeing when sessions are cancelled
- Prevent scheduling conflicts

## Technical Implementation

The contract includes:
- **Principal-based mapping** for tutors and students
- **Composite keys** for subject-specific data (tutor expertise, student progress)
- **Unique ID generation** for tutors, students, sessions, and resources
- **Authorization controls** for owner-only functions (verification, proficiency updates)
- **Status management** for session lifecycle
- **Rating calculations** with running averages
- **Data validation** for all inputs

## Contract Functions

**Read-Only Functions:**
- `get-tutor`, `get-tutor-by-id` - Retrieve tutor information
- `get-student`, `get-student-by-id` - Retrieve student information
- `get-tutor-subject` - Get tutor expertise for a subject
- `get-session` - Get session details
- `get-student-progress` - Track learning progress
- `get-resource` - Access educational resources
- `get-tutor-availability` - Check scheduling availability
- `get-total-sessions-completed` - Platform statistics

**Public Functions:**
- `register-tutor` - Onboard new tutors
- `verify-tutor` - Admin verification of credentials
- `add-tutor-subject` - Declare subject expertise
- `register-student` - Onboard new students
- `set-availability` - Manage tutor scheduling
- `schedule-session` - Book tutoring sessions
- `complete-session` - Finalize sessions with notes
- `rate-session` - Provide session feedback
- `update-progress-proficiency` - Admin progress updates
- `add-resource` - Contribute learning materials
- `rate-resource` - Rate educational resources
- `cancel-session` - Cancel scheduled sessions

## Validation & Testing

Contract validated with `clarinet check` - all syntax checks pass successfully.

## Educational Impact

This platform:
- Democratizes access to quality tutoring
- Creates transparent tutor marketplaces
- Enables data-driven learning insights
- Supports diverse educational needs
- Builds trust through verification and ratings
- Fosters knowledge-sharing communities
