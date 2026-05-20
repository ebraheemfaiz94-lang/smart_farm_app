## 2025-05-15 - Redundant Rebuilds in Polling-based Provider
**Learning:** In applications using periodic polling (e.g., every 8 seconds), a `ChangeNotifier` that unconditionally calls `notifyListeners()` on every update causes massive CPU waste by rebuilding the entire widget tree even when data hasn't changed.
**Action:** Always implement explicit equality checks (`if (newValue != oldValue)`) in `updateBulk` or similar methods before setting the `changed` flag to ensure `notifyListeners()` is only called on actual state transitions.
