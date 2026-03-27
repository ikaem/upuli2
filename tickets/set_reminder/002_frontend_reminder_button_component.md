# Ticket: Frontend - Create Set Reminder Button Component

**ID:** FRONTEND-RE-001  
**Feature:** Set Reminder  
**Priority:** High (SHOULD HAVE - engagement driver)  
**Story Points:** 5  
**Depends On:** FRONTEND-VE-003 (API client), FRONTEND-VE-002 (event details page)  
**Status:** Not Started

---

## Description

Build the Set Reminder button that opens a modal for users to choose when they want to be reminded about an event. Uses browser's Web Notification API to show reminders at specified times.

**Related Docs:**

- Feature Spec: Set Reminder (notification setup)
- User Flows (Flow 4: Set Reminder)

---

## Acceptance Criteria

- [ ] Component is `SetReminderButton.svelte`
- [ ] Accepts `event` object as prop (with id, name, start_date, start_time)
- [ ] Button shows "Remind Me" with bell icon
- [ ] Clicking button opens modal with time options
- [ ] Time options: 15 minutes before, 1 hour before, 1 day before
- [ ] Selecting option requests notification permission (if not granted)
- [ ] Calls backend endpoint to record reminder
- [ ] Schedules browser notification using Web Notification API
- [ ] Shows success message "Reminder set!"
- [ ] Button changes to "Reminder Set ✓" after setting
- [ ] Clicking again shows "Change reminder" or allows unsetting
- [ ] Notifications work after browser close (service worker)
- [ ] Responsive on mobile
- [ ] Accessible (keyboard nav, ARIA labels)
- [ ] Handles permission denial gracefully

---

## Reminder Notification Behavior

**15 minutes before:**

- Shows notification 15 minutes before event start time
- Title: "{event.name} starts soon!"
- Body: "{location} at {time}"

**1 hour before:**

- Shows notification 1 hour before event start time
- Same format

**1 day before:**

- Shows notification 24 hours before event start time
- Same format

**Notification Click:**

- Clicking notification navigates to event details page

---

## Component Code Template

