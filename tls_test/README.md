# SIPp TLS Testing Guide

Complete guide for testing SIPp with TLS support using the provided test scenarios and certificates.

---

## 📁 Directory Structure

```
tls_test/
├── generate_certs.sh       # Script to generate TLS certificates
├── run_test.sh             # Test runner script
├── certs/                  # TLS certificates (generated)
│   ├── ca-cert.pem        # CA certificate
│   ├── ca-key.pem         # CA private key
│   ├── server-cert.pem    # Server certificate
│   ├── server-key.pem     # Server private key
│   ├── client-cert.pem    # Client certificate
│   └── client-key.pem     # Client private key
└── scenarios/              # SIP test scenarios
    ├── uas_tls.xml        # Server scenario
    └── uac_tls.xml        # Client scenario
```

---

## 🚀 Quick Start

### 1. Generate TLS Certificates

```bash
cd tls_test
./generate_certs.sh
```

This creates:
- **CA certificate** (Certificate Authority)
- **Server certificate** (for UAS)
- **Client certificate** (for UAC)

All certificates are valid for 10 years.

### 2. Run Automated Test

```bash
./run_test.sh test
```

This will:
- Start UAS (server) in background
- Run UAC (client) to make 5 test calls
- Display results
- Generate log files

### 3. Check Installation

```bash
./run_test.sh check
```

Verifies:
- SIPp is installed
- TLS support is enabled
- Certificates are present

---

## 📋 Test Scenarios

### UAS (User Agent Server) - Call Termination

**File**: `scenarios/uas_tls.xml`

**Behavior**:
1. Receives INVITE
2. Sends 100 Trying
3. Sends 180 Ringing
4. Waits 1 second
5. Sends 200 OK with SDP
6. Receives ACK
7. Call established for 5 seconds
8. Receives BYE
9. Sends 200 OK

**SIP Flow**:
```
Client              Server
  |                   |
  |------ INVITE ---->|
  |<---- 100 Trying --|
  |<---- 180 Ringing -|
  |<----- 200 OK -----|
  |------- ACK ------>|
  |   (Call Active)   |
  |------- BYE ------>|
  |<----- 200 OK -----|
  |                   |
```

### UAC (User Agent Client) - Call Origination

**File**: `scenarios/uac_tls.xml`

**Behavior**:
1. Sends INVITE with SDP
2. Receives 100 Trying (optional)
3. Receives 180 Ringing (optional)
4. Receives 200 OK
5. Sends ACK
6. Call established for 5 seconds
7. Sends BYE
8. Receives 200 OK

---

## 🎯 Usage Examples

### Example 1: Manual Server/Client Test

**Terminal 1 - Start Server**:
```bash
cd tls_test
./run_test.sh uas
```

**Terminal 2 - Start Client**:
```bash
cd tls_test
./run_test.sh uac 10 2
# Makes 10 calls at 2 calls per second
```

### Example 2: Automated Test

```bash
cd tls_test
./run_test.sh test 20 5
# Runs automated test with 20 calls at 5 cps
```

### Example 3: Using Custom SIPp Binary

```bash
export SIPP_BIN=/workspace/sipp_build/sipp-3.7.7/build/sipp
./run_test.sh test
```

### Example 4: Continuous Server

```bash
# Run server continuously (Ctrl+C to stop)
./run_test.sh uas
```

---

## 🔧 Advanced Usage

### Direct SIPp Commands

#### Start UAS (Server)
```bash
sipp \
  -sf scenarios/uas_tls.xml \
  -t t1 \
  -p 5061 \
  -i 127.0.0.1 \
  -tls_cert certs/server-cert.pem \
  -tls_key certs/server-key.pem \
  -tls_ca certs/ca-cert.pem \
  -trace_msg \
  -message_file uas_messages.log
```

#### Start UAC (Client)
```bash
sipp \
  -sf scenarios/uac_tls.xml \
  -t t1 \
  -p 5062 \
  -i 127.0.0.1 \
  -s service \
  127.0.0.1:5061 \
  -tls_cert certs/client-cert.pem \
  -tls_key certs/client-key.pem \
  -tls_ca certs/ca-cert.pem \
  -m 10 \
  -r 1 \
  -trace_msg \
  -message_file uac_messages.log
```

### SIPp Command Line Options Explained

| Option | Description |
|--------|-------------|
| `-sf` | Scenario file to use |
| `-t t1` | Transport protocol (t1 = TLS) |
| `-p` | Local port number |
| `-i` | Local IP address |
| `-s` | Service name (for UAC) |
| `-tls_cert` | TLS certificate file |
| `-tls_key` | TLS private key file |
| `-tls_ca` | TLS CA certificate file |
| `-m` | Number of calls to make |
| `-r` | Call rate (calls per second) |
| `-trace_msg` | Enable message tracing |
| `-message_file` | Save messages to file |
| `-error_file` | Save errors to file |
| `-bg` | Run in background mode |

---

## 📊 Understanding the Output

### Successful Test Output

