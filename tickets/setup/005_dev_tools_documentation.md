# Ticket: Setup - Development Tools & Documentation

**ID:** SETUP-005  
**Feature:** Project Foundation  
**Priority:** High (improves developer experience)  
**Story Points:** 2  
**Depends On:** SETUP-001, SETUP-002, SETUP-003, SETUP-004  
**Status:** Not Started

---

## Description

Complete the development environment by adding npm scripts, environment variable validation, hot reload verification, and comprehensive setup documentation. This is the final setup ticket that confirms all pieces work together.

---

## Acceptance Criteria

### Root Package Scripts

- [ ] Root `package.json` created with monorepo scripts
- [ ] `npm run dev:frontend` - starts frontend only
- [ ] `npm run dev:backend` - starts backend only
- [ ] `npm run dev` - starts both frontend and backend (in parallel or sequential)
- [ ] `npm run build` - builds both frontend and backend
- [ ] `npm run lint` - lints both frontend and backend
- [ ] `npm run format` - formats code in both packages

### Environment Validation

- [ ] `.env.example` updated with all variables from both frontend and backend
- [ ] `.env` file created from `.env.example` template
- [ ] Environment variables loaded correctly in both apps
- [ ] Validation that required variables are set

### Hot Reload Verification

- [ ] Frontend hot reload works:
  - [ ] Change a `.svelte` file, page reloads automatically
  - [ ] Change CSS, styles reload without full page refresh
  - [ ] Change TypeScript, recompiled without restart
- [ ] Backend hot reload works:
  - [ ] Change a `.ts` file, server restarts automatically
  - [ ] No manual restart needed during development

### Documentation

- [ ] Root README.md updated with:
  - [ ] Project overview and purpose
  - [ ] Tech stack summary
  - [ ] Quick start guide (npm run dev)
  - [ ] Folder structure explanation
  - [ ] Link to detailed setup docs
- [ ] Architecture diagram created (text or ASCII)
- [ ] Each package (frontend/backend) has its own README
- [ ] Contributing guidelines (optional but recommended)

### API Documentation Preparation

- [ ] API_DESIGN.md files moved to backend/ for easy reference
- [ ] Endpoint list available for development
- [ ] Database schema documented and available

### Final Validation

- [ ] Both frontend and backend run without errors
- [ ] Frontend can make requests to backend (with test route)
- [ ] Database connection works from backend
- [ ] No TypeScript errors in either project
- [ ] ESLint passes in both projects

---

## Root package.json Template

```json
{
  "name": "upuli2",
  "version": "1.0.0",
  "description": "Local events discovery app for Pula",
  "private": true,
  "scripts": {
    "dev": "concurrently \"npm run dev:backend\" \"npm run dev:frontend\"",
    "dev:frontend": "cd frontend && npm run dev",
    "dev:backend": "cd backend && npm run dev",
    "build": "npm run build:backend && npm run build:frontend",
    "build:frontend": "cd frontend && npm run build",
    "build:backend": "cd backend && npm run build",
    "lint": "npm run lint:frontend && npm run lint:backend",
    "lint:frontend": "cd frontend && npm run lint",
    "lint:backend": "cd backend && npm run lint",
    "format": "npm run format:frontend && npm run format:backend",
    "format:frontend": "cd frontend && npm run format",
    "format:backend": "cd backend && npm run format"
  },
  "devDependencies": {
    "concurrently": "^8.2.1"
  }
}
```

---

## Environment Variables File

### .env.example (Extended)

```env
# Frontend
VITE_API_URL=http://localhost:3000

# Backend
PORT=3000
DATABASE_URL=./events.db
NODE_ENV=development
CORS_ORIGIN=http://localhost:5173
LOG_LEVEL=debug
```

### .env (To Be Created)

Copy from `.env.example` and customize as needed.

---

## Root README.md Template

````markdown
# Upuli2 - Local Events Discovery

Find cultural events, theatre performances, and community activities in Pula.

## Tech Stack

- **Frontend:** Svelte + SvelteKit + Tailwind CSS
- **Backend:** Node.js + Express + TypeScript
- **Database:** SQLite (local storage)
- **Data Sources:**
  - GKC Pula library events
  - INK theatre performances

## Quick Start

1. **Setup (one time)**
   ```bash
   npm install  # Install root dependencies
   npm run build  # Build both frontend and backend
   ```
````

