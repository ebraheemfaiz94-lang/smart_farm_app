## 2025-01-24 - Efficient List Reversal in ListView.builder
**Learning:** Using `list.reversed.toList()` inside a `ListView.builder` or even right before it in the `build` method creates a new list copy on every rebuild, which is O(N) in both time and space. For large lists, this can cause UI jank.
**Action:** Use O(1) reverse indexing `list[list.length - 1 - index]` directly inside the `itemBuilder` to avoid unnecessary memory allocations and processing.
