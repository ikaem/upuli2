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

```bash
# Install root dependencies
npm install
```

### Development

```bash
# Start both frontend (5173) and backend (3000)
npm run dev

# Or run individually:
npm run dev:frontend  # Terminal 1
npm run dev:backend   # Terminal 2
```

### First Run

1. Frontend opens at http://localhost:5173
2. Backend API at http://localhost:3000
3. Events will be loaded from scrapers after database setup

## Project Structure

```
upuli2/
├── frontend/        # Svelte UI (port 5173)
├── backend/         # Express API (port 3000)
├── management/      # PM documentation
├── tickets/         # Implementation tickets
└── README.md        # This file
```

## Development Scripts

- `npm run dev` - Start both frontend & backend (recommended)
- `npm run dev:frontend` - Frontend only
- `npm run dev:backend` - Backend only
- `npm run build` - Build for production
- `npm run lint` - Check code quality
- `npm run format` - Auto-format code

## Setup Progress

Follow these tickets in order:

1. ✅ **SETUP-001** - Git Repository & Project Root (current)
2. **SETUP-002** - Frontend Environment (SvelteKit, TypeScript, Tailwind)
3. **SETUP-003** - Backend Environment (Express, TypeScript)
4. **SETUP-004** - Database Setup (SQLite)
5. **SETUP-005** - Development Tools & Documentation

## Troubleshooting

### Port Already in Use

If port 3000 or 5173 is in use:

```bash
# Kill by port (macOS)
lsof -i :3000 | grep LISTEN | awk '{print $2}' | xargs kill -9
lsof -i :5173 | grep LISTEN | awk '{print $2}' | xargs kill -9

# Or change in .env
PORT=3001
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

- [TICKETS_SUMMARY.md](./TICKETS_SUMMARY.md) - All implementation tickets
- [Frontend README](./frontend/README.md) - Frontend setup details (after SETUP-002)
- [Backend README](./backend/README.md) - Backend setup details (after SETUP-003)
- [Product Specs](./management/product/) - Product documentation

## Contributing

1. Check [TICKETS_SUMMARY.md](./TICKETS_SUMMARY.md) for available tickets
2. Create a branch: `git checkout -b ticket-id`
3. Commit changes with clear messages
4. Push and create a pull request

---

**Status:** Setup Phase - Initializing development environment
