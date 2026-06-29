## 2025-05-16 - [Memoizing derived collections in Selector]
**Learning:** In Flutter, when using `Selector` to watch derived collections (like lists calculated in the build method), simple list reference comparison fails to prevent rebuilds because the list is recreated every time.
**Action:** Use specialized data classes with `operator ==` and `hashCode` overrides using `listEquals` and `Object.hashAll` to ensure the `Selector` only triggers when the semantic content of the collection changes.
