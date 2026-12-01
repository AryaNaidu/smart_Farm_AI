import re


DISEASE_CLASSES = [
    "Apple___Apple_scab",
    "Apple___Black_rot",
    "Apple___Cedar_apple_rust",
    "Apple___healthy",
    "Blueberry___healthy",
    "Cherry_(including_sour)___Powdery_mildew",
    "Cherry_(including_sour)___healthy",
    "Corn_(maize)___Cercospora_leaf_spot Gray_leaf_spot",
    "Corn_(maize)___Common_rust_",
    "Corn_(maize)___Northern_Leaf_Blight",
    "Corn_(maize)___healthy",
    "Grape___Black_rot",
    "Grape___Esca_(Black_Measles)",
    "Grape___Leaf_blight_(Isariopsis_Leaf_Spot)",
    "Grape___healthy",
    "Orange___Haunglongbing_(Citrus_greening)",
    "Peach___Bacterial_spot",
    "Peach___healthy",
    "Pepper,_bell___Bacterial_spot",
    "Pepper,_bell___healthy",
    "Potato___Early_blight",
    "Potato___Late_blight",
    "Potato___healthy",
    "Raspberry___healthy",
    "Soybean___healthy",
    "Squash___Powdery_mildew",
    "Strawberry___Leaf_scorch",
    "Strawberry___healthy",
    "Tomato___Bacterial_spot",
    "Tomato___Early_blight",
    "Tomato___Late_blight",
    "Tomato___Leaf_Mold",
    "Tomato___Septoria_leaf_spot",
    "Tomato___Spider_mites Two-spotted_spider_mite",
    "Tomato___Target_Spot",
    "Tomato___Tomato_Yellow_Leaf_Curl_Virus",
    "Tomato___Tomato_mosaic_virus",
    "Tomato___healthy",
]


TREATMENT_DATABASE = {

    # ------------------------------------------------
    # 1. APPLE SCAB
    # ------------------------------------------------

    "Apple___Apple_scab": {

        "symptoms": [
            "Olive-green patches on young leaves",
            "Dark spots on both leaf surfaces",
            "Velvety brown or olive-green lesions",
            "Corky spots and cracks on fruits"
        ],

        "cause": "Venturia inaequalis (fungal pathogen)",

        "organic_management": [
            "Collect and destroy fallen infected leaves.",
            "Remove infected plant debris.",
            "Prune trees to improve air circulation.",
            "Maintain proper orchard sanitation."
        ],

        "chemical_management": [
            {
                "active_ingredient": "Captan",
                "formulation": "50% WP",
                "reference_dosage": "2.5 kg formulation",
                "reference_water": "750-1000 litres",
                "waiting_period_days": None
            },
            {
                "active_ingredient": "Dodine",
                "formulation": "65% WP",
                "reference_dosage": "0.075%",
                "reference_water": None,
                "waiting_period_days": 21
            },
            {
                "active_ingredient": "Difenoconazole",
                "formulation": "25% EC",
                "reference_dosage": "15 ml per 100 litres of water",
                "reference_water": None,
                "waiting_period_days": 14
            },
            {
                "active_ingredient": "Mancozeb",
                "formulation": "75% WP",
                "reference_dosage": "30 g per tree",
                "reference_water": "10 litres per tree",
                "waiting_period_days": None
            }
        ],

        "chemical_recommendation_status": (
            "Historical reference options from Government of India "
            "Apple IPM Package, September 2022. Verify current "
            "registration, crop label, local applicability and "
            "waiting period before use."
        ),

        "prevention": [
            "Use scab-resistant apple varieties where suitable.",
            "Remove fallen leaves during winter.",
            "Maintain good air circulation.",
            "Monitor leaves and fruits regularly."
        ],

        "source": (
            "Government of India, Directorate of Plant Protection, "
            "Quarantine & Storage, IPM Package of Practices for Apple, 2022."
        )
    },


    # ------------------------------------------------
    # 2. APPLE BLACK ROT
    # ------------------------------------------------

    "Apple___Black_rot": {

        "symptoms": [
            "Circular brown spots on leaves",
            "Dark sunken lesions on fruits",
            "Fruit rot and shrivelling",
            "Cankers may develop on branches"
        ],

        "cause": "Botryosphaeria obtusa (fungal pathogen)",

        "organic_management": [
            "Remove and destroy infected fruits.",
            "Prune infected branches.",
            "Remove dead wood and infected plant debris.",
            "Maintain good orchard sanitation."
        ],

        "chemical_management": [
            {
                "active_ingredient": "Zineb",
                "formulation": "75% WP",
                "reference_dosage": "1.5-2 kg formulation",
                "reference_water": "750-1000 litres",
                "waiting_period_days": None
            }
        ],

        "chemical_recommendation_status": (
            "Historical reference from Government of India Apple "
            "IPM Package, September 2022. Verify current registration, "
            "crop label and local applicability before use."
        ),

        "prevention": [
            "Regularly inspect branches and fruits.",
            "Remove infected plant material.",
            "Avoid leaving rotten fruits in the orchard.",
            "Maintain proper tree spacing and airflow."
        ],

        "source": (
            "Government of India, Directorate of Plant Protection, "
            "Quarantine & Storage, IPM Package of Practices for Apple, 2022."
        )
    }

}


# ------------------------------------------------
# FORMAT DISEASE AND CROP NAMES
# ------------------------------------------------

def format_name(value):

    value = value.replace("_", " ")
    value = value.replace(",", "")
    value = re.sub(r"\s+", " ", value)

    return value.strip()


# ------------------------------------------------
# GET DISEASE INFORMATION
# ------------------------------------------------

def get_disease_info(predicted_disease):

    if predicted_disease not in DISEASE_CLASSES:

        return {
            "success": False,
            "message": "Unknown disease class."
        }

    crop, disease = predicted_disease.split("___", 1)

    is_healthy = disease.lower() == "healthy"

    # Healthy plant response

    if is_healthy:

        return {
            "success": True,
            "crop": format_name(crop),
            "disease": "Healthy",
            "original_class": predicted_disease,
            "is_healthy": True,

            "treatment_status": (
                "No disease detected by the classifier."
            ),

            "symptoms": [],

            "organic_management": [],

            "chemical_management": [],

            "chemical_recommendation_status": (
                "No pesticide recommendation."
            ),

            "prevention": [
                "Continue regular crop monitoring.",
                "Maintain proper irrigation and nutrition."
            ]
        }

    # Find treatment information

    treatment = TREATMENT_DATABASE.get(predicted_disease)

    # Disease information not yet available

    if treatment is None:

        return {
            "success": True,
            "crop": format_name(crop),
            "disease": format_name(disease),
            "original_class": predicted_disease,
            "is_healthy": False,

            "treatment_status": (
                "Treatment information not yet verified."
            ),

            "symptoms": [],

            "organic_management": [],

            "chemical_management": [],

            "chemical_recommendation_status": (
                "No verified chemical recommendation available."
            ),

            "prevention": []
        }

    # Return complete disease information

    return {
        "success": True,
        "crop": format_name(crop),
        "disease": format_name(disease),
        "original_class": predicted_disease,
        "is_healthy": False,

        "treatment_status": (
            "Reference treatment information available."
        ),

        **treatment
    }