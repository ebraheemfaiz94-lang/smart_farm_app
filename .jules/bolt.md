## 2025-05-24 - Efficient List Reversal in ListView.builder
**Learning:** Using `list.reversed.toList()` inside a `build` method or `ListView.builder` creates a new list and copies all elements, which is an O(N) operation in both time and space. In a frequently rebuilding UI, this can cause significant GC pressure and CPU overhead.
**Action:** Use O(1) direct index access `list[list.length - 1 - index]` within the `itemBuilder` of a `ListView.builder` to display items in reverse chronological order without additional memory allocation.
