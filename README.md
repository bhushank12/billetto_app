# Billetto Voting

A Rails app to browse and vote on upcoming Billetto events, built with Event Sourcing.

---

## Tech stack

- **Rails 8** — framework
- **PostgreSQL** — primary database + event store
- **RailsEventStore** — event sourcing
- **Clerk** — JWT authentication

---

## Features

- Browse upcoming Billetto events
- Upvote or downvote any event (authenticated users only)
- Real-time vote tallies via event-driven read models
- Clerk JWT auth — no session table needed
- JSON API support on all endpoints
- Sync events from Billetto API via rake task

---

## Routes
```GET   /events                          # list upcoming events
GET   /events/:id                      # show event + vote counts
GET   /events/:id.json                 # JSON response
POST  /events/:id/votes?direction=up   # upvote  (auth required)
POST  /events/:id/votes?direction=down # downvote (auth required)
```
---

## Setup

**1. Clone and install**
```bash
git clone <repo-url>
cd billetto_app
bundle install
```

**2. Environment variables**
```env
CLERK_SECRET_KEY=your_clerk_secret_key
CLERK_PUBLISHABLE_KEY=your_clerk_publishable_key
BILLETTO_API_KEY_SECRET=your_billetto_api_key
```

**3. Database**
```bash
rails db:create db:migrate
```

**4. Run**
```bash
rails server
```

---

## Instructions

```bash
rake billetto:ingest   # sync events from Billetto API (run on a schedule)
```
