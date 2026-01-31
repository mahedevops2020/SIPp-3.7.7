# SIPp TLS Test Files - Quick Reference

## 📦 What's Included

Complete SIP call termination test suite with TLS support.

### Files Created

```
tls_test/
├── generate_certs.sh          # Generate TLS certificates
├── run_test.sh                # Test runner (multiple modes)
├── README.md                  # Complete testing guide
├── certs/                     # TLS certificates (generated)
│   ├── ca-cert.pem           # CA certificate
│   ├── ca-key.pem            # CA private key
│   ├── server-cert.pem       # Server certificate
│   ├── server-key.pem        # Server private key
│   ├── client-cert.pem       # Client certificate
│   └── client-key.pem        # Client private key
└── scenarios/                 # SIP test scenarios
    ├── uas_tls.xml           # Server scenario (call termination)
    └── uac_tls.xml           # Client scenario (call origination)
```

---

## 🚀 Quick Start

### 1. Generate Certificates (Already Done!)
```bash
cd tls_test
./generate_certs.sh
```
✅ Certificates valid until: **Jan 29, 2036**

### 2. Run Test
```bash
./run_test.sh test
```

### 3. Check Logs
```bash
cat uac_messages.log  # Client messages
cat uas_messages.log  # Server messages
```

---

## 📋 Test Modes

| Command | Description |
|---------|-------------|
| `./run_test.sh check` | Verify installation |
| `./run_test.sh uas` | Start server only |
| `./run_test.sh uac 10 2` | Start client (10 calls, 2 cps) |
| `./run_test.sh test 5 1` | Automated test (5 calls, 1 cps) |

---

## 🔐 TLS Certificates

### Generated Certificates

| File | Purpose | Valid Until |
|------|---------|-------------|
| `ca-cert.pem` | Certificate Authority | Jan 29, 2036 |
| `server-cert.pem` | Server (UAS) | Jan 29, 2036 |
| `client-cert.pem` | Client (UAC) | Jan 29, 2036 |

### Certificate Details

**CA Certificate**:
- Subject: `/C=US/ST=California/L=San Francisco/O=SIPp Test/OU=Test CA/CN=SIPp Test CA`
- Self-signed root CA

**Server Certificate**:
- Subject: `/C=US/ST=California/L=San Francisco/O=SIPp Test/OU=Server/CN=localhost`
- Signed by: SIPp Test CA

**Client Certificate**:
- Subject: `/C=US/ST=California/L=San Francisco/O=SIPp Test/OU=Client/CN=sipp-client`
- Signed by: SIPp Test CA

---

## 📞 SIP Call Flow

```
UAC (Client)              UAS (Server)
     |                         |
     |-------- INVITE -------->|
     |<------ 100 Trying ------|
     |<------ 180 Ringing -----|
     |<-------- 200 OK --------|
     |--------- ACK ---------->|
     |                         |
     |    (Call Active 5s)     |
     |                         |
     |--------- BYE ---------->|
     |<-------- 200 OK --------|
     |                         |
```

**Transport**: TLS (TCP with encryption)  
**Port**: 5061 (standard TLS SIP port)

---

## 🎯 Usage Examples

### Example 1: Quick Test
```bash
cd /Users/sreemahe/Documents/DevOps/sipp/tls_test
./run_test.sh test
```

### Example 2: Manual Server/Client

**Terminal 1**:
```bash
./run_test.sh uas
```

**Terminal 2**:
```bash
./run_test.sh uac 20 5
```

### Example 3: With Custom SIPp Binary
```bash
export SIPP_BIN=/path/to/sipp
./run_test.sh test
```

---

## 🐳 Docker Testing

```bash
# Build and run in Docker
docker run --rm -it sipp-builder bash

# Inside container
cd /workspace
./build_sipp.py
export SIPP_BIN=/workspace/sipp_build/sipp-3.7.7/build/sipp

# Copy test files (or mount volume)
cd tls_test
./run_test.sh test
```

---

## 📊 What Gets Tested

### UAS (Server) Tests
- ✅ TLS connection establishment
- ✅ INVITE reception
- ✅ Call state management (100, 180, 200 OK)
- ✅ SDP handling
- ✅ Call termination (BYE)

### UAC (Client) Tests
- ✅ TLS connection establishment
- ✅ INVITE sending with SDP
- ✅ Response handling (100, 180, 200 OK)
- ✅ ACK sending
- ✅ Call termination (BYE)

### TLS Features Tested
- ✅ Certificate validation
- ✅ Encrypted SIP signaling
- ✅ Mutual TLS authentication
- ✅ Secure transport (TLS 1.2+)

---

## 🔧 Customization

### Change Call Duration
Edit `scenarios/*.xml`:
```xml
<pause milliseconds="5000"/>  <!-- Change to desired duration -->
```

### Change Call Rate
```bash
./run_test.sh uac 100 10  # 100 calls at 10 cps
```

### Change Ports
Edit `run_test.sh`:
```bash
SERVER_PORT="5061"  # Change as needed
CLIENT_PORT="5062"  # Change as needed
```

---

## 📚 Documentation

- **README.md**: Complete testing guide with troubleshooting
- **Scenario files**: Well-commented XML with SIP flow
- **Scripts**: Inline comments explaining each step

---

## ✅ Verification

All files are ready to use:
- ✅ Certificates generated (valid for 10 years)
- ✅ Scenarios created (UAS and UAC)
- ✅ Test runner ready
- ✅ Documentation complete

**Ready to test!** 🚀

---

## 🆘 Need Help?

See the complete guide:
```bash
cat tls_test/README.md
```

Or check test runner help:
```bash
./run_test.sh help
```
