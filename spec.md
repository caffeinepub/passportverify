# PassportVerify

## Current State
Fresh project scaffold -- only base React + Motoko infrastructure exists. No App.tsx, no backend logic, no custom components.

## Requested Changes (Diff)

### Add
- Backend: Passport verification submission system
  - Submit passport application with fields: full name, date of birth, passport number, nationality, issue date, expiry date, place of birth, gender, address
  - Store applications with auto-generated ID, submission timestamp, and status (Pending / Approved / Rejected)
  - Admin functions: list all applications, approve application, reject application (with reason)
  - Public functions: submit application, check status by passport number or application ID
- Frontend:
  - Landing/hero page with trust indicators (security badges, stats, partner logos)
  - Multi-step passport application submission form (3 steps: Personal Info, Passport Details, Review & Submit)
  - Application status lookup page (search by passport number or application ID)
  - Admin dashboard (login-gated): table of all submissions with approve/reject actions and reason input
  - Navigation between sections

### Modify
- Nothing (greenfield)

### Remove
- Nothing

## Implementation Plan
1. Generate Motoko backend with data models (PassportApplication record), CRUD functions, and admin controls
2. Build React frontend:
   - App.tsx with routing (landing, apply, status, admin)
   - HeroSection with stats and call-to-action
   - Multi-step ApplicationForm (3 steps with validation)
   - StatusLookup page
   - AdminDashboard with submission table and approve/reject modals
   - Consistent navigation header
