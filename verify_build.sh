#!/bin/bash
# Verification script to test the SIPp build script in a Linux environment

set -e  # Exit on error

echo "=========================================="
echo "SIPp Build Script Verification"
echo "=========================================="
echo ""

# Display system information
echo "[INFO] System Information:"
echo "  OS: $(cat /etc/os-release | grep PRETTY_NAME | cut -d'"' -f2)"
echo "  Python: $(python3 --version)"
echo "  CMake: $(cmake --version | head -n1)"
echo "  GCC: $(g++ --version | head -n1)"
echo ""

# Run the build script non-interactively
echo "[INFO] Running build_sipp.py..."
echo ""

# Modify the script to auto-install dependencies and skip interactive prompts
python3 - << 'PYTHON_SCRIPT'
import sys
import os

# Read the original script
with open('build_sipp.py', 'r') as f:
    content = f.read()

# Modify to auto-accept dependency installation
content = content.replace(
    'response = input("Would you like to install them now? (y/n): ")',
    'response = "y"  # Auto-accept for verification'
)

# Modify to skip installation prompt
content = content.replace(
    'response = input("\\nWould you like to install to /usr/local/bin? (y/n): ")',
    'response = "n"  # Skip installation for verification'
)

# Write modified script
with open('build_sipp_auto.py', 'w') as f:
    f.write(content)

print("[INFO] Created automated version of build script")
PYTHON_SCRIPT

# Make it executable
chmod +x build_sipp_auto.py

# Run the automated build script
echo "[INFO] Starting automated build process..."
python3 build_sipp_auto.py

echo ""
echo "=========================================="
echo "Verification Complete"
echo "=========================================="
echo ""

# Find the built binary
SIPP_BINARY=$(find sipp_build -name "sipp" -type f -executable 2>/dev/null | head -n1)

if [ -z "$SIPP_BINARY" ]; then
    echo "[ERROR] SIPp binary not found!"
    exit 1
fi

echo "[SUCCESS] SIPp binary found at: $SIPP_BINARY"
echo ""

# Display detailed version information
echo "[INFO] SIPp Version and Features:"
echo "---"
$SIPP_BINARY -v
echo "---"
echo ""

# Check for TLS support
if $SIPP_BINARY -v | grep -qi "TLS\|OpenSSL"; then
    echo "[SUCCESS] ✓ TLS support is ENABLED"
else
    echo "[WARNING] ✗ TLS support may not be enabled"
fi

# Check for PCAP support
if $SIPP_BINARY -v | grep -qi "PCAP"; then
    echo "[SUCCESS] ✓ PCAP support is ENABLED"
else
    echo "[WARNING] ✗ PCAP support may not be enabled"
fi

echo ""
echo "[INFO] Build verification completed successfully!"
echo ""
echo "To use SIPp, run:"
echo "  $SIPP_BINARY -h"
