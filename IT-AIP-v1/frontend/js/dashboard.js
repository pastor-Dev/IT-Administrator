
async function loadSystemInformation() {
    const observations = [];

    try {
        const response = await fetch("/api/system");

        if (!response.ok) {
            throw new Error("Unable to retrieve system information");
        }

        const data = await response.json();

        // Update performance cards
        document.getElementById("cpu").textContent =
            data.cpu_usage + "%";

        document.getElementById("ram").textContent =
            data.ram_usage + "%";

        document.getElementById("disk").textContent =
            data.disk_usage + "%";

        document.getElementById("device").textContent = "Online";

        // Update system information
        document.getElementById("hostname").textContent =
            data.hostname;

        document.getElementById("os").textContent =
            data.operating_system + " " + data.os_version;

        document.getElementById("processor").textContent =
            data.processor || "Not available";

        // Format uptime
        const totalSeconds = data.uptime_seconds;
        const days = Math.floor(totalSeconds / 86400);
        const hours = Math.floor((totalSeconds % 86400) / 3600);
        const minutes = Math.floor((totalSeconds % 3600) / 60);

        document.getElementById("uptime").textContent =
            `${days} days, ${hours} hours, ${minutes} minutes`;

        // CPU analysis
        if (data.cpu_usage >= 80) {
            observations.push("Warning: High CPU utilization detected.");
        } else {
            observations.push("CPU utilization is within normal limits.");
        }

        // RAM analysis
        if (data.ram_usage >= 85) {
            observations.push("Warning: Memory usage is high.");
        } else {
            observations.push("Memory utilization is within normal limits.");
        }

        // Disk analysis
        if (data.disk_usage >= 90) {
            observations.push("Warning: Disk storage is almost full.");
        } else {
            observations.push("Disk storage is within normal limits.");
        }

        // Update observations safely
        const observationContainer =
            document.getElementById("observations");

        observationContainer.replaceChildren();

        observations.forEach(message => {
            const paragraph = document.createElement("p");
            paragraph.textContent = "• " + message;
            observationContainer.appendChild(paragraph);
        });

        console.log("IT-AIP: System information updated successfully.");

    } catch (error) {
        console.error("IT-AIP Error:", error);

        document.getElementById("device").textContent = "Offline";

        document.getElementById("observations").textContent =
            "Unable to retrieve system information. Check the backend connection.";
    }
}

// Initial system monitoring
loadSystemInformation();

// Automatic refresh every 5 seconds
setInterval(loadSystemInformation, 5000);

async function loadRegisteredDevices() {
    const tableBody = document.getElementById("devices-table-body");

    try {
        const response = await fetch("/api/devices/");

        if (!response.ok) {
            throw new Error("Unable to retrieve registered devices");
        }

        const devices = await response.json();

        // Calculate device statistics
const totalDevices = devices.length;

const onlineDevices = devices.filter(
    device => device.status.toLowerCase() === "online"
).length;

const offlineDevices = devices.filter(
    device => device.status.toLowerCase() === "offline"
).length;

// Update dashboard statistics
document.getElementById("total-devices").textContent =
    totalDevices;

document.getElementById("online-devices").textContent =
    onlineDevices;

document.getElementById("offline-devices").textContent =
    offlineDevices;

        if (devices.length === 0) {
            tableBody.innerHTML = `
                <tr>
                    <td colspan="6">No registered devices found.</td>
                </tr>
            `;
            return;
        }


tableBody.innerHTML = devices.map(device => `
    <tr onclick="viewDeviceDetails(${device.id})"
        class="clickable-device">

        <td>${device.device_name}</td>
        <td>${device.hostname}</td>
        <td>${device.ip_address || "Not available"}</td>
        <td>${device.operating_system}</td>
        <td>${device.status}</td>
        <td>${device.date_registered}</td>

    </tr>
`).join("");

    } catch (error) {
        console.error("Device Loading Error:", error);

        tableBody.innerHTML = `
            <tr>
                <td colspan="6">Unable to load registered devices.</td>
            </tr>
        `;
    }
}

loadRegisteredDevices();
setInterval(loadRegisteredDevices, 10000);



async function viewDeviceDetails(deviceId) {
    const modal = document.getElementById("device-modal");
    const content = document.getElementById("device-details-content");

    modal.style.display = "flex";
    content.textContent = "Loading device information...";

    try {
        const response = await fetch(`/api/devices/${deviceId}`);

        if (!response.ok) {
            throw new Error("Unable to retrieve device details");
        }

        const device = await response.json();

        // Safely display device information
        const escapeHTML = value =>
            String(value ?? "Not available").replace(
                /[&<>"']/g,
                char => ({
                    "&": "&amp;",
                    "<": "&lt;",
                    ">": "&gt;",
                    '"': "&quot;",
                    "'": "&#39;"
                })[char]
            );

        const details = [
            ["Device Name", device.device_name],
            ["Hostname", device.hostname],
            ["IP Address", device.ip_address],
            ["Operating System", device.operating_system],
            ["OS Version", device.os_version],
            ["Processor", device.processor],
            ["Registration Method", device.registration_method],
            ["Status", device.status],
            ["Date Registered", device.date_registered],
            ["Last Seen", device.last_seen]
        ];

        content.innerHTML = `
            <div class="device-detail-grid">
                ${details.map(([label, value]) => `
                    <div class="detail-item">
                        <span>${escapeHTML(label)}</span>
                        <strong>${escapeHTML(value)}</strong>
                    </div>
                `).join("")}
            </div>
        `;

    } catch (error) {
        console.error("Device Details Error:", error);
        content.textContent = "Unable to load device information.";
    }
}


// Close device details modal
function closeDeviceModal() {
    document.getElementById("device-modal").style.display = "none";
}
