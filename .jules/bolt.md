## 2025-05-16 - Optimization of Derived State in Flutter Providers

**Learning:** This codebase frequently uses top-level `Provider.of<FarmProvider>(context)` in screens like `NotificationsScreen`, `HistoryScreen`, and `AnalyticsScreen`. This triggers a full-screen rebuild whenever any value in the provider changes (e.g., every 8 seconds via `HomeScreen` timer). Furthermore, performing O(N) calculations like `fold`, `reduce`, or `where` inside the `build` method compounds this inefficiency.

**Action:** Always use `Selector<Provider, DataClass>` for screens consuming complex providers. Encapsulate derived calculations into a specialized data class that implements `operator ==` (using `listEquals` for collections) and `hashCode` (using `Object.hashAll`). This ensures rebuilds only occur when the *semantic* data has actually changed and moves O(N) overhead out of the build loop.
