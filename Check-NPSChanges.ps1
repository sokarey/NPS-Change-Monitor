# =====================================================================
# NPS Configuration Change Monitor - Improved Version
#
# Produces human-readable summary of NPS config changes with clear
# English translations of technical property names.
#
# Log format examples:
#   2026-08-07 21:09:14
#   Msg: NPS_CONFIG_MODIFIED | User: Admim | Timestamp: 08/07/2026 21:09:14 | Removedpolicy: Script test policy
# =====================================================================

# Immediate logging for debugging - runs before any error handling
"[$((Get-Date))] Script execution started" | Out-File -Append -FilePath "C:\Users\Administrator\Desktop\NPS_Monitor\execution.log" -ErrorAction SilentlyContinue

# ---- Paths / config ----
$MonitorFolder = "C:\Users\Administrator\Desktop\NPS_Monitor" Path of the file 
$BaselineFile  = "$MonitorFolder\baseline.xml"
$NewConfigFile = "$MonitorFolder\live_check.xml"
$ErrorLog      = "$MonitorFolder\error.log"
$ChangesLog    = "$MonitorFolder\changes.txt"
$SyslogServer  = "192.168.1.1"   # CHANGE TO YOUR SYSLOG/SOLARWINDS IP
$SyslogPort    = 514

$SyslogMaxLen  = 4000
$ValueMaxLen   = 150

# =====================================================================
# Property Name Translation Map
# =====================================================================

