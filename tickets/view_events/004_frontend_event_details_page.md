# Ticket: Frontend - Create Event Details Page Component

**ID:** FRONTEND-VE-002  
**Feature:** View Events  
**Priority:** Critical (blocks detail view)  
**Story Points:** 5  
**Depends On:** BACKEND-VE-002, FRONTEND-VE-001  
**Status:** Not Started

---

## Description

Build the event details page component that displays full information about a single event when user clicks from the list.

**Related Docs:**

- Feature Spec: Event Details (full spec)
- User Flows (Flow 1: Discovery & Browse)

---

## Acceptance Criteria

- [ ] Component displays event name prominently at top
- [ ] Shows date and time in readable format
- [ ] Shows location with street address
- [ ] Displays full description/details
- [ ] Shows cost (Free or $ amount)
- [ ] Shows event category (if available)
- [ ] Shows organizer contact info (name, email, phone if available)
- [ ] Shows attendee count (if available)
- [ ] Has Back button to return to list
- [ ] Has "Save Event" button (calls save endpoint - see FEATURE_SPEC_Save_Event)
- [ ] Has Share button (calls share endpoint - see FEATURE_SPEC_Share_Event)
- [ ] Has Set Reminder button (calls reminder endpoint - see FEATURE_SPEC_Set_Reminder)
- [ ] Shows event image/banner if available
- [ ] Page is responsive on mobile and desktop
- [ ] Handles missing fields gracefully (doesn't crash)
- [ ] Shows loading state while fetching event data
- [ ] Handles error state (event not found, network error)

---

## Component Structure

**Main Component:** `EventDetail.svelte`

**Sub-components:**

- `EventHeader.svelte` - Header with back button, name, date/time
- `EventImage.svelte` - Banner image or placeholder
- `EventInfo.svelte` - Main details section
- `EventOrganizerCard.svelte` - Organizer contact info
- `EventActionButtons.svelte` - Save, Share, Remind buttons

---

## UI Requirements

**Page Layout:**

- Full viewport height
- Scrollable if content > viewport
- Header sticky at top with back button

**Section Breakdown:**

1. **Header**: App name, back button
2. **Event Image**: Banner or placeholder (300px height on mobile)
3. **Event Title**: Largest text, bold
4. **Meta Info**: Date | Time | Location in compact format
5. **Cost Badge**: Prominent, colored (green for Free, other color for paid)
6. **Description**: Full text, wrapped
7. **Organizer Card**: Contact details
8. **Attendee Count**: "X people going"
9. **Action Buttons**: Save | Share | Remind (full width on mobile)

---

## Data Fetching

Component receives event ID from route parameter:

- Route: `/events/:id`
- On mount: Fetch event from `GET /api/events/:id`
- Display loading spinner while fetching
- Show error message if fetch fails

**Response Format** (from API_DESIGN.md):

```json
{
  "success": true,
  "data": {
    "id": 1,
    "name": "Jazz Night",
    "start_date": "2024-03-30",
    "start_time": "19:00",
    "end_time": "22:00",
    "location": "Downtown Jazz Club, 123 Main St",
    "description": "...",
    "cost": 0,
    "category": "Music",
    "organizer_name": "John Doe",
    "organizer_email": "john@example.com",
    "organizer_phone": "555-1234",
    "image_url": "https://...",
    "attendee_count": 45
  }
}
```

---

## Action Button Behavior

- **Save Event**: Call `POST /api/events/:id/save`, show "Saved ✓" feedback
- **Share Event**: Open share dialog/bottom sheet with platform options
- **Set Reminder**: Open modal with reminder time options (15min, 1hr, 1day)

---

## Error Handling

- **404 Not Found**: Show "Event not found" message with back button
- **Network Error**: Show retry button
- **Missing Optional Fields**: Hide that section (e.g., if no organizer, don't show organizer card)

---

## Related Files to Create

```
src/
  frontend/
    pages/
      EventDetail.svelte
    components/
      EventHeader.svelte
      EventImage.svelte
      EventInfo.svelte
      EventOrganizerCard.svelte
      EventActionButtons.svelte
```

---

## Dev Notes

- Component receives `event_id` from route: `$page.params.id`
- Fetch event data on component mount
- Handle loading/error/success states
- Action buttons will integrate with other features (Save/Share/Remind)
- Image URL from API should be validated/sanitized
- Test with missing fields to ensure graceful degradation

---

## Definition of Done

- [ ] Component renders event details correctly
- [ ] Data fetched from API on route param change
- [ ] Loading state displays while fetching
- [ ] Error states handled gracefully
- [ ] Back button navigates to event list
- [ ] Action buttons visible and clickable
- [ ] Responsive on mobile and desktop
- [ ] Missing fields don't break layout
- [ ] No console errors/warnings
- [ ] Code reviewed

---

## Acceptance Tests

```
Feature: View Event Details
  Scenario: User clicks on event
    Given user is on events list
    When user clicks an event
    Then detail page loads
    And event information is displayed
    And action buttons are visible

  Scenario: Event not found
    Given user navigates directly to invalid event ID
    When page loads
    Then "Event not found" message is shown
    And back button is available

  Scenario: Missing organizer info
    Given event has no organizer contact info
    When detail page loads
    Then organizer section is hidden
    And other content displays normally
```

---

## Links

- [Feature Spec: Event Details](../management/product/5b.%20FEATURE_SPEC_Event_Details.md)
- [User Flows: Discovery](../management/product/3.%20USER_FLOWS.md#flow-1-discovery--browse-main-flow)
- [API Design](../management/product/6.%20API_DESIGN.md)
