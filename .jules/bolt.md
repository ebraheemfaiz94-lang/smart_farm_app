## 2025-01-24 - Selector-based optimization for AnalyticsScreen
**Learning:** Moving O(N) calculations (fold, reduce, List.generate) from the `build` method into a `Selector`'s selector function or a dedicated data class significantly reduces build complexity and prevents unnecessary UI redraws. Using `const` constructors for static widgets like `MainDrawer` further optimizes rebuild overhead.
**Action:** Always prefer `Selector` over `Provider.of` for complex screens to isolate rebuilds and encapsulate derived state logic.
