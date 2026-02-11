"""Minimal ML model server - extend with actual model loading/inference."""
import os
from fastapi import FastAPI

app = FastAPI()

MODEL_PATH = os.getenv("MODEL_PATH", "/models")


@app.get("/health")
def health():
    return {"status": "healthy"}


@app.get("/ready")
def ready():
    # In production: check if model is loaded
    return {"status": "ready"}


@app.post("/predict")
def predict(payload: dict):
    # Placeholder - implement actual inference
    return {"prediction": None, "model_loaded": False}
