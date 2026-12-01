from fastapi import FastAPI, UploadFile, File, HTTPException, Query
from fastapi.middleware.cors import CORSMiddleware

from PIL import Image, UnidentifiedImageError
from io import BytesIO

from prediction_pipeline import predict_plant_disease
from disease_database import get_disease_info
from market_service import (
    fetch_market_data,
    get_market_filter_options
)


# Initialize FastAPI
app = FastAPI(
    title="Smart Farm AI API",
    description="AI Plant Disease Detection and India Market Prices",
    version="2.0"
)


# CORS configuration
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=False,
    allow_methods=["*"],
    allow_headers=["*"]
)


# Home endpoint
@app.get("/")
def home():
    return {
        "message": "Smart Farm AI Backend Running",
        "technology": "Hybrid Quantum Machine Learning",
        "version": "2.0"
    }


# Backend health check
@app.get("/health")
def health():
    return {
        "status": "connected"
    }


# -----------------------------------------
# PLANT DISEASE PREDICTION
# -----------------------------------------

@app.post("/predict")
async def predict(file: UploadFile = File(...)):

    try:
        print("Received filename:", file.filename)
        print("Received content type:", file.content_type)

        image_bytes = await file.read()

        if not image_bytes:
            raise HTTPException(
                status_code=400,
                detail="Uploaded image is empty."
            )

        try:
            image = Image.open(BytesIO(image_bytes))

            image_format = image.format

            if image_format not in ["JPEG", "PNG", "WEBP"]:
                raise HTTPException(
                    status_code=400,
                    detail=f"Unsupported image format: {image_format}"
                )

            image.verify()

        except HTTPException:
            raise

        except (
            UnidentifiedImageError,
            OSError,
            ValueError
        ):
            raise HTTPException(
                status_code=400,
                detail=(
                    "Invalid image data. "
                    "Please upload a valid JPG, PNG or WEBP image."
                )
            )

        print("Image validated:", image_format)
        print("Image size:", len(image_bytes), "bytes")

        # Run trained disease prediction pipeline
        result = predict_plant_disease(image_bytes)

        print("Disease prediction completed successfully")

        # Identify predicted disease
        predicted_disease = result.get(
            "predicted_disease",
            ""
        )

        disease_info = get_disease_info(
            predicted_disease
        )

        result["disease_info"] = disease_info

        print("Disease database lookup completed")

        return {
            "success": True,
            "prediction": result
        }

    except HTTPException:
        raise

    except Exception as e:

        print("PREDICTION ERROR:", str(e))

        raise HTTPException(
            status_code=500,
            detail=str(e)
        )


# -----------------------------------------
# INDIA-WIDE AGRICULTURAL MARKET PRICES
# -----------------------------------------

@app.get("/market/prices")
def market_prices(
    state: str | None = Query(default=None),
    district: str | None = Query(default=None),
    market: str | None = Query(default=None),
    commodity: str | None = Query(default=None),
    limit: int = Query(default=100, ge=1, le=100),
    offset: int = Query(default=0, ge=0)
):

    try:
        print("Fetching agricultural market prices...")
        
        data = fetch_market_data(
            state=state,
            district=district,
            market=market,
            commodity=commodity,
            limit=limit,
            offset=offset
        )

        records = data.get("records", [])

        # Find latest available reporting date
        dates = [
            record.get("arrival_date")
            for record in records
            if record.get("arrival_date")
        ]

        latest_date = max(dates) if dates else None

        return {
            "success": True,
            "source": "Government of India - AGMARKNET / data.gov.in",
            "description": (
                "Daily reported agricultural commodity prices "
                "from available Indian markets."
            ),
            "total_records": data.get("total", 0),
            "records_returned": len(records),
            "limit": data.get("limit", limit),
            "offset": data.get("offset", offset),
            "latest_arrival_date_in_page": latest_date,
            "filters": {
                "state": state,
                "district": district,
                "market": market,
                "commodity": commodity
            },
            "records": records
        }

    except Exception as e:

        print("MARKET PRICE ERROR:", str(e))

        raise HTTPException(
            status_code=502,
            detail=f"Unable to fetch government market prices: {str(e)}"
        )# -----------------------------------------
# MARKET FILTER OPTIONS
# -----------------------------------------

@app.get("/market/filters")
def market_filters(
    state: str | None = Query(default=None),
    district: str | None = Query(default=None),
    limit: int = Query(default=100, ge=1, le=100),
    offset: int = Query(default=0, ge=0)
):

    try:
        data = get_market_filter_options(
            state=state,
            district=district,
            limit=limit,
            offset=offset
        )

        return {
            "success": True,
            "filters": data
        }

    except Exception as e:

        print("MARKET FILTER ERROR:", str(e))

        raise HTTPException(
            status_code=502,
            detail=f"Unable to fetch market filters: {str(e)}"
        )