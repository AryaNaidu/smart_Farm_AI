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


# ---------------------------------------------------------
# OFFICIAL PRODUCT LABEL REFERENCES
# ---------------------------------------------------------

MANDIPROPAMID_SOURCE = (
    "PPQS official product label: Mandipropamid 23.4% SC"
)

CAPTAN_SOURCE = (
    "PPQS official product label: Captan 75% WP, Rallis India"
)

KRESOXIM_SOURCE = (
    "PPQS official product label: "
    "Kresoxim-methyl 44.3% w/w (500 g/L) SC, Rallis India"
)

CAPTAN_SOURCE_URL = (
    "https://ppqs.gov.in/sites/default/files/"
    "captan_75_wp93frallis_india_limited_1.pdf"
)

KRESOXIM_SOURCE_URL = (
    "https://ppqs.gov.in/sites/default/files/"
    "kresoxim-methyl_44.3_500_sc93frallis_india_limited_1.pdf"
)


# ---------------------------------------------------------
# VERIFIED CHEMICAL RECOMMENDATION HELPERS
# ---------------------------------------------------------

def captan_option(crop):
    return {
        "active_ingredient": "Captan",
        "formulation": "75% WP",
        "reference_dosage": "1667 g formulation per hectare",
        "reference_water": "1000 litres per hectare",
        "application_method": "Foliar spray.",
        "application_interval": (
            "1–2 foliar sprays depending on disease pressure; "
            "follow the approved leaflet."
        ),
        "maximum_sprays": 2,
        "pre_harvest_interval": "8 days",
        "re_entry_period": "24 hours",
        "source": CAPTAN_SOURCE,
        "source_url": CAPTAN_SOURCE_URL
    }


def kresoxim_potato_option():
    return {
        "active_ingredient": "Kresoxim-methyl",
        "formulation": "44.3% w/w (500 g/L) SC",
        "reference_dosage": "500 ml formulation per hectare",
        "reference_water": "500 litres per hectare",
        "application_method": "Foliar spray.",
        "application_interval": (
            "2–3 foliar sprays depending on disease pressure; "
            "follow the approved leaflet."
        ),
        "maximum_sprays": 3,
        "pre_harvest_interval": "23 days",
        "re_entry_period": "24 hours",
        "source": KRESOXIM_SOURCE,
        "source_url": KRESOXIM_SOURCE_URL
    }


def kresoxim_maize_option():
    return {
        "active_ingredient": "Kresoxim-methyl",
        "formulation": "44.3% w/w (500 g/L) SC",
        "reference_dosage": "500 ml formulation per hectare",
        "reference_water": "500 litres per hectare",
        "application_method": "Foliar spray.",
        "application_interval": (
            "2–3 foliar sprays depending on disease pressure; "
            "follow the approved leaflet."
        ),
        "maximum_sprays": 3,
        "pre_harvest_interval": "25 days",
        "re_entry_period": "24 hours",
        "source": KRESOXIM_SOURCE,
        "source_url": KRESOXIM_SOURCE_URL
    }


def mandipropamid_potato_option():
    return {
        "active_ingredient": "Mandipropamid",
        "formulation": "23.4% SC",
        "reference_dosage": (
            "0.08% formulation concentration. "
            "Confirm the current approved leaflet."
        ),
        "reference_water": "500–750 litres per hectare",
        "application_method": "Foliar spray.",
        "application_interval": "10–15 days, subject to label directions.",
        "maximum_sprays": 2,
        "pre_harvest_interval": "40 days",
        "re_entry_period": "24 hours",
        "source": MANDIPROPAMID_SOURCE
    }


def mandipropamid_tomato_option():
    return {
        "active_ingredient": "Mandipropamid",
        "formulation": "23.4% SC",
        "reference_dosage": (
            "0.08% formulation concentration. "
            "Confirm the current approved leaflet."
        ),
        "reference_water": "500 litres per hectare",
        "application_method": "Foliar spray.",
        "application_interval": "10–15 days, subject to label directions.",
        "maximum_sprays": 2,
        "pre_harvest_interval": "5 days",
        "re_entry_period": "24 hours",
        "source": MANDIPROPAMID_SOURCE
    }


