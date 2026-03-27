# Ticket: Backend - Implement POST /api/events/:id/save Endpoint

**ID:** BACKEND-SE-001  
**Feature:** Save Event  
**Priority:** Critical (MUST HAVE)  
**Story Points:** 3  
**Depends On:** BACKEND-VE-001 (database schema)  
**Status:** Not Started

---

## Description

Create backend endpoint to track when users save events. This is optional analytics but helps understand user behavior. The actual save state is stored browser-side (localStorage) for MVP.

**Related Docs:**

- Feature Spec: Save Event
- API Design (endpoint spec)

---

## Acceptance Criteria

- [ ] Endpoint `POST /api/events/:id/save` created and working
- [ ] Accepts `POST` request with event ID in URL path
- [ ] Creates entry in `event_saves` table if doesn't exist (or updates timestamp if exists)
- [ ] Returns JSON response: `{ success: true, data: { saved: true, saved_at: "2024-03-30T..." } }`
- [ ] Returns 404 if event doesn't exist
- [ ] Returns 400 if ID is invalid (not a number)
- [ ] Includes request URL, timestamp, event ID in database record
- [ ] Response time < 100ms
- [ ] No authentication required for MVP (saves are anonymous)
- [ ] Logs endpoint calls to debug
- [ ] Error handling working (network errors, DB errors)

---

## Database Changes

**New Table: `event_saves`** (if not already in schema)

```sql
CREATE TABLE IF NOT EXISTS event_saves (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  event_id INTEGER NOT NULL,
  saved_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (event_id) REFERENCES events(id)
);

CREATE INDEX idx_event_saves_event_id ON event_saves(event_id);
```

---

## Endpoint Specification

**URL:** `POST /api/events/:id/save`

**Request:**

```
POST /api/events/1/save HTTP/1.1
Host: localhost:3000
Content-Type: application/json
```

**Response (Success 200):**

```json
{
  "success": true,
  "data": {
    "saved": true,
    "saved_at": "2024-03-30T19:30:45.123Z",
    "event_id": 1
  }
}
```

**Response (Event Not Found 404):**

```json
{
  "success": false,
  "error": "Event not found"
}
```

**Response (Invalid ID 400):**

```json
{
  "success": false,
  "error": "Invalid event ID"
}
```

---

## Implementation

**Route Handler:**

```typescript
// src/routes/tracking.ts
import express from 'express';
import db from '../db/database';

const router = express.Router();

router.post('/events/:id/save', (req, res) => {
  const eventId = parseInt(req.params.id, 10);

  // Validation
  if (isNaN(eventId)) {
    return res.status(400).json({
      success: false,
      error: 'Invalid event ID',
    });
  }

  try {
    // Check event exists
    const event = db.prepare('SELECT id FROM events WHERE id = ?').get(eventId);
    if (!event) {
      return res.status(404).json({
        success: false,
        error: 'Event not found',
      });
    }

    // Insert or replace save record
    const result = db
      .prepare(
        `
      INSERT INTO event_saves (event_id, saved_at)
      VALUES (?, datetime('now'))
    `,
      )
      .run(eventId);

    const savedAt = new Date().toISOString();

    res.json({
      success: true,
      data: {
        saved: true,
        saved_at: savedAt,
        event_id: eventId,
      },
    });

    console.debug(`Event ${eventId} saved`);
  } catch (error) {
    console.error('Save endpoint error:', error);
    res.status(500).json({
      success: false,
      error: 'Failed to save event',
    });
  }
});

export default router;
```

---

## API Integration

**In main server file:**

```typescript
// src/index.ts
import trackingRouter from './routes/tracking';

app.use('/api', trackingRouter);
```

---

## Testing

**Unit Tests:**

```typescript
test('POST /api/events/1/save returns success', async () => {
  const response = await request(app).post('/api/events/1/save').expect(200);

  expect(response.body.success).toBe(true);
  expect(response.body.data.saved).toBe(true);
});

test('POST /api/events/999/save returns 404', async () => {
  const response = await request(app).post('/api/events/999/save').expect(404);

  expect(response.body.success).toBe(false);
  expect(response.body.error).toContain('not found');
});

test('POST /api/events/invalid/save returns 400', async () => {
  const response = await request(app)
    .post('/api/events/invalid/save')
    .expect(400);

  expect(response.body.success).toBe(false);
});
```

---

## Performance

- Response time target: < 100ms
- Query optimized with index on `event_saves(event_id)`
- No N+1 queries

---

## Definition of Done

- [ ] Endpoint created and tested
- [ ] Database table created
- [ ] Validation working (ID format, event exists)
- [ ] Response format matches spec
- [ ] Error cases handled (404, 400, 500)
- [ ] Database records created correctly
- [ ] Performance tested (< 100ms)
- [ ] Logging added
- [ ] Unit tests passing
- [ ] Code reviewed

---

## Integration

This endpoint is called from:

- FRONTEND-SE-001: Save Event button component

---

## Links

- [Feature Spec: Save Event](../management/product/5.%20FEATURE_SPEC_Save_Event.md)
- [API Design](../management/product/6.%20API_DESIGN.md#post-apieventsidsave)
- BACKEND-VE-001 (database setup)
