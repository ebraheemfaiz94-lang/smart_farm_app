## 2025-05-15 - [O(1) Reverse List Access in Flutter]
**Learning:** Using `.reversed.toList()` in Flutter's `build` method is an $O(N)$ operation that creates a new list allocation on every build. For long lists like history logs, this adds unnecessary GC pressure and CPU overhead.
**Action:** Use direct index-based access `list[list.length - 1 - index]` inside `ListView.builder` to achieve newest-first display with O(1) overhead and zero extra allocations.

## 2025-05-15 - [Selector vs Provider.of]
**Learning:** `Provider.of<T>(context)` triggers a rebuild of the entire widget whenever *any* property of `T` changes. In high-frequency data apps (like sensors), this is extremely wasteful.
**Action:** Always use granular `Selector<T, P>` to isolate rebuilds to only the specific data properties being consumed, especially for the main body of a Screen.