# ---------------------------------------------------------
# DISEASE TREATMENT DATABASE
# ---------------------------------------------------------

TREATMENT_DATABASE = {

    "Apple___Apple_scab": {
        "symptoms": [
            "Olive-green patches on young leaves",
            "Dark spots on leaves",
            "Corky spots on fruits"
        ],
        "cause": "Venturia inaequalis (fungus)",
        "organic_management": [
            "Remove fallen infected leaves.",
            "Prune trees to improve airflow.",
            "Maintain orchard sanitation."
        ],
        "chemical_management": [
            {
                "active_ingredient": "Captan",
                "formulation": "75% WP",
                "reference_dosage": "1667 g formulation",
                "reference_water": "15–20 litres",
                "application_method": "Foliar spray.",
                "application_interval": (
                    "1–2 sprays depending on disease pressure; "
                    "follow the approved leaflet."
                ),
                "maximum_sprays": 2,
                "pre_harvest_interval": "8 days",
                "re_entry_period": "24 hours",
                "source": CAPTAN_SOURCE,
                "source_url": CAPTAN_SOURCE_URL
            }
        ],
        "chemical_recommendation_status":
            "Captan label lists apple scab. "
            "Check variety-specific restrictions before use.",
        "prevention": [
            "Use resistant varieties where available.",
            "Remove infected debris.",
            "Monitor leaves and fruits."
        ]
    },

    "Apple___Black_rot": {
        "symptoms": [
            "Circular brown leaf spots",
            "Dark sunken fruit lesions",
            "Fruit rotting and shrivelling"
        ],
        "cause": "Botryosphaeria obtusa (fungus)",
        "organic_management": [
            "Remove infected fruits.",
            "Prune infected branches.",
            "Remove dead wood."
        ],
        "chemical_management": [],
        "chemical_recommendation_status":
            "Consult current locally registered pesticide guidance.",
        "prevention": [
            "Maintain orchard sanitation.",
            "Remove infected plant material.",
            "Inspect trees regularly."
        ]
    },

    "Apple___Cedar_apple_rust": {
        "symptoms": [
            "Orange-yellow leaf spots",
            "Orange fruit lesions"
        ],
        "cause": "Gymnosporangium species (fungus)",
        "organic_management": [
            "Remove severely affected plant material.",
            "Monitor nearby alternate host plants.",
            "Maintain orchard sanitation."
        ],
        "chemical_management": [],
        "chemical_recommendation_status":
            "Consult local agricultural experts for registered options.",
        "prevention": [
            "Use resistant varieties where available.",
            "Inspect trees regularly."
        ]
    },

    "Cherry_(including_sour)___Powdery_mildew": {
        "symptoms": [
            "White powdery leaf growth",
            "Leaf curling",
            "Distorted shoots"
        ],
        "cause": "Podosphaera clandestina (fungus)",
        "organic_management": [
            "Remove severely affected shoots.",
            "Improve air circulation.",
            "Avoid excessive nitrogen fertilization."
        ],
        "chemical_management": [],
        "chemical_recommendation_status":
            "Verify crop-specific registered products before use.",
        "prevention": [
            "Maintain proper spacing.",
            "Monitor new growth."
        ]
    },

    "Corn_(maize)___Cercospora_leaf_spot Gray_leaf_spot": {
        "symptoms": [
            "Long rectangular gray leaf lesions",
            "Leaf drying"
        ],
        "cause": "Cercospora species (fungus)",
        "organic_management": [
            "Rotate maize with non-host crops.",
            "Manage infected crop residues.",
            "Use resistant hybrids."
        ],
        "chemical_management": [],
        "chemical_recommendation_status":
            "No verified chemical recommendation added for this disease.",
        "prevention": [
            "Avoid continuous maize cultivation.",
            "Monitor crops during humid weather."
        ]
    },

    "Corn_(maize)___Common_rust_": {
        "symptoms": [
            "Reddish-brown raised pustules",
            "Orange-brown powder on leaves"
        ],
        "cause": "Puccinia sorghi (fungus)",
        "organic_management": [
            "Use resistant hybrids.",
            "Remove volunteer maize plants.",
            "Monitor crops regularly."
        ],
        "chemical_management": [
            kresoxim_maize_option()
        ],
        "chemical_recommendation_status":
            "PPQS label lists Kresoxim-methyl for maize rust.",
        "prevention": [
            "Use resistant varieties.",
            "Maintain balanced nutrition."
        ]
    },

    "Corn_(maize)___Northern_Leaf_Blight": {
        "symptoms": [
            "Long cigar-shaped gray-green lesions",
            "Leaf blight"
        ],
        "cause": "Exserohilum turcicum (fungus)",
        "organic_management": [
            "Rotate crops.",
            "Manage infected residues.",
            "Use resistant hybrids."
        ],
        "chemical_management": [
            kresoxim_maize_option()
        ],
        "chemical_recommendation_status":
            "PPQS label lists Kresoxim-methyl for maize Turcicum leaf blight.",
        "prevention": [
            "Avoid continuous maize cropping.",
            "Inspect leaves regularly."
        ]
    },

    "Grape___Black_rot": {
        "symptoms": [
            "Brown circular leaf spots",
            "Black fruit rot",
            "Shrivelled berries"
        ],
        "cause": "Guignardia bidwellii (fungus)",
        "organic_management": [
            "Remove infected berries.",
            "Prune affected plant parts.",
            "Remove infected debris."
        ],
        "chemical_management": [],
        "chemical_recommendation_status":
            "Verify grape-specific registered products.",
        "prevention": [
            "Improve canopy airflow.",
            "Maintain vineyard sanitation."
        ]
    },

    "Grape___Esca_(Black_Measles)": {
        "symptoms": [
            "Tiger-stripe leaf patterns",
            "Dark fruit spots",
            "Vine decline"
        ],
        "cause": "Complex of wood-infecting fungi",
        "organic_management": [
            "Remove severely affected wood where appropriate.",
            "Avoid unnecessary pruning wounds.",
            "Disinfect pruning tools."
        ],
        "chemical_management": [],
        "chemical_recommendation_status":
            "Seek specialist diagnosis; no curative treatment is claimed.",
        "prevention": [
            "Use healthy planting material.",
            "Protect pruning wounds."
        ]
    },

    "Grape___Leaf_blight_(Isariopsis_Leaf_Spot)": {
        "symptoms": [
            "Brown leaf spots",
            "Spots merging together",
            "Premature leaf drying"
        ],
        "cause": "Pseudocercospora vitis (fungus)",
        "organic_management": [
            "Remove infected fallen leaves.",
            "Improve air circulation.",
            "Maintain vineyard sanitation."
        ],
        "chemical_management": [],
        "chemical_recommendation_status":
            "Verify grape-specific pesticide labels.",
        "prevention": [
            "Avoid dense canopies.",
            "Monitor leaves regularly."
        ]
    },

    "Orange___Haunglongbing_(Citrus_greening)": {
        "symptoms": [
            "Blotchy yellow leaf mottling",
            "Misshapen fruit",
            "Uneven fruit colouring",
            "Twig dieback"
        ],
        "cause": "Candidatus Liberibacter asiaticus (bacterium)",
        "organic_management": [
            "Use healthy nursery plants.",
            "Remove severely affected trees according to local guidance.",
            "Monitor psyllid vectors."
        ],
        "chemical_management": [],
        "chemical_recommendation_status":
            "No pesticide cures infected trees. Follow local vector-management guidance.",
        "prevention": [
            "Use certified planting material.",
            "Monitor citrus psyllids."
        ]
    },

    "Peach___Bacterial_spot": {
        "symptoms": [
            "Dark water-soaked leaf spots",
            "Yellow leaf margins",
            "Fruit lesions"
        ],
        "cause": "Xanthomonas arboricola pv. pruni (bacterium)",
        "organic_management": [
            "Remove affected plant material.",
            "Use healthy nursery stock.",
            "Avoid handling wet foliage."
        ],
        "chemical_management": [],
        "chemical_recommendation_status":
            "Verify current peach-specific registered products.",
        "prevention": [
            "Maintain orchard sanitation.",
            "Avoid unnecessary leaf wetness."
        ]
    },

    "Pepper,_bell___Bacterial_spot": {
        "symptoms": [
            "Water-soaked leaf spots",
            "Dark lesions",
            "Raised fruit spots"
        ],
        "cause": "Xanthomonas species (bacterium)",
        "organic_management": [
            "Remove infected debris.",
            "Use healthy seedlings.",
            "Clean tools regularly."
        ],
        "chemical_management": [],
        "chemical_recommendation_status":
            "Verify products registered for bell pepper and bacterial spot.",
        "prevention": [
            "Rotate crops.",
            "Avoid overhead irrigation.",
            "Use disease-free seeds."
        ]
    },

    "Potato___Early_blight": {
        "symptoms": [
            "Brown circular leaf spots",
            "Concentric target-like rings",
            "Yellowing of older leaves"
        ],
        "cause": "Alternaria solani (fungus)",
        "organic_management": [
            "Remove infected plant debris.",
            "Rotate crops.",
            "Maintain balanced nutrition."
        ],
        "chemical_management": [
            kresoxim_potato_option(),
            captan_option("Potato")
        ],
        "chemical_recommendation_status":
            "PPQS labels list Kresoxim-methyl and Captan for potato early blight.",
        "prevention": [
            "Use healthy seed tubers.",
            "Maintain proper plant spacing."
        ]
    },

    "Potato___Late_blight": {
        "symptoms": [
            "Water-soaked dark leaf lesions",
            "Rapid leaf and stem blight",
            "White growth under leaves in humid conditions",
            "Brown tuber rot"
        ],
        "cause": "Phytophthora infestans (oomycete pathogen)",
        "organic_management": [
            "Remove infected plant material promptly.",
            "Destroy volunteer potato plants.",
            "Use healthy seed tubers."
        ],
        "chemical_management": [
            mandipropamid_potato_option(),
            kresoxim_potato_option(),
            captan_option("Potato")
        ],
        "chemical_recommendation_status":
            "Product label references are available. "
            "Confirm current registration and follow each product leaflet.",
        "prevention": [
            "Use certified healthy seed tubers.",
            "Monitor crops during cool, wet weather.",
            "Avoid excessive leaf moisture."
        ]
    },

    "Squash___Powdery_mildew": {
        "symptoms": [
            "White powdery patches on leaves",
            "Yellowing and drying of foliage",
            "Reduced plant growth"
        ],
        "cause": "Powdery mildew fungi, including Podosphaera xanthii",
        "organic_management": [
            "Remove severely infected leaves where practical.",
            "Maintain adequate plant spacing.",
            "Avoid excessive nitrogen fertilization."
        ],
        "chemical_management": [],
        "chemical_recommendation_status":
            "Verify products registered for the specific cucurbit crop.",
        "prevention": [
            "Use resistant varieties where available.",
            "Improve airflow.",
            "Inspect leaves regularly."
        ]
    },

    "Strawberry___Leaf_scorch": {
        "symptoms": [
            "Small reddish or purple leaf spots",
            "Brown scorched leaf centres",
            "Premature leaf drying"
        ],
        "cause": "Diplocarpon earlianum (fungus)",
        "organic_management": [
            "Remove infected leaves and debris.",
            "Use healthy planting material.",
            "Maintain proper plant spacing."
        ],
        "chemical_management": [],
        "chemical_recommendation_status":
            "Verify strawberry-specific registered products before use.",
        "prevention": [
            "Avoid excessive leaf wetness.",
            "Use disease-free runners.",
            "Monitor plants regularly."
        ]
    },

    "Tomato___Bacterial_spot": {
        "symptoms": [
            "Small dark water-soaked leaf spots",
            "Yellow halos around spots",
            "Raised scabby fruit lesions"
        ],
        "cause": "Xanthomonas species (bacterium)",
        "organic_management": [
            "Remove infected crop debris.",
            "Use healthy seedlings.",
            "Clean tools regularly."
        ],
        "chemical_management": [],
        "chemical_recommendation_status":
            "Verify current tomato-specific registered products.",
        "prevention": [
            "Use disease-free seeds.",
            "Rotate crops.",
            "Avoid overhead irrigation."
        ]
    },

    "Tomato___Early_blight": {
        "symptoms": [
            "Brown circular leaf lesions",
            "Concentric target-like rings",
            "Yellowing of older leaves"
        ],
        "cause": "Alternaria solani (fungus)",
        "organic_management": [
            "Remove infected lower leaves.",
            "Remove crop debris after harvest.",
            "Rotate with non-solanaceous crops."
        ],
        "chemical_management": [
            captan_option("Tomato")
        ],
        "chemical_recommendation_status":
            "PPQS Captan label lists tomato early blight.",
        "prevention": [
            "Use healthy seedlings.",
            "Maintain good airflow.",
            "Avoid prolonged leaf wetness."
        ]
    },

    "Tomato___Late_blight": {
        "symptoms": [
            "Water-soaked leaf lesions",
            "Rapidly expanding brown blight",
            "White growth under leaves in humid conditions",
            "Dark fruit lesions"
        ],
        "cause": "Phytophthora infestans (oomycete pathogen)",
        "organic_management": [
            "Remove infected plant material promptly.",
            "Avoid moving infected material through the field.",
            "Monitor nearby potato crops."
        ],
        "chemical_management": [
            mandipropamid_tomato_option(),
            captan_option("Tomato")
        ],
        "chemical_recommendation_status":
            "PPQS Captan label lists tomato late blight. "
            "Confirm the current Mandipropamid product leaflet.",
        "prevention": [
            "Use healthy seedlings.",
            "Improve airflow.",
            "Avoid overhead irrigation where possible."
        ]
    },

    "Tomato___Leaf_Mold": {
        "symptoms": [
            "Pale yellow patches on upper leaf surfaces",
            "Olive-green or gray fungal growth underneath",
            "Leaf curling and drying"
        ],
        "cause": "Passalora fulva (fungus)",
        "organic_management": [
            "Remove infected leaves.",
            "Improve greenhouse ventilation.",
            "Reduce excessive humidity."
        ],
        "chemical_management": [],
        "chemical_recommendation_status":
            "Verify tomato-specific registered products before use.",
        "prevention": [
            "Use resistant varieties where available.",
            "Avoid overcrowding.",
            "Manage humidity."
        ]
    },

    "Tomato___Septoria_leaf_spot": {
        "symptoms": [
            "Small circular leaf spots",
            "Gray centres with dark margins",
            "Tiny black structures within lesions",
            "Yellowing and leaf drop"
        ],
        "cause": "Septoria lycopersici (fungus)",
        "organic_management": [
            "Remove infected lower leaves.",
            "Remove crop debris.",
            "Rotate with non-host crops."
        ],
        "chemical_management": [],
        "chemical_recommendation_status":
            "Verify current tomato-specific registered products.",
        "prevention": [
            "Use healthy seedlings.",
            "Avoid overhead irrigation.",
            "Maintain proper spacing."
        ]
    },

    "Tomato___Spider_mites Two-spotted_spider_mite": {
        "symptoms": [
            "Fine pale stippling on leaves",
            "Yellow or bronze leaves",
            "Fine webbing during severe infestation"
        ],
        "cause": "Tetranychus urticae (two-spotted spider mite)",
        "organic_management": [
            "Remove heavily infested leaves where practical.",
            "Conserve predatory mites and other natural enemies.",
            "Avoid unnecessary broad-spectrum pesticides."
        ],
        "chemical_management": [],
        "chemical_recommendation_status":
            "Use only a miticide registered for tomato and the target mite.",
        "prevention": [
            "Inspect leaf undersides regularly.",
            "Monitor mite populations.",
            "Conserve beneficial insects."
        ]
    },

    "Tomato___Target_Spot": {
        "symptoms": [
            "Brown circular leaf lesions",
            "Concentric rings in larger lesions",
            "Leaf yellowing and premature drop"
        ],
        "cause": "Corynespora cassiicola (fungus)",
        "organic_management": [
            "Remove infected crop debris.",
            "Improve canopy airflow.",
            "Rotate crops where suitable."
        ],
        "chemical_management": [],
        "chemical_recommendation_status":
            "Verify current tomato-specific registered products.",
        "prevention": [
            "Use healthy seedlings.",
            "Avoid prolonged leaf wetness.",
            "Monitor plants regularly."
        ]
    },

    "Tomato___Tomato_Yellow_Leaf_Curl_Virus": {
        "symptoms": [
            "Upward leaf curling",
            "Yellowing of young leaves",
            "Stunted growth",
            "Poor fruit setting"
        ],
        "cause": (
            "Tomato yellow leaf curl virus complex, "
            "transmitted mainly by whiteflies."
        ),
        "organic_management": [
            "Remove infected plants.",
            "Use insect-proof nursery protection.",
            "Conserve natural enemies of whiteflies."
        ],
        "chemical_management": [],
        "chemical_recommendation_status":
            "No pesticide cures virus-infected plants. "
            "Manage whitefly vectors using integrated pest management.",
        "prevention": [
            "Use resistant varieties where available.",
            "Use healthy seedlings.",
            "Monitor whiteflies."
        ]
    },

    "Tomato___Tomato_mosaic_virus": {
        "symptoms": [
            "Light and dark green mosaic patterns",
            "Leaf distortion",
            "Stunted growth",
            "Uneven fruit development"
        ],
        "cause": "Tomato mosaic virus",
        "organic_management": [
            "Remove infected plants.",
            "Clean tools and hands before handling healthy plants.",
            "Avoid handling plants after using tobacco products."
        ],
        "chemical_management": [],
        "chemical_recommendation_status":
            "No chemical treatment cures virus-infected plants.",
        "prevention": [
            "Use certified virus-free seeds.",
            "Maintain strict tool hygiene.",
            "Remove infected plant material."
        ]
    }
}


