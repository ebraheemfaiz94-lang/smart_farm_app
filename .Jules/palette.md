## 2025-05-14 - [Arabic UX Consistency]
**Learning:** In a primarily Arabic application, all micro-UX elements like Tooltips and ARIA labels must be consistently in Arabic to avoid user confusion and maintain flow.
**Action:** Always check the primary language of the app before adding UX enhancements and match the linguistic context.

## 2025-05-14 - [IoT Interaction Feedback]
**Learning:** Hardware-triggering actions (like starting an irrigation system via ESP32/Firebase) have inherent latency. Without immediate visual feedback (loading spinners), users may double-tap or assume the app is frozen.
**Action:** Always implement loading states for buttons that trigger asynchronous hardware or backend operations.

## 2025-06-12 - [Localized Feedback for Restricted Actions]
**Learning:** When direct hardware interaction (e.g., launching a dialer or WhatsApp) is unavailable due to dependency constraints or environment limitations, providing immediate visual feedback via a localized SnackBar prevents user frustration and acknowledges the intent.
**Action:** Use localized SnackBar messages to provide immediate visual acknowledgment of user attempts on interactive elements when direct action is restricted.
