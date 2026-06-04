## 2025-05-24 - Optimizing Analytics Rebuilds
**Learning:** Broad `Provider.of` usage in screens with complex state (like `AnalyticsScreen`) triggers full-screen rebuilds on every state change, even for unrelated sensors. Moving calculations to private data classes and using `Selector` isolates these rebuilds and improves efficiency.
**Action:** Always prefer `Selector` over `Provider.of` for screen-level data access, and encapsulate derived state in helper classes to keep the `build` method light.
