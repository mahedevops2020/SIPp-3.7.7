#!/bin/bash
# SIPp TLS Test Runner Script
# This script runs SIPp tests with TLS support

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
SIPP_BIN="${SIPP_BIN:-sipp}"  # Use environment variable or default to 'sipp'
CERT_DIR="certs"
SCENARIO_DIR="scenarios"
SERVER_IP="127.0.0.1"
SERVER_PORT="5061"
CLIENT_PORT="5062"

# Function to print colored messages
print_msg() {
    local color=$1
    shift
    echo -e "${color}$@${NC}"
}

# Function to check if SIPp is available
check_sipp() {
    if ! command -v "$SIPP_BIN" &> /dev/null; then
        print_msg "$RED" "ERROR: SIPp not found!"
        print_msg "$YELLOW" "Please ensure SIPp is installed and in your PATH, or set SIPP_BIN environment variable"
        print_msg "$YELLOW" "Example: export SIPP_BIN=/path/to/sipp"
        exit 1
    fi
    
    # Check if SIPp has TLS support
    if ! "$SIPP_BIN" -v 2>&1 | grep -qi "TLS\|OpenSSL"; then
        print_msg "$RED" "ERROR: SIPp does not have TLS support!"
        print_msg "$YELLOW" "Please compile SIPp with TLS support using build_sipp.py"
        exit 1
    fi
    
    print_msg "$GREEN" "✓ SIPp found: $SIPP_BIN"
    print_msg "$GREEN" "✓ TLS support: ENABLED"
}

# Function to check certificates
check_certs() {
    if [ ! -d "$CERT_DIR" ] || [ ! -f "$CERT_DIR/ca-cert.pem" ]; then
        print_msg "$YELLOW" "Certificates not found. Generating..."
        chmod +x generate_certs.sh
        ./generate_certs.sh
    else
        print_msg "$GREEN" "✓ Certificates found in $CERT_DIR/"
    fi
}

# Function to run UAS (server)
run_uas() {
    print_msg "$BLUE" "=========================================="
    print_msg "$BLUE" "Starting SIPp UAS (Server) with TLS"
    print_msg "$BLUE" "=========================================="
    print_msg "$YELLOW" "Server listening on: $SERVER_IP:$SERVER_PORT"
    print_msg "$YELLOW" "Waiting for calls... (Press 'q' to quit)"
    print_msg "$BLUE" "==========================================" 
    echo ""
    
    "$SIPP_BIN" \
        -sf "$SCENARIO_DIR/uas_tls.xml" \
        -t t1 \
        -p "$SERVER_PORT" \
        -i "$SERVER_IP" \
        -tls_cert "$CERT_DIR/server-cert.pem" \
        -tls_key "$CERT_DIR/server-key.pem" \
        -tls_ca "$CERT_DIR/ca-cert.pem" \
        -trace_msg \
        -trace_err \
        -message_file uas_messages.log \
        -error_file uas_errors.log \
        -max_socket 1000 \
        -recv_timeout 10000 \
        -timeout 3600s \
        -trace_screen
}

# Function to run UAC (client)
run_uac() {
    local call_count=${1:-1}
    local call_rate=${2:-1}
    
    print_msg "$BLUE" "=========================================="
    print_msg "$BLUE" "Starting SIPp UAC (Client) with TLS"
    print_msg "$BLUE" "=========================================="
    print_msg "$YELLOW" "Target server: $SERVER_IP:$SERVER_PORT"
    print_msg "$YELLOW" "Calls: $call_count at $call_rate cps"
    print_msg "$BLUE" "==========================================" 
    echo ""
    
    "$SIPP_BIN" \
        -sf "$SCENARIO_DIR/uac_tls.xml" \
        -t t1 \
        -p "$CLIENT_PORT" \
        -i "$SERVER_IP" \
        -s service \
        "$SERVER_IP:$SERVER_PORT" \
        -tls_cert "$CERT_DIR/client-cert.pem" \
        -tls_key "$CERT_DIR/client-key.pem" \
        -tls_ca "$CERT_DIR/ca-cert.pem" \
        -m "$call_count" \
        -r "$call_rate" \
        -trace_msg \
        -trace_err \
        -message_file uac_messages.log \
        -error_file uac_errors.log
}

