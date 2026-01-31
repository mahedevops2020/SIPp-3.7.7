#!/bin/bash
# Script to generate TLS certificates for SIPp testing

set -e

CERT_DIR="certs"
DAYS_VALID=3650  # 10 years

echo "=========================================="
echo "Generating TLS Certificates for SIPp"
echo "=========================================="
echo ""

# Create certs directory if it doesn't exist
mkdir -p "$CERT_DIR"
cd "$CERT_DIR"

# 1. Generate CA (Certificate Authority) private key
echo "[1/6] Generating CA private key..."
openssl genrsa -out ca-key.pem 4096

# 2. Generate CA certificate
echo "[2/6] Generating CA certificate..."
openssl req -new -x509 -days $DAYS_VALID -key ca-key.pem -out ca-cert.pem \
    -subj "/C=US/ST=California/L=San Francisco/O=SIPp Test/OU=Test CA/CN=SIPp Test CA"

# 3. Generate server private key
echo "[3/6] Generating server private key..."
openssl genrsa -out server-key.pem 4096

# 4. Generate server certificate signing request (CSR)
echo "[4/6] Generating server CSR..."
openssl req -new -key server-key.pem -out server-csr.pem \
    -subj "/C=US/ST=California/L=San Francisco/O=SIPp Test/OU=Server/CN=localhost"

# 5. Sign server certificate with CA
echo "[5/6] Signing server certificate..."
openssl x509 -req -days $DAYS_VALID -in server-csr.pem -CA ca-cert.pem -CAkey ca-key.pem \
    -CAcreateserial -out server-cert.pem

# 6. Generate client private key
echo "[6/6] Generating client private key..."
openssl genrsa -out client-key.pem 4096

# 7. Generate client certificate signing request (CSR)
echo "[7/7] Generating client CSR..."
openssl req -new -key client-key.pem -out client-csr.pem \
    -subj "/C=US/ST=California/L=San Francisco/O=SIPp Test/OU=Client/CN=sipp-client"

# 8. Sign client certificate with CA
echo "[8/8] Signing client certificate..."
openssl x509 -req -days $DAYS_VALID -in client-csr.pem -CA ca-cert.pem -CAkey ca-key.pem \
    -CAcreateserial -out client-cert.pem

# Clean up CSR files
rm -f server-csr.pem client-csr.pem

echo ""
echo "=========================================="
echo "Certificate Generation Complete!"
echo "=========================================="
echo ""
echo "Generated files:"
echo "  - ca-cert.pem       (CA certificate)"
echo "  - ca-key.pem        (CA private key)"
echo "  - server-cert.pem   (Server certificate)"
echo "  - server-key.pem    (Server private key)"
echo "  - client-cert.pem   (Client certificate)"
echo "  - client-key.pem    (Client private key)"
echo ""
echo "Certificate validity: $DAYS_VALID days"
echo ""

# Display certificate information
echo "CA Certificate Info:"
openssl x509 -in ca-cert.pem -noout -subject -issuer -dates
echo ""
echo "Server Certificate Info:"
openssl x509 -in server-cert.pem -noout -subject -issuer -dates
echo ""
echo "Client Certificate Info:"
openssl x509 -in client-cert.pem -noout -subject -issuer -dates
echo ""

cd ..
echo "Certificates are ready in: $CERT_DIR/"
