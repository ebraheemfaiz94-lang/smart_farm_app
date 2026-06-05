## 2025-05-14 - [Arabic UX Consistency]
**Learning:** In a primarily Arabic application, all micro-UX elements like Tooltips and ARIA labels must be consistently in Arabic to avoid user confusion and maintain flow.
**Action:** Always check the primary language of the app before adding UX enhancements and match the linguistic context.

## 2025-05-14 - [IoT Interaction Feedback]
**Learning:** Hardware-triggering actions (like starting an irrigation system via ESP32/Firebase) have inherent latency. Without immediate visual feedback (loading spinners), users may double-tap or assume the app is frozen.
**Action:** Always implement loading states for buttons that trigger asynchronous hardware or backend operations.

## 2025-05-15 - [Interactive Feedback & A11y in Support]
**Learning:** When direct platform integrations (like launching a dialer) are not yet implemented, providing immediate visual feedback (SnackBar) and accessibility markers (Semantics/Tooltip) transforms static informational elements into interactive, user-friendly components.
**Action:** Always wrap informational contact cards with interactivity and accessibility widgets to ensure they meet modern UX standards and provide immediate feedback.
