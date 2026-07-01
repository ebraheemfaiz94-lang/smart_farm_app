## 2025-05-16 - Selector-based UI Throttling
**Learning:** Using `Selector` with a dedicated data class and `listEquals` effectively "throttles" UI rebuilds. Even if the Provider notifies frequently (e.g., sensor jitter), the UI only rebuilds if the *semantic* data (the generated alerts) changes.
**Action:** Always prefer `Selector` with a value-equatable data class for screens consuming derived state from a high-frequency `ChangeNotifier`.
