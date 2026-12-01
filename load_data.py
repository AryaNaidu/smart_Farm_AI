import torch
from torchvision import datasets, transforms
from torch.utils.data import DataLoader
import os

# 1. Set the path to your extracted folder
# Change this if your extracted folder has a different name!
data_dir = "./PlantVillage" 

if not os.path.exists(data_dir):
    print(f"Error: Could not find the folder '{data_dir}'. Make sure the name matches exactly.")
    exit()

# 2. Define how to process the images (shrink and convert to numbers)
transform = transforms.Compose([
    transforms.Resize((64, 64)), # Shrink image to 64x64 pixels
    transforms.ToTensor(),       # Convert image to a PyTorch tensor (numbers)
    transforms.Normalize(mean=[0.485, 0.456, 0.406], std=[0.229, 0.224, 0.225]) # Standard color normalization
])

# 3. Load the dataset from the folders
print("Loading images from folders... this might take a moment.")
dataset = datasets.ImageFolder(root=data_dir, transform=transform)

# 4. Prepare the Data Loader for training (loads in batches of 32)
dataloader = DataLoader(dataset, batch_size=32, shuffle=True)

# 5. Print out the results to verify it worked
print(f"Success! Loaded {len(dataset)} total images.")
print(f"Found {len(dataset.classes)} different crop/disease categories.")

# Print the first 5 categories it found as a test
print("\nSample categories found:")
for i in range(min(5, len(dataset.classes))):
    print(f"- {dataset.classes[i]}")