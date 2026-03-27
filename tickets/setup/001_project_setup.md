# Ticket: Setup - Git Repository & Project Root

**ID:** SETUP-001  
**Feature:** Project Foundation  
**Priority:** Critical (blocks all work)  
**Story Points:** 1  
**Depends On:** None  
**Status:** Not Started

---

## Description

Initialize git repository, project root structure, and foundational files. This creates the repository foundation that all other setup tickets depend on.

---

## Acceptance Criteria

### Git Repository

- [ ] Repository initialized with `git init`
- [ ] .gitignore configured with:
  - node_modules/
  - .env (but NOT .env.example)
  - \*.db
  - .DS_Store
  - dist/
  - build/
  - .vite/
  - target/
- [ ] Initial commit created with "Initial commit"
- [ ] README.md created at project root with overview

### Project Root Structure

- [ ] Root folder structure created:
  - frontend/ (empty, will be populated by SETUP-002)
  - backend/ (empty, will be populated by SETUP-003)
  - tickets/ (already exists)
  - management/ (already exists)
- [ ] .env.example created with template variables
- [ ] Root package.json created (for monorepo scripts if needed)

### Documentation

- [ ] README.md includes:
  - Project name & description
  - Tech stack overview
  - Quick setup instructions (refer to SETUP-002/003/004)
  - Folder structure overview

---

## Folder Structure After This Ticket

```
upuli2/
├── frontend/                    # Created (empty, populated by SETUP-002)
├── backend/                     # Created (empty, populated by SETUP-003)
├── tickets/                     # Already exists
├── management/                  # Already exists
├── .gitignore                   # Created
├── .env.example                 # Created
├── README.md                    # Created
└── package.json                 # Created (optional)
```

---

## Next Steps

After this ticket completes:

- SETUP-002: Set up frontend environment (SvelteKit, TypeScript, Tailwind, ESLint)
- SETUP-003: Set up backend environment (Express, TypeScript, CORS, ESLint)
- SETUP-004: Set up database (SQLite, connection, initialization)
- SETUP-005: Development tools & documentation (root scripts, .env validation, docs)

Each subsequent setup ticket will populate the frontend/ and backend/ directories with their specific configurations and tools.
