import streamlit as st
import pandas as pd

from sklearn.model_selection import train_test_split
from sklearn.linear_model import LinearRegression
from sklearn.metrics import r2_score


# --------------------------------------------------
# Page title
# --------------------------------------------------
st.title("Insurance Premium Prediction")
st.write("Predict medical insurance charges using a Linear Regression model.")


# --------------------------------------------------
# Load data and train model
# --------------------------------------------------
@st.cache_resource
def train_model():

    # IMPORTANT:
    # insurance.csv must be in the same folder as app.py
    insurance = pd.read_csv("insurance.csv")

    # Convert smoker categorical variable
    insurance["smoke"] = insurance["smoker"].map({
        "no": 0,
        "yes": 1
    })

    # Features used in YOUR notebook
    X = insurance[["age", "bmi", "children", "smoke"]]
    y = insurance["charges"]

    # Train/test split
    X_train, X_test, y_train, y_test = train_test_split(
        X,
        y,
        test_size=0.2,
        random_state=100
    )

    # Train Linear Regression model
    model = LinearRegression()
    model.fit(X_train, y_train)

    # Test R²
    y_pred = model.predict(X_test)
    r2 = r2_score(y_test, y_pred)

    return model, r2


model, r2 = train_model()


# --------------------------------------------------
# User Inputs
# --------------------------------------------------
st.header("Enter Patient Information")

age = st.number_input(
    "Age",
    min_value=18,
    max_value=100,
    value=30
)

bmi = st.number_input(
    "BMI",
    min_value=10.0,
    max_value=60.0,
    value=25.0,
    step=0.1
)

children = st.number_input(
    "Number of Children",
    min_value=0,
    max_value=10,
    value=0,
    step=1
)

smoker = st.selectbox(
    "Smoker",
    ["No", "Yes"]
)


# Convert smoker to the same format used during training
smoke = 1 if smoker == "Yes" else 0


# --------------------------------------------------
# Prediction
# --------------------------------------------------
if st.button("Predict Insurance Charges"):

    input_data = pd.DataFrame({
        "age": [age],
        "bmi": [bmi],
        "children": [children],
        "smoke": [smoke]
    })

    prediction = model.predict(input_data)[0]

    st.success(
        f"Estimated Insurance Charges: ${prediction:,.2f}"
    )


# --------------------------------------------------
# Model Information
# --------------------------------------------------
st.divider()

st.subheader("Model Information")

st.write("Model: Linear Regression")
st.write(f"Test R² Score: {r2:.3f}")

st.write("Features:")
st.write("- Age")
st.write("- BMI")
st.write("- Number of Children")
st.write("- Smoker Status")