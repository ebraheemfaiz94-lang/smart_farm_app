## 2025-05-15 - Targeted Rebuilds in Frequent Update Environments
**Learning:** In applications where a central Provider (like `FarmProvider`) is updated frequently by background timers (every 8 seconds), using `Provider.of(context)` at the top of the widget tree causes excessive rebuilds of static content. `Selector` is essential to isolate rebuilds to only the necessary data fragments.
**Action:** Always prefer `Selector` or `Consumer` with small scopes for data-heavy screens to maintain 60fps during background state updates.

## 2025-05-15 - O(1) Reverse List Rendering
**Learning:** For chronological logs, `ListView.builder` with `history.reversed.toList()` creates an $O(N)$ copy of the list on every build. Manually calculating the reverse index (`length - 1 - index`) provides the same UX with $O(1)$ overhead and zero additional memory allocation.
**Action:** Use index manipulation for reversed chronological displays in performance-critical list views.
