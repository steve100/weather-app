from typing import Dict, Tuple

NWS_HEADERS = {
    "User-Agent": "nws-weather-flask/0.1 (https://github.com/yourname; you@example.com)",
    "Accept": "application/geo+json",
}

OPEN_METEO_HEADERS = {
    "User-Agent": "nws-weather-geocoder-open-meteo/0.1 (https://github.com/yourname; you@example.com)",
}

NOMINATIM_HEADERS = {
    "User-Agent": "nws-weather-geocoder-nominatim/0.1 (https://github.com/yourname; you@example.com)",
}

DEFAULT_CITY_NAME = "Raleigh, NC"
DEFAULT_LAT = 35.7803977
DEFAULT_LON = -78.6390989

KNOWN_CITY_COORDS: Dict[str, Tuple[float, float]] = {
    "raleigh, nc": (DEFAULT_LAT, DEFAULT_LON),
    "pittsboro, nc": (35.7201, -79.1772),
}
