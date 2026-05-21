## 2025-05-14 - WeatherService Caching
**Learning:** The application polls for weather data every 8 seconds in `HomeScreen.initState` (via `Timer.periodic`), leading to high network overhead and potential API rate-limiting for data that rarely changes that quickly.
**Action:** Implemented a 5-minute cache in `WeatherService` and standardized `ApiConfig.requestTimeout` to optimize these frequent background updates.
