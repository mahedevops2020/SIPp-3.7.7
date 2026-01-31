#!/usr/bin/env python3
"""
SIPp Build Script with TLS Support
This script downloads the latest SIPp release from GitHub and compiles it with TLS support.
"""

import os
import sys
import subprocess
import json
import urllib.request
import tarfile
import shutil
import ssl
from pathlib import Path

# Disable SSL certificate verification for urllib (common in WSL/restricted environments)
ssl._create_default_https_context = ssl._create_unverified_context


class Colors:
    """ANSI color codes for terminal output"""
    HEADER = '\033[95m'
    OKBLUE = '\033[94m'
    OKCYAN = '\033[96m'
    OKGREEN = '\033[92m'
    WARNING = '\033[93m'
    FAIL = '\033[91m'
    ENDC = '\033[0m'
    BOLD = '\033[1m'


def print_status(message, status="info"):
    """Print colored status messages"""
    colors = {
        "info": Colors.OKBLUE,
        "success": Colors.OKGREEN,
        "warning": Colors.WARNING,
        "error": Colors.FAIL,
        "header": Colors.HEADER
    }
    color = colors.get(status, Colors.OKBLUE)
    print(f"{color}{Colors.BOLD}[{status.upper()}]{Colors.ENDC} {message}")


def run_command(cmd, check=True, capture_output=False):
    """Run a shell command and handle errors"""
    print_status(f"Running: {cmd}", "info")
    try:
        if capture_output:
            result = subprocess.run(cmd, shell=True, check=check, 
                                  capture_output=True, text=True)
            return result.stdout.strip()
        else:
            subprocess.run(cmd, shell=True, check=check)
            return None
    except subprocess.CalledProcessError as e:
        print_status(f"Command failed: {cmd}", "error")
        if capture_output and e.stderr:
            print(e.stderr)
        raise


def check_dependencies():
    """Check if required build dependencies are installed"""
    print_status("Checking build dependencies...", "header")
    
    dependencies = {
        "cmake": "cmake --version",
        "g++": "g++ --version",
        "make": "make --version",
        "git": "git --version"
    }
    
    missing = []
    for dep, cmd in dependencies.items():
        try:
            run_command(cmd, capture_output=True)
            print_status(f"✓ {dep} is installed", "success")
        except:
            print_status(f"✗ {dep} is NOT installed", "error")
            missing.append(dep)
    
    # Check for development libraries
    lib_dependencies = [
        ("libssl-dev", "/usr/include/openssl/ssl.h"),
        ("libpcap-dev", "/usr/include/pcap.h"),
        ("libncurses-dev", "/usr/include/ncurses.h")
    ]
    
    for lib_name, header_path in lib_dependencies:
        if os.path.exists(header_path):
            print_status(f"✓ {lib_name} is installed", "success")
        else:
            print_status(f"✗ {lib_name} is NOT installed", "error")
            missing.append(lib_name)
    
    if missing:
        print_status("Missing dependencies detected!", "warning")
        print(f"\nTo install missing dependencies on Debian/Ubuntu, run:")
        print(f"{Colors.OKCYAN}sudo apt-get update && sudo apt-get install -y {' '.join(missing)}{Colors.ENDC}\n")
        
        response = input("Would you like to install them now? (y/n): ")
        if response.lower() == 'y':
            install_cmd = f"sudo apt-get update && sudo apt-get install -y {' '.join(missing)}"
            run_command(install_cmd)
        else:
            print_status("Please install dependencies manually before continuing.", "error")
            sys.exit(1)
    
    print_status("All dependencies are satisfied!", "success")


def get_latest_release():
    """Fetch the latest SIPp release information from GitHub"""
    print_status("Fetching latest SIPp release from GitHub...", "header")
    
    api_url = "https://api.github.com/repos/SIPp/sipp/releases/latest"
    
    try:
        with urllib.request.urlopen(api_url) as response:
            data = json.loads(response.read().decode())
            
        version = data['tag_name']
        
        # Use the proper release tarball, not GitHub's auto-generated one
        # The proper tarball includes version.h, while auto-generated doesn't
        # Note: filename uses version without 'v' prefix (e.g., sipp-3.7.7.tar.gz)
        version_number = version.lstrip('v')
        tarball_url = f"https://github.com/SIPp/sipp/releases/download/{version}/sipp-{version_number}.tar.gz"
        
        print_status(f"Latest version: {version}", "success")
        return version, tarball_url
    
    except Exception as e:
        print_status(f"Failed to fetch release info: {e}", "error")
        sys.exit(1)


