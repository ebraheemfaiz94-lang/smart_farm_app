## 2025-05-14 - [Arabic UX Consistency]
**Learning:** In a primarily Arabic application, all micro-UX elements like Tooltips and ARIA labels must be consistently in Arabic to avoid user confusion and maintain flow.
**Action:** Always check the primary language of the app before adding UX enhancements and match the linguistic context.

## 2025-05-14 - [IoT Interaction Feedback]
**Learning:** Hardware-triggering actions (like starting an irrigation system via ESP32/Firebase) have inherent latency. Without immediate visual feedback (loading spinners), users may double-tap or assume the app is frozen.
**Action:** Always implement loading states for buttons that trigger asynchronous hardware or backend operations.

## 2025-05-23 - [Chat Auto-Scrolling Pattern]
**Learning:** For chat-based interfaces in Flutter, automatic scrolling must be triggered using `WidgetsBinding.instance.addPostFrameCallback` to ensure the scroll controller targets the new `maxScrollExtent` after the framework finishes rendering the new message.
**Action:** Use this pattern whenever implementing lists with dynamically added content that requires user focus.
