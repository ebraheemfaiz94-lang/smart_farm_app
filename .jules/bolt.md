## 2025-01-24 - Centralized Sensor State Pattern
**Learning:** Polling sensor data with local `setState` in a parent widget (like `HomeScreen`) causes unnecessary full-screen rebuilds. Moving this data (e.g., `waterFlow`) to a global `ChangeNotifier` and using targeted `Selector` widgets isolates rebuilds to only the specific UI components that need the data.
**Action:** Always prefer centralizing periodically updated sensor data in `FarmProvider` and using `Selector` in the UI to minimize the rebuild scope.

## 2025-01-24 - Redundant Notification Guarding
**Learning:** `notifyListeners()` in a `ChangeNotifier` can be expensive if triggered frequently with unchanged data. Explicit equality checks (e.g., `if (newValue != oldValue)`) before updating state and calling `notifyListeners()` significantly reduce redundant UI work.
**Action:** Implement guard clauses in `updateBulk` and other state-mutating methods to ensure `notifyListeners()` is only called when data actually changes.