```svelte
<!-- SetReminderButton.svelte -->
<script>
  import { setReminder as setReminder_api } from '$lib/api/client';
  import { scheduleNotification } from '$lib/utils/notifications';

  export let event;

  let showModal = false;
  let isLoading = false;
  let reminderSet = false;
  let notification = '';
  let showNotification = false;

  async function handleReminderSelected(time) {
    isLoading = true;

    try {
      // Request notification permission if needed
      if (Notification.permission === 'default') {
        const permission = await Notification.requestPermission();
        if (permission !== 'granted') {
          notification = 'Notifications disabled. Please enable in browser settings.';
          showNotification = true;
          throw new Error('Notification permission denied');
        }
      }

      if (Notification.permission !== 'granted') {
        notification = 'Notifications disabled. Please enable in browser settings.';
        showNotification = true;
        throw new Error('Notification permission not granted');
      }

      // Record reminder in backend
      await setReminder_api(event.id, time);

      // Schedule browser notification
      scheduleNotification(event, time);

      reminderSet = true;
      notification = `Reminder set for ${time} before event!`;
      showNotification = true;
      showModal = false;

      setTimeout(() => showNotification = false, 3000);
    } catch (error) {
      console.error('Failed to set reminder:', error);
      notification = error.message || 'Failed to set reminder. Please try again.';
      showNotification = true;
    } finally {
      isLoading = false;
    }
  }

  function closeModal() {
    showModal = false;
  }
</script>

<button
  on:click={() => showModal = true}
  class={`reminder-button ${reminderSet ? 'set' : ''}`}
  aria-label={reminderSet ? 'Change reminder' : 'Set reminder'}
>
  <span class="icon">🔔</span>
  <span>{reminderSet ? 'Reminder Set ✓' : 'Remind Me'}</span>
</button>

{#if showModal}
  <div class="modal-overlay" on:click={closeModal}>
    <div class="modal-content" on:click|stopPropagation>
      <div class="modal-header">
        <h2>Set Reminder</h2>
        <button on:click={closeModal} class="close-btn">✕</button>
      </div>

      <p class="modal-subtitle">
        Get notified before this event starts
      </p>

      <div class="time-options">
        <button
          on:click={() => handleReminderSelected('15min')}
          disabled={isLoading}
          class="time-btn"
        >
          <span class="time-label">15 minutes before</span>
          <span class="time-example">3:45 PM Today</span>
        </button>

        <button
          on:click={() => handleReminderSelected('1hour')}
          disabled={isLoading}
          class="time-btn"
        >
          <span class="time-label">1 hour before</span>
          <span class="time-example">3:00 PM Today</span>
        </button>

        <button
          on:click={() => handleReminderSelected('1day')}
          disabled={isLoading}
          class="time-btn"
        >
          <span class="time-label">1 day before</span>
          <span class="time-example">4:00 PM Yesterday</span>
        </button>
      </div>

      {#if isLoading}
        <p class="loading">Setting up notification...</p>
      {/if}
    </div>
  </div>
{/if}

{#if showNotification}
  <div class="notification" role="status">
    {notification}
  </div>
{/if}

<style>
  .reminder-button {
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

  .reminder-button:hover {
    border-color: #ff9800;
    background: #fff8f0;
  }

  .reminder-button.set {
    border-color: #ff9800;
    color: #ff9800;
  }

  .icon {
    font-size: 1.2em;
  }

  .modal-overlay {
    position: fixed;
    top: 0;
    left: 0;
    right: 0;
    bottom: 0;
    background: rgba(0, 0, 0, 0.5);
    display: flex;
    align-items: flex-end;
    z-index: 1000;
  }

  .modal-content {
    background: white;
    border-radius: 16px 16px 0 0;
    width: 100%;
    max-width: 500px;
    padding: 1.5rem;
    animation: slideUp 0.3s ease;
  }

  @keyframes slideUp {
    from {
      transform: translateY(100%);
    }
    to {
      transform: translateY(0);
    }
  }

  .modal-header {
    display: flex;
    justify-content: space-between;
    align-items: center;
    margin-bottom: 1rem;
  }

  .modal-header h2 {
    margin: 0;
    font-size: 1.25rem;
  }

  .close-btn {
    background: none;
    border: none;
    font-size: 1.5rem;
    cursor: pointer;
    padding: 0;
  }

  .modal-subtitle {
    color: #666;
    margin: 0 0 1.5rem 0;
    font-size: 0.9rem;
  }

  .time-options {
    display: flex;
    flex-direction: column;
    gap: 0.75rem;
  }

  .time-btn {
    display: flex;
    justify-content: space-between;
    align-items: center;
    padding: 1rem;
    border: 2px solid #e0e0e0;
    border-radius: 8px;
    background: white;
    cursor: pointer;
    transition: all 0.2s ease;
    text-align: left;
  }

  .time-btn:hover:not(:disabled) {
    border-color: #ff9800;
    background: #fff8f0;
  }

  .time-btn:disabled {
    opacity: 0.6;
    cursor: not-allowed;
  }

  .time-label {
    display: block;
    font-weight: 500;
    font-size: 0.95rem;
  }

  .time-example {
    display: block;
    color: #999;
    font-size: 0.8rem;
    margin-top: 0.25rem;
  }

  .loading {
    text-align: center;
    color: #999;
    font-size: 0.9rem;
    margin-top: 1rem;
  }

  .notification {
    position: fixed;
    bottom: 2rem;
    left: 50%;
    transform: translateX(-50%);
    background: #ff9800;
    color: white;
    padding: 1rem 1.5rem;
    border-radius: 8px;
    box-shadow: 0 4px 6px rgba(0, 0, 0, 0.1);
    animation: slideUp 0.3s ease;
  }

  @media (max-width: 640px) {
    .modal-overlay {
      align-items: flex-end;
    }

    .modal-content {
      border-radius: 16px 16px 0 0;
    }
  }
</style>
```

