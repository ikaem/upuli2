# Ticket: Frontend - Create Browser Storage Service for Saved Events

**ID:** FRONTEND-SE-001  
**Feature:** Save Event  
**Priority:** Critical (MUST HAVE)  
**Story Points:** 3  
**Depends On:** FRONTEND-VE-003 (API client)  
**Status:** Not Started

---

## Description

Build the browser-side storage service that manages saved events. For MVP, saved events are stored in browser localStorage (no backend user accounts). This service provides the interface for saving/retrieving/unsaving events.

**Related Docs:**

- Feature Spec: Save Event (localStorage approach)
- API Design (save endpoint for analytics)

---

## Acceptance Criteria

- [ ] Created `src/lib/storage/savedEvents.ts` service
- [ ] Export function `saveEvent(eventId: number): void`
- [ ] Export function `unsaveEvent(eventId: number): void`
- [ ] Export function `getIsSaved(eventId: number): boolean`
- [ ] Export function `getAllSavedEventIds(): number[]`
- [ ] Export function `clearAllSaved(): void`
- [ ] Uses localStorage key `saved_events`
- [ ] Data persists across browser sessions
- [ ] Handles corrupted localStorage data gracefully
- [ ] TypeScript types exported
- [ ] Unit tests pass
- [ ] No errors in console

---

## Storage Format

**localStorage key:** `saved_events`

**Value (JSON string):**

```json
{
  "savedAt": {
    "1": "2024-03-30T19:30:45.123Z",
    "5": "2024-03-30T20:15:30.456Z",
    "12": "2024-03-30T21:00:00.789Z"
  }
}
```

**Reasons for this format:**

- Event ID as key for O(1) lookup in `getIsSaved()`
- Timestamp as value to track when saved (future analytics)
- Single object for a atomic read/write

---

## API Implementation

### `saveEvent(eventId: number): void`

```typescript
// Add eventId to saved events
// If already saved, update timestamp
// Call backend for analytics (fire and forget)
export function saveEvent(eventId: number): void {
  try {
    const saved = getSavedData();
    saved.savedAt[eventId] = new Date().toISOString();
    localStorage.setItem('saved_events', JSON.stringify(saved));

    // Analytics: Call backend (don't wait for response)
    saveEvent_api(eventId).catch((err) => {
      console.debug('Analytics save failed (non-blocking):', err);
    });
  } catch (error) {
    console.error('Failed to save event:', error);
    // Silently fail - user action worked, analytics didn't
  }
}
```

### `unsaveEvent(eventId: number): void`

```typescript
// Remove eventId from saved events
export function unsaveEvent(eventId: number): void {
  try {
    const saved = getSavedData();
    delete saved.savedAt[eventId];
    localStorage.setItem('saved_events', JSON.stringify(saved));
  } catch (error) {
    console.error('Failed to unsave event:', error);
  }
}
```

### `getIsSaved(eventId: number): boolean`

```typescript
// Check if event is in saved list
export function getIsSaved(eventId: number): boolean {
  try {
    const saved = getSavedData();
    return eventId in saved.savedAt;
  } catch (error) {
    console.error('Failed to check if saved:', error);
    return false;
  }
}
```

### `getAllSavedEventIds(): number[]`

```typescript
// Return all saved event IDs
export function getAllSavedEventIds(): number[] {
  try {
    const saved = getSavedData();
    return Object.keys(saved.savedAt)
      .map((id) => parseInt(id, 10))
      .sort((a, b) => {
        // Sort by saved time (newest first)
        const timeA = new Date(saved.savedAt[a]).getTime();
        const timeB = new Date(saved.savedAt[b]).getTime();
        return timeB - timeA;
      });
  } catch (error) {
    console.error('Failed to get saved events:', error);
    return [];
  }
}
```

### `clearAllSaved(): void`

```typescript
// Clear all saved events (for testing or user reset)
export function clearAllSaved(): void {
  try {
    localStorage.removeItem('saved_events');
  } catch (error) {
    console.error('Failed to clear saved events:', error);
  }
}
```

---

## Internal Helper

### `getSavedData()` (private)

