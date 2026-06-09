## 2026-06-09 - [Scoped Rebuilds for Lists]
**Learning:** Using `Selector` with `List` types in Flutter is safe only if the Provider ensures a new List reference is created (e.g., via `List.from`) whenever the contents change. Otherwise, the identity check (`==`) will fail to trigger a rebuild.
**Action:** Always verify the Provider's update pattern before applying `Selector` to collections to avoid silent UI update bugs.
