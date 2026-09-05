from fastapi import FastAPI
from pydantic import BaseModel
import redis
import json
from uuid import uuid4

app = FastAPI(
    title="NexCart Notification Service",
    version="1.0.0"
)

# Redis configuration
REDIS_HOST = "localhost"
REDIS_PORT = 6379

redis_client = redis.Redis(
    host=REDIS_HOST,
    port=REDIS_PORT,
    decode_responses=True
)

NOTIFICATION_KEY = "nexcart:notifications"


class NotificationRequest(BaseModel):
    user_id: int
    message: str
    channel: str = "EMAIL"


@app.get("/health")
def health():

    try:
        redis_client.ping()

        return {
            "service": "notification-service",
            "status": "UP",
            "database": "Redis",
            "database_status": "UP"
        }

    except Exception as e:

        return {
            "service": "notification-service",
            "status": "UP",
            "database": "Redis",
            "database_status": "DOWN",
            "error": str(e)
        }


@app.get("/api/notifications")
def get_notifications():

    notifications = redis_client.lrange(
        NOTIFICATION_KEY,
        0,
        -1
    )

    return [
        json.loads(notification)
        for notification in notifications
    ]


@app.get("/api/notifications/{notification_id}")
def get_notification(notification_id: str):

    notifications = redis_client.lrange(
        NOTIFICATION_KEY,
        0,
        -1
    )

    for notification in notifications:

        notification_data = json.loads(notification)

        if notification_data["notification_id"] == notification_id:
            return notification_data

    return {
        "message": "Notification not found"
    }


@app.post("/api/notifications")
def send_notification(request: NotificationRequest):

    notification = {
        "notification_id": str(uuid4()),
        "user_id": request.user_id,
        "channel": request.channel,
        "message": request.message,
        "status": "QUEUED"
    }

    redis_client.rpush(
        NOTIFICATION_KEY,
        json.dumps(notification)
    )

    return notification