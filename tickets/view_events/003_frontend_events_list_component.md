# Ticket: Frontend - Create Events List Component

**ID:** FRONTEND-VE-001  
**Feature:** View Events  
**Priority:** Critical (blocks UI)  
**Story Points:** 5  
**Depends On:** BACKEND-VE-002 (needs API ready)  
**Status:** Not Started

---

## Description

Build the main events list component displayed when users open the app. This is the core MVP UI.

**Related Docs:**

- Feature Spec: View Events (Section 5: UI Design)
- User Flows (Flow 1: Discovery & Browse)

---

## Acceptance Criteria

- [ ] Component renders list of events
- [ ] Each event displays: name, date, time, location, cost
- [ ] UI matches design mockup in feature spec
- [ ] List is scrollable
- [ ] Scrolling is smooth (no jank with 50+ events)
- [ ] Clicking event navigates to event details page
- [ ] Header shows app name "Local Events" with Home | Saved tabs
- [ ] Empty state: Shows "No events yet. Check back soon!" if list is empty
- [ ] Loading state: Shows spinner while fetching events
- [ ] Responsive on mobile (< 768px) and desktop (> 768px)
- [ ] Works on iOS Safari and Android Chrome

---

## Component Structure

**Main Component:** `EventsList.svelte`

**Sub-components:**

- `EventCard.svelte` - Individual event item
- `EventListHeader.svelte` - Header with tabs
- `LoadingSpinner.svelte` - Loading state
- `EmptyState.svelte` - No events message

---

## UI Requirements

**EventCard Display:**

- Event name (bold, truncate if long)
- Date formatted: "Sat, Mar 30" or "Today" or "Tomorrow"
- Time: "7:00 PM"
- Location: "Central Park"
- Cost: "Free" or "$15" (badge style)
- Clickable area entire card

**List Layout:**

- 1 column on mobile
- Padding: 16px
- Event card spacing: 12px between items
- Scrollable container

---

## Styling

Use Tailwind CSS or vanilla CSS (choose based on project setup):

- Colors: Match design system (if exists, otherwise reasonable defaults)
- Font sizes: Readable on mobile (min 14px for body text)
- Touch targets: Min 44x44px for click areas

---

## Related Files to Create

```
src/
  frontend/
    components/
      EventsList.svelte
      EventCard.svelte
      EventListHeader.svelte
      LoadingSpinner.svelte
      EmptyState.svelte
    styles/
      events-list.css (if not using Tailwind)
```

---

## Dev Notes

- Use Svelte for reactive UI
- Component should fetch events on mount
- Pass event list as prop and render
- Handle loading/error states
- Make card clickable (navigate to details)
- Test with dummy data first, then real API

---

## Definition of Done

- [ ] Component renders with mock data
- [ ] Component fetches from API when ready
- [ ] Scrolling smooth
- [ ] Responsive on mobile + desktop
- [ ] Clicking event navigates to details
- [ ] Empty state displays when no events
- [ ] Loading spinner shows while fetching
- [ ] No console errors/warnings
- [ ] Code reviewed

---

## Acceptance Tests

```
Feature: View Events List
  Scenario: User opens app
    Given app is loaded
    When user sees home page
    Then list of events is displayed
    And events are sorted by date

  Scenario: User scrolls
    Given events list is loaded
    When user scrolls down
    Then more events load
    And scroll is smooth

  Scenario: User clicks event
    Given user sees event card
    When user clicks event
    Then detail page opens
    And event information is displayed
```

---

## Links

- [Feature Spec: View Events](../management/product/5.%20FEATURE_SPEC_View_Events.md)
- [User Flows: Discovery](../management/product/3.%20USER_FLOWS.md#flow-1-discovery--browse-main-flow)
