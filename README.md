# Network Policy Server (NPS) Configuration Change Monitor

A lightweight PowerShell monitoring solution designed to track, log, and translate configuration changes made in Windows Network Policy Server (NPS). 

Because native Windows tooling lacks out-of-the-box tracking for granular NPS policy changes, this script acts as an administrative auditing safeguard by comparing XML baselines, translating arcane property names into human-readable English, and forwarding logs directly to a Syslog or SIEM server.

## Features

* **Human-Readable Translations:** Converts technical attribute names (like `msNPSequence` or `Constraint`) into clear descriptors (like `Processing Order` or `Windows Group Constraint`).
* **Active Admin Tracking:** Attempts to resolve the active administrator or user responsible for modifications via event logs and session queries.
* **SID Resolution:** Automatically translates raw Active Directory security identifiers (SIDs) into friendly Windows group or user names.
* **Syslog Integration:** Sends automated alerts directly to a designated SIEM or Syslog receiver over UDP.

---

## Output Files Explained

When the script runs, it manages its state and logs through specific files inside your working directory:

1. **`changes.txt`**: The primary log file containing human-readable summaries of what policy was altered, renamed, or modified, alongside the specific administrator account responsible.
2. **`error.log`**: Captures any runtime exceptions or non-terminating errors for troubleshooting script execution blocks.
3. **`execution.log`**: A granular debugging log tracing function calls, user-resolution attempts (checking active Windows sessions and security logs), and script lifecycle status.
4. **`baseline.xml`** & **`live_check.xml`**: Used to snapshot and compare historical vs. current NPS states.

---

## Step-by-Step Usage Guide

### Step 1: Clone or Download the Script
Place `Monitor-NPSConfig.ps1` into a dedicated working folder on your NPS server (e.g., `C:\NPS_Monitor\`).

### Step 2: Configure Environment Variables
Open the script and adjust the configuration variables to fit your environment:
* `$MonitorFolder`: The directory where logs and XML files will reside.
* `$SyslogServer`: The destination IP address for your SIEM/Syslog server (if applicable).

### Step 3: Establish Your Initial Baseline
Before monitoring can detect changes, it requires a baseline configuration XML file. Export your current NPS configuration to act as your initial baseline:
```powershell
Export-NpsConfiguration -Path "C:\NPS_Monitor\baseline.xml"
