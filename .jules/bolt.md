## 2025-05-22 - O(N) calculations in Flutter Build Methods
**Learning:** Using `Provider.of<T>(context)` at the top of a complex screen causes the entire screen to rebuild on every state change. If the `build` method contains O(N) operations like `fold` or `reduce` on history lists, these expensive calculations run on every frame/rebuild, leading to jank and inefficiency.
**Action:** Use granular `Selector<T, P>` widgets to isolate rebuilds and move O(N) logic into data container classes or the selector itself to pre-calculate metrics only when relevant data changes.
