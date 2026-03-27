# Ticket: Backend - Set up Events Database Schema

**ID:** BACKEND-VE-001  
**Feature:** View Events  
**Priority:** Critical (blocking)  
**Story Points:** 3  
**Status:** Not Started

---

## Description

Create the database schema for storing events data. This is foundational for all event-related features.

**Related Docs:**

- API Design Doc (Section 12: Database Schema)
- Feature Spec: View Events

---

## Acceptance Criteria

- [ ] `events` table created with all required columns (id, name, start_date, start_time, end_date, end_time, location, description, cost, category, organizer, organizer_phone, organizer_email, organizer_website, image_url, attendee_count, created_at, updated_at)
- [ ] Proper data types for each column (VARCHAR, DATE, TIME, INT, TIMESTAMP, etc.)
- [ ] Index created on `start_date` for query performance
- [ ] Foreign keys established (if needed)
- [ ] Table can handle 1000+ events without performance issues
- [ ] Seed data: Load 20-30 sample events from `/data/sample_events.json` or manually
- [ ] Database connection verified in Node backend

---

## Technical Details

```sql
CREATE TABLE events (
  id INT PRIMARY KEY AUTO_INCREMENT,
  name VARCHAR(200) NOT NULL,
  start_date DATE NOT NULL,
  start_time TIME NOT NULL,
  end_date DATE NOT NULL,
  end_time TIME NOT NULL,
  location VARCHAR(255) NOT NULL,
  description TEXT NOT NULL,
  cost VARCHAR(50),
  category VARCHAR(50),
  organizer VARCHAR(255),
  organizer_phone VARCHAR(20),
  organizer_email VARCHAR(255),
  organizer_website VARCHAR(255),
  image_url VARCHAR(255),
  attendee_count INT DEFAULT 0,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_date (start_date)
);
```

---

## Dev Notes

- Use SQLite for MVP (no external database needed)
- Schema should match API Design Doc exactly
- Create migration file: `migrations/001_create_events_table.js`
- Seed some test data for manual testing

---

## Definition of Done

- [ ] Migration runs successfully
- [ ] Table structure verified
- [ ] 20+ sample events added
- [ ] Query `SELECT * FROM events ORDER BY start_date LIMIT 20` returns results
- [ ] No console errors or warnings

---

## Links

- [Feature Spec: View Events](../management/product/5.%20FEATURE_SPEC_View_Events.md)
- [API Design - Database Schema](../management/product/6.%20API_DESIGN.md#12-database-schema)
