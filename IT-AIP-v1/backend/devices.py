
from fastapi import APIRouter, HTTPException
from pydantic import BaseModel
from backend.database import get_connection

router = APIRouter(prefix="/api/devices", tags=["Device Management"])


class DeviceRegistration(BaseModel):
    device_name: str
    hostname: str
    ip_address: str = ""
    operating_system: str
    os_version: str = ""
    processor: str = ""


@router.post("/register")
def register_device(device: DeviceRegistration):

    connection = get_connection()

    try:
        existing = connection.execute(
            "SELECT id FROM devices WHERE hostname = ?",
            (device.hostname,)
        ).fetchone()

        if existing:
            raise HTTPException(
                status_code=409,
                detail="This device is already registered."
            )

        cursor = connection.execute("""
            INSERT INTO devices (
                device_name,
                hostname,
                ip_address,
                operating_system,
                os_version,
                processor,
                registration_method,
                status
            )
            VALUES (?, ?, ?, ?, ?, ?, ?, ?)
        """, (
            device.device_name,
            device.hostname,
            device.ip_address,
            device.operating_system,
            device.os_version,
            device.processor,
            "manual",
            "online"
        ))

        connection.commit()

        return {
            "message": "Device registered successfully",
            "device_id": cursor.lastrowid
        }

    finally:
        connection.close()


@router.get("/")
def get_devices():

    connection = get_connection()

    try:
        devices = connection.execute(
            "SELECT * FROM devices ORDER BY id DESC"
        ).fetchall()

        return [dict(device) for device in devices]

    finally:
        connection.close()



@router.get("/{device_id}")
def get_device_details(device_id: int):
    connection = get_connection()

    try:
        device = connection.execute(
            "SELECT * FROM devices WHERE id = ?",
            (device_id,)
        ).fetchone()

        if device is None:
            raise HTTPException(
                status_code=404,
                detail="Device not found"
            )

        return dict(device)

    finally:
        connection.close()
