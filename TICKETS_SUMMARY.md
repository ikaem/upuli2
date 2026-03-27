# Implementation Tickets - Complete Summary

**Total Tickets:** 20 (5 setup + 1 workflow + 7 view events + 3 save + 2 share + 2 remind)  
**Generated from:** Feature Specs + API Design + Dual Event Sources + Development Workflow  
**Last Updated:** 2024-03-30  
**Data Sources:**

- https://www.gkc-pula.hr/hr/dogadjanja/ (Library events)
- https://www.ink.hr/raspored/ (Theatre & performances)

---

## 📋 Ticket Overview by Feature

### SETUP (5 tickets)

Implementation foundation - **START HERE**  
Each ticket sets up one part: Git → Frontend → Backend → Database → Tools

### WORKFLOW (1 ticket)

Development process & automation - **Optional but recommended for AI-assisted development**  
GitHub issue/PR management and feature implementation workflow

### VIEW EVENTS (7 tickets)

Core MVP feature - browse and view events

### SAVE EVENT (3 tickets)

MUST HAVE - bookmark events for later

### SHARE EVENT (2 tickets)

SHOULD HAVE - viral growth driver

### SET REMINDER (2 tickets)

SHOULD HAVE - engagement driver

---

## 🚀 Recommended Implementation Order

### Phase 1: Foundation Setup (Week 1)

Complete all 5 setup pieces in order. Each depends on previous ones, so follow the sequence.

1. **SETUP-001** - Git Repository & Project Root
   - Priority: 🔴 CRITICAL (blocks all work)
   - Story Points: 1
   - Tasks: Git init, .gitignore, root folders, README.md
   - Depends On: None
   - Time: ~15-20 minutes
   - [File: management/dev/tickets/setup/001_project_setup.md](management/dev/tickets/setup/001_project_setup.md)

2. **SETUP-002** - Frontend Environment (SvelteKit + Vite + TypeScript)
   - Priority: 🔴 CRITICAL (blocks all frontend)
   - Story Points: 3
   - Tasks: SvelteKit setup, TypeScript, Tailwind CSS, ESLint, hot reload
   - Depends On: SETUP-001
   - Time: ~1.5-2 hours
   - [File: management/dev/tickets/setup/002_frontend_setup.md](management/dev/tickets/setup/002_frontend_setup.md)

3. **SETUP-003** - Backend Environment (Express + TypeScript)
   - Priority: 🔴 CRITICAL (blocks all backend)
   - Story Points: 3
   - Tasks: Express setup, TypeScript, CORS, ESLint, hot reload
   - Depends On: SETUP-001
   - Time: ~1.5-2 hours
   - [File: management/dev/tickets/setup/003_backend_setup.md](management/dev/tickets/setup/003_backend_setup.md)

4. **SETUP-004** - Database Setup (SQLite + better-sqlite3)
   - Priority: 🔴 CRITICAL (blocks all data persistence)
   - Story Points: 2
   - Tasks: SQLite driver, connection module, database initialization
   - Depends On: SETUP-001, SETUP-003
   - Time: ~1 hour
   - [File: management/dev/tickets/setup/004_database_setup.md](management/dev/tickets/setup/004_database_setup.md)

5. **SETUP-005** - Development Tools & Documentation
   - Priority: 🟠 HIGH (improves dev experience)
   - Story Points: 2
   - Tasks: Root scripts, env validation, hot reload verification, docs
   - Depends On: SETUP-001, SETUP-002, SETUP-003, SETUP-004
   - Time: ~1-1.5 hours
   - [File: management/dev/tickets/setup/005_dev_tools_documentation.md](management/dev/tickets/setup/005_dev_tools_documentation.md)

**Phase 1 Subtotal:** 11 story points, ~5.5-6.5 hours (setup only)

**Checkpoint:** After Phase 1, you have a complete, working development environment with:

- Git repository initialized
- Frontend dev server running with hot reload (port 5173)
- Backend dev server running with hot reload (port 3000)
- SQLite database connected
- All npm scripts working
- Ready to implement features

---

### Phase 2: View Events - Backend (3-4 days)

Get real data flowing from web scrapers into database. Starts after all Phase 1 setup completes.

