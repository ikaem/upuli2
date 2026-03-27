# Ticket: Setup - Database Environment (SQLite + better-sqlite3)

**ID:** SETUP-004  
**Feature:** Project Foundation  
**Priority:** Critical (blocks all data persistence)  
**Story Points:** 2  
**Depends On:** SETUP-001, SETUP-003  
**Status:** Not Started

---

## Description

Set up SQLite database driver, initialization script, and migration system. This enables the backend to persist data. Schema creation is handled separately in BACKEND-VE-001.

**Related Docs:**

- Tech Stack: SQLite (local, MVP-focused)
- Database will be populated by scrapers in BACKEND-VE-003A and BACKEND-VE-003C

---

## Acceptance Criteria

### SQLite Driver

- [ ] better-sqlite3 package installed in backend
- [ ] Connection module created at `src/db/database.ts`
- [ ] Connection can be opened/closed without errors
- [ ] Database file location configurable via `.env` (DATABASE_URL)

### Database Initialization

- [ ] Database initialization script created
- [ ] Migration system in place (can run .sql files)
- [ ] Schema can be created from SQL files
- [ ] Test connection works without errors

### Testing & Validation

- [ ] Temporary test database created and verified working
- [ ] Connection parameters can be read from environment
- [ ] Error handling for connection failures
- [ ] Database file path is relative to project root

### Integration Ready

- [ ] `src/db/database.ts` exports a database connection instance
- [ ] Connection can be used by Express routes (BACKEND-VE-002)
- [ ] Ready for schema creation (BACKEND-VE-001)
- [ ] Ready for seed data/scrapers (BACKEND-VE-003A, 003B, 003C)

---

## Database File Structure

```
backend/
├── src/
│   └── db/
│       ├── database.ts       # Connection singleton
│       └── schema.sql        # Schema (created by BACKEND-VE-001)
└── events.db                 # SQLite database file (created by database.ts)
```

---

## Key Files to Create

### src/db/database.ts (Template)

```typescript
import Database from 'better-sqlite3';
import path from 'path';
import { fileURLToPath } from 'url';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const dbPath = path.resolve(__dirname, '../../events.db');

// Create database connection (creates file if it doesn't exist)
const db = new Database(dbPath, {
  verbose: process.env.LOG_LEVEL === 'debug' ? console.log : undefined,
});

// Enable foreign keys
db.pragma('foreign_keys = ON');
db.pragma('journal_mode = WAL'); // Write-Ahead Logging for better concurrency

console.log(`✓ Database connected: ${dbPath}`);

export default db;
```

### Environment Variables for Database

**.env** (after creation):

```env
DATABASE_URL=./events.db
NODE_ENV=development
LOG_LEVEL=debug
```

---

## Dependencies to Install

```bash
cd backend
npm install better-sqlite3
npm install --save-dev @types/better-sqlite3
```

---

## Validation Checklist

- [ ] `background npm install better-sqlite3` completes without errors
- [ ] `require('better-sqlite3')` works in a test script
- [ ] Database file `events.db` is created when app starts
- [ ] Connection can execute a test query (e.g., `SELECT 1`)
- [ ] `.gitignore` includes `*.db` (set up in SETUP-001)
- [ ] Environment variable DEFAULT_DATABASE points to correct location

---

## Connection Testing Commands

After this ticket, verify with:

```bash
cd backend
# Start the dev server (from SETUP-003)
npm run dev

# In another terminal, test the connection
node -e "const db = require('./src/db/database.ts'); console.log(db.prepare('SELECT 1').get());"
```

---

## Next Steps

After this ticket completes:

- SETUP-005: Development tools & documentation (final setup ticket)
- BACKEND-VE-001: Create database schema (SQL tables)
- BACKEND-VE-003A: Build GKC Pula scraper (populates database)
- BACKEND-VE-003C: Build INK theatre scraper (populates database)
- BACKEND-VE-003B: Run both scrapers and populate initial data
