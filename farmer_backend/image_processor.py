
import numpy as np
from PIL import Image
from io import BytesIO

def process_leaf_image(image_bytes):

    # Load uploaded image
    image = Image.open(
        BytesIO(image_bytes)
    ).convert("RGB")

    # Resize image
    image = image.resize((224, 224))

    # Convert image to NumPy array
    img = np.asarray(image, dtype=np.float32) / 255.0

    # Extract RGB channels
    red = img[:, :, 0]
    green = img[:, :, 1]
    blue = img[:, :, 2]

    # Extract basic leaf colour features
    mean_red = np.mean(red)
    mean_green = np.mean(green)
    mean_blue = np.mean(blue)

    # Detect approximate yellow/brown pixels
    yellow = np.mean(
        (red > 0.4) &
        (green > 0.3) &
        (blue < 0.4) &
        (red > blue)
    )

    brown = np.mean(
        (red > green) &
        (green > blue) &
        (red < 0.7)
    )

    # Four features for the 4-qubit circuit
    features = [
        mean_green - mean_red,
        mean_red - mean_blue,
        yellow,
        brown
    ]

    return np.array(features, dtype=np.float32)

if __name__ == "__main__":

    print("Image Processor Ready!")
    print("Input size: 224 x 224")
    print("Quantum features: 4")