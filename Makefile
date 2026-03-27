.PHONY: help dev dev-frontend dev-backend build build-frontend build-backend lint lint-frontend lint-backend format format-frontend format-backend

help:
	@echo "Upuli2 - Local Events Discovery"
	@echo ""
	@echo "Available commands:"
	@echo ""
	@echo "  Development:"
	@echo "    make dev              - Start both frontend and backend servers"
	@echo "    make dev-frontend     - Start frontend dev server only (port 5173)"
	@echo "    make dev-backend      - Start backend dev server only (port 3000)"
	@echo ""
	@echo "  Build:"
	@echo "    make build            - Build both frontend and backend for production"
	@echo "    make build-frontend   - Build frontend only"
	@echo "    make build-backend    - Build backend only"
	@echo ""
	@echo "  Code Quality:"
	@echo "    make lint             - Lint both frontend and backend"
	@echo "    make lint-frontend    - Lint frontend only"
	@echo "    make lint-backend     - Lint backend only"
	@echo "    make format           - Format code in both frontend and backend"
	@echo "    make format-frontend  - Format frontend only"
	@echo "    make format-backend   - Format backend only"
	@echo ""

dev:
	@echo "🚀 Starting Upuli2 (frontend + backend)..."
	@echo "Frontend will be available at http://localhost:5173"
	@echo "Backend will be available at http://localhost:3000"
	@echo ""
	cd frontend && npm run dev &
	cd backend && npm run dev &
	@wait

dev-frontend:
	@echo "🚀 Starting frontend dev server..."
	@echo "Available at http://localhost:5173"
	cd frontend && npm run dev

dev-backend:
	@echo "🚀 Starting backend dev server..."
	@echo "Available at http://localhost:3000"
	cd backend && npm run dev

build:
	@echo "🏗️  Building frontend and backend..."
	make build-backend
	make build-frontend
	@echo "✅ Build complete!"

build-frontend:
	@echo "🏗️  Building frontend..."
	cd frontend && npm run build
	@echo "✅ Frontend build complete!"

build-backend:
	@echo "🏗️  Building backend..."
	cd backend && npm run build
	@echo "✅ Backend build complete!"

lint:
	@echo "🔍 Linting frontend and backend..."
	make lint-frontend
	make lint-backend
	@echo "✅ Lint complete!"

lint-frontend:
	@echo "🔍 Linting frontend..."
	cd frontend && npm run lint

lint-backend:
	@echo "🔍 Linting backend..."
	cd backend && npm run lint

format:
	@echo "💅 Formatting code in frontend and backend..."
	make format-frontend
	make format-backend
	@echo "✅ Format complete!"

format-frontend:
	@echo "💅 Formatting frontend..."
	cd frontend && npm run format

format-backend:
	@echo "💅 Formatting backend..."
	cd backend && npm run format
