## 2025-05-21 - Lazy Drawer Instantiation
**Learning:** Instantiating all navigation screens (10+) inside a `MainDrawer` helper method on every build consumes redundant memory and CPU, especially since the drawer is rebuilt on every sensor update in the parent screen.
**Action:** Use a builder closure (`Widget Function()`) for navigation items to defer screen instantiation until the user actually taps the item, and use `const` constructors for the drawer to allow Flutter to cache the widget.
