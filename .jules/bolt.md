## 2025-05-15 - Efficient List Reversal in Builders
**Learning:** Using `list.reversed.toList()` inside a `build` method or `ListView.builder` creates a new list copy on every rebuild, which is an O(N) operation and increases memory pressure.
**Action:** Use index-based reverse access `list[list.length - 1 - index]` inside `itemBuilder` to achieve O(1) access without additional allocations.

## 2025-05-15 - State Propagation Deduplication
**Learning:** Providers that trigger `notifyListeners()` on every sensor update (even if unchanged) cause massive unnecessary rebuild trees across the app, especially with periodic timers.
**Action:** Implement equality checks in update methods to only set `changed = true` and notify when data actually differs.
