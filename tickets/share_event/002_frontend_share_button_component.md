# Ticket: Frontend - Create Share Event Button Component

**ID:** FRONTEND-SH-001  
**Feature:** Share Event  
**Priority:** High (SHOULD HAVE - growth driver)  
**Story Points:** 5  
**Depends On:** FRONTEND-VE-003 (API client), FRONTEND-VE-002 (event details page)  
**Status:** Not Started

---

## Description

Build the Share Event button that opens a platform selection dialog. Users can share events via WhatsApp, Facebook, SMS, or copy link. Each platform gets a pre-filled message with event details to increase virality.

**Related Docs:**

- Feature Spec: Share Event (sharing platforms & pre-fill text)
- User Flows (Flow 3: Share)

---

## Acceptance Criteria

- [ ] Component is `ShareEventButton.svelte`
- [ ] Accepts `event` object as prop (with id, name, date, location)
- [ ] Button shows "Share" with share icon
- [ ] Clicking button opens modal/bottom sheet with platform options
- [ ] Platform options: WhatsApp, Facebook, SMS, Copy Link
- [ ] Each platform has appropriate icon
- [ ] Pre-fills message with event name and key details
- [ ] WhatsApp: Opens share.whatsapp.com with pre-filled text
- [ ] Facebook: Opens facebook.com/share with pre-filled text
- [ ] SMS: Opens sms: with pre-filled text (mobile only)
- [ ] Copy: Copies pre-filled text to clipboard with confirmation
- [ ] Sends platform choice to backend for analytics
- [ ] Modal closes after share
- [ ] Shows success notification after share
- [ ] Responsive on mobile (full-width bottom sheet)
- [ ] Accessible (keyboard nav, ARIA labels)

---

## Pre-filled Message Format

**Template:**

```
📅 {event.name}
📍 {event.location}
🕐 {formatted_date_time}
💰 {cost_info}

Discover more events at [app_url]
```

**Example:**

```
📅 Jazz Night at The Blue Room
📍 123 Main Street
🕐 Sat, Mar 30 at 7:00 PM
💰 Free Entry

Discover more events at https://localevents.app
```

---

## Component Behavior

**Share Modal Content:**

```
┌─────────────────────────┐
│  Share Event            │ [X]
├─────────────────────────┤
│                         │
│  □ WhatsApp  [icon]     │
│  □ Facebook  [icon]     │
│  □ SMS       [icon]     │
│  □ Copy Link [icon]     │
│                         │
└─────────────────────────┘
```

**On Platform Selection:**

1. Call backend endpoint to record share
2. Trigger platform-specific action
3. Show confirmation "Shared on WhatsApp!"
4. Close modal

---

## Component Code Template

```svelte
<!-- ShareEventButton.svelte -->
<script>
  import { shareEvent as shareEvent_api } from '$lib/api/client';

  export let event;

  let showModal = false;
  let isLoading = false;
  let notification = '';
  let showNotification = false;

  function formatDate(event) {
    const date = new Date(`${event.start_date}T${event.start_time}`);
    const formatter = new Intl.DateTimeFormat('en-US', {
      weekday: 'short',
      month: 'short',
      day: 'numeric',
      hour: 'numeric',
      minute: '2-digit'
    });
    return formatter.format(date);
  }

  function getShareMessage() {
    const datetime = formatDate(event);
    const cost = event.cost === 0 ? 'Free Entry' : `$${event.cost}`;
    const appUrl = 'https://localevents.app';

    return `📅 ${event.name}
📍 ${event.location}
🕐 ${datetime}
💰 ${cost}

