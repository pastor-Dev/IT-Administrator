
from fastapi import FastAPI
import platform
import psutil
import socket
import time
from backend.database import initialize_database
from backend.devices import router as device_router
from fastapi.staticfiles import StaticFiles
from fastapi.responses import FileResponse
from pathlib import Path
app = FastAPI(
    title="IT-Admin Intelligence Platform",
    description="Centralized IT Administration and Monitoring System",
    version="0.1.0"
)
initialize_database()
app.include_router(device_router)

BASE_DIR = Path(__file__).resolve().parent.parent
FRONTEND_DIR = BASE_DIR / "frontend"

app.mount(
    "/static",
    StaticFiles(directory=FRONTEND_DIR),
    name="static"
)

@app.get("/dashboard")
def dashboard():
    return FileResponse(FRONTEND_DIR / "index.html")

@app.get("/")
def home():
    return {
        "system": "IT-AIP",
        "status": "Running",
        "version": "0.1.0"
    }

@app.get("/api/system")
def system_information():
    return {
        "hostname": socket.gethostname(),
        "operating_system": platform.system(),
        "os_version": platform.version(),
        "processor": platform.processor(),
        "cpu_usage": psutil.cpu_percent(interval=1),
        "ram_usage": psutil.virtual_memory().percent,
        "disk_usage": psutil.disk_usage("/").percent,
        "uptime_seconds": int(time.time() - psutil.boot_time())
    }

@app.get("/api/health")
def health_check():
    return {
        "status": "healthy",
        "service": "IT-AIP Backend"
    }
