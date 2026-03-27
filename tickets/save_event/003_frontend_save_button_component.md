# Ticket: Frontend - Create Save Event Button Component

**ID:** FRONTEND-SE-002  
**Feature:** Save Event  
**Priority:** Critical (MUST HAVE)  
**Story Points:** 3  
**Depends On:** FRONTEND-SE-001 (storage service), FRONTEND-VE-002 (on details page)  
**Status:** Not Started

---

## Description

Build the "Save Event" button component that users can click to save events. Button appears on event detail page and updates UI when clicked. Uses localStorage for persistence.

**Related Docs:**

- Feature Spec: Save Event (UX requirements)
- User Flows (Flows 2 & 3: Save and Revisit)

---

## Acceptance Criteria

- [ ] Component is `SaveEventButton.svelte`
- [ ] Accepts `eventId` as prop
- [ ] Button displays "Save" when not saved
- [ ] Button displays "Saved ✓" when saved
- [ ] Clicking button saves/unsaves event
- [ ] Icon changes (unfilled heart → filled heart, or similar)
- [ ] Button disabled during API call (loading state)
- [ ] Shows confirmation message "Event saved!"
- [ ] Clicking again unsaves with different message
- [ ] Styled to match event details page
- [ ] Responsive on mobile (touch-friendly 44px+ height)
- [ ] Accessible (keyboard navigation, screen reader)
- [ ] No errors in console

---

## Component Behavior

**Initial State:**

- Check if event is saved using `getIsSaved(eventId)`
- If saved: show "Saved ✓" with filled heart icon
- If not saved: show "Save" with empty heart icon

**On Click:**

1. Disable button (show loading state)
2. Call `saveEvent(eventId)` or `unsaveEvent(eventId)`
3. Update button text and icon
4. Show toast notification (success message)
5. Re-enable button

**Visual States:**

- **Default (unsaved):**
  - Text: "Save"
  - Icon: ♡ (unfilled heart)
  - Color: gray
- **Saved:**
  - Text: "Saved ✓"
  - Icon: ♥ (filled heart)
  - Color: red/pink
- **Loading:**
  - Disabled: true
  - Icon: spinner
  - Color: gray/muted

---

## Component Code Template

```svelte
<!-- SaveEventButton.svelte -->
<script>
  import { onMount } from 'svelte';
  import { getIsSaved, saveEvent, unsaveEvent } from '$lib/storage/savedEvents';

  export let eventId;

  let isSaved = false;
  let isLoading = false;
  let showNotification = false;
  let notificationMessage = '';

  onMount(() => {
    isSaved = getIsSaved(eventId);
  });

  async function handleClick() {
    isLoading = true;

    try {
      if (isSaved) {
        unsaveEvent(eventId);
        notificationMessage = 'Event removed from saved';
        isSaved = false;
      } else {
        saveEvent(eventId);
        notificationMessage = 'Event saved!';
        isSaved = true;
      }

      showNotification = true;
      setTimeout(() => showNotification = false, 2000);
    } catch (error) {
      console.error('Failed to save event:', error);
      notificationMessage = 'Failed to save. Please try again.';
      showNotification = true;
    } finally {
      isLoading = false;
    }
  }
</script>

<button
  on:click={handleClick}
  disabled={isLoading}
  class={`save-button ${isSaved ? 'saved' : 'unsaved'} ${isLoading ? 'loading' : ''}`}
  aria-label={isSaved ? 'Remove from saved' : 'Save event'}
>
  <span class="icon">
    {#if isLoading}
      <svg class="spinner" viewBox="0 0 24 24">
        <circle cx="12" cy="12" r="10" />
      </svg>
    {:else if isSaved}
      ♥
    {:else}
      ♡
    {/if}
  </span>
  <span class="text">
    {isSaved ? 'Saved ✓' : 'Save'}
  </span>
</button>

{#if showNotification}
  <div class="notification" role="status">
    {notificationMessage}
  </div>
{/if}

<style>
  .save-button {
    display: flex;
    align-items: center;
    gap: 0.5rem;
    padding: 0.75rem 1.5rem;
    font-size: 1rem;
    font-weight: 500;
    border: 2px solid #ccc;
    border-radius: 8px;
    background: white;
    cursor: pointer;
    transition: all 0.2s ease;
  }

  .save-button:hover:not(:disabled) {
    border-color: #d1495d;
    background: #f5f5f5;
  }

  .save-button.saved {
    border-color: #d1495d;
    color: #d1495d;
  }

  .save-button.saved:hover {
    background: #fff0f2;
  }

  .save-button:disabled {
    opacity: 0.6;
    cursor: not-allowed;
  }

  .icon {
    display: inline-block;
    font-size: 1.2em;
    line-height: 1;
  }

  .spinner {
    display: inline-block;
    width: 1em;
    height: 1em;
    animation: spin 0.8s linear infinite;
    stroke: currentColor;
    fill: none;
    stroke-width: 2;
  }

  @keyframes spin {
    from { transform: rotate(0deg); }
    to { transform: rotate(360deg); }
  }

  .notification {
    position: fixed;
    bottom: 2rem;
    left: 50%;
    transform: translateX(-50%);
    background: #4caf50;
    color: white;
    padding: 1rem 1.5rem;
    border-radius: 8px;
    box-shadow: 0 4px 6px rgba(0, 0, 0, 0.1);
    animation: slideUp 0.3s ease;
  }

  @keyframes slideUp {
    from {
      opacity: 0;
      transform: translateX(-50%) translateY(10px);
    }
    to {
      opacity: 1;
      transform: translateX(-50%) translateY(0);
    }
  }

  @media (max-width: 640px) {
    .save-button {
      padding: 0.75rem 1.25rem;
      min-height: 44px;
    }
  }
</style>
```