2. **Development**

   ```bash
   npm run dev  # Starts both frontend (5173) and backend (3000)
   ```

3. **First Run**
   - Frontend opens at http://localhost:5173
   - Backend API at http://localhost:3000
   - Events loaded from scrapers (see backend README)

## Project Structure

```
upuli2/
├── frontend/        # Svelte UI (port 5173)
├── backend/         # Express API (port 3000)
├── tickets/         # Implementation tickets
├── management/      # PM documentation
└── tests/           # Test files
```

## Development Scripts

- `npm run dev` - Start both frontend & backend
- `npm run dev:frontend` - Frontend only
- `npm run dev:backend` - Backend only
- `npm run build` - Build for production
- `npm run lint` - Check code quality
- `npm run format` - Auto-format code

## Troubleshooting

### Port Already in Use

If port 3000 or 5173 is in use:

```bash
# Kill by port (macOS)
lsof -i :3000 | grep LISTEN | awk '{print $2}' | xargs kill -9

# Or change in .env
PORT=3001  # for backend
VITE_API_URL=http://localhost:3001
```

### Database Issues

```bash
# Reset database
rm events.db

# App will recreate it on next run
npm run dev
```

## More Info

- [Frontend README](frontend/README.md)
- [Backend README](backend/README.md)
- [API Design](backend/API_DESIGN.md)
- [Product Docs](management/PM_MVP_DEFINITION.md)

```

---

## Architecture Diagram (ASCII)

```

┌─────────────────────────────────────────────────────┐
│ Browser / User Interface │
│ (Svelte App @ localhost:5173) │
└──────────────────────┬──────────────────────────────┘
│ HTTP/REST
│ /api/events
│ /api/events/:id
▼
┌─────────────────────────────────────────────────────┐
│ Express API Server (Node.js) │
│ (Backend @ localhost:3000) │
│ ┌─────────────────────────────────────────┐ │
│ │ Routes: │ │
│ │ - GET /api/events │ │
│ │ - GET /api/events/:id │ │
│ │ - POST /api/events/:id/save │ │
│ │ - POST /api/events/:id/share │ │
│ │ - POST /api/events/:id/reminder │ │
│ └─────────────────────────────────────────┘ │
└──────────────────────┬──────────────────────────────┘
│ SQL
│ SELECT/INSERT
▼
┌─────────────────────────────────────────────────────┐
│ SQLite Database (events.db) │
│ ┌─────────────────────────────────────────┐ │
│ │ Tables: │ │
│ │ - events │ │
│ │ - event_saves │ │
│ │ - event_shares │ │
│ │ - event_reminders │ │
│ └─────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────┘

Data Flow (Scraping):
┌──────────────────┐ ┌──────────────────┐
│ GKC Pula │ │ INK Theatre │
│ Events Website │ │ Events Website │
└────────┬─────────┘ └────────┬─────────┘
│ │
└───────────┬───────────┘
│
(Cheerio Parser)
│
▼
┌────────────────────────┐
│ Backend Scrapers: │
│ - BACKEND-VE-003A │
│ - BACKEND-VE-003C │
└───────────┬────────────┘
│
(SQL INSERT)
│
▼
┌────────────────────────┐
│ SQLite Database │
│ (50-80 events) │
└────────────────────────┘

```

---

## Verification Checklist

After this ticket is complete:

- [ ] `npm run dev` starts both frontend and backend
- [ ] Frontend is accessible at http://localhost:5173
- [ ] Backend health check works: http://localhost:3000/health
- [ ] No TypeScript errors in either project
- [ ] ESLint passes for both projects
- [ ] Hot reload works (change a file, see instant update)
- [ ] All npm scripts work:
  - [ ] `npm run build`
  - [ ] `npm run lint`
  - [ ] `npm run format`
- [ ] README files are comprehensive and helpful
- [ ] Environment variables file is in place
- [ ] `.gitignore` includes all appropriate files

---

## Transition to Implementation

Once this ticket completes, **all setup is done**. The next phase begins:

1. **BACKEND-VE-001** - Create database schema
2. **BACKEND-VE-002** - Implement GET /api/events endpoint
3. **BACKEND-VE-003A** & **003C** - Build both scrapers (parallel)
4. **BACKEND-VE-003B** - Run scrapers and populate data
5. **Frontend tickets** - Build UI components

The development environment is now ready for rapid feature implementation!
```
