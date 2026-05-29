## 2026-05-29 - Efficient Reverse List Rendering in Flutter
**Learning:** Using `list.reversed.toList()` inside a build method or Selector creates a new list and copies all elements ((N)$ time and space) every time the widget rebuilds.
**Action:** Use direct index-based reverse access `list[list.length - 1 - index]` within `ListView.builder` to achieve (1)$ space overhead and avoid unnecessary allocations.