function Translate-PropertyName {
    param([string]$PropertyName)
    
    # Remove all spaces from the property name first (handles "C on st ra in t" → "Constraint")
    $cleanName = $PropertyName -replace '\s', ''
    
    # Handle case-insensitive matching
    $lowerName = $cleanName.ToLower()
    
    # Explicit translations for common NPS property names - return immediately
    if ($lowerName -eq 'constraint') {
        return "Windows Group Constraint"
    }
    if ($lowerName -eq 'condition') {
        return "Condition"
    }
    if ($lowerName -eq 'properties') {
        return "Properties"
    }
    if ($lowerName -eq 'children') {
        return "Children"
    }
    
    $translations = @{
        'Policy_Enabled' = 'Policy Status'
        'msNPSequence' = 'Processing Order'
        'msNPAuthenticationType' = 'Authentication Type'
        'msNPEapType' = 'EAP Type'
        'msNPEapTypeName' = 'EAP Type Name'
        'msNPAllowedEapType' = 'Allowed EAP Type'
        'msNPAllowedPEAPType' = 'Allowed PEAP Type'
        'msNPCallingStationID' = 'Calling Station ID'
        'msNPNASPortType' = 'NAS Port Type'
        'msNPNASPort' = 'NAS Port'
        'msNPServiceType' = 'Service Type'
        'msNPFramedProtocol' = 'Framed Protocol'
        'msNPFramedIPAddress' = 'Framed IP Address'
        'msRADIUSAnyVSA' = 'Vendor Specific Attribute'
        'msNPFramedIPNetmask' = 'Framed IP Netmask'
        'msNPFramedRouting' = 'Framed Routing'
        'msNPFramedMTU' = 'Framed MTU'
        'msNPFramedCompression' = 'Framed Compression'
        'msNPLoginIPHost' = 'Login IP Host'
        'msNPCallbackNumber' = 'Callback Number'
        'msNPFramedRoute' = 'Framed Route'
        'msNPFramedIPXNetwork' = 'Framed IPX Network'
        'msNPState' = 'State'
        'msNPClass' = 'Class'
        'msNPVendorSpecific' = 'Vendor Specific'
        'msNPSessionTimeout' = 'Session Timeout'
        'msNPIdleTimeout' = 'Idle Timeout'
        'msNPTerminationAction' = 'Termination Action'
        'msNPCalledStationId' = 'Called Station ID'
        'msNPNASIPAddress' = 'NAS IP Address'
        'msNPNASIdentifier' = 'NAS Identifier'
        'msNPProxyState' = 'Proxy State'
        'msNPTunnelPassword' = 'Tunnel Password'
        'msNPTunnelMediumType' = 'Tunnel Medium Type'
        'msNPTunnelClientEndpoint' = 'Tunnel Client Endpoint'
        'msNPTunnelServerEndpoint' = 'Tunnel Server Endpoint'
        'msNPTunnelPreference' = 'Tunnel Preference'
        'msNPTunnelPrivateGroupID' = 'Tunnel Private Group ID'
        'msNPTunnelAssignmentID' = 'Tunnel Assignment ID'
        'msNPTunnelType' = 'Tunnel Type'
        'msNPAcctInputOctets' = 'Accounting Input Octets'
        'msNPAcctOutputOctets' = 'Accounting Output Octets'
        'msNPAcctSessionTime' = 'Accounting Session Time'
        'msNPAcctInputPackets' = 'Accounting Input Packets'
        'msNPAcctOutputPackets' = 'Accounting Output Packets'
        'msNPAcctDelayTime' = 'Accounting Delay Time'
        'msNPAcctAuthentic' = 'Accounting Authentic'
        'msNPAcctSessionId' = 'Accounting Session ID'
        'msNPAcctMultiSessionId' = 'Accounting Multi Session ID'
        'msNPAcctLinkCount' = 'Accounting Link Count'
        'msNPAcctTerminateCause' = 'Accounting Terminate Cause'
        'msNPFilterId' = 'Filter ID'
        'msNPReplyMessage' = 'Reply Message'
        'msNPAcctInterimInterval' = 'Accounting Interim Interval'
        'msNPTunnelServerAuthMethod' = 'Tunnel Server Auth Method'
        'msNPTunnelClientAuthMethod' = 'Tunnel Client Auth Method'
        'msNPTunnelPreset' = 'Tunnel Preset'
        'msNPTunnelTag' = 'Tunnel Tag'
        'Condition_NAS_Port_Type' = 'NAS Port Type Condition'
        'Condition_Service_Type' = 'Service Type Condition'
        'Condition_Framed_Protocol' = 'Framed Protocol Condition'
        'Condition_Tunnel_Type' = 'Tunnel Type Condition'
        'Constraint' = 'Windows Group Constraint'
        'msNPPEAPClientCertificate' = 'PEAP Client Certificate'
        'msNPEAPClientCertificate' = 'EAP Client Certificate'
        'msNPEAPIdentity' = 'EAP Identity'
        'msNPEAPUserName' = 'EAP Username'
        'msNPEAPPIN' = 'EAP PIN'
        'msNPEAPPassword' = 'EAP Password'
        'msNPEAPSharedSecret' = 'EAP Shared Secret'
        'msNPEAPVendorSpecific' = 'EAP Vendor Specific'
        'msNPEAPMethod' = 'EAP Method'
        'msNPEAPConfiguration' = 'EAP Configuration'
        'msNPEAPEnabled' = 'EAP Enabled'
        'msNPEAPAuthMethod' = 'EAP Auth Method'
        'msNPEAPAuthType' = 'EAP Auth Type'
        'msNPEAPAuthMode' = 'EAP Auth Mode'
        'msNPEAPAuthProtocol' = 'EAP Auth Protocol'
        'msNPEAPAuthAlgorithm' = 'EAP Auth Algorithm'
        'msNPEAPAuthKey' = 'EAP Auth Key'
        'msNPEAPAuthCertificate' = 'EAP Auth Certificate'
        'msNPEAPAuthCACertificate' = 'EAP Auth CA Certificate'
        'msNPEAPAuthRootCertificate' = 'EAP Auth Root Certificate'
        'msNPEAPAuthClientCertificate' = 'EAP Auth Client Certificate'
        'msNPEAPAuthServerCertificate' = 'EAP Auth Server Certificate'
        'msNPEAPAuthServerCACertificate' = 'EAP Auth Server CA Certificate'
        'msNPEAPAuthServerRootCertificate' = 'EAP Auth Server Root Certificate'
        'msNPEAPAuthServerClientCertificate' = 'EAP Auth Server Client Certificate'
        'msNPEAPAuthServerCertificateThumbprint' = 'EAP Auth Server Certificate Thumbprint'
        'msNPEAPAuthServerCACertificateThumbprint' = 'EAP Auth Server CA Certificate Thumbprint'
        'msNPEAPAuthServerRootCertificateThumbprint' = 'EAP Auth Server Root Certificate Thumbprint'
        'msNPEAPAuthServerClientCertificateThumbprint' = 'EAP Auth Server Client Certificate Thumbprint'
        'msNPEAPAuthServerCertificateSubject' = 'EAP Auth Server Certificate Subject'
        'msNPEAPAuthServerCACertificateSubject' = 'EAP Auth Server CA Certificate Subject'
        'msNPEAPAuthServerRootCertificateSubject' = 'EAP Auth Server Root Certificate Subject'
        'msNPEAPAuthServerClientCertificateSubject' = 'EAP Auth Server Client Certificate Subject'
        'msNPEAPAuthServerCertificateIssuer' = 'EAP Auth Server Certificate Issuer'
        'msNPEAPAuthServerCACertificateIssuer' = 'EAP Auth Server CA Certificate Issuer'
        'msNPEAPAuthServerRootCertificateIssuer' = 'EAP Auth Server Root Certificate Issuer'
        'msNPEAPAuthServerClientCertificateIssuer' = 'EAP Auth Server Client Certificate Issuer'
        'msNPEAPAuthServerCertificateValidFrom' = 'EAP Auth Server Certificate Valid From'
        'msNPEAPAuthServerCACertificateValidFrom' = 'EAP Auth Server CA Certificate Valid From'
        'msNPEAPAuthServerRootCertificateValidFrom' = 'EAP Auth Server Root Certificate Valid From'
        'msNPEAPAuthServerClientCertificateValidFrom' = 'EAP Auth Server Client Certificate Valid From'
        'msNPEAPAuthServerCertificateValidTo' = 'EAP Auth Server Certificate Valid To'
        'msNPEAPAuthServerCACertificateValidTo' = 'EAP Auth Server CA Certificate Valid To'
        'msNPEAPAuthServerRootCertificateValidTo' = 'EAP Auth Server Root Certificate Valid To'
        'msNPEAPAuthServerClientCertificateValidTo' = 'EAP Auth Server Client Certificate Valid To'
        'msNPEAPAuthServerCertificateVersion' = 'EAP Auth Server Certificate Version'
        'msNPEAPAuthServerCACertificateVersion' = 'EAP Auth Server CA Certificate Version'
        'msNPEAPAuthServerRootCertificateVersion' = 'EAP Auth Server Root Certificate Version'
        'msNPEAPAuthServerClientCertificateVersion' = 'EAP Auth Server Client Certificate Version'
        'msNPEAPAuthServerCertificateSerialNumber' = 'EAP Auth Server Certificate Serial Number'
        'msNPEAPAuthServerCACertificateSerialNumber' = 'EAP Auth Server CA Certificate Serial Number'
        'msNPEAPAuthServerRootCertificateSerialNumber' = 'EAP Auth Server Root Certificate Serial Number'
        'msNPEAPAuthServerClientCertificateSerialNumber' = 'EAP Auth Server Client Certificate Serial Number'
        'msNPEAPAuthServerCertificateThumbprintAlgorithm' = 'EAP Auth Server Certificate Thumbprint Algorithm'
        'msNPEAPAuthServerCACertificateThumbprintAlgorithm' = 'EAP Auth Server CA Certificate Thumbprint Algorithm'
        'msNPEAPAuthServerRootCertificateThumbprintAlgorithm' = 'EAP Auth Server Root Certificate Thumbprint Algorithm'
        'msNPEAPAuthServerClientCertificateThumbprintAlgorithm' = 'EAP Auth Server Client Certificate Thumbprint Algorithm'
        'msNPEAPAuthServerCertificatePublicKeyAlgorithm' = 'EAP Auth Server Certificate Public Key Algorithm'
        'msNPEAPAuthServerCACertificatePublicKeyAlgorithm' = 'EAP Auth Server CA Certificate Public Key Algorithm'
        'msNPEAPAuthServerRootCertificatePublicKeyAlgorithm' = 'EAP Auth Server Root Certificate Public Key Algorithm'
        'msNPEAPAuthServerClientCertificatePublicKeyAlgorithm' = 'EAP Auth Server Client Certificate Public Key Algorithm'
        'msNPEAPAuthServerCertificatePublicKeyLength' = 'EAP Auth Server Certificate Public Key Length'
        'msNPEAPAuthServerCACertificatePublicKeyLength' = 'EAP Auth Server CA Certificate Public Key Length'
        'msNPEAPAuthServerRootCertificatePublicKeyLength' = 'EAP Auth Server Root Certificate Public Key Length'
        'msNPEAPAuthServerClientCertificatePublicKeyLength' = 'EAP Auth Server Client Certificate Public Key Length'
        'msNPEAPAuthServerCertificateSignatureAlgorithm' = 'EAP Auth Server Certificate Signature Algorithm'
        'msNPEAPAuthServerCACertificateSignatureAlgorithm' = 'EAP Auth Server CA Certificate Signature Algorithm'
        'msNPEAPAuthServerRootCertificateSignatureAlgorithm' = 'EAP Auth Server Root Certificate Signature Algorithm'
        'msNPEAPAuthServerClientCertificateSignatureAlgorithm' = 'EAP Auth Server Client Certificate Signature Algorithm'
        'msNPEAPAuthServerCertificateKeyUsage' = 'EAP Auth Server Certificate Key Usage'
        'msNPEAPAuthServerCACertificateKeyUsage' = 'EAP Auth Server CA Certificate Key Usage'
        'msNPEAPAuthServerRootCertificateKeyUsage' = 'EAP Auth Server Root Certificate Key Usage'
        'msNPEAPAuthServerClientCertificateKeyUsage' = 'EAP Auth Server Client Certificate Key Usage'
        'msNPEAPAuthServerCertificateExtendedKeyUsage' = 'EAP Auth Server Certificate Extended Key Usage'
        'msNPEAPAuthServerCACertificateExtendedKeyUsage' = 'EAP Auth Server CA Certificate Extended Key Usage'
        'msNPEAPAuthServerRootCertificateExtendedKeyUsage' = 'EAP Auth Server Root Certificate Extended Key Usage'
        'msNPEAPAuthServerClientCertificateExtendedKeyUsage' = 'EAP Auth Server Client Certificate Extended Key Usage'
        'msNPEAPAuthServerCertificateSubjectAlternativeName' = 'EAP Auth Server Certificate Subject Alternative Name'
        'msNPEAPAuthServerCACertificateSubjectAlternativeName' = 'EAP Auth Server CA Certificate Subject Alternative Name'
        'msNPEAPAuthServerRootCertificateSubjectAlternativeName' = 'EAP Auth Server Root Certificate Subject Alternative Name'
        'msNPEAPAuthServerClientCertificateSubjectAlternativeName' = 'EAP Auth Server Client Certificate Subject Alternative Name'
        'msNPEAPAuthServerCertificateAuthorityKeyIdentifier' = 'EAP Auth Server Certificate Authority Key Identifier'
        'msNPEAPAuthServerCACertificateAuthorityKeyIdentifier' = 'EAP Auth Server CA Certificate Authority Key Identifier'
        'msNPEAPAuthServerRootCertificateAuthorityKeyIdentifier' = 'EAP Auth Server Root Certificate Authority Key Identifier'
        'msNPEAPAuthServerClientCertificateAuthorityKeyIdentifier' = 'EAP Auth Server Client Certificate Authority Key Identifier'
        'msNPEAPAuthServerCertificateSubjectKeyIdentifier' = 'EAP Auth Server Certificate Subject Key Identifier'
        'msNPEAPAuthServerCACertificateSubjectKeyIdentifier' = 'EAP Auth Server CA Certificate Subject Key Identifier'
        'msNPEAPAuthServerRootCertificateSubjectKeyIdentifier' = 'EAP Auth Server Root Certificate Subject Key Identifier'
        'msNPEAPAuthServerClientCertificateSubjectKeyIdentifier' = 'EAP Auth Server Client Certificate Subject Key Identifier'
        'msNPEAPAuthServerCertificateCRLDistributionPoints' = 'EAP Auth Server Certificate CRL Distribution Points'
        'msNPEAPAuthServerCACertificateCRLDistributionPoints' = 'EAP Auth Server CA Certificate CRL Distribution Points'
        'msNPEAPAuthServerRootCertificateCRLDistributionPoints' = 'EAP Auth Server Root Certificate CRL Distribution Points'
        'msNPEAPAuthServerClientCertificateCRLDistributionPoints' = 'EAP Auth Server Client Certificate CRL Distribution Points'
        'msNPEAPAuthServerCertificateAuthorityInformationAccess' = 'EAP Auth Server Certificate Authority Information Access'
        'msNPEAPAuthServerCACertificateAuthorityInformationAccess' = 'EAP Auth Server CA Certificate Authority Information Access'
        'msNPEAPAuthServerRootCertificateAuthorityInformationAccess' = 'EAP Auth Server Root Certificate Authority Information Access'
        'msNPEAPAuthServerClientCertificateAuthorityInformationAccess' = 'EAP Auth Server Client Certificate Authority Information Access'
        'msNPEAPAuthServerCertificateBasicConstraints' = 'EAP Auth Server Certificate Basic Constraints'
        'msNPEAPAuthServerCACertificateBasicConstraints' = 'EAP Auth Server CA Certificate Basic Constraints'
        'msNPEAPAuthServerRootCertificateBasicConstraints' = 'EAP Auth Server Root Certificate Basic Constraints'
        'msNPEAPAuthServerClientCertificateBasicConstraints' = 'EAP Auth Server Client Certificate Basic Constraints'
        'msNPEAPAuthServerCertificateNameConstraints' = 'EAP Auth Server Certificate Name Constraints'
        'msNPEAPAuthServerCACertificateNameConstraints' = 'EAP Auth Server CA Certificate Name Constraints'
        'msNPEAPAuthServerRootCertificateNameConstraints' = 'EAP Auth Server Root Certificate Name Constraints'
        'msNPEAPAuthServerClientCertificateNameConstraints' = 'EAP Auth Server Client Certificate Name Constraints'
        'msNPEAPAuthServerCertificatePolicyConstraints' = 'EAP Auth Server Certificate Policy Constraints'
        'msNPEAPAuthServerCACertificatePolicyConstraints' = 'EAP Auth Server CA Certificate Policy Constraints'
        'msNPEAPAuthServerRootCertificatePolicyConstraints' = 'EAP Auth Server Root Certificate Policy Constraints'
        'msNPEAPAuthServerClientCertificatePolicyConstraints' = 'EAP Auth Server Client Certificate Policy Constraints'
        'msNPEAPAuthServerCertificateExtendedKeyUsageOID' = 'EAP Auth Server Certificate Extended Key Usage OID'
        'msNPEAPAuthServerCACertificateExtendedKeyUsageOID' = 'EAP Auth Server CA Certificate Extended Key Usage OID'
        'msNPEAPAuthServerRootCertificateExtendedKeyUsageOID' = 'EAP Auth Server Root Certificate Extended Key Usage OID'
        'msNPEAPAuthServerClientCertificateExtendedKeyUsageOID' = 'EAP Auth Server Client Certificate Extended Key Usage OID'
        'msNPEAPAuthServerCertificateKeyUsageOID' = 'EAP Auth Server Certificate Key Usage OID'
        'msNPEAPAuthServerCACertificateKeyUsageOID' = 'EAP Auth Server CA Certificate Key Usage OID'
        'msNPEAPAuthServerRootCertificateKeyUsageOID' = 'EAP Auth Server Root Certificate Key Usage OID'
        'msNPEAPAuthServerClientCertificateKeyUsageOID' = 'EAP Auth Server Client Certificate Key Usage OID'
        'msNPEAPAuthServerCertificateSubjectAlternativeNameOID' = 'EAP Auth Server Certificate Subject Alternative Name OID'
        'msNPEAPAuthServerCACertificateSubjectAlternativeNameOID' = 'EAP Auth Server CA Certificate Subject Alternative Name OID'
        'msNPEAPAuthServerRootCertificateSubjectAlternativeNameOID' = 'EAP Auth Server Root Certificate Subject Alternative Name OID'
        'msNPEAPAuthServerClientCertificateSubjectAlternativeNameOID' = 'EAP Auth Server Client Certificate Subject Alternative Name OID'
        'msNPEAPAuthServerCertificateAuthorityKeyIdentifierOID' = 'EAP Auth Server Certificate Authority Key Identifier OID'
        'msNPEAPAuthServerCACertificateAuthorityKeyIdentifierOID' = 'EAP Auth Server CA Certificate Authority Key Identifier OID'
        'msNPEAPAuthServerRootCertificateAuthorityKeyIdentifierOID' = 'EAP Auth Server Root Certificate Authority Key Identifier OID'
        'msNPEAPAuthServerClientCertificateAuthorityKeyIdentifierOID' = 'EAP Auth Server Client Certificate Authority Key Identifier OID'
        'msNPEAPAuthServerCertificateSubjectKeyIdentifierOID' = 'EAP Auth Server Certificate Subject Key Identifier OID'
        'msNPEAPAuthServerCACertificateSubjectKeyIdentifierOID' = 'EAP Auth Server CA Certificate Subject Key Identifier OID'
        'msNPEAPAuthServerRootCertificateSubjectKeyIdentifierOID' = 'EAP Auth Server Root Certificate Subject Key Identifier OID'
        'msNPEAPAuthServerClientCertificateSubjectKeyIdentifierOID' = 'EAP Auth Server Client Certificate Subject Key Identifier OID'
        'msNPEAPAuthServerCertificateCRLDistributionPointsOID' = 'EAP Auth Server Certificate CRL Distribution Points OID'
        'msNPEAPAuthServerCACertificateCRLDistributionPointsOID' = 'EAP Auth Server CA Certificate CRL Distribution Points OID'
        'msNPEAPAuthServerRootCertificateCRLDistributionPointsOID' = 'EAP Auth Server Root Certificate CRL Distribution Points OID'
        'msNPEAPAuthServerClientCertificateCRLDistributionPointsOID' = 'EAP Auth Server Client Certificate CRL Distribution Points OID'
        'msNPEAPAuthServerCertificateAuthorityInformationAccessOID' = 'EAP Auth Server Certificate Authority Information Access OID'
        'msNPEAPAuthServerCACertificateAuthorityInformationAccessOID' = 'EAP Auth Server CA Certificate Authority Information Access OID'
        'msNPEAPAuthServerRootCertificateAuthorityInformationAccessOID' = 'EAP Auth Server Root Certificate Authority Information Access OID'
        'msNPEAPAuthServerClientCertificateAuthorityInformationAccessOID' = 'EAP Auth Server Client Certificate Authority Information Access OID'
        'msNPEAPAuthServerCertificateBasicConstraintsOID' = 'EAP Auth Server Certificate Basic Constraints OID'
        'msNPEAPAuthServerCACertificateBasicConstraintsOID' = 'EAP Auth Server CA Certificate Basic Constraints OID'
        'msNPEAPAuthServerRootCertificateBasicConstraintsOID' = 'EAP Auth Server Root Certificate Basic Constraints OID'
        'msNPEAPAuthServerClientCertificateBasicConstraintsOID' = 'EAP Auth Server Client Certificate Basic Constraints OID'
        'msNPEAPAuthServerCertificateNameConstraintsOID' = 'EAP Auth Server Certificate Name Constraints OID'
        'msNPEAPAuthServerCACertificateNameConstraintsOID' = 'EAP Auth Server CA Certificate Name Constraints OID'
        'msNPEAPAuthServerRootCertificateNameConstraintsOID' = 'EAP Auth Server Root Certificate Name Constraints OID'
        'msNPEAPAuthServerClientCertificateNameConstraintsOID' = 'EAP Auth Server Client Certificate Name Constraints OID'
        'msNPEAPAuthServerCertificatePolicyConstraintsOID' = 'EAP Auth Server Certificate Policy Constraints OID'
        'msNPEAPAuthServerCACertificatePolicyConstraintsOID' = 'EAP Auth Server CA Certificate Policy Constraints OID'
        'msNPEAPAuthServerRootCertificatePolicyConstraintsOID' = 'EAP Auth Server Root Certificate Policy Constraints OID'
        'msNPEAPAuthServerClientCertificatePolicyConstraintsOID' = 'EAP Auth Server Client Certificate Policy Constraints OID'
    }
    
    if ($translations.ContainsKey($cleanName)) {
        return $translations[$cleanName]
    }
    
    # If no translation found, try to make it more readable (only for msNP properties)
    if ($cleanName -match '^msNP') {
        return $cleanName -replace '^msNP', '' -replace '([a-z])([A-Z])', '$1 $2'
    }
    
    # For non-msNP properties, return the original property name (not cleaned)
    return $PropertyName
}

