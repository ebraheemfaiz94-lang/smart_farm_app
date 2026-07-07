## 2025-05-20 - Flutter Rebuild and Allocation Optimizations
**Learning:** Using `Selector` instead of `Provider.of` prevents unnecessary screen rebuilds when unrelated state changes. Additionally, moving static data to `static const` prevents redundant object allocations during the widget build cycle.
**Action:** Always prefer `Selector` for targeting specific state properties in UI screens and use `static const` for data that doesn't change.
