## 2026-06-08 - HistoryScreen optimization
**Learning:** Broad `Provider.of<T>(context)` calls in Flutter screens with high-frequency data updates (like sensor streams) cause significant jank by rebuilding the entire screen, including static elements like `Scaffold` and `Drawer`.
**Action:** Use `Selector<T, P>` to scope rebuilds to specific data changes and implement O(1) index-based reverse access (`history[history.length - 1 - index]`) for chronological logs to avoid O(N) list copying.
