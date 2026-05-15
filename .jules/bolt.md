## 2025-05-15 - Index-based List Reversal in Flutter Build Methods
**Learning:** Calling `list.reversed.toList()` inside a `build` method or `ListView.builder` is an $O(N)$ operation that allocates a new list on every rebuild. For large lists or frequent updates (like sensor data in this app), this causes significant GC pressure and frame drops.
**Action:** Use index-based access `list[list.length - 1 - index]` to achieve the same result in $O(1)$ time without extra memory allocation.

## 2025-05-15 - Targeted Rebuilds with Selector
**Learning:** Using `Provider.of<T>(context)` in a screen that only needs a specific sub-property causes the entire screen to rebuild whenever ANY property in the provider changes. In this app, sensor updates (every 8s) were triggering full rebuilds of the History screen even though the history list didn't change.
**Action:** Use `Selector<Provider, Property>` to isolate rebuilds to only when the specific data consumed by the widget actually changes.
