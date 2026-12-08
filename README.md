# ROAMM – Collaborative Travel Planner

ROAMM is a web-based travel planning application that helps groups organize trips and manage shared expenses. It allows users to create trips, invite members through unique invitation codes, maintain a shared itinerary, and record expenses in one place.

The goal is to simplify group travel coordination and reduce the need to manage trip details across multiple platforms.

## Features

- User registration and login
- Create trips with destination, dates, budget, and description
- Invite members using unique trip codes
- Join existing trips using invitation codes
- Add and view itinerary stops
- Record shared trip expenses
- Split expenses among trip members
- Synchronize trip information using Supabase Realtime

## Technology Stack

- **Frontend:** HTML, CSS, JavaScript
- **Backend:** Supabase
- **Database:** PostgreSQL
- **Authentication:** Supabase Auth
- **Real-time updates:** Supabase Realtime
- **Deployment:** Netlify

## Application Workflow

1. Users create an account or log in.
2. A user creates a trip by entering its basic details.
3. The application generates an invitation code for the trip.
4. Other registered users can join using that code.
5. Trip members can view the shared itinerary and expense records.
6. Changes are stored in Supabase and made available to other members.

## Project Structure

```text
roamm-travel-planner/
│
├── index.html
├── config.js
├── README.md
└── database/
    ├── roamm_phase2_migration.sql
    ├── roamm_quick_demo_rpc.sql
    └── roamm_fix_duplicate_member.sql
```

## Setup Instructions

### Prerequisites

- A Supabase account and project
- A code editor such as Visual Studio Code
- A local development server, such as Live Server

### 1. Clone the repository

```bash
git clone https://github.com/YOUR_USERNAME/roamm-travel-planner.git
cd roamm-travel-planner
```

### 2. Configure Supabase

Create a Supabase project and obtain the project URL and publishable key.

Create a `config.js` file in the project root:

```javascript
const SUPABASE_URL = "YOUR_SUPABASE_PROJECT_URL";
const SUPABASE_PUBLISHABLE_KEY = "YOUR_SUPABASE_PUBLISHABLE_KEY";

const supabaseClient = window.supabase.createClient(
    SUPABASE_URL,
    SUPABASE_PUBLISHABLE_KEY
);
```

### 3. Set up the database

Execute the SQL migration files in the Supabase SQL Editor in the appropriate order. Ensure that the required tables, database functions, and Row Level Security policies are configured.

### 4. Run the application

Open the project in Visual Studio Code and launch `index.html` using Live Server.

## Security

- Authentication is handled by Supabase Auth.
- Database access is controlled through Row Level Security policies.
- The frontend uses the Supabase publishable key.
- Service role keys and database credentials must not be exposed in client-side code.

## Future Improvements

- Destination suggestions and group voting
- Improved itinerary management
- Automated expense settlement
- Trip activity notifications
- Enhanced member and trip management
- Map integration and route planning

## Deployment

The frontend is deployed using Netlify, with Supabase providing authentication, database storage, and real-time functionality.

## Author

Developed as a collaborative travel planning project.

**ROAMM – Every journey is better together.**
