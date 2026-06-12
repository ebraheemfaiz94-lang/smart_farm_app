## 2025-05-14 - [Arabic UX Consistency]
**Learning:** In a primarily Arabic application, all micro-UX elements like Tooltips and ARIA labels must be consistently in Arabic to avoid user confusion and maintain flow.
**Action:** Always check the primary language of the app before adding UX enhancements and match the linguistic context.

## 2025-05-14 - [IoT Interaction Feedback]
**Learning:** Hardware-triggering actions (like starting an irrigation system via ESP32/Firebase) have inherent latency. Without immediate visual feedback (loading spinners), users may double-tap or assume the app is frozen.
**Action:** Always implement loading states for buttons that trigger asynchronous hardware or backend operations.

## 2025-06-12 - [Feedback for Restricted Interactions]
**Learning:** In environments where direct hardware or external app triggers (like `url_launcher`) are restricted or unavailable, providing immediate visual feedback via localized `SnackBar` messages maintains the illusion of interactivity and prevents user frustration.
**Action:** Use localized `SnackBar` feedback to acknowledge user intent for external actions when direct implementation is not possible.
