import urllib.parse
from typing import Any, Dict, List, Optional

import requests

from .config import (
    OPEN_METEO_HEADERS,
    NOMINATIM_HEADERS,
    KNOWN_CITY_COORDS,
)
from .weather import http_get_json


def _build_name_variants(raw: str) -> List[str]:
    raw = raw.strip()
    candidates: List[str] = []
    if raw:
        candidates.append(raw)

    if "," in raw:
        city, _, state = raw.partition(",")
        city = city.strip()
        state = state.strip()
        if city:
            candidates.append(city)
            if state:
                candidates.append(f"{city} {state}")
                candidates.append(f"{city}, {state}, USA")

    seen = set()
    uniq: List[str] = []
    for q in candidates:
        key = q.lower()
        if key and key not in seen:
            seen.add(key)
            uniq.append(q)
    return uniq


def geocode_open_meteo(name: str) -> Optional[Dict[str, float]]:
    for q in _build_name_variants(name):
        q_norm = q.replace(",", " ")
        query = urllib.parse.quote(q_norm)
        url = (
            "https://geocoding-api.open-meteo.com/v1/search"
            f"?name={query}&count=1&language=en&format=json"
        )
        try:
            data = http_get_json(url, OPEN_METEO_HEADERS)
        except requests.RequestException:
            continue

        results = data.get("results")
        if results:
            r = results[0]
            return {"lat": float(r["latitude"]), "lon": float(r["longitude"])}

    return None


def geocode_nominatim(name: str) -> Optional[Dict[str, float]]:
    base_url = "https://nominatim.openstreetmap.org/search"

    for q in _build_name_variants(name):
        params = {"q": q, "format": "json", "limit": 1, "addressdetails": 0}
        try:
            data = http_get_json(base_url, NOMINATIM_HEADERS, params=params)
        except requests.HTTPError as e:
            if e.response is not None and e.response.status_code == 403:
                return None
            continue
        except requests.RequestException:
            continue

        if not isinstance(data, list) or not data:
            continue

        first = data[0]
        try:
            return {
                "lat": float(first["lat"]),
                "lon": float(first["lon"]),
            }
        except (KeyError, ValueError, TypeError):
            continue

    return None


def geocode_smart(name: str, geocoder: str) -> Optional[Dict[str, float]]:
    key = name.strip().lower()

    if key in KNOWN_CITY_COORDS:
        lat, lon = KNOWN_CITY_COORDS[key]
        return {"lat": lat, "lon": lon}

    g = geocoder.lower()

    if g == "nominatim":
        geo = geocode_nominatim(name)
        if geo:
            return geo
        return geocode_open_meteo(name)

    if g == "open-meteo":
        geo = geocode_open_meteo(name)
        if geo:
            return geo
        return geocode_nominatim(name)

    geo = geocode_nominatim(name)
    if geo:
        return geo
    geo = geocode_open_meteo(name)
    if geo:
        return geo
    if key in KNOWN_CITY_COORDS:
        lat, lon = KNOWN_CITY_COORDS[key]
        return {"lat": lat, "lon": lon}
    return None
