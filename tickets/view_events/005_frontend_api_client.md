# Ticket: Frontend - Create API Client Service

**ID:** FRONTEND-VE-003  
**Feature:** View Events  
**Priority:** Critical (blocks API calls)  
**Story Points:** 3  
**Depends On:** BACKEND-VE-002  
**Status:** Not Started

---

## Description

Build the API client module that handles all HTTP calls to the backend. This is a shared utility used by all frontend components.

**Related Docs:**

- API Design (all endpoints)

---

## Acceptance Criteria

- [ ] Created `src/lib/api/client.ts` or similar
- [ ] Exports function `getAllEvents(limit, offset, sort)`
- [ ] Exports function `getEventById(id)`
- [ ] Exports function `saveEvent(eventId)`
- [ ] Exports function `shareEvent(eventId, platform)`
- [ ] Exports function `setReminder(eventId, reminderTime)`
- [ ] All functions use correct endpoint URLs from API Design
- [ ] All functions return typed responses (TypeScript)
- [ ] Error handling: throws on non-200 status
- [ ] Error handling: includes error messages from API response
- [ ] Timeout handling: requests timeout after 10 seconds
- [ ] Error handling: network errors caught and logged
- [ ] Base URL configurable (dev vs prod)
- [ ] All requests include proper headers (Content-Type, etc)
- [ ] Handles empty/null responses gracefully
- [ ] Unit tests pass

---

## Functions to Implement

### `getAllEvents(limit?: number, offset?: number, sort?: string)`

**Purpose:** Get paginated list of events

**Parameters:**

- `limit` (optional, default 20): Number of events per page
- `offset` (optional, default 0): Pagination offset
- `sort` (optional, default "date_asc"): Sort order (date_asc, date_desc, name_asc, name_desc)

**Returns:** Promise<{ success: bool, data: { events: Event[], total: number, limit: number, offset: number } }>

**Calls:** `GET /api/events?limit=20&offset=0&sort=date_asc`

**Error Cases:**

- Network unreachable → throw "Network error. Please check your connection."
- Invalid sort parameter → throw "Invalid sort parameter"
- Invalid limit/offset → throw "Invalid pagination parameters"

---

### `getEventById(id: number)`

**Purpose:** Get single event details

**Parameters:**

- `id`: Event ID

**Returns:** Promise<{ success: bool, data: Event }>

**Calls:** `GET /api/events/:id`

**Error Cases:**

- Event not found (404) → throw "Event not found"
- Invalid ID → throw "Invalid event ID"

---

### `saveEvent(eventId: number)`

**Purpose:** Track that user saved event (optional analytics)

**Parameters:**

- `eventId`: Event ID to save

**Returns:** Promise<{ success: bool, data: { saved: bool } }>

**Calls:** `POST /api/events/:id/save`

**Error Cases:**

- Already saved → throw "Event already saved" (or handle silently)
- Invalid ID → throw "Invalid event ID"

---

### `shareEvent(eventId: number, platform: string)`

**Purpose:** Track that user shared event

**Parameters:**

- `eventId`: Event ID being shared
- `platform`: "whatsapp" | "facebook" | "sms" | "copy" (copy to clipboard)

**Returns:** Promise<{ success: bool, data: { shares: number } }>

**Calls:** `POST /api/events/:id/share` with body `{ platform }`

**Error Cases:**

- Invalid platform → throw "Invalid platform"
- Share failed → throw "Share failed"

---

### `setReminder(eventId: number, reminderTime: string)`

**Purpose:** Set reminder for event (browser notification)

**Parameters:**

- `eventId`: Event ID
- `reminderTime`: "15min" | "1hour" | "1day"

**Returns:** Promise<{ success: bool, data: { reminder_set: bool } }>

**Calls:** `POST /api/events/:id/reminder` with body `{ time: reminderTime }`

**Error Cases:**

- Invalid remind time → throw "Invalid reminder time"

---

## Configuration

**Base URL:** Should be configurable

```typescript
// src/lib/api/config.ts
export const API_BASE_URL =
  import.meta.env.VITE_API_URL || 'http://localhost:3000';
```

**Headers:**

```
Content-Type: application/json
Accept: application/json
```

---

## Error Handling Pattern

```typescript
export async function apiCall(endpoint: string, options = {}) {
  try {
    const response = await fetch(`${API_BASE_URL}${endpoint}`, {
      ...options,
      headers: { 'Content-Type': 'application/json', ...options.headers },
    });

    if (!response.ok) {
      const error = await response
        .json()
        .catch(() => ({ message: response.statusText }));
      throw new Error(error.message || `HTTP ${response.status}`);
    }

    return await response.json();
  } catch (err) {
    console.error(`API Error: ${endpoint}`, err);
    throw err;
  }
}
```

---

## TypeScript Types

```typescript
// src/lib/types.ts
export interface Event {
  id: number;
  name: string;
  start_date: string;
  start_time: string;
  end_time?: string;
  location: string;
  description?: string;
  cost: number;
  category?: string;
  organizer_name?: string;
  organizer_email?: string;
  organizer_phone?: string;
  image_url?: string;
  attendee_count?: number;
}

export interface ApiResponse<T> {
  success: boolean;
  data: T;
  error?: string;
}

export interface EventsListResponse {
  events: Event[];
  total: number;
  limit: number;
  offset: number;
}
```

---

## Related Files to Create

```
src/lib/
  api/
    client.ts
    config.ts
  types.ts
```

---

## Dev Notes

- Export functions, not class-based API
- Use native fetch API (no axios or similar for MVP)
- All errors must be catchable in components
- Log errors to console for debugging
- Consider error retry logic for network timeouts
- Add request logging in development mode

---

## Definition of Done

- [ ] All 5 functions exported and working
- [ ] TypeScript types defined
- [ ] Error handling catches network errors
- [ ] Base URL configurable
- [ ] Functions return correct response shapes
- [ ] Unit tests written and passing
- [ ] Functions called correctly in components
- [ ] No console errors when calling
- [ ] Code reviewed

---

## Testing

**Unit Tests:**

- Test successful response parsing
- Test error handling (404, 500, network error)
- Test timeout handling
- Test parameter validation
- Test response type compliance with TypeScript

**Integration Tests:**

- Call real backend endpoints (after BACKEND tickets done)
- Verify response data matches expected shape

---

## Links

- [API Design](../management/product/6.%20API_DESIGN.md)
- [Feature Spec: View Events](../management/product/5.%20FEATURE_SPEC_View_Events.md)
