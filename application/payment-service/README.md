# Payment Service

Python + FastAPI mock payment service.

## Run

```bash
python -m venv .venv
# Windows PowerShell
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
uvicorn app.main:app --reload --port 8084
```

Swagger: `http://localhost:8084/docs`
