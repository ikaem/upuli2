# Ticket: Frontend - Integration Testing (Events List & Details)

**ID:** FRONTEND-VE-004  
**Feature:** View Events  
**Priority:** High  
**Story Points:** 5  
**Depends On:** FRONTEND-VE-001, FRONTEND-VE-002, FRONTEND-VE-003, BACKEND-VE-002, BACKEND-VE-003  
**Status:** Not Started

---

## Description

Test the complete View Events feature: backend API endpoints + frontend components work together. Covers both UI component behavior and API integration.

**Related Docs:**

- Feature Spec: View Events
- API Design

---

## Test Coverage

### Integration Tests

**Test Suite 1: Events List Page**

- [ ] Events list loads on app startup
- [ ] API successfully fetches events from backend
- [ ] Event data correctly displays in list
- [ ] Events are sorted by date (nearest first)
- [ ] Pagination works (20 events per page, can load next page)
- [ ] Clicking event navigates to detail page
- [ ] Scrolling shows more events
- [ ] Empty state displays when no events
- [ ] Error message shows if API fails
- [ ] Retry button works after API failure

**Test Suite 2: Event Details Page**

- [ ] Clicking event from list opens details page
- [ ] Event details match API response
- [ ] All fields display correctly (name, date, time, location, cost, description)
- [ ] Organizer card displays if info available
- [ ] Organizer card hidden if info missing
- [ ] Back button returns to list
- [ ] Error message if event not found (404)
- [ ] Image displays if URL available
- [ ] Missing fields don't break layout

**Test Suite 3: API Integration**

- [ ] GET /api/events returns 200 with correct data shape
- [ ] GET /api/events/:id returns 200 with event details
- [ ] Response times are < 1 second (performance)
- [ ] Network errors are caught and shown to user
- [ ] 404 errors handled gracefully
- [ ] 500 errors show retry option

**Test Suite 4: Mobile / Responsive**

- [ ] Lists display properly on 375px width (iPhone SE)
- [ ] Lists display properly on 768px width (tablet)
- [ ] Lists display properly on 1024px+ width (desktop)
- [ ] Touch targets are 44x44px minimum
- [ ] Scrolling smooth on mobile
- [ ] Details page responsive on mobile/desktop

**Test Suite 5: Accessibility**

- [ ] Event cards have readable text contrast (WCAG AA)
- [ ] Buttons have accessible labels
- [ ] Page structure uses semantic HTML (headings, lists)
- [ ] Keyboard navigation works (Tab through buttons)
- [ ] Screen reader announces event names correctly

---

## Test Types

### Unit Tests

**EventsList Component**

```typescript
test('renders events from props', () => {
  const events = [{ id: 1, name: 'Event 1', ... }];
  const { container } = render(EventsList, { props: { events } });
  expect(container.textContent).toContain('Event 1');
});

test('event card clicks navigate to details', () => {
  // mock navigation
  const events = [{ id: 1, ... }];
  const { getByText } = render(EventsList, { props: { events } });
  fireEvent.click(getByText('Event 1'));
  expect(navigate).toHaveBeenCalledWith('/events/1');
});
```

### Integration Tests

**API Client + Component**

```typescript
test('EventsList fetches from API on mount', async () => {
  render(EventsList);
  await waitFor(() => {
    expect(fetch).toHaveBeenCalledWith('/api/events?limit=20&offset=0');
  });
});

test('EventsList handles API error', async () => {
  fetch.mockRejectedValueOnce(new Error('Network error'));
  render(EventsList);
  await waitFor(() => {
    expect(screen.getByText(/Network error/)).toBeInTheDocument();
  });
});
```

### E2E Tests

**Full User Flow**

```typescript
test('User can browse events and view details', async () => {
  // Load app
  await page.goto('/');

  // Wait for events to load
  await page.waitForSelector('[data-test="event-card"]');

  // Click first event
  await page.click('[data-test="event-card"]:first-child');

  // Verify on details page
  expect(page.url()).toContain('/events/');
  expect(await page.textContent()).toContain('Event Details');

  // Click back
  await page.click('[data-test="back-button"]');

  // Should return to list
  expect(page.url()).toEqual('/');
});
```

---

## Test Tools & Setup

**Tools:**

- Vitest (unit/component tests)
- React Testing Library or Testing Library/Svelte (component testing)
- Playwright or Puppeteer (E2E tests)

**Setup:**

```bash
npm install --save-dev vitest @testing-library/svelte @testing-library/jest-dom
# or
npm install --save-dev playwright
```

**Test Files:**

```
tests/
  unit/
    EventsList.test.ts
    EventDetail.test.ts
    api-client.test.ts
  integration/
    events-flow.test.ts
  e2e/
    events-browse.spec.ts
```

---

## Acceptance Criteria

- [ ] All unit tests pass (80%+ code coverage)
- [ ] All integration tests pass
- [ ] E2E test: user can browse events → click event → see details → go back
- [ ] E2E test: pagination works end-to-end
- [ ] API response times verified < 1s
- [ ] Mobile responsive tests pass on 375px/768px/1024px
- [ ] Accessibility tests pass (WCAG AA color contrast, semantic HTML)
- [ ] No console errors/warnings during tests
- [ ] All tests documented
- [ ] CI/CD can run all tests

---

## Test Data

**Use seed data from BACKEND-VE-003:**

- 20-30 sample events already in database
- Varied dates, costs, categories
- Realistic organizer info

**Test Database:**

- Create separate test database (don't modify prod data)
- Seed test data before each E2E test
- Clean up after tests

---

## Performance Requirements

From Feature Spec (View Events):

- [ ] List loads in < 2 seconds
- [ ] Scrolling is smooth (60 FPS)
- [ ] Details page loads in < 1 second per event
- [ ] API responds < 500ms

**Measurement Tools:**

```typescript
// Measure API response
const start = performance.now();
const events = await getAllEvents();
const duration = performance.now() - start;
console.log(`API took ${duration}ms`);
```

---

## Manual QA Checklist

**Before Running Automated Tests:**

- [ ] Start backend server: `npm run server`
- [ ] Start frontend dev server: `npm run dev`
- [ ] Open browser to http://localhost:5173
- [ ] Manually refresh → events load
- [ ] Click event → details page works
- [ ] Back button → list shows
- [ ] Test on mobile simulator (DevTools)
- [ ] Test on actual phone if possible

---

## CI/CD Integration

**GitHub Actions Workflow:**

```yaml
name: Test View Events Feature
on: push
jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - uses: actions/setup-node@v3
        with:
          node-version: '18'
      - run: npm ci
      - run: npm run test:unit
      - run: npm run test:integration
      - run: npm run test:e2e
```

---

## Definition of Done

- [ ] All test suites created
- [ ] All tests passing
- [ ] Code coverage > 80%
- [ ] E2E tests automated and passing
- [ ] Performance benchmarks met
- [ ] CI/CD tests green
- [ ] Documentation updated with test instructions
- [ ] Code reviewed

---

## Links

- [Feature Spec: View Events](../management/product/5.%20FEATURE_SPEC_View_Events.md)
- [API Design](../management/product/6.%20API_DESIGN.md)
- FRONTEND-VE-003 (API Client)
- BACKEND-VE-002 (API Endpoint)
