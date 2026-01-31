# SIPp Build Script - Quick Start Guide

## 📋 What You Have

- **`build_sipp.py`** - Main Python script to download and compile SIPp with TLS
- **`README.md`** - Complete documentation and usage guide
- **`Dockerfile`** - Docker image for Linux testing
- **`verify_build.sh`** - Automated verification script

## 🚀 Quick Start

### On Linux (Direct Usage)

```bash
# Make executable
chmod +x build_sipp.py

# Run the script
./build_sipp.py

# Follow the prompts - the script will:
# 1. Check dependencies (and offer to install if missing)
# 2. Download latest SIPp from GitHub
# 3. Compile with TLS support
# 4. Verify the build
# 5. Optionally install to /usr/local/bin
```

### Using Docker (For Testing on Mac)

```bash
# Build the Docker image
docker build -t sipp-builder .

# Run automated verification
docker run --rm -it sipp-builder bash -c "./verify_build.sh"

# Or run interactively
docker run --rm -it sipp-builder bash
```

## 📁 Project Structure

```
/Users/sreemahe/Documents/DevOps/sipp/
├── build_sipp.py       # Main build script ⭐
├── README.md           # Full documentation
├── Dockerfile          # Docker testing environment
├── verify_build.sh     # Automated verification
└── QUICKSTART.md       # This file
```

## ✅ What the Script Does

1. **Dependency Check** - Verifies cmake, g++, OpenSSL, etc.
2. **Download** - Fetches latest SIPp release from GitHub
3. **Extract** - Unpacks source code
4. **Configure** - Sets up build with TLS and PCAP support
5. **Compile** - Builds SIPp using all CPU cores
6. **Verify** - Confirms TLS support is enabled
7. **Install** - Optionally copies to system path

## 🔍 Verification

See `VERIFICATION.md` artifact for detailed verification instructions including:
- Docker testing
- Linux VM testing  
- Cloud instance testing
- Expected output examples

## 🛠️ Requirements

### Linux System
- Python 3.6+
- cmake 3.1+
- g++, make, git
- libssl-dev, libpcap-dev, libncurses-dev

### Install on Ubuntu/Debian
```bash
sudo apt-get update
sudo apt-get install -y cmake g++ make git libssl-dev libpcap-dev libncurses-dev
```

## 📖 Documentation

- **README.md** - Complete usage guide, troubleshooting, and examples
- **VERIFICATION.md** - Verification procedures and testing guide
- **build_sipp.py** - Well-commented source code

## 🎯 Next Steps

1. **Test on Linux** - Use Docker or a Linux VM to verify the script
2. **Customize** - Modify CMake options if needed
3. **Deploy** - Use on your target systems
4. **Integrate** - Add to CI/CD pipelines if needed

## 💡 Tips

- The script is **fully automated** - just run it!
- It will **auto-detect** and offer to install missing dependencies
- Build artifacts are in `sipp_build/` directory
- The compiled binary includes **TLS and PCAP** support
- Use `sipp -v` to verify features after build

## 🆘 Need Help?

Check `README.md` for:
- Detailed usage instructions
- Troubleshooting section
- Advanced configuration options
- Testing examples

---

**Ready to build?** Just run: `./build_sipp.py` 🚀
