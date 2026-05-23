## 2025-05-14 - Centralized Polled Data vs Local State
**Learning:** Polled sensor data (like `waterFlow`) managed via local `setState` in a screen's `initState` timer causes full-screen rebuilds on every tick, even if the data hasn't changed. Centralizing this in a `ChangeNotifier` with explicit equality checks and using `Selector` widgets prevents these unnecessary rebuilds.
**Action:** Always check for local `setState` patterns in screens that poll APIs or Firebase, and migrate them to a centralized provider with gated updates.