---

## Integration Points

**On Event Details Page (FRONTEND-VE-002):**

```svelte
<!-- EventDetail.svelte -->
<script>
  import SaveEventButton from '$lib/components/SaveEventButton.svelte';
  // ... other imports
</script>

<!-- In action buttons section -->
<SaveEventButton eventId={event.id} />
```

---

## Styling

- **Colors:** Red/pink (#d1495d or similar) for saved state
- **Icons:** Heart icon (♡ unfilled, ♥ filled) or alternatives (bookmark, star)
- **Feedback:** Green toast notification at bottom of screen
- **States:** Hover, active, disabled, loading

**Mobile Considerations:**

- Button target at least 44x44px
- Larger padding on mobile
- Clear touch feedback

---

## Accessibility

- [ ] Button has clear `aria-label` (changes based on saved state)
- [ ] Notification has `role="status"` for screen readers
- [ ] Button disabled during loading (prevents double-clicks)
- [ ] Color not sole indicator (icon changes too)
- [ ] Keyboard navigation works (Tab to button, Space/Enter to click)

---

## Testing

**Unit Tests:**

```typescript
test('button shows unsaved state initially', () => {
  clearAllSaved();
  const { getByText } = render(SaveEventButton, {
    props: { eventId: 1 },
  });
  expect(getByText('Save')).toBeInTheDocument();
});

test('clicking button saves event', async () => {
  clearAllSaved();
  const { getByRole } = render(SaveEventButton, {
    props: { eventId: 1 },
  });
  const button = getByRole('button');
  fireEvent.click(button);

  await waitFor(() => {
    expect(button.textContent).toContain('Saved ✓');
  });
});

test('clicking saved button unsaves event', async () => {
  clearAllSaved();
  saveEvent(1);
  const { getByRole } = render(SaveEventButton, {
    props: { eventId: 1 },
  });
  const button = getByRole('button');
  fireEvent.click(button);

  await waitFor(() => {
    expect(button.textContent).toContain('Save');
  });
});
```

---

## Definition of Done

- [ ] Component created (`SaveEventButton.svelte`)
- [ ] Button shows correct state (saved/unsaved)
- [ ] Clicking saves/unsaves events
- [ ] Toast notification displays
- [ ] Loading state works (disabled button)
- [ ] Styling matches design
- [ ] Responsive on mobile (44px+ touch targets)
- [ ] Accessible (labels, keyboard nav)
- [ ] Unit tests passing
- [ ] Works on event details page
- [ ] Code reviewed

---

## Links

- [Feature Spec: Save Event](../management/product/5.%20FEATURE_SPEC_Save_Event.md)
- [User Flows: Flow 2 & 3](../management/product/3.%20USER_FLOWS.md#flow-2-save--revisit-saved-event)
- FRONTEND-SE-001 (storage service)
- FRONTEND-VE-002 (event details page)
- BACKEND-SE-001 (analytics endpoint)
