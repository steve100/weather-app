from typing import Any, Dict, List, Optional

import requests

from .config import NWS_HEADERS


def http_get_json(
    url: str,
    headers: Dict[str, str],
    params: Optional[Dict[str, Any]] = None,
) -> Dict[str, Any]:
    r = requests.get(url, headers=headers, params=params, timeout=15)
    r.raise_for_status()
    return r.json()


def c_to_f(c: Optional[float]) -> Optional[float]:
    if c is None:
        return None
    return c * 9.0 / 5.0 + 32.0


def ms_to_mph(ms: Optional[float]) -> Optional[float]:
    if ms is None:
        return None
    return ms * 2.23693629


def deg_to_cardinal(deg: Optional[float]) -> Optional[str]:
    if deg is None:
        return None
    dirs = [
        "N", "NNE", "NE", "ENE",
        "E", "ESE", "SE", "SSE",
        "S", "SSW", "SW", "WSW",
        "W", "WNW", "NW", "NNW",
    ]
    i = int((deg + 11.25) / 22.5) % 16
    return dirs[i]


def get_point(lat: float, lon: float) -> Dict[str, Any]:
    url = f"https://api.weather.gov/points/{lat},{lon}"
    return http_get_json(url, NWS_HEADERS)


def get_latest_observation(point: Dict[str, Any]) -> Dict[str, Any]:
    stations_url = point["properties"]["observationStations"]
    stations = http_get_json(stations_url, NWS_HEADERS)
    features = stations.get("features", [])
    if not features:
        return {}

    first_station_url = features[0]["id"]
    latest_obs_url = f"{first_station_url}/observations/latest"
    obs = http_get_json(latest_obs_url, NWS_HEADERS)
    props = obs.get("properties", {})

    def val(field: str) -> Optional[float]:
        f = props.get(field)
        if not isinstance(f, dict):
            return None
        return f.get("value")

    temp_c = val("temperature")
    rh = val("relativeHumidity")
    wind_speed_ms = val("windSpeed")
    wind_dir_deg = val("windDirection")
    heat_index_c = val("heatIndex")
    wind_chill_c = val("windChill")

    feels_c = heat_index_c if heat_index_c is not None else wind_chill_c
    feels_f = c_to_f(feels_c) if feels_c is not None else c_to_f(temp_c)

    temp_f = c_to_f(temp_c)
    wind_speed_mph = ms_to_mph(wind_speed_ms)
    wind_dir_card = deg_to_cardinal(wind_dir_deg)

    def r(x: Optional[float]) -> Optional[float]:
        return round(x, 1) if isinstance(x, (int, float)) else None

    return {
        "raw_station": props.get("station"),
        "time": props.get("timestamp"),
        "condition": props.get("textDescription"),
        "temperature_F": r(temp_f),
        "humidity_percent": r(rh),
        "wind": {
            "direction_degrees": r(wind_dir_deg),
            "direction_cardinal": wind_dir_card,
            "speed_mph": r(wind_speed_mph),
        },
        "feels_like_F": r(feels_f),
    }


def get_forecast_periods(point: Dict[str, Any]) -> List[Dict[str, Any]]:
    forecast_url = point["properties"]["forecast"]
    data = http_get_json(forecast_url, NWS_HEADERS)
    return data.get("properties", {}).get("periods", [])


def get_hourly_periods(point: Dict[str, Any]) -> List[Dict[str, Any]]:
    hourly_url = point["properties"]["forecastHourly"]
    data = http_get_json(hourly_url, NWS_HEADERS)
    return data.get("properties", {}).get("periods", [])


def build_weather(lat: float, lon: float, hours: int = 24) -> Dict[str, Any]:
    point = get_point(lat, lon)
    rel_loc = (
        point.get("properties", {})
        .get("relativeLocation", {})
        .get("properties", {})
    )

    current = get_latest_observation(point)
    forecast_periods = get_forecast_periods(point)
    hourly_periods = get_hourly_periods(point)

    hourly_out: List[Dict[str, Any]] = []
    for p in hourly_periods[:hours]:
        hourly_out.append(
            {
                "startTime": p.get("startTime"),
                "temperature_F": p.get("temperature"),
                "wind": {
                    "direction": p.get("windDirection"),
                    "speed": p.get("windSpeed"),
                },
                "precipitation_chance_percent": p.get(
                    "probabilityOfPrecipitation", {}
                ).get("value"),
                "shortForecast": p.get("shortForecast"),
            }
        )

    daily_out: List[Dict[str, Any]] = []
    for p in forecast_periods:
        daily_out.append(
            {
                "name": p.get("name"),
                "isDaytime": p.get("isDaytime"),
                "temperature": p.get("temperature"),
                "temperatureUnit": p.get("temperatureUnit"),
                "windSpeed": p.get("windSpeed"),
                "windDirection": p.get("windDirection"),
                "shortForecast": p.get("shortForecast"),
                "detailedForecast": p.get("detailedForecast"),
                "startTime": p.get("startTime"),
                "endTime": p.get("endTime"),
            }
        )

    return {
        "location": {
            "city": rel_loc.get("city"),
            "state": rel_loc.get("state"),
            "lat": lat,
            "lon": lon,
        },
        "current": current,
        "hourly": hourly_out,
        "forecast_7day": daily_out,
    }
