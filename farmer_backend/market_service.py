import os
import time
import json
import threading
from pathlib import Path

import requests
from dotenv import load_dotenv


# ==================================================
# DATA.GOV.IN CONFIGURATION
# ==================================================

API_URL = (
    "https://api.data.gov.in/resource/"
    "9ef84268-d588-465a-a308-a864a43d0070"
)

PROJECT_ROOT = Path(__file__).resolve().parent.parent

load_dotenv(PROJECT_ROOT / ".env")

API_KEY = os.getenv("DATA_GOV_API_KEY", "").strip()

TIMEOUT = (15, 60)

DEFAULT_LIMIT = 100
MAX_LIMIT = 100

MAX_RETRIES = 3

RETRY_STATUS_CODES = {
    429,
    500,
    502,
    503,
    504
}

# ==================================================
# FILTER CACHE CONFIGURATION
# ==================================================

CACHE_DIR = Path(__file__).resolve().parent / "cache"

CACHE_FILE = CACHE_DIR / "market_filters.json"

# Cache expires after 6 hours.
CACHE_DURATION = 6 * 60 * 60

CACHE_LOCK = threading.Lock()


# ==================================================
# API REQUEST FUNCTION
# ==================================================

def fetch_market_data(
    state=None,
    district=None,
    market=None,
    commodity=None,
    limit=DEFAULT_LIMIT,
    offset=0
):

    if not API_KEY:
        raise RuntimeError(
            "DATA_GOV_API_KEY is missing. "
            "Check your project root .env file."
        )

    limit = max(1, min(int(limit), MAX_LIMIT))
    offset = max(0, int(offset))

    params = {
        "api-key": API_KEY,
        "format": "json",
        "limit": limit,
        "offset": offset
    }

    if state:
        params["filters[state.keyword]"] = state

    if district:
        params["filters[district]"] = district

    if market:
        params["filters[market]"] = market

    if commodity:
        params["filters[commodity]"] = commodity

    last_error = None

    for attempt in range(MAX_RETRIES + 1):

        try:

            response = requests.get(
                API_URL,
                params=params,
                timeout=TIMEOUT,
                headers={
                    "Accept": "application/json",
                    "User-Agent": "SmartFarmAI/1.0"
                }
            )

            if response.status_code in RETRY_STATUS_CODES:

                if attempt < MAX_RETRIES:

                    wait_time = 2 ** (attempt + 1)

                    print(
                        f"Market API returned "
                        f"{response.status_code}. "
                        f"Retrying in {wait_time} seconds..."
                    )

                    time.sleep(wait_time)
                    continue

            response.raise_for_status()

            data = response.json()

            if not isinstance(data, dict):
                raise RuntimeError(
                    "Unexpected Government API response."
                )

            records = data.get("records", [])

            if not isinstance(records, list):
                raise RuntimeError(
                    "Invalid market records received."
                )

            return {
                "success": True,
                "total": int(data.get("total", len(records))),
                "count": len(records),
                "offset": offset,
                "limit": limit,
                "records": records
            }

        except (
            requests.Timeout,
            requests.ConnectionError
        ) as error:

            last_error = error

            if attempt < MAX_RETRIES:

                wait_time = 2 ** (attempt + 1)

                print(
                    f"Market API connection failed. "
                    f"Retrying in {wait_time} seconds..."
                )

                time.sleep(wait_time)
                continue

            break

        except requests.HTTPError as error:

            raise RuntimeError(
                f"Government API HTTP error: {error}"
            ) from error

        except requests.RequestException as error:

            raise RuntimeError(
                f"Government API request failed: {error}"
            ) from error

        except ValueError as error:

            raise RuntimeError(
                "Government API returned invalid JSON."
            ) from error

    raise RuntimeError(
        f"Government market API failed after "
        f"{MAX_RETRIES + 1} attempts: {last_error}"
    )


# ==================================================
# GET MARKET PRICES
# ==================================================

def get_market_prices(
    state=None,
    district=None,
    market=None,
    commodity=None,
    limit=DEFAULT_LIMIT,
    offset=0
):

    result = fetch_market_data(
        state=state,
        district=district,
        market=market,
        commodity=commodity,
        limit=limit,
        offset=offset
    )

    return result["records"]


# ==================================================
# GET ALL INDIA MARKET PRICES
# ==================================================

