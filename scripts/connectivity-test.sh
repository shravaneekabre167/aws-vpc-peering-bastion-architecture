
#!/bin/bash

# Project: Secure Multi-VPC Architecture
# Purpose: Verify private connectivity across AWS VPC Peering
# Execution: Run this script from App-A

set -euo pipefail

TARGET_IP="${1:-10.20.1.26}"
PACKET_COUNT=4

echo "========================================"
echo " AWS VPC Peering Connectivity Test"
echo "========================================"

echo "Source Host: $(hostname)"
echo "Target IP: $TARGET_IP"
echo "Test Time: $(date)"
echo "----------------------------------------"

echo "Checking connectivity to App-B..."

if ping -c "$PACKET_COUNT" -W 3 "$TARGET_IP"; then
    echo "----------------------------------------"
    echo "[SUCCESS] App-B is reachable."
    echo "VPC Peering connectivity test passed."
else
    echo "----------------------------------------"
    echo "[FAILED] App-B is unreachable."
    echo "Check the following configurations:"
    echo "1. VPC Peering connection status"
    echo "2. Route table entries"
    echo "3. Security group ICMP rules"
    echo "4. Network ACL configuration"
    echo "5. EC2 instance status"
    exit 1
fi

echo "========================================"
echo " Connectivity Test Completed"
echo "========================================"