```typescript
// Get current saved data, with fallback to empty structure
function getSavedData(): SavedEventsData {
  try {
    const stored = localStorage.getItem('saved_events');
    if (!stored) {
      return { savedAt: {} };
    }
    const parsed = JSON.parse(stored);
    // Validate structure
    if (!parsed.savedAt || typeof parsed.savedAt !== 'object') {
      throw new Error('Invalid saved events data');
    }
    return parsed;
  } catch (error) {
    console.warn('Corrupted saved events data, resetting:', error);
    // Return empty but don't clear (user might have valid data we just can't parse)
    return { savedAt: {} };
  }
}
```

---

## TypeScript Types

```typescript
// src/lib/storage/savedEvents.ts

export interface SavedEventsData {
  savedAt: {
    [eventId: number]: string; // ISO timestamp
  };
}

// Export all functions
export function saveEvent(eventId: number): void;
export function unsaveEvent(eventId: number): void;
export function getIsSaved(eventId: number): boolean;
export function getAllSavedEventIds(): number[];
export function clearAllSaved(): void;
```

---

## Reactive Store (Optional - for Svelte reactivity)

```typescript
// src/lib/storage/savedEventsStore.ts
import { writable } from 'svelte/store';
import * as storage from './savedEvents';

function createSavedEventsStore() {
  const { subscribe, set } = writable<number[]>(storage.getAllSavedEventIds());

  return {
    subscribe,
    save: (eventId: number) => {
      storage.saveEvent(eventId);
      set(storage.getAllSavedEventIds());
    },
    unsave: (eventId: number) => {
      storage.unsaveEvent(eventId);
      set(storage.getAllSavedEventIds());
    },
    isSaved: (eventId: number) => storage.getIsSaved(eventId),
    getAll: () => storage.getAllSavedEventIds(),
  };
}

export const savedEvents = createSavedEventsStore();
```

---

## Error Handling

**Cases Handled:**

- localStorage not available (private browsing) → Silently fail, don't crash
- localStorage quota exceeded → Log warning, silently fail
- Corrupted JSON → Log and reset to empty
- Network unavailable when calling backend → Log but continue (analytics aren't critical)

---

## Testing

**Unit Tests:**

```typescript
test('saveEvent stores event ID', () => {
  clearAllSaved();
  saveEvent(1);
  expect(getIsSaved(1)).toBe(true);
});

test('unsaveEvent removes event ID', () => {
  clearAllSaved();
  saveEvent(1);
  unsaveEvent(1);
  expect(getIsSaved(1)).toBe(false);
});

test('getAllSavedEventIds returns list', () => {
  clearAllSaved();
  saveEvent(1);
  saveEvent(5);
  saveEvent(3);
  const saved = getAllSavedEventIds();
  expect(saved).toContain(1);
  expect(saved).toContain(5);
  expect(saved).toContain(3);
});

test('handles corrupted localStorage', () => {
  localStorage.setItem('saved_events', 'invalid json');
  expect(() => getIsSaved(1)).not.toThrow();
  expect(getAllSavedEventIds()).toEqual([]);
});
```

---

## Definition of Done

- [ ] Service created in `src/lib/storage/savedEvents.ts`
- [ ] All 5 functions working
- [ ] TypeScript types exported
- [ ] localStorage updates correctly
- [ ] Error cases handled gracefully
- [ ] Corrupted data doesn't crash app
- [ ] Backend analytics call optional (fire and forget)
- [ ] Unit tests passing
- [ ] localStorage quota errors handled
- [ ] Code reviewed

---

## Integration

This service is used by:

- FRONTEND-SE-002: Save Event button component
- FRONTEND-VE-002: Event Details page (has Save button)

---

## Future Enhancements (Post-MVP)

- Sync saved events to backend (requires user accounts)
- Export saved events as PDF/email
- Set reminders for saved events
- Share saved event list

---

## Links

- [Feature Spec: Save Event](../management/product/5.%20FEATURE_SPEC_Save_Event.md)
- BACKEND-SE-001 (save analytics endpoint)
- FRONTEND-VE-003 (API client)
