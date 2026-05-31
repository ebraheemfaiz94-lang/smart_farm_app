## 2025-05-14 - [Arabic UX Consistency]
**Learning:** In a primarily Arabic application, all micro-UX elements like Tooltips and ARIA labels must be consistently in Arabic to avoid user confusion and maintain flow.
**Action:** Always check the primary language of the app before adding UX enhancements and match the linguistic context.

## 2025-05-14 - [IoT Interaction Feedback]
**Learning:** Hardware-triggering actions (like starting an irrigation system via ESP32/Firebase) have inherent latency. Without immediate visual feedback (loading spinners), users may double-tap or assume the app is frozen.
**Action:** Always implement loading states for buttons that trigger asynchronous hardware or backend operations.

## 2025-05-15 - [Interactive Feedback Loop]
**Learning:** Static labels that imply action (like "Order") without providing interactive feedback or a clear button state frustrate users. Providing immediate visual confirmation (e.g., SnackBar) and accessible metadata (Semantics/Tooltip) is critical for trust in IoT-adjacent commerce interfaces.
**Action:** Replace static action-oriented text with interactive widgets and always pair them with immediate feedback mechanisms.