def download_and_extract(tarball_url, version):
    """Download and extract the SIPp source code"""
    print_status(f"Downloading SIPp {version}...", "header")
    
    download_dir = Path.cwd() / "sipp_build"
    download_dir.mkdir(exist_ok=True)
    
    tarball_path = download_dir / f"sipp-{version}.tar.gz"
    
    # Download the tarball
    try:
        print_status(f"Downloading from GitHub...", "info")
        urllib.request.urlretrieve(tarball_url, tarball_path)
        print_status(f"Downloaded to {tarball_path}", "success")
    except Exception as e:
        print_status(f"Download failed: {e}", "error")
        sys.exit(1)
    
    # Extract the tarball
    print_status("Extracting source code...", "info")
    try:
        with tarfile.open(tarball_path, 'r:gz') as tar:
            tar.extractall(download_dir)
        
        # Find the extracted directory (GitHub tarballs have a unique name)
        extracted_dirs = [d for d in download_dir.iterdir() if d.is_dir()]
        if not extracted_dirs:
            raise Exception("No directory found after extraction")
        
        source_dir = extracted_dirs[0]
        print_status(f"Extracted to {source_dir}", "success")
        return source_dir
    
    except Exception as e:
        print_status(f"Extraction failed: {e}", "error")
        sys.exit(1)


def compile_sipp(source_dir):
    """Compile SIPp with TLS support"""
    print_status("Compiling SIPp with TLS support...", "header")
    
    build_dir = source_dir / "build"
    build_dir.mkdir(exist_ok=True)
    
    os.chdir(build_dir)
    
    # Configure with CMake
    print_status("Configuring build with CMake...", "info")
    cmake_cmd = "cmake .. -DUSE_SSL=1 -DUSE_PCAP=1 -DUSE_GSL=0"
    run_command(cmake_cmd)
    
    # Build
    print_status("Building SIPp (this may take a few minutes)...", "info")
    cpu_count = os.cpu_count() or 1
    make_cmd = f"make -j{cpu_count}"
    run_command(make_cmd)
    
    print_status("Build completed successfully!", "success")
    
    return build_dir / "sipp"


def verify_installation(sipp_binary):
    """Verify the SIPp installation and TLS support"""
    print_status("Verifying SIPp installation...", "header")
    
    if not sipp_binary.exists():
        print_status("SIPp binary not found!", "error")
        return False
    
    # Check version
    try:
        version_output = run_command(f"{sipp_binary} -v", capture_output=True)
        print_status("SIPp version info:", "info")
        print(version_output)
        
        # Check for TLS support
        if "TLS" in version_output or "OpenSSL" in version_output:
            print_status("✓ TLS support is ENABLED", "success")
        else:
            print_status("✗ TLS support may not be enabled", "warning")
        
        return True
    
    except Exception as e:
        print_status(f"Verification failed: {e}", "error")
        return False


def install_binary(sipp_binary):
    """Optionally install SIPp to system path"""
    print_status("Installation options:", "header")
    print(f"SIPp binary location: {sipp_binary}")
    print(f"\nYou can:")
    print(f"1. Copy it to /usr/local/bin (requires sudo)")
    print(f"2. Add the build directory to your PATH")
    print(f"3. Use it directly from: {sipp_binary}")
    
    response = input("\nWould you like to install to /usr/local/bin? (y/n): ")
    if response.lower() == 'y':
        try:
            run_command(f"sudo cp {sipp_binary} /usr/local/bin/sipp")
            run_command(f"sudo chmod +x /usr/local/bin/sipp")
            print_status("SIPp installed to /usr/local/bin/sipp", "success")
        except Exception as e:
            print_status(f"Installation failed: {e}", "error")
    else:
        print_status(f"You can run SIPp using: {sipp_binary}", "info")


def main():
    """Main execution flow"""
    print_status("SIPp Build Script with TLS Support", "header")
    print("=" * 60)
    
    try:
        # Step 1: Check dependencies
        check_dependencies()
        
        # Step 2: Get latest release
        version, tarball_url = get_latest_release()
        
        # Step 3: Download and extract
        source_dir = download_and_extract(tarball_url, version)
        
        # Step 4: Compile
        sipp_binary = compile_sipp(source_dir)
        
        # Step 5: Verify
        if verify_installation(sipp_binary):
            print_status("Build process completed successfully!", "success")
            
            # Step 6: Optional installation
            install_binary(sipp_binary)
        else:
            print_status("Build completed but verification failed", "warning")
    
    except KeyboardInterrupt:
        print_status("\nBuild cancelled by user", "warning")
        sys.exit(1)
    except Exception as e:
        print_status(f"Unexpected error: {e}", "error")
        sys.exit(1)


if __name__ == "__main__":
    main()
