# Network Policy Server (NPS) Configuration Change Monitor

A lightweight PowerShell monitoring solution designed to track, log, and translate configuration changes made in Windows Network Policy Server (NPS). 

Because native Windows tooling lacks out-of-the-box tracking for granular NPS policy changes, this script acts as an administrative auditing safeguard by comparing XML baselines, translating arcane property names into human-readable English, and forwarding logs directly to a Syslog or SIEM server.

## Features

* **Human-Readable Translations:** Converts technical attribute names (like `msNPSequence` or `Constraint`) into clear descriptors (like `Processing Order` or `Windows Group Constraint`).
* **Active Admin Tracking:** Attempts to resolve the active administrator or user responsible for modifications via event logs and session queries.
* **SID Resolution:** Automatically translates raw Active Directory security identifiers (SIDs) into friendly Windows group or user names.
* **Syslog Integration:** Sends automated alerts directly to a designated SIEM or Syslog receiver over UDP.

## Prerequisites

* Windows Server running the **Network Policy and Access Services (NPAS)** role.
* PowerShell 5.1 or higher.
* Administrator privileges to read security event logs.

## Installation & Configuration

1. Clone or download this repository to your NPS server.
2. Open your script configuration block and update your environment paths and Syslog server IP.
3. Establish your initial configuration baseline XML file.
4. Set up a scheduled task to run the script at your desired monitoring interval.

## License

This project is licensed under the MIT License.
