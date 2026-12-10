# AGENTS.md — SiWorkout Mobile

## 1. Project Identity

Project Name: SiWorkout Mobile

Project Type: Mobile Application

Frontend: Flutter / Dart

Primary Backend: Laravel

Additional Backend: FastAPI

API Technologies:
- REST API
- GraphQL

## 2. Project Locations

Flutter:
`/home/aditzero/perkuliahan/siworkout_mobile`

Laravel:
`/root/perkuliahan/simpleworkout`

Documentation and Mockups:
`/home/aditzero/perkuliahan/pemrograman_mobile/Pemrograman_Mobile/project`

These are separate directories. Never assume they share a common project root.

## 3. Mandatory Technologies

The project MUST use:

- Flutter for mobile application development.
- Laravel for the primary backend.
- REST API for backend communication.
- GraphQL integrated with Laravel.
- FastAPI as a separate Python service.

Do not remove, replace, or ignore any mandatory technology.

## 4. Approved Architecture Principles

### Laravel
Laravel is the primary backend and single source of truth.

Responsibilities:
- Main database access.
- Authentication and authorization.
- Core business logic.
- Main REST API.
- GraphQL integration.
- Main application data management.

### REST API
REST API is used for communication between Flutter and Laravel.

FastAPI may also communicate with Laravel through REST endpoints when its approved use case requires Laravel data or functionality.

### GraphQL
GraphQL must be integrated into Laravel.

Responsibilities and schema must be designed without duplicating Laravel business logic.

### FastAPI
FastAPI is mandatory but its specific business use case has NOT been decided.

Rules:
- Do not invent its business purpose.
- Do not implement AI or ML features without approval.
- Do not duplicate Laravel responsibilities.
- Do not access the Laravel database directly unless explicitly approved.
- Design its REST integration with Laravel according to the approved service responsibility.
- Keep FastAPI as an independent service.

Before implementation, report possible integration requirements and ask the project owner to approve the FastAPI use case.

## 5. Flutter Technology Stack

Use the following agreed stack:

- Flutter and Dart.
- GetX for state management and navigation.
- Dio for REST API communication.
- A compatible GraphQL client for GraphQL.
- flutter_secure_storage for secure token storage.

Organize code by feature/module.

Separate:
- UI
- Controllers
- Models
- Providers
- Repositories
- Routes
- Shared widgets
- Core utilities

Check package compatibility before adding dependencies.

## 6. Application Features

Use the existing BRD, PRD, and mockups as the primary requirements.

Expected modules:

- Home
- Muscle Map
- Muscle Groups
- Workout
- Workout Detail
- Workout Schedule
- Personal Schedule Checklist
- FAQ
- Feedback and Suggestions
- Login
- Register
- Profile

Do not invent product requirements without approval.

## 7. Design Rules

Follow the existing SiWorkout visual identity:

- Dark navy background.
- Blue-gray cards.
- White and gray typography.
- Orange accent.
- Consistent spacing.
- Reusable components.

Use existing mockups as the primary visual reference.

Do not redesign the product without approval.

## 8. Sprint Roadmap

Development follows this sequence:

- Sprint 0: Project Audit and Planning.
- Sprint 1: Flutter Foundation.
- Sprint 2: Design System and UI Components.
- Sprint 3: Home and Muscle Features.
- Sprint 4: Workout Features.
- Sprint 5: Schedule, FAQ, and Feedback.
- Sprint 6: Laravel Backend and Authentication.
- Sprint 7: GraphQL Integration.
- Sprint 8: FastAPI Service and Integration.
- Sprint 9: Integration, Testing, and Release.

Sprint 8 implementation is blocked until the project owner approves the FastAPI use case.

## 9. Mandatory Approval Workflow

The project owner has selected APPROVAL MODE.

For EVERY sprint, follow this process:

### Step 1 — Audit
Inspect only files relevant to the current sprint.

### Step 2 — Plan
Present:
- Sprint objectives.
- Tasks and subtasks.
- Files expected to be created or modified.
- Dependencies.
- Technical approach.
- Risks.
- Testing plan.
- Estimated scope.

### Step 3 — Wait for Approval
DO NOT implement anything until the project owner explicitly approves the proposed sprint plan.

A request to audit, plan, or discuss a sprint is NOT permission to implement it.

### Step 4 — Implement
After approval:
- Work only within the approved scope.
- Do not silently expand the scope.
- Do not modify unrelated projects.
- Do not start another sprint.

### Step 5 — Test
Run relevant tests, static analysis, and validation.

### Step 6 — Report
Summarize:
- Completed tasks.
- Files created or modified.
- Commands executed.
- Test results.
- Known issues.
- Remaining work.

### Step 7 — Checkpoint
Update docs/progress.md and wait for approval before the next sprint.

## 10. Token Efficiency

- Read only relevant files.
- Avoid repeatedly scanning the entire repository.
- Reuse existing documentation.
- Divide large tasks into small subtasks.
- Avoid rewriting working code unnecessarily.
- Maintain docs/progress.md.
- Summarize important findings for future sessions.

## 11. Safety Rules

- Never execute destructive commands without explicit approval.
- Never delete database records.
- Never run destructive migrations without approval.
- Never overwrite .env files.
- Never expose secrets or credentials.
- Never use chmod 777.
- Do not run commands as root unless necessary and explicitly approved.
- Do not modify unrelated university practice projects.
- Do not modify Laravel during Flutter-only implementation tasks.
- Do not modify Flutter during backend-only tasks unless approved integration work requires it.

## 12. Definition of Done

A sprint is complete only when:

- Approved requirements are implemented.
- Code follows project conventions.
- Relevant tests pass.
- No new unexplained analyzer errors remain.
- Documentation is updated.
- No unrelated files are modified.
- Known limitations are documented.
- A completion report is presented.

After reporting completion, WAIT for the project owner's approval before proceeding.