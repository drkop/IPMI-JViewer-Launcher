# IPMI JViewer Launcher

A cross-platform toolkit for launching IPMI-based KVM consoles via Java Web Start, without browser dependencies.

---

### 📦 Requirements

### 🔧 General
- Java Web Start runtime (`javaws`) — included in OpenJDK 8 or Oracle Java 8  
- IPMI BMC with support for `jviewer.jnlp` (e.g., AMI firmware)

### 💻 Bash (Linux/macOS)
- Bash shell 
- `curl`, `sed`, `javaws`

Install dependencies (Ubuntu/Debian):
```bash
sudo apt update
sudo apt install curl openjdk-8-jre-headless icedtea-netx
```
### 💻 PowerShell (Windows)
- Windows PowerShell 5+ or PowerShell Core
- Java Web Start support (Oracle Java 8 or OpenWebStart)

### 🐍 Python (Cross-platform)
- Python 3.6+
- requests module:
``` bash
pip install requests
```
- Java Web Start (javaws) in your PATH
