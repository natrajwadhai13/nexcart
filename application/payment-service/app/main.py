from fastapi import FastAPI
from pydantic import BaseModel
from uuid import uuid4
from pymongo import MongoClient

app = FastAPI(
    title="NexCart Payment Service",
    version="1.0.0"
)

# MongoDB configuration
# MONGO_URI = "mongodb://nexcart:nexcart123@localhost:27017/?authSource=admin"
#client = MongoClient(MONGO_URI)

import os

MONGODB_HOST = os.getenv("MONGODB_HOST", "localhost")
MONGODB_PORT = os.getenv("MONGODB_PORT", "27017")
MONGODB_USERNAME = os.getenv("MONGODB_USERNAME", "nexcart")
MONGODB_PASSWORD = os.getenv("MONGODB_PASSWORD", "nexcart123")

MONGO_URI = (
    f"mongodb://{MONGODB_USERNAME}:{MONGODB_PASSWORD}"
    f"@{MONGODB_HOST}:{MONGODB_PORT}/?authSource=admin"
)

client = MongoClient(MONGO_URI)

db = client["nexcart"]
payments_collection = db["payments"]


class PaymentRequest(BaseModel):
    order_id: int
    amount: float
    currency: str = "INR"


@app.get("/health")
def health():

    try:
        client.admin.command("ping")

        return {
            "service": "payment-service",
            "status": "UP",
            "database": "MongoDB",
            "database_status": "UP"
        }

    except Exception as e:

        return {
            "service": "payment-service",
            "status": "UP",
            "database": "MongoDB",
            "database_status": "DOWN",
            "error": str(e)
        }


@app.get("/api/payments")
def get_payments():

    payments = list(
        payments_collection.find(
            {},
            {"_id": 0}
        )
    )

    return payments


@app.get("/api/payments/{transaction_id}")
def get_payment(transaction_id: str):

    payment = payments_collection.find_one(
        {"transaction_id": transaction_id},
        {"_id": 0}
    )

    if payment is None:
        return {"message": "Payment not found"}

    return payment


@app.post("/api/payments")
def create_payment(request: PaymentRequest):

    payment = {
        "transaction_id": str(uuid4()),
        "order_id": request.order_id,
        "amount": request.amount,
        "currency": request.currency,
        "status": "SUCCESS"
    }

    payments_collection.insert_one(payment)

    # MongoDB automatically adds _id.
    # Remove it before sending the response to FastAPI.
    payment.pop("_id", None)

    return payment