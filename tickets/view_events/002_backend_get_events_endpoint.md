# Ticket: Backend - Implement GET /api/events Endpoint

**ID:** BACKEND-VE-002  
**Feature:** View Events  
**Priority:** Critical  
**Story Points:** 5  
**Depends On:** BACKEND-VE-001  
**Status:** Not Started

---

## Description

Implement the main API endpoint for fetching events list. This endpoint is called when users open the app or scroll for more events.

**Related Docs:**

- API Design Doc (Section 5.1: Get All Events)

---

## Acceptance Criteria

- [ ] `GET /api/events` endpoint implemented and responds with 200 status
- [ ] Returns events sorted by `start_date` ascending (nearest first)
- [ ] Supports `limit` query param (default: 20, max: 100)
- [ ] Supports `offset` query param (default: 0)
- [ ] Supports `sort` query param ("date" or "name", default: "date")
- [ ] Response follows API spec: `{ success: true, data: { events: [...], total: X, limit: X, offset: X } }`
- [ ] Each event includes: id, name, startDate, startTime, endDate, endTime, location, description, cost, category, organizer
- [ ] Handles pagination correctly (returns correct subset of results)
- [ ] Returns 404 with proper error if database error occurs
- [ ] Loads 1000 events in < 2 seconds
- [ ] No N+1 query problems
- [ ] Tested with Postman/curl

---

## Technical Implementation

**Endpoint:** `GET /api/events?limit=20&offset=0&sort=date`

**Response Example:**

```json
{
  "success": true,
  "data": {
    "events": [
      {
        "id": 1,
        "name": "Concert in the Park",
        "startDate": "2026-03-30",
        "startTime": "19:00",
        "endDate": "2026-03-30",
        "endTime": "21:00",
        "location": "Central Park",
        "description": "Local band...",
        "cost": "free",
        "category": "Music",
        "organizer": "Parks & Rec"
      }
    ],
    "total": 45,
    "limit": 20,
    "offset": 0
  }
}
```

---

## Dev Notes

- Use Express/Node.js
- Query database with proper pagination
- Sort by date by default
- Test with 0 events, 1 event, 100+ events
- Add error handling for database failures
- Consider caching for performance

---

## Definition of Done

- [ ] Endpoint implemented in `src/backend/routes/events.js`
- [ ] Query in `src/backend/controllers/eventController.ts`
- [ ] Tested with Postman: GET http://localhost:3001/api/events
- [ ] Tested with parameters: `?limit=10&offset=20&sort=name`
- [ ] Error handling: Returns 500 if DB fails
- [ ] Response time < 500ms for 100 events
- [ ] Code reviewed and merged to main

---

## Links

- [API Design: GET /api/events](../management/product/6.%20API_DESIGN.md#5-endpoints)
- [Feature Spec: View Events](../management/product/5.%20FEATURE_SPEC_View_Events.md)
