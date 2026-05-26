
## 2025-05-22 - State Centralization & Equality Guards
**Learning:** Moving frequently polled data (like water flow) from local setState to a centralized Provider allows for targeted UI rebuilds using Selectors. Additionally, explicit equality checks in the Provider update methods prevent redundant notifyListeners() calls when the data hasn't actually changed.
**Action:** Always prefer centralizing polled sensor data in the Provider and use Selectors in the UI. Implement 'if (newValue != oldValue)' guards in all state update methods.
