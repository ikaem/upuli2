# Ticket: Backend - Build Web Scraper for INK Theatre Events

**ID:** BACKEND-VE-003C  
**Feature:** View Events  
**Priority:** 🔴 CRITICAL (MVP data source #2)  
**Story Points:** 8  
**Depends On:** BACKEND-VE-001 (database schema)  
**Status:** Not Started

---

## Description

Build a web scraper to extract events from the civic theatre website (INK - https://www.ink.hr/raspored/). This provides diverse event data (theatre, dance, music, performances) for MVP launch. Combined with GKC Pula library events, users get a rich event calendar.

**Related Docs:**

- API Design (database schema)
- Source: https://www.ink.hr/raspored/

---

## Acceptance Criteria

- [ ] Scraper successfully fetches events from INK website
- [ ] Parses event title, date, time, program type, organizer, ticket price
- [ ] Maps scraped data to our event schema (events table)
- [ ] Extracts 20-30 upcoming theatre/performance events for MVP
- [ ] Gracefully handles missing fields (price, organizer, etc.)
- [ ] Stores events in database with correct schema
- [ ] No duplicate events (checks by title + date)
- [ ] Logs scraping progress and errors
- [ ] Can be run standalone: `npm run scrape:ink`
- [ ] Completes in < 60 seconds
- [ ] Error handling: timeouts, network failures, parsing errors
- [ ] Result: 20-30 real theatre events in database ready for MVP

---

## Website Structure Analysis

**Source URL:** https://www.ink.hr/raspored/

**Event List Layout:**

- Main page shows upcoming theatre performances for current month
- Each event has: title, date, time, image, program type, organizer, ticket link
- All events are venue-based (INK theatre in Pula)
- Pagination: Can load multiple months

**Event Details:**

- Title: Linked heading (e.g., "O ŽIVOTU RADNICE KRAJEM DVADESETOG STOLJEĆA")
- Date: Format "DD. mjeseca YYYY" (e.g., "27. ožujka 2026.")
- Time: Format "HH:MM" (e.g., "20:00")
- Program Type: Text badge (e.g., "REPRIZA", "PREMIJERA")
- Program Category: (e.g., "Program INK", "Partnerski program", "Komercijalni program")
- Organizer/Producer: Text (e.g., "Elvis Stanić", "REPRIZA", "Kerekesh teatar")
- Image: Event poster
- Ticket link: URL with price (e.g., "KUPI ULAZNICU (1€)") or status "RASPRODANO" (sold out)
- Full details: Available on event detail page (click through from listing)

---

## Data Mapping

**INK Fields → Events Table:**

```
scraped "title"          → events.name
scraped "date"           → events.start_date (convert DD. mjeseca YYYY to YYYY-MM-DD)
scraped "time"           → events.start_time
"INK, Pula"              → events.location (all events at INK)
scraped "description"    → events.description (program type + organizer + category)
scraped "category"       → events.category (Theatre/Dance/Music/Performance)
scraped "organizer"      → events.organizer_name
""                       → events.organizer_email (not available)
"+385 52 212 314"        → events.organizer_phone (INK contact)
event poster URL         → events.image_url
scraped "price" or 0     → events.cost (extract from ticket link)
null                     → events.attendee_count (estimate or leave null)
```

---

## Month Conversion

Croatian months to numbers:

```
siječnja = 01 (January)
veljače = 02 (February)
ožujka = 03 (March)
travnja = 04 (April)
svibnja = 05 (May)
lipnja = 06 (June)
srpnja = 07 (July)
kolovoza = 08 (August)
rujna = 09 (September)
listopada = 10 (October)
studenog = 11 (November)
prosinca = 12 (December)
```

---

## Implementation Notes

### Option A: Node.js + Cheerio (Recommended)

Same approach as GKC scraper, with month name conversion for dates.

**Pseudo-code:**

```typescript
async function scrapeINKEvents() {
  const url = 'https://www.ink.hr/raspored/';
  const response = await fetch(url);
  const html = await response.text();
  const $ = cheerio.load(html);

  const events = [];

  // Find event containers
  $('.event-item, article').each((i, el) => {
    const $el = $(el);
    const title = $el.find('h3, a').text().trim();
    const dateStr = $el.find('.date, time').text().trim(); // "27. ožujka 2026."
    const timeStr = $el.find('.time').text().trim(); // "20:00"
    const organizer = $el.find('.organizer, .producer').text().trim();
    const price = $el.find('price, .ticket').text().trim();
    const imageUrl = $el.find('img').attr('src');
    const description = $el.find('.description, .type').text().trim();

    events.push({
      name: title,
      start_date: parseCroatianDate(dateStr), // "2026-03-27"
      start_time: timeStr || '20:00',
      location: 'INK, Pula',
      description,
      cost: parsePrice(price),
      category: 'Theatre',
      organizer_name: organizer || 'INK',
      organizer_phone: '+385 52 212 314',
      image_url: imageUrl,
      attendee_count: null,
    });
  });

  return events;
}

function parseCroatianDate(dateStr) {
  // "27. ožujka 2026." → "2026-03-27"
  const months = {
    siječnja: '01',
    veljače: '02',
    ožujka: '03',
    travnja: '04',
    svibnja: '05',
    lipnja: '06',
    srpnja: '07',
    kolovoza: '08',
    rujna: '09',
    listopada: '10',
    studenog: '11',
    prosinca: '12',
  };

  const match = dateStr.match(/(\d+)\.\s+([a-z]{6,8})\s+(\d{4})/);
  if (match) {
    const day = match[1].padStart(2, '0');
    const month = months[match[2]];
    const year = match[3];
    return `${year}-${month}-${day}`;
  }
  return null;
}

function parsePrice(priceStr) {
  // "KUPI ULAZNICU (1€)" → 1
  const match = priceStr.match(/\((\d+)€\)/);
  return match ? parseInt(match[1], 10) : 0;
}
```

---

## Challenges & Solutions

| Challenge             | Solution                             |
| --------------------- | ------------------------------------ |
| Croatian month names  | Use lookup map for conversion        |
| Multiple date formats | Try regex patterns for flexibility   |
| Sold out events       | Parse "RASPRODANO" and skip or mark  |
| Dynamic loading       | May need Puppeteer if JS-heavy       |
| Pagination            | Loop through months if needed        |
| Image URLs            | May be relative, convert to absolute |

---

## Database Upsert Logic

Same as GKC scraper: check for duplicate by (title + date), update if exists, insert if new.

---

## Script Configuration

**package.json:**

```json
{
  "scripts": {
    "scrape:gkc": "tsx src/scripts/scraper-gkc-pula.ts",
    "scrape:ink": "tsx src/scripts/scraper-ink.ts",
    "scrape:all": "npm run scrape:gkc && npm run scrape:ink"
  }
}
```

---

## Combined Data Strategy

**After both scrapers run:**

- 30-50 library events (GKC Pula)
- 20-30 theatre events (INK)
- **Total: 50-80 diverse events for MVP**
- Categories: Literature, Music, Community, Theatre, Dance, Performances
- Cost range: €0 (free library) to €20+ (theatre tickets)
- Organizers: Mix of cultural institutions and independent producers
- Time variety: Daytime (library workshops) and evening (theatre shows)

---

## Definition of Done

- [ ] Scraper code written
- [ ] Croatian date parsing working
- [ ] Scraper successfully fetches INK events
- [ ] 20-30 theatre events populated into database
- [ ] No duplicates with GKC events
- [ ] Price parsing working (€0 → 0, €5 → 5, etc.)
- [ ] Image URLs captured
- [ ] npm run scrape:ink works end-to-end
- [ ] Error handling tested
- [ ] Logs show progress
- [ ] Code reviewed
- [ ] Works with both scrapers: `npm run scrape:all`

---

## Integration with GKC Scraper

**Standalone runs:**

```bash
npm run scrape:gkc    # Just library events
npm run scrape:ink    # Just theatre events
npm run scrape:all    # Both sources
```

**In CI/CD:**

```bash
npm run scrape:all    # Run both on app startup or schedule
```

---

## Future Enhancements

**Post-MVP:**

- Additional sources: Eventbrite, Meetup, municipal tourism
- Automatic scheduled scraping for both sources
- Deduplication if same event listed in multiple places
- Category filtering based on organizer/type
- Cost-based search/filtering

---

## Links

- [INK Raspored (Schedule)](https://www.ink.hr/raspored/)
- [INK Kontakt](https://www.ink.hr/lokacija-i-kontakt/)
- [API Design: Database Schema](../management/product/6.%20API_DESIGN.md#database-schema)
- BACKEND-VE-001 (database setup)
- BACKEND-VE-003A (GKC Pula scraper)
