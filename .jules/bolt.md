## 2025-05-14 - Weather Polling Anti-pattern
**Learning:** Polling external weather APIs at the same frequency as local/real-time sensors (every 8 seconds) creates unnecessary network traffic and battery drain, as weather data is typically updated by providers at much longer intervals (hourly or every 15-60 minutes).
**Action:** Implement service-level caching (e.g., 5-minute TTL) for weather data and other slow-changing external resources to reduce network requests by >90% without sacrificing application accuracy.
