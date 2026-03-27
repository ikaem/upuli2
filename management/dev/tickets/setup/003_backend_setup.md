# Ticket: Setup - Backend Environment (Node.js + Express + TypeScript)

**ID:** SETUP-003  
**Feature:** Project Foundation  
**Priority:** Critical (blocks all backend work)  
**Story Points:** 3  
**Depends On:** SETUP-001  
**Status:** Not Started

---

## Description

Set up Node.js backend with Express, TypeScript, CORS middleware, and ESLint. This creates the complete backend development environment ready for API endpoint implementation.

**Related Docs:**

- Tech Stack: Node.js + Express + TypeScript
- API Design: 5 RESTful endpoints

---

## Acceptance Criteria

### Express Server

- [ ] Express.js installed and configured
- [ ] Basic server created in `src/index.ts`
- [ ] Server listens on port 3000
- [ ] Hot reload working during `npm run dev`
- [ ] Production build generates `/dist/` folder

### TypeScript

- [ ] TypeScript configured in tsconfig.json
- [ ] Strict mode enabled
- [ ] Path aliases working (@db, @routes, @middleware, etc)
- [ ] Source maps configured for debugging

### CORS & Middleware

- [ ] CORS middleware installed (cors package)
- [ ] CORS configured to allow requests from `http://localhost:5173` (frontend)
- [ ] JSON body parser middleware configured
- [ ] Error handling middleware in place

### Linting & Formatting

- [ ] ESLint installed and configured for Node.js
- [ ] Prettier installed and configured
- [ ] `.eslintrc.json` created
- [ ] Lint and format npm scripts working

### Package Scripts

- [ ] `npm run dev` - starts dev server with hot reload on port 3000
- [ ] `npm run build` - compiles TypeScript to `/dist/`
- [ ] `npm run start` - runs production build
- [ ] `npm run lint` - runs ESLint
- [ ] `npm run format` - runs Prettier

### Basic Folder Structure

- [ ] `src/index.ts` - Express app entry point
- [ ] `src/routes/` - ready for API endpoints
- [ ] `src/middleware/` - ready for custom middleware
- [ ] `src/utils/` - ready for utility functions
- [ ] `src/db/` - ready for database connection (SETUP-004)

---

## Backend Folder Structure

```
backend/
├── src/
│   ├── index.ts            # Express app entry point
│   ├── routes/             # API endpoints
│   │   ├── events.ts       # GET /api/events, GET /api/events/:id
│   │   └── tracking.ts     # POST save/share/reminder
│   ├── middleware/         # Express middleware
│   │   ├── cors.ts         # CORS configuration
│   │   └── errorHandler.ts # Error handling
│   ├── utils/              # Utility functions
│   │   └── logger.ts       # Simple logger
│   └── db/
│       ├── database.ts     # SQLite connection (created in SETUP-004)
│       └── schema.sql      # Database schema (created in BACKEND-VE-001)
├── dist/                   # Compiled JavaScript (after npm run build)
├── tsconfig.json           # TypeScript config
├── .eslintrc.json          # ESLint config
├── .prettierrc              # Prettier config
├── package.json
└── README.md               # Backend-specific setup docs
```

---

## Package.json Scripts

```json
{
  "name": "upuli-backend",
  "type": "module",
  "scripts": {
    "dev": "tsx watch src/index.ts",
    "build": "tsc",
    "start": "node dist/index.js",
    "lint": "eslint src",
    "format": "prettier --write src",
    "test": "vitest",
    "seed": "tsx src/scripts/seed-events.ts"
  },
  "dependencies": {
    "cors": "^2.8.5",
    "express": "^4.18.2"
  },
  "devDependencies": {
    "@types/cors": "^2.8.14",
    "@types/express": "^4.17.21",
    "@types/node": "^20.8.0",
    "@typescript-eslint/eslint-plugin": "^6.9.0",
    "@typescript-eslint/parser": "^6.9.0",
    "eslint": "^8.50.0",
    "prettier": "^3.0.3",
    "tsx": "^4.0.0",
    "typescript": "^5.2.2",
    "vitest": "^0.34.6"
  }
}
```

---

## Key Configuration Files

### tsconfig.json

```json
{
  "compilerOptions": {
    "target": "ES2020",
    "module": "ES2020",
    "lib": ["ES2020"],
    "moduleResolution": "node",
    "strict": true,
    "esModuleInterop": true,
    "skipLibCheck": true,
    "forceConsistentCasingInFileNames": true,
    "resolveJsonModule": true,
    "sourceMap": true,
    "outDir": "./dist",
    "rootDir": "./src",
    "paths": {
      "@db": ["src/db"],
      "@routes": ["src/routes"],
      "@middleware": ["src/middleware"],
      "@utils": ["src/utils"],
      "@db/*": ["src/db/*"],
      "@routes/*": ["src/routes/*"],
      "@middleware/*": ["src/middleware/*"],
      "@utils/*": ["src/utils/*"]
    }
  },
  "include": ["src"],
  "exclude": ["node_modules", "dist"]
}
```

### src/index.ts (Basic Template)

```typescript
import express, { Express, Request, Response } from 'express';
import cors from 'cors';

const app: Express = express();
const PORT = process.env.PORT || 3000;

// Middleware
app.use(
  cors({
    origin: process.env.CORS_ORIGIN || 'http://localhost:5173',
    credentials: true,
  }),
);
app.use(express.json());

// Health check endpoint
app.get('/health', (req: Request, res: Response) => {
  res.json({ status: 'ok', timestamp: new Date().toISOString() });
});

// Start server
app.listen(PORT, () => {
  console.log(`✓ Server running on http://localhost:${PORT}`);
  console.log(
    `✓ CORS enabled for ${process.env.CORS_ORIGIN || 'http://localhost:5173'}`,
  );
});
```

---

## Next Steps

After this ticket completes:

- SETUP-004: Database setup (SQLite)
- SETUP-005: Development tools & documentation
- BACKEND-VE-001: Create database schema
- BACKEND-VE-002: Implement GET /api/events endpoint
- Scraper tickets (BACKEND-VE-003A, BACKEND-VE-003C) can begin after BACKEND-VE-001
