## 2025-05-15 - Efficient Reverse List Display in Flutter
**Learning:** Using `.reversed.toList()` in a `ListView.builder` creates a new list and performs an O(N) operation on every rebuild. In contrast, using index-based reverse access (e.g., `list[list.length - 1 - index]`) provides O(1) access to items in reverse chronological order without additional memory allocation or processing overhead.
**Action:** Always prefer direct index-based reverse access in `ListView.builder` when displaying items from most recent to oldest.
