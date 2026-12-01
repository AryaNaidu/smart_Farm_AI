
import tensorflow as tf
import json
import os

# Dataset location
DATASET_PATH = (
    r"C:\Users\aryag\OneDrive\Documents"
    r"\Quantum_backend\archive\plantvillage dataset\color"
)
MODEL_DIR = "model"
os.makedirs(MODEL_DIR, exist_ok=True)
IMAGE_SIZE = (224, 224)
BATCH_SIZE = 32
SEED = 42

print("Loading PlantVillage dataset...")

train_data = tf.keras.utils.image_dataset_from_directory(
    DATASET_PATH,
    validation_split=0.20,
    subset="training",
    seed=SEED,
    image_size=IMAGE_SIZE,
    batch_size=BATCH_SIZE
)

validation_data = tf.keras.utils.image_dataset_from_directory(
    DATASET_PATH,
    validation_split=0.20,
    subset="validation",
    seed=SEED,
    image_size=IMAGE_SIZE,
    batch_size=BATCH_SIZE
)

class_names = train_data.class_names
num_classes = len(class_names)

print("Number of classes:", num_classes)
print("Classes:", class_names)

# Save class labels
with open(
    os.path.join(MODEL_DIR, "class_names.json"),
    "w"
) as file:
    json.dump(class_names, file)

# Optimize dataset loading
AUTOTUNE = tf.data.AUTOTUNE

train_data = train_data.prefetch(AUTOTUNE)
validation_data = validation_data.prefetch(AUTOTUNE)

# Transfer learning model
base_model = tf.keras.applications.MobileNetV2(
    input_shape=(224, 224, 3),
    include_top=False,
    weights="imagenet"
)

base_model.trainable = False

inputs = tf.keras.Input(shape=(224, 224, 3))

x = tf.keras.layers.Rescaling(1./127.5, offset=-1)(inputs)
x = base_model(x, training=False)
x = tf.keras.layers.GlobalAveragePooling2D()(x)
x = tf.keras.layers.Dropout(0.3)(x)

outputs = tf.keras.layers.Dense(
    num_classes,
    activation="softmax"
)(x)

model = tf.keras.Model(inputs, outputs)

model.compile(
    optimizer=tf.keras.optimizers.Adam(learning_rate=0.001),
    loss="sparse_categorical_crossentropy",
    metrics=["accuracy"]
)

print("Starting training...")

model.fit(
    train_data,
    validation_data=validation_data,
    epochs=5
)

model.save(
    os.path.join(MODEL_DIR, "plant_disease_model.keras")
)

print("TRAINING COMPLETED!")
print("Model saved inside models folder.")
