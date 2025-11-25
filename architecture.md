# Contractor Training & Certification Management System - Architecture

## Core Features
1. **User Authentication** - Dual role system (Contractor/Trainer)
2. **Registration Flow** - Document upload with validation
3. **Application Workflow** - Status-based progression system
4. **Test Management** - Multiple-choice questions with auto-grading
5. **Certificate Generation** - PDF generation and download
6. **Dashboards** - Role-specific interfaces

## Technical Architecture

### Data Models
- `User` - Base user with role differentiation
- `ContractorApplication` - Application data with documents
- `TestQuestion` - Question bank for tests  
- `TestResult` - Test completion and scoring
- `Certificate` - Generated certificates
- `Notification` - Status update notifications

### Key Components
1. **Authentication Service** - Login/logout with role management
2. **File Upload Service** - Image and PDF validation/storage
3. **Application Service** - Status workflow management
4. **Test Service** - Question management and scoring
5. **Certificate Service** - PDF generation
6. **Notification Service** - In-app notifications

### Screen Structure
- `LoginScreen` - Authentication entry point
- `ContractorDashboard` - Status tracking, notifications, test access
- `TrainerDashboard` - Application management, test assignment
- `RegistrationScreen` - New contractor registration with uploads
- `TestScreen` - Interactive test interface
- `ApplicationDetailScreen` - Document review for trainers
- `CertificateViewScreen` - Certificate display and download

### File Organization
- `/lib/models/` - Data models
- `/lib/services/` - Business logic and data management
- `/lib/screens/` - UI screens
- `/lib/widgets/` - Reusable components
- `/lib/utils/` - Utilities and constants

### Dependencies Required
- `shared_preferences` - Local storage
- `file_picker` - File selection
- `pdf` - Certificate generation
- `image_picker` - Profile photo capture

## Implementation Priority
1. Data models and services setup
2. Authentication and login flow
3. Registration with file uploads
4. Application workflow and status management
5. Test system with auto-grading
6. Certificate generation
7. Notification system
8. UI polish and responsive design