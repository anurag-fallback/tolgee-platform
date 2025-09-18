#!/bin/bash

# Java Version Checker and Installer Helper
# This script helps ensure the correct Java version is available

set -e

echo "🔍 Checking Java version..."

CURRENT_JAVA=$(java -version 2>&1 | head -n1 | cut -d'"' -f2 | cut -d'.' -f1)
REQUIRED_JAVA="21"

if [ "$CURRENT_JAVA" = "$REQUIRED_JAVA" ]; then
    echo "✅ Java $REQUIRED_JAVA is already installed and active"
    exit 0
fi

echo "⚠️  Current Java version: $CURRENT_JAVA"
echo "❗ Required Java version: $REQUIRED_JAVA"
echo ""
echo "Please install Java $REQUIRED_JAVA:"
echo ""
echo "macOS (using Homebrew):"
echo "  brew install openjdk@21"
echo "  export PATH=\"/opt/homebrew/opt/openjdk@21/bin:\$PATH\""
echo ""
echo "Ubuntu/Debian:"
echo "  sudo apt update"
echo "  sudo apt install openjdk-21-jdk"
echo ""
echo "Fedora/RHEL:"
echo "  sudo dnf install java-21-openjdk-devel"
echo ""
echo "Windows:"
echo "  Download from: https://adoptium.net/"
echo ""
echo "Alternatively, you can use a Java version manager:"
echo "  - jenv (macOS/Linux): https://www.jenv.be/"
echo "  - SDKMAN (Linux/macOS/Windows WSL): https://sdkman.io/"
echo "  - Jabba (Cross-platform): https://github.com/shyiko/jabba"

exit 1