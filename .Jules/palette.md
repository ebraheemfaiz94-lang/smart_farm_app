## 2025-05-14 - [Arabic UX Consistency]
**Learning:** In a primarily Arabic application, all micro-UX elements like Tooltips and ARIA labels must be consistently in Arabic to avoid user confusion and maintain flow.
**Action:** Always check the primary language of the app before adding UX enhancements and match the linguistic context.

## 2025-05-14 - [IoT Interaction Feedback]
**Learning:** Hardware-triggering actions (like starting an irrigation system via ESP32/Firebase) have inherent latency. Without immediate visual feedback (loading spinners), users may double-tap or assume the app is frozen.
**Action:** Always implement loading states for buttons that trigger asynchronous hardware or backend operations.

## 2025-05-24 - [Conversational Interface Polish]
**Learning:** For chat-like interfaces, manual scrolling and button-only submission feel "broken" to users accustomed to modern messaging apps. `ScrollController` with `addPostFrameCallback` and `onSubmitted` are essential, not optional, for a professional feel. Additionally, `maxLength` serves as a micro-UX guardrail against accidental large pastes.
**Action:** Bundle auto-scroll, keyboard submission, and input length limits as a standard "Conversational UX" pattern.
