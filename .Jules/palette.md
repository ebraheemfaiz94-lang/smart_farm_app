## 2025-05-14 - [Arabic UX Consistency]
**Learning:** In a primarily Arabic application, all micro-UX elements like Tooltips and ARIA labels must be consistently in Arabic to avoid user confusion and maintain flow.
**Action:** Always check the primary language of the app before adding UX enhancements and match the linguistic context.

## 2025-05-14 - [IoT Interaction Feedback]
**Learning:** Hardware-triggering actions (like starting an irrigation system via ESP32/Firebase) have inherent latency. Without immediate visual feedback (loading spinners), users may double-tap or assume the app is frozen.
**Action:** Always implement loading states for buttons that trigger asynchronous hardware or backend operations.

## 2025-05-21 - [Chat UX Refinement]
**Learning:** In conversational interfaces, users expect automatic scrolling to the latest message and an easy way to copy AI-generated advice. Implementing auto-scroll with `WidgetsBinding.instance.addPostFrameCallback` ensures the scroll position is updated after the UI has rendered the new content.
**Action:** Use `ScrollController` with `addPostFrameCallback` for auto-scrolling and provide explicit copy-to-clipboard functionality with immediate visual feedback (SnackBar) for long AI responses.
