## 2025-05-14 - [Arabic UX Consistency]
**Learning:** In a primarily Arabic application, all micro-UX elements like Tooltips and ARIA labels must be consistently in Arabic to avoid user confusion and maintain flow.
**Action:** Always check the primary language of the app before adding UX enhancements and match the linguistic context.

## 2025-05-14 - [IoT Interaction Feedback]
**Learning:** Hardware-triggering actions (like starting an irrigation system via ESP32/Firebase) have inherent latency. Without immediate visual feedback (loading spinners), users may double-tap or assume the app is frozen.
**Action:** Always implement loading states for buttons that trigger asynchronous hardware or backend operations.

## 2025-05-15 - [Accessible Loading States]
**Learning:** For asynchronous analysis tasks (like pest detection), combining `Semantics`, `Tooltip`, and a `CircularProgressIndicator` within a disabled button provides a robust, accessible, and intuitive feedback loop that prevents redundant user actions.
**Action:** Always wrap async-triggering buttons in `Semantics` and use `isBusy` states to toggle between action icons and progress indicators.
