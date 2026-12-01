# Smart Farm AI 🌱

An AI-powered Smart Agriculture and Farmer Information System built using Flutter and FastAPI.

## Features

- AI-based plant disease detection using leaf images.
- Disease symptoms and treatment recommendations.
- Quantum-inspired feature extraction.
- Live agricultural market prices using government data.
- Weather information.
- Government schemes information.
- Agricultural marketplace with seed and pesticide retailer links.
- Farmer-friendly dashboard.

## Technologies Used

- Flutter and Dart
- Python and FastAPI
- TensorFlow / Keras
- Firebase
- AGMARKNET / data.gov.in API

## Project Structure

```text
smart_farm_ai/
├── android/
├── lib/
├── farmer_backend/
├── models/
├── assets/
├── pubspec.yaml
└── README.md
```

## Backend Setup

Activate the Python virtual environment:

```powershell
.\venv\Scripts\Activate.ps1
```

Start the backend:

```powershell
python -m uvicorn main:app --reload --host 127.0.0.1 --port 8000 --app-dir farmer_backend
```

Backend documentation:

http://127.0.0.1:8000/docs

## Flutter Setup

Install dependencies:

```powershell
flutter pub get
```

Run the application:

```powershell
flutter run
```

## Developer

Arya Naidu

## Project

Smart Farm AI – Intelligent Agriculture Platform