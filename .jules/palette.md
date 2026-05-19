## 2026-05-19 - Enhanced AI Chat Experience
**Learning:** Standard chat interface expectations include automatic scrolling to the latest message and supporting 'Send on Enter' via the keyboard. Implementing these improves the 'smoothness' and accessibility of the interface.
**Action:** Always use a ScrollController with addPostFrameCallback for chat-like lists and implement onSubmitted for text fields in messaging contexts.