# =====================================================================
# Helpers
# =====================================================================

function Send-Syslog {
    param([Parameter(Mandatory)][string]$Message)
    if ($null -eq $Message) { $Message = "" }
    if ($Message.Length -gt $SyslogMaxLen) {
        $Message = $Message.Substring(0, $SyslogMaxLen) + " ...[truncated - see changes.txt on server for full detail]"
    }
    $UdpClient = New-Object System.Net.Sockets.UdpClient
    try {
        $EndPoint = New-Object System.Net.IPEndPoint([System.Net.IPAddress]::Parse($SyslogServer), $SyslogPort)
        $Bytes    = [System.Text.Encoding]::ASCII.GetBytes($Message)
        $UdpClient.Send($Bytes, $Bytes.Length, $EndPoint) | Out-Null
    } finally {
        $UdpClient.Close()
    }
}

function Get-ActiveUser {
    "[$((Get-Date))] Get-ActiveUser function called" | Out-File -Append -FilePath "C:\Users\Administrator\Desktop\NPS_Monitor\execution.log" -ErrorAction SilentlyContinue
    $ActiveUser = "Unknown Admin"
    try {
        # Try to get user from event logs (requires admin privileges)
        $TimeThreshold = (Get-Date).AddMinutes(-15)
        $TimeThresholdStr = $TimeThreshold.ToUniversalTime().ToString("o")
        
        try {
            $SecurityEvents = Get-WinEvent -LogName Security -FilterXPath @"
                *[System[TimeCreated[@SystemTime > '$TimeThresholdStr']]] and
                *[System[(EventID=4662 or EventID=4663 or EventID=5140)]]
"@ -ErrorAction Stop | Select-Object -First 10
            
            "[$((Get-Date))] Found $($SecurityEvents.Count) security events" | Out-File -Append -FilePath "$MonitorFolder\execution.log" -ErrorAction SilentlyContinue
            
            if ($SecurityEvents) {
                foreach ($Event in $SecurityEvents) {
                    $EventData = $Event.Message
                    "[$((Get-Date))] Checking event: $($EventData.Substring(0, [Math]::Min(200, $EventData.Length)))" | Out-File -Append -FilePath "$MonitorFolder\execution.log" -ErrorAction SilentlyContinue
                    if ($EventData -match "IAS" -or $EventData -match "NPS" -or $EventData -match "NetworkPolicy") {
                        if ($EventData -match "Account Name:\s*(\S+)") {
                            $ActiveUser = $Matches[1]
                            "[$((Get-Date))] Found user from event log: $ActiveUser" | Out-File -Append -FilePath "$MonitorFolder\execution.log" -ErrorAction SilentlyContinue
                            break
                        }
                    }
                }
            }
        } catch {
            "[$((Get-Date))] Event log access failed: $_" | Out-File -Append -FilePath "$MonitorFolder\execution.log" -ErrorAction SilentlyContinue
        }
        
        # Fallback to current logged-in user
        if ($ActiveUser -eq "Unknown Admin") {
            $QUserOutput = quser 2>$null
            "[$((Get-Date))] quser output: $QUserOutput" | Out-File -Append -FilePath "$MonitorFolder\execution.log" -ErrorAction SilentlyContinue
            
            $users = @()
            # Split quser output by newlines to get individual user lines
            $lines = $QUserOutput -split "`r`n"
            foreach ($line in $lines) {
                # Accept both Active and Disc (disconnected) users
                if ($line -and ($line -match "Active" -or $line -match "Disc")) {
                    $clean = ($line.Trim() -replace '^>', '')
                    # Split by whitespace
                    $parts = -split $clean
                    if ($parts.Count -gt 0 -and $parts[0] -and $parts[0] -ne "USERNAME") {
                        $username = $parts[0]
                        # The last 3 columns should be: IDLE TIME, DATE, TIME
                        # We need the last 2 columns (DATE and TIME)
                        if ($parts.Count -ge 2) {
                            # Try to find the date pattern (MM/DD/YYYY) in the last few columns
                            $logonDate = $null
                            $logonTime = $null
                            for ($i = $parts.Count - 1; $i -ge 0; $i--) {
                                if ($parts[$i] -match '^\d+/\d+/\d+$') {
                                    $logonDate = $parts[$i]
                                    if ($i + 1 -lt $parts.Count) {
                                        $logonTime = $parts[$i + 1]
                                    }
                                    break
                                }
                            }
                            if ($logonDate -and $logonTime) {
                                $logonDateTime = "$logonDate $logonTime"
                                try {
                                    $logonObj = [DateTime]::Parse($logonDateTime)
                                    $users += [PSCustomObject]@{Username = $username; LogonTime = $logonObj}
                                    "[$((Get-Date))] Parsed user: $username with logon: $logonDateTime" | Out-File -Append -FilePath "$MonitorFolder\execution.log" -ErrorAction SilentlyContinue
                                } catch {
                                    $users += [PSCustomObject]@{Username = $username; LogonTime = Get-Date}
                                    "[$((Get-Date))] Failed to parse logon time for: $username, using current time" | Out-File -Append -FilePath "$MonitorFolder\execution.log" -ErrorAction SilentlyContinue
                                }
                            } else {
                                # Fallback: use last 2 columns
                                $logonDateTime = "$($parts[-2]) $($parts[-1])"
                                try {
                                    $logonObj = [DateTime]::Parse($logonDateTime)
                                    $users += [PSCustomObject]@{Username = $username; LogonTime = $logonObj}
                                    "[$((Get-Date))] Parsed user (fallback): $username with logon: $logonDateTime" | Out-File -Append -FilePath "$MonitorFolder\execution.log" -ErrorAction SilentlyContinue
                                } catch {
                                    $users += [PSCustomObject]@{Username = $username; LogonTime = Get-Date}
                                }
                            }
                        } else {
                            $users += [PSCustomObject]@{Username = $username; LogonTime = Get-Date}
                        }
                    }
                }
            }
            
            # Sort by logon time descending (most recent first)
            if ($users.Count -gt 0) {
                $users = $users | Sort-Object -Property LogonTime -Descending
                $ActiveUser = $users[0].Username
                "[$((Get-Date))] Found most recent user from quser: $ActiveUser (logon: $($users[0].LogonTime))" | Out-File -Append -FilePath "$MonitorFolder\execution.log" -ErrorAction SilentlyContinue
            }
        }
        
        if ($ActiveUser -eq "Unknown Admin") {
            $cim = (Get-CimInstance Win32_ComputerSystem -ErrorAction SilentlyContinue).UserName
            "[$((Get-Date))] CIM username: $cim" | Out-File -Append -FilePath "$MonitorFolder\execution.log" -ErrorAction SilentlyContinue
            if ($cim) { $ActiveUser = ($cim -split '\\')[-1] }
        }
        
        "[$((Get-Date))] Final user: $ActiveUser" | Out-File -Append -FilePath "$MonitorFolder\execution.log" -ErrorAction SilentlyContinue
    } catch {
        "[$((Get-Date))] Get-ActiveUser error: $_" | Out-File -Append -FilePath "$MonitorFolder\execution.log" -ErrorAction SilentlyContinue
        $ActiveUser = "Interactive Admin"
    }
    return $ActiveUser
}

