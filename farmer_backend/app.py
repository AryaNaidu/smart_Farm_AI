
import os
import json
import numpy as np
import tensorflow as tf

from pathlib import Path
from PIL import Image
from io import BytesIO

from fastapi import FastAPI, UploadFile, File, HTTPException
from fastapi.middleware.cors import CORSMiddleware

# --------------------------------------------------
# PATH CONFIGURATION
# --------------------------------------------------

BASE_DIR = Path(__file__).resolve().parent.parent

MODEL_PATH = BASE_DIR / "models" / "plant_disease_model.keras"
CLASS_NAMES_PATH = BASE_DIR / "models" / "class_names.json"

IMAGE_SIZE = (224, 224)

# --------------------------------------------------
# FASTAPI APPLICATION
# --------------------------------------------------

app = FastAPI(
    title="Smart Farm AI API",
    description="Plant Disease Detection API",
    version="1.0.0"
)

# --------------------------------------------------
# CORS CONFIGURATION
# --------------------------------------------------

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=False,
    allow_methods=["*"],
    allow_headers=["*"],
)

# --------------------------------------------------
# GLOBAL MODEL VARIABLES
# --------------------------------------------------

model = None
class_names = []

# --------------------------------------------------
# LOAD MODEL
# --------------------------------------------------

@app.on_event("startup")
def load_model():

    global model, class_names

    print("Loading plant disease model...")

    if not MODEL_PATH.exists():
        raise FileNotFoundError(
            f"Model file not found: {MODEL_PATH}"
        )

    if not CLASS_NAMES_PATH.exists():
        raise FileNotFoundError(
            f"Class names file not found: {CLASS_NAMES_PATH}"
        )

    model = tf.keras.models.load_model(MODEL_PATH)

    with open(CLASS_NAMES_PATH, "r", encoding="utf-8") as file:
        loaded_names = json.load(file)

    if isinstance(loaded_names, dict):
        class_names = [
            loaded_names[str(i)] for i in range(len(loaded_names))
        ]
    elif isinstance(loaded_names, list):
        class_names = loaded_names
    else:
        raise ValueError("Invalid class_names.json format")

    print("Model loaded successfully!")
    print("Number of classes:", len(class_names))

# --------------------------------------------------
# HOME ROUTE
# --------------------------------------------------

@app.get("/")
def home():

    return {
        "status": "success",
        "message": "Smart Farm AI backend is running"
    }

# --------------------------------------------------
# HEALTH CHECK
# --------------------------------------------------

@app.get("/health")
def health():

    return {
        "status": "success",
        "model_loaded": model is not None,
        "number_of_classes": len(class_names)
    }

# --------------------------------------------------
# IMAGE PREPROCESSING
# --------------------------------------------------

def preprocess_image(image_bytes):

    try:
        image = Image.open(BytesIO(image_bytes)).convert("RGB")

        image = image.resize(IMAGE_SIZE)

        image_array = np.array(image, dtype=np.float32)

        image_array = image_array / 255.0

        image_array = np.expand_dims(image_array, axis=0)

        return image_array

    except Exception as error:
        raise HTTPException(
            status_code=400,
            detail=f"Invalid image: {str(error)}"
        )

# --------------------------------------------------
# PLANT DISEASE PREDICTION
# --------------------------------------------------

@app.post("/predict")
async def predict(file: UploadFile = File(...)):

    if model is None:
        raise HTTPException(
            status_code=503,
            detail="Plant disease model is not loaded"
        )

    if not file.content_type or not file.content_type.startswith("image/"):
        raise HTTPException(
            status_code=400,
            detail="Please upload a valid image file"
        )

    image_bytes = await file.read()

    if not image_bytes:
        raise HTTPException(
            status_code=400,
            detail="Uploaded image is empty"
        )

    try:

        processed_image = preprocess_image(image_bytes)

        predictions = model.predict(
            processed_image,
            verbose=0
        )

        predicted_index = int(np.argmax(predictions[0]))

        confidence = float(
            predictions[0][predicted_index] * 100
        )

        if predicted_index >= len(class_names):
            raise HTTPException(
                status_code=500,
                detail="Prediction class index is invalid"
            )

        predicted_disease = class_names[predicted_index]

        return {
            "status": "success",
            "predicted_disease": predicted_disease,
            "confidence": round(confidence, 2)
        }

    except HTTPException:
        raise

    except Exception as error:

        print("Prediction error:", str(error))

        raise HTTPException(
            status_code=500,
            detail=f"Prediction failed: {str(error)}"
        )

# --------------------------------------------------
# RUN INFORMATION
# --------------------------------------------------

if __name__ == "__main__":

    import uvicorn

    uvicorn.run(
        "farmer_backend.app:app",
        host="127.0.0.1",
        port=8000,
        reload=True
    )