---

## Web Notification API Integration

**Notification Scheduling Service:**

```typescript
// src/lib/utils/notifications.ts
export function scheduleNotification(event, reminderTime) {
  const eventDateTime = new Date(`${event.start_date}T${event.start_time}`);
  const now = new Date();

  // Calculate delay in milliseconds
  let delayMs;
  if (reminderTime === '15min') {
    delayMs = eventDateTime.getTime() - 15 * 60 * 1000 - now.getTime();
  } else if (reminderTime === '1hour') {
    delayMs = eventDateTime.getTime() - 60 * 60 * 1000 - now.getTime();
  } else if (reminderTime === '1day') {
    delayMs = eventDateTime.getTime() - 24 * 60 * 60 * 1000 - now.getTime();
  }

  if (delayMs <= 0) {
    console.warn('Event is in the past, notification cannot be scheduled');
    return;
  }

  // Schedule notification
  setTimeout(() => {
    const notification = new Notification(`${event.name} starts soon!`, {
      body: `📍 ${event.location} at ${event.start_time}`,
      icon: '/event-icon.png',
      tag: `reminder-${event.id}`,
      requireInteraction: true,
    });

    // Navigate to event when clicked
    notification.onclick = () => {
      window.location.href = `/events/${event.id}`;
      notification.close();
    };
  }, delayMs);
}
```

---

## Permission Handling

**Check Permission Status:**

```typescript
// Before showing modal
if (Notification.permission === 'granted') {
  // Can schedule notifications
}
```

**Request Permission:**

```typescript
// When user selects a time
const permission = await Notification.requestPermission();
if (permission === 'granted') {
  // Schedule notification
}
```

---

## Browser Compatibility

- Notifications API: Chrome, Firefox, Safari 16+, Edge
- Service Worker needed for persistent notifications
- Fallback: Show alert on older browsers

---

## Testing

**Unit Tests:**

```typescript
test('clicking remind me button opens modal', () => {
  const { getByText } = render(SetReminderButton, {
    props: { event: { id: 1, name: 'Event', ... } }
  });
  fireEvent.click(getByText('Remind Me'));
  expect(getByText('Set Reminder')).toBeInTheDocument();
});

test('selecting reminder time calls backend', async () => {
  const spy = vi.spyOn(api, 'setReminder');
  // ... render and click button
  fireEvent.click(getByText('15 minutes before'));

  await waitFor(() => {
    expect(spy).toHaveBeenCalledWith(1, '15min');
  });
});
```

---

## Definition of Done

- [ ] Component created (`SetReminderButton.svelte`)
- [ ] Modal opens with 3 time options
- [ ] Notification permission requested on select
- [ ] Backend endpoint called for analytics
- [ ] Notification scheduled using Web Notification API
- [ ] Notification displays at correct time
- [ ] Notification click navigates to event
- [ ] Button shows "Reminder Set ✓" after setting
- [ ] Accessible (keyboard nav, ARIA labels)
- [ ] Responsive on mobile
- [ ] Unit tests passing
- [ ] Works on event details page
- [ ] Code reviewed

---

## Future Enhancements

- Service worker for persistent reminders (browser closed)
- Multiple reminders per event
- Email/SMS reminders (requires backend)
- Custom reminder times
- Edit/cancel existing reminders

---

## Links

- [Feature Spec: Set Reminder](../management/product/7.%20FEATURE_SPEC_Set_Reminder.md)
- [User Flows: Flow 4 - Set Reminder](../management/product/3.%20USER_FLOWS.md#flow-4-set-reminder)
- BACKEND-RE-001 (reminder analytics endpoint)
- FRONTEND-VE-002 (event details page)
- FRONTEND-VE-003 (API client)
