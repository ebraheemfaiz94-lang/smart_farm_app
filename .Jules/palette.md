## 2025-05-14 - [Arabic UX Consistency]
**Learning:** In a primarily Arabic application, all micro-UX elements like Tooltips and ARIA labels must be consistently in Arabic to avoid user confusion and maintain flow.
**Action:** Always check the primary language of the app before adding UX enhancements and match the linguistic context.

## 2025-05-14 - [IoT Interaction Feedback]
**Learning:** Hardware-triggering actions (like starting an irrigation system via ESP32/Firebase) have inherent latency. Without immediate visual feedback (loading spinners), users may double-tap or assume the app is frozen.
**Action:** Always implement loading states for buttons that trigger asynchronous hardware or backend operations.

## 2026-05-28 - [Store Interaction Clarity]
**Learning:** Static text labels (like "Order") that suggest action but lack interactivity or feedback create user frustration and accessibility gaps.
**Action:** Replace static action labels with interactive widgets (like TextButton) and provide immediate feedback (SnackBar) and context (Tooltip/Semantics).