2. **BACKEND-VE-001** - Set up Database Schema
   - Priority: 🔴 CRITICAL
   - Story Points: 3
   - Tasks: Create events table, create indices, write schema SQL
   - Depends On: SETUP-004 (database must be connected)
   - Time: ~1 hour
   - [File: management/dev/tickets/view_events/001_backend_database_schema.md](management/dev/tickets/view_events/001_backend_database_schema.md)

3. **BACKEND-VE-002** - Implement GET /api/events Endpoint
   - Priority: 🔴 CRITICAL
   - Story Points: 5
   - Tasks: REST endpoint, pagination, sorting, response format
   - Depends On: BACKEND-VE-001
   - Time: ~2-3 hours
   - [File: management/dev/tickets/view_events/002_backend_get_events_endpoint.md](management/dev/tickets/view_events/002_backend_get_events_endpoint.md)

4. **BACKEND-VE-003A** - Build Web Scraper for GKC Pula Events
   - Priority: 🔴 CRITICAL (MVP data source #1)
   - Story Points: 8
   - Tasks: Build scraper for gkc-pula.hr/dogadjanja, parse HTML, map data to schema, error handling
   - Depends On: BACKEND-VE-001
   - Time: ~3-4 hours
   - Data Source: https://www.gkc-pula.hr/hr/dogadjanja/ (Library events)
   - [File: management/dev/tickets/view_events/006_backend_seed_sample_events.md](management/dev/tickets/view_events/006_backend_seed_sample_events.md)

5. **BACKEND-VE-003C** - Build Web Scraper for INK Theatre Events
   - Priority: 🔴 CRITICAL (MVP data source #2)
   - Story Points: 8
   - Tasks: Build scraper for ink.hr/raspored, parse Croatian dates/times, map data to schema
   - Depends On: BACKEND-VE-001
   - Time: ~3-4 hours
   - Data Source: https://www.ink.hr/raspored/ (Theatre & performances)
   - [File: management/dev/tickets/view_events/006c_backend_scraper_ink_theatre.md](management/dev/tickets/view_events/006c_backend_scraper_ink_theatre.md)

6. **BACKEND-VE-003B** - Initial Scrape & Database Population
   - Priority: 🔴 CRITICAL (MVP launch blocker)
   - Story Points: 2
   - Tasks: Run both scrapers, verify 50-80 events in database, validate data quality
   - Depends On: BACKEND-VE-003A, BACKEND-VE-003C
   - Time: ~30 minutes
   - [File: management/dev/tickets/view_events/006b_backend_initial_scrape.md](management/dev/tickets/view_events/006b_backend_initial_scrape.md)

---

### Phase 3: View Events - Frontend & Integration (3-4 days)

Build UI to display real scraped events.

6. **FRONTEND-VE-003** - Create API Client Service
   - Priority: 🔴 CRITICAL
   - Story Points: 3
   - Tasks: HTTP functions for all endpoints, error handling, TypeScript types
   - Depends On: BACKEND-VE-002
   - Time: ~1.5 hours
   - [File: management/dev/tickets/view_events/005_frontend_api_client.md](management/dev/tickets/view_events/005_frontend_api_client.md)

7. **FRONTEND-VE-001** - Create Events List Component
   - Priority: 🔴 CRITICAL
   - Story Points: 5
   - Tasks: Event list UI, event cards, scrolling, responsive design
   - Depends On: BACKEND-VE-003B (has data), FRONTEND-VE-003
   - Time: ~2-3 hours
   - [File: management/dev/tickets/view_events/003_frontend_events_list_component.md](management/dev/tickets/view_events/003_frontend_events_list_component.md)

8. **FRONTEND-VE-002** - Create Event Details Component
   - Priority: 🔴 CRITICAL
   - Story Points: 5
   - Tasks: Details page, event info display, action buttons
   - Depends On: FRONTEND-VE-001, FRONTEND-VE-003
   - Time: ~2-3 hours
   - [File: management/dev/tickets/view_events/004_frontend_event_details_page.md](management/dev/tickets/view_events/004_frontend_event_details_page.md)

9. **FRONTEND-VE-004** - Integration Testing
   - Priority: 🟠 HIGH
   - Story Points: 5
   - Tasks: Unit tests, integration tests, E2E tests, performance verification
   - Depends On: FRONTEND-VE-001, FRONTEND-VE-002, BACKEND-VE-003B (with data)
   - Time: ~2-3 hours
   - [File: management/dev/tickets/view_events/007_frontend_integration_testing.md](management/dev/tickets/view_events/007_frontend_integration_testing.md)

**Checkpoint:** At this point, View Events MVP is complete. Users can see real events from GKC Pula library, click to details, and view full information.

---

### Phase 4: Save Event Feature (2-3 days)

Users can bookmark events to come back later.

10. **FRONTEND-SE-001** - Create Browser Storage Service

- Priority: 🔴 CRITICAL (MUST HAVE)
- Story Points: 3
- Tasks: localStorage service, save/unsave/check saved functions
- Depends On: FRONTEND-VE-003
- Time: ~1.5 hours
- [File: management/dev/tickets/save_event/002_frontend_storage_service.md](management/dev/tickets/save_event/002_frontend_storage_service.md)

11. **FRONTEND-SE-002** - Create Save Event Button Component

- Priority: 🔴 CRITICAL (MUST HAVE)
- Story Points: 3
- Tasks: Save button UI, state management, toast notifications
- Depends On: FRONTEND-SE-001, FRONTEND-VE-002
- Time: ~1.5 hours
- [File: management/dev/tickets/save_event/003_frontend_save_button_component.md](management/dev/tickets/save_event/003_frontend_save_button_component.md)

12. **BACKEND-SE-001** - Implement POST /api/events/:id/save Endpoint

- Priority: 🟠 HIGH (analytics, can be added later)
- Story Points: 3
- Tasks: Save tracking endpoint, database table, validation
- Depends On: BACKEND-VE-001
- Time: ~1 hour
- [File: management/dev/tickets/save_event/001_backend_save_endpoint.md](management/dev/tickets/save_event/001_backend_save_endpoint.md)

**Checkpoint:** Users can now save events for later.

---

### Phase 5: Share Event Feature (2-3 days)

Enable viral growth through sharing.

13. **BACKEND-SH-001** - Implement POST /api/events/:id/share Endpoint

- Priority: 🟠 HIGH (SHOULD HAVE - growth driver)
- Story Points: 3
- Tasks: Share tracking endpoint, platform validation, analytics
- Depends On: BACKEND-VE-001
- Time: ~1 hour
- [File: management/dev/tickets/share_event/001_backend_share_endpoint.md](management/dev/tickets/share_event/001_backend_share_endpoint.md)

14. **FRONTEND-SH-001** - Create Share Event Button Component

- Priority: 🟠 HIGH (SHOULD HAVE - growth driver)
- Story Points: 5
- Tasks: Share modal, platform options (WhatsApp/Facebook/SMS/Copy), pre-filled messages
- Depends On: FRONTEND-VE-003, BACKEND-SH-001
- Time: ~2-3 hours
- [File: management/dev/tickets/share_event/002_frontend_share_button_component.md](management/dev/tickets/share_event/002_frontend_share_button_component.md)

**Checkpoint:** Users can now share events on WhatsApp, Facebook, SMS, or copy links.

---

### Phase 6: Set Reminder Feature (2-3 days)

Increase engagement with timely reminders.

15. **BACKEND-RE-001** - Implement POST /api/events/:id/reminder Endpoint

- Priority: 🟠 HIGH (SHOULD HAVE - engagement driver)
- Story Points: 3
- Tasks: Reminder tracking endpoint, time options validation, analytics
- Depends On: BACKEND-VE-001
- Time: ~1 hour
- [File: management/dev/tickets/set_reminder/001_backend_reminder_endpoint.md](management/dev/tickets/set_reminder/001_backend_reminder_endpoint.md)

16. **FRONTEND-RE-001** - Create Set Reminder Button Component

- Priority: 🟠 HIGH (SHOULD HAVE - engagement driver)
- Story Points: 5
- Tasks: Reminder modal, Web Notification API integration, time scheduling
- Depends On: FRONTEND-VE-003, BACKEND-RE-001
- Time: ~2-3 hours
- [File: management/dev/tickets/set_reminder/002_frontend_reminder_button_component.md](management/dev/tickets/set_reminder/002_frontend_reminder_button_component.md)

**Checkpoint:** MVP complete! All MUST HAVE and SHOULD HAVE features implemented.

---

## 📊 Ticket Distribution

| Category     | Count  | Priority | Notes                             |
| ------------ | ------ | -------- | --------------------------------- |
| Setup        | 1      | 🔴       | Foundation                        |
| View Events  | 8      | 🔴       | Scraping + API + Search + Details |
| Save Event   | 3      | 🔴       | Browser Storage                   |
| Share Event  | 2      | 🟠       | Viral Growth                      |
| Set Reminder | 2      | 🟠       | Engagement                        |
| **TOTAL**    | **16** | Mixed    | Production Ready                  |

---

## ⏱️ Time Estimates

**Phase 1 (Setup):** 2-3 hours  
**Phase 2 (View Events - Backend + Scraper):** 6-8 hours  
**Phase 3 (View Events - Frontend):** 6-9 hours  
**Phase 4 (Save Event):** 4-5 hours  
**Phase 5 (Share Event):** 4-5 hours  
**Phase 6 (Set Reminder):** 4-5 hours

**Total: ~30-40 hours** (approximately 1-1.5 weeks of dev work for 1 developer)

---

## 🎯 Success Criteria (MVP)

- [ ] Deploy app to production (Vercel/Netlify + serverless backend)
- [ ] **30-50 real events** from GKC Pula library in database (via scraper)
- [ ] Users can browse, view, and share events
- [ ] Users can save events (localStorage)
- [ ] Users can set reminders (browser notifications)
- [ ] 10+ active daily users (launch target)
- [ ] Response times < 1 second
- [ ] 0 errors in production
- [ ] Mobile responsive (iPhone + Android Chrome)
- [ ] Data updates via scraper (can be manual or automatic post-MVP)

---

## 📁 Ticket File Structure

```
management/dev/tickets/
├── setup/
│   ├── 001_project_setup.md ⭐ START HERE
│   ├── 002_frontend_setup.md
│   ├── 003_backend_setup.md
│   ├── 004_database_setup.md
│   └── 005_dev_tools_documentation.md
├── workflow/
│   └── 001_github_workflow_setup.md ⭐ Optional: AI/Developer workflow guide
├── view_events/
│   ├── 001_backend_database_schema.md
│   ├── 002_backend_get_events_endpoint.md
│   ├── 003_frontend_events_list_component.md
│   ├── 004_frontend_event_details_page.md
│   ├── 005_frontend_api_client.md
│   ├── 006_backend_seed_sample_events.md ⭐ Web Scraper (GKC Pula)
│   ├── 006b_backend_initial_scrape.md ⭐ Run both scrapers for MVP data
│   ├── 006c_backend_scraper_ink_theatre.md ⭐ Web Scraper (INK Theatre)
│   └── 007_frontend_integration_testing.md
├── save_event/
│   ├── 001_backend_save_endpoint.md
│   ├── 002_frontend_storage_service.md
│   └── 003_frontend_save_button_component.md
├── share_event/
│   ├── 001_backend_share_endpoint.md
│   └── 002_frontend_share_button_component.md
└── set_reminder/
    ├── 001_backend_reminder_endpoint.md
    └── 002_frontend_reminder_button_component.md
```

---

## 🔗 Cross-References

**All tickets link back to:**

- Feature Specs (detailed requirements)
- API Design (endpoint specs)
- User Flows (context of use)

**Dependencies are clearly marked** - follow them to avoid blockers.

---

## 💡 Pro Tips for Implementation

1. **Work in feature order** - Each phase builds on the previous
2. **Use seed data early** - Sample events help test UI before real data
3. **Test often** - Run integration tests after each ticket
4. **Mobile first** - Many users will access on phones
5. **Commit frequently** - Each ticket ≈ 1-2 commits
6. **Check off acceptance criteria** - Ensures feature completeness

---

## 📞 Next Steps

1. Complete **SETUP-001** first (project initialization)
2. Then follow Phase 2, 3, 4, 5, 6 in order
3. After each phase, run integration tests
4. Deploy to staging after Phase 3 (View Events works)
5. Launch MVP after Phase 6 (all features complete)

---

## 📞 Questions During Implementation?

Refer to:

- **Detailed spec:** Each ticket has full context
- **API contract:** See API Design doc for request/response formats
- **User context:** See User Flows for why this feature matters
- **UI reference:** Each ticket includes design mockups

---

**Status:** ✅ All 16 tickets generated and ready for development  
**Data Source:** https://www.gkc-pula.hr/hr/dogadjanja/ (municipal library events)  
**Next:** Start with SETUP-001!

**Last updated:** 2024-03-30  
**Generated by:** AI from product specs and API design
