
from PIL import Image
from io import BytesIO

from prediction_pipeline import predict_plant_disease

# Create a sample leaf-like green image
image = Image.new("RGB", (224, 224), (50, 150, 60))

buffer = BytesIO()
image.save(buffer, format="JPEG")

result = predict_plant_disease(buffer.getvalue())

print(result)
