# Ticket: Backend - Implement POST /api/events/:id/share Endpoint

**ID:** BACKEND-SH-001  
**Feature:** Share Event  
**Priority:** High (SHOULD HAVE - growth driver)  
**Story Points:** 3  
**Depends On:** BACKEND-VE-001  
**Status:** Not Started

---

## Description

Create backend endpoint to track when users share events on social platforms. This analytics data helps understand which events are most compelling/shareable and drives discovery through friend networks.

**Related Docs:**

- Feature Spec: Share Event
- API Design (endpoint spec)

---

## Acceptance Criteria

- [ ] Endpoint `POST /api/events/:id/share` created and working
- [ ] Accepts request body with shared platform
- [ ] Creates entry in `event_shares` table
- [ ] Returns JSON: `{ success: true, data: { shared: true, shared_at: "...", platform: "..." } }`
- [ ] Validates platform is one of: whatsapp, facebook, sms, copy
- [ ] Returns 400 if invalid platform
- [ ] Returns 404 if event doesn't exist
- [ ] Returns 400 if ID is invalid
- [ ] Includes share count in response
- [ ] Response time < 100ms
- [ ] No authentication required for MVP
- [ ] Logs share events for analysis
- [ ] Error handling complete

---

## Database Changes

**New Table: `event_shares`**

```sql
CREATE TABLE IF NOT EXISTS event_shares (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  event_id INTEGER NOT NULL,
  platform TEXT NOT NULL, -- 'whatsapp', 'facebook', 'sms', 'copy'
  shared_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (event_id) REFERENCES events(id)
);

CREATE INDEX idx_event_shares_event_id ON event_shares(event_id);
CREATE INDEX idx_event_shares_platform ON event_shares(platform);
```

---

## Endpoint Specification

**URL:** `POST /api/events/:id/share`

**Request Body:**

```json
{
  "platform": "whatsapp"
}
```

**Valid Platforms:**

- `"whatsapp"` - WhatsApp share
- `"facebook"` - Facebook share
- `"sms"` - SMS/text message
- `"copy"` - Copy link to clipboard

**Response (Success 200):**

```json
{
  "success": true,
  "data": {
    "shared": true,
    "shared_at": "2024-03-30T19:30:45.123Z",
    "platform": "whatsapp",
    "event_id": 1,
    "share_count": 5
  }
}
```

**Response (Invalid Platform 400):**

```json
{
  "success": false,
  "error": "Invalid platform. Must be one of: whatsapp, facebook, sms, copy"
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
router.post('/events/:id/share', (req, res) => {
  const eventId = parseInt(req.params.id, 10);
  const { platform } = req.body;

  // Validation
  if (isNaN(eventId)) {
    return res.status(400).json({
      success: false,
      error: 'Invalid event ID',
    });
  }

  const validPlatforms = ['whatsapp', 'facebook', 'sms', 'copy'];
  if (!platform || !validPlatforms.includes(platform)) {
    return res.status(400).json({
      success: false,
      error: `Invalid platform. Must be one of: ${validPlatforms.join(', ')}`,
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

    // Insert share record
    db.prepare(
      `
      INSERT INTO event_shares (event_id, platform, shared_at)
      VALUES (?, ?, datetime('now'))
    `,
    ).run(eventId, platform);

    // Get share count
    const shareCount = db
      .prepare('SELECT COUNT(*) as count FROM event_shares WHERE event_id = ?')
      .get(eventId).count;

    const sharedAt = new Date().toISOString();

    res.json({
      success: true,
      data: {
        shared: true,
        shared_at: sharedAt,
        platform,
        event_id: eventId,
        share_count: shareCount,
      },
    });

    console.debug(`Event ${eventId} shared via ${platform}`);
  } catch (error) {
    console.error('Share endpoint error:', error);
    res.status(500).json({
      success: false,
      error: 'Failed to record share',
    });
  }
});
```

---

## Analytics & Future Use

**Metrics Tracked:**

- Share count per event (popularity)
- Share count by platform (which platforms work?)
- Total shares (growth indicator)

**Future Enhancement:**

```typescript
// Analytics query (post-MVP)
db.prepare(
  `
  SELECT 
    platform, 
    COUNT(*) as count 
  FROM event_shares 
  WHERE shared_at > datetime('now', '-7 days')
  GROUP BY platform
`,
).all();
```

---

## Testing

**Unit Tests:**

```typescript
test('POST /api/events/1/share returns success', async () => {
  const response = await request(app)
    .post('/api/events/1/share')
    .send({ platform: 'whatsapp' })
    .expect(200);

  expect(response.body.success).toBe(true);
  expect(response.body.data.platform).toBe('whatsapp');
});

test('POST /api/events/1/share with invalid platform returns 400', async () => {
  const response = await request(app)
    .post('/api/events/1/share')
    .send({ platform: 'twitter' })
    .expect(400);

  expect(response.body.error).toContain('Invalid platform');
});

test('POST /api/events/1/share increments share count', async () => {
  await request(app).post('/api/events/1/share').send({ platform: 'whatsapp' });

  const response = await request(app)
    .post('/api/events/1/share')
    .send({ platform: 'facebook' });

  expect(response.body.data.share_count).toBe(2);
});
```

---

## Definition of Done

- [ ] Endpoint created and tested
- [ ] Database table created
- [ ] Platform validation working
- [ ] Response format matches spec
- [ ] Share count calculated correctly
- [ ] Error cases handled (404, 400)
- [ ] Database records created
- [ ] Performance tested (< 100ms)
- [ ] Logging added
- [ ] Unit tests passing
- [ ] Code reviewed

---

## Integration

This endpoint is called from:

- FRONTEND-SH-001: Share Event button component

---

## Links

- [Feature Spec: Share Event](../management/product/6.%20FEATURE_SPEC_Share_Event.md)
- [API Design](../management/product/6.%20API_DESIGN.md#post-apieventsidshare)
- BACKEND-VE-001 (database setup)