function Resolve-SID {
    param([string]$SID)
    if ([string]::IsNullOrWhiteSpace($SID)) { return $SID }
    try {
        if ($SID -match 'S-1-5-21-\d+-\d+-\d+-\d+') {
            $sidObj = [System.Security.Principal.SecurityIdentifier]::new($SID)
            $account = $sidObj.Translate([System.Security.Principal.NTAccount])
            return $account.Value
        }
    } catch {
        # Return SID if resolution fails
        return $SID
    }
    return $SID
}

function Format-Value {
    param($Val)
    if ($null -eq $Val) { return "<none>" }
    $s = [string]$Val
    
    # Resolve SIDs to group names - handle multiple formats
    if ($s -match 'S-1-5-21-\d+-\d+-\d+-\d+') {
        $sidMatch = [regex]::Match($s, 'S-1-5-21-\d+-\d+-\d+-\d+')
        if ($sidMatch.Success) {
            $sid = $sidMatch.Value
            $groupName = Resolve-SID $sid
            if ($groupName -ne $sid) {
                # Only replace if resolution was successful
                $s = $s -replace [regex]::Escape($sid), $groupName
            }
            $s = $s -replace 'USERNTGROUPS\(', '' -replace '\)', ''
        }
    }
    
    if ($s.Length -gt $ValueMaxLen) { return $s.Substring(0, $ValueMaxLen) + "...[truncated]" }
    return $s
}

