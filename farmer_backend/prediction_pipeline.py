
import json
import numpy as np
import tensorflow as tf

from pathlib import Path
from PIL import Image
from io import BytesIO

from image_processor import process_leaf_image
from quantum_model import quantum_features


# Project root directory
BASE_DIR = Path(__file__).resolve().parent.parent

MODEL_PATH = BASE_DIR / "models" / "plant_disease_model.keras"
CLASS_PATH = BASE_DIR / "models" / "class_names.json"


# Load trained model
model = tf.keras.models.load_model(MODEL_PATH)

# Load disease class names
with open(CLASS_PATH, "r") as file:
    class_names = json.load(file)


def predict_plant_disease(image_bytes):

    # Read uploaded leaf image
    image = Image.open(
        BytesIO(image_bytes)
    ).convert("RGB")

    # Resize to model input dimensions
    image = image.resize((224, 224))

    # Convert to NumPy array
    # Do not normalize: model has its own Rescaling layer
    image_array = np.asarray(
        image,
        dtype=np.float32
    )

    # Add batch dimension
    image_array = np.expand_dims(
        image_array,
        axis=0
    )

    # Run trained disease classification model
    predictions = model.predict(
        image_array,
        verbose=0
    )

    predicted_index = int(np.argmax(predictions[0]))

    confidence = float(
        predictions[0][predicted_index] * 100
    )

    disease_name = class_names[predicted_index]

    # Extract quantum features separately
    features = process_leaf_image(image_bytes)

    quantum_output = quantum_features(features)

    return {
        "predicted_disease": disease_name,
        "confidence": round(confidence, 2),
        "class_index": predicted_index,
        "quantum_features": [
            float(x) for x in quantum_output
        ],
        "status": "Disease prediction completed",
        "model_trained": True
    }
