## 2026-05-31 - Optimized List Reversal in History Screens
**Learning:** Using `.reversed.toList()` in `ListView.builder` creates a new list allocation on every rebuild, which is O(N) memory and time. Direct index-based reverse access (`list[list.length - 1 - index]`) is O(1) overhead.
**Action:** Always use index-based reverse access for historical data lists to maintain peak performance as history grows.
