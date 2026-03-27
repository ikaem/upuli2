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

### First-Time Setup (one time)

Each directory has its own setup when you run SETUP-002 and SETUP-003:
- `frontend/` will have its own `package.json`
- `backend/` will have its own `package.json`

### Development

```bash
# Start both frontend (5173) and backend (3000)
make dev

# Or run individually:
make dev-frontend  # Terminal 1
make dev-backend   # Terminal 2
```

### First Run

1. Frontend opens at http://localhost:5173
2. Backend API at http://localhost:3000
3. Events will be loaded from scrapers after database setup

## Project Structure

```
upuli2/
├── frontend/              # Svelte UI (port 5173)
│   ├── src/
│   ├── .env.example       # Created by SETUP-002
│   └── .env               # Created by SETUP-002
├── backend/               # Express API (port 3000)
│   ├── src/
│   ├── .env.example       # Created by SETUP-003
│   └── .env               # Created by SETUP-003
├── management/
│   ├── pm/                # Product specs & planning
│   │   ├── product/       # Feature specs
│   │   └── phase_templates/  # PM templates
│   └── dev/
│       └── tickets/       # Implementation tickets
├── package.json
├── .gitignore
└── README.md              # This file
```

## Development Scripts

- `make dev` - Start both frontend & backend (recommended)
- `make dev-frontend` - Frontend only
- `make dev-backend` - Backend only
- `make build` - Build for production
- `make lint` - Check code quality
- `make format` - Auto-format code
- `make help` - Show all available commands

## Setup Progress

**Root setup is complete!** ✅

Now follow these tickets in order:

1. ✅ **SETUP-001** - Git Repository & Project Root (complete)
2. **SETUP-002** - Frontend Environment (creates frontend/.env, .env.example)
3. **SETUP-003** - Backend Environment (creates backend/.env, .env.example)
4. **SETUP-004** - Database Setup (SQLite)
5. **SETUP-005** - Development Tools & Documentation

## Troubleshooting

### Port Already in Use

If port 3000 or 5173 is in use:

```bash
# Kill by port (macOS)
lsof -i :3000 | grep LISTEN | awk '{print $2}' | xargs kill -9
lsof -i :5173 | grep LISTEN | awk '{print $2}' | xargs kill -9

# Or change in backend/.env
PORT=3001
```

Then update `frontend/.env` with the new backend URL if needed.

### Database Issues

```bash
# Reset database
rm backend/events.db

# App will recreate it on next run
make dev-backend
```

## More Info

- [TICKETS_SUMMARY.md](./TICKETS_SUMMARY.md) - All implementation tickets
- [Frontend README](./frontend/README.md) - Frontend setup details (after SETUP-002)
- [Backend README](./backend/README.md) - Backend setup details (after SETUP-003)
- [Product Specs](./management/pm/product/) - Feature specifications
- [PM Documentation](./management/pm/phase_templates/) - Product management phase templates

## Contributing

1. Check [TICKETS_SUMMARY.md](./TICKETS_SUMMARY.md) for available tickets
2. Create a branch: `git checkout -b ticket-id`
3. Run `make dev` to start local development
4. Commit changes with clear messages
5. Push and create a pull request

---

**Status:** Setup Phase - Initializing development environment