```
==========================================
Running SIPp TLS Test
==========================================

Starting UAS (server) in background...
✓ UAS started (PID: 12345)

Starting UAC (client)...

------------------------------ Scenario Screen -------- [1-9]: Change Screen --
  Call-rate(length)   Port   Total-time  Total-calls  Remote-host
  1.0(0 ms)/1.000s   5062       5.00 s            5  127.0.0.1:5061

  5 new calls during 5.000 s period      1 ms scheduler resolution
  0 calls (limit 30)                     Peak was 1 calls, after 0 s
  5 out-calls                            0 dead call msg (discarded)

==========================================
✓ Test completed successfully!
==========================================
```

### Log Files

After running tests, check these files:

- **uac_messages.log**: Client SIP messages
- **uas_messages.log**: Server SIP messages
- **uac_errors.log**: Client errors (if any)
- **uas_errors.log**: Server errors (if any)

---

## 🔍 Troubleshooting

### Issue: "SIPp not found"

**Solution**:
```bash
# Set path to SIPp binary
export SIPP_BIN=/path/to/sipp

# Or add to PATH
export PATH=$PATH:/path/to/sipp/directory
```

### Issue: "SIPp does not have TLS support"

**Solution**:
```bash
# Rebuild SIPp with TLS support
cd ..
./build_sipp.py

# Then use the built binary
export SIPP_BIN=/workspace/sipp_build/sipp-3.7.7/build/sipp
```

### Issue: "Certificates not found"

**Solution**:
```bash
cd tls_test
./generate_certs.sh
```

### Issue: "Connection refused" or "No response"

**Possible causes**:
1. Server not running
2. Firewall blocking port 5061
3. Wrong IP address

**Solution**:
```bash
# Check if server is running
ps aux | grep sipp

# Check if port is listening
netstat -an | grep 5061

# Try with localhost
# Edit run_test.sh and change SERVER_IP="127.0.0.1"
```

### Issue: "TLS handshake failed"

**Possible causes**:
1. Certificate mismatch
2. Expired certificates
3. Wrong CA certificate

**Solution**:
```bash
# Regenerate certificates
cd certs
rm -f *.pem *.srl
cd ..
./generate_certs.sh
```

---

## 🧪 Testing in Docker

To test in a Docker container:

```bash
# Build Docker image with test files
docker build -t sipp-builder .

# Run container with test directory mounted
docker run --rm -it -v $(pwd)/tls_test:/workspace/tls_test sipp-builder bash

# Inside container
cd /workspace
./build_sipp.py
export SIPP_BIN=/workspace/sipp_build/sipp-3.7.7/build/sipp
cd tls_test
./run_test.sh test
```

---

## 📝 Customizing Scenarios

### Modify Call Duration

Edit the scenario XML files:

```xml
<!-- Change this line to adjust call duration -->
<pause milliseconds="5000"/>  <!-- 5 seconds -->
```

### Change Number of Calls

```bash
# Via command line
./run_test.sh uac 100 10  # 100 calls at 10 cps

# Or edit run_test.sh default values
```

### Add Custom SIP Headers

Edit `scenarios/uac_tls.xml` or `uas_tls.xml`:

```xml
<send>
  <![CDATA[
    INVITE sip:[service]@[remote_ip]:[remote_port] SIP/2.0
    Via: SIP/2.0/TLS [local_ip]:[local_port];branch=[branch]
    From: sipp <sip:sipp@[local_ip]:[local_port]>;tag=[pid]SIPpTag00[call_number]
    To: [service] <sip:[service]@[remote_ip]:[remote_port]>
    X-Custom-Header: MyValue    <!-- Add custom headers here -->
    ...
  ]]>
</send>
```

---

## 🎓 Understanding TLS in SIP

### Why TLS?

- **Encryption**: Protects SIP signaling from eavesdropping
- **Authentication**: Verifies identity of communicating parties
- **Integrity**: Ensures messages aren't tampered with

### TLS Transport in SIP

- **Protocol**: TLS over TCP
- **Default Port**: 5061 (vs 5060 for non-TLS)
- **URI Scheme**: `sips:` (secure) vs `sip:`
- **Via Header**: `SIP/2.0/TLS` vs `SIP/2.0/UDP` or `SIP/2.0/TCP`

### Certificate Chain

```
CA Certificate (ca-cert.pem)
    ├── Server Certificate (server-cert.pem)
    │   └── Used by UAS
    └── Client Certificate (client-cert.pem)
        └── Used by UAC
```

---

## 📚 Additional Resources

- [SIPp Documentation](https://sipp.readthedocs.io/)
- [SIPp XML Scenario Reference](https://sipp.readthedocs.io/en/latest/scenarios.html)
- [RFC 3261 - SIP Protocol](https://tools.ietf.org/html/rfc3261)
- [RFC 5246 - TLS 1.2](https://tools.ietf.org/html/rfc5246)

---

## ✅ Verification Checklist

Before running tests, ensure:

- [ ] SIPp is installed with TLS support
- [ ] Certificates are generated
- [ ] Scenario files are present
- [ ] Scripts are executable
- [ ] Ports 5061 and 5062 are available
- [ ] No firewall blocking connections

---

## 🎯 Next Steps

1. **Run basic test**: `./run_test.sh test`
2. **Check logs**: Review `*.log` files
3. **Customize scenarios**: Modify XML files for your needs
4. **Scale testing**: Increase call rate and volume
5. **Integrate**: Use in your CI/CD pipeline

Happy Testing! 🚀
