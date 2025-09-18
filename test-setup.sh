#!/bin/bash

# Tolgee Setup Verification Script
# This script tests that all Docker-free configurations are working correctly

set -e

echo "🔍 Testing Tolgee Docker-Free Setup..."
echo "=================================="

# Test 1: Java Version
echo "1️⃣  Testing Java version..."
if ./check-java.sh; then
    echo "✅ Java version check passed"
else
    echo "❌ Java version check failed"
    exit 1
fi

echo ""

# Test 2: Configuration Files
echo "2️⃣  Testing configuration files..."
CONFIG_FILES=(
    "backend/app/src/main/resources/application-local.yaml"
    "gradle/liquibase.gradle"
    "gradle/e2e.gradle"
    "build.gradle"
)

for file in "${CONFIG_FILES[@]}"; do
    if [ -f "$file" ]; then
        echo "✅ $file exists"
    else
        echo "❌ $file missing"
        exit 1
    fi
done

echo ""

# Test 3: Check for Docker references in updated files
echo "3️⃣  Checking for remaining Docker references..."
DOCKER_REFERENCES=$(grep -r "docker\|Docker" --include="*.gradle" --include="*.yaml" --include="*.yml" . | grep -v "RUNNING_WITHOUT_DOCKER.md" | grep -v "test-setup.sh" | wc -l)

if [ "$DOCKER_REFERENCES" -lt 10 ]; then
    echo "✅ Minimal Docker references found ($DOCKER_REFERENCES) - this is expected"
else
    echo "⚠️  Found $DOCKER_REFERENCES Docker references - review may be needed"
fi

echo ""

# Test 4: Test PostgreSQL connection (if available)
echo "4️⃣  Testing PostgreSQL connection..."
if command -v pg_isready >/dev/null 2>&1; then
    if pg_isready -h localhost -p 5432 >/dev/null 2>&1; then
        echo "✅ PostgreSQL is running on localhost:5432"
        
        # Test database connection
        if psql -h localhost -p 5432 -U postgres -d postgres -c "SELECT 1;" >/dev/null 2>&1; then
            echo "✅ PostgreSQL connection successful"
        else
            echo "⚠️  PostgreSQL connection failed - may need authentication setup"
        fi
    else
        echo "⚠️  PostgreSQL is not running on localhost:5432"
        echo "   Run: brew services start postgresql (macOS) or sudo systemctl start postgresql (Linux)"
    fi
else
    echo "⚠️  PostgreSQL client tools not found - install PostgreSQL first"
fi

echo ""

# Test 5: Test Gradle configuration
echo "5️⃣  Testing Gradle configuration..."
if ./gradlew tasks --quiet >/dev/null 2>&1; then
    echo "✅ Gradle configuration is valid"
else
    echo "⚠️  Gradle configuration has issues - may be Java version related"
fi

echo ""

# Test 6: Check script permissions
echo "6️⃣  Testing script permissions..."
SCRIPTS=("setup-local-postgres.sh" "run-local.sh" "check-java.sh")

for script in "${SCRIPTS[@]}"; do
    if [ -x "$script" ]; then
        echo "✅ $script is executable"
    else
        echo "❌ $script is not executable"
        chmod +x "$script"
        echo "✅ Fixed: $script is now executable"
    fi
done

echo ""
echo "=================================="
echo "🎉 Setup verification complete!"
echo ""
echo "Next steps:"
echo "1. Install Java 21 if not already installed"
echo "2. Install and start PostgreSQL if not running"
echo "3. Run: ./setup-local-postgres.sh"
echo "4. Run: ./run-local.sh"
echo ""
echo "For detailed instructions, see: SETUP_DOCKER_FREE.md"