Discover more events at ${appUrl}`;
  }

  async function handleShare(platform) {
    isLoading = true;

    try {
      // Record share in backend
      await shareEvent_api(event.id, platform);

      const message = getShareMessage();
      const eventUrl = `https://localevents.app/events/${event.id}`;

      // Trigger platform share
      switch (platform) {
        case 'whatsapp':
          window.open(
            `https://wa.me/?text=${encodeURIComponent(message + '\n\n' + eventUrl)}`,
            '_blank'
          );
          break;

        case 'facebook':
          window.open(
            `https://www.facebook.com/share.php?u=${encodeURIComponent(eventUrl)}&quote=${encodeURIComponent(message)}`,
            '_blank'
          );
          break;

        case 'sms':
          // On mobile, opens default SMS app
          window.location.href = `sms:?body=${encodeURIComponent(message)}`;
          break;

        case 'copy':
          navigator.clipboard.writeText(message + '\n\n' + eventUrl);
          break;
      }

      notification = `Shared on ${platform}!`;
      showNotification = true;
      showModal = false;

      setTimeout(() => showNotification = false, 2000);
    } catch (error) {
      console.error('Share failed:', error);
      notification = 'Failed to share. Please try again.';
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
  class="share-button"
  aria-label="Share event"
>
  <span class="icon">↗️</span>
  <span>Share</span>
</button>

{#if showModal}
  <div class="modal-overlay" on:click={closeModal}>
    <div class="modal-content" on:click|stopPropagation>
      <div class="modal-header">
        <h2>Share Event</h2>
        <button on:click={closeModal} class="close-btn">✕</button>
      </div>

      <div class="platforms">
        <button
          on:click={() => handleShare('whatsapp')}
          disabled={isLoading}
          class="platform-btn"
        >
          <span class="platform-icon">💬</span>
          <span>WhatsApp</span>
        </button>

        <button
          on:click={() => handleShare('facebook')}
          disabled={isLoading}
          class="platform-btn"
        >
          <span class="platform-icon">👥</span>
          <span>Facebook</span>
        </button>

        <button
          on:click={() => handleShare('sms')}
          disabled={isLoading}
          class="platform-btn"
        >
          <span class="platform-icon">📱</span>
          <span>SMS</span>
        </button>

        <button
          on:click={() => handleShare('copy')}
          disabled={isLoading}
          class="platform-btn"
        >
          <span class="platform-icon">📋</span>
          <span>Copy Link</span>
        </button>
      </div>
    </div>
  </div>
{/if}

{#if showNotification}
  <div class="notification" role="status">
    {notification}
  </div>
{/if}

<style>
  .share-button {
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

  .share-button:hover {
    border-color: #2196f3;
    background: #f0f7ff;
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
    margin-bottom: 1.5rem;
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

  .platforms {
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: 1rem;
  }

  .platform-btn {
    display: flex;
    flex-direction: column;
    align-items: center;
    gap: 0.75rem;
    padding: 1rem;
    border: 2px solid #e0e0e0;
    border-radius: 12px;
    background: white;
    cursor: pointer;
    transition: all 0.2s ease;
    font-size: 0.9rem;
  }

  .platform-btn:hover:not(:disabled) {
    border-color: #2196f3;
    background: #f0f7ff;
  }

  .platform-btn:disabled {
    opacity: 0.6;
    cursor: not-allowed;
  }

  .platform-icon {
    font-size: 2rem;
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

## API Integration

**Call from Event Details Page:**

```svelte
<!-- EventDetail.svelte -->
<ShareEventButton event={event} />
```

---

## Platform-Specific Considerations

**WhatsApp:**

- Use share.whatsapp.com for maximum compatibility
- Pre-fill includes event link
- Works on desktop and mobile

**Facebook:**

- Use facebook.com/share.php
- Include quote and URL
- May require Facebook redirect dialog

**SMS:**

- Use `sms:?body=` protocol
- Only works on mobile (desktop users see error)
- Pre-fill SMS body

**Copy Link:**

- No external service needed
- Clipboard API modern browsers
- Show feedback "Copied to clipboard"

---

## Accessibility

- [ ] Modal has proper ARIA roles
- [ ] Close button accessible
- [ ] Platform buttons are keyboard-navigable
- [ ] Screen reader announces all options
- [ ] High contrast colors
- [ ] Focus visible on interactive elements

---

## Testing

**Unit Tests:**

```typescript
test('clicking share button opens modal', () => {
  const { getByText } = render(ShareEventButton, {
    props: { event: { id: 1, name: 'Event', ... } }
  });
  fireEvent.click(getByText('Share'));
  expect(getByText('Share Event')).toBeInTheDocument();
});

test('pre-filled message includes event details', () => {
  // Mock window.open
  const spy = vi.spyOn(window, 'open');
  // ... click WhatsApp button
  expect(spy).toHaveBeenCalledWith(
    expect.stringContaining('Event'),
    '_blank'
  );
});
```

---

## Definition of Done

- [ ] Component created (`ShareEventButton.svelte`)
- [ ] Modal opens on button click
- [ ] All 4 platforms implemented
- [ ] Pre-filled messages include event details
- [ ] Backend endpoint called for analytics
- [ ] Notification shows after share
- [ ] Responsive modal on mobile
- [ ] Accessible (keyboard, ARIA, screen reader)
- [ ] Unit tests passing
- [ ] Works on event details page
- [ ] Code reviewed

---

## Links

- [Feature Spec: Share Event](../management/product/6.%20FEATURE_SPEC_Share_Event.md)
- [User Flows: Flow 3 - Share](../management/product/3.%20USER_FLOWS.md#flow-3-share-event)
- BACKEND-SH-001 (share analytics endpoint)
- FRONTEND-VE-002 (event details page)
- FRONTEND-VE-003 (API client)
