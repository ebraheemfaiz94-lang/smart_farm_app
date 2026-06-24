
## 2026-06-24 - Notification Screen Selector Optimization
**Learning:** In a data-driven Flutter app with frequent provider updates (e.g., sensor data every 8s), global screen rebuilds are a major source of jank. Using a Selector with a custom data class that implements deep equality (listEquals) is the most effective way to scope rebuilds.
**Action:** Always prefer Selector over Provider.of when only a subset of data is needed for the UI, and ensure complex data types (lists/maps) use explicit equality checks to avoid reference-based false positives for changes.
