## 2025-05-14 - [Arabic UX Consistency]
**Learning:** In a primarily Arabic application, all micro-UX elements like Tooltips and ARIA labels must be consistently in Arabic to avoid user confusion and maintain flow.
**Action:** Always check the primary language of the app before adding UX enhancements and match the linguistic context.

## 2025-05-14 - [IoT Interaction Feedback]
**Learning:** Hardware-triggering actions (like starting an irrigation system via ESP32/Firebase) have inherent latency. Without immediate visual feedback (loading spinners), users may double-tap or assume the app is frozen.
**Action:** Always implement loading states for buttons that trigger asynchronous hardware or backend operations.

## 2025-05-16 - [Analysis trust and feedback]
**Learning:** For complex tasks like AI analysis, providing immediate visual feedback (loading spinners) and disabling the trigger button not only prevents duplicate requests but also builds user trust by acknowledging the complexity of the operation.
**Action:** Use simulated loading states for hardware or AI operations to ensure the user feels in control and the system feels responsive yet deliberate.
