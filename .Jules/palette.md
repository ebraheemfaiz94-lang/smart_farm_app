## 2025-05-14 - [Arabic UX Consistency]
**Learning:** In a primarily Arabic application, all micro-UX elements like Tooltips and ARIA labels must be consistently in Arabic to avoid user confusion and maintain flow.
**Action:** Always check the primary language of the app before adding UX enhancements and match the linguistic context.

## 2025-05-14 - [IoT Interaction Feedback]
**Learning:** Hardware-triggering actions (like starting an irrigation system via ESP32/Firebase) have inherent latency. Without immediate visual feedback (loading spinners), users may double-tap or assume the app is frozen.
**Action:** Always implement loading states for buttons that trigger asynchronous hardware or backend operations.

## 2025-05-22 - [Interactive Feedback Pattern]
**Learning:** Static labels that imply action (e.g., "Order") in list views can cause user frustration if they are not interactive. Transforming them into accessible buttons with immediate visual feedback (SnackBars) improves the app's perceived responsiveness.
**Action:** Identify static "action" labels in lists and replace them with `TextButton` or `IconButton` widgets, ensuring they have localized `Semantics` and `Tooltip` support.
