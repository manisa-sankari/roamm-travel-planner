# ROAMM — Collaborative Travel Planning Platform

ROAMM is a web-based collaborative travel planning platform designed to help groups organize trips, coordinate itineraries, manage shared expenses and track budgets in one place.

The application allows users to create trips, invite friends through unique invitation codes, collaborate on travel plans and calculate expense settlements between group members.

## Overview

Planning group trips often involves coordinating destinations, managing schedules, tracking individual contributions and calculating shared expenses across multiple people.

ROAMM brings these activities together in a centralized platform, making group travel planning more organized and transparent.

## Features

### 1. User Authentication
- User registration and login.
- Email-based authentication using Supabase.
- Persistent authentication sessions.
- Individual user profiles.

### 2. Trip Management
- Create trips with names, destinations and travel dates.
- Define an optional trip budget.
- Generate invitation codes.
- Allow other users to join trips using invitation codes.
- View trips and their members.

### 3. Collaborative Itinerary
- Add destinations and planned stops.
- Specify arrival dates and times.
- Include travel modes and additional notes.
- Edit and delete itinerary entries.
- Synchronize itinerary updates between trip members.

### 4. Shared Expense Management
- Record expenses under different categories.
- Track who paid for each expense.
- Divide expenses among trip members.
- Store monetary values using integer paise for accurate calculations.
- Display individual contributions and expense shares.

### 5. Budget Tracking
- Set an overall trip budget.
- Monitor total expenses.
- Calculate remaining balances.
- Identify when spending exceeds the allocated budget.

### 6. Expense Settlement
- Calculate individual balances.
- Identify who owes money and who should receive money.
- Generate settlement suggestions to minimize the number of transactions.
- Validate expense splits before displaying settlement results.

### 7. Real-Time Collaboration
- Supabase Realtime subscriptions for trip updates.
- Synchronization of itinerary, expense and membership changes.
- Shared trip information across multiple user sessions.

## Technology Stack

| Technology | Purpose |
|---|---|
| HTML5 | Application structure |
| CSS3 | Styling and responsive interface |
| JavaScript | Application logic and interactions |
| Supabase | Backend services and authentication |
| PostgreSQL | Database management |
| Supabase Realtime | Live data synchronization |
| Git & GitHub | Version control and source management |
| Render | Application deployment |

## Project Structure

```text
ROAMM/
│
├── index.html       # Main application interface
├── logic.js         # Trip, budget and expense calculations
├── config.js        # Supabase client configuration
├── README.md        # Project documentation
└── TESTING.md       # Testing scenarios and checklist
```

## Application Architecture

ROAMM follows a lightweight client-server architecture.

1. **Frontend:** HTML, CSS and JavaScript provide the user interface and application interactions.
2. **Backend:** Supabase provides authentication, database access and realtime capabilities.
3. **Database:** PostgreSQL stores user profiles, trips, trip members, itinerary stops, expenses and expense splits.
4. **Business Logic:** JavaScript handles trip validation, budget calculations, balance computation and settlement suggestions.
5. **Realtime Layer:** Supabase Realtime enables connected trip members to receive updates.

## Database Components

The application uses the following database tables:

- `profiles` — User profile information.
- `trips` — Trip details and budget information.
- `trip_members` — Relationships between users and trips.
- `trip_stops` — Itinerary destinations and scheduled stops.
- `expenses` — Shared trip expenses.
- `expense_splits` — Individual expense allocations.

The application also uses database RPC functions for operations such as trip creation, joining trips and adding expenses.

## Local Setup

### Prerequisites

- A modern web browser.
- A Supabase project.
- A local development server.
- Git (optional).

### 1. Clone the repository

```bash
git clone YOUR_GITHUB_REPOSITORY_URL
cd ROAMM
```

### 2. Configure Supabase

Create a `config.js` file in the project root:

```javascript
const supabaseClient = supabase.createClient(
    'YOUR_SUPABASE_PROJECT_URL',
    'YOUR_SUPABASE_ANON_KEY'
);
```

Replace the placeholders with your Supabase project URL and public anon/publishable key.

Never expose your Supabase service-role key or secret key in frontend code.

### 3. Configure the database

Set up the required PostgreSQL tables, RPC functions, authentication settings and Row Level Security policies in your Supabase project.

Ensure that the database schema matches the table names, columns and function parameters expected by the application.

### 4. Run the application

Start a local development server from the project directory.

For example, using VS Code Live Server, open `index.html` through the Live Server extension.

Alternatively:

```bash
python -m http.server 8000
```

Open:

```text
http://localhost:8000
```

## Deployment

ROAMM can be hosted as a static website using services such as Render.

For Render Static Site deployment:

- Connect the GitHub repository.
- Select the deployment branch.
- Set the build command to blank.
- Set the publish directory to `.`.
- Deploy the latest commit.

Ensure that `index.html`, `logic.js` and the required `config.js` are available in the published directory.

## Testing

The project includes a testing checklist in `TESTING.md` covering:

- Authentication and session persistence.
- Trip creation and joining.
- Itinerary operations.
- Shared expense management.
- Budget calculations.
- Settlement calculations.
- Realtime synchronization.
- Unauthorized access scenarios.

Testing results should be documented after executing the corresponding scenarios.

## Security Considerations

- Supabase Authentication handles user authentication.
- Database access should be protected through Row Level Security.
- RPC functions should validate user permissions.
- Frontend validation should not be treated as a replacement for backend authorization.
- Service-role credentials must never be exposed in client-side code.

## Future Improvements

Potential enhancements include:

- Interactive maps for itinerary visualization.
- Expense analytics and spending charts.
- Trip discussion and group communication.
- Shared packing checklists.
- Profile customization.
- Enhanced trip and expense management.
- Automated testing and expanded accessibility support.

## Project Objective

ROAMM aims to simplify collaborative travel planning by bringing trip organization, itinerary coordination, expense tracking and financial settlement into a single platform.

The goal is to make group travel easier to organize, manage and enjoy.

---

**ROAMM — Plan together. Travel better.**
