
#!/bin/bash

# Project: Secure Multi-VPC Architecture
# Purpose: Diagnose SSH and network connectivity issues
# Execution: Run from the Bastion Host

set -uo pipefail

TARGET_IP="${1:-10.10.2.10}"
SSH_PORT=22

echo "========================================"
echo " AWS SSH Troubleshooting Tool"
echo "========================================"

echo "Hostname: $(hostname)"
echo "Date: $(date)"
echo "Target IP: $TARGET_IP"

# Check SSH service
echo ""
echo "[1] Checking SSH service..."

if systemctl is-active --quiet sshd; then
    echo "[SUCCESS] SSH service is running."
else
    echo "[WARNING] SSH service is not running."
fi

# Check local SSH listening port
echo ""
echo "[2] Checking local port 22..."

if ss -lnt | grep -E ':22[[:space:]]'; then
    echo "[SUCCESS] Port 22 is listening."
else
    echo "[WARNING] Port 22 is not listening."
fi

# Display network interfaces
echo ""
echo "[3] Checking network interfaces..."

ip -br addr

# Display routing information
echo ""
echo "[4] Checking routing table..."

ip route

# Test ICMP connectivity
echo ""
echo "[5] Testing target connectivity..."

if ping -c 4 -W 3 "$TARGET_IP"; then
    echo "[SUCCESS] Target responds to ping."
else
    echo "[WARNING] No ICMP response."
fi

# Test remote SSH port
echo ""
echo "[6] Testing remote SSH port..."

if timeout 5 bash -c \
    'echo > /dev/tcp/$1/$2' \
    _ "$TARGET_IP" "$SSH_PORT" 2>/dev/null; then

    echo "[SUCCESS] Remote SSH port is reachable."
else
    echo "[WARNING] Remote SSH port is unreachable."
fi

echo ""
echo "========================================"
echo " Troubleshooting Completed"
echo "========================================"

echo "If connectivity fails, verify:"
echo "1. EC2 instance status"
echo "2. Security group rules"
echo "3. Route table configuration"
echo "4. Network ACL rules"
echo "5. SSH service on the target instance"
