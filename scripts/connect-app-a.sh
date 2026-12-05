
#!/bin/bash

# Project: Secure Multi-VPC Architecture
# Purpose: Automate secure SSH access to App-A
# Execution: Run from the Bastion Host

set -euo pipefail

INSTANCE_ID="${1:?Usage: bash connect-app-a.sh INSTANCE_ID}"
PRIVATE_IP="10.10.2.10"
REGION="us-east-1"
AZ="us-east-1a"
OS_USER="ec2-user"

KEY_DIR=$(mktemp -d)
KEY_PATH="$KEY_DIR/ewb-temp-key"

# Remove temporary keys when the script exits
cleanup() {
    rm -f "$KEY_PATH" "$KEY_PATH.pub"
    rmdir "$KEY_DIR"
    echo "[INFO] Temporary SSH keys removed."
}

trap cleanup EXIT

echo "========================================"
echo " Secure SSH Connection to App-A"
echo "========================================"

# Verify AWS credentials
echo "[INFO] Checking AWS credentials..."

aws sts get-caller-identity \
    --region "$REGION" > /dev/null

# Generate temporary SSH key
echo "[INFO] Generating temporary SSH key..."

ssh-keygen -q -t rsa -b 2048 \
    -f "$KEY_PATH" -N ""

# Send public key to App-A
echo "[INFO] Sending public key to App-A..."

SUCCESS=$(aws ec2-instance-connect send-ssh-public-key \
    --instance-id "$INSTANCE_ID" \
    --availability-zone "$AZ" \
    --instance-os-user "$OS_USER" \
    --ssh-public-key "file://$KEY_PATH.pub" \
    --region "$REGION" \
    --query Success \
    --output text)

if [[ "$SUCCESS" != "True" ]]; then
    echo "[ERROR] Failed to send public key."
    exit 1
fi

# Establish SSH connection
echo "[INFO] Connecting to App-A..."

ssh -o IdentitiesOnly=yes \
    -o ConnectTimeout=10 \
    -i "$KEY_PATH" \
    "$OS_USER@$PRIVATE_IP"