function Get-NodeKey {
    param($Node)
    if ($null -eq $Node) { return $null }
    return $Node.LocalName
}

function Get-DisplayName {
    param($Node)
    if ($null -eq $Node) { return "<unknown>" }
    if ($Node.Attributes) {
        foreach ($a in @('name', 'Name')) {
            if ($Node.Attributes[$a] -and $Node.Attributes[$a].Value) { return $Node.Attributes[$a].Value }
        }
    }
    return $Node.LocalName
}

function Get-PolicySequence {
    param($Node)
    if ($null -eq $Node) { return $null }
    $props = $Node.SelectSingleNode('Properties')
    if (-not $props) { return $null }
    $seqNode = $props.SelectSingleNode('msNPSequence')
    if ($seqNode -and $seqNode.InnerText) { return $seqNode.InnerText }
    return $null
}

# Recursively walks two matched nodes. Emits structured objects:
#   @{Kind='Text'; Value=<sentence>}                     - a ready sentence
#   @{Kind='Added'/'Removed'; DisplayName=; Sequence=; Node=}  - needs pairing
function Get-NpsChanges {
    param($OldNode, $NewNode, [string]$Label)

    if ($null -eq $OldNode -and $null -eq $NewNode) { return }

    # ---- Properties: this node's own settings ----
    $oldPropsWrap = if ($OldNode) { $OldNode.SelectSingleNode('Properties') } else { $null }
    $newPropsWrap = if ($NewNode) { $NewNode.SelectSingleNode('Properties') } else { $null }

    $oldPropList = @()
    $newPropList = @()
    if ($oldPropsWrap) { $oldPropList = @($oldPropsWrap.ChildNodes | Where-Object { $_.NodeType -eq 'Element' }) }
    if ($newPropsWrap) { $newPropList = @($newPropsWrap.ChildNodes | Where-Object { $_.NodeType -eq 'Element' }) }

    $propNames = @($oldPropList.LocalName + $newPropList.LocalName | Select-Object -Unique)

    foreach ($pname in $propNames) {
        $oldVals = @($oldPropList | Where-Object { $_.LocalName -eq $pname } | ForEach-Object { $_.InnerText })
        $newVals = @($newPropList | Where-Object { $_.LocalName -eq $pname } | ForEach-Object { $_.InnerText })

        if ($oldVals.Count -le 1 -and $newVals.Count -le 1) {
            $oldVal = if ($oldVals.Count -eq 1) { $oldVals[0] } else { $null }
            $newVal = if ($newVals.Count -eq 1) { $newVals[0] } else { $null }
            if ($oldVal -ne $newVal) {
                $translatedName = Translate-PropertyName $pname
                if ($pname -eq 'Policy_Enabled') {
                    if ($newVal -eq '1') { Write-Output ([PSCustomObject]@{Kind='Text'; Value="$Label enabled"}) }
                    elseif ($newVal -eq '0') { Write-Output ([PSCustomObject]@{Kind='Text'; Value="$Label disabled"}) }
                    else { Write-Output ([PSCustomObject]@{Kind='Text'; Value="$Label`: Policy_Enabled changed from '$(Format-Value $oldVal)' to '$(Format-Value $newVal)'"}) }
                } elseif ($pname -eq 'msNPSequence') {
                    Write-Output ([PSCustomObject]@{Kind='Text'; Value="$Label`: processing order changed from $(Format-Value $oldVal) to $(Format-Value $newVal)"})
                } elseif ($null -eq $oldVal) {
                    Write-Output ([PSCustomObject]@{Kind='Text'; Value="$Label`: $translatedName added ('$(Format-Value $newVal)')"})
                } elseif ($null -eq $newVal) {
                    Write-Output ([PSCustomObject]@{Kind='Text'; Value="$Label`: $translatedName removed (was '$(Format-Value $oldVal)')"})
                } else {
                    Write-Output ([PSCustomObject]@{Kind='Text'; Value="$Label`: $translatedName changed from '$(Format-Value $oldVal)' to '$(Format-Value $newVal)'"})
                }
            }
        } else {
            # Multi-value property handling
            $oldSet = [System.Collections.Generic.HashSet[string]]::new([string[]]$oldVals)
            $newSet = [System.Collections.Generic.HashSet[string]]::new([string[]]$newVals)
            $translatedName = Translate-PropertyName $pname
            
            # If both have exactly 1 value, treat as a change instead of add/remove
            if ($oldVals.Count -eq 1 -and $newVals.Count -eq 1) {
                $oldVal = $oldVals[0]
                $newVal = $newVals[0]
                if ($oldVal -ne $newVal) {
                    Write-Output ([PSCustomObject]@{Kind='Text'; Value="$Label`: $translatedName changed from '$(Format-Value $oldVal)' to '$(Format-Value $newVal)'"})
                }
            } else {
                # Standard multi-value add/remove handling
                foreach ($v in $newVals) {
                    if (-not $oldSet.Contains($v)) { Write-Output ([PSCustomObject]@{Kind='Text'; Value="$Label`: $translatedName added ('$(Format-Value $v)')"}) }
                }
                foreach ($v in $oldVals) {
                    if (-not $newSet.Contains($v)) { Write-Output ([PSCustomObject]@{Kind='Text'; Value="$Label`: $translatedName removed (was '$(Format-Value $v)')"}) }
                }
            }
        }
    }

    # ---- Children: nested named sub-objects ----
    $oldKidsWrap = if ($OldNode) { $OldNode.SelectSingleNode('Children') } else { $null }
    $newKidsWrap = if ($NewNode) { $NewNode.SelectSingleNode('Children') } else { $null }

    $oldKidList = @()
    $newKidList = @()
    if ($oldKidsWrap) { $oldKidList = @($oldKidsWrap.ChildNodes | Where-Object { $_.NodeType -eq 'Element' }) }
    if ($newKidsWrap) { $newKidList = @($newKidsWrap.ChildNodes | Where-Object { $_.NodeType -eq 'Element' }) }

    $oldMap = @{}
    foreach ($k in $oldKidList) { $key = Get-NodeKey $k; if ($key) { $oldMap[$key] = $k } }
    $newMap = @{}
    foreach ($k in $newKidList) { $key = Get-NodeKey $k; if ($key) { $newMap[$key] = $k } }

    foreach ($key in $newMap.Keys) {
        if (-not $oldMap.ContainsKey($key)) {
            $disp = Get-DisplayName $newMap[$key]
            $seq  = Get-PolicySequence $newMap[$key]
            Write-Output ([PSCustomObject]@{Kind='Added'; DisplayName=$disp; Sequence=$seq; Node=$newMap[$key]})
        }
    }
    foreach ($key in $oldMap.Keys) {
        if (-not $newMap.ContainsKey($key)) {
            $disp = Get-DisplayName $oldMap[$key]
            $seq  = Get-PolicySequence $oldMap[$key]
            Write-Output ([PSCustomObject]@{Kind='Removed'; DisplayName=$disp; Sequence=$seq; Node=$oldMap[$key]})
        } else {
            $newDisp = Get-DisplayName $newMap[$key]
            $sub = @(Get-NpsChanges -OldNode $oldMap[$key] -NewNode $newMap[$key] -Label "'$newDisp'")
            foreach ($s in $sub) { Write-Output $s }
        }
    }
}

