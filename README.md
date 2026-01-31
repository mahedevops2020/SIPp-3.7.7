# SIPp Build Script with TLS Support

This Python script automates the process of downloading and compiling the latest version of SIPp with TLS (OpenSSL) support.

## Overview

SIPp is a free and open-source performance testing tool for the SIP protocol. This script:
- Fetches the latest SIPp release from GitHub
- Downloads and extracts the source code
- Checks for required build dependencies
- Compiles SIPp with TLS and PCAP support
- Verifies the installation
- Optionally installs the binary to your system

## Prerequisites

### System Requirements
- **Operating System**: Linux (tested on Ubuntu/Debian)
- **Python**: Python 3.6 or higher
- **Internet Connection**: Required to download SIPp source

### Build Dependencies

The script will check for and help install these dependencies:

#### Required Tools
- `cmake` (version 3.1 or higher)
- `g++` (C++ compiler)
- `make` (build tool)
- `git` (version control)

#### Required Libraries
- `libssl-dev` (OpenSSL development files for TLS support)
- `libpcap-dev` (Packet capture library)
- `libncurses-dev` (Terminal handling library)

### Installing Dependencies

#### Ubuntu/Debian
```bash
sudo apt-get update
sudo apt-get install -y cmake g++ make git libssl-dev libpcap-dev libncurses-dev
```

#### CentOS/RHEL/Fedora
```bash
sudo yum install -y cmake gcc-c++ make git openssl-devel libpcap-devel ncurses-devel
```

#### Arch Linux
```bash
sudo pacman -S cmake gcc make git openssl libpcap ncurses
```

## Usage

### Basic Usage

1. Make the script executable:
```bash
chmod +x build_sipp.py
```

2. Run the script:
```bash
./build_sipp.py
```

Or with Python directly:
```bash
python3 build_sipp.py
```

### What the Script Does

The script will:

1. **Check Dependencies**: Verify all required tools and libraries are installed
   - If dependencies are missing, it will offer to install them automatically

2. **Fetch Latest Release**: Query GitHub API for the latest SIPp version

3. **Download Source**: Download the source code tarball

4. **Extract**: Extract the source code to `sipp_build/` directory

5. **Configure**: Run CMake with TLS and PCAP support enabled

6. **Compile**: Build SIPp using all available CPU cores

7. **Verify**: Check the binary and confirm TLS support is enabled

8. **Install** (optional): Offer to install the binary to `/usr/local/bin`

### Build Output

The script creates a `sipp_build/` directory in your current location containing:
- Downloaded tarball
- Extracted source code
- Build artifacts
- Compiled `sipp` binary

## Verification

After compilation, the script automatically verifies:
- Binary exists and is executable
- Version information is accessible
- TLS/OpenSSL support is compiled in

You can manually verify TLS support:
```bash
./sipp_build/*/build/sipp -v
```

Look for "TLS" or "OpenSSL" in the output.

## Testing SIPp

### Basic Test
```bash
# Show help
sipp -h

# Show version and features
sipp -v
```

### TLS Test Scenario
```bash
# Server mode with TLS
sipp -sn uas -t t1 -p 5061

# Client mode with TLS (in another terminal)
sipp -sn uac -t t1 127.0.0.1:5061
```

## Troubleshooting

### Missing Dependencies Error
**Problem**: Script reports missing dependencies

**Solution**: Install the missing packages manually:
```bash
sudo apt-get install -y <missing-package>
```

### CMake Version Too Old
**Problem**: CMake version is below 3.1

**Solution**: Install a newer CMake version:
```bash
# Ubuntu 18.04+
sudo apt-get install -y cmake

# Or install from CMake website for older systems
```

### OpenSSL Not Found
**Problem**: CMake can't find OpenSSL

**Solution**: Ensure development headers are installed:
```bash
sudo apt-get install -y libssl-dev
```

### Permission Denied
**Problem**: Can't write to current directory

**Solution**: Run from a directory where you have write permissions, or use:
```bash
mkdir ~/sipp_build_workspace
cd ~/sipp_build_workspace
python3 /path/to/build_sipp.py
```

### Build Fails with Compilation Errors
**Problem**: Compilation errors during make

**Solution**: 
1. Check that all dependencies are installed
2. Try cleaning and rebuilding:
```bash
rm -rf sipp_build/
python3 build_sipp.py
```

## Advanced Options

### Manual Build Configuration

If you want to customize the build, you can modify the CMake options in the script:

```python
# In the compile_sipp function, modify this line:
cmake_cmd = "cmake .. -DUSE_SSL=1 -DUSE_PCAP=1 -DUSE_GSL=0"
```

Available options:
- `-DUSE_SSL=1` - Enable TLS support (OpenSSL)
- `-DUSE_PCAP=1` - Enable packet capture support
- `-DUSE_GSL=1` - Enable GNU Scientific Library support
- `-DUSE_SCTP=1` - Enable SCTP support

### Installing to Custom Location

Instead of `/usr/local/bin`, you can copy the binary anywhere:
```bash
cp sipp_build/*/build/sipp /your/custom/path/
```

## Project Structure

```
.
├── build_sipp.py          # Main build script
├── README.md              # This file
└── sipp_build/            # Created by script
    ├── sipp-vX.X.X.tar.gz # Downloaded source
    └── SIPp-sipp-*/       # Extracted source
        └── build/         # Build directory
            └── sipp       # Compiled binary
```

## References

- [SIPp Official Website](https://sipp.sourceforge.net/)
- [SIPp GitHub Repository](https://github.com/SIPp/sipp)
- [SIPp Documentation](https://sipp.readthedocs.io/)

## License

This build script is provided as-is for convenience. SIPp itself is licensed under the GPL license.
