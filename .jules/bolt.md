## 2025-05-15 - Drawer Lazy Loading
**Learning:** Instantiating all screen widgets directly in the `MainDrawer` items list caused unnecessary memory allocation and CPU cycles every time the drawer was opened, as Flutter builds the entire list of items.
**Action:** Use builder functions `() => Widget()` in navigation helper methods to ensure screens are only instantiated when the user actually navigates to them.
