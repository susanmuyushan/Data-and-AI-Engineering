import streamlit as st
import numpy as np
import joblib

from pathlib import Path
from datetime import datetime
from gensim.utils import simple_preprocess
from gensim.models import KeyedVectors


# --------------------------------------------------
# Page configuration
# --------------------------------------------------
st.set_page_config(
    page_title="BBC News Classifier"
)


# --------------------------------------------------
# File paths
# --------------------------------------------------
BASE_DIR = Path(__file__).resolve().parent

CLASSIFIER_PATH = BASE_DIR / "classifier.joblib"
WORD2VEC_PATH = BASE_DIR / "word2vec.kv"

# Main folder for saved articles
SAVE_DIR = BASE_DIR / "classified_news"


# --------------------------------------------------
# Categories
# --------------------------------------------------
CATEGORIES = [
    "tech",
    "business",
    "sport",
    "entertainment",
    "politics"
]


# --------------------------------------------------
# Create category folders
# --------------------------------------------------
for category in CATEGORIES:
    category_folder = SAVE_DIR / category
    category_folder.mkdir(
        parents=True,
        exist_ok=True
    )


# --------------------------------------------------
# Load models
# --------------------------------------------------
@st.cache_resource
def load_models():
    classifier = joblib.load(
        CLASSIFIER_PATH
    )

    w2v_model = KeyedVectors.load(
        str(WORD2VEC_PATH)
    )

    return classifier, w2v_model


# --------------------------------------------------
# Convert document into one Word2Vec vector
# --------------------------------------------------
def document_vector(tokens, model):

    vectors = [
        model[word]
        for word in tokens
        if word in model
    ]

    if len(vectors) == 0:
        return np.zeros(
            model.vector_size
        )

    return np.mean(
        vectors,
        axis=0
    )


# --------------------------------------------------
# Save article
# --------------------------------------------------
def save_article(text, category):

    category = str(category).lower()

    # Folder for predicted category
    category_folder = SAVE_DIR / category

    category_folder.mkdir(
        parents=True,
        exist_ok=True
    )

    # Generate unique filename
    timestamp = datetime.now().strftime(
        "%Y%m%d_%H%M%S_%f"
    )

    filename = f"article_{timestamp}.txt"

    file_path = category_folder / filename

    # Save article text
    file_path.write_text(
        text,
        encoding="utf-8"
    )

    return file_path


# --------------------------------------------------
# Load classifier and Word2Vec model
# --------------------------------------------------
classifier, w2v_model = load_models()


# --------------------------------------------------
# Initialize session state
# --------------------------------------------------
if "prediction" not in st.session_state:
    st.session_state["prediction"] = None

if "article_text" not in st.session_state:
    st.session_state["article_text"] = None

if "saved" not in st.session_state:
    st.session_state["saved"] = False


# --------------------------------------------------
# App title
# --------------------------------------------------
st.title(
    "BBC News Classifier"
)

st.write(
    "Enter a news article and the model will classify it "
    "into Tech, Business, Sport, Entertainment, or Politics."
)


# --------------------------------------------------
# User input
# --------------------------------------------------
text = st.text_area(
    "Enter news text:",
    height=250
)


# --------------------------------------------------
# Classification button
# --------------------------------------------------
if st.button("Classify"):

    if text.strip():

        # Tokenize text
        tokens = simple_preprocess(
            text
        )

        # Convert text into Word2Vec document vector
        vector = document_vector(
            tokens,
            w2v_model
        )

        # Predict category
        prediction = classifier.predict(
            [vector]
        )[0]

        # Store result in session state
        st.session_state["prediction"] = prediction
        st.session_state["article_text"] = text

        # Reset saved status
        st.session_state["saved"] = False

    else:

        st.warning(
            "Please enter some text."
        )


# --------------------------------------------------
# Show prediction
# --------------------------------------------------
if st.session_state["prediction"] is not None:

    prediction = st.session_state["prediction"]

    st.success(
        f"Predicted category: {prediction}"
    )


    # --------------------------------------------------
    # Save button
    # --------------------------------------------------
    if st.button(
        "Save Article",
        disabled=st.session_state["saved"]
    ):

        saved_path = save_article(
            st.session_state["article_text"],
            prediction
        )

        st.session_state["saved"] = True

        st.success(
            "Article saved successfully!"
        )

        st.info(
            f"Saved to: "
            f"classified_news/"
            f"{prediction}/"
            f"{saved_path.name}"
        )


# --------------------------------------------------
# Show message after saving
# --------------------------------------------------
if st.session_state["saved"]:

    st.write(
        "This article has already been saved."
    )