def get_all_india_prices(
    limit=DEFAULT_LIMIT,
    offset=0
):

    return fetch_market_data(
        limit=limit,
        offset=offset
    )


# ==================================================
# EXTRACT UNIQUE VALUES
# ==================================================

def extract_unique_values(records, field):

    values = set()

    for record in records:

        value = record.get(field)

        if value:

            values.add(str(value).strip())

    return sorted(values, key=str.lower)


# ==================================================
# FETCH ALL MARKET RECORDS
# ==================================================

def fetch_all_market_records():

    print("\n====================================")
    print("BUILDING COMPLETE MARKET FILTER CACHE")
    print("====================================\n")

    all_records = []

    offset = 0
    page_limit = MAX_LIMIT

    total_records = None

    while True:

        print(
            f"Fetching market records: "
            f"{offset} onwards..."
        )

        result = fetch_market_data(
            limit=page_limit,
            offset=offset
        )

        records = result["records"]

        if total_records is None:
            total_records = result["total"]

            print(
                f"\nTotal records reported by API: "
                f"{total_records}\n"
            )

        if not records:
            break

        all_records.extend(records)

        offset += len(records)

        print(
            f"Downloaded {len(all_records)} "
            f"/ {total_records} records"
        )

        if offset >= total_records:
            break

        if len(records) < page_limit:
            break

    if not all_records:
        raise RuntimeError(
            "No market records were received."
        )

    print("\nMarket data download completed.")

    return all_records


# ==================================================
# SAVE MARKET FILTER CACHE
# ==================================================

def save_market_filter_cache(records):

    CACHE_DIR.mkdir(
        parents=True,
        exist_ok=True
    )

    cache_data = {
        "created_at": time.time(),
        "total_records": len(records),
        "records": records
    }

    temporary_file = CACHE_FILE.with_suffix(".tmp")

    with open(
        temporary_file,
        "w",
        encoding="utf-8"
    ) as file:

        json.dump(
            cache_data,
            file,
            ensure_ascii=False
        )

    os.replace(
        temporary_file,
        CACHE_FILE
    )

    print(
        f"\nMarket filter cache saved: {CACHE_FILE}"
    )


# ==================================================
# LOAD MARKET FILTER CACHE
# ==================================================

def load_market_filter_cache():

    if not CACHE_FILE.exists():
        return None

    try:

        with open(
            CACHE_FILE,
            "r",
            encoding="utf-8"
        ) as file:

            cache_data = json.load(file)

        created_at = cache_data.get("created_at", 0)

        if time.time() - created_at > CACHE_DURATION:

            print("Market filter cache expired.")

            return None

        records = cache_data.get("records")

        if not isinstance(records, list) or not records:
            return None

        print(
            f"Using cached market records: "
            f"{len(records)}"
        )

        return records

    except (
        OSError,
        json.JSONDecodeError,
        AttributeError
    ) as error:

        print(
            f"Unable to read market cache: {error}"
        )

        return None


# ==================================================
# GET COMPLETE MARKET FILTER RECORDS
# ==================================================

def get_complete_market_records():

    with CACHE_LOCK:

        records = load_market_filter_cache()

        if records is not None:
            return records

        records = fetch_all_market_records()

        save_market_filter_cache(records)

        return records


# ==================================================
# MARKET FILTER OPTIONS
# ==================================================

def get_market_filter_options(
    state=None,
    district=None,
    limit=DEFAULT_LIMIT,
    offset=0
):

    # Load all records from cache or government API.
    records = get_complete_market_records()

    # Apply selected filters locally.
    if state:

        records = [
            record
            for record in records
            if str(record.get("state", "")).strip().lower()
            == state.strip().lower()
        ]

    if district:

        records = [
            record
            for record in records
            if str(record.get("district", "")).strip().lower()
            == district.strip().lower()
        ]

    total = len(records)

    # Pagination for returned filter records.
    limit = max(1, min(int(limit), MAX_LIMIT))
    offset = max(0, int(offset))

    paginated_records = records[
        offset:offset + limit
    ]

    return {

        "states": extract_unique_values(
            records,
            "state"
        ),

        "districts": extract_unique_values(
            records,
            "district"
        ),

        "markets": extract_unique_values(
            records,
            "market"
        ),

        "commodities": extract_unique_values(
            records,
            "commodity"
        ),

        "total": total,

        "count": len(paginated_records),

        "offset": offset,

        "limit": limit
    }