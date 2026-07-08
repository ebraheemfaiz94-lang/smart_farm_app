## 2025-05-21 - Memoizing Map Keys
**Learning:** Calling `.keys.toList()` on a Dart `Map` is an $O(N)$ operation that creates a new list every time. In services where this data is frequently accessed (e.g., populating dropdowns or lists), this leads to unnecessary allocations and CPU cycles.
**Action:** Use a private static field to cache the list after the first computation and invalidate it only when the underlying map data changes.