# Function to run both (for testing)
run_test() {
    local call_count=${1:-5}
    local call_rate=${2:-1}
    
    print_msg "$BLUE" "=========================================="
    print_msg "$BLUE" "Running SIPp TLS Test"
    print_msg "$BLUE" "=========================================="
    echo ""
    
    # Start UAS in background
    print_msg "$YELLOW" "Starting UAS (server) in background..."
    "$SIPP_BIN" \
        -sf "$SCENARIO_DIR/uas_tls.xml" \
        -t t1 \
        -p "$SERVER_PORT" \
        -i "$SERVER_IP" \
        -tls_cert "$CERT_DIR/server-cert.pem" \
        -tls_key "$CERT_DIR/server-key.pem" \
        -tls_ca "$CERT_DIR/ca-cert.pem" \
        -bg \
        -trace_msg \
        -message_file uas_messages.log \
        -error_file uas_errors.log &
    
    UAS_PID=$!
    sleep 2
    
    # Check if UAS started successfully
    if ! ps -p $UAS_PID > /dev/null; then
        print_msg "$RED" "ERROR: UAS failed to start"
        exit 1
    fi
    
    print_msg "$GREEN" "✓ UAS started (PID: $UAS_PID)"
    echo ""
    
    # Run UAC
    print_msg "$YELLOW" "Starting UAC (client)..."
    sleep 1
    
    if "$SIPP_BIN" \
        -sf "$SCENARIO_DIR/uac_tls.xml" \
        -t t1 \
        -p "$CLIENT_PORT" \
        -i "$SERVER_IP" \
        -s service \
        "$SERVER_IP:$SERVER_PORT" \
        -tls_cert "$CERT_DIR/client-cert.pem" \
        -tls_key "$CERT_DIR/client-key.pem" \
        -tls_ca "$CERT_DIR/ca-cert.pem" \
        -m "$call_count" \
        -r "$call_rate" \
        -trace_msg \
        -message_file uac_messages.log \
        -error_file uac_errors.log; then
        
        print_msg "$GREEN" ""
        print_msg "$GREEN" "=========================================="
        print_msg "$GREEN" "✓ Test completed successfully!"
        print_msg "$GREEN" "=========================================="
        print_msg "$YELLOW" "Check log files:"
        print_msg "$YELLOW" "  - uac_messages.log (client messages)"
        print_msg "$YELLOW" "  - uas_messages.log (server messages)"
        print_msg "$YELLOW" "  - uac_errors.log (client errors)"
        print_msg "$YELLOW" "  - uas_errors.log (server errors)"
    else
        print_msg "$RED" ""
        print_msg "$RED" "=========================================="
        print_msg "$RED" "✗ Test failed!"
        print_msg "$RED" "=========================================="
        print_msg "$YELLOW" "Check error logs for details"
    fi
    
    # Stop UAS
    print_msg "$YELLOW" "Stopping UAS..."
    kill $UAS_PID 2>/dev/null || true
    wait $UAS_PID 2>/dev/null || true
}

# Function to show usage
show_usage() {
    cat << EOF
${BLUE}SIPp TLS Test Runner${NC}

${YELLOW}Usage:${NC}
  $0 [command] [options]

${YELLOW}Commands:${NC}
  uas               Start UAS (server) mode
  uac [calls] [cps] Start UAC (client) mode
                    calls: number of calls (default: 1)
                    cps: calls per second (default: 1)
  test [calls] [cps] Run automated test (UAS + UAC)
                    calls: number of calls (default: 5)
                    cps: calls per second (default: 1)
  check             Check SIPp installation and certificates
  help              Show this help message

${YELLOW}Environment Variables:${NC}
  SIPP_BIN          Path to SIPp binary (default: sipp)

${YELLOW}Examples:${NC}
  # Check installation
  $0 check

  # Start server (in one terminal)
  $0 uas

  # Start client (in another terminal)
  $0 uac 10 2

  # Run automated test with 5 calls at 1 cps
  $0 test 5 1

  # Use custom SIPp binary
  SIPP_BIN=/path/to/sipp $0 test

${YELLOW}Files:${NC}
  Scenarios: $SCENARIO_DIR/
  Certificates: $CERT_DIR/
  Logs: *.log (created in current directory)

EOF
}

# Main script
main() {
    local command=${1:-help}
    
    case "$command" in
        uas)
            check_sipp
            check_certs
            run_uas
            ;;
        uac)
            check_sipp
            check_certs
            run_uac "${2:-1}" "${3:-1}"
            ;;
        test)
            check_sipp
            check_certs
            run_test "${2:-5}" "${3:-1}"
            ;;
        check)
            check_sipp
            check_certs
            print_msg "$GREEN" ""
            print_msg "$GREEN" "All checks passed! Ready to run tests."
            ;;
        help|--help|-h)
            show_usage
            ;;
        *)
            print_msg "$RED" "Unknown command: $command"
            echo ""
            show_usage
            exit 1
            ;;
    esac
}

# Run main function
main "$@"
