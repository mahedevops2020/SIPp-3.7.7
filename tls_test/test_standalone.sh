#!/bin/bash
# Standalone test script that downloads and builds SIPp if needed

set -e

echo "=========================================="
echo "SIPp TLS Test - Standalone Version"
echo "=========================================="
echo ""

# Check if we're in the right directory
if [ ! -d "scenarios" ] || [ ! -d "certs" ]; then
    echo "ERROR: Please run this script from the tls_test directory"
    exit 1
fi

# Check if SIPp is available
if command -v sipp &> /dev/null; then
    SIPP_BIN="sipp"
    echo "✓ Found system SIPp"
elif [ -f "/workspace/sipp_build/sipp-3.7.7/build/sipp" ]; then
    SIPP_BIN="/workspace/sipp_build/sipp-3.7.7/build/sipp"
    echo "✓ Found SIPp at $SIPP_BIN"
else
    echo "Building SIPp from source..."
    cd ..
    
    # Download SIPp source if not present
    if [ ! -f "sipp-3.7.7.tar.gz" ]; then
        echo "Downloading SIPp 3.7.7..."
        curl -L -o sipp-3.7.7.tar.gz https://github.com/SIPp/sipp/releases/download/v3.7.7/sipp-3.7.7.tar.gz
    fi
    
    # Extract if not already extracted
    if [ ! -d "sipp-3.7.7" ]; then
        echo "Extracting..."
        tar -xzf sipp-3.7.7.tar.gz
    fi
    
    # Build
    cd sipp-3.7.7
    mkdir -p build
    cd build
    cmake .. -DUSE_SSL=1 -DUSE_PCAP=1 -DUSE_GSL=0
    make -j$(nproc)
    
    SIPP_BIN="$(pwd)/sipp"
    cd ../../tls_test
    echo "✓ Built SIPp at $SIPP_BIN"
fi

# Verify TLS support
if ! $SIPP_BIN -v 2>&1 | grep -qi "TLS\|OpenSSL"; then
    echo "ERROR: SIPp does not have TLS support!"
    exit 1
fi

echo "✓ TLS support confirmed"
echo ""

# Run the test
echo "Starting UAS (server) in background..."
$SIPP_BIN \
    -sf scenarios/uas_tls.xml \
    -t t1 \
    -p 5061 \
    -i 127.0.0.1 \
    -tls_cert certs/server-cert.pem \
    -tls_key certs/server-key.pem \
    -tls_ca certs/ca-cert.pem \
    -bg \
    -trace_msg \
    -message_file uas_messages.log \
    -error_file uas_errors.log &

UAS_PID=$!
sleep 2

echo "✓ UAS started (PID: $UAS_PID)"
echo ""
echo "Starting UAC (client) - making 5 calls..."

if $SIPP_BIN \
    -sf scenarios/uac_tls.xml \
    -t t1 \
    -p 5062 \
    -i 127.0.0.1 \
    -s service \
    127.0.0.1:5061 \
    -tls_cert certs/client-cert.pem \
    -tls_key certs/client-key.pem \
    -tls_ca certs/ca-cert.pem \
    -m 5 \
    -r 1 \
    -trace_msg \
    -message_file uac_messages.log \
    -error_file uac_errors.log; then
    
    echo ""
    echo "=========================================="
    echo "✓ Test completed successfully!"
    echo "=========================================="
    echo ""
    echo "Log files:"
    echo "  - uac_messages.log"
    echo "  - uas_messages.log"
else
    echo ""
    echo "=========================================="
    echo "✗ Test failed!"
    echo "=========================================="
fi

# Stop UAS
kill $UAS_PID 2>/dev/null || true
wait $UAS_PID 2>/dev/null || true
