## 2025-05-19 - Flutter Selector Optimization for Derived Data

**Learning:** In Flutter, the `Selector` widget only prevents rebuilds if the selected value's equality check (`==`) returns true. For derived data (like lists of alerts generated on the fly), a standard `Selector` will often trigger a rebuild on every change to the provider because a new object instance is created each time.

**Action:** When using `Selector` for derived lists or complex objects, always implement a custom data class with equality overrides using `listEquals` and `Object.hashAll` to ensure that rebuilds only occur when the actual content changes.
