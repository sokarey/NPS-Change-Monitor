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

## Step-by-Step Installation & Usage Guide

### Step 1: Create the Working Directory
Create a dedicated folder on your NPS server where the script and its tracking logs will reside (for example: `C:\NPS_Monitor`).

### Step 2: Configure Script Paths
Open `Monitor-NPSConfig.ps1` in a text editor (like PowerShell ISE or Notepad) and update the `$MonitorFolder` variable to match your newly created folder path.

### Step 3: Run the Script Manually to Initialize
Before scheduling the script, you must run it manually **at least once** to establish your initial configuration baseline and generate the log architecture:
1. Open PowerShell as **Administrator**.
2. Run the script.
3. This action automatically creates your initial `baseline.xml` snapshot, along with your runtime tracking files (`changes.txt`, `error.log`, and `execution.log`).

---

## Output Files Explained

* **`changes.txt`**: Logs a human-readable summary of policy alterations, renames, or property changes, alongside the admin account responsible.
* **`error.log`**: Captures any runtime exceptions or non-terminating errors.
* **`execution.log`**: A granular debugging log tracing function calls, user-resolution attempts (checking active Windows sessions and security logs), and script lifecycle status.
* **`baseline.xml` & `live_check.xml`**: Used to snapshot and compare historical vs. current NPS states.

---

## Setting Up Automated Monitoring (Task Scheduler)

To ensure changes are caught dynamically and reliably, configure Windows Task Scheduler to execute the script automatically every **10 minutes**:

1. Open **Task Scheduler** (`taskschd.msc`) on your Windows Server.
2. In the right-hand panel, click **Create Task...** (avoid basic task to ensure proper privilege settings).
3. **General Tab:**
   * **Name:** `NPS Policy Change Monitor`
   * **Security options:** Select **"Run whether user is logged on or not"**. Check **"Run with highest privileges"** (Required to read security event logs and access NPS configurations).
4. **Triggers Tab:**
   * Click **New...**
   * Begin the task: **On a schedule**.
   * Settings: Select **Daily**, and check **"Repeat task every: 10 minutes"** for a duration of **Indefinitely**.
   * Click **OK**.
5. **Actions Tab:**
   * Click **New...**
   * Action: **Start a program**.
   * **Program/script:** `powershell.exe`
   * **Add arguments:** `-ExecutionPolicy Bypass -NoProfile -File "C:\NPS_Monitor\Monitor-NPSConfig.ps1"`
   * Click **OK**.
6. **Conditions & Settings Tabs:** Review options (e.g., ensure "Run task as soon as possible after a scheduled start is missed" is checked under settings), then click **OK** (enter admin credentials when prompted).
