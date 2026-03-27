# Ticket: Setup - Frontend Environment (SvelteKit + Vite + TypeScript)

**ID:** SETUP-002  
**Feature:** Project Foundation  
**Priority:** Critical (blocks all frontend work)  
**Story Points:** 3  
**Depends On:** SETUP-001  
**Status:** Not Started

---

## Description

Set up SvelteKit frontend with Vite, TypeScript, Tailwind CSS, and ESLint. This creates the complete frontend development environment ready for component implementation.

**Related Docs:**

- Tech Stack: Svelte + SvelteKit + Vite + TypeScript

---

## Acceptance Criteria

### SvelteKit Project

- [ ] SvelteKit project created in `frontend/` directory
- [ ] Vite configured and working
- [ ] SvelteKit routing configured
- [ ] Hot reload working during `npm run dev`

### TypeScript

- [ ] TypeScript configured in tsconfig.json
- [ ] Strict mode enabled
- [ ] Path aliases working (@lib, @components, etc)

### Styling

- [ ] Tailwind CSS installed and configured
- [ ] Global styles working
- [ ] Tailwind config includes custom theme if needed

### Linting & Formatting

- [ ] ESLint installed and configured for Svelte
- [ ] Prettier installed and configured
- [ ] `.eslintrc.json` created
- [ ] Lint and format npm scripts working

### Package Scripts

- [ ] `npm run dev` - starts dev server on localhost:5173
- [ ] `npm run build` - creates production build
- [ ] `npm run preview` - preview production build
- [ ] `npm run lint` - runs ESLint
- [ ] `npm run format` - runs Prettier

### Basic Folder Structure

- [ ] `src/routes/` - ready for page components
- [ ] `src/lib/components/` - ready for reusable components
- [ ] `src/lib/api/` - ready for API client
- [ ] `src/lib/types.ts` - TypeScript types
- [ ] `static/` - static assets directory
- [ ] `app.css` - global styles with Tailwind

---

## Frontend Folder Structure

```
frontend/
├── src/
│   ├── routes/             # SvelteKit pages (file-based routing)
│   │   ├── +page.svelte    # Home/events list (created in FRONTEND-VE-001)
│   │   ├── events/
│   │   │   └── [id]/
│   │   │       └── +page.svelte  # Event details (created in FRONTEND-VE-002)
│   │   └── +layout.svelte  # Root layout
│   ├── lib/                # Reusable components & utilities
│   │   ├── components/     # Svelte components
│   │   │   ├── EventsList.svelte
│   │   │   ├── EventCard.svelte
│   │   │   └── SaveButton.svelte
│   │   ├── api/            # API client
│   │   │   └── client.ts
│   │   └── types.ts        # TypeScript types
│   ├── app.html            # HTML entry point
│   └── app.css             # Global styles (Tailwind)
├── static/                 # Static assets
├── vite.config.ts          # Vite configuration
├── svelte.config.js        # SvelteKit configuration
├── tsconfig.json           # TypeScript config
├── .eslintrc.json          # ESLint config
├── .prettierrc              # Prettier config
├── package.json
└── README.md               # Frontend-specific setup docs
```

---

## Package.json Scripts

```json
{
  "name": "upuli-frontend",
  "type": "module",
  "scripts": {
    "dev": "vite",
    "build": "vite build",
    "preview": "vite preview",
    "lint": "eslint src",
    "format": "prettier --write src",
    "test": "vitest",
    "test:ui": "vitest --ui"
  },
  "dependencies": {
    "svelte": "^4.0.0"
  },
  "devDependencies": {
    "@sveltejs/adapter-auto": "^3.0.0",
    "@sveltejs/kit": "^2.0.0",
    "@tailwindcss/typography": "^0.5.10",
    "autoprefixer": "^10.4.14",
    "eslint": "^8.50.0",
    "eslint-plugin-svelte": "^2.35.1",
    "postcss": "^8.4.31",
    "prettier": "^3.0.3",
    "prettier-plugin-svelte": "^3.0.3",
    "svelte": "^4.2.2",
    "tailwindcss": "^3.3.5",
    "typescript": "^5.2.2",
    "vite": "^5.0.0",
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
    "lib": ["ES2020"],
    "moduleResolution": "bundler",
    "modules": "ESNext",
    "strict": true,
    "resolveJsonModule": true,
    "paths": {
      "$lib": ["src/lib"],
      "$lib/*": ["src/lib/*"]
    }
  }
}
```

### vite.config.ts

```typescript
import { defineConfig } from 'vite';
import svelte from 'vite-plugin-svelte';

export default defineConfig({
  plugins: [svelte()],
  server: {
    proxy: {
      '/api': {
        target: 'http://localhost:3000',
        changeOrigin: true,
      },
    },
  },
});
```

### svelte.config.js

```javascript
import adapter from '@sveltejs/adapter-auto';

export default {
  kit: {
    adapter: adapter(),
    alias: {
      $lib: 'src/lib',
    },
  },
};
```

---

## Next Steps

After this ticket completes:

- SETUP-003: Backend environment
- SETUP-004: Database setup
- SETUP-005: Development tools & documentation
- BACKEND-VE-001: Create database schema
- FRONTEND-VE-003: Create API client service (blocked by backend API)
