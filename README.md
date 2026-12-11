# IT-Administrator

Practical system administration scripts for **Ubuntu Linux**: automated health checks and performance audits that write timestamped reports. They are Ubuntu versions of Windows batch exercises, built while learning system administration and cybersecurity.

> **Monitoring only.** These scripts read system information and write report files. They do not change settings, delete files or stop processes.

## What it does

| Check | What it reports |
|---|---|
| System identity | Computer name, operating system and kernel (`hostnamectl`) |
| Processes | Top 30 running processes by memory |
| Disk capacity | Size, free space and free percentage for each real disk |
| Memory | Total, available and used RAM in GB |
| CPU | Model, core count, load average and an approximate load percentage |
| Uptime | Last boot time and time since boot |
| Threshold checks | `WARNING` if free memory or free disk space is below 15% |
| CSV export | One row per disk, ready for a spreadsheet |
| Run log | Start, finish and report paths for every run |

## What's inside

| File | Purpose |
|---|---|
| `health.sh` | Quick health check: disk, key services (NetworkManager, systemd-resolved, apache2, mariadb) and the last 5 system errors |
| `health.bat` | The original Windows batch version (for reference) |
| `SystemPerformanceAudit.sh` | Full audit with text report, CSV and run log |
| `.gitignore` | Keeps generated reports and logs out of the repository |

## Requirements

- Ubuntu 22.04 LTS (other Linux systems should work with small changes)
- Bash, plus standard tools such as `df`, `awk`, `ps` and `journalctl`
- A standard user account is enough for most checks

## Quick start

```bash
git clone https://github.com/pastor-Dev/IT-Administrator.git
cd IT-Administrator
chmod +x health.sh SystemPerformanceAudit.sh

# Quick health check (writes ServerHealth_<date>.log in the current folder)
./health.sh

# Full performance audit
./SystemPerformanceAudit.sh
```

Reports are written to `~/ITAutomation/`:

```
~/ITAutomation/
├── Reports/   <hostname>_Performance_<YYYYMMDD_HHMMSS>.txt
│              <hostname>_Metrics_<YYYYMMDD_HHMMSS>.csv
├── Logs/      Audit_Run.log
├── Scripts/
├── Config/
└── Evidence/
```

Every run creates new, timestamped files, so earlier results are never overwritten.

## Thresholds

| Metric | Threshold | Follow-up |
|---|---|---|
| Disk free space | Warning below 15% | Review cleanup and growth. Do not delete files automatically. |
| Available memory | Warning below 15% | Review workload and trends. One snapshot is not conclusive. |
| CPU load | Recorded only | Collect repeated samples before setting an alert. |

## Scheduling with cron

Run the audit automatically (every day at 08:00):

```bash
(crontab -l 2>/dev/null; echo "0 8 * * * $HOME/ITAutomation/Scripts/SystemPerformanceAudit.sh >/dev/null 2>&1") | crontab -
crontab -l
```

Remove the job with:

```bash
crontab -l | grep -v SystemPerformanceAudit | crontab -
```

## Windows to Ubuntu

| Windows | Ubuntu |
|---|---|
| `systeminfo` | `hostnamectl` |
| `tasklist` | `ps -eo ... --sort=-%mem` |
| `wmic logicaldisk` / `Win32_LogicalDisk` | `df -h` / `df -B1` |
| `Win32_OperatingSystem` memory fields | `/proc/meminfo` |
| `sc query` | `systemctl is-active` |
| `wevtutil` / `Get-WinEvent` | `journalctl` |
| Task Scheduler | `cron` |

## Safety and privacy

- Run these scripts **only on systems you own or are authorised to audit**.
- Reports contain details about your machine. They are listed in `.gitignore`, so **do not commit them**.
- Keep reports readable only by administrators on shared systems, so they cannot be altered or used by others.

## What I learned

- Check one layer at a time: a passing ping or a running service does not prove the whole service is healthy.
- Keep every run as dated evidence and compare trends instead of single snapshots.
- Automation should log its results, handle errors and avoid changing the system without approval.

## Roadmap

- [ ] Compare two reports and flag changes
- [ ] Email or message an alert when a threshold is exceeded
- [ ] Add a configuration file for thresholds
- [ ] Audit several machines and collect the results in one place

## Author

**Lashikai Datapwa Purity** ([@pastor-Dev](https://github.com/pastor-Dev)), cybersecurity and system administration learner, Abuja, Nigeria.
