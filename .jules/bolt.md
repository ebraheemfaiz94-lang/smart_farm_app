## 2025-05-21 - [Selector Optimization in HistoryScreen]
**Learning:** Using `Provider.of<T>(context)` in a screen that displays data from a large model (like `FarmProvider`) causes the entire screen to rebuild whenever *any* model property changes. In this app, frequent sensor updates (every 8s) trigger unnecessary rebuilds of the `HistoryScreen` even though it only cares about the `history` list.
**Action:** Always use `Selector` to scope rebuilds to specific data fields, especially in screens that observe data that changes less frequently than other fields in the same provider.
