import json
from typing import Any, Dict, Optional

from flask import Blueprint, render_template, request

from .config import DEFAULT_CITY_NAME, DEFAULT_LAT, DEFAULT_LON
from .geocode import geocode_smart
from .weather import build_weather

main_bp = Blueprint("main", __name__)


@main_bp.route("/", methods=["GET", "POST"])
def index():
    location_name = ""
    geocoder = "smart"
    hours = 24
    sections = {
        "location": True,
        "current": True,
        "hourly": False,
        "forecast_7day": False,
    }
    result: Optional[Dict[str, Any]] = None
    raw_json = ""
    error: Optional[str] = None

    if request.method == "POST":
        location_name = request.form.get("location_name", "").strip()
        geocoder = request.form.get("geocoder", "smart")
        hours = int(request.form.get("hours", "24") or "24")

        sections = {
            "location": bool(request.form.get("section_location")),
            "current": bool(request.form.get("section_current")),
            "hourly": bool(request.form.get("section_hourly")),
            "forecast_7day": bool(request.form.get("section_forecast_7day")),
        }
        if not any(sections.values()):
            sections = {
                "location": True,
                "current": True,
                "hourly": True,
                "forecast_7day": True,
            }

        if not location_name:
            error = "Please enter a location name."
        else:
            geo = geocode_smart(location_name, geocoder)
            if not geo:
                error = f"Could not geocode location: {location_name} using {geocoder}"
            else:
                try:
                    data = build_weather(geo["lat"], geo["lon"], hours)
                    out: Dict[str, Any] = {}
                    if sections["location"]:
                        out["location"] = data["location"]
                    if sections["current"]:
                        out["current"] = data["current"]
                    if sections["hourly"]:
                        out["hourly"] = data["hourly"]
                    if sections["forecast_7day"]:
                        out["forecast_7day"] = data["forecast_7day"]
                    result = out
                    raw_json = json.dumps(out, indent=2)
                except Exception as e:
                    error = f"Error fetching weather: {e}"
    else:
        try:
            data = build_weather(DEFAULT_LAT, DEFAULT_LON, hours)
            result = {
                "location": data["location"],
                "current": data["current"],
                "hourly": [],
                "forecast_7day": [],
            }
            raw_json = json.dumps(result, indent=2)
            location_name = DEFAULT_CITY_NAME
        except Exception as e:
            error = f"Error fetching default weather: {e}"

    return render_template(
        "index.html",
        location_name=location_name,
        geocoder=geocoder,
        hours=hours,
        sections=sections,
        result=result,
        raw_json=raw_json,
        error=error,
    )