# =====================================================================
# Main
# =====================================================================

try {
    if (-not (Test-Path $MonitorFolder)) {
        New-Item -ItemType Directory -Path $MonitorFolder -Force | Out-Null
    }

    # Log script start for debugging
    "[$((Get-Date))] Script started" | Out-File -Append -FilePath "$MonitorFolder\execution.log"

    Start-Sleep -Seconds 60

    Import-Module NetworkPolicyServer -ErrorAction SilentlyContinue
    if (Get-Command "Export-NpsConfiguration" -ErrorAction SilentlyContinue) {
        Export-NpsConfiguration -Path $NewConfigFile
        "[$((Get-Date))] NPS config exported via Export-NpsConfiguration" | Out-File -Append -FilePath "$MonitorFolder\execution.log"
    } else {
        netsh nps export filename="$NewConfigFile" exportPSK=YES | Out-Null
        "[$((Get-Date))] NPS config exported via netsh" | Out-File -Append -FilePath "$MonitorFolder\execution.log"
    }

    if (-not (Test-Path $BaselineFile)) {
        Move-Item $NewConfigFile $BaselineFile -Force
        Send-Syslog "NPS_BASELINE_INITIALIZED | Status: Baseline configuration file was missing. A new baseline.xml has been automatically generated."
        exit
    }

    $OldRaw = [System.IO.File]::ReadAllText($BaselineFile)
    $NewRaw = [System.IO.File]::ReadAllText($NewConfigFile)

    [xml]$OldXml = $OldRaw
    [xml]$NewXml = $NewRaw

    if ($null -eq $OldXml.DocumentElement -or $null -eq $NewXml.DocumentElement) {
        throw "One of the export files did not parse to a valid XML document. BaselineFile length: $($OldRaw.Length), NewConfigFile length: $($NewRaw.Length)"
    }

    $RawEvents = @(
        try {
            Get-NpsChanges -OldNode $OldXml.DocumentElement -NewNode $NewXml.DocumentElement -Label "Root"
        } catch {
            "[$((Get-Date))] Comparison failed: $_" | Out-File -Append -FilePath $ErrorLog
            [PSCustomObject]@{Kind='Text'; Value='comparison error (see error.log)'}
        }
    )

    $textEvents    = @($RawEvents | Where-Object { $_.Kind -eq 'Text' })
    $addedEvents   = @($RawEvents | Where-Object { $_.Kind -eq 'Added' })
    $removedEvents = @($RawEvents | Where-Object { $_.Kind -eq 'Removed' })

    $finalMessages = New-Object System.Collections.Generic.List[string]
    $usedAdded     = New-Object System.Collections.Generic.HashSet[int]
    $usedRemoved   = New-Object System.Collections.Generic.HashSet[int]
    $renameMap     = @{}

    # Pass 1: pair Removed/Added NetworkPolicy entries by matching
    # processing-order (msNPSequence) - this is what detects a rename.
    for ($i = 0; $i -lt $removedEvents.Count; $i++) {
        if ($usedRemoved.Contains($i)) { continue }
        $r = $removedEvents[$i]
        if ($null -eq $r.Sequence) { continue }
        for ($j = 0; $j -lt $addedEvents.Count; $j++) {
            if ($usedAdded.Contains($j)) { continue }
            $a = $addedEvents[$j]
            if ($null -ne $a.Sequence -and $a.Sequence -eq $r.Sequence) {
                $finalMessages.Add("Renamed policy: $($r.DisplayName) to $($a.DisplayName)")
                $renameMap[$r.DisplayName] = $a.DisplayName
                $sub = @(Get-NpsChanges -OldNode $r.Node -NewNode $a.Node -Label "'$($a.DisplayName)'")
                foreach ($s in $sub) { if ($s.Kind -eq 'Text') { $finalMessages.Add($s.Value) } }
                $usedRemoved.Add($i) | Out-Null
                $usedAdded.Add($j) | Out-Null
                break
            }
        }
    }

    # Pass 2: mirror the same rename onto the RadiusProfiles-side pair
    # (which has no Sequence, so match by the display-name mapping just found).
    # Only do this if we actually detected a rename in Pass 1
    if ($renameMap.Count -gt 0) {
        for ($i = 0; $i -lt $removedEvents.Count; $i++) {
            if ($usedRemoved.Contains($i)) { continue }
            $r = $removedEvents[$i]
            if (-not $renameMap.ContainsKey($r.DisplayName)) { continue }
            $expectedNewName = $renameMap[$r.DisplayName]
            for ($j = 0; $j -lt $addedEvents.Count; $j++) {
                if ($usedAdded.Contains($j)) { continue }
                $a = $addedEvents[$j]
                if ($a.DisplayName -eq $expectedNewName) {
                    $sub = @(Get-NpsChanges -OldNode $r.Node -NewNode $a.Node -Label "'$($a.DisplayName)'")
                    foreach ($s in $sub) { if ($s.Kind -eq 'Text') { $finalMessages.Add($s.Value) } }
                    $usedRemoved.Add($i) | Out-Null
                    $usedAdded.Add($j) | Out-Null
                    break
                }
            }
        }
    }

    # Pass 3: whatever's left is a genuine add/remove.
    for ($i = 0; $i -lt $removedEvents.Count; $i++) {
        if (-not $usedRemoved.Contains($i)) { $finalMessages.Add("Removed policy: $($removedEvents[$i].DisplayName)") }
    }
    for ($j = 0; $j -lt $addedEvents.Count; $j++) {
        if (-not $usedAdded.Contains($j)) { $finalMessages.Add("Added policy: $($addedEvents[$j].DisplayName)") }
    }

    foreach ($t in $textEvents) { $finalMessages.Add($t.Value) }

    # Same policy touches two sections (Radiusprofiles + networkpolicy);
    # a plain add/remove can still produce identical text from each side -
    # collapse those duplicates here.
    $Changes = @($finalMessages | Select-Object -Unique)

    if ($Changes.Count -gt 0) {
        $ActiveUser = Get-ActiveUser
        $Timestamp  = Get-Date

        # Format log entries as requested
        $currentPolicy = $null
        Add-Content -Path $ChangesLog -Value "User: $ActiveUser" -Encoding UTF8
        foreach ($c in $Changes) {
            # Check if this is a policy-level change (rename, add, remove)
            if ($c -match "^(Renamed|Added|Removed) policy:\s*(.+)$") {
                $action = $Matches[1]
                $policyName = $Matches[2].Trim()
                if ($action -eq "Renamed" -and $policyName -match "^(.+?)\s+to\s+(.+)$") {
                    $oldName = $Matches[1].Trim()
                    $newName = $Matches[2].Trim()
                    Add-Content -Path $ChangesLog -Value "Renamed policy: $oldName to $newName" -Encoding UTF8
                    $currentPolicy = $newName
                } else {
                    Add-Content -Path $ChangesLog -Value "$action policy: $policyName" -Encoding UTF8
                    $currentPolicy = $policyName
                }
            } elseif ($c -match "^'([^']+)':\s*(.+)$") {
                # This is a property change within a policy
                $policyName = $Matches[1].Trim()
                $changeText = $Matches[2].Trim()
                # Remove weird spacing from change text
                $changeText = $changeText -replace '\s+', ' '
                # Fix spacing between letters in property names
                $changeText = $changeText -replace '([A-Za-z])\s+([A-Za-z])', '$1$2'
                # Fix missing space between property name and action word
                $changeText = $changeText -replace '([A-Za-z0-9]+)(added|removed|changed)', '$1 $2'
                # Fix "Constraint" → "Windows Group Constraint"
                $changeText = $changeText -replace ":\s*Constraint\s+added", ': Windows Group Constraint added'
                $changeText = $changeText -replace ":\s*Constraint\s+removed", ': Windows Group Constraint removed'
                $changeText = $changeText -replace ":\s*Constraint\s+changed", ': Windows Group Constraint changed'
                # Skip numeric-only policy names (likely internal IDs)
                if ($policyName -match '^\d+$') {
                    Add-Content -Path $ChangesLog -Value $changeText -Encoding UTF8
                } elseif ($policyName -ne "Root") {
                    $currentPolicy = $policyName
                    Add-Content -Path $ChangesLog -Value "Changed in policy: $policyName" -Encoding UTF8
                    Add-Content -Path $ChangesLog -Value $changeText -Encoding UTF8
                } else {
                    Add-Content -Path $ChangesLog -Value $changeText -Encoding UTF8
                }
            } else {
                # Generic change message
                if ($currentPolicy) {
                    Add-Content -Path $ChangesLog -Value "Changed in policy: $currentPolicy" -Encoding UTF8
                }
                Add-Content -Path $ChangesLog -Value $c -Encoding UTF8
            }
        }
        Add-Content -Path $ChangesLog -Value "" -Encoding UTF8

        # Send syslog with improved format - use pipes for compatibility
        $CleanChanges = $Changes | ForEach-Object {
            $cleaned = $_
            # Fix spacing issues:
            # 1. Fix "Renamedpolicy" → "Renamed policy"
            $cleaned = $cleaned -replace 'Renamedpolicy', 'Renamed policy' -replace 'Addedpolicy', 'Added policy' -replace 'Removedpolicy', 'Removed policy'
            # 2. Fix "msRADIUSAnyVSAadded" → "msRADIUSAnyVSA added"
            $cleaned = $cleaned -replace '([A-Za-z0-9]+)(added|removed|changed)', '$1 $2'
            # 3. Fix spacing between letters in property names (e.g., "C on st ra in t" → "Constraint")
            $cleaned = $cleaned -replace '([A-Za-z])\s+([A-Za-z])', '$1$2'
            # 4. Fix "Constraint" → "Windows Group Constraint"
            $cleaned = $cleaned -replace ":\s*Constraint\s+added", ': Windows Group Constraint added'
            $cleaned = $cleaned -replace ":\s*Constraint\s+removed", ': Windows Group Constraint removed'
            $cleaned = $cleaned -replace ":\s*Constraint\s+changed", ': Windows Group Constraint changed'
            $cleaned
        }
        $CombinedMessage = "NPS_CONFIG_MODIFIED | User: $ActiveUser | Timestamp: $Timestamp | " + ($CleanChanges -join " | ")
        Send-Syslog $CombinedMessage
    }

    if (Test-Path $BaselineFile) {
        Remove-Item $BaselineFile -Force
    }
    Move-Item $NewConfigFile $BaselineFile -Force

} catch {
    "[$((Get-Date))] ERROR: $_" | Out-File -Append -FilePath $ErrorLog
}
