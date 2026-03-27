# Ticket: Backend - Implement POST /api/events/:id/reminder Endpoint

**ID:** BACKEND-RE-001  
**Feature:** Set Reminder  
**Priority:** High (SHOULD HAVE - engagement driver)  
**Story Points:** 3  
**Depends On:** BACKEND-VE-001  
**Status:** Not Started

---

## Description

Create backend endpoint to track when users set reminders. This helps understand engagement and future features (email reminders, push notifications). For MVP, reminders are browser-based (Web Notification API).

**Related Docs:**

- Feature Spec: Set Reminder
- API Design (endpoint spec)

---

## Acceptance Criteria

- [ ] Endpoint `POST /api/events/:id/reminder` created and working
- [ ] Accepts request body with reminder time preference
- [ ] Creates entry in `event_reminders` table
- [ ] Returns JSON: `{ success: true, data: { reminder_set: true, time: "...", ... } }`
- [ ] Validates time is one of: 15min, 1hour, 1day
- [ ] Returns 400 if invalid time
- [ ] Returns 404 if event doesn't exist
- [ ] Returns 400 if ID is invalid
- [ ] Includes reminder count in response
- [ ] Response time < 100ms
- [ ] No authentication required for MVP
- [ ] Logs reminders for analysis
- [ ] Error handling complete

---

## Database Changes

**New Table: `event_reminders`**

```sql
CREATE TABLE IF NOT EXISTS event_reminders (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  event_id INTEGER NOT NULL,
  reminder_time TEXT NOT NULL, -- '15min', '1hour', '1day'
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (event_id) REFERENCES events(id)
);

CREATE INDEX idx_event_reminders_event_id ON event_reminders(event_id);
CREATE INDEX idx_event_reminders_time ON event_reminders(reminder_time);
```

---

## Endpoint Specification

**URL:** `POST /api/events/:id/reminder`

**Request Body:**

```json
{
  "time": "1hour"
}
```

**Valid Times:**

- `"15min"` - 15 minutes before event
- `"1hour"` - 1 hour before event
- `"1day"` - 1 day before event

**Response (Success 200):**

```json
{
  "success": true,
  "data": {
    "reminder_set": true,
    "time": "1hour",
    "event_id": 1,
    "created_at": "2024-03-30T19:30:45.123Z",
    "reminder_count": 3
  }
}
```

**Response (Invalid Time 400):**

```json
{
  "success": false,
  "error": "Invalid reminder time. Must be one of: 15min, 1hour, 1day"
}
```

**Response (Event Not Found 404):**

```json
{
  "success": false,
  "error": "Event not found"
}
```

---

## Implementation

**Route Handler:**

```typescript
// src/routes/tracking.ts
router.post('/events/:id/reminder', (req, res) => {
  const eventId = parseInt(req.params.id, 10);
  const { time } = req.body;

  // Validation
  if (isNaN(eventId)) {
    return res.status(400).json({
      success: false,
      error: 'Invalid event ID',
    });
  }

  const validTimes = ['15min', '1hour', '1day'];
  if (!time || !validTimes.includes(time)) {
    return res.status(400).json({
      success: false,
      error: `Invalid reminder time. Must be one of: ${validTimes.join(', ')}`,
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

    // Insert reminder record
    db.prepare(
      `
      INSERT INTO event_reminders (event_id, reminder_time, created_at)
      VALUES (?, ?, datetime('now'))
    `,
    ).run(eventId, time);

    // Get reminder count
    const reminderCount = db
      .prepare(
        'SELECT COUNT(*) as count FROM event_reminders WHERE event_id = ?',
      )
      .get(eventId).count;

    const createdAt = new Date().toISOString();

    res.json({
      success: true,
      data: {
        reminder_set: true,
        time,
        event_id: eventId,
        created_at: createdAt,
        reminder_count: reminderCount,
      },
    });

    console.debug(`Reminder set for event ${eventId} at ${time}`);
  } catch (error) {
    console.error('Reminder endpoint error:', error);
    res.status(500).json({
      success: false,
      error: 'Failed to set reminder',
    });
  }
});
```

---

## Analytics & Future Use

**Metrics Tracked:**

- Reminder count per event (engagement interest)
- Reminder time preferences (15min, 1hour, 1day distribution)
- Total reminders set (engagement metric)

**Future Enhancement:**

```typescript
// Analytics query (post-MVP)
db.prepare(
  `
  SELECT 
    reminder_time, 
    COUNT(*) as count 
  FROM event_reminders 
  GROUP BY reminder_time
`,
).all();
```

---

## Testing

**Unit Tests:**

```typescript
test('POST /api/events/1/reminder returns success', async () => {
  const response = await request(app)
    .post('/api/events/1/reminder')
    .send({ time: '1hour' })
    .expect(200);

  expect(response.body.success).toBe(true);
  expect(response.body.data.time).toBe('1hour');
});

test('POST /api/events/1/reminder with invalid time returns 400', async () => {
  const response = await request(app)
    .post('/api/events/1/reminder')
    .send({ time: '2hours' })
    .expect(400);

  expect(response.body.error).toContain('Invalid reminder time');
});

test('POST /api/events/1/reminder increments reminder count', async () => {
  await request(app).post('/api/events/1/reminder').send({ time: '15min' });

  const response = await request(app)
    .post('/api/events/1/reminder')
    .send({ time: '1hour' });

  expect(response.body.data.reminder_count).toBe(2);
});
```

---

## Definition of Done

- [ ] Endpoint created and tested
- [ ] Database table created
- [ ] Time validation working
- [ ] Response format matches spec
- [ ] Reminder count calculated correctly
- [ ] Error cases handled (404, 400)
- [ ] Database records created
- [ ] Performance tested (< 100ms)
- [ ] Logging added
- [ ] Unit tests passing
- [ ] Code reviewed

---

## Integration

This endpoint is called from:

- FRONTEND-RE-001: Set Reminder button component

---

## Links

- [Feature Spec: Set Reminder](../management/product/7.%20FEATURE_SPEC_Set_Reminder.md)
- [API Design](../management/product/6.%20API_DESIGN.md#post-apieventsidreminder)
- BACKEND-VE-001 (database setup)
