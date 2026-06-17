## 2025-05-14 - [Arabic UX Consistency]
**Learning:** In a primarily Arabic application, all micro-UX elements like Tooltips and ARIA labels must be consistently in Arabic to avoid user confusion and maintain flow.
**Action:** Always check the primary language of the app before adding UX enhancements and match the linguistic context.

## 2025-05-14 - [IoT Interaction Feedback]
**Learning:** Hardware-triggering actions (like starting an irrigation system via ESP32/Firebase) have inherent latency. Without immediate visual feedback (loading spinners), users may double-tap or assume the app is frozen.
**Action:** Always implement loading states for buttons that trigger asynchronous hardware or backend operations.

## 2025-05-15 - [Conversational AI UX]
**Learning:** Chat interfaces require specific affordances like auto-scrolling to the latest message and distinct visual separation between participants to feel natural. An empty state with clear instructions helps onboard users to the AI assistant.
**Action:** Implement `ScrollController` for chat lists and use asymmetrical bubble styling to indicate message directionality. Always provide a fallback view for empty lists.