# ---------------------------------------------------------
# FORMAT HELPERS
# ---------------------------------------------------------

def format_name(value):
    value = value.replace("_", " ")
    value = value.replace(",", "")
    value = re.sub(r"\s+", " ", value)
    return value.strip()


# ---------------------------------------------------------
# MAIN DISEASE INFORMATION FUNCTION
# ---------------------------------------------------------

def get_disease_info(predicted_disease):

    if predicted_disease not in DISEASE_CLASSES:
        return {
            "success": False,
            "message": "Unknown disease class."
        }

    crop, disease = predicted_disease.split("___", 1)

    is_healthy = disease.lower() == "healthy"

    if is_healthy:
        return {
            "success": True,
            "crop": format_name(crop),
            "disease": "Healthy",
            "original_class": predicted_disease,
            "is_healthy": True,
            "treatment_status": "No disease detected by the classifier.",
            "symptoms": [],
            "cause": "No disease identified.",
            "organic_management": [],
            "chemical_management": [],
            "chemical_recommendation_status":
                "No pesticide recommendation.",
            "prevention": [
                "Continue regular crop monitoring.",
                "Maintain proper irrigation.",
                "Maintain balanced crop nutrition."
            ]
        }

    treatment = TREATMENT_DATABASE.get(predicted_disease)

    if treatment is None:
        return {
            "success": False,
            "crop": format_name(crop),
            "disease": format_name(disease),
            "original_class": predicted_disease,
            "is_healthy": False,
            "treatment_status": "Treatment information unavailable.",
            "symptoms": [],
            "cause": "Not available.",
            "organic_management": [],
            "chemical_management": [],
            "chemical_recommendation_status":
                "No verified recommendation.",
            "prevention": []
        }

    return {
        "success": True,
        "crop": format_name(crop),
        "disease": format_name(disease),
        "original_class": predicted_disease,
        "is_healthy": False,
        "treatment_status":
            "Disease management information available.",
        **treatment
    }