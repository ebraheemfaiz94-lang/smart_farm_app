## 2025-05-14 - [Arabic UX Consistency]
**Learning:** In a primarily Arabic application, all micro-UX elements like Tooltips and ARIA labels must be consistently in Arabic to avoid user confusion and maintain flow.
**Action:** Always check the primary language of the app before adding UX enhancements and match the linguistic context.

## 2025-05-14 - [IoT Interaction Feedback]
**Learning:** Hardware-triggering actions (like starting an irrigation system via ESP32/Firebase) have inherent latency. Without immediate visual feedback (loading spinners), users may double-tap or assume the app is frozen.
**Action:** Always implement loading states for buttons that trigger asynchronous hardware or backend operations.

## 2025-05-15 - [Conversational Interface Polish]
**Learning:** Users expect chat-like interfaces to automatically scroll to the newest message and support sending via the keyboard "Enter" key. Failing to provide these makes the app feel "clunky" and disconnected.
**Action:** Always implement `ScrollController` with auto-scrolling logic and `onSubmitted` handlers for chat inputs.
