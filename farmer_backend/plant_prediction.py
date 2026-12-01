import tensorflow as tf
import json
from pathlib import Path
import numpy as np
from PIL import Image

# Project paths
BASE_DIR = Path(__file__).resolve().parent.parent
MODEL_PATH = BASE_DIR / "models" / "plant_disease_model.keras"
CLASS_PATH = BASE_DIR / "models" / "class_names.json"

# Load trained model
print("Loading plant disease model...")

model = tf.keras.models.load_model(MODEL_PATH)

# Load disease classes
with open(CLASS_PATH, "r", encoding="utf-8") as file:
    class_names = json.load(file)

if isinstance(class_names, dict):
    if "class_names" in class_names:
        class_names = class_names["class_names"]
    else:
        class_names = [
            class_names[k]
            for k in sorted(class_names, key=lambda x: int(x))
        ]

print("Model loaded successfully!")
print("Number of classes:", len(class_names))


def predict_disease(image_path):

    image = Image.open(image_path).convert("RGB")
    image = image.resize((224, 224))

    image_array = np.array(image, dtype=np.float32)
    image_array = np.expand_dims(image_array, axis=0)

    predictions = model.predict(image_array, verbose=0)

    predicted_index = int(np.argmax(predictions[0]))

    disease = class_names[predicted_index]

    confidence = float(predictions[0][predicted_index]) * 100

    return {
        "status": "success",
        "predicted_disease": disease,
        "confidence": round(confidence, 2)
    }


if __name__ == "__main__":
    print("Plant disease prediction module ready!")
import tensorflow as tf    
import json
from pathlib import Path
import numpy as np
from PIL import Image

# Project paths
BASE_DIR = Path(__file__).resolve().parent.parent
MODEL_PATH = BASE_DIR / "models" / "plant_disease_model.keras"
CLASS_PATH = BASE_DIR / "models" / "class_names.json"

# Load trained model
print("Loading plant disease model...")

model = tf.keras.models.load_model(MODEL_PATH)

# Load disease classes
with open(CLASS_PATH, "r", encoding="utf-8") as file:
    class_names = json.load(file)

if isinstance(class_names, dict):
    if "class_names" in class_names:
        class_names = class_names["class_names"]
    else:
        class_names = [
            class_names[k]
            for k in sorted(class_names, key=lambda x: int(x))
        ]

print("Model loaded successfully!")
print("Number of classes:", len(class_names))


def predict_disease(image_path):

    image = Image.open(image_path).convert("RGB")
    image = image.resize((224, 224))

    image_array = np.array(image, dtype=np.float32)
    image_array = np.expand_dims(image_array, axis=0)

    predictions = model.predict(image_array, verbose=0)

    predicted_index = int(np.argmax(predictions[0]))

    disease = class_names[predicted_index]

    confidence = float(predictions[0][predicted_index]) * 100

    return {
        "status": "success",
        "predicted_disease": disease,
        "confidence": round(confidence, 2)
    }


if __name__ == "__main__":
    print("Plant disease prediction module ready!")