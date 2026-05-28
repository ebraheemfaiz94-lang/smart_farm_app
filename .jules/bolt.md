## 2025-05-14 - [O(N) vs O(1) History Rendering]
**Learning:** Using `history.reversed.toList()` inside a `Selector` builder for a `ListView.builder` causes an $O(N)$ allocation and copy every time the provider notifies, which can become a bottleneck as the history list grows.
**Action:** Use direct index-based reverse access (`history[history.length - 1 - index]`) to maintain $O(1)$ item access with zero extra allocations.

## 2025-05-14 - [Const Constructors for Global Widgets]
**Learning:** Widgets like `MainDrawer` that are used on every screen but never change should use `const` constructors. This allows Flutter to canonicalize the widget and skip rebuilds of the entire drawer tree.
**Action:** Always implement `const` constructors for static `StatelessWidget`s and apply `const` at all call sites.
