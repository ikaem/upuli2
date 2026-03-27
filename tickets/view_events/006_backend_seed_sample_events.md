# Ticket: Backend - Build Web Scraper for GKC Pula Events

**ID:** BACKEND-VE-003A  
**Feature:** View Events  
**Priority:** 🔴 CRITICAL (MVP data source)  
**Story Points:** 8  
**Depends On:** BACKEND-VE-001 (database schema)  
**Status:** Not Started

---

## Description

Build a web scraper to extract events from the municipal library website (GKC Pula - https://www.gkc-pula.hr/hr/dogadjanja/). This provides real event data for MVP launch instead of dummy data.

**Related Docs:**

- API Design (database schema)
- Source: https://www.gkc-pula.hr/hr/dogadjanja/

---

## Acceptance Criteria

- [ ] Scraper successfully fetches events from GKC Pula website
- [ ] Parses event title, date, time, location, description, category
- [ ] Maps scraped data to our event schema (events table)
- [ ] Handles pagination (GKC website has paginated event list)
- [ ] Extracts 30-50 upcoming events for MVP
- [ ] Gracefully handles missing fields (description, location, etc.)
- [ ] Stores events in database with correct schema
- [ ] No duplicate events (checks by title + date)
- [ ] Logs scraping progress and errors
- [ ] Can be run standalone: `npm run scrape:gkc`
- [ ] Completes in < 60 seconds
- [ ] Error handling: timeouts, network failures, parsing errors
- [ ] Result: 30-50 real events in database ready for MVP

---

## Website Structure Analysis

**Source URL:** https://www.gkc-pula.hr/hr/dogadjanja/

**Event List Layout:**

- Main page shows paginated list of events
- Each event has: title, date, time, location/type (Online/Kandlerova ulica 39)
- Categories: Djeca (Children), Mladi (Youth), Odrasli (Adults), Knjižničari (Librarians)
- Pagination: "Sljedeća" (Next) button

**Event Details:**

- Title (h3 heading)
- Date: Format "DD.M.26." (e.g., "23.4.26." = April 23, 2026)
- Time: Format "HH:MM" (e.g., "18:00")
- Location: Text label (e.g., "Online", address, venue name)
- Category tags: `<span class="...">Odrasli</span>` etc
- Description: First 200-300 characters
- Full link: `https://www.gkc-pula.hr/hr/dogadjanja/{id}/{slug}/`

---

## Data Mapping

**GKC Pula Fields → Events Table:**

```
scraped "title"          → events.name
scraped "date"           → events.start_date (convert DD.M.26. to YYYY-MM-DD)
scraped "time"           → events.start_time
scraped "location"       → events.location
scraped "description"    → events.description (trim to ~500 chars)
scraped "categories"     → events.category (pick primary)
"GKC Pula"               → events.organizer_name
"knjiznica.pula@gkc-pula.hr" → events.organizer_email
"+385 52 300 404"        → events.organizer_phone
null                     → events.image_url (not available on website)
null                     → events.cost (all library events are Free)
0                        → events.cost (free events)
Random 10-100            → events.attendee_count (estimate)
```

---

## Implementation Options

### Option A: Node.js + Cheerio (Simpler, recommended for MVP)

**Tools:**

- `node-fetch` or `axios` for HTTP requests
- `cheerio` for HTML parsing (jQuery-like API)
- `date-fns` for date conversion

**Pros:**

- Fast, lightweight
- Easy to debug
- No browser overhead
- Good for static HTML sites

```typescript
// src/scripts/scraper-gkc-pula.ts
import fetch from 'node-fetch';
import * as cheerio from 'cheerio';
import db from '../db/database';

async function scrapeGKCEvents() {
  const baseUrl = 'https://www.gkc-pula.hr/hr/dogadjanja/';
  let pageNum = 1;
  let events = [];

  while (pageNum <= 3) {
    // Scrape first 3 pages (~15-20 events per page)
    const url = pageNum === 1 ? baseUrl : `${baseUrl}?page=${pageNum}`;
    const response = await fetch(url);
    const html = await response.text();
    const $ = cheerio.load(html);

    // Find event containers
    $('.event-item, article, .post').each((i, el) => {
      const $el = $(el);
      const title = $el.find('h3, .title, a').text().trim();
      const dateStr = $el.find('.date, time').text().trim();
      const timeStr = $el.find('.time').text().trim();
      const location = $el.find('.location, .venue').text().trim();
      const description = $el
        .find('.description, .excerpt, p')
        .text()
        .trim()
        .slice(0, 500);
      const categories = $el.find('.category, .tag').text().trim();

      if (title && dateStr) {
        events.push({
          name: title,
          start_date: parseDate(dateStr),
          start_time: timeStr || '18:00',
          location: location || 'Gradska knjižnica Pula',
          description,
          cost: 0,
          category: categories.split(',')[0] || 'Community',
          organizer_name: 'Gradska knjižnica i čitaonica Pula',
          organizer_email: 'knjiznica.pula@gkc-pula.hr',
          organizer_phone: '+385 52 300 404',
          attendee_count: Math.random() * 90 + 10, // 10-100
        });
      }
    });

    pageNum++;
  }

  return events;
}

function parseDate(dateStr) {
  // Convert "23.4.26." to "2026-04-23"
  const [day, month] = dateStr.split('.');
  return `2026-${month.padStart(2, '0')}-${day.padStart(2, '0')}`;
}
```

### Option B: Node.js + Puppeteer (More robust, handles JavaScript)

**Tools:**

- `puppeteer` for headless browser
- Handles JavaScript rendering if needed
- More overhead, slower

**Use if:** Site uses JavaScript to load events

---

## Database Upsert Logic

```typescript
// Avoid duplicate events by checking title + date
async function upsertEvents(events) {
  let created = 0;
  let updated = 0;

  for (const event of events) {
    const existing = db
      .prepare(
        `
      SELECT id FROM events 
      WHERE name = ? AND start_date = ?
    `,
      )
      .get(event.name, event.start_date);

    if (existing) {
      db.prepare(
        `
        UPDATE events 
        SET start_time = ?, location = ?, description = ?
        WHERE id = ?
      `,
      ).run(event.start_time, event.location, event.description, existing.id);
      updated++;
    } else {
      db.prepare(
        `
        INSERT INTO events 
        (name, start_date, start_time, location, description, cost, category,
         organizer_name, organizer_email, organizer_phone, attendee_count)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
      `,
      ).run(
        event.name,
        event.start_date,
        event.start_time,
        event.location,
        event.description,
        event.cost,
        event.category,
        event.organizer_name,
        event.organizer_email,
        event.organizer_phone,
        event.attendee_count,
      );
      created++;
    }
  }

  return { created, updated };
}
```

---

## Error Handling

**Handle:**

- Network timeouts (retry 3 times)
- Invalid date formats (skip event)
- Missing required fields (title, date) — skip event
- HTML structure changes (log file for manual review)
- Partial failures (continue scraping remaining events)

```typescript
try {
  const events = await scrapeGKCEvents();
  const result = await upsertEvents(events);
  console.log(`✓ Created: ${result.created}, Updated: ${result.updated}`);
} catch (error) {
  console.error('Scraping failed:', error);
  process.exit(1);
}
```

---

## Script Configuration

**package.json:**

```json
{
  "scripts": {
    "scrape": "tsx src/scripts/scraper-gkc-pula.ts",
    "scrape:gkc": "tsx src/scripts/scraper-gkc-pula.ts"
  }
}
```

**Installation:**

```bash
npm install cheerio node-fetch date-fns
```

---

## Testing

**Manual Testing:**

```bash
npm run scrape
# Output: ✓ Created: 42, Updated: 0
sqlite3 events.db "SELECT COUNT(*) FROM events;"
# Should show 42 or more
```

**Verify data:**

```bash
npm run scrape
# Check that dates are 2026-03-27 format
# Check that times are 18:00 format
# Check that locations are populated
```

---

## Definition of Done

- [ ] Scraper code written
- [ ] Cheerio/parsing library installed
- [ ] Scraper successfully fetches GKC events
- [ ] 30-50 events populated into database
- [ ] Date/time parsing working correctly
- [ ] Location extracted (Online or address)
- [ ] No duplicates in database
- [ ] npm run scrape works end-to-end
- [ ] Error handling tested (network timeout simulation)
- [ ] Logs show progress
- [ ] Code reviewed
- [ ] Database ready for frontend testing

---

## Future Enhancements

**Post-MVP:**

- Additional data sources (other venues, Eventbrite, etc.)
- Automatic scheduled scraping (cron job)
- Data deduplication across sources
- Event image/banner extraction
- Attendance predictions

---

## Links

- [GKC Pula Events](https://www.gkc-pula.hr/hr/dogadjanja/)
- [API Design: Database Schema](../management/product/6.%20API_DESIGN.md#database-schema)
- BACKEND-VE-001 (database setup)
