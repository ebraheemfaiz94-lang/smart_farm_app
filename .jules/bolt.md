## 2025-05-15 - Optimized SmartDashboard List Performance
**Learning:** Found a common Flutter performance anti-pattern: `SingleChildScrollView` + `Column` + `ListView.builder(shrinkWrap: true)`. This disables list virtualization, causing all items to be built at once. Also identified that `list.reversed.toList()` in a builder is O(N) and creates unnecessary garbage.
**Action:** Use `CustomScrollView` with `SliverList` for large lists instead of `shrinkWrap: true`. Use index-based reverse access `list[length - 1 - index]` for O(1) retrieval without allocations.
