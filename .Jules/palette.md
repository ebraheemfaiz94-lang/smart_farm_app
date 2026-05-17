## 2025-05-14 - [Arabic UX Consistency]
**Learning:** In a primarily Arabic application, all micro-UX elements like Tooltips and ARIA labels must be consistently in Arabic to avoid user confusion and maintain flow.
**Action:** Always check the primary language of the app before adding UX enhancements and match the linguistic context.

## 2025-05-14 - [IoT Interaction Feedback]
**Learning:** Hardware-triggering actions (like starting an irrigation system via ESP32/Firebase) have inherent latency. Without immediate visual feedback (loading spinners), users may double-tap or assume the app is frozen.
**Action:** Always implement loading states for buttons that trigger asynchronous hardware or backend operations.

## 2025-05-15 - [Nested Async Loading State]
**Learning:** In Flutter, when an async method that manages a global `_isLoading` state calls another async method that also manages it, the UI can be prematurely re-enabled when the inner method's `finally` block executes.
**Action:** Use a `manageLoading` flag in utility async methods to conditionally skip state updates when called from other operations.
