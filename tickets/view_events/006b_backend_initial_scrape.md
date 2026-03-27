# Ticket: Backend - Initial Scrape & Database Population

**ID:** BACKEND-VE-003B  
**Feature:** View Events  
**Priority:** 🔴 CRITICAL (MVP launch blocker)  
**Story Points:** 2  
**Depends On:** BACKEND-VE-003A (scraper built and tested)  
**Status:** Not Started

---

## Description

Run the web scraper for the first time to populate the database with real events from GKC Pula. This prepares the database for MVP launch with actual event data.

**Related Docs:**

- BACKEND-VE-003A (scraper implementation)

---

## Acceptance Criteria

- [ ] Scraper runs successfully: `npm run scrape:gkc`
- [ ] 30-50 real events populated in database
- [ ] Database verification passes: events table has correct data
- [ ] No duplicate events
- [ ] All dates in valid format (YYYY-MM-DD)
- [ ] All times in valid format (HH:MM)
- [ ] Location field populated (library name or "Online")
- [ ] Description field populated where available
- [ ] Cost field is 0 (all library events are free)
- [ ] Organizer info: GKC Pula contact details populated
- [ ] Database ready for frontend testing
- [ ] Scraper completed in < 60 seconds

---

## Process

1. **Ensure scraper is ready:**
   - BACKEND-VE-003A is complete
   - Code reviewed and tested
   - Dependencies installed

2. **Run scraper:**

   ```bash
   npm run scrape:gkc
   ```

3. **Verify output:**

   ```bash
   sqlite3 events.db "SELECT COUNT(*) FROM events;"
   # Output: ~40 (or however many events scraped)
   ```

4. **Sample data verification:**

   ```bash
   sqlite3 events.db "SELECT name, start_date, start_time, location FROM events LIMIT 5;"
   ```

5. **Check for issues:**
   - Dates in correct format?
   - Times populated?
   - Locations present?
   - No obviously malformed data?
   - No duplicate event titles?

---

## Validation Queries

**Count events:**

```sql
SELECT COUNT(*) as total FROM events;
```

**Check date format:**

```sql
SELECT COUNT(*) FROM events WHERE start_date NOT LIKE '2026-__-__';
```

(Should return 0 if all dates valid)

**Check time format:**

```sql
SELECT COUNT(*) FROM events WHERE start_time NOT LIKE '__:__';
```

(Should return 0 if all times valid)

**Check for duplicates:**

```sql
SELECT name, start_date, COUNT(*)
FROM events
GROUP BY name, start_date
HAVING COUNT(*) > 1;
```

(Should return empty result)

**Sample events display:**

```sql
SELECT name, start_date, start_time, location, cost
FROM events
ORDER BY start_date ASC
LIMIT 10;
```

---

## Expected Results

After running this ticket, database should have:

```
✓ 30-50 real events from GKC Pula
✓ Dates span March-April 2026
✓ Times vary (10:30, 18:00, etc.)
✓ Locations: "Online" or "Gradska knjižnica Pula"
✓ All free (cost = 0)
✓ Categories: Djeca, Mladi, Odrasli, Knjižničari
✓ Descriptions available for most events
✓ Contact info: GKC Pula details
```

---

## Troubleshooting

**No events found?**

- Check website structure hasn't changed
- Verify network connectivity
- Check scraper logs for parsing errors
- Review BACKEND-VE-003A code

**Duplicate events?**

- Delete database: `rm events.db`
- Recreate schema: `npm run db:init`
- Run scraper again

**Date/time parsing errors?**

- Check format: "23.4.26." → should parse to 2026-04-23
- Check time: "18:00" → should stay as "18:00"
- Review parseDate() function in BACKEND-VE-003A

**Timeout errors?**

- Network issue or site too slow
- Increase timeout in scraper
- Try running during off-peak hours

---

## Definition of Done

- [ ] Scraper runs successfully
- [ ] 30-50 events in database
- [ ] All validation queries pass
- [ ] No duplicates
- [ ] Data quality verified
- [ ] Database ready for e2e testing
- [ ] Frontend team can start integration testing

---

## Next Steps After This Ticket

1. **FRONTEND-VE-001** - Frontend developers can now start building UI with real data
2. **FRONTEND-VE-003** - API client created
3. **Integration testing** - Full end-to-end workflow testing

---

## Links

- BACKEND-VE-003A (scraper implementation)
- [GKC Pula Events Source](https://www.gkc-pula.hr/hr/dogadjanja